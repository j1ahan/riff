#!/usr/bin/env python3
"""What the DuckDB extension refuses when it is asked to impose an arrangement (one small query; seconds).

    .local/envs/duck201/bin/python proto/duck/refusals.py        # exit 0: every case behaves as written below

Each case sets `dbq_tree` (and the disabled passes) and runs a statement. "runs": the statement returns the rows of
DuckDB's own plan.
"refused": DuckDB raises an error that names the reason, and nothing is executed.
"""
from __future__ import annotations

import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import engine  # noqa: E402
import ldb  # noqa: E402

duckdb = engine.duckdb


def main() -> int:
    ldb.set_workload("job")
    eng = engine.Duck(threads=2, memory_limit="4GB")
    c, sql = eng.con, eng.sql_of("1a")          # five leaves: ct 0, it 1, mc 2, mi_idx 3, t 4
    own = eng.description("1a")["arrangement"]
    cases = [
        # (what, tree, disabled passes, statement, expected, a word of the reason, imposed the second way: `dbq_estimates`)
        ("DuckDB's own arrangement", own, engine.KEEP, sql, "runs", "", False),
        ("another tree", "((((0 2) 3) 1) 4)", engine.KEEP, sql, "runs", "", False),
        ("another tree, join ordering left on", "((((0 2) 3) 1) 4)", "", sql, "refused", "did not keep the arrangement", False),
        ("another tree, with projections and join ordering on", "((((0 2) 3) 1) 4)", engine.KEEP_EST, sql, "runs", "", True),
        ("another tree, with projections and nothing disabled", "((((0 2) 3) 1) 4)", "", sql, "refused", "did not keep the arrangement", True),
        ("a leaf missing", "((0 2) (3 1))", engine.KEEP, sql, "refused", "no block of inner joins with the leaves", False),
        ("a leaf twice", "((((0 2) 3) 1) (4 4))", engine.KEEP, sql, "refused", "named twice", False),
        ("an index that is no leaf", "((((0 2) 3) 1) 9)", engine.KEEP, sql, "refused", "no block of inner joins with the leaves", False),
        ("not a tree", "((0 2) 3", engine.KEEP, sql, "refused", "expected", False),
        ("two inputs with no key equality between them", "(((0 1) 2) (3 4))", engine.KEEP, sql, "refused", "CROSS_PRODUCT", False),
        ("a statement that is no block (a left join)", "(0 1)", engine.KEEP,
         "select count(*) from company_type ct left join info_type it on ct.id = it.id", "refused", "no block of inner joins", False),
    ]
    ref = c.execute(sql).fetchall()
    bad = 0
    for what, tree, disabled, stmt, expected, word, estimates in cases:
        rows = None
        try:
            c.execute(f"SET disabled_optimizers = '{disabled}'")
            c.execute(f"SET dbq_estimates = {'true' if estimates else 'false'}")
            c.execute(f"SET dbq_tree = '{tree}'")
            rows = c.execute(stmt).fetchall()
            got, reason = "runs", ""
        except duckdb.Error as e:
            got, reason = "refused", str(e).splitlines()[0]
        finally:
            c.execute("SET dbq_tree = ''")
            c.execute("SET dbq_estimates = false")
            c.execute("SET disabled_optimizers = ''")
        ok = got == expected and word in reason and (rows is None or stmt != sql or rows == ref)
        bad += not ok
        print(f"{'ok ' if ok else 'BAD'} {what}: {got}" + (f" ({reason[:150]})" if reason else ""))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
