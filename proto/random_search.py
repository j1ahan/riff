#!/usr/bin/env python3
"""Random-search baseline with the LLM loop's budget: per query, N random decision patches (one directive each,
drawn from the same decision space the LLM edits: join tree + build sides, scan restriction order, a join's build
side), applied to the start plan with proto/patch.py, verified by struct_verify and timed on the execution
worker in one `sweep` request. The best candidate is accepted under the loop's rule (>= `--accept` faster than
the start plan) and re-timed interleaved against the start plan. Reported for the first `--budgets` candidates
(default 3 = the loop's three rounds, and 9 = three times that), so the question "is it the LLM or the
measured feedback" gets a number: random search with the same (and 3x the) number of executions.

    .venv/bin/python proto/random_search.py --workload job --run-dir proto/runs/device/place_job_a40 \
        --out proto/runs/device/random_job_a40 --rpc-dir dbq/rpc [--n 9 --budgets 3 9 --reps 3 --seed 1]

Start plan = <run-dir>/q<q>/optimizer_dbq.mlir (what the LLM saw). Output: <out>/q<q>/{candidates.json,
rand_<k>.mlir}, <out>/summary.{md,json}.
"""
from __future__ import annotations

import argparse
import json
import random
import re
import statistics
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parent / "device"))
import ldb  # noqa: E402
import patch as pt  # noqa: E402
import struct_verify as sv  # noqa: E402
from dbir_loop import reprint_dbq  # noqa: E402
from oracle_tree import connectivity, largest_cluster  # noqa: E402
from remote_rpc import Remote  # noqa: E402


# ---- samplers: each returns a directive line or None when the plan offers nothing of that kind ----
def sample_tree(ir: str, rng: random.Random) -> str | None:
    found = largest_cluster(ir)
    if found is None or len(found[1]) < 3:
        return None
    root, leaves, cluster, defs = found
    avail, links = connectivity(leaves, cluster, defs)
    comps = [(v, set(avail[v])) for v in leaves]   # (expr, available columns)
    while len(comps) > 1:
        pairs = [(i, j) for i in range(len(comps)) for j in range(i + 1, len(comps))
                 if any((l & comps[i][1]) and (l & comps[j][1]) for l in links)]
        if not pairs:
            return None
        i, j = rng.choice(pairs)
        a, b = comps[i], comps[j]
        if rng.random() < 0.5:
            a, b = b, a
        merged = (f"({a[0]} {b[0]} : build = {rng.choice(('left', 'right'))})", a[1] | b[1])
        comps = [c for k, c in enumerate(comps) if k not in (i, j)] + [merged]
    return f"tree {root} = {comps[0][0]}"


def sample_pushdown(ir: str, rng: random.Random) -> str | None:
    scans = []
    for op in sv.parse(ir):
        if op.kind != "scan":
            continue
        span = sv.pushdown_span(op.text)
        if span and len(set(span[2])) >= 2:
            scans.append((op.results[0], span[2]))
    if not scans:
        return None
    name, items = rng.choice(scans)
    order = list(range(1, len(items) + 1))
    for _ in range(20):
        rng.shuffle(order)
        if [items[i - 1] for i in order] != items:
            break
    return f"pushdown {name} [{', '.join(map(str, order))}]"


def sample_build(ir: str, rng: random.Random) -> str | None:
    joins = [op for op in sv.parse(ir) if op.kind == "join" and "strategy = hash" in op.text]
    if not joins:
        return None
    op = rng.choice(joins)
    cur = "right" if "build = right" in op.text else "left"
    return f"set {op.results[0]} build = {'left' if cur == 'right' else 'right'}"


SAMPLERS = [("tree", sample_tree, 0.4), ("pushdown", sample_pushdown, 0.4), ("build", sample_build, 0.2)]


def random_candidates(start_ir: str, n: int, rng: random.Random, max_tries: int = 200):
    """-> [(directive, ir)], distinct verified candidates (re-printed by dbq-opt); and the sampler failures."""
    out, seen, fails = [], {start_ir}, []
    tries = 0
    while len(out) < n and tries < max_tries:
        tries += 1
        kinds = [s for s in SAMPLERS]
        kind, fn, _ = rng.choices(kinds, weights=[w for _, _, w in kinds])[0]
        d = fn(start_ir, rng)
        if d is None:
            continue
        try:
            ir, _ = pt.apply(start_ir, d)
        except pt.PatchError as e:
            fails.append((d, f"patch: {e}")); continue
        ok, ir = reprint_dbq(ir)
        if not ok:
            fails.append((d, "reprint: " + ir[-100:])); continue
        if ir in seen:
            continue
        problems = sv.verify(start_ir, ir)
        if problems:
            fails.append((d, "verify: " + problems[0][:100])); continue
        seen.add(ir); out.append((d, ir))
    return out, fails


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", default=ldb.WORKLOAD, choices=list(ldb.WORKLOADS))
    ap.add_argument("--run-dir", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--queries", nargs="*", default=None)
    ap.add_argument("--n", type=int, default=9)
    ap.add_argument("--budgets", nargs="*", type=int, default=[3, 9])
    ap.add_argument("--reps", type=int, default=3)
    ap.add_argument("--retime-reps", type=int, default=5)
    ap.add_argument("--accept", type=float, default=0.03)
    ap.add_argument("--budget-factor", type=float, default=4.0, help="a candidate slower than this x start on its first run is not repeated")
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--timeout", type=float, default=60.0, help="seconds: a candidate execution longer than this is killed and counted as failed")
    ap.add_argument("--rpc-dir", default="dbq/rpc")
    ap.add_argument("--local-rpc", type=Path, default=None)
    ap.add_argument("--resume", action="store_true", help="keep the queries already in <out>/summary.json and skip them")
    args = ap.parse_args()
    ldb.set_workload(args.workload)
    rpc = Remote(local_dir=args.local_rpc) if args.local_rpc else Remote(rpc_dir=args.rpc_dir)
    print("worker:", rpc.call("ping"), flush=True)
    qs = args.queries or sorted((p.name[1:] for p in args.run_dir.glob("q*") if (p / "optimizer_dbq.mlir").exists()),
                                key=lambda s: (int("".join(ch for ch in s if ch.isdigit()) or 0), s))
    args.out.mkdir(parents=True, exist_ok=True)
    summary = []
    if args.resume and (args.out / "summary.json").exists():
        summary = json.loads((args.out / "summary.json").read_text())
        done = {r["q"] for r in summary}
        qs = [q for q in qs if q not in done]
        print(f"resume: {len(done)} queries kept, {len(qs)} to run", flush=True)
    for q in qs:
        t0 = time.time()
        start = (args.run_dir / f"q{q}" / "optimizer_dbq.mlir").read_text()
        rng = random.Random(f"{args.seed}:{q}")
        cands, fails = random_candidates(start, args.n, rng)
        od = args.out / f"q{q}"; od.mkdir(parents=True, exist_ok=True)
        first = rpc.call("sweep", q=q, plans=[start], reps=args.reps, exec_timeout=args.timeout)
        if not first.get("ok") or not first["results"][0].get("ok"):
            print(f"q{q}: start plan failed: {str(first)[:300]}", flush=True); continue
        start_ms = first["results"][0]["ms"]
        res = rpc.call("sweep", q=q, plans=[ir for _, ir in cands], reps=args.reps,
                       budget=args.budget_factor * start_ms, exec_timeout=args.timeout)
        rows = [{"k": k + 1, "directive": d, **r} for k, ((d, _), r) in enumerate(zip(cands, res["results"]))]
        for k, (_, ir) in enumerate(cands):
            (od / f"rand_{k + 1}.mlir").write_text(ir)
        # a verified candidate whose result differs from the reference is the one thing this run must not hide:
        # it is counted apart from the candidates that did not apply, were rejected, or ran out of time or memory
        wrong = [r for r in rows if not r.get("ok") and re.search(r"differs|mismatch", str(r.get("error", "")))]
        for r in wrong:
            print(f"q{q}: WRONG RESULT from a verified candidate (rand_{r['k']}.mlir): {r['directive'][:160]} -> {r['error'][:160]}", flush=True)
        rec = {"q": q, "start_ms": start_ms, "n_candidates": len(cands), "n_fails": len(fails), "n_wrong": len(wrong),
               "n_exec_failed": sum(1 for r in rows if not r.get("ok")) - len(wrong), "budgets": {}}
        for b in args.budgets:
            pool = [r for r in rows[:b] if r.get("ok")]
            best = min(pool, key=lambda r: r["ms"]) if pool else None
            entry = {"n": min(b, len(rows)), "best_k": best["k"] if best else None, "best_ms": best["ms"] if best else None,
                     "best_directive": best["directive"] if best else None, "accepted": False}
            if best and best["ms"] < start_ms * (1 - args.accept):
                pair = rpc.call("time_pair", q=q, ir_a=start, ir_b=cands[best["k"] - 1][1], reps=args.retime_reps)
                entry.update(accepted=True, retime_start_ms=pair.get("a_ms"), retime_best_ms=pair.get("b_ms"))
            rec["budgets"][str(b)] = entry
        rec["seconds"] = time.time() - t0
        (od / "candidates.json").write_text(json.dumps({"rec": rec, "rows": rows, "fails": fails}, indent=1))
        summary.append(rec)
        print(f"q{q}: start {start_ms:.1f} ms; " + "; ".join(
            f"budget {b}: best {e['best_ms'] and round(e['best_ms'], 1)} ({e['best_directive'] and e['best_directive'][:40]})"
            f"{' accepted ' + str(round(e['retime_start_ms'] / e['retime_best_ms'], 2)) + 'x' if e['accepted'] else ''}"
            for b, e in rec["budgets"].items()) + f" in {rec['seconds']:.0f} s", flush=True)
        write_summary(args, summary)
    n_wrong = sum(r.get("n_wrong", 0) for r in summary)
    print(f"executed candidates with a result different from the reference: {n_wrong}", flush=True)
    return 1 if n_wrong else 0


def write_summary(args, summary):
    (args.out / "summary.json").write_text(json.dumps(summary, indent=1))
    L = [f"# Random search with the loop's budget on {ldb.WORKLOADS[args.workload]['label']} ({args.run_dir}; one random directive per "
         f"candidate, tree 0.4 / pushdown 0.4 / build 0.2; sweep reps={args.reps}, accept >= {args.accept:.0%}, re-time reps={args.retime_reps}, seed {args.seed})", "",
         "| Q | start ms | " + " | ".join(f"best of {b} ms | directive | start / best" for b in args.budgets) + " |",
         "|---|---|" + "---|---|---|" * len(args.budgets)]
    geo = {str(b): [] for b in args.budgets}
    acc = {str(b): 0 for b in args.budgets}
    for r in summary:
        cells = []
        for b in args.budgets:
            e = r["budgets"].get(str(b)) or {}
            if e.get("accepted"):
                ratio = e["retime_start_ms"] / e["retime_best_ms"]
                geo[str(b)].append(ratio); acc[str(b)] += 1
                cells.append(f"{e['retime_best_ms']:.1f} | `{e['best_directive']}` | {ratio:.2f}x")
            else:
                geo[str(b)].append(1.0)
                cells.append(f"{'' if e.get('best_ms') is None else f'{e['best_ms']:.1f}'} | | kept")
        L.append(f"| {r['q']} | {r['start_ms']:.1f} | " + " | ".join(cells) + " |")
    L.append("")
    for b in args.budgets:
        xs = geo[str(b)]
        if xs:
            L.append(f"budget {b}: geo-mean start / accepted over all {len(xs)} (kept = 1.0): {statistics.geometric_mean(xs):.3f}x, "
                     f"accepted {acc[str(b)]}")
    wrong = [(r["q"], r["n_wrong"]) for r in summary if r.get("n_wrong")]
    L += ["", f"**executed and compared with the reference: {sum(int(r['n_candidates']) for r in summary)} candidates; another result: {sum(n for _, n in wrong)}**"
          + (" (" + ", ".join(f"q{q}: {n}" for q, n in wrong) + "; see candidates.json of the query)" if wrong else ""),
          f"stopped by the time or memory limit: {sum(r.get('n_exec_failed', 0) for r in summary)}; "
          f"drawn but not applicable or rejected by the verifier: {sum(int(r['n_fails']) for r in summary)}"]
    (args.out / "summary.md").write_text("\n".join(L) + "\n")


if __name__ == "__main__":
    sys.exit(main())
