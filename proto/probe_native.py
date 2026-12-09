#!/usr/bin/env python3
"""Does the engine's own plan of a query finish within the limit of the main table (ten minutes)?

A query whose own plan does not finish within the limit on an engine is not tuned on that engine and counts with the
engine's own plan (Section 6). This probe executes the own plan once per query with the limit:

  duckdb, datafusion, postgres   through the engine's worker (--local-rpc): the worker's `sweep` with the marker of a
                                 plan with nothing imposed, as the timing sessions run it, and exec_timeout = the limit
  lingodb                        run-sql of the query on this machine's database (proto/ldb.py, --parallelism)

    python proto/probe_native.py --engine duckdb --workload jcch10 --queries 21 --local-rpc ~/dbq/rpc_duck --out FILE.json
    python proto/probe_native.py --engine lingodb --workload jcch10 --queries 21 --parallelism 8 --out FILE.json

Writes {"limit_s", "engine", "workload", "queries": {q: {"ok", "ms" | "error"}}}; the exit status is 0.
"""
from __future__ import annotations

import argparse
import json
import subprocess
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE / "device"))
import ldb  # noqa: E402

NATIVE = {"duckdb": "// duckdb-native\n", "datafusion": "// datafusion-native\n", "postgres": "// postgres-native\n"}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--engine", required=True, choices=("duckdb", "datafusion", "postgres", "lingodb"))
    ap.add_argument("--workload", required=True)
    ap.add_argument("--queries", nargs="+", required=True)
    ap.add_argument("--local-rpc", type=Path, default=None)
    ap.add_argument("--parallelism", default="8")
    ap.add_argument("--limit", type=float, default=600.0, help="seconds")
    ap.add_argument("--out", type=Path, required=True)
    a = ap.parse_args()
    ldb.set_workload(a.workload)
    res: dict = {}
    if a.engine == "lingodb":
        for q in a.queries:
            t0 = time.time()
            try:
                r = ldb.run_sql_file(ldb.query_path(q), parallelism=a.parallelism)    # ldb._run stops it after 600 s
                res[q] = {"ok": bool(r.ok), "ms": (time.time() - t0) * 1e3} if r.ok else {"ok": False, "error": (r.stderr or r.stdout)[-300:]}
            except subprocess.TimeoutExpired:
                res[q] = {"ok": False, "error": f"no result within {a.limit:.0f} s"}
            print(f"[{q}] {res[q]}", flush=True)
    else:
        from remote_rpc import Remote
        if a.local_rpc is None:
            sys.exit("--local-rpc is needed for this engine")
        rpc = Remote(local_dir=a.local_rpc)
        print("worker:", rpc.call("ping", timeout=600), flush=True)
        for q in a.queries:
            sw = rpc.call("sweep", q=q, plans=[NATIVE[a.engine]], reps=1, budget=0, exec_timeout=a.limit, timeout=a.limit + 600)
            r = (sw.get("results") or [{}])[0]
            res[q] = {"ok": bool(r.get("ok")), "ms": r.get("ms")} if r.get("ok") else {"ok": False, "error": str(r.get("error") or sw)[-300:]}
            print(f"[{q}] {res[q]}", flush=True)
    a.out.parent.mkdir(parents=True, exist_ok=True)
    a.out.write_text(json.dumps({"limit_s": a.limit, "engine": a.engine, "workload": a.workload, "queries": res}, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main())
