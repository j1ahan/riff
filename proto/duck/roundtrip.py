#!/usr/bin/env python3
"""The round trip of the DuckDB engine side over a workload, and arrangements it did not choose.

Per query:
  lift       DuckDB's plan as plan text; the text passes the checker against itself, its key equalities are those of
             the query, and it lowers to the arrangement DuckDB reported (engine.check_lift).
  rows       the rows of DuckDB's own plan, compared with the rows of another DuckDB (--ref-rows, written by
             `ref_rows` in the reference environment: the DuckDB all earlier results were compared with).
  identity   DuckDB's arrangement imposed through the interface: DuckDB keeps it, the rows are the same; timed beside
             DuckDB's own execution, interleaved.
  schedule   the plan's complete schedule, applied to the plan, gives the same arrangement.
  random     --random K arrangements drawn at random among the trees the key equalities allow, each with random build
             sides: written as a `tree` line, applied, checked, lowered, executed with a timeout, rows compared.

    DBIR_WORKLOAD=job python proto/duck/roundtrip.py ref_rows OUT.json          # in the reference environment
    python proto/duck/roundtrip.py run --workload job --out DIR [--ref-rows OUT.json --random 3 --threads 12]
"""
from __future__ import annotations

import argparse
import json
import math
import os
import platform
import random
import re
import statistics
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
sys.path.insert(0, str(HERE.parent / "ir2"))


def norm(rows) -> list[list[str]]:
    return [[repr(v) for v in r] for r in rows]


_NUMBER = re.compile(r"^(?:Decimal\('(?P<d>[-+0-9.eE]+)'\)|(?P<f>[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?))$")


def same_rows(a: list[list[str]] | None, b: list[list[str]] | None, tol: float = 1e-9) -> bool:
    """Two results as `norm` writes them. Numbers are compared up to a relative `tol`: a sum of doubles depends on the
    order in which threads add it up, in one DuckDB as between two."""
    if a is None or b is None or len(a) != len(b):
        return False
    for ra, rb in zip(a, b):
        if len(ra) != len(rb):
            return False
        for x, y in zip(ra, rb):
            if x == y:
                continue
            mx, my = _NUMBER.match(x), _NUMBER.match(y)
            if not mx or not my:
                return False
            fx, fy = float(mx.group("d") or mx.group("f")), float(my.group("d") or my.group("f"))
            if abs(fx - fy) > tol * max(1.0, abs(fx), abs(fy)):
                return False
    return True


def ref_rows(out: Path) -> int:
    import duckdb
    import ldb
    import reference
    ldb.set_workload(os.environ.get("DBIR_WORKLOAD", "job"))
    con = duckdb.connect(str(ldb.REF_DB), read_only=True)
    d = {q: norm(con.execute(reference.for_duckdb(ldb.query_path(q).read_text())).fetchall()) for q in ldb.all_queries()}
    out.write_text(json.dumps({"duckdb": duckdb.__version__, "workload": ldb.WORKLOAD, "rows": d}))
    print(f"{len(d)} queries, DuckDB {duckdb.__version__} -> {out}")
    return 0


def random_tree(plan, reg, rng: random.Random) -> str:
    from schedule import Keys
    keys = Keys(plan, reg)
    comps = [(lf.name, set(plan.avail(lf.op))) for lf in reg.tree.leaves()]
    while len(comps) > 1:
        pairs = [(i, j) for i in range(len(comps)) for j in range(i + 1, len(comps))
                 if any(c & comps[i][1] and c & comps[j][1] for c in keys.classes)]
        i, j = rng.choice(pairs)
        a, b = (comps[i], comps[j]) if rng.random() < 0.5 else (comps[j], comps[i])
        text = f"({a[0]} {b[0]}" + (" : build=right" if rng.random() < 0.5 else "") + ")"
        comps = [c for k, c in enumerate(comps) if k not in (i, j)] + [(text, a[1] | b[1])]
    return "tree " + comps[0][0]


def run(args) -> int:
    import engine
    import judge
    import ldb
    from plan import Plan
    from schedule import ScheduleError, apply, schedule_of
    ldb.set_workload(args.workload)
    eng = engine.Duck(threads=args.threads, memory_limit=args.memory_limit)
    other = json.loads(args.ref_rows.read_text()) if args.ref_rows else None
    qs = args.queries or ldb.all_queries()
    args.out.mkdir(parents=True, exist_ok=True)
    rng = random.Random(args.seed)
    rows_out, t_start = [], time.time()
    for q in qs:
        r: dict = {"q": q}
        rows_out.append(r)
        try:
            ir = eng.lift(q)
        except (engine.Refused, Exception) as e:  # noqa: BLE001
            r["lift"] = f"{type(e).__name__}: {e}"[:300]
            print(f"[{q}] not lifted: {r['lift'][:150]}", flush=True)
            continue
        r["lift"] = "ok"
        (args.out / f"q{q}").mkdir(exist_ok=True)
        (args.out / f"q{q}" / "optimizer_dbq.mlir").write_text(ir)
        plan = Plan(ir)
        regs = [x for x in plan.regions if x.tree.kind != "leaf"]   # the blocks; none: nothing to arrange
        r["blocks"], r["leaves"] = len(regs), sum(len(x.leaf_names()) for x in regs)
        eng.run(q, None)                                   # untimed: the tables come into the buffer pool
        ref = eng.reference_rows(q)
        if other is not None:
            r["rows_as_reference_duckdb"] = same_rows(norm(ref), other["rows"].get(q))
        nat, ide, bad = [], [], None
        for _ in range(args.reps):                         # interleaved: DuckDB's own execution, its arrangement imposed
            a = eng.run(q, None)
            b = eng.run(q, ir, check_rows=ref)
            if not b.get("ok"):
                bad = b.get("error") or b.get("msg")
                break
            nat.append(a["times"][0]); ide.append(b["times"][0])
            r["planned_again"] = r.get("planned_again", 0) + (b.get("planned_again") or 0)
            if "outside_same" in b:
                r["outside_same"] = b["outside_same"]
        r["identity"] = "ok" if bad is None else f"failed: {bad}"[:300]
        if regs:   # imposed the second way (projections between the joins, join ordering on): kept, same rows
            b = eng.run(q, engine.ESTIMATES + ir, check_rows=ref)
            r["identity_estimates"] = "ok" if b.get("ok") else f"failed: {b.get('error') or b.get('msg')}"[:300]
        if bad is None:
            r["native_ms"], r["identity_ms"] = statistics.median(nat), statistics.median(ide)
        try:
            again, _ = apply(ir, schedule_of(plan, complete=True))
            r["schedule"] = "ok" if eng.lower(q, again) == eng.lower(q, ir) else "another arrangement"
        except (ScheduleError, engine.Refused) as e:
            r["schedule"] = f"failed: {e}"[:300]
        r["random"] = []
        limit = max(args.timeout, 50 * r.get("native_ms", 0) / 1e3)
        for k in range(args.random if regs else 0):
            text = "\n".join(random_tree(plan, reg, rng) for reg in regs)
            c: dict = {"schedule": text}
            r["random"].append(c)
            try:
                cand, _ = apply(ir, text, check=False)
                why = judge.problems(ir, cand)          # the verifier (Lean), as in the tuning loop
                if why:
                    c["status"] = "rejected"; c["error"] = why[0][:200]
                    continue
            except ScheduleError as e:
                c["status"] = "refused"; c["error"] = str(e)[:200]
                continue
            x = eng.run(q, cand, check_rows=ref, timeout=limit)
            if x.get("times"):
                c["status"] = "ok" if x["ok"] else "wrong_result"
                c["ms"] = x["times"][0]
                c["msg"] = x.get("msg", "")[:200]
            else:
                c["status"] = "timeout" if "timeout" in str(x.get("error")) else "failed"
                c["error"] = str(x.get("error"))[:300]
        st = [c["status"] for c in r["random"]]
        print(f"[{q}] {r['leaves']} leaves | identity {r['identity'][:40]}" + (f" {r['native_ms']:.1f} -> {r['identity_ms']:.1f} ms" if bad is None else "")
              + f" | schedule {r['schedule'][:30]} | random {' '.join(st)}"
              + (f" | rows as the reference DuckDB: {r['rows_as_reference_duckdb']}" if other is not None else ""), flush=True)
        (args.out / "roundtrip.json").write_text(json.dumps({"rows": rows_out}, indent=1))
    ok = [r for r in rows_out if r.get("identity") == "ok"]
    ratio = [r["native_ms"] / r["identity_ms"] for r in ok]
    rnd = [c for r in rows_out for c in r.get("random", [])]
    try:      # Linux; elsewhere what the platform module knows
        cpu = next((ln.split(":", 1)[1].strip() for ln in open("/proc/cpuinfo") if ln.startswith("model name")), platform.processor())
    except OSError:
        cpu = platform.processor() or platform.machine()
    summary = {
        "host": platform.node(), "cpu": cpu, "duckdb": engine.VERSION, "threads": args.threads, "workload": args.workload, "seconds": time.time() - t_start,
        "queries": len(rows_out), "lifted": sum(r.get("lift") == "ok" for r in rows_out),
        "not_lifted": {r["q"]: r["lift"] for r in rows_out if r.get("lift") != "ok"},
        "blocks": {str(k): sum(r.get("blocks") == k for r in rows_out if r.get("lift") == "ok") for k in sorted({r.get("blocks") for r in rows_out if r.get("lift") == "ok"})},
        "outside_joins_not_as_native": [r["q"] for r in rows_out if r.get("outside_same") is False],
        "identity_estimates_kept_and_same_rows": sum(r.get("identity_estimates") == "ok" for r in rows_out),
        "identity_estimates_failed": {r["q"]: r["identity_estimates"] for r in rows_out if r.get("identity_estimates") not in (None, "ok")},
        "identity_kept_and_same_rows": len(ok), "identity_failed": {r["q"]: r["identity"] for r in rows_out if r.get("lift") == "ok" and r.get("identity") != "ok"},
        "schedule_round_trip": sum(r.get("schedule") == "ok" for r in rows_out),
        "rows_as_reference_duckdb": (sum(bool(r.get("rows_as_reference_duckdb")) for r in rows_out) if other is not None else None),
        "reference_duckdb": other["duckdb"] if other is not None else None,
        "executions_planned_again": sum(r.get("planned_again", 0) for r in rows_out),
        "native_over_identity_geomean": math.exp(sum(math.log(x) for x in ratio) / len(ratio)) if ratio else None,
        "native_over_identity_beyond_5pct": [sum(x > 1.05 for x in ratio), sum(x < 1 / 1.05 for x in ratio)],
        "native_total_ms": sum(r["native_ms"] for r in ok), "identity_total_ms": sum(r["identity_ms"] for r in ok),
        "random": {s: sum(c["status"] == s for c in rnd) for s in ("ok", "wrong_result", "timeout", "failed", "refused")},
    }
    (args.out / "roundtrip.json").write_text(json.dumps({"summary": summary, "rows": rows_out}, indent=1))
    print(json.dumps(summary, indent=1))
    return 0 if summary["random"]["wrong_result"] == 0 and not summary["identity_failed"] else 1


def main() -> int:
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)
    a = sub.add_parser("ref_rows")
    a.add_argument("out", type=Path)
    b = sub.add_parser("run")
    b.add_argument("--workload", default="job")
    b.add_argument("--out", type=Path, required=True)
    b.add_argument("--ref-rows", type=Path, default=None)
    b.add_argument("--queries", nargs="*")
    b.add_argument("--threads", type=int, default=12)
    b.add_argument("--memory-limit", default=None)
    b.add_argument("--reps", type=int, default=5)
    b.add_argument("--random", type=int, default=3)
    b.add_argument("--timeout", type=float, default=20.0, help="seconds an execution of a random arrangement may take (or 50 times DuckDB's own time, if that is more)")
    b.add_argument("--seed", type=int, default=1129)
    args = ap.parse_args()
    return ref_rows(args.out) if args.cmd == "ref_rows" else run(args)


if __name__ == "__main__":
    sys.exit(main())
