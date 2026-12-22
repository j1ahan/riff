#!/usr/bin/env python3
"""Which TPC-DS queries LingoDB's side offers to a tuner, and why the others are not offered.

For every query of the workload (the queries on which LingoDB and DuckDB agree, proto/tpcds_setup.py):

  lift       the optimizer's plan as a dbq plan (dbq-opt --relalg-to-dbq). A set operation, a window function and a
             mark join are fences (dbq.fence: LingoDB's operator, unchanged, in the body); a relalg operator left at
             the top level of the plan means the plan is not lifted.
  gate       the gate on the plan against itself (proto/judge.py): a plan it does not translate cannot be tuned.
  run        the lifted plan, lowered and executed: the rows of DuckDB.
  identity   the complete schedule of the plan applied to the plan (proto/ir2/schedule.py): accepted by the gate, the
             rows of DuckDB.
  random     --random N plans of proto/random_search.py (a join tree with build sides, an order of restrictions, a
             build side), each judged by the gate; the accepted ones are executed and compared with DuckDB.

    python proto/tpcds_cover.py --workload tpcds --out proto/runs/tpcds_cover_sf1 [--random 2] [--parallelism 4]
Output: OUT/cover.json (one record per query), OUT/usable.txt (the queries with a lifted plan the gate translates and
whose lifted plan and identity schedule return DuckDB's rows), OUT/q<Q>.mlir (the lifted plans).
"""
from __future__ import annotations

import argparse
import json
import platform
import random
import re
import sys
import tempfile
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE / "ir2"))
import judge  # noqa: E402
import ldb  # noqa: E402
import reference  # noqa: E402

_TOP = re.compile(r"^    (?:%\d+(?::\d+)? = )?([a-z_]+\.[a-z_]+)\b", re.M)     # an operator of the plan (not of a region)
_INNER = re.compile(r"dbq\.fence [^\n]*\n\s*%\d+ = relalg\.(\w+)")              # the operator in the body of a fence


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", default="tpcds")
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--queries", nargs="*", default=None)
    ap.add_argument("--random", type=int, default=2)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--parallelism", default="4")
    args = ap.parse_args()
    ldb.set_workload(args.workload)
    from dbir_loop import lift_to_dbq
    from plan import Plan
    from schedule import ScheduleError, apply, schedule_of
    import random_search as rs
    import patch as pt
    out = args.out if args.out.is_absolute() else ldb.ROOT / args.out
    out.mkdir(parents=True, exist_ok=True)
    records, rng = [], random.Random(args.seed)

    def same(res, sql, ref) -> str:
        if not res.ok:
            return "fails: " + ((res.stderr or res.stdout).strip().splitlines() or ["no output"])[-1][:160]
        ok, msg = reference.compare(res.rows, ref[1], reference.has_order_by(sql), order_keys=reference.order_keys(sql, ref[0]))
        return "same" if ok else "differs: " + msg[:160]

    src = ldb.ROOT / "lingo-db" / "resources" / "sql" / "tpcds"       # a query named with --queries may not be published yet
    for q in args.queries or ldb.all_queries():
        qfile = ldb.query_path(q) if ldb.query_path(q).exists() else src / f"{q}.sql"
        sql = qfile.read_text()
        r: dict = {"q": q}
        records.append(r)
        snap = Path(tempfile.mkdtemp(prefix="tpcds_cover_"))
        res = ldb.run_sql_file(qfile, snapshot_dir=snap, parallelism=args.parallelism)
        if not res.ok:
            r["why"] = "LingoDB does not run the query"
            continue
        ref = reference.duck_rows(sql)
        try:
            ir = ldb.strip_locations(lift_to_dbq(ldb.snapshot("qopt", snap)))
        except RuntimeError as e:
            r["why"] = "the lift fails: " + str(e)[-200:]
            continue
        (out / f"q{q}.mlir").write_text(ir)
        tops = Counter(_TOP.findall(ir))
        r["fences"] = dict(Counter(_INNER.findall(ir))) if "dbq.fence" in tops else {}
        left = sorted(k for k in tops if not k.startswith("dbq."))
        if left:
            r["why"] = "not lifted: " + ", ".join(left)
            continue
        problems = judge.problems(ir, ir)
        if problems:
            r["why"] = "the gate does not translate the plan: " + problems[0][:200]
            continue
        r["run"] = same(ldb.run_mlir(ir, parallelism=args.parallelism), sql, ref)
        try:
            ident, _ = apply(ir, schedule_of(Plan(ir), complete=True))
            p = judge.problems(ir, ident)
            r["identity"] = "rejected by the gate: " + p[0][:160] if p else same(ldb.run_mlir(ident, parallelism=args.parallelism), sql, ref)
        except (ScheduleError, Exception) as e:  # noqa: BLE001  (recorded: a plan the schedule layer cannot read is not offered)
            r["identity"] = f"schedule: {type(e).__name__}: {str(e)[:160]}"
        if r["run"] != "same" or r["identity"] != "same":
            r["why"] = "run: " + r["run"] if r["run"] != "same" else "identity schedule: " + r["identity"]
            continue
        c = Counter()
        for _ in range(args.random * 20):
            if c["drawn"] >= args.random:
                break
            kind, fn, _w = rng.choices(rs.SAMPLERS, weights=[w for _, _, w in rs.SAMPLERS])[0]
            d = fn(ir, rng)
            if d is None:
                continue
            try:
                cand, _ = pt.apply(ir, d)
            except pt.PatchError:
                c["not applied"] += 1
                continue
            ok, cand = rs.reprint_dbq(cand)
            if not ok or cand == ir:
                continue
            c["drawn"] += 1
            if judge.problems(ir, cand):
                c["rejected by the gate"] += 1
                continue
            v = same(ldb.run_mlir(cand, parallelism=args.parallelism), sql, ref)
            c["accepted: " + v.split(":")[0]] += 1
            if v != "same":
                r.setdefault("wrong", []).append({"directive": d, "outcome": v})
                (out / f"q{q}.wrong{len(r['wrong'])}.mlir").write_text(cand)
        r["random"] = dict(c)
        print(q, json.dumps({k: v for k, v in r.items() if k != "q"})[:230], flush=True)
        continue
    for r in records:
        if "why" in r:
            print(r["q"], "OUT:", r["why"][:200], flush=True)
    usable = [r["q"] for r in records if "why" not in r]
    total = Counter()
    for r in records:
        total.update(r.get("random", {}))
    why = Counter(re.split(r": ", r["why"])[0] for r in records if "why" in r)
    summary = {"host": platform.node(), "workload": args.workload, "gate": judge.NAME, "queries": len(records), "usable": len(usable),
               "usable with a fence": sum(1 for r in records if "why" not in r and r.get("fences")),
               "not usable": dict(why), "random plans": dict(total), "records": records}
    (out / "cover.json").write_text(json.dumps(summary, indent=1))
    (out / "usable.txt").write_text(" ".join(usable) + "\n")
    print(json.dumps({k: v for k, v in summary.items() if k != "records"}, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main())
