"""Reproduce the two DataFusion first-join cardinalities in Section 6.4.

Run .venv/bin/python -B proto/jobc_first_join.py [--write] with the JOB Parquet
data. The two joins follow optimizer_dbq.mlir and best.mlir in
proto/runs/device/ir2_haiku_jobc_df_cf1/q24. Count join output rows before
the next join, including only filters already applied on those inputs.
"""
import argparse
from pathlib import Path

import duckdb

from paper_paths import NUMS


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()
    data = Path(__file__).resolve().parents[1] / "data/job-parquet"
    with duckdb.connect() as db:
        for table in ("cast_info", "movie_companies", "keyword", "movie_keyword"):
            db.read_parquet(str(data / f"{table}.parquet")).create_view(table)
        reference = db.execute("""
            SELECT count(*) FROM movie_companies mc
            JOIN cast_info ci ON mc.movie_id = ci.movie_id
        """).fetchone()[0]
        tuned = db.execute("""
            SELECT count(*) FROM keyword k
            JOIN movie_keyword mk ON k.id = mk.keyword_id
            WHERE k.keyword = 'character-name-in-title'
        """).fetchone()[0]
    print(f"JOB-Complex Query 24, first join: {reference:,} -> {tuned:,} rows")
    begin = "% >>> JOB-Complex Query 24 (proto/jobc_first_join.py)"
    end = "% <<< JOB-Complex Query 24"
    block = "\n".join((
        begin,
        rf"\newcommand{{\NPortDfFirstRefM}}{{{reference / 1e6:.1f}\xspace}}",
        rf"\newcommand{{\NPortDfFirstTuned}}{{{tuned:,}\xspace}}".replace(",", "{,}"),
        end,
    ))
    print(block)
    if args.write:
        text = NUMS.read_text()
        if begin in text:
            old = text[text.index(begin):text.index(end) + len(end)]
            updated = text.replace(old, block)
        else:
            updated = text.rstrip("\n") + "\n" + block + "\n"
        if text != updated:
            NUMS.write_text(updated)


if __name__ == "__main__":
    main()
