#!/usr/bin/env python3
"""The fallback rule of the main table: after the last round, the plan a loop kept is compared with the engine's own
plan by the loop's own acceptance rule, and the engine's own plan stays unless the kept plan is faster.

    python proto/fallback_test.py --engine duckdb|datafusion|postgres|lingodb --loop proto/runs/device/ir2_<tag> \
        --session proto/runs/device/<session> --local-rpc DIR [--queries ...] [--pair-reps 3]

For every query with q<Q>/best.mlir in --loop: one untimed execution of each of the two plans, then the worker's
time_pair (the engine's own plan and the kept plan alternately, --pair-reps pairs, medians), exactly as the loop
accepts a candidate: the kept plan stays if it takes less than ACCEPT (97%) of the time of the engine's own plan; else,
or if either plan fails, the query keeps the engine's own plan. The decision comes from this measurement alone, never
from the timing session (which is the test set). The session is reused: a query that keeps the engine's own plan takes
the time of the session's start arm (the engine's own plan) for both of its times.

The engine's own plan is the worker's marker for a plan with nothing imposed (DuckDB, DataFusion, PostgreSQL: the same
marker the session's start arm runs) or, on LingoDB, the loop's start plan q<Q>/optimizer_dbq.mlir, which the loop
tunes only when it lowers back to the optimizer's module character for character; a kept plan equal to it is the
engine's own plan and is not timed.

Writes <session>/fallback.json after every query (a rerun skips the queries already decided):
    {"own": [...], "kept": [...], "pairs": {q: {"own_ms", "kept_ms", "ratio", "decision", ...}}, "accept": 0.97, ...}
"""
from __future__ import annotations

import argparse
import json
import platform
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE / "device"))
from dbir_loop import canon  # noqa: E402
from remote_rpc import Remote  # noqa: E402

ACCEPT = 0.97          # the loop's rule (proto/device/wide_loop.py ACCEPT, used by proto/ir2/loop.py)
NATIVE = {"duckdb": "// duckdb-native\n", "datafusion": "// datafusion-native\n", "postgres": "// postgres-native\n"}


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
    ap.add_argument("--engine", required=True, choices=("duckdb", "datafusion", "postgres", "lingodb"))
    ap.add_argument("--loop", type=Path, required=True, help="the loop's run directory (q<Q>/best.mlir)")
    ap.add_argument("--session", type=Path, required=True, help="the cell's timing session: fallback.json is written there")
    ap.add_argument("--local-rpc", type=Path, required=True)
    ap.add_argument("--queries", nargs="*", default=None)
    ap.add_argument("--pair-reps", type=int, default=3)
    ap.add_argument("--timeout", type=float, default=7200.0, help="seconds an rpc call may take")
    ap.add_argument("--min-limit", type=float, default=60.0,
                    help="lower bound in seconds on the time one execution may take; raise it for a loop directory "
                         "without log.json (proto/ir2/round_bests.py) whose engine plan takes more than a minute")
    args = ap.parse_args()
    if not args.session.is_dir():
        print(f"no session {args.session}", file=sys.stderr)
        return 1
    out = args.session / "fallback.json"
    res = json.loads(out.read_text()) if out.exists() else {}
    pairs: dict = res.get("pairs", {})
    qs = sorted(d.name[1:] for d in args.loop.glob("q*") if (d / "best.mlir").is_file())
    if args.queries:
        qs = [q for q in qs if q in set(args.queries)]
    rpc = Remote(local_dir=args.local_rpc)
    ping = rpc.call("ping", timeout=600)
    print("worker:", ping, flush=True)
    t0 = time.time()

    def save() -> None:
        own = sorted(q for q, p in pairs.items() if p["decision"] == "own")
        kept = sorted(q for q, p in pairs.items() if p["decision"] == "kept")
        out.write_text(json.dumps({"own": own, "kept": kept, "pairs": pairs, "accept": ACCEPT, "pair_reps": args.pair_reps,
                                   "engine": args.engine, "loop": str(args.loop), "host": platform.node(), "cpu": cpu_model(),
                                   "worker": ping, "seconds": round(time.time() - t0, 1) + res.get("seconds", 0.0)}, indent=1))

    for q in qs:
        if q in pairs:
            continue
        d = args.loop / f"q{q}"
        kept = (d / "best.mlir").read_text()
        if args.engine == "lingodb":
            own = (d / "optimizer_dbq.mlir").read_text()
            if canon(own) == canon(kept):
                pairs[q] = {"decision": "own", "why": "the loop kept the engine's own plan"}
                save()
                print(f"[{q}] the engine's own plan was kept: own", flush=True)
                continue
        else:
            own = NATIVE[args.engine]
        log = json.loads((d / "log.json").read_text()) if (d / "log.json").exists() else {}
        ref_ms = max([x for x in (log.get("native_ms"), log.get("baseline_ms"), (log.get("final") or {}).get("best_ms")) if x] or [1000.0])
        limit = max(args.min_limit, 20 * ref_ms / 1e3)        # seconds one execution may take (the loop's candidates get max(30 s, 20x))
        for ir in (own, kept):                       # one untimed execution of each plan
            rpc.call("run", q=q, ir=ir, reps=1, track=False, exec_timeout=limit, timeout=args.timeout)
        tp = rpc.call("time_pair", q=q, ir_a=own, ir_b=kept, reps=args.pair_reps, exec_timeout=limit, timeout=args.timeout)
        if not tp.get("ok"):
            why = json.dumps({k: (v.get("error") or v.get("msg") or "")[:200] for k, v in tp.items() if isinstance(v, dict)})[:400]
            pairs[q] = {"decision": "own", "why": "a plan failed: " + why}
        else:
            a, b = tp["a_ms"], tp["b_ms"]
            pairs[q] = {"own_ms": a, "kept_ms": b, "ratio": a / b if b else None, "decision": "kept" if b < a * ACCEPT else "own"}
        save()
        p = pairs[q]
        print(f"[{q}] own {p.get('own_ms', float('nan')):.1f} ms, kept {p.get('kept_ms', float('nan')):.1f} ms -> {p['decision']}"
              + (f" ({p['why'][:120]})" if "why" in p else ""), flush=True)
    save()
    r = json.loads(out.read_text())
    print(f"fallback: {len(r['kept'])} kept, {len(r['own'])} keep the engine's own plan, of {len(pairs)} queries -> {out}", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
