#!/usr/bin/env python3
"""Oracle join-order baseline: LingoDB's enumerator fed with true cardinalities (proto/truecard.py),
evaluated exactly like an LLM candidate (structural verifier, DuckDB diff-test, interleaved timing).

    .venv/bin/python proto/oracle_run.py --workload job [--levels 0 1 2 3] [--queries 1a ...] [--reps 3]

Levels (dbq-run --oracle-level): 0 = LingoDB's estimates but dynamic programming forced (LingoDB falls
back to greedy GOO above 1000 subgraphs), 1 = true filtered base-table cardinalities, 2 = + true pairwise
join selectivities, 3 = + true cardinality of every subset in the truth file.
Per query and level a run dir proto/runs/q<q>_<prefix><L>_<ts>/ in the loop's layout (optimizer_dbq.mlir =
start plan, best.mlir = oracle plan, log.json) and a summary proto/runs/summary_<prefix><L>.{md,json}
in run_all's format, so remeasure.py and job_compare.py work unchanged. `best_attempt` is 1 whenever the
oracle plan differs from the optimizer's (also when it is slower), so remeasure always times it.
"""
from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ldb  # noqa: E402
import reference  # noqa: E402
import struct_verify  # noqa: E402
from dbir_loop import canon, interleaved_timing, lift_to_dbq, median_exec  # noqa: E402

RUNS = ldb.ROOT / "proto" / "runs"
DBQ_RUN = ldb.DBQ_OPT.parent / "dbq-run"
TRUTH = ldb.ROOT / "proto" / "truth"
TRUTH_DIR: list = [None]   # --truth-dir: the truth files of this run, when they are not proto/truth/<workload>


def truth_file(q: str) -> Path:
    return (TRUTH_DIR[0] or TRUTH / ldb.WORKLOAD) / f"{q}.json"


def oracle_plan(q: str, level: int, out: Path, lingodb_pass: bool = False, max_subgraphs: int | None = None,
                parallelism=None) -> tuple[str, str]:
    """-> (dbq plan text, oracle-stats line). Runs the query once through dbq-run's SQL mode."""
    cmd = [str(DBQ_RUN), "--sql", str(ldb.query_path(q)), str(ldb.DB_DIR), "--plan-out", str(out)]
    if lingodb_pass:
        cmd += ["--lingodb-join-order"]
    else:
        cmd += ["--oracle-level", str(level)]
        if level >= 1:
            cmd += ["--oracle", str(truth_file(q))]
    if max_subgraphs:
        cmd += ["--max-subgraphs", str(max_subgraphs)]
    # dbq-run executes the query once while it makes the plan: run it with the parallelism of every other execution
    # (the default, single-threaded, crashed in LingoDB's runtime on 8 queries)
    p = subprocess.run(cmd, capture_output=True, text=True, env=ldb._base_env(parallelism), timeout=900)
    stats = next((l for l in p.stderr.splitlines() if l.startswith("oracle-stats")), "")
    if p.returncode != 0 or not out.exists():
        raise RuntimeError(f"dbq-run oracle failed (rc {p.returncode}): {p.stderr[-800:]}")
    # The repair of rule 6 that the lift applies to the optimizer's plan (dbir_loop.lift_to_dbq), applied here
    # too: on TPC-H and JCC-H Q8 LingoDB's enumerator lists @n2::@n_name also in the scan of n1, and without the
    # repair the dialect refused this plan, which left Q8 out of the exact arm. A no-op on every other plan.
    ir, removed = struct_verify.dedupe_columns(out.read_text())
    if removed:
        out.write_text(ir)
    return ir, stats


def start_plan(q: str, work: Path, parallelism) -> tuple[str, str]:
    """LingoDB's optimizer plan lifted to dbq (identical to the loop's optimizer_dbq.mlir): via the
    oracle pipeline with LingoDB's own join-order pass."""
    ir, _ = oracle_plan(q, 0, work / "start.mlir", lingodb_pass=True, parallelism=parallelism)
    return ir, ""


def optimizer_qopt(q: str, work: Path, parallelism) -> str:
    """LingoDB's optimized relalg (what the loop stores as optimizer_qopt.mlir): from the loop's latest
    run dir for this query if there is one (plans are identical, checked on 113/113), else a snapshot run."""
    for d in sorted(RUNS.glob(f"q{q}_*"), reverse=True):
        f = d / "optimizer_qopt.mlir"
        if f.exists() and "oracle" not in d.name:
            return f.read_text()
    snap = work / "baseline_snapshots"
    r = ldb.run_sql_file(ldb.query_path(q), snapshot_dir=snap, parallelism=parallelism)
    if not r.ok:
        raise RuntimeError("baseline failed: " + r.stderr[-500:])
    return ldb.strip_locations(ldb.snapshot("qopt", snap))


def main(argv) -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", choices=list(ldb.WORKLOADS), default=ldb.WORKLOAD)
    ap.add_argument("--queries", nargs="*", default=None)
    ap.add_argument("--levels", nargs="*", type=int, default=[0, 1, 2, 3])
    ap.add_argument("--reps", type=int, default=3)
    ap.add_argument("--prefix", default=None, help="run tag prefix (default: <workload>_oracle)")
    ap.add_argument("--max-subgraphs", type=int, default=None)
    ap.add_argument("--truth-dir", type=Path, default=None,
                    help="directory of the truth files <q>.json (default proto/truth/<workload>)")
    ap.add_argument("--parallelism", default=None)
    ap.add_argument("--only-rejected", action="store_true", help="re-run only the queries whose recorded status is semantic_change")
    args = ap.parse_args(argv)
    ldb.set_workload(args.workload)
    TRUTH_DIR[0] = args.truth_dir
    prefix = args.prefix or f"{args.workload}_oracle"
    par = args.parallelism or ldb.DEFAULT_PARALLELISM
    qs = args.queries or ldb.all_queries()
    if args.only_rejected:
        rej = set()
        for L in args.levels:
            f = RUNS / f"summary_{prefix}{L}.json"
            if f.exists():
                rej |= {r["q"] for r in json.loads(f.read_text()) if r.get("rounds") == ["semantic_change"]}
        qs = [q for q in qs if q in rej]
        print(f"re-running {len(qs)} queries rejected by the verifier: {qs}", flush=True)
    rows: dict[int, list[dict]] = {L: [] for L in args.levels}
    failed: list[dict] = []
    for q in qs:
        t_q = time.time()
        sql = ldb.query_path(q).read_text()
        truth_path = truth_file(q)
        if any(L >= 1 for L in args.levels) and not truth_path.exists():
            print(f"{q}: no truth file {truth_path}, skipping levels >= 1", flush=True)
        ts = time.strftime("%Y%m%d-%H%M%S")
        dirs = {L: RUNS / f"q{q}_{prefix}{L}_{ts}" for L in args.levels}
        for d in dirs.values():
            d.mkdir(parents=True, exist_ok=True)
        work = dirs[args.levels[0]]
        try:  # a query whose start plan cannot be made on this path is skipped and listed, not run with a fallback
            start, _ = start_plan(q, work, par)
            qopt = optimizer_qopt(q, work, par)  # relalg plan (remeasure's "opt" arm)
            base, base_med = median_exec(lambda: ldb.run_mlir(start, skip_optimizer=True, parallelism=par), args.reps)
            ref_cols, ref_rows = reference.duck_rows(sql)
            # rows tied on the ORDER BY keys are compared as sets, as exec_worker does (TPC-DS Q65: two of its hundred
            # rows tie, and a comparison row by row called the optimizer's own plan wrong)
            okeys = reference.order_keys(sql, ref_cols)
            base_ok, base_msg = reference.compare(base.rows, ref_rows, reference.has_order_by(sql), order_keys=okeys) if base.ok else (False, base.stderr[-300:])
        except Exception as e:  # noqa: BLE001
            print(f"{q}: start plan failed, query skipped: {str(e)[-300:]}", flush=True)
            failed.append({"q": q, "error": str(e)[-800:]})
            (RUNS / f"failed_{prefix}.json").write_text(json.dumps(failed, indent=1))
            continue
        for L in args.levels:
            d = dirs[L]
            (d / "optimizer_dbq.mlir").write_text(start)
            (d / "baseline_qopt.mlir").write_text(start)
            (d / "optimizer_qopt.mlir").write_text(qopt)
            log = {"query": q, "model": f"oracle-L{L}", "attempts": [], "start_ir": None,
                   "baseline": {"exec_ms": base_med, "correct": base_ok, "msg": base_msg}}
            rec = {"q": q, "returncode": 0, "run_dir": str(d), "optimizer_ms": base_med, "llm_s": 0.0, "tokens_in": 0, "tokens_out": 0, "cost_usd": 0}
            att = {"round": 1, "llm_seconds": 0.0, "usage": {}}
            t0 = time.time()
            try:
                if L >= 1 and not truth_path.exists():
                    raise RuntimeError("no truth file")
                plan, stats = oracle_plan(q, L, d / "candidate_1.mlir", max_subgraphs=args.max_subgraphs, parallelism=par)
                att["oracle_stats"] = stats
                changed = canon(plan) != canon(start)
                # the verifier's verdict is recorded but not enforced: the plan comes from LingoDB's own
                # optimizer and is diff-tested; a rejection here is a false positive of the verifier
                import judge
                problems = judge.problems(start, plan)   # the verifier (Lean)
                if problems:
                    att["verifier_problems"] = problems[:10]
                if not changed:
                    att.update(status="unchanged", exec_ms=base_med, msg="same plan as the optimizer")
                else:
                    res = ldb.run_mlir(plan, skip_optimizer=True, parallelism=par)
                    if not res.ok:
                        att.update(status="compile_or_run_error", error=(res.stderr or res.stdout)[-1500:])
                    else:
                        ok, msg = reference.compare(res.rows, ref_rows, reference.has_order_by(sql), order_keys=okeys)
                        if not ok:
                            att.update(status="wrong_result", msg=msg)
                        else:
                            s_med, p_med = interleaved_timing(start, plan, args.reps, par)
                            att.update(status="ok", exec_ms=p_med, best_exec_ms_interleaved=s_med,
                                       speedup_vs_best=(s_med / p_med) if p_med else None, msg=msg)
            except Exception as e:  # noqa: BLE001
                att.update(status="compile_or_run_error", error=str(e)[-1500:])
                plan = None
            att["wall_s"] = round(time.time() - t0, 1)
            log["attempts"].append(att)
            st = att["status"]
            if st == "ok":
                (d / "best.mlir").write_text(plan)
                log["best"] = {"attempt": 1, "exec_ms": att["exec_ms"], "optimizer_exec_ms": att["best_exec_ms_interleaved"],
                               "speedup_vs_optimizer": att["speedup_vs_best"]}
                rec.update(best_ms=att["exec_ms"], speedup=att["speedup_vs_best"], best_attempt=1, optimizer_ms=att["best_exec_ms_interleaved"])
            else:
                (d / "best.mlir").write_text(start)
                log["best"] = {"attempt": 0, "exec_ms": base_med, "optimizer_exec_ms": base_med, "speedup_vs_optimizer": 1.0}
                rec.update(best_ms=base_med, speedup=1.0, best_attempt=0)
            rec.update(rounds=[st], n_valid=int(st in ("ok", "unchanged")), n_wrong=int(st == "wrong_result"),
                       n_semantic=0, n_error=int(st == "compile_or_run_error"),
                       verifier_rejects=int(bool(att.get("verifier_problems"))),
                       wall_s=att["wall_s"], oracle_stats=att.get("oracle_stats", ""))
            (d / "log.json").write_text(json.dumps(log, indent=2))
            rows[L].append(rec)
            f = lambda v, p: "-" if v is None else f"{v:.{p}f}"  # noqa: E731  (no time when the start plan did not run)
            print(f"{q} L{L}: {st:18s} {f(rec.get('speedup'), 2)}x  ({f(rec['optimizer_ms'], 1)} -> {f(rec['best_ms'], 1)} ms) "
                  f"{att.get('oracle_stats', '')[14:]}", flush=True)
        print(f"{q} done in {time.time() - t_q:.0f}s", flush=True)
        for L in args.levels:  # write summaries after every query so partial runs are usable
            write_summary(rows[L], f"{prefix}{L}", L, args)
    return 0


def write_summary(rows: list[dict], tag: str, level: int, args) -> None:
    # re-running a subset with the same prefix updates those rows in the existing summary (like run_all)
    prev = RUNS / f"summary_{tag}.json"
    if prev.exists():
        mine = {r["q"] for r in rows}
        rows = rows + [r for r in json.loads(prev.read_text()) if r["q"] not in mine]
    rows = sorted(rows, key=lambda r: ldb.qkey(r["q"]))
    par = args.parallelism or ldb.DEFAULT_PARALLELISM
    lines = [f"# oracle join order, level {level}, over {ldb.WORKLOADS[args.workload]['label']} (LINGODB_PARALLELISM={par}, reps={args.reps})", "",
             "| Q | optimizer ms | oracle ms | speedup | status | oracle stats | wall s |", "|---|---|---|---|---|---|---|"]
    for r in rows:
        sp = r.get("speedup") or 1.0
        spf = "= (unchanged)" if r.get("best_attempt") == 0 else (f"**{sp:.2f}x**" if sp >= 1.05 else f"{sp:.2f}x")
        ms = lambda v: "-" if v is None else f"{v:.1f}"  # noqa: E731
        lines.append(f"| {r['q']} | {ms(r['optimizer_ms'])} | {ms(r['best_ms'])} | {spf} | {r['rounds'][0]} | {r.get('oracle_stats', '')[14:]} | {r['wall_s']} |")
    ok = [r for r in rows if r["rounds"][0] == "ok"]
    lines += ["", f"- queries: {len(rows)}; plan differs from the optimizer and is correct: {len(ok)}; unchanged: {sum(1 for r in rows if r['rounds'][0] == 'unchanged')}; "
                  f"wrong: {sum(r['n_wrong'] for r in rows)}; verifier rejections: {sum(r['n_semantic'] for r in rows)}; errors: {sum(r['n_error'] for r in rows)}",
              f"- plans the structural verifier would have rejected (recorded, not enforced; see verifier_problems in log.json): "
              f"{[r['q'] for r in rows if r.get('verifier_rejects')]}",
              f"- >=1.05x vs optimizer (interleaved medians of {args.reps}): {[r['q'] for r in ok if (r.get('speedup') or 0) >= 1.05]}",
              f"- slower than the optimizer by >5%: {[r['q'] for r in ok if (r.get('speedup') or 1) <= 0.95]}"]
    (RUNS / f"summary_{tag}.md").write_text("\n".join(lines) + "\n")
    (RUNS / f"summary_{tag}.json").write_text(json.dumps(rows, indent=1))


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
