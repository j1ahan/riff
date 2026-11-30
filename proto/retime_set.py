#!/usr/bin/env python3
"""Recorded plans of several runs timed again in one session, interleaved, on the machine this runs on.

    .venv/bin/python proto/retime_set.py --start proto/runs/device/wide_haiku_job_ws \
        --arm loop=proto/runs/device/wide_haiku_job_ws --arm order=proto/runs/device/compose_job_b520_idx \
        --out proto/runs/device/retime_job_<host> --local-rpc <worker rpc dir> [--reps 5] [--aa]

For every query of the start run (q*/optimizer_dbq.mlir) the plans are: the start plan, with --aa the start plan a
second time (same plan against itself: the noise of the session), and one plan per arm. An arm is NAME=DIR; its plan
of a query is DIR/q<Q>/best.mlir (a loop's run) or the entry plans.order of DIR/q<Q>.json (a compose.py run).
NAME=DIR@start takes DIR/q<Q>/optimizer_dbq.mlir instead: the start plan of another run (another machine's optimizer
plan, when its estimates come from another sample). An arm without a plan for the query, or whose plan is the start
plan, is not executed and counts as the start plan.
The worker (`time_set`) executes the start plan `--warmup` times untimed, then the distinct plans round by round,
`--reps` rounds, and compares every execution's result with DuckDB. Writes retime_set.json (per query and plan: median and every time, or the failure) and summary.md.
The exit status is 1 if any plan returned another result than DuckDB.
"""
from __future__ import annotations

import argparse
import json
import platform
import statistics
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parent / "device"))
from dbir_loop import canon  # noqa: E402
from remote_rpc import Remote  # noqa: E402


def arm_plan(d: Path, q: str) -> str | None:
    if d.name.endswith("@start"):
        f = d.with_name(d.name[:-len("@start")]) / f"q{q}" / "optimizer_dbq.mlir"
        return f.read_text() if f.exists() else None
    f = d / f"q{q}" / "best.mlir"
    if f.exists():
        return f.read_text()
    f = d / f"q{q}.json"
    if f.exists():
        return (json.loads(f.read_text()).get("plans") or {}).get("order")
    return None


def cpu_model() -> str:
    try:
        for line in open("/proc/cpuinfo"):
            if line.startswith("model name"):
                return line.split(":", 1)[1].strip()
    except OSError:
        pass
    return platform.processor()


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--start", type=Path, required=True)
    ap.add_argument("--arm", action="append", default=[], help="NAME=DIR, several")
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--reps", type=int, default=5)
    ap.add_argument("--aa", action="store_true")
    ap.add_argument("--warmup", type=int, default=1, help="untimed executions of the start plan before the rounds")
    ap.add_argument("--exec-timeout", type=float, default=600)
    ap.add_argument("--local-rpc", type=Path, required=True)
    ap.add_argument("--queries", nargs="*", default=None)
    args = ap.parse_args()
    arms = [(a.split("=", 1)[0], Path(a.split("=", 1)[1])) for a in args.arm]
    rpc = Remote(local_dir=args.local_rpc)
    ping = rpc.call("ping", poll=0.2)
    print("worker:", ping, flush=True)
    qs = args.queries or sorted((p.name[1:] for p in args.start.glob("q*") if (p / "optimizer_dbq.mlir").exists()),
                                key=lambda s: (int("".join(ch for ch in s if ch.isdigit()) or 0), s))
    args.out.mkdir(parents=True, exist_ok=True)
    rows, wrong = [], 0
    for q in qs:
        start = (args.start / f"q{q}" / "optimizer_dbq.mlir").read_text()
        plans, names = [start], ["start"]          # distinct plans, and for each the names that share it
        slot = {"start": 0}
        if args.aa:
            plans.append(start); names.append("start_again"); slot["start_again"] = 1
        for name, d in arms:
            ir = arm_plan(d, q)
            if ir is None or canon(ir) == canon(start):
                slot[name] = 0
                continue
            same = next((i for i, p in enumerate(plans) if i > 0 and canon(p) == canon(ir)), None)
            if same is None:
                plans.append(ir); names.append(name); same = len(plans) - 1
            slot[name] = same
        row = {"q": q, "slot": slot}
        if len(plans) > 1:
            res = rpc.call("time_set", poll=0.2, q=q, plans=plans, reps=args.reps, warmup=args.warmup, exec_timeout=args.exec_timeout)
            if not res.get("ok"):
                row["error"] = str(res)[:600]
                print(f"{q} FAILED {row['error'][:200]}", flush=True)
                rows.append(row)
                continue
            row["plans"] = res["results"]
            wrong += sum(1 for p in res["results"] if p.get("wrong"))
            s = res["results"][0]
            line = [f"start {s['ms']:.1f} ms" if s["ok"] else f"start FAILED {s.get('error', '')[:80]}"]
            for name in slot:
                p = res["results"][slot[name]]
                if name != "start" and slot[name] != 0:
                    line.append(f"{name} {s['ms'] / p['ms']:.2f}x" if p["ok"] and s["ok"] else
                                f"{name} {'WRONG RESULT' if p.get('wrong') else 'failed'} {p.get('error', '')[:80]}")
            print(f"{q}: " + ", ".join(line), flush=True)
        else:
            print(f"{q}: every arm is the start plan", flush=True)
        rows.append(row)
        (args.out / "retime_set.json").write_text(json.dumps({"rows": rows}, indent=1))
    meta = {"host": platform.node(), "cpu": cpu_model(), "worker": ping, "reps": args.reps, "warmup": args.warmup, "start": str(args.start),
            "arms": {n: str(d) for n, d in arms}, "aa": args.aa, "finished": time.strftime("%Y-%m-%dT%H:%M:%S%z"), "wrong_results": wrong}
    (args.out / "retime_set.json").write_text(json.dumps({"meta": meta, "rows": rows}, indent=1))
    L = [f"# {args.out.name}: plans on record timed again, interleaved, {args.reps} rounds ({meta['cpu']}, {meta['host']})", "",
         "| arm | queries | plan differs from start | geo-mean start / arm | faster by 5% | slower by 5% | failed | wrong result |", "|---|---|---|---|---|---|---|---|"]
    for name in (["start_again"] if args.aa else []) + [n for n, _ in arms]:
        ratios, differs, failed, bad = [], 0, 0, 0
        for r in rows:
            if "plans" not in r:
                if "error" in r:
                    failed += 1
                else:
                    ratios.append(1.0)
                continue
            s, p = r["plans"][0], r["plans"][r["slot"][name]]
            if r["slot"][name] == 0:
                if s["ok"]:
                    ratios.append(1.0)
                continue
            differs += 1
            if p.get("wrong"):
                bad += 1
            elif not (p["ok"] and s["ok"]):
                failed += 1
            else:
                ratios.append(s["ms"] / p["ms"])
        g = statistics.geometric_mean(ratios) if ratios else float("nan")
        L.append(f"| {name} | {len(ratios)} | {differs} | {g:.3f}x | {sum(1 for x in ratios if x > 1.05)} | {sum(1 for x in ratios if x < 1 / 1.05)} | {failed} | {bad} |")
    (args.out / "summary.md").write_text("\n".join(L) + "\n")
    print("\n".join(L), flush=True)
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main())
