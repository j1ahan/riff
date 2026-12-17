"""Reference execution in DuckDB and result comparison (differential testing)."""
from __future__ import annotations

import math
import re
from datetime import date
from decimal import Decimal
from pathlib import Path

import duckdb

import ldb

ROOT = Path(__file__).resolve().parent.parent


def for_duckdb(sql: str) -> str:
    """Rewrite LingoDB-accepted SQL that DuckDB rejects: JOB 15a-d alias `aka_title AS at` (`at` is a
    DuckDB keyword). Only text outside single-quoted literals is touched."""
    parts = sql.split("'")
    for i in range(0, len(parts), 2):  # even indices are outside literals
        parts[i] = re.sub(r"\bat\b(?=\s*\.|\s*,|\s*$|\s+WHERE\b|\s+JOIN\b)", "at_", parts[i], flags=re.I)
    return "'".join(parts)


def duck_rows(sql: str) -> tuple[list[str], list[tuple]]:
    con = duckdb.connect(str(ldb.REF_DB), read_only=True)  # the current workload's reference DB
    try:
        cur = con.execute(for_duckdb(sql))
        cols = [d[0] for d in cur.description]
        return cols, cur.fetchall()
    finally:
        con.close()


def _norm(v, printed: bool = False) -> object:
    """printed=True: the value comes from LingoDB's table printer, which wraps strings in quotes."""
    if v is None:
        return None
    if isinstance(v, (int,)):
        return Decimal(v)
    if isinstance(v, float):
        return Decimal(repr(v))
    if isinstance(v, Decimal):
        return v
    if isinstance(v, date):
        return v.isoformat()
    s = str(v).strip()
    if not printed:
        return s   # a typed value (DuckDB, PostgreSQL, DataFusion): a string stays the string it is
    quoted = len(s) >= 2 and s[0] == s[-1] == '"'  # LingoDB's table printer quotes strings
    if quoted:
        return s[1:-1]  # (only the printed side: a DuckDB value like '"A.J."' really starts with a quote, JOB 8c)
    if s in ("", "null", "NULL", "None"):
        return None
    if re.fullmatch(r"-?\d+(\.\d+)?", s):
        return Decimal(s)
    # a decimal the printer writes with an exponent (an average that is zero: `0E-21`, TPC-DS Q7, Q18, Q26, Q27); only
    # an unquoted printed value, so never a string
    if printed and not quoted and re.fullmatch(r"-?\d+(\.\d+)?[eE][-+]?\d+", s):
        return Decimal(s)
    return s


def _eq(a, b, rel=Decimal("1e-6"), abs_tol=Decimal("1e-2"), printed: bool = False) -> bool:
    if a is None or b is None:
        return a is b
    if isinstance(a, Decimal) and isinstance(b, Decimal):
        if a == b:
            return True
        return abs(a - b) <= max(abs_tol, rel * max(abs(a), abs(b)))
    sa, sb = str(a).strip(), str(b).strip()
    return sa == sb or (printed and len(sa) >= STR_PREFIX and sa[:STR_PREFIX] == sb[:STR_PREFIX])


STR_PREFIX = 24  # LingoDB's table printer wraps long strings; compare a prefix only (printed results only)
PRINT_WINDOW = 100  # arrow PrettyPrint window: first/last 100 rows with a "..." row in between


def compare(ldb_rows: list[list[str]], ref_rows: list[tuple], ordered: bool, printed: bool = True,
            order_keys: list[int] | None = None) -> tuple[bool, str]:
    """printed: ldb_rows come from LingoDB's table printer (strings wrapped in quotes).
    order_keys (see order_keys()): the output columns the result is ordered by. Rows that are equal on all of them
    may come in any order, so each run of such rows is compared as a set. Without it an ordered result is compared
    position by position, which reports a tie in the ORDER BY keys as a mismatch."""
    note = ""
    k, rem = divmod(len(ldb_rows), 2 * PRINT_WINDOW + 1)
    if printed and k >= 1 and rem == 0 and len(ref_rows) > 2 * PRINT_WINDOW and len(ref_rows) != len(ldb_rows):
        # the printer shows the first/last PRINT_WINDOW rows of every result batch (k batches, "..." rows in
        # between): only the head of the first and the tail of the last batch are comparable
        if not ordered:
            return True, f"{len(ref_rows)} rows; only {k} {2*PRINT_WINDOW}-row window(s) printed, unordered -> not checked"
        ldb_rows = ldb_rows[:PRINT_WINDOW] + ldb_rows[-PRINT_WINDOW:]
        ref_rows = list(ref_rows[:PRINT_WINDOW]) + list(ref_rows[-PRINT_WINDOW:])
        note = f" (head/tail {PRINT_WINDOW} of {len(ref_rows)} rows, {k} printed batch window(s))"
    if len(ldb_rows) != len(ref_rows):
        return False, f"row count differs: lingodb={len(ldb_rows)} duckdb={len(ref_rows)}"
    if not ldb_rows:
        return True, "both empty"
    if len(ldb_rows[0]) != len(ref_rows[0]):
        return False, f"column count differs: lingodb={len(ldb_rows[0])} duckdb={len(ref_rows[0])}"
    a = [[_norm(x, printed=printed) for x in r] for r in ldb_rows]
    b = [[_norm(x) for x in r] for r in ref_rows]
    if not ordered:
        key = lambda r: tuple("" if x is None else str(x) for x in r)  # noqa: E731
        a.sort(key=key)
        b.sort(key=key)
    elif order_keys:
        key = lambda r: tuple("" if x is None else str(x) for x in r)  # noqa: E731

        def settle(rows: list[list]) -> tuple[list[list], int]:
            out, i, tied = [], 0, 0
            while i < len(rows):
                j = i + 1
                while j < len(rows) and all(rows[j][k] == rows[i][k] for k in order_keys):
                    j += 1
                tied += j - i if j - i > 1 else 0
                out.extend(sorted(rows[i:j], key=key))
                i = j
            return out, tied
        (a, _), (b, tied) = settle(a), settle(b)
        if tied:
            note += f" ({tied} rows in ties of the ORDER BY keys, compared as sets)"
    for i, (ra, rb) in enumerate(zip(a, b)):
        for j, (x, y) in enumerate(zip(ra, rb)):
            if not _eq(x, y, printed=printed):
                return False, f"mismatch at row {i} col {j}: lingodb={x!r} duckdb={y!r}"
    return True, f"{len(a)} rows match{note}"


def _split_top(s: str, sep: str = ",") -> list[str]:
    """`s` split at `sep` outside parentheses and quotes."""
    out, depth, cur, quote = [], 0, [], None
    for ch in s:
        if quote:
            quote = None if ch == quote else quote
        elif ch in "'\"":
            quote = ch
        elif ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
        elif ch == sep and depth == 0:
            out.append("".join(cur)); cur = []
            continue
        cur.append(ch)
    out.append("".join(cur))
    return out


def _select_exprs(sql: str) -> list[str] | None:
    """The expressions of the top-level SELECT list (without their aliases), normalized; None if it is not found."""
    depth, i, low = 0, 0, sql.lower()
    start = end = None
    while i < len(sql):
        ch = sql[i]
        if ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
        elif depth == 0 and start is None and low.startswith("select", i) and (i == 0 or not low[i - 1].isalnum()):
            start = i + len("select")
        elif depth == 0 and start is not None and low.startswith("from", i) and not low[i - 1].isalnum() and not low[i + 4:i + 5].isalnum():
            end = i
            break
        i += 1
    if start is None or end is None:
        return None
    items = _split_top(sql[start:end])
    norm = lambda e: re.sub(r"\s+", "", e).lower()   # noqa: E731
    return [norm(re.split(r"\s+as\s+", it.strip(), flags=re.I)[0]) for it in items]


def order_keys(sql: str, names: list[str]) -> list[int] | None:
    """Indices of the output columns the top-level ORDER BY sorts by; None when there is no top-level ORDER BY or
    one of its items is neither an output column (name, alias or position) nor an expression of the SELECT list
    (such as COUNT(*), compared by its text)."""
    hits = list(re.finditer(r"\border\s+by\b", sql, re.I))
    if not hits:
        return None
    tail = sql[hits[-1].end():]
    if tail.count("(") != tail.count(")"):
        return None                      # the ORDER BY of a subquery: not the top level
    tail = re.split(r"\blimit\b|;", tail, flags=re.I)[0]
    lower = [n.lower() for n in names]
    exprs = None
    keys = []
    for item in _split_top(tail):
        t = re.sub(r"\s+(asc|desc)\b|\s+nulls\s+(first|last)\b", "", item.strip(), flags=re.I).strip().strip('"').lower()
        if t.isdigit() and 1 <= int(t) <= len(names):
            keys.append(int(t) - 1)
        elif t in lower:
            keys.append(lower.index(t))
        else:
            exprs = _select_exprs(sql) if exprs is None else exprs
            e = re.sub(r"\s+", "", t)
            if exprs is None or e not in exprs or len(exprs) != len(names):
                return None
            keys.append(exprs.index(e))
    return keys


def has_order_by(sql: str) -> bool:
    return re.search(r"\border\s+by\b", sql, re.I) is not None
