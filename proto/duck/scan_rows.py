#!/usr/bin/env python3
"""How many rows the scans of a plan return: DuckDB's own plan, its arrangement imposed the default way, and imposed
with projections between the joins (`dbq_estimates`).

DuckDB passes filters at run time from the build side of a join into the scans of its probe side, so a scan may return
far fewer rows than its restrictions leave. This script executes every lifted query with a block once per form with
DuckDB's profiler on and adds up the rows its table scans return (one execution each, after one untimed execution).

    python proto/duck/scan_rows.py OUT.json job jobc secedgar [--threads 12]
"""
from __future__ import annotations

import argparse
import json
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import engine  # noqa: E402
import ldb  # noqa: E402


def scan_rows(node: dict) -> int:
    own = 0
    if "SCAN" in str(node.get("type") or node.get("name") or "").upper() and "TABLE" in str(node.get("type") or node.get("name") or "").upper():
        own = int(node.get("intermediate_rows") or node.get("operator_cardinality") or 0)
    return own + sum(scan_rows(ch) for ch in node.get("children", []))


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("out", type=Path)
    ap.add_argument("workloads", nargs="+")
    ap.add_argument("--threads", type=int, default=12)
    ap.add_argument("--queries", nargs="*")
    a = ap.parse_args()
    out: dict = {"duckdb": engine.VERSION, "threads": a.threads}
    prof = Path(tempfile.mkdtemp()) / "profile.json"
    for w in a.workloads:
        ldb.set_workload(w)
        eng = engine.Duck(threads=a.threads)
        c = eng.con
        rows, tot = {}, {"queries": 0, "native": 0, "imposed": 0, "imposed_estimates": 0, "more_imposed": 0, "more_estimates": 0}
        for q in (a.queries or ldb.all_queries()):
            try:
                ir = eng.lift(q)
            except engine.Refused:
                continue
            tree, _ = eng.lower(q, ir)
            if not tree:
                continue
            sql = eng.sql_of(q)
            ref = c.execute(sql).fetchall()
            r = {}
            for name, disabled, est in (("native", None, False), ("imposed", engine.KEEP, False), ("imposed_estimates", engine.KEEP_EST, True)):
                try:
                    if disabled is not None:
                        c.execute(f"SET disabled_optimizers = '{disabled}'")
                        c.execute(f"SET dbq_estimates = {'true' if est else 'false'}")
                        c.execute(f"SET dbq_tree = '{tree}'")
                    c.execute("PRAGMA enable_profiling = 'json'")
                    c.execute(f"PRAGMA profiling_output = '{prof}'")
                    got = c.execute(sql).fetchall()
                    c.execute("PRAGMA disable_profiling")
                    d = json.loads(prof.read_text())
                    r[name] = sum(scan_rows(x) for x in d.get("operator", [d]))
                    if sorted(map(repr, got)) != sorted(map(repr, ref)):
                        r[name + "_other_rows"] = True
                finally:
                    c.execute("PRAGMA disable_profiling")
                    c.execute("SET dbq_tree = ''")
                    c.execute("SET dbq_estimates = false")
                    c.execute("SET disabled_optimizers = ''")
            rows[q] = r
            tot["queries"] += 1
            for k in ("native", "imposed", "imposed_estimates"):
                tot[k] += r[k]
            tot["more_imposed"] += r["imposed"] > 1.1 * r["native"]
            tot["more_estimates"] += r["imposed_estimates"] > 1.1 * r["native"]
        out[w] = {"total": tot, "rows": rows}
        print(w, tot, flush=True)
        c.close()
    a.out.write_text(json.dumps(out, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main())
