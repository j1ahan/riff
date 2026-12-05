#!/usr/bin/env python3
"""The Parquet files DataFusion reads: one file per table, written by DuckDB from the reference database of a
workload (the database every engine's results are compared with), so that DataFusion reads the same values.

    python proto/df/setup.py export --workload job          -> data/job-parquet/<table>.parquet
    python proto/df/setup.py check --workload job           rows per table: Parquet (pyarrow metadata) against DuckDB

DBPlanBench registers one Parquet file per table in the same way (modal_controller/db_base.py). Files that exist are
kept (delete the directory to write them again).
"""
from __future__ import annotations

import argparse
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
for p in (HERE.parent, HERE.parent / "ir2", HERE.parent / "duck", HERE):
    sys.path.insert(0, str(p))


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("cmd", choices=("export", "check"))
    ap.add_argument("--workload", required=True)
    ap.add_argument("--threads", type=int, default=4)
    ap.add_argument("--memory", default="8GB")
    a = ap.parse_args()
    import duckdb
    import ldb
    ldb.set_workload(a.workload)
    from df_engine import data_dir
    out = data_dir(a.workload)
    out.mkdir(parents=True, exist_ok=True)
    con = duckdb.connect(str(ldb.REF_DB), read_only=True, config={"threads": a.threads, "memory_limit": a.memory})
    tables = [t for (t,) in con.execute("select table_name from duckdb_tables() order by 1").fetchall()]
    t0, bad = time.time(), 0
    for t in tables:
        f = out / f"{t}.parquet"
        if a.cmd == "export":
            if not f.exists():
                tmp = out / f"{t}.parquet.tmp"
                con.execute(f"COPY (SELECT * FROM \"{t}\") TO '{tmp}' (FORMAT PARQUET)")
                tmp.rename(f)
        else:
            import pyarrow.parquet as pq
            n, m = con.execute(f'select count(*) from "{t}"').fetchone()[0], pq.ParquetFile(f).metadata.num_rows if f.exists() else None
            bad += n != m
            print(f"{t}: {n} rows in DuckDB, {m} in Parquet" + ("" if n == m else "  <-- differs"))
    print(f"{a.cmd} {a.workload}: {len(tables)} tables in {out}, {time.time() - t0:.0f} s" + (f", {bad} differ" if a.cmd == "check" else ""))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
