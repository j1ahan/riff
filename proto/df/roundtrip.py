#!/usr/bin/env python3
"""DataFusion under the schedule layer: the audit of the engine side (proto/df/df_engine.py, dbq/datafusion), per query.

  lift       DataFusion's own plan read into the plan text; it passes the gate against itself, its key equalities are
             those of the plan, and it lowers to the arrangement read from DataFusion's physical plan. The rules of
             the physical optimizer run one by one here give the plan of DataFusion's own pipeline.
  identity   that arrangement given back: the physical plan DataFusion then makes is its own plan, byte for byte in
             the text DataFusion prints (`same plan`); with --run, executed, and its rows are those of the reference
             engine (DuckDB over the database the Parquet files were written from), as are the rows of DataFusion's
             own plan
  schedule   the plan's own complete schedule applied to it gives the same arrangement
  random     --random K arrangements drawn at random among the trees the key equalities allow, each with random
             sides, written as schedules, applied, judged by the gate against the own plan, lowered; planned (the
             physical plan is made and DataFusion's own check of it passes); with --run, executed under a time
             limit and a memory limit, and compared with the reference rows

    python proto/df/roundtrip.py --workload job --out DIR [--random 3] [--run] [--reps 3] [--threads 12] [--memory-gb 40]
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


def joins_of(physical: str) -> list:
    import re
    out = []
    for ln in physical.splitlines():
        m = re.match(r"( *)(\w*Join\w*): (?:mode=(\w+), )?join_type=(\w+)(?:, on=\[(.*?)\](?:, |$))?", ln)
        if m:
            out.append((len(m.group(1)), m.group(2), m.group(3), m.group(4), len(re.findall(r"\(\S+, \S+\)", m.group(5) or ""))))
    depths = sorted({d for d, *_ in out})
    return [(depths.index(d), *rest) for d, *rest in out]


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", default="job")
    ap.add_argument("--queries", nargs="*")
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--random", type=int, default=3)
    ap.add_argument("--run", action="store_true", help="execute (without it: planning only)")
    ap.add_argument("--reps", type=int, default=3)
    ap.add_argument("--threads", type=int, default=12)
    ap.add_argument("--memory-gb", type=float, default=None)
    ap.add_argument("--timeout", type=float, default=20.0, help="seconds an execution of a random arrangement may take (or --limit-factor times DataFusion's own time, if that is more)")
    ap.add_argument("--limit-factor", type=float, default=50.0)
    ap.add_argument("--seed", type=int, default=1204)
    args = ap.parse_args()
    import df_engine as E
    import judge
    import ldb
    from plan import Plan
    from schedule import ScheduleError, apply, schedule_of
    ldb.set_workload(args.workload)
    eng = E.Df(threads=args.threads, memory_gb=args.memory_gb)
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
        sql = eng.sql_of(q)
        plan = Plan(ir)
        regs = [x for x in plan.regions if x.tree.kind != "leaf"]
        r["blocks"], r["leaves"] = len(regs), sum(len(x.leaf_names()) for x in regs)
        trees, workers = eng.trees(q, ir)
        g = eng.ask(op="explain", sql=sql, threads=workers, trees=trees)
        r["identity_plan"] = "same plan" if g.get("ok") and g["physical"] == d["physical"] else "another plan" if g.get("ok") else f"failed: {g.get('error')}"[:300]
        # the joins alone: every join of the plan in the order DataFusion prints them, with its depth, type, mode and
        # the number of its keys (a plan that differs only in the order of the columns between its joins has the same)
        r["identity_joins"] = "same joins" if g.get("ok") and joins_of(g["physical"]) == joins_of(d["physical"]) else "other joins"
        try:
            again, _ = apply(ir, schedule_of(plan, complete=True))
            r["schedule"] = "ok" if eng.lower(q, again) == eng.lower(q, ir) else "another arrangement"
        except (ScheduleError, E.Refused) as e:
            r["schedule"] = f"failed: {e}"[:300]
        ref = None
        r["identity"] = "ok" if g.get("ok") else r["identity_plan"]
        if args.run:
            ref = eng.reference_rows(q)
            eng.run(q, None)                               # untimed: the files come into the page cache
            nat, ide, bad = [], [], None
            for _ in range(args.reps):                     # interleaved: DataFusion's own plan, its arrangement given back
                a = eng.run(q, None, check_rows=ref)
                b = eng.run(q, ir, check_rows=ref)
                if not a.get("ok") or not b.get("ok"):
                    bad = ("own plan: " if not a.get("ok") else "identity: ") + str((a if not a.get("ok") else b).get("error") or (a if not a.get("ok") else b).get("msg"))
                    break
                nat.append(a["times"][0]); ide.append(b["times"][0])
            r["identity"] = "ok" if bad is None else f"failed: {bad}"[:300]
            if bad is None:
                r["native_ms"], r["identity_ms"] = statistics.median(nat), statistics.median(ide)
        r["random"] = []
        limit = max(args.timeout, args.limit_factor * r.get("native_ms", 0) / 1e3)
        for _ in range(args.random if regs else 0):
            text = "\n".join(random_tree(plan, reg, rng) for reg in regs)
            c: dict = {"schedule": text}
            r["random"].append(c)
            try:
                cand, _ = apply(ir, text, check=False)
                why = judge.problems(ir, cand)
                if why:
                    c["status"] = "rejected"; c["error"] = why[0][:200]
                    continue
                trees, workers = eng.trees(q, cand)
            except (ScheduleError, E.Refused) as e:
                c["status"] = "refused"; c["error"] = str(e)[:200]
                continue
            c["arrangement"] = eng.lower(q, cand)[0]
            if args.run:
                x = eng.run(q, cand, check_rows=ref, timeout=limit)
                if x.get("times"):
                    c["status"] = "ok" if x["ok"] else "wrong_result"
                    c["ms"], c["msg"] = x["times"][0], x.get("msg", "")[:200]
                else:
                    err = str(x.get("error"))
                    c["status"] = "timeout" if "timeout" in err else "memory" if "Resources exhausted" in err else "failed"
                    c["error"] = err[:400]
            else:
                g = eng.ask(op="explain", sql=sql, threads=workers, trees=trees)
                c["status"] = "ok" if g.get("ok") and g.get("kept") else "failed"
                if c["status"] != "ok":
                    c["error"] = str(g.get("error"))[:400]
        st = [c["status"] for c in r["random"]]
        print(f"[{q}] {r['leaves']} leaves | identity {r['identity_plan'][:40]}, {r['identity'][:60]}" + (f" {r['native_ms']:.1f} -> {r['identity_ms']:.1f} ms" if "native_ms" in r else "")
              + f" | schedule {r['schedule'][:30]} | random {' '.join(st)}", flush=True)
        (args.out / "roundtrip.json").write_text(json.dumps({"rows": rows_out}, indent=1, default=str))
    ok = [r for r in rows_out if r.get("identity") == "ok"]
    ratio = [r["native_ms"] / r["identity_ms"] for r in ok if "native_ms" in r]
    rnd = [c for r in rows_out for c in r.get("random", [])]
    try:
        cpu = next((ln.split(":", 1)[1].strip() for ln in open("/proc/cpuinfo") if ln.startswith("model name")), platform.processor())
    except OSError:
        cpu = platform.processor() or platform.machine()
    speed = [r["native_ms"] / c["ms"] for r in rows_out if "native_ms" in r for c in r.get("random", []) if c["status"] == "ok"]
    summary = {
        "host": platform.node(), "cpu": cpu, "datafusion": eng.version, "threads": args.threads, "memory_gb": args.memory_gb, "executed": args.run,
        "workload": args.workload, "gate": judge.NAME, "seconds": time.time() - t_start, "queries": len(rows_out),
        "lifted": sum(r.get("lift") == "ok" for r in rows_out), "not_lifted": {r["q"]: r["lift"] for r in rows_out if r.get("lift") != "ok"},
        "with_a_block": sum(bool(r.get("blocks")) for r in rows_out),
        "identity_same_physical_plan": sum(r.get("identity_plan") == "same plan" for r in rows_out),
        "identity_same_joins": sum(r.get("identity_joins") == "same joins" for r in rows_out),
        "identity_kept" + ("_and_same_rows" if args.run else ""): len(ok),
        "identity_failed": {r["q"]: r["identity"] for r in rows_out if r.get("lift") == "ok" and r.get("identity") != "ok"},
        "schedule_round_trip": sum(r.get("schedule") == "ok" for r in rows_out),
        "native_over_identity_geomean": math.exp(sum(math.log(x) for x in ratio) / len(ratio)) if ratio else None,
        "native_total_ms": sum(r["native_ms"] for r in ok if "native_ms" in r), "identity_total_ms": sum(r["identity_ms"] for r in ok if "identity_ms" in r),
        "random": {s: sum(c["status"] == s for c in rnd) for s in ("ok", "wrong_result", "timeout", "memory", "failed", "refused", "rejected")},
        "random_speed_geomean": math.exp(sum(math.log(x) for x in speed) / len(speed)) if speed else None,
        "random_faster_than_own_by_5_percent": sum(x > 1.05 for x in speed),
        "engine_restarts": eng.restarts,     # after every run out of time or memory (df_engine.Df.restart)
    }
    (args.out / "roundtrip.json").write_text(json.dumps({"summary": summary, "rows": rows_out}, indent=1, default=str))
    print(json.dumps(summary, indent=1))
    eng.close()
    return 0 if summary["random"]["wrong_result"] == 0 and not summary["identity_failed"] else 1


if __name__ == "__main__":
    sys.exit(main())
