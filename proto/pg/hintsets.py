#!/usr/bin/env python3
"""A baseline on the same engine: the best hint set of Bao's family, per query, chosen by executing them.

Bao (Marcus et al., SIGMOD 2021, section 5.1) steers PostgreSQL's optimizer with "a family of 48 hint sets, which each
use some subset of the join operators {hash join, merge join, loop join} and some subset of the scan operators
{sequential, index, index only}". The 48 are not listed there. Here every subset that keeps at least one join method
and one scan method is tried: 7 x 7 = 49 hint sets, a family that contains Bao's. A hint set turns planner flags off
(`enable_hashjoin`, `enable_mergejoin`, `enable_nestloop`, `enable_seqscan`, `enable_indexscan`, `enable_indexonlyscan`);
PostgreSQL then plans the query itself under them. No learned model is involved: the choice is the best of all of
them by measured time, an upper bound of what a hint-set selector can reach on these queries.

For every query:
  1. PostgreSQL's own plan: one untimed execution, then three, compared with DuckDB's rows.
  2. Every hint set planned (EXPLAIN only) and grouped by the plan it gives (pg_engine.Pg.signature): one execution per
     distinct plan. A hint set that gives PostgreSQL's own plan is not executed again.
  3. Each distinct plan executed once, compared with DuckDB's rows, stopped after max(--floor, --factor x the best time
     so far) seconds (a plan slower than that cannot be the best).
  4. The three fastest that beat the own plan executed twice more; the best by the median of its three times. If none
     beats the own plan, the own plan is the choice.
Writes OUT/q<Q>/optimizer_dbq.mlir (PostgreSQL's own plan: pg_engine.NATIVE), OUT/q<Q>/best.mlir (the chosen hint
set, or NATIVE), OUT/q<Q>/hints.json (every hint set: its plan group, time or status), OUT/summary.json.
The directory is an arm for proto/retime_set.py.

    python proto/pg/hintsets.py --workload job --out proto/runs/pg/hints_job_e7 [--queries 1a 2a] [--floor 0.5 --factor 2]
"""
from __future__ import annotations

import argparse
import itertools
import json
import platform
import statistics
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
for p in (HERE.parent, HERE.parent / "duck", HERE):
    sys.path.insert(0, str(p))

JOINS = ("enable_hashjoin", "enable_mergejoin", "enable_nestloop")
SCANS = ("enable_seqscan", "enable_indexscan", "enable_indexonlyscan")


def family() -> list[tuple[str, ...]]:
    """The flags turned off by every hint set: all subsets of the join flags and of the scan flags that leave at least
    one of each on (the first one, nothing off, is PostgreSQL's own planner)."""
    out = []
    for j in range(len(JOINS)):
        for js in itertools.combinations(JOINS, j):
            for s in range(len(SCANS)):
                for ss in itertools.combinations(SCANS, s):
                    out.append(tuple(js + ss))
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", default="job")
    ap.add_argument("--queries", nargs="*")
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--floor", type=float, default=0.5, help="seconds an execution may always take")
    ap.add_argument("--factor", type=float, default=2.0, help="an execution is stopped after this factor of the best time so far")
    ap.add_argument("--serial", action="store_true", help="no parallel workers")
    ap.add_argument("--own-ms", type=float, default=None, help="PostgreSQL's own plan's time, measured before (probe.py --once, rows\n"
                    "compared there); its plan is then not executed here: for a query whose own plan runs for many minutes")
    ap.add_argument("--cap", type=float, default=None, help="seconds any one execution may take at most")
    a = ap.parse_args()
    import ldb
    import pg_engine as E
    ldb.set_workload(a.workload)
    eng = E.Pg(parallel=not a.serial)
    fam = family()
    assert len(fam) == 49, len(fam)
    qs = a.queries or ldb.all_queries()
    a.out.mkdir(parents=True, exist_ok=True)
    t_start, rows = time.time(), []
    for q in qs:
        d = a.out / f"q{q}"
        d.mkdir(exist_ok=True)
        (d / "optimizer_dbq.mlir").write_text(E.NATIVE)
        r: dict = {"q": q}
        rows.append(r)
        ref = eng.reference_rows(q)
        if a.own_ms is None:
            eng.run(q, None)                                     # untimed: the tables come into the buffer pool
            own = eng.run(q, None, reps=3, check_rows=ref)
        else:
            own = {"ok": True, "times": [a.own_ms], "given": True}
        if not own.get("ok"):
            r["status"] = f"PostgreSQL's own plan failed: {own.get('error') or own.get('msg')}"[:300]
            (d / "best.mlir").write_text(E.NATIVE)
            print(f"[{q}] {r['status']}", flush=True)
            continue
        own_ms = statistics.median(own["times"])
        groups: dict[str, list[tuple[str, ...]]] = {}
        for flags in fam:
            groups.setdefault(eng.signature(q, flags), []).append(flags)
        own_sig = eng.signature(q, ())
        best = own_ms
        tried = []
        for sig, members in groups.items():
            flags = min(members, key=len)                        # the group's hint set with the fewest flags off
            g = {"flags": list(flags), "members": len(members), "own_plan": sig == own_sig}
            tried.append(g)
            if sig == own_sig:
                g.update(status="ok", ms=own_ms)
                continue
            limit = max(a.floor, a.factor * best / 1e3)
            limit = min(limit, a.cap) if a.cap else limit
            x = eng.run(q, E.hint_text(flags), reps=1, check_rows=ref, timeout=limit)
            if x.get("times"):
                g.update(status="ok" if x["ok"] else "wrong_result", ms=x["times"][0], msg=str(x.get("msg", ""))[:120], methods=x.get("methods"))
                if x["ok"]:
                    best = min(best, x["times"][0])
            else:
                g.update(status="timeout" if "timeout" in str(x.get("error")) else "failed", error=str(x.get("error"))[:200], limit_s=limit)
        # the three fastest that beat the own plan: two more executions each, the best by the median of three
        cands = sorted((g for g in tried if g["status"] == "ok" and not g["own_plan"] and g["ms"] < own_ms), key=lambda g: g["ms"])[:3]
        for g in cands:
            x = eng.run(q, E.hint_text(g["flags"]), reps=2, check_rows=ref, timeout=min(max(a.floor, a.factor * own_ms / 1e3), a.cap or float("inf")))
            g["times"] = [g["ms"]] + (x.get("times") or [])
            g["median_ms"] = statistics.median(g["times"]) if x.get("ok") else None
        cands = [g for g in cands if g.get("median_ms") is not None and g["median_ms"] < own_ms]
        choice = min(cands, key=lambda g: g["median_ms"]) if cands else None
        (d / "best.mlir").write_text(E.hint_text(choice["flags"]) if choice else E.NATIVE)
        st = [g["status"] for g in tried]
        r.update(status="ok", own_ms=own_ms, own_times=own["times"], own_given=bool(own.get("given")), cap_s=a.cap, distinct_plans=len(groups), executed=sum(1 for g in tried if not g["own_plan"]),
                 wrong=st.count("wrong_result"), timeouts=st.count("timeout"), failed=st.count("failed"),
                 choice=choice["flags"] if choice else None, choice_ms=choice["median_ms"] if choice else own_ms,
                 own_over_choice=own_ms / (choice["median_ms"] if choice else own_ms))
        (d / "hints.json").write_text(json.dumps({"q": q, "own_ms": own_ms, "groups": tried}, indent=1))
        won = f"{','.join(choice['flags'])} {choice['median_ms']:.1f} ms" if choice else "the own plan"
        print(f"[{q}] own {own_ms:.1f} ms | {len(groups)} distinct plans of 49 hint sets, {r['executed']} executed "
              f"({r['timeouts']} stopped, {r['wrong']} wrong) | best: {won}", flush=True)
        (a.out / "summary.json").write_text(json.dumps({"rows": rows}, indent=1))
    ok = [r for r in rows if r.get("status") == "ok"]
    summary = {"workload": a.workload, "host": platform.node(), "postgresql": eng.version, "parallel": not a.serial, "family": len(fam),
               "floor_s": a.floor, "factor": a.factor, "seconds": time.time() - t_start, "queries": len(rows), "ok": len(ok),
               "with_a_better_hint_set": sum(1 for r in ok if r["choice"]), "executed": sum(r["executed"] for r in ok),
               "wrong_result": sum(r["wrong"] for r in ok), "timeouts": sum(r["timeouts"] for r in ok), "failed": sum(r["failed"] for r in ok),
               "geomean_own_over_choice_single_session": statistics.geometric_mean([r["own_over_choice"] for r in ok]) if ok else None}
    (a.out / "summary.json").write_text(json.dumps({"summary": summary, "rows": rows}, indent=1))
    print(json.dumps(summary, indent=1))
    return 1 if summary["wrong_result"] else 0


if __name__ == "__main__":
    sys.exit(main())
