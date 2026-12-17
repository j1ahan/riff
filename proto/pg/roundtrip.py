#!/usr/bin/env python3
"""PostgreSQL under the schedule layer: the audit of the engine side (proto/pg/pg_engine.py), per query.

  lift       PostgreSQL's own plan read into the plan text; it passes the check against itself, its key equalities
             are those of the plan, and it lowers to the join order PostgreSQL reports for its own plan
  identity   that join order given back as advice: reported as matched, same arrangement; with --run, executed, and
             its rows are those of the reference engine (DuckDB over the database this one was copied from), as are
             the rows of PostgreSQL's own plan
  schedule   the plan's own complete schedule applied to it gives the same arrangement
  random     --random K arrangements drawn at random among the trees the key equalities allow, each with random
             sides, written as schedules, applied, checked, lowered to advice: matched and kept; with --run, executed
             under a time limit and compared with the reference rows

    python proto/pg/roundtrip.py --workload job --out DIR [--random 3] [--run] [--reps 3] [--serial]

Without --run nothing is executed (planning only).
"""
from __future__ import annotations

import argparse
import json
import math
import platform
import random
import statistics
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
for p in (HERE.parent, HERE.parent / "ir2", HERE.parent / "duck", HERE):
    sys.path.insert(0, str(p))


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


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", default="job")
    ap.add_argument("--queries", nargs="*")
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--random", type=int, default=3)
    ap.add_argument("--run", action="store_true", help="execute (without it: planning only)")
    ap.add_argument("--reps", type=int, default=3)
    ap.add_argument("--serial", action="store_true", help="no parallel workers (max_parallel_workers_per_gather = 0)")
    ap.add_argument("--timeout", type=float, default=20.0, help="seconds an execution of a random arrangement may take (or 50 times PostgreSQL's own time, if that is more)")
    ap.add_argument("--limit-factor", type=float, default=50.0, help="the factor of that limit (50 for JOB's queries; less for queries that take seconds)")
    ap.add_argument("--seed", type=int, default=1130)
    args = ap.parse_args()
    import judge
    import ldb
    import pg_engine as E
    from plan import Plan
    from schedule import ScheduleError, apply, schedule_of
    ldb.set_workload(args.workload)
    eng = E.Pg(parallel=not args.serial)
    qs = args.queries or ldb.all_queries()
    args.out.mkdir(parents=True, exist_ok=True)
    rng = random.Random(args.seed)
    rows_out, t_start = [], time.time()
    for q in qs:
        r: dict = {"q": q}
        rows_out.append(r)
        try:
            ir = eng.lift(q)
        except (E.Refused, Exception) as e:  # noqa: BLE001
            r["lift"] = f"{type(e).__name__}: {e}"[:300]
            print(f"[{q}] not lifted: {r['lift'][:150]}", flush=True)
            continue
        r["lift"] = "ok"
        (args.out / f"q{q}").mkdir(exist_ok=True)
        (args.out / f"q{q}" / "optimizer_dbq.mlir").write_text(ir)
        d = eng.description(q)
        sql, aliases = eng.sql_of(q), [lf["alias"] for lf in d["leaves"]]
        plan = Plan(ir)
        regs = [x for x in plan.regions if x.tree.kind != "leaf"]
        r["blocks"], r["leaves"] = len(regs), sum(len(x.leaf_names()) for x in regs)
        r["advice"] = eng.advice_of(d["idents"], d["arrangement"]) if regs else ""
        gen = [ln for ln in d["generated"].splitlines() if ln.startswith("JOIN_ORDER")]
        # one item per block; PostgreSQL also writes one for a join that is no inner join, which is not ours to order
        r["advice_as_generated"] = all(x in gen for x in r["advice"].splitlines())
        r["join_orders_generated"] = len(gen)
        r["estimates_from_serial_plan"] = d.get("estimates_from_serial_plan")
        try:
            again, _ = apply(ir, schedule_of(plan, complete=True))
            r["schedule"] = "ok" if eng.lower(q, again) == eng.lower(q, ir) else "another arrangement"
        except (ScheduleError, E.Refused) as e:
            r["schedule"] = f"failed: {e}"[:300]
        ref = None
        if args.run:
            ref = eng.reference_rows(q)
            eng.run(q, None)                               # untimed: the tables come into the buffer pool
            nat, ide, bad = [], [], None
            for _ in range(args.reps):                     # interleaved: PostgreSQL's own plan, its join order given back
                a = eng.run(q, None, check_rows=ref)
                b = eng.run(q, ir, check_rows=ref) if regs else a
                if not a.get("ok") or not b.get("ok"):
                    bad = ("own plan: " if not a.get("ok") else "identity: ") + str((a if not a.get("ok") else b).get("error") or (a if not a.get("ok") else b).get("msg"))
                    break
                nat.append(a["times"][0]); ide.append(b["times"][0])
                r["own_methods"], r["identity_methods"] = a.get("methods"), b.get("methods")
            r["identity"] = "ok" if bad is None else f"failed: {bad}"[:300]
            if bad is None:
                r["native_ms"], r["identity_ms"] = statistics.median(nat), statistics.median(ide)
        elif regs:
            g = eng.describe(sql, d["arrangement"], aliases, d["idents"])
            r["identity"] = "ok" if g.get("ok") and g.get("imposed") and g.get("arrangement") == d["arrangement"] else f"failed: {str(g.get('error') or g.get('feedback'))}"[:300]
        else:
            r["identity"] = "ok"
        r["random"] = []
        limit = max(args.timeout, args.limit_factor * r.get("native_ms", 0) / 1e3)
        for _ in range(args.random if regs else 0):
            text = "\n".join(random_tree(plan, reg, rng) for reg in regs)
            c: dict = {"schedule": text}
            r["random"].append(c)
            try:
                cand, _ = apply(ir, text, check=False)
                why = judge.problems(ir, cand)          # the verifier (Lean), as in the tuning loop
                if why:
                    c["status"] = "rejected"; c["error"] = why[0][:200]
                    continue
                tree, _ = eng.lower(q, cand)
            except (ScheduleError, E.Refused) as e:
                c["status"] = "refused"; c["error"] = str(e)[:200]
                continue
            c["advice"] = eng.advice_of(d["idents"], tree)
            if args.run:
                x = eng.run(q, cand, check_rows=ref, timeout=limit)
                if x.get("times"):
                    c["status"] = "ok" if x["ok"] else "wrong_result"
                    c["ms"], c["msg"], c["methods"] = x["times"][0], x.get("msg", "")[:200], x.get("methods")
                else:
                    c["status"] = "timeout" if "timeout" in str(x.get("error")) else "failed"
                    c["error"] = str(x.get("error"))[:400]
            else:
                g = eng.describe(sql, tree, aliases, d["idents"])
                kept = g.get("ok") and g.get("imposed") and g.get("arrangement") == tree
                c["status"] = "ok" if kept else "failed"
                if not kept:
                    c["error"] = str(g.get("error") or {"feedback": g.get("feedback"), "disabled": g.get("disabled"), "planned": g.get("arrangement"), "asked": tree})[:400]
        st = [c["status"] for c in r["random"]]
        print(f"[{q}] {r['leaves']} leaves | identity {r['identity'][:60]}" + (f" {r['native_ms']:.1f} -> {r['identity_ms']:.1f} ms" if "native_ms" in r else "")
              + f" | schedule {r['schedule'][:30]} | random {' '.join(st)}", flush=True)
        (args.out / "roundtrip.json").write_text(json.dumps({"rows": rows_out}, indent=1, default=str))
    ok = [r for r in rows_out if r.get("identity") == "ok"]
    ratio = [r["native_ms"] / r["identity_ms"] for r in ok if "native_ms" in r]
    rnd = [c for r in rows_out for c in r.get("random", [])]
    try:      # Linux; elsewhere what the platform module knows
        cpu = next((ln.split(":", 1)[1].strip() for ln in open("/proc/cpuinfo") if ln.startswith("model name")), platform.processor())
    except OSError:
        cpu = platform.processor() or platform.machine()
    summary = {
        "host": platform.node(), "cpu": cpu, "postgresql": eng.version, "parallel": not args.serial, "executed": args.run, "workload": args.workload,
        "seconds": time.time() - t_start, "queries": len(rows_out), "lifted": sum(r.get("lift") == "ok" for r in rows_out),
        "not_lifted": {r["q"]: r["lift"] for r in rows_out if r.get("lift") != "ok"},
        "advice_as_generated": sum(bool(r.get("advice_as_generated")) for r in rows_out),
        "estimates_from_serial_plan": sum(bool(r.get("estimates_from_serial_plan")) for r in rows_out),
        "identity_kept" + ("_and_same_rows" if args.run else ""): len(ok),
        "identity_failed": {r["q"]: r["identity"] for r in rows_out if r.get("lift") == "ok" and r.get("identity") != "ok"},
        "schedule_round_trip": sum(r.get("schedule") == "ok" for r in rows_out),
        "native_over_identity_geomean": math.exp(sum(math.log(x) for x in ratio) / len(ratio)) if ratio else None,
        "native_total_ms": sum(r["native_ms"] for r in ok if "native_ms" in r), "identity_total_ms": sum(r["identity_ms"] for r in ok if "identity_ms" in r),
        "random": {s: sum(c["status"] == s for c in rnd) for s in ("ok", "wrong_result", "timeout", "failed", "refused")},
    }
    (args.out / "roundtrip.json").write_text(json.dumps({"summary": summary, "rows": rows_out}, indent=1, default=str))
    print(json.dumps(summary, indent=1))
    if not ok:   # no query was lifted and run back: nothing was checked, which is not a success
        print("roundtrip: no query was checked", file=sys.stderr)
        return 1
    return 0 if summary["random"]["wrong_result"] == 0 and not summary["identity_failed"] else 1


if __name__ == "__main__":
    sys.exit(main())
