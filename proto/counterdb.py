#!/usr/bin/env python3
"""Counterexample databases for the semantic mutants that return the reference result on the benchmark database (6.3-9).

A semantic mutant (proto/mutants.py) changes one thing a query computes: a comparison, a constant, an aggregate
function, a join kind, a dropped filter, ... Where its output equals the reference plan's on the benchmark database, a
test of results lets it through, but the mutant is wrong only if some legal database tells the two plans apart. This
script looks for such a database and, where it finds one, shows it by executing both plans on it in LingoDB.

Legal database: one the schema admits, i.e. every primary key unique and not NULL and every NOT NULL column without
NULLs (the schemas declare no foreign keys). Any subset of the rows of a legal database is legal, and so is every
database built here: the perturbations keep keys unique (duplicated rows get fresh key values) and put NULLs only
into nullable columns.

For every query with surviving mutants:
  base     a small sample of the workload's reference database (DuckDB): the rows of its largest table in the query
           drawn at random (--anchor), the rows of the other tables that join with them along the equalities of the
           plan's joins (three rounds), tables of at most --full rows entirely; resampled with other seeds while the
           query's SQL returns no row on it
  variants the base under one perturbation, aimed at what the mutants change: the columns their changed lines read
           set to the constants of those lines (and their neighbours, NULL where nullable, values of the column) on one
           row, on a third of the rows, on every row; rows of their tables duplicated with fresh keys or deleted;
           the base grown. At most --variants per query, shared by its mutants
  check    each variant loaded into LingoDB (the workload's own DDL, `sql` tool) and executed: the reference plan must
           return what DuckDB returns for the query's SQL on the same data (else the variant is not used), and a
           mutant whose output differs from the reference plan's there has its counterexample. Rows tied on every
           ORDER BY key are compared as a set.
A mutant with no counterexample is `not found`: not shown to be wrong, which is not a proof that it is equivalent.

Writes <out>/<run name>/results.jsonl (per mutant: found or not, the recipe of its database: base seed and sizes, the
perturbation) and summary.json; every recipe rebuilds its database deterministically (--replay is not needed: the
same arguments give the same databases).

    DBIR_WORKLOAD=tpch10 .venv/bin/python proto/counterdb.py proto/runs/mutants_tpch10_vm --bench tpch10 [--queries 3 5]
        [--variants 40 --anchor 400 --full 5000 --cap 6000 --parallelism 4 --out proto/runs/counterdb_vm]
"""
from __future__ import annotations

import argparse
import difflib
import json
import random
import re
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "proto"))
import duckdb  # noqa: E402
import ldb  # noqa: E402
import reference  # noqa: E402
from device.native import Native  # noqa: E402
from mutants import canon, run_rows  # noqa: E402


# ------------------------------------------------------------------------------------------------------------ schema
def ddl_statements(w: str) -> list[str]:
    if re.match(r"(tpch|jcch)", w):
        text = (ROOT / "lingo-db" / "resources" / "sql" / "tpch" / "initialize.sql").read_text()
    elif w in ("job", "jobc"):
        text = (ROOT / "lingo-db" / "resources" / "sql" / "job" / "initialize.sql").read_text()
    elif w.startswith("tpcds"):
        import tpcds_setup
        return [c for _, c in tpcds_setup.schema()]
    elif w == "secedgar":
        text = (ROOT / "scripts" / "secedgar_init.sql").read_text()
    elif w in ("nullkeys", "zerodiv"):
        text = ";".join(re.findall(r"create table [^;\n]*\)", (ROOT / "scripts" / "nullkeys_setup.py").read_text()))
    else:
        raise SystemExit(f"no schema for {w}")
    text = re.sub(r"--[^\n]*", "", text)
    return [s.strip() for s in text.split(";") if s.strip().lower().startswith("create table")]


def _split_top(s: str) -> list[str]:
    out, depth, cur = [], 0, ""
    for ch in s:
        if ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
        if ch == "," and depth == 0:
            out.append(cur)
            cur = ""
        else:
            cur += ch
    return out + [cur]


class Table:
    def __init__(self, stmt: str):
        m = re.match(r"\s*create\s+table\s+(\w+)\s*\((.*)\)\s*$", stmt, re.I | re.S)
        self.name, self.ddl = m.group(1).lower(), stmt
        self.cols: list[tuple[str, str, bool]] = []
        self.pk: list[str] = []
        for part in _split_top(m.group(2)):
            p = part.strip()
            if not p:
                continue
            pk = re.match(r"primary\s+key\s*\(([^)]*)\)", p, re.I)
            if pk:
                self.pk = [c.strip().lower() for c in pk.group(1).split(",")]
                continue
            w = p.split(None, 1)
            self.cols.append((w[0].lower(), w[1] if len(w) > 1 else "", bool(re.search(r"not\s+null", p, re.I))))
        self.notnull = {c for c, _, nn in self.cols if nn} | set(self.pk)
        self.names = [c for c, _, _ in self.cols]


def schema(w: str) -> dict[str, Table]:
    return {t.name: t for t in map(Table, ddl_statements(w))}


# -------------------------------------------------------------------------------------------- what a plan reads
SCAN_COL = re.compile(r"([\w$]+) => @([\w$]+)::@([\w$]+)\(")


def scans(ir: str) -> dict[str, tuple[str, str]]:
    """'@scope::@col' -> (table, column) for every column a scan of the plan hands up."""
    out = {}
    for line in ir.splitlines():
        if "dbq.scan" not in line:
            continue
        t = re.search(r'table_identifier = "([^"]+)"', line)
        if t:
            for name, scope, col in SCAN_COL.findall(line):
                out[f"@{scope}::@{col}"] = (t.group(1).lower(), name.lower())
    return out


def tables_of(ir: str) -> list[str]:
    return sorted({m.lower() for m in re.findall(r'table_identifier = "([^"]+)"', ir)})


def join_edges(ir: str, cols: dict) -> list[tuple[str, str, str, str]]:
    """(table, column, table, column) of every join key pair of the plan between two scanned columns."""
    out = []
    for m in re.finditer(r"\[(@[^\]]*)\] = \[(@[^\]]*)\]", ir):     # joins (`on [..] = [..]`), group joins (`behavior = inner [..] = [..]`)
        for a, b in zip(m.group(1).split(","), m.group(2).split(",")):
            a, b = a.strip(), b.strip()
            if a in cols and b in cols and cols[a][0] != cols[b][0]:
                out.append((*cols[a], *cols[b]))
    return sorted(set(out))


def restrictions(ir: str) -> list[tuple[str, str]]:
    """(table, SQL condition) for every scan with restrictions the condition language here can write (`x == 'a'`,
    `x < 3`, `x not null`, conjunctions of these); a restriction on a list of constants (`x in 0`) is left out."""
    out = []
    for line in ir.splitlines():
        if "dbq.scan" not in line or "pushdown" not in line:
            continue
        t = re.search(r'table_identifier = "([^"]+)"', line)
        m = re.search(r"pushdown = \[(.*?)\], rows", line)
        if not t or not m:
            continue
        conds = []
        for c in re.findall(r'"((?:[^"\\]|\\.)*)"', m.group(1)):
            if re.search(r"\bin\b", c):
                continue
            c = re.sub(r"\bnot null\b", "IS NOT NULL", c).replace("==", "=")
            if re.fullmatch(r"[\w$]+ (=|<|<=|>|>=|!=|IS NOT NULL)( '[^']*'| -?\d+(\.\d+)?)?", c):
                conds.append(c)
        if conds:
            out.append((t.group(1).lower(), " AND ".join(dict.fromkeys(conds))))
    return out


def _norm(line: str) -> str:
    return re.sub(r"%(arg)?\d+", "%", line).strip()


def changed(start: str, mutant: str) -> tuple[list[str], list[str]]:
    """The lines of the start plan and of the mutant that differ, the numbering of values aside (a dropped operator
    renumbers every value after it)."""
    a, b = start.splitlines(), mutant.splitlines()
    old, new = [], []
    for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, [_norm(x) for x in a], [_norm(x) for x in b], autojunk=False).get_opcodes():
        if tag != "equal":
            old += a[i1:i2]
            new += b[j1:j2]
    return old, new


def region(ir: str, op: str | None) -> list[str]:
    """The lines of operator `op` of a plan: its first line and, if it has a region, every line up to the one that
    closes it."""
    lines = ir.splitlines()
    for i, line in enumerate(lines):
        if op and line.strip().startswith(op + " = "):
            out, depth = [line], line.count("{") - line.count("}")
            j = i + 1
            while depth > 0 and j < len(lines):
                out.append(lines[j])
                depth += lines[j].count("{") - lines[j].count("}")
                j += 1
            return out
    return []


def targets(lines: list[str], cols: dict, tabs: dict[str, Table], scanned: list[str]) -> list[tuple[str, str]]:
    """Base columns that the changed lines read: '@scope::@col' references, and the columns of a scan's restrictions
    (`pushdown = ["p_size == 15"]`), whose names are the table's own."""
    out = []
    for line in lines:
        for ref in re.findall(r"@[\w$]+::@[\w$]+", line):
            if ref in cols:
                out.append(cols[ref])
        if "dbq.scan" in line and "pushdown" in line:
            t = re.search(r'table_identifier = "([^"]+)"', line)
            if t and t.group(1).lower() in tabs:
                tb = tabs[t.group(1).lower()]
                for word in re.findall(r"[A-Za-z_][\w$]*", " ".join(re.findall(r'pushdown = \[(.*?)\]', line))):
                    if word.lower() in tb.names:
                        out.append((tb.name, word.lower()))
    return [x for x in dict.fromkeys(out) if x[0] in scanned]


def constants(lines: list[str]) -> list[str]:
    text = " ".join(lines)
    vals = re.findall(r"'([^']*)'", text) + re.findall(r'db\.constant\("([^"]*)"\)', text)
    bare = re.sub(r"\{[^{}]*type = [^{}]*\}", "", text)
    bare = re.sub(r"!\w+\.\w+(<[^<>]*>)?", "", bare)              # types: !db.decimal<12, 2>, !db.char<25>
    bare = re.sub(r":\s*[if]\d+\b", "", bare)                     # : i32, : f64
    bare = re.sub(r"(rows|total_rows) = [-\d.e+]+", "", bare)      # estimates
    vals += re.findall(r"(?<![\w.@%#])(-?\d+(?:\.\d+)?)(?![\w.])", bare)
    return list(dict.fromkeys(v for v in vals if len(v) < 64))


# ------------------------------------------------------------------------------------------------- the databases
def witnesses(sql: str, ref: Path, k: int, seed: int, limit_s: float = 120.0) -> dict[str, set[int]]:
    """Rows of the query's outermost block of joins: its SELECT made to return the rowid of every base table of its
    FROM list (grouping, HAVING, ordering and limits removed; subqueries in WHERE kept), k of its rows drawn at random
    on the reference database. {} where the query has no such block (a set operation, a block over CTEs only) or the
    rewritten query fails or runs longer than limit_s."""
    import threading
    import sqlglot
    from sqlglot import exp
    try:
        tree = sqlglot.parse_one(reference.for_duckdb(sql), read="duckdb")
    except Exception:  # noqa: BLE001
        return {}
    if not isinstance(tree, exp.Select):
        return {}
    ctes = {c.alias_or_name.lower() for c in tree.find_all(exp.CTE)}
    for _ in range(3):                         # a block over a derived table only: the derived table's block
        frm = tree.args.get("from") or tree.args.get("from_")
        items = ([frm.this] if frm is not None else []) + [j.this for j in tree.args.get("joins") or []]
        srcs = [(it.name.lower(), it.alias_or_name) for it in items if isinstance(it, exp.Table) and it.name.lower() not in ctes]
        subs = [it.this for it in items if isinstance(it, exp.Subquery) and isinstance(it.this, exp.Select)]
        if srcs or len(subs) != 1:
            break
        tree = subs[0]
    if not srcs:
        return {}
    new = tree.copy()
    new.set("expressions", [exp.column("rowid", table=al).as_(f"__r{i}") for i, (_, al) in enumerate(srcs)])
    for arg in ("group", "having", "order", "limit", "offset", "distinct", "qualify"):
        new.set(arg, None)
    # the first k rows, not a random sample of all of them: a sample needs the whole result, which a block of many
    # joins without its aggregation can make expensive (JOB 29b: more than 5 minutes); LIMIT lets DuckDB stop early
    new.set("limit", exp.Limit(expression=exp.Literal.number(k)))
    q = new.sql(dialect="duckdb")
    con = duckdb.connect(str(ref), read_only=True)
    timer = threading.Timer(limit_s, con.interrupt)
    timer.start()
    try:
        rows = con.execute(q).fetchall()
    except Exception:  # noqa: BLE001  (an interrupted or failing rewrite: no witnesses)
        rows = []
    finally:
        timer.cancel()
        con.close()
    out: dict[str, set[int]] = {}
    for i, (name, _) in enumerate(srcs):
        out.setdefault(name, set()).update(r[i] for r in rows if r[i] is not None)
    return out



class Base:
    """A sample of the reference database for one query, as Arrow tables (deterministic for a seed)."""

    def __init__(self, ref: Path, tabs: dict[str, Table], tables: list[str], edges, seed: int, anchor: int, full: int, cap: int,
                 restr: list[tuple[str, str]] = (), wit: dict[str, set[int]] | None = None):
        con = duckdb.connect()
        con.execute(f"ATTACH '{ref}' AS ref (READ_ONLY)")
        con.execute(f"SELECT setseed({(seed % 1000) / 1000.0})").fetchall()
        n = {t: con.execute(f"SELECT count(*) FROM ref.{t}").fetchall()[0][0] for t in tables}
        big = max(tables, key=lambda t: n[t])
        for t in tables:
            cols = ", ".join(tabs[t].names)
            if n[t] <= full:
                con.execute(f"CREATE TABLE {t} AS SELECT rowid AS __rid, {cols} FROM ref.{t}")
            elif t == big:
                con.execute(f"CREATE TABLE {t} AS SELECT rowid AS __rid, {cols} FROM ref.{t} USING SAMPLE reservoir({anchor} ROWS) REPEATABLE ({seed})")
            else:
                con.execute(f"CREATE TABLE {t} AS SELECT rowid AS __rid, {cols} FROM ref.{t} LIMIT 0")
        # rows of the query's own block of joins on the reference database, if any
        for t, ids in (wit or {}).items():
            if t in n and n[t] > full and ids:
                cols = ", ".join(tabs[t].names)
                con.execute("CREATE OR REPLACE TEMP TABLE __ids AS SELECT unnest(?::BIGINT[]) AS i", [sorted(ids)])
                con.execute(f"INSERT INTO {t} SELECT rowid, {cols} FROM ref.{t} WHERE rowid IN (SELECT i FROM __ids) "
                            f"AND rowid NOT IN (SELECT __rid FROM {t})")
        # rows that pass the restrictions of each scan of the table, so that the query's rows can come about
        conds: dict[str, list[str]] = {}
        for t, c in restr:
            if t in n and n[t] > full:
                conds.setdefault(t, []).append(c)
                cols = ", ".join(tabs[t].names)
                k = anchor if t == big else max(50, anchor // 2)
                try:
                    con.execute(f"INSERT INTO {t} SELECT * FROM (SELECT rowid AS __rid, {cols} FROM ref.{t} WHERE ({c}) "
                                f"AND rowid NOT IN (SELECT __rid FROM {t})) USING SAMPLE reservoir({k} ROWS) REPEATABLE ({seed})")
                except duckdb.Error:
                    conds[t].remove(c)
        for _ in range(3):
            for t1, c1, t2, c2 in edges + [(b, d, a, c) for a, c, b, d in edges]:
                if n[t2] <= full:
                    continue
                cols = ", ".join(tabs[t2].names)
                pref = " OR ".join(f"({c})" for c in conds.get(t2, [])) or "FALSE"
                for extra in (f"AND ({pref})", ""):     # first the rows that pass a scan's restrictions
                    room = cap - con.execute(f"SELECT count(*) FROM {t2}").fetchall()[0][0]
                    if room <= 0:
                        break
                    con.execute(f"INSERT INTO {t2} SELECT rowid, {cols} FROM ref.{t2} WHERE {c2} IN (SELECT {c1} FROM {t1}) "
                                f"AND rowid NOT IN (SELECT __rid FROM {t2}) {extra} LIMIT {room}")
        for t in tables:                       # a table the joins did not reach: a random sample of its own
            if con.execute(f"SELECT count(*) FROM {t}").fetchall()[0][0] == 0 and n[t] > 0:
                cols = ", ".join(tabs[t].names)
                con.execute(f"INSERT INTO {t} SELECT rowid, {cols} FROM ref.{t} USING SAMPLE reservoir({min(anchor, cap)} ROWS) REPEATABLE ({seed})")
        self.arrow = {t: con.sql(f"SELECT * FROM {t}").to_arrow_table() for t in tables}
        self.sizes = {t: self.arrow[t].num_rows for t in tables}
        con.close()


def materialize(base: Base, tabs: dict[str, Table], pert: dict | None, ref: Path) -> duckdb.DuckDBPyConnection:
    """An in-memory DuckDB with the base's tables and one perturbation applied."""
    con = duckdb.connect()
    con.execute(f"ATTACH '{ref}' AS ref (READ_ONLY)")
    for t, a in base.arrow.items():
        con.register(f"__a_{t}", a)
        con.execute(f"CREATE TABLE {t} AS SELECT * FROM __a_{t}")
        con.unregister(f"__a_{t}")
    for p in (pert if isinstance(pert, list) else [pert] if pert else []):
        apply(con, tabs, p)
    return con


def _lit(con, t: str, c: str, v: str) -> str:
    ty = con.execute(f"SELECT typeof({c}) FROM {t} LIMIT 1").fetchall()
    ty = ty[0][0] if ty else "VARCHAR"
    return "NULL" if v is None else f"CAST('{v.replace(chr(39), chr(39) * 2)}' AS {ty})"


def apply(con, tabs: dict[str, Table], p: dict) -> None:
    t, op, frac, seed = p["table"], p["op"], p.get("frac", 0.3), p.get("seed", 1)
    pref = p.get("prefer") or []
    order = (f"(__rid NOT IN ({', '.join(map(str, pref))})), hash(__rid + {seed})" if pref else f"hash(__rid + {seed})")
    pick = (f"__rid IN (SELECT __rid FROM {t} ORDER BY {order} LIMIT 1)" if frac == "one" else
            "TRUE" if frac == "all" else f"hash(__rid + {seed}) % 1000 < {int(float(frac) * 1000)}")
    tb = tabs[t]
    if op == "set":
        con.execute(f"UPDATE {t} SET {p['col']} = {_lit(con, t, p['col'], p['value'])} WHERE {pick}")
    elif op == "dup":                          # copies with fresh primary keys: max + row number
        cols = []
        for c in tb.names:
            if tb.pk and c == tb.pk[0]:
                cols.append(f"(SELECT max({c}) FROM {t}) + row_number() OVER () AS {c}")
            else:
                cols.append(c)
        con.execute(f"INSERT INTO {t} SELECT __rid + 1000000000 + row_number() OVER (), {', '.join(cols)} FROM {t} WHERE {pick}")
    elif op == "del":
        con.execute(f"DELETE FROM {t} WHERE {pick}")
    elif op == "dupchain":
        # one row of t copied under a fresh key, with every row of the tables that join on that key (its children in
        # the plan's joins) copied to the new key, each under a fresh key of its own; the columns in `alter` of the
        # new row changed (a string gets a suffix, a number +1, a date +1 day), so that two groups or two output rows
        # differ where the copy alone would repeat the old one
        pk = p["pk"]
        rows = con.execute(f"SELECT __rid, {pk} FROM {t} ORDER BY {order} LIMIT 1").fetchall()
        if not rows:
            return
        rid, old = rows[0]
        new = con.execute(f"SELECT max({pk}) + 1 FROM {t}").fetchall()[0][0]
        sel = []
        for c in tb.names:
            if c == pk:
                sel.append(f"{new} AS {c}")
            elif c in p.get("alter", []):
                ty = con.execute(f"SELECT typeof({c}) FROM {t} LIMIT 1").fetchall()[0][0]
                if ty == "VARCHAR":
                    sel.append(f"{c} || 'x' AS {c}")
                elif ty == "DATE" or re.match(r"(TINYINT|SMALLINT|INTEGER|BIGINT|HUGEINT|DECIMAL|DOUBLE|FLOAT)", ty):
                    sel.append(f"CAST({c} + 1 AS {ty}) AS {c}")
                else:
                    sel.append(c)
            else:
                sel.append(c)
        con.execute(f"INSERT INTO {t} SELECT __rid + 2000000000, {', '.join(sel)} FROM {t} WHERE __rid = {rid}")
        for u, d, upk in p.get("children", []):
            usel = []
            for c in tabs[u].names:
                if c == d:
                    usel.append(f"{new} AS {c}")
                elif upk and c == upk:
                    usel.append(f"(SELECT max({c}) FROM {u}) + row_number() OVER () AS {c}")
                else:
                    usel.append(c)
            con.execute(f"INSERT INTO {u} SELECT __rid + 2000000000 + row_number() OVER (), {', '.join(usel)} FROM {u} WHERE {d} = {old!r}")
    elif op == "shuffle":                      # values the column has in the reference database, at random
        c = p["col"]
        con.execute(f"CREATE OR REPLACE TEMP TABLE __vals AS SELECT row_number() OVER () - 1 AS i, v FROM "
                    f"(SELECT DISTINCT {c} AS v FROM ref.{t} WHERE {c} IS NOT NULL USING SAMPLE reservoir(50 ROWS) REPEATABLE ({seed % 100000}))")
        k = con.execute("SELECT count(*) FROM __vals").fetchall()[0][0]
        if k:
            con.execute(f"UPDATE {t} SET {c} = (SELECT v FROM __vals WHERE i = hash({t}.__rid + {seed}) % {k}) WHERE {pick}")
    elif op == "diversify":                    # a numeric column: every row its value times a random factor
        c = p["col"]
        ty = con.execute(f"SELECT typeof({c}) FROM {t} LIMIT 1").fetchall()[0][0]
        con.execute(f"UPDATE {t} SET {c} = CAST({c} * (0.5 + (hash(__rid + {seed}) % 1000) / 1000.0) AS {ty}) WHERE {c} IS NOT NULL")
    else:
        raise ValueError(op)


def legal(con, tabs: dict[str, Table], tables: list[str]) -> str | None:
    for t in tables:
        tb = tabs[t]
        for c in tb.notnull:
            if c in tb.names and con.execute(f"SELECT count(*) FROM {t} WHERE {c} IS NULL").fetchall()[0][0]:
                return f"{t}.{c} is NULL"
        if tb.pk:
            k = ", ".join(tb.pk)
            if con.execute(f"SELECT count(*) FROM (SELECT {k} FROM {t} GROUP BY {k} HAVING count(*) > 1)").fetchall()[0][0]:
                return f"{t}: duplicate primary key"
    return None


def load_lingodb(con, tabs: dict[str, Table], tables: list[str], d: Path) -> str | None:
    csv = d / "csv"
    csv.mkdir(parents=True)
    for t in tables:
        con.execute(f"COPY (SELECT {', '.join(tabs[t].names)} FROM {t}) TO '{csv / (t + '.csv')}' "
                    "(FORMAT csv, HEADER false, NULL '', QUOTE '\"', ESCAPE '\\')")
    db = d / "db"
    db.mkdir()
    text = "set persist=1;\n" + "".join(tabs[t].ddl + ";\n" for t in tables) + "".join(f"copy {t} from '{t}.csv' csv escape '\\';\n" for t in tables)
    p = subprocess.run([str(ldb.SQL_TOOL), str(db)], input=text, cwd=csv, capture_output=True, text=True, env=ldb._base_env(parallelism=2))
    if p.returncode != 0 or "error" in p.stderr.lower()[:4000]:
        return (p.stderr.strip().splitlines() or ["load failed"])[-1][:300]
    return None


# --------------------------------------------------------------------------------------------------- the search
def variants_for(m: dict, start: str, tabs: dict[str, Table], scanned: list[str], cols: dict, rng: random.Random,
                 edges: list | None = None, wit: dict[str, set[int]] | None = None) -> list[dict]:
    old, new = changed(start, m["ir"])
    reg = region(start, m.get("op"))
    tg = targets(old + new + reg, cols, tabs, scanned)
    vals = constants(old + new + reg)
    out = []
    for t, c in tg:
        tb = tabs[t]
        if c not in tb.names:
            continue
        cand = list(vals)
        for v in vals:
            if re.fullmatch(r"-?\d+", v):
                cand += [str(int(v) - 1), str(int(v) + 1)]
            elif re.fullmatch(r"-?\d+\.\d+", v):
                cand += [str(float(v) - 0.01), str(float(v) + 0.01)]
            elif re.fullmatch(r"\d{4}-\d{2}-\d{2}", v):
                import datetime
                d0 = datetime.date.fromisoformat(v)
                cand += [str(d0 - datetime.timedelta(days=1)), str(d0 + datetime.timedelta(days=1))]
        for v in dict.fromkeys(cand):
            if c in tb.pk:
                continue
            for frac in ("one", 0.3, "all"):
                out.append({"op": "set", "table": t, "col": c, "value": v, "frac": frac, "prefer": sorted((wit or {}).get(t, ()))[:50] if frac == "one" else []})
        if c not in tb.notnull:
            for frac in ("one", 0.3):
                out.append({"op": "set", "table": t, "col": c, "value": None, "frac": frac})
        if c not in tb.pk:
            out.append({"op": "diversify", "table": t, "col": c, "seed": rng.randrange(10**6)})
            for frac in (0.3, "all"):
                out.append({"op": "shuffle", "table": t, "col": c, "frac": frac, "seed": rng.randrange(10**6)})
    # copies of a row with its children in the plan's joins (a parent: a table whose single-column primary key is a
    # join key), first those of the tables the change reads
    for t in dict.fromkeys([t for t, _ in tg] + scanned):
        tb = tabs[t]
        if len(tb.pk) != 1:
            continue
        # the children: every column of another table in the class of columns the plan's join keys make equal to
        # the key (7b joins aka_name on cast_info.person_id, which equals name.id)
        cls, grew = {(t, tb.pk[0])}, True
        while grew:
            grew = False
            for a1, c1, a2, c2 in (edges or []):
                if ((a1, c1) in cls) != ((a2, c2) in cls):
                    cls |= {(a1, c1), (a2, c2)}
                    grew = True
        kids = []
        for ut, uc in sorted(cls):
            if ut != t and ut in tabs and uc in tabs[ut].names and not (tabs[ut].pk == [uc]):
                upk = tabs[ut].pk[0] if len(tabs[ut].pk) == 1 else None
                kids.append((ut, uc, upk))
        alter = [c for tt, c in tg if tt == t and c != tb.pk[0]]
        for alt in ([alter, []] if alter else [[]]):
            out.append({"op": "dupchain", "table": t, "pk": tb.pk[0], "children": kids, "alter": alt, "seed": rng.randrange(10**6),
                        "prefer": sorted((wit or {}).get(t, ()))[:50]})
    for t in dict.fromkeys([t for t, _ in tg] + scanned):
        out.append({"op": "dup", "table": t, "frac": 0.3, "seed": rng.randrange(10**6)})
        out.append({"op": "del", "table": t, "frac": 0.3, "seed": rng.randrange(10**6)})
    for v in out:
        v.setdefault("seed", rng.randrange(10**6))
    singles = [[v] for v in out]
    # pairs: a structural change (rows duplicated with fresh keys, or deleted) with one of the value changes, and two
    # value changes; drawn at random, after the singles
    struct = [v for v in out if v["op"] in ("dup", "del", "dupchain")] + [{"op": "del", "table": t, "frac": 0.9, "seed": rng.randrange(10**6)} for t in scanned]
    values = [v for v in out if v["op"] not in ("dup", "del", "dupchain")]
    pairs = [[s, v] for s in struct for v in values] + [[x, y] for i, x in enumerate(values) for y in values[i + 1:]]
    rng.shuffle(pairs)
    return singles + pairs


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("run", type=Path)
    ap.add_argument("--bench", required=True, help="the database the mutants survived on (a key of their `exec`)")
    ap.add_argument("--workload", default=None, help="the run's workload (default: from the directory name)")
    ap.add_argument("--queries", nargs="*", default=None)
    ap.add_argument("--variants", type=int, default=40)
    ap.add_argument("--anchor", type=int, default=400)
    ap.add_argument("--full", type=int, default=5000)
    ap.add_argument("--cap", type=int, default=6000)
    ap.add_argument("--parallelism", default="2", help="LingoDB workers (never 1: LingoDB fab813e)")
    ap.add_argument("--timeout", type=float, default=60.0)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--out", type=Path, default=ROOT / "proto" / "runs" / "counterdb_vm")
    a = ap.parse_args()
    w = a.workload or a.run.name.split("_")[1]
    ldb.set_workload(w)
    import gate_audit as ga
    muts = [json.loads(line) for line in (a.run / "mutants.jsonl").read_text().splitlines()]
    starts = json.loads((a.run / "starts.json").read_text())
    surv = [(k, m) for k, m in enumerate(muts)
            if m.get("exec", {}).get(a.bench, {}).get("outcome") == "survives" and not (m["kind"] == "nullseq" and ga.null_equivalent(m))
            and m["q"] in starts and (a.queries is None or m["q"] in a.queries)]
    tabs = schema(w)
    ref = ldb.WORKLOADS[a.bench]["ref"]
    out = a.out / a.run.name
    out.mkdir(parents=True, exist_ok=True)
    resf = out / "results.jsonl"
    done = {json.loads(line)["k"] for line in resf.read_text().splitlines()} if resf.exists() else set()
    by_q: dict[str, list] = {}
    for k, m in surv:
        if k not in done:
            by_q.setdefault(m["q"], []).append((k, m))
    print(f"{a.run.name}: {len(surv)} mutants survive on {a.bench}; {sum(map(len, by_q.values()))} to do over {len(by_q)} queries", flush=True)
    t0 = time.time()
    for q, ms in sorted(by_q.items()):
        start = starts[q]
        sql = ldb.query_path(q).read_text()
        ordered = reference.has_order_by(sql)
        cols = scans(start)
        scanned = [t for t in tables_of(start) if t in tabs]
        edges = join_edges(start, cols)
        rng = random.Random(f"{a.seed}:{q}")
        # the base: a sample on which the query's SQL returns rows
        base, seed, rows_sql = None, None, 0
        wit = witnesses(sql, ref, 200, a.seed)
        for attempt in range(6):            # anchor sizes 400, 400, 2000, 2000, 10000, 50000 (with --anchor 400)
            seed = a.seed * 100 + attempt
            anchor = a.anchor * [1, 1, 5, 5, 25, 125][attempt]
            b = Base(ref, tabs, scanned, edges, seed, anchor, a.full, max(a.cap, 2 * anchor), restrictions(start), wit)
            con = materialize(b, tabs, None, ref)
            try:                                 # a row of NULLs only (an aggregate over no row) counts as none
                rows_sql = sum(1 for r in con.execute(reference.for_duckdb(sql)).fetchall() if any(v is not None for v in r))
            except duckdb.Error:
                rows_sql = 0
            con.close()
            base = b
            if rows_sql:
                break
        recipe_base = {"witness rows": {t: len(v) for t, v in wit.items()}, "seed": seed, "anchor": anchor, "full": a.full, "cap": max(a.cap, anchor), "sizes": base.sizes, "sql_rows": rows_sql}
        pool, seen = [], set()
        per = [variants_for(m, start, tabs, scanned, cols, rng, edges, wit) for _, m in ms]
        while len(pool) < a.variants and any(per):    # round robin over the mutants of the query
            for lst in per:
                if lst:
                    v = lst.pop(0)
                    key = json.dumps(v, sort_keys=True, default=str)
                    if key not in seen:
                        seen.add(key)
                        pool.append(v)
        pool = [[]] + pool                             # the base itself first
        alive = {k: m for k, m in ms}
        found: dict[int, dict] = {}
        tried = 0
        for v in pool:
            if not alive:
                break
            try:
                con = materialize(base, tabs, v, ref)
            except duckdb.Error:                       # a value that does not fit the column's type
                continue
            try:
                bad = legal(con, tabs, scanned)
                if bad:
                    continue
                try:
                    cur = con.execute(reference.for_duckdb(sql))
                    dcols, drows = [d[0] for d in cur.description], cur.fetchall()
                except duckdb.Error:
                    continue
                keys = reference.order_keys(sql, dcols) if ordered else None
                with tempfile.TemporaryDirectory(prefix="counterdb_") as td:
                    err = load_lingodb(con, tabs, scanned, Path(td))
                    if err:
                        print(f"  q{q}: variant not loaded ({err})", flush=True)
                        continue
                    old_db = ldb.DB_DIR
                    ldb.DB_DIR = Path(td) / "db"
                    try:
                        with Native(a.parallelism) as nat:
                            how, srows = run_rows(nat, start, a.timeout)
                            if srows is None or not reference.compare(srows, drows, ordered, order_keys=keys)[0]:
                                continue          # the reference plan must give the query's result on this data
                            tried += 1
                            base_c = canon(srows, ordered, keys)
                            for k, m in list(alive.items()):
                                h, mrows = run_rows(nat, m["ir"], a.timeout)
                                if mrows is not None and canon(mrows, ordered, keys) != base_c:
                                    found[k] = {"perturbation": v, "reference_rows": len(srows), "mutant_rows": len(mrows)}
                                    del alive[k]
                    finally:
                        ldb.DB_DIR = old_db
            finally:
                con.close()
        with open(resf, "a") as f:
            for k, m in ms:
                f.write(json.dumps({"k": k, "q": q, "kind": m["kind"], "op": m.get("op"), "found": k in found, "base": recipe_base,
                                    **(found.get(k) or {}), "variants_tried": tried}, default=str) + "\n")
        print(f"  q{q}: {len(ms)} mutants, {len(found)} with a counterexample ({tried} variants executed, base {base.sizes}, "
              f"SQL rows {rows_sql}) [{time.time() - t0:.0f} s]", flush=True)
    rs = [json.loads(line) for line in resf.read_text().splitlines()]
    from collections import Counter
    summary = {"run": a.run.name, "bench": a.bench, "mutants": len(rs), "found": sum(r["found"] for r in rs),
               "by kind": {k: f"{sum(r['found'] for r in rs if r['kind'] == k)} of {sum(r['kind'] == k for r in rs)}" for k in sorted({r['kind'] for r in rs})},
               "not found": dict(Counter(r["kind"] for r in rs if not r["found"]))}
    (out / "summary.json").write_text(json.dumps(summary, indent=1))
    print(json.dumps(summary, indent=1))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
