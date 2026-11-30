#!/usr/bin/env python3
"""Unseen bindings of the 22 TPC-H templates: `qgen` substitution parameters in LingoDB's SQL dialect.

    .venv/bin/python proto/tpch_bindings.py [--seeds 101 202 303] [--scale 10] [--check]

Writes proto/sql/tpch_bindings/<t><letter>.sql: `<t>a` is LingoDB's own file (the default validation binding that
every other TPC-H run of this repository uses), `<t>b`, `<t>c`, ... are qgen's random substitutions for one seed
each (`.local/tpch-dbgen/qgen -s <scale> -r <seed> <t>`), so a template's bindings form a family the way JOB's
1a..1d do. qgen's text is brought to what LingoDB's files look like: the `rownum` trailer becomes LIMIT,
`date 'X' + interval 'n' year|month` is folded to a date literal, `.06` is written `0.06`, Q1's precision suffix
and Q11's unquoted `value` are fixed. Q13 and Q15 take their parameters from qgen and their text from LingoDB's
files (derived-table column list, view). `--check` runs the default substitution through the same rewriting and
compares its DuckDB result with LingoDB's file at SF1.

The workloads `tpch10b` (proto/ldb.py) reads these files against the SF10 database.
"""
from __future__ import annotations

import argparse
import datetime
import os
import re
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ldb  # noqa: E402

DBGEN = ldb.ROOT / ".local" / "tpch-dbgen"
OUT = ldb.ROOT / "proto" / "sql" / "tpch_bindings"


def qgen(t: int, scale: float, seed: int | None) -> str:
    cmd = ["./qgen", "-s", f"{scale:g}"] + (["-d"] if seed is None else ["-r", str(seed)]) + [str(t)]
    p = subprocess.run(cmd, cwd=DBGEN, env={**os.environ, "DSS_QUERY": "queries"}, capture_output=True, text=True)
    if p.returncode != 0 or "select" not in p.stdout:
        raise RuntimeError(f"qgen {t}: {p.stderr[-200:]}")
    return p.stdout


def _add(date: str, n: int, unit: str) -> str:
    d = datetime.date.fromisoformat(date)
    months = d.month - 1 + (12 * n if unit == "year" else n)
    return datetime.date(d.year + months // 12, months % 12 + 1, d.day).isoformat()


def rewrite(t: int, text: str) -> str:
    """qgen's output for template t in the dialect of lingo-db/resources/sql/tpch."""
    base = (ldb.TPCH_SQL / f"{t}.sql").read_text()
    if t == 13:
        w1, w2 = re.search(r"not like '%(\w+)%(\w+)%'", text).groups()
        return re.sub(r"not like '%\w+%\w+%'", f"not like '%{w1}%{w2}%'", base)
    if t == 15:
        d = re.search(r"l_shipdate >= date '(\d{4}-\d\d-\d\d)'", text).group(1)
        dates = re.findall(r"date '(\d{4}-\d\d-\d\d)'", base)
        assert len(dates) == 2, dates
        return base.replace(f"date '{dates[0]}'", f"date '{d}'").replace(f"date '{dates[1]}'", f"date '{_add(d, 3, 'month')}'")
    s = re.sub(r"--[^\n]*\n", "", text)
    m = re.search(r";\s*where rownum <= (-?\d+);", s)
    s = re.sub(r";\s*where rownum <= (-?\d+);", "", s).rstrip().rstrip(";")
    s = re.sub(r"date '(\d{4}-\d\d-\d\d)' \+ interval '(\d+)' (year|month)", lambda x: f"date '{_add(x.group(1), int(x.group(2)), x.group(3))}'", s)
    s = re.sub(r"(?<![\w.])\.(\d)", r"0.\1", s)
    s = s.replace("day (3)", "day")
    if t == 11:
        s = re.sub(r"\bas value\b", 'as "value"', s)
        s = re.sub(r"\bvalue desc\b", '"value" desc', s)
    if m and int(m.group(1)) > 0:
        s += f"\nlimit {m.group(1)}"
    return s.strip() + "\n"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--seeds", nargs="*", type=int, default=[101, 202, 303])
    ap.add_argument("--scale", type=float, default=10)
    ap.add_argument("--check", action="store_true")
    args = ap.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    if args.check:
        import duckdb
        con = duckdb.connect(str(ldb.WORKLOADS["tpch"]["ref"]), read_only=True)
        con.execute("set threads = 2")
        bad = []
        for t in range(1, 23):
            a = con.execute((ldb.TPCH_SQL / f"{t}.sql").read_text()).fetchall()
            b = con.execute(rewrite(t, qgen(t, 1, None))).fetchall()
            if a != b:
                bad.append(t)
        print("default substitution through the rewriting, DuckDB SF1: " + ("22/22 equal to LingoDB's files" if not bad else f"differ: {bad}"))
        return 1 if bad else 0
    n = 0
    for t in range(1, 23):
        (OUT / f"{t}a.sql").write_text((ldb.TPCH_SQL / f"{t}.sql").read_text())
        seen = {re.sub(r"\s+", " ", (OUT / f"{t}a.sql").read_text()).strip().lower()}
        for i, seed in enumerate(args.seeds):
            sql = rewrite(t, qgen(t, args.scale, seed))
            key = re.sub(r"\s+", " ", sql).strip().lower()
            if key in seen:
                print(f"Q{t} seed {seed}: the same binding as an earlier one, kept anyway")
            seen.add(key)
            (OUT / f"{t}{chr(ord('b') + i)}.sql").write_text(sql)
            n += 1
    print(f"written: {n} bindings + 22 defaults in {OUT}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
