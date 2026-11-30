#!/usr/bin/env python3
"""A digest of every table of a DuckDB reference database, to compare two loads of the same data on two machines.

    python proto/data_digest.py data/job_ref.duckdb [more.duckdb ...] [--threads 1] [--out FILE.json]

Per table: the number of rows and two aggregates over DuckDB's hash of the whole row (xor and sum), which do not
depend on the order of the rows. Two databases with the same digests hold the same multiset of rows per table, as
far as a 64-bit hash tells; the hash function belongs to the DuckDB version, so the version is printed and two
digests are comparable only for the same version. Read-only.
"""
import argparse, json, sys, time
from pathlib import Path
import duckdb


def digest(path: Path, threads: int) -> dict:
    con = duckdb.connect(str(path), read_only=True)
    con.execute(f"set threads={threads}")
    out = {}
    for (t,) in con.execute("select table_name from duckdb_tables() where not internal order by table_name").fetchall():
        t0 = time.time()
        n, x, s = con.execute(f'select count(*), bit_xor(h), sum(h::hugeint) from (select hash(r) as h from "{t}" r)').fetchone()
        out[t] = {"rows": n, "xor": str(x), "sum": str(s), "seconds": round(time.time() - t0, 1)}
    con.close()
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("db", nargs="+", type=Path)
    ap.add_argument("--threads", type=int, default=1)
    ap.add_argument("--out", type=Path)
    a = ap.parse_args()
    res = {"duckdb": duckdb.__version__, "databases": {}}
    for p in a.db:
        d = digest(p, a.threads)
        res["databases"][p.name] = d
        print(f"{p.name}: {len(d)} tables, {sum(v['rows'] for v in d.values()):,} rows, {sum(v['seconds'] for v in d.values()):.0f} s", flush=True)
    if a.out:
        a.out.write_text(json.dumps(res, indent=1))
    else:
        print(json.dumps(res))
    return 0


if __name__ == "__main__":
    sys.exit(main())
