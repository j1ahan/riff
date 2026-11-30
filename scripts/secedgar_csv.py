"""SEC-EDGAR canonical parquet (GenDB-V make_canonical.py output: sub, num, tag, pre) -> CSV files for LingoDB's
`copy ... csv escape '"'` (comma, double-quote quoting, empty field = NULL) and the DuckDB reference database.

    python scripts/secedgar_csv.py <canon-dir> <csv-dir> [<ref.duckdb>]
Also prints the maximum text length per column (the varchar bounds of scripts/secedgar_init.sql must cover them).
"""
import sys
from pathlib import Path

import pyarrow as pa
import pyarrow.compute as pc
import pyarrow.csv as pcsv
import pyarrow.parquet as pq

canon, out = Path(sys.argv[1]), Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)
for t in ("sub", "num", "tag", "pre"):
    table = pq.read_table(canon / f"{t}.parquet")
    for c in table.schema:
        if pa.types.is_string(c.type):
            print(f"{t}.{c.name}: max {pc.max(pc.binary_length(table[c.name])).as_py()} bytes, nulls {table[c.name].null_count}")
    pcsv.write_csv(table, out / f"{t}.csv", write_options=pcsv.WriteOptions(include_header=False, quoting_style="needed"))
    print(t, table.num_rows, "rows ->", out / f"{t}.csv", (out / f"{t}.csv").stat().st_size, "bytes", flush=True)
if len(sys.argv) > 3:
    import duckdb
    con = duckdb.connect(sys.argv[3])
    for t in ("sub", "num", "tag", "pre"):
        con.execute(f"create table {t} as select * from read_parquet('{canon / (t + '.parquet')}')")
        print("duckdb", t, con.execute(f"select count(*) from {t}").fetchone()[0], flush=True)
    con.close()
