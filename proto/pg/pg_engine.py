#!/usr/bin/env python3
"""PostgreSQL 19 as an engine under the schedule layer.

No code is added to PostgreSQL. Two facilities it ships are the whole interface:

  EXPLAIN (FORMAT JSON, VERBOSE)        the plan the planner chose: read here into the description that the DuckDB side
                                        gets from its extension (proto/duck/engine.py), so that lifting a description
                                        into the plan text, checking it and lowering a plan are that module's code;
  pg_plan_advice (contrib, new in 19)   `SET pg_plan_advice.advice = 'JOIN_ORDER(...)'` asks for a join order, and
                                        EXPLAIN reports for every piece of advice whether the plan follows it.

  lift      EXPLAIN -> description -> plan text: a `dbq.scan` per base table with the restrictions the plan puts on
            it, a `dbq.join inner` per inner join of PostgreSQL's own plan, and a fence for every connected piece of
            other operators (aggregates, sorts, limits, derived tables, outer, semi and anti joins, subquery plans).
  lower     a plan in that form -> one JOIN_ORDER item per block of inner joins: the outer side of a join first, its
            inner side after it (in parentheses if it is a join itself). The inner side is what a schedule calls the
            build side: the side a hash join hashes, a nested loop scans again, a merge join may materialize.
  run       prepare the statement under the advice, read the plan PostgreSQL prepared (EXPLAIN EXECUTE), refuse it
            unless the advice is reported as matched and the plan has the arrangement asked for; then execute. A
            statement without parameters is planned once, so the executions that are timed do not plan.

What a schedule decides on this engine: the join tree and the sides of every join. What it does not: the join
algorithm, the scan method and the parallel workers, which PostgreSQL chooses by its cost model for the tree it is
given (it estimates an imposed tree as it estimates its own); the order of a scan's restrictions; the key list of a
join. PostgreSQL's documentation says of plan advice that it "can never force the choice of a plan which the planner
refused to consider in the first place": a decision outside the planner's search is out of reach here.

A plan may have several blocks of inner joins (a subquery has its own), a derived table as an input of a block, and
joins that are not inner joins, which stay where PostgreSQL puts them (JOB's and SEC-EDGAR's shapes). What the reader
cannot name is refused when it is lifted, with the reason.

    python proto/pg/pg_engine.py lift 1a | view 1a | describe 1a | advice 1a
"""
from __future__ import annotations

import json
import os
import re
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
for p in (HERE.parent, HERE.parent / "ir2", HERE.parent / "duck", HERE):
    sys.path.insert(0, str(p))
import psycopg  # noqa: E402

import ldb  # noqa: E402
import reference  # noqa: E402
import setup as pgsetup  # noqa: E402
import struct_verify as sv  # noqa: E402
from engine import Duck, Refused, _balanced  # noqa: E402  (proto/duck/engine.py: the description's reader)
from plan import Plan  # noqa: E402

NATIVE = "// postgres-native\n"   # in place of a plan text: PostgreSQL's own plan, no advice
# in place of a plan text: PostgreSQL's own planner with some planner flags off, as in Bao's hint sets (subsets of the
# join methods {hash, merge, nested loop} and of the scan methods {seq, index, index only}); used as a baseline
# that steers the optimizer, e.g. "// postgres-hints enable_nestloop=off,enable_seqscan=off"
HINTS = "// postgres-hints "
HINT_FLAGS = ("enable_hashjoin", "enable_mergejoin", "enable_nestloop", "enable_seqscan", "enable_indexscan", "enable_indexonlyscan")


def hints_of(text: str | None) -> list[str] | None:
    """The planner flags a hint-set text turns off, or None if the text is not one. Only the six flags of HINT_FLAGS,
    and only `off`, are taken."""
    s = (text or "").lstrip()
    if not s.startswith(HINTS.strip()):
        return None
    body = s[len(HINTS.strip()):].splitlines()[0].strip()
    out = []
    for item in (x.strip() for x in body.split(",") if x.strip()):
        name, _, val = item.partition("=")
        if name not in HINT_FLAGS or val != "off":
            raise Refused(f"a hint set turns off one of {', '.join(HINT_FLAGS)}; got `{item[:60]}`")
        out.append(name)
    return out


# a line in front of a plan text: the plan is one of PostgreSQL's plans of the query with some planner flags off (the
# flags of a hint set), lifted into the IR (proto/pg/oracle_start.py). The flags hold for everything done with that text:
# the description its numbers refer to, the plan advice, the prepared statement; a schedule then changes that plan within
# what the flags leave possible. e.g. "// postgres-under enable_nestloop=off" followed by "module {".
UNDER = "// postgres-under "


def under_of(text: str | None) -> tuple[tuple[str, ...], str | None]:
    """(the flags the line in front of `text` turns off, the text without the line); ((), text) without the line."""
    s = text or ""
    if not s.startswith(UNDER.strip()):
        return (), text
    first, _, rest = s.partition("\n")
    flags = []
    for item in (x.strip() for x in first[len(UNDER.strip()):].split(",") if x.strip()):
        name, _, val = item.partition("=")
        if name not in HINT_FLAGS or val != "off":
            raise Refused(f"`{UNDER.strip()}` turns off one of {', '.join(HINT_FLAGS)}; got `{item[:60]}`")
        flags.append(name)
    return tuple(sorted(set(flags))), rest


def under_line(flags) -> str:
    """The line in front of a plan text planned with `flags` off ('' for none)."""
    return UNDER + ",".join(f"{f}=off" for f in sorted(flags)) + "\n" if flags else ""


def hint_text(flags) -> str:
    return HINTS + ",".join(f"{f}=off" for f in sorted(flags)) + "\n"
JOINS = {"Nested Loop", "Hash Join", "Merge Join"}
# an outer, semi or anti join outside the blocks: its logical kind, and whether PostgreSQL's Outer input is its tested side
# (a Right join hashes or scans the preserved side again; reader.pjoin writes the preserved side first either way)
PJOIN_LOGICAL = {"Left": ("LEFT", False), "Right": ("LEFT", True), "Semi": ("SEMI", False), "Right Semi": ("SEMI", True),
                 "Anti": ("ANTI", False), "Right Anti": ("ANTI", True)}
PASS = {"Hash", "Materialize", "Memoize", "Sort", "Incremental Sort", "Gather", "Gather Merge"}   # one input, no decision of ours
SCANS = {"Seq Scan", "Index Scan", "Index Only Scan", "Bitmap Heap Scan", "Tid Scan", "Tid Range Scan",
         # a scan of a materialized common table expression: a leaf like a scan of a table. Its rows are those of the
         # expression's own plan, which hangs in the plan as an InitPlan and is a fence there; they do not depend on
         # where the scan stands, so the scan is named as a table `cte_<name>` and arranged like one.
         "CTE Scan"}
# the decisions `method` (of a join) and `access` (of a scan) and the plan advice that asks for them; PostgreSQL's
# own choice is written into the lifted plan as read-only information (pg_method, pg_access, pg_index, pg_indexes)
METHOD_OF = {"Hash Join": "hash", "Merge Join": "merge", "Nested Loop": "nested_loop"}
METHOD_TAG = {"hash": "HASH_JOIN", "merge": "MERGE_JOIN_PLAIN", "merge_materialize": "MERGE_JOIN_MATERIALIZE",
              "nested_loop": "NESTED_LOOP_PLAIN", "nested_loop_materialize": "NESTED_LOOP_MATERIALIZE",
              "nested_loop_memoize": "NESTED_LOOP_MEMOIZE"}
ACCESS_OF = {"Seq Scan": "seq", "Index Scan": "index", "Index Only Scan": "index_only", "Bitmap Heap Scan": "bitmap"}
ACCESS_TAG = {"seq": "SEQ_SCAN", "index": "INDEX_SCAN", "index_only": "INDEX_ONLY_SCAN", "bitmap": "BITMAP_HEAP_SCAN"}
TYPES = {"integer": "INTEGER", "int4": "INTEGER", "bigint": "BIGINT", "int8": "BIGINT", "smallint": "SMALLINT", "int2": "SMALLINT",
         "character varying": "VARCHAR", "varchar": "VARCHAR", "text": "VARCHAR", "character": "VARCHAR", "bpchar": "VARCHAR",
         "numeric": "DECIMAL", "double precision": "DOUBLE", "float8": "DOUBLE", "real": "FLOAT", "float4": "FLOAT", "date": "DATE",
         "boolean": "BOOLEAN", "bool": "BOOLEAN"}
_CAST = r"(?:::(?:character varying|double precision|[a-z_]\w*)(?:\(\d+(?:,\d+)?\))?(?:\[\])?)"
_RKEY = re.compile(rf"^\(?#(\d+)\.(\w+)\)?{_CAST}? = \(?#(\d+)\.(\w+)\)?{_CAST}?$")   # a key equality, columns as `#leaf.name`


def outside_literals(text: str, fn) -> str:
    """`fn` applied to the parts of an expression of PostgreSQL that are not inside a string literal ('...')."""
    parts = re.split(r"('(?:[^']|'')*')", text)
    return "".join(p if i % 2 else fn(p) for i, p in enumerate(parts))


def strip_outer(s: str) -> str:
    s = s.strip()
    while s.startswith("(") and s.endswith(")") and _balanced(s[1:-1]):
        s = s[1:-1].strip()
    return s


def conjuncts(expr: str) -> list[str]:
    """The conjuncts of a condition as PostgreSQL prints it: `(A AND B AND ...)` with every conjunct in parentheses."""
    s = strip_outer(expr)
    out, depth, quote, start, i = [], 0, False, 0, 0
    while i < len(s):
        ch = s[i]
        if ch == "'":
            quote = not quote
        elif not quote:
            depth += ch == "("
            depth -= ch == ")"
            if depth == 0 and s.startswith(" AND ", i):
                out.append(s[start:i])
                start = i + 5
                i += 4
        i += 1
    out.append(s[start:])
    return [strip_outer(c) for c in out] if len(out) > 1 else [s]


def readable(expr: str) -> str:
    """A restriction as PostgreSQL prints it, made readable (text only: nothing parses it back)."""
    s = outside_literals(expr, lambda part: re.sub(_CAST, "", part).replace(" !~~ ", " NOT LIKE ").replace(" ~~ ", " LIKE "))
    return strip_outer(re.sub(r"\((#\d+\.\w+|\w+\.\w+)\)", r"\1", s))


DATABASE = {"jobc": "job", "ceb": "job"}   # a workload that reads another workload's database (JOB-Complex, CEB: IMDB, as in ldb.py)


def with_names(j: dict, generated: str) -> dict:
    """The plan `j` of a prepared statement (EXPLAIN EXECUTE) with the advice PostgreSQL generates for the same plan of
    the bare statement. EXPLAIN EXECUTE generates none, and the reader takes the names of derived tables and the blocks
    it can offer from that advice: without it, it would read the same plan into other blocks, numbered otherwise
    (TPC-DS Q2, 14a, 14b, 33, 58, 64 were refused as `not the arrangement asked for` for that reason)."""
    return j if j.get("Generated Plan Advice") else {**j, "Generated Plan Advice": generated}


def arrangement_kept(asked: str, planned: str | None, own: str) -> bool:
    """The plan PostgreSQL prepared keeps the asked arrangement: every block asked for is planned as asked, and every
    other block, one no region of the IR covers (inside a shared or engine-specific subplan, which no candidate can
    change), is planned as in PostgreSQL's own plan. With every block asked for, this is equality."""
    blocks = lambda s: [b for b in (s or "").split(";") if b]              # noqa: E731
    leaves = lambda b: frozenset(re.findall(r"\d+", b))                     # noqa: E731
    covered = frozenset().union(*(leaves(b) for b in blocks(asked)))
    expected = blocks(asked) + [b for b in blocks(own) if not leaves(b) & covered]
    return sorted(blocks(planned)) == sorted(expected)


class Pg(Duck):
    def __init__(self, db: str | None = None, parallel: bool = True):
        self.db = db or DATABASE.get(ldb.WORKLOAD, ldb.WORKLOAD)
        self.con = psycopg.connect(pgsetup.conninfo(self.db), autocommit=True, prepare_threshold=None)   # no statement is prepared behind our back
        self.cur = self.con.cursor()
        self.version = self.one("show server_version")
        if not self.version.startswith("19"):
            raise RuntimeError(f"this engine side is written against PostgreSQL 19 (pg_plan_advice); the server is {self.version}")
        self.parallel = parallel
        if not parallel:
            self.cur.execute("SET max_parallel_workers_per_gather = 0")
        self.threads = 2            # `workers` of the plan text: no decision on this engine, a constant the check accepts
        self.cur.execute("select relname, reltuples::bigint from pg_class where relkind = 'r' and relnamespace = 'public'::regnamespace")
        self._tables = dict(self.cur.fetchall())
        self.cur.execute("select table_name, column_name, data_type from information_schema.columns where table_schema = 'public'")
        self._types: dict[str, dict[str, str]] = {}
        for t, c, ty in self.cur.fetchall():
            self._types.setdefault(t, {})[c] = TYPES.get(ty, ty.upper().replace(" ", "_"))
        self.cur.execute("select tablename, indexname, indexdef from pg_indexes where schemaname = 'public'")
        self._indexes: dict[str, dict[str, str]] = {}            # table -> index -> its key columns
        for tb, ix, df in self.cur.fetchall():
            m = re.search(r"\(([^()]*)\)\s*$", df)
            self._indexes.setdefault(tb, {})[ix] = (m.group(1) if m else "").replace(",", "")
        self._desc: dict[str, dict] = {}
        self._names: dict[str, list[dict[str, int]]] = {}
        self._under: tuple[str, ...] = ()          # the planner flags off for the session now (UNDER); the caches are those of these flags
        self._caches: dict[tuple, tuple] = {}

    def use(self, flags) -> None:
        """Plan with `flags` off from now on (none: PostgreSQL's defaults). The descriptions, names and prepared plans
        cached for a query hold for the flags they were made under, so each set of flags has caches of its own."""
        flags = tuple(sorted(set(flags or ())))
        if flags == self._under:
            return
        self._caches[self._under] = (self._desc, self._names, self.__dict__.get("_own_prepared", {}))
        self._desc, self._names, self.__dict__["_own_prepared"] = self._caches.get(flags, ({}, {}, {}))
        for f in HINT_FLAGS:
            self.cur.execute(f"RESET {f}")
        for f in flags:
            self.cur.execute(f"SET {f} = off")
        self._under = flags

    def lift(self, q: str, check: bool = True, under=None) -> str:
        """PostgreSQL's plan of `q` in the IR, planned with the flags `under` off (None: the flags in force now, which
        is what the lowering of a plan needs, as it lifts the query again under the flags of that plan). The text
        carries no UNDER line; under_line(under) is put in front of it by whoever keeps it."""
        if under is not None:
            self.use(under)
        return super().lift(q, check)

    def one(self, sql: str, args=None):
        self.cur.execute(sql, args)
        return self.cur.fetchone()[0]

    @staticmethod
    def sql_of(q: str) -> str:
        return reference.for_duckdb(ldb.query_path(q).read_text()).strip().rstrip(";")   # the text DuckDB is given

    # -- EXPLAIN
    def explain(self, sql: str, advice: str = "", serial: bool = False, statement: str | None = None) -> dict:
        """PostgreSQL's plan of `sql` (planning only) under `advice`; `statement`: of that prepared statement instead."""
        c = self.cur
        try:
            c.execute("select set_config('pg_plan_advice.advice', %s, false)", [advice])
            if serial:
                c.execute("SET max_parallel_workers_per_gather = 0")
            c.execute("EXPLAIN (FORMAT JSON, VERBOSE, PLAN_ADVICE) " + (f"EXECUTE {statement}" if statement else sql))
            return c.fetchone()[0][0]
        finally:
            if serial and self.parallel:
                c.execute("RESET max_parallel_workers_per_gather")
            if not statement:
                c.execute("select set_config('pg_plan_advice.advice', '', false)")

    @staticmethod
    def feedback(j: dict) -> list[tuple[str, str]]:
        """(advice item, status) of the advice that was supplied, as EXPLAIN reports it."""
        out = []
        for line in (j.get("Supplied Plan Advice") or "").splitlines():
            m = re.match(r"\s*(.*?)\s*/\*\s*(.*?)\s*\*/\s*$", line)
            if m:
                out.append((m.group(1), m.group(2)))
            elif line.strip():
                out.append((line.strip(), "no status"))
        return out

    def read(self, j: dict, aliases: list[str] | None = None, demote: frozenset = frozenset()) -> dict:
        """The description of a plan (the format of proto/duck/engine.py). Scans are numbered by alias, in alphabetical
        order, so that the numbers of one query are those of every plan of it.

        A block is a maximal tree of inner joins (through the operators of PASS). An input of a block that is not a
        scan of a base table is a derived table: its operators are a fence of their own, which defines the columns
        PostgreSQL prints for it (`#N.c0`, ...; N follows the scans and depends only on the scans below it), and what
        is above it reads those. Everything else (aggregates, sorts, limits, outer, semi and anti joins, the plans of
        subqueries) is part of the fence it hangs in and takes no decision."""
        root = j["Plan"]
        rel_of = lambda s: s.get("Relation Name") or "cte_" + s["CTE Name"]   # noqa: E731
        alias_of = lambda s: s.get("Alias") or rel_of(s)   # noqa: E731
        scans: list[dict] = []

        def find(n: dict) -> None:
            if n["Node Type"] in SCANS:
                scans.append(n)
                return
            if not n.get("Plans"):
                raise Refused(f"`{n['Node Type']}` is not a scan of a base table")
            for k in n["Plans"]:
                find(k)
        find(root)
        names = sorted(alias_of(s) for s in scans)
        if len(set(names)) != len(names):
            raise Refused("an alias names two scans")
        if aliases is not None and names != aliases:
            raise Refused(f"the plan scans {names}, the query's own plan {aliases}")
        index = {a: i for i, a in enumerate(names)}
        nleaf = len(names)
        table = {index[alias_of(s)]: rel_of(s) for s in scans}
        ref_re = re.compile(r"(?<![\w.#])(" + "|".join(re.escape(a) for a in sorted(names, key=len, reverse=True)) + r")\.(\w+)")
        cols: dict[int, set[str]] = {i: set() for i in index.values()}
        # a join of a block: an inner join with its two sides and nothing else. One that also carries a subplan (its
        # condition tests a correlated subquery) or an InitPlan stays where PostgreSQL puts it, as part of a fence.
        # `demote`: the joins of a block that cannot be offered (see the end of this function); they are read as the
        # joins of a fence, in their place.
        inner = lambda n: (n["Node Type"] in JOINS and n.get("Join Type") == "Inner" and id(n) not in demote   # noqa: E731
                           and all(k.get("Parent Relationship") in ("Outer", "Inner") for k in n.get("Plans", [])))

        def below(n: dict) -> list[int]:
            if n["Node Type"] in SCANS:
                return [index[alias_of(n)]]
            return [i for k in n.get("Plans", []) for i in below(k)]

        def passed(n: dict, in_block: bool = False) -> dict:
            """Through the operators with one input that are no decision of ours. Inside a block also through a partial
            aggregate: PostgreSQL 19 may aggregate one side of a join before the join (eager aggregation); the side
            is still that input of the block, and the aggregate is finished above the joins."""
            while len(n.get("Plans", [])) == 1 and (n["Node Type"] in PASS or (in_block and n["Node Type"] == "Aggregate" and n.get("Partial Mode") == "Partial")):
                n = n["Plans"][0]
            return n

        def sides(n: dict) -> dict:
            side = {k.get("Parent Relationship"): k for k in n["Plans"]}
            if set(side) != {"Outer", "Inner"}:
                raise Refused(f"`{n['Node Type']}` with inputs {sorted(side)}")
            return side

        # the derived tables: the inputs of a block that are not scans; numbered by the scans below them
        derived: list[dict] = []

        def survey(n: dict, in_block: bool = False) -> None:
            n = passed(n, in_block)
            if n["Node Type"] in SCANS:
                return
            if inner(n):
                side = sides(n)
                survey(side["Outer"], True)
                survey(side["Inner"], True)
                return
            if in_block:
                derived.append(n)
            for k in n.get("Plans", []):
                survey(k)
        survey(root)
        derived.sort(key=lambda n: sorted(below(n)))
        did = {id(n): nleaf + r for r, n in enumerate(derived)}
        top_id = nleaf + len(derived)
        containing: dict[int, set[int]] = {i: set() for i in index.values()}
        for n in derived:
            for i in below(n):
                containing[i].add(did[id(n)])
        # a column of a derived table, as PostgreSQL prints it above the table: the expression that computes it
        pats = sorted(((did[id(n)], strip_outer(o), f"#{did[id(n)]}.c{c}") for n in derived for c, o in enumerate(n.get("Output", []))),
                      key=lambda p: -len(p[1]))
        inside: list[int] = []                     # the derived tables whose operators are being read

        leaves_below = {did[id(n)]: frozenset(below(n)) for n in derived}

        def sub(expr: str) -> str:
            # While the operators of a derived table are read, only a derived table below it can be meant: a table beside
            # it may print the same expression (TPC-DS Q14b: `count(*)` in `this_year` and in `last_year`), and that
            # expression is then this table's own, not a column of the other.
            cur = leaves_below.get(inside[-1]) if inside else None

            def one(part: str) -> str:
                for N, core, rep in pats:
                    if N not in inside and (cur is None or leaves_below[N] <= cur):
                        part = re.sub(r"\(" + re.escape(core) + r"\)|(?<![\w.#])" + re.escape(core) + r"(?![\w(.])", rep, part)
                return part
            return outside_literals(expr, one) if pats else expr

        def refs(expr: str) -> str:               # `mc.movie_id` -> `#2.movie_id`, outside string literals
            def one(part: str) -> str:
                def put(m: re.Match) -> str:
                    i = index[m.group(1)]
                    # (a column of a scan may be read above a derived table that scans it: PostgreSQL prints the scan's
                    # column where the derived table passes it on, and a fence hands up the columns of its inputs)
                    cols[i].add(m.group(2))
                    return f"#{i}.{m.group(2)}"
                return ref_re.sub(put, part)
            return outside_literals(sub(expr), one)

        def leaves_of(expr: str) -> set[int]:
            return {int(i) for i in re.findall(r"#(\d+)\.", re.sub(r"'(?:[^']|'')*'", "''", expr))}

        leaves = {i: {"index": i, "table": table[i], "alias": a, "restrictions": []} for a, i in index.items()}
        found: list[dict] = []                     # the blocks, in the order in which they are met

        def condition(expr: str | None, own: int | None, ctx) -> None:
            """A condition of a scan (`own`) or of a join: a restriction of the scan, a key equality or a filter of
            the block `ctx`, or (ctx a list) one more condition of the operator outside the blocks that the scan
            is an input of."""
            for c in conjuncts(expr) if expr else []:
                r = refs(c)
                used = leaves_of(r)
                if own is not None and used <= {own}:
                    if r not in leaves[own]["restrictions"]:
                        leaves[own]["restrictions"].append(r)
                    continue
                if isinstance(ctx, list):
                    ctx.append(r)
                    continue
                if ctx is None:
                    if own is None:
                        raise Refused(f"a condition over two tables outside a block of joins: {c[:120]}")
                    if r not in leaves[own]["restrictions"]:     # a scan inside a subplan that reads a column of the
                        leaves[own]["restrictions"].append(r)    # query around it: a restriction of that scan
                    continue
                m = _RKEY.match(r)
                if m and m.group(1) != m.group(3):
                    pair = [f"#{m.group(1)}.{m.group(2)}", f"#{m.group(3)}.{m.group(4)}"]
                    if pair not in ctx["equalities"] and pair[::-1] not in ctx["equalities"]:
                        ctx["equalities"].append(pair)
                elif r not in ctx["filters"]:
                    ctx["filters"].append(r)

        def scan(n: dict, ctx) -> int:
            i = index[alias_of(n)]
            for k in ("Index Cond", "Recheck Cond", "Filter"):
                condition(n.get(k), i, ctx)
            info = {"pg_access": ACCESS_OF.get(n["Node Type"], n["Node Type"].lower().replace(" ", "_"))}
            ix = n.get("Index Name") or next((k.get("Index Name") for k in n.get("Plans", []) if k.get("Index Name")), None)
            if ix:
                info["pg_index"] = ix
            if self._indexes.get(table[i]):
                info["pg_indexes"] = "; ".join(f"{k} on ({v})" for k, v in sorted(self._indexes[table[i]].items()))
            leaves[i]["info"] = info
            return i

        def first_agg(n: dict) -> dict | None:     # the aggregate that the operators with one input lead down to
            while n["Node Type"] not in JOINS | SCANS:
                if n["Node Type"] == "Aggregate":
                    return n
                kids = [k for k in n.get("Plans", []) if k.get("Parent Relationship") not in ("InitPlan", "SubPlan")]
                if len(kids) != 1:
                    return None
                n = kids[0]
            return None

        def out_type(o: str) -> str:
            o = strip_outer(o)
            m = re.fullmatch(r"(?:(?:max|min)\()?(\w+)\.(\w+)\)?", o)
            if m and m.group(1) in index:
                return self._types.get(table[index[m.group(1)]], {}).get(m.group(2), "VARCHAR")
            return "DECIMAL" if re.match(r"(sum|avg)\(", o) else "BIGINT" if o.startswith("count(") else "VARCHAR"

        def fence(n: dict, N: int, typed: bool) -> dict:
            """The operators from `n` down to the blocks and scans below it, as one piece: its first operator lists
            the columns the piece hands up."""
            agg = first_agg(n)
            exprs = [[readable(refs(e)), f"c{k}", out_type(e) if typed else "VARCHAR"] for k, e in enumerate(n.get("Output", []))]
            return {"op": "AGGREGATE" if agg is not None else "PROJECTION", "exprs": exprs, "groups": len((agg or {}).get("Group Key", [])),
                    "defs": [[f"#{N}.c{k}", e[2]] for k, e in enumerate(exprs)], "children": [conv(n, None)]}

        def tree(n: dict, blk: dict) -> dict:
            n = passed(n, True)
            t = n["Node Type"]
            if t in SCANS:
                i = scan(n, blk)
                blk["leaves"].append({"id": i, "base": True})
                blk["inputs"][i] = {"scan": i}
                return {"leaf": i, "rows": n["Plan Rows"], "operator": t}
            if inner(n):
                side = sides(n)
                blk["nodes"].append(id(n))
                for k in ("Hash Cond", "Merge Cond", "Join Filter"):
                    condition(n.get(k), None, blk)
                for o in n.get("Output", []):
                    refs(o)
                # the outer side probes (left), the inner side is hashed or scanned again (right): the reader's convention
                m = METHOD_OF[t] + ("_" + side["Inner"]["Node Type"].lower() if t != "Hash Join" and side["Inner"]["Node Type"] in ("Materialize", "Memoize") else "")
                return {"rows": n["Plan Rows"], "keys": [None], "left": tree(side["Outer"], blk), "right": tree(side["Inner"], blk), "method": t,
                        "info": {"pg_method": m}}
            N = did[id(n)]                         # a derived table
            inside.append(N)
            try:
                node = fence(n, N, True)
            finally:
                inside.pop()
            blk["leaves"].append({"id": N, "base": False})
            blk["inputs"][N] = node
            return {"leaf": N, "rows": n["Plan Rows"], "operator": t}

        def conv(n: dict, ctx) -> dict:
            """The plan below `n` in the description's form: a scan, a block, or an operator outside the blocks. An
            operator with one input and no condition of its own is not written: it is part of the fence it is in."""
            while n["Node Type"] in PASS and len(n.get("Plans", [])) == 1:
                for e in n.get("Sort Key", []):
                    refs(e)
                n = n["Plans"][0]
            t = n["Node Type"]
            if t in SCANS:
                return {"scan": scan(n, ctx)}
            if inner(n):
                blk = {"leaves": [], "inputs": {}, "equalities": [], "filters": [], "nodes": []}
                found.append(blk)
                blk["tree"] = tree(n, blk)
                blk["node"] = {"block": None, "inputs": None}
                return blk["node"]
            for k in ("Group Key", "Sort Key"):
                for e in n.get(k, []):
                    refs(e)
            conds: list[str] = []
            for k in ("Hash Cond", "Merge Cond", "Join Filter", "Filter", "One-Time Filter"):
                for c in conjuncts(n[k]) if n.get(k) else []:
                    conds.append(refs(c))
            kids = [conv(k, conds if t in JOINS else None) for k in n.get("Plans", [])]
            if len(kids) == 1 and not conds and t not in JOINS:
                return kids[0]
            d = {"op": "JOIN" if t in JOINS else "HAVING" if t == "Aggregate" else t.upper().replace(" ", "_"),
                 "exprs": [[readable(c), "", "BOOLEAN"] for c in conds], "defs": [], "children": kids}
            if t in JOINS:
                d["join"] = str(n.get("Join Type", "")).upper().replace(" ", "_")
                pjoin(n, d, conds, kids)
            return d

        def ids_under(n: dict) -> set[int]:
            """The scans below `n` and the derived tables made of them: what a column `#k.c` below `n` can name."""
            s = set(below(n))
            return s | {did[id(m)] for m in derived if set(below(m)) <= s}

        def pjoin(n: dict, d: dict, conds: list[str], kids: list[dict]) -> None:
            """An outer, semi or anti join outside the blocks, written in its logical orientation: the preserved side
            first, the tested side second, a key equality with its preserved column first, the conditions sorted. Which
            side PostgreSQL makes the inner one (a Right join, a Right Anti join) and the algorithm are its decisions
            (`pg_pjoin`): the text is the same whichever it takes, so a schedule may change them (proto/duck/engine.py
            writes them on the fence when the join is the fence's one join over its two inputs)."""
            jt = str(n.get("Join Type", ""))
            if jt not in PJOIN_LOGICAL or len(n.get("Plans", [])) != 2:
                return
            side = {k.get("Parent Relationship"): k for k in n["Plans"]}
            if set(side) != {"Outer", "Inner"}:
                return
            logical, swap = PJOIN_LOGICAL[jt]
            left, right = (side["Inner"], side["Outer"]) if swap else (side["Outer"], side["Inner"])
            L, R = ids_under(left), ids_under(right)

            def balanced(s: str) -> bool:
                depth = 0
                for ch in s:
                    depth += (ch == "(") - (ch == ")")
                    if depth < 0:
                        return False
                return depth == 0

            def orient(c: str) -> str:
                m = _RKEY.match(c)
                if not (m and int(m.group(1)) in R and int(m.group(3)) in L):
                    return c
                core = c[1:-1] if c.startswith("(") and c.endswith(")") and balanced(c[1:-1]) else c
                a, b = core.split(" = ", 1)
                if not (balanced(a) and balanced(b)):
                    return c
                return f"({b} = {a})" if core is not c else f"{b} = {a}"
            at = lambda x: next(i for i, k in enumerate(n["Plans"]) if k is x)   # noqa: E731
            d["children"] = [kids[at(left)], kids[at(right)]]
            d["exprs"] = sorted([[readable(orient(c)), "", "BOOLEAN"] for c in conds])
            d["join"] = logical
            t, inner = n["Node Type"], side["Inner"]
            m = METHOD_OF[t] + ("_" + inner["Node Type"].lower() if t != "Hash Join" and inner["Node Type"] in ("Materialize", "Memoize") else "")
            d["pg_pjoin"] = {"method": m, "build": "left" if swap else "right"}

        plan = fence(root, top_id, False)

        def text(t: dict) -> str:
            return str(t["leaf"]) if "leaf" in t else f"({text(t['left'])} {text(t['right'])})"

        def disabled(n: dict) -> bool:
            return bool(n.get("Disabled")) or any(disabled(k) for k in n.get("Plans", []))
        # the blocks in an order that does not depend on the plan: by their smallest scan
        found.sort(key=lambda b: min([lf["id"] for lf in b["leaves"] if lf["base"]] or [min(i for i, ds in containing.items() if ds & {lf["id"] for lf in b["leaves"]})]))
        blocks, arrangements = [], []
        for bi, b in enumerate(found):
            b["leaves"].sort(key=lambda lf: lf["id"])
            b["node"]["block"], b["node"]["inputs"] = bi, [b["inputs"][lf["id"]] for lf in b["leaves"]]
            blocks.append({"leaves": b["leaves"], "equalities": b["equalities"], "filters": b["filters"]})
            arrangements.append({"tree": b["tree"], "arrangement": text(b["tree"]), "shared": False})
        for i, lf in leaves.items():
            ty = self._types.get(lf["table"], {})
            lf["columns"] = [[c, ty.get(c, "VARCHAR")] for c in sorted(cols[i])]
        # The names PostgreSQL's advice has for the inputs of the blocks. EXPLAIN makes aliases unique with a number
        # (`lineitem_1`), advice names a scan by its alias in its own subquery (`lineitem@unnamed_subquery`,
        # `region@expr_1`, `lineitem@revenue`). A scan below a named subplan (SubPlan expr_1, InitPlan expr_1, CTE
        # revenue) has that subplan's name; one that the advice names without a subquery keeps its alias; for any
        # other the one name left with its alias is taken. A derived table is the subquery its scans are in; one whose
        # scans are in none (a semi join that PostgreSQL orders with the block's joins) is written as its own join
        # order, the way PostgreSQL writes it, which is kept as PostgreSQL made it.
        generated = j.get("Generated Plan Advice", "") or ""
        # every relation the advice names (an item may run over several lines; a word before `(` is the item's kind,
        # one after `.` an index)
        known: set[str] = set(re.findall(r"(?<![.\w@])([A-Za-z_]\w*(?:@\w+)?)(?![.\w@(])", generated))
        context: dict[str, str | None] = {}

        def contexts(n: dict, ctx: str | None) -> None:
            if n.get("Subplan Name"):
                ctx = n["Subplan Name"].split()[-1]
            if n["Node Type"] in SCANS:
                context[alias_of(n)] = ctx
                return
            for k in n.get("Plans", []):
                contexts(k, ctx)
        contexts(root, None)
        idents: dict[int, object] = {}
        taken: set[str] = set()
        base = lambda a: re.sub(r"_\d+$", "", a)   # noqa: E731
        for a, i in index.items():                 # below a named subplan
            c = context.get(a)
            cand = next((x for x in (f"{a}@{c}", f"{base(a)}@{c}") if c and x in known and x not in taken), None)
            if cand:
                idents[i] = cand
                taken.add(cand)
        for a, i in index.items():                 # named without a subquery
            if i not in idents and a in known and a not in taken:
                idents[i] = a
                taken.add(a)
        for a, i in index.items():                 # the one name left with this alias
            if i not in idents:
                left = sorted(x for x in known if "@" in x and x.split("@")[0] == base(a) and x not in taken)
                idents[i] = left[0] if len(left) == 1 else (a if not known else None)
                if idents[i]:
                    taken.add(idents[i])
        def join_order(n: dict) -> list[str] | None:
            """The join order of a subtree of joins over scans, as a JOIN_ORDER item lists it (outer side first)."""
            # through every operator with one input: PostgreSQL lists the relations of a side that it makes unique
            # or sorts with the joins around it
            while n["Node Type"] not in SCANS and n["Node Type"] not in JOINS and len(n.get("Plans", [])) == 1:
                n = n["Plans"][0]
            if n["Node Type"] in SCANS:
                x = idents.get(index[alias_of(n)])
                return [x] if isinstance(x, str) else None
            side = {k.get("Parent Relationship"): k for k in n.get("Plans", [])}
            if n["Node Type"] not in JOINS or set(side) != {"Outer", "Inner"}:
                return None
            outer, inn = join_order(side["Outer"]), join_order(side["Inner"])
            if outer is None or inn is None:
                return None
            return outer + [inn[0] if len(inn) == 1 else "(" + " ".join(inn) + ")"]
        for n in derived:
            quals = {x.split("@", 1)[1] if isinstance(x, str) and "@" in x else None for x in (idents.get(i) for i in below(n))}
            if len(quals) == 1 and None not in quals and quals != {context.get(names[below(n)[0]])}:
                name = quals.pop()                        # the subquery its scans are in (not the subplan around the block)
                # A subquery written inside a common table expression carries that expression's name in the advice
                # (`cs_ui@cross_sales`, TPC-DS Q64): the bare name is then unknown to PostgreSQL, and a JOIN_ORDER item
                # written with it conflicts with PostgreSQL's own item for the same block.
                if name not in known:
                    qualified = sorted(x for x in known if "@" in x and x.split("@", 1)[0] == name and x not in taken)
                    if len(qualified) == 1:
                        name = qualified[0]
                        taken.add(name)
                idents[did[id(n)]] = name
            else:
                idents[did[id(n)]] = join_order(n)        # a list: several items of a join order, or None
        # A derived table that has no name yet is a subquery whose alias the plan does not show (a set operation, an
        # aggregate over several subqueries). PostgreSQL's own JOIN_ORDER item for the block has it: the item is the
        # block's arrangement with the names known so far, and what stands in the place of the derived table is its name.
        items: list[list[str]] = []
        for m in re.finditer(r"JOIN_ORDER\(", generated):
            depth, k = 1, m.end()
            while k < len(generated) and depth:
                depth += generated[k] == "("
                depth -= generated[k] == ")"
                k += 1
            items.append(re.findall(r"\(|\)|[^\s()]+", generated[m.end():k - 1]))

        def pattern(t: dict, top: bool = True) -> list:
            """The block's own arrangement as the tokens of a JOIN_ORDER item; None stands for one unnamed input."""
            if "leaf" in t:
                x = idents.get(t["leaf"])
                return [None] if x is None else re.findall(r"\(|\)|[^\s()]+", " ".join(x) if isinstance(x, list) else x)
            inner_side = pattern(t["right"], False)
            if "leaf" not in t["right"] or len(inner_side) > 1:
                inner_side = ["("] + inner_side + [")"]
            return pattern(t["left"], top) + inner_side
        idents["#items"] = [list(it) for it in items]        # PostgreSQL's own JOIN_ORDER items, as tokens (advice_of)
        idents["#semi"] = [m.group(0) for m in re.finditer(r"SEMIJOIN_(?:NON_)?UNIQUE\((?:[^()]|\([^()]*\))*\)", generated)]
        def bind_blocks() -> None:
            for blk in found:
                want = pattern(blk["tree"])
                if None not in want:
                    continue
                fits = [it for it in items if len(it) == len(want) and all(w is None and x not in "()" or w == x for w, x in zip(want, it))]
                if len(fits) > 1:
                    # Several items fit (the branches of a UNION ALL join tables of the same shape, each in its own unnamed
                    # subquery): an unnamed input then has to carry its own alias in the item (`store_sales@unnamed_subquery_3`
                    # for the scan whose alias is `store_sales` or `store_sales_2`).
                    def aliases_of(t: dict) -> list:
                        if "leaf" in t:
                            return [(base(names[t["leaf"]]) if t["leaf"] < len(names) else "") if idents.get(t["leaf"]) is None else None]
                        return aliases_of(t["left"]) + aliases_of(t["right"])
                    al = iter(aliases_of(blk["tree"]))
                    want_alias = [next(al) if w is None else None for w in want]
                    fits = [it for it in fits if all(w is not None or wa == "" or x.split("@", 1)[0] == wa for w, x, wa in zip(want, it, want_alias))
                            and not any(x in taken for w, x in zip(want, it) if w is None)]
                if len(fits) == 1:
                    named = iter(x for w, x in zip(want, fits[0]) if w is None)

                    def bind(t: dict) -> None:
                        if "leaf" in t:
                            if idents.get(t["leaf"]) is None:
                                idents[t["leaf"]] = next(named)
                                taken.add(idents[t["leaf"]])
                        else:
                            bind(t["left"])
                            bind(t["right"])
                    bind(blk["tree"])
        bind_blocks()
        # Two scans of the same table in two subqueries that the plan does not name (TPC-DS Q14b: `this_year` and
        # `last_year` both read store_sales, item, date_dim and cross_items) leave two names for one alias, also after the items above. The join that
        # brings the two subqueries together tells them apart: PostgreSQL's own JOIN_ORDER item for it lists the two
        # subqueries, outer side first, and the plan says which scan is below the outer side.
        scan_path: dict[str, list] = {}

        def record(n: dict, path: list) -> None:
            if n["Node Type"] in SCANS:
                scan_path[alias_of(n)] = path + [n]
                return
            for k in n.get("Plans", []):
                record(k, path + [n])
        record(root, [])
        pairs_of_names = [m.group(1).split() for m in re.finditer(r"JOIN_ORDER\(([^()]*)\)", generated) if len(m.group(1).split()) == 2]
        told_apart = False
        unnamed: dict[str, list] = {}
        for a, i in index.items():
            if idents.get(i) is None:
                unnamed.setdefault(base(a), []).append((a, i))
        for b, members in unnamed.items():
            cands = sorted(x for x in known if "@" in x and x.split("@")[0] == b and x not in taken)
            if len(members) != 2 or len(cands) != 2:
                continue
            quals = [c.split("@", 1)[1] for c in cands]
            item = next((it for it in pairs_of_names if sorted(it) == sorted(quals)), None)
            (a1, i1), (a2, i2) = members
            p1, p2 = scan_path.get(a1), scan_path.get(a2)
            if item is None or not p1 or not p2:
                continue
            k = 0
            while k < min(len(p1), len(p2)) and p1[k] is p2[k]:
                k += 1
            if k == 0 or k >= len(p1) or k >= len(p2) or p1[k - 1]["Node Type"] not in JOINS:
                continue
            sides = (p1[k].get("Parent Relationship"), p2[k].get("Parent Relationship"))
            if set(sides) != {"Outer", "Inner"}:
                continue
            first, second = (i1, i2) if sides[0] == "Outer" else (i2, i1)
            idents[first], idents[second] = f"{b}@{item[0]}", f"{b}@{item[1]}"
            taken.update((idents[first], idents[second]))
            told_apart = True

        if told_apart:                              # the derived tables of the blocks these scans are in, now that the scans have names
            bind_blocks()
        # A block is offered only if it can be given back: every input has a name in PostgreSQL's advice, and every
        # join of PostgreSQL's own tree has a key equality between its two sides (a schedule writes no cross product).
        # The joins of any other block are read again as the joins of a fence: the query is lifted, that part is not
        # arranged.
        owned = {"blocks": [{"leaves": b["leaves"]} for b in found], "plan": plan}
        for b in owned["blocks"]:
            b["owner"] = {}
        self._owners(plan, owned)

        def keyless(b: dict, owner: dict) -> bool:
            side_of = lambda c: owner.get(int(c[1:].split(".", 1)[0]))   # noqa: E731

            def go(t: dict):
                if "leaf" in t:
                    return {t["leaf"]}, False
                (lo, bad1), (ro, bad2) = go(t["left"]), go(t["right"])
                keyed = any({side_of(x), side_of(y)} & lo and {side_of(x), side_of(y)} & ro for x, y in b["equalities"])
                return lo | ro, bad1 or bad2 or not keyed
            return go(b["tree"])[1]
        out_of = [b for b, o in zip(found, owned["blocks"])
                  if any(idents.get(lf["id"]) is None for lf in b["leaves"]) or keyless(b, o["owner"])]
        if out_of:
            return self.read(j, aliases, demote | frozenset(x for b in out_of for x in b["nodes"]))
        return {"ok": True, "leaves": [leaves[i] for i in range(nleaf)], "blocks": blocks, "plan": plan,
                "arrangements": arrangements, "arrangement": ";".join(a["arrangement"] for a in arrangements),
                "scans": {str(i): None for i in range(nleaf)}, "fixed": [], "idents": idents,
                "feedback": self.feedback(j), "disabled": disabled(root), "generated": generated,
                "tops": [], "optimizations": 1}

    def advice_of(self, idents, tree: str) -> str:
        """An arrangement (one tree `(outer inner)` per block, over the numbers of its inputs) as JOIN_ORDER items: the
        outer side first, the inner side after it, in parentheses if it is a join itself. `idents`: the name of every
        input in PostgreSQL's advice (a list of aliases will do for scans of one statement level).

        PostgreSQL orders more than a block in one item: a semi join, an outer join or a join with a subplan stands in
        the same join order as the inner joins around it. So the items are PostgreSQL's own (`#items` of `idents`, from
        the advice it generates for its plan), each with the part that is a block replaced by the arrangement asked for
        and everything else as PostgreSQL made it; the items on how a semi join is carried out (`#semi`) go with them.
        A block that no item of PostgreSQL holds as one part gets an item of its own."""
        name = (lambda i: idents[i]) if not isinstance(idents, dict) else (lambda i: idents.get(i))
        blocks = []
        for part in [p for p in tree.split(";") if p]:
            toks = re.findall(r"\(|\)|\d+", part)
            pos = [0]

            def parse():
                tok = toks[pos[0]]
                pos[0] += 1
                if tok != "(":
                    return int(tok)
                a = parse()
                b = parse()
                pos[0] += 1          # the closing parenthesis
                return (a, b)
            blocks.append(parse())

        def one(i: int) -> list[str]:
            x = name(i)
            if x is None:
                raise Refused("PostgreSQL's advice has no name for a derived table of this plan")
            return list(x) if isinstance(x, (list, tuple)) else [x]

        def order(t) -> list[str]:
            if isinstance(t, int):
                return one(t)
            outer, inn = t
            side = one(inn) if isinstance(inn, int) else order(inn)
            return order(outer) + ([side[0]] if isinstance(inn, int) and len(side) == 1 else ["(" + " ".join(side) + ")"])
        own = isinstance(idents, dict) and idents.get("#items")
        if not own:
            return "\n".join("JOIN_ORDER(" + " ".join(order(b)) + ")" for b in blocks)

        # PostgreSQL's items as trees of (outer, inner) over relation names
        def tree_of(tokens: list[str]):
            pos = [0]

            def seq():
                elems = []
                while pos[0] < len(tokens) and tokens[pos[0]] != ")":
                    if tokens[pos[0]] == "(":
                        pos[0] += 1
                        elems.append(seq())
                        pos[0] += 1
                    else:
                        elems.append(tokens[pos[0]])
                        pos[0] += 1
                t = elems[0]
                for e in elems[1:]:
                    t = (t, e)
                return t
            return seq()

        def rels(t) -> frozenset:
            return frozenset([t]) if isinstance(t, str) else rels(t[0]) | rels(t[1])

        def find(t, want: frozenset):
            if rels(t) == want:
                return t
            if isinstance(t, str):
                return None
            return find(t[0], want) or find(t[1], want)

        def put(t, want: frozenset, new):
            if rels(t) == want:
                return new
            if isinstance(t, str):
                return t
            return (put(t[0], want, new), put(t[1], want, new))

        def text(t) -> list[str]:
            if isinstance(t, str):
                return [t]
            return text(t[0]) + ([t[1]] if isinstance(t[1], str) else ["(" + " ".join(text(t[1])) + ")"])
        items = [tree_of(list(tk)) for tk in own]
        names_of = lambda i: frozenset(x for x in re.findall(r"[^\s()]+", " ".join(one(i))))   # noqa: E731
        leaves_of = lambda b: [b] if isinstance(b, int) else leaves_of(b[0]) + leaves_of(b[1])   # noqa: E731
        alone = []
        for b in sorted(blocks, key=lambda b: len(leaves_of(b))):      # a block inside an input of another one first
            want = frozenset().union(*(names_of(i) for i in leaves_of(b)))
            k = next((k for k, t in enumerate(items) if find(t, want) is not None), None)
            if k is None:
                alone.append("JOIN_ORDER(" + " ".join(order(b)) + ")")
                continue

            def build(t):
                if isinstance(t, int):
                    part = find(items[k], names_of(t))
                    if part is None:
                        raise Refused("an input of a block is not one part of PostgreSQL's join order")
                    return part
                return (build(t[0]), build(t[1]))
            items[k] = put(items[k], want, build(b))
        return "\n".join(["JOIN_ORDER(" + " ".join(text(t)) + ")" for t in items] + alone + list(idents.get("#semi") or []))

    def describe(self, sql: str, tree: str | None = None, aliases: list[str] | None = None, idents: dict | None = None) -> dict:
        """The description of PostgreSQL's plan of `sql` (planning only), under a join order if `tree` is given
        (`idents`: the names of the inputs in the advice; without it the aliases, which do for one statement level)."""
        try:
            advice = self.advice_of(idents or aliases, tree) if tree else ""
            d = self.read(self.explain(sql, advice), aliases)
        except (psycopg.Error, Refused) as e:
            return {"ok": False, "error": str(e)[:400]}
        d["imposed"] = bool(tree) and bool(d["feedback"]) and all(s == "matched" for _, s in d["feedback"]) and not d["disabled"]
        return d

    def description(self, q: str) -> dict:
        """The description of PostgreSQL's own plan of query `q` (cached). The row estimates of its joins are read from
        the same join order planned without parallel workers (below a Gather a plan shows rows per worker), those of
        its scans from the single-table statement with the restrictions the plan puts on the table (a scan that is
        repeated for every outer row shows rows per repetition)."""
        if q not in self._desc:
            sql = self.sql_of(q)
            d = self.describe(sql)
            if not d.get("ok"):
                raise Refused(d.get("error", "no description"))
            aliases = [lf["alias"] for lf in d["leaves"]]
            if d["blocks"]:
                if any(d["idents"].get(lf["id"]) is None for blk in d["blocks"] for lf in blk["leaves"]):   # (a list is a name)
                    raise Refused("PostgreSQL's advice has no name for a derived table of this plan")
                s = self.read(self.explain(sql, self.advice_of(d["idents"], d["arrangement"]), serial=True), aliases)
                if s["arrangement"] == d["arrangement"]:
                    def rows(t: dict, u: dict) -> None:
                        if "leaf" not in t:
                            t["rows"] = u["rows"]
                            rows(t["left"], u["left"])
                            rows(t["right"], u["right"])
                        elif str(t["leaf"]) not in d["scans"]:
                            t["rows"] = u["rows"]              # a derived table
                    for a, b in zip(d["arrangements"], s["arrangements"]):
                        rows(a["tree"], b["tree"])
                d["estimates_from_serial_plan"] = s["arrangement"] == d["arrangement"]
            for lf in d["leaves"]:
                where = " AND ".join(f"({self.pg_text(r, aliases)})" for r in lf["restrictions"])
                try:        # not for a scan of a common table expression, nor for a restriction that tests a subplan
                    j = self.explain(f"SELECT 1 FROM {lf['table']} AS {lf['alias']}" + (f" WHERE {where}" if where else ""), serial=True)
                    d["scans"][str(lf["index"])] = j["Plan"]["Plan Rows"]
                except psycopg.Error:
                    pass
            for arr in d["arrangements"]:
                def leaf_rows(t: dict) -> None:
                    if "leaf" in t:
                        if str(t["leaf"]) in d["scans"]:
                            t["rows"] = d["scans"][str(t["leaf"])]
                    else:
                        leaf_rows(t["left"])
                        leaf_rows(t["right"])
                leaf_rows(arr["tree"])
            for lf in d["leaves"]:                # the text a writer of schedules reads
                lf["restrictions"] = [readable(r) for r in lf["restrictions"]]
            for blk in d["blocks"]:
                blk["owner"] = {}
                blk["filters"] = [readable(f) for f in blk["filters"]]
            self._owners(d["plan"], d)
            for blk in d["blocks"]:      # a key equality with a column from outside the block (a subplan's reference to
                inside = lambda c: int(c[1:].split(".", 1)[0]) in blk["owner"]   # noqa: E731   the query around it): a filter
                for pair in [p for p in blk["equalities"] if not (inside(p[0]) and inside(p[1]))]:
                    blk["equalities"].remove(pair)
                    blk["filters"].append(readable(f"({pair[0]} = {pair[1]})"))
            for b in range(len(d["blocks"])):
                self._one_column_per_leaf(d, b)
            try:                                   # the names and types of the result columns
                self.cur.execute(f"SELECT * FROM ({sql}) AS dbq_result LIMIT 0")
                desc = self.cur.description or []
                if len(desc) == len(d["plan"]["exprs"]):
                    for e, df, c in zip(d["plan"]["exprs"], d["plan"]["defs"], desc):
                        ty = self.con.adapters.types.get(c.type_code)
                        e[1], e[2] = c.name, TYPES.get(ty.name if ty else "", "VARCHAR")
                        df[1] = e[2]
            except psycopg.Error:
                pass
            self._desc[q] = d
        return self._desc[q]

    @staticmethod
    def pg_text(expr: str, aliases: list[str]) -> str:
        """`#2.note` back to `mc.note` (a restriction given back to PostgreSQL in a single-table statement)."""
        return outside_literals(expr, lambda part: re.sub(r"#(\d+)\.(\w+)", lambda m: f"{aliases[int(m.group(1))]}.{m.group(2)}", part))

    # -- lower
    def lower(self, q: str, ir: str) -> tuple[str, int]:
        tree, workers = super().lower(q, ir, allow=("method", "access", "fence_join"))
        if workers != self.threads:
            raise Refused("`workers` is no decision on this engine: PostgreSQL chooses the parallel workers of a plan")
        return tree, workers

    @staticmethod
    def fence_decisions(ir: str) -> list[dict]:
        """The decisions of a plan on the joins outside its blocks (proto/ir2/schedule.py `fence_join_decidable`): per
        fence that has some, the scans of the preserved side and of the tested side, the `method` and `build` written,
        and what PostgreSQL chose for its own plan (`pg_method`, `pg_build`)."""
        plan, out = Plan(ir), []
        for o in plan.ops:
            if o.kind != "fence":
                continue
            dec = dict(re.findall(r'\b(method|build|pg_method|pg_build) = "(\w+)"', o.text.splitlines()[-1]))
            if not {"method", "build"} & set(dec):
                continue
            if "pg_build" not in dec or len(o.operands) != 2:
                raise Refused(f"`{plan.name.get(id(o), 'fence')}`: its join is not one this engine side lets a schedule set")
            left, right = (frozenset(plan.scans_below(plan.by[v])) for v in o.operands)
            out.append({"left": left, "right": right, "method": dec.get("method"), "build": dec.get("build"),
                        "pg_method": dec.get("pg_method"), "pg_build": dec["pg_build"]})
        return out

    @staticmethod
    def fence_advice(d: dict, advice: str, fz: list[dict]) -> str:
        """`advice` with the decisions `fz` (fence_decisions) on the joins outside the blocks: a join's sides put in the
        order its `build` asks for (the outer side first in PostgreSQL's JOIN_ORDER item that holds the join), and its
        `method` as the item of that algorithm, named by the inner side as PostgreSQL's advice names it."""
        if not fz:
            return advice
        alias_no = {lf["alias"]: lf["index"] for lf in d["leaves"]}

        def names(aliases: frozenset) -> frozenset:
            out = set()
            for a in aliases:
                x = d["idents"].get(alias_no.get(a, -1))
                if not isinstance(x, str):
                    raise Refused(f"PostgreSQL's advice has no name for `{a}`")
                out.add(x)
            return frozenset(out)

        def tree_of(s: str):
            toks, pos = re.findall(r"\(|\)|[^\s()]+", s), [0]

            def seq():
                elems = []
                while pos[0] < len(toks) and toks[pos[0]] != ")":
                    if toks[pos[0]] == "(":
                        pos[0] += 1
                        elems.append(seq())
                        pos[0] += 1
                    else:
                        elems.append(toks[pos[0]])
                        pos[0] += 1
                t = elems[0]
                for e in elems[1:]:
                    t = (t, e)
                return t
            return seq()

        def rels(t) -> frozenset:
            return frozenset([t]) if isinstance(t, str) else rels(t[0]) | rels(t[1])

        def find(t, want: frozenset):
            if rels(t) == want:
                return t
            return None if isinstance(t, str) else find(t[0], want) or find(t[1], want)

        def put(t, want: frozenset, new):
            if rels(t) == want:
                return new
            return t if isinstance(t, str) else (put(t[0], want, new), put(t[1], want, new))

        def text(t) -> list[str]:
            if isinstance(t, str):
                return [t]
            return text(t[0]) + ([t[1]] if isinstance(t[1], str) else ["(" + " ".join(text(t[1])) + ")"])
        lines, add = advice.splitlines(), []
        for f in fz:
            L, R = names(f["left"]), names(f["right"])
            inner = R if (f["build"] or f["pg_build"]) == "right" else L
            if f["build"]:
                for k, line in enumerate(lines):
                    if not line.startswith("JOIN_ORDER("):
                        continue
                    t = tree_of(line[len("JOIN_ORDER("):-1])
                    node = find(t, L | R)
                    if node is None:
                        continue
                    if isinstance(node, str) or {rels(node[0]), rels(node[1])} != {L, R}:
                        raise Refused("PostgreSQL's join order joins the two sides of this join in another way")
                    new = node if rels(node[1]) == inner else (node[1], node[0])
                    lines[k] = "JOIN_ORDER(" + " ".join(text(put(t, L | R, new))) + ")"
                    break
                else:
                    raise Refused("no item of PostgreSQL's join order holds this join")
            if f["method"]:
                arg = sorted(inner)
                add.append(f"{METHOD_TAG[f['method']]}({arg[0] if len(arg) == 1 else '(' + ' '.join(arg) + ')'})")
        return "\n".join(lines + add)

    @staticmethod
    def fence_mismatch(got: dict, fz: list[dict]) -> str:
        """'' when the plan PostgreSQL prepared (its description `got`) carries out every decision of `fz` on the
        joins outside the blocks, else what differs."""
        def scans_in(x: dict) -> set:
            if "scan" in x:
                return {got["leaves"][x["scan"]]["alias"]}
            kids = x.get("inputs") if "block" in x else x.get("children", [])
            return set().union(*(scans_in(k) for k in kids)) if kids else set()
        found = []

        def walk(x: dict) -> None:
            if "op" in x:
                if x.get("pg_pjoin"):
                    found.append((frozenset(scans_in(x["children"][0])), frozenset(scans_in(x["children"][1])), x["pg_pjoin"]))
                for k in x.get("children", []):
                    walk(k)
            elif "block" in x:
                for k in x["inputs"]:
                    walk(k)
        walk(got["plan"])
        for f in fz:
            hit = [pj for lft, rgt, pj in found if (lft, rgt) == (f["left"], f["right"])]
            if not hit:
                return f"no join of {sorted(f['left'])} with {sorted(f['right'])} in the plan PostgreSQL prepared"
            if (f["build"] and hit[0]["build"] != f["build"]) or (f["method"] and hit[0]["method"] != f["method"]):
                return f"the join of {sorted(f['left'])} with {sorted(f['right'])}: asked {f['method']}/{f['build']}, planned {hit[0]['method']}/{hit[0]['build']}"
        return ""

    def advice_items(self, q: str, ir: str) -> list[str]:
        """The plan advice for the decisions `method` (a join's algorithm, named by its inner side as the advice
        names it) and `access` (how a scan reads its table). A decision that is not written is left to PostgreSQL."""
        from plan import decisions
        if q not in self._names:
            self.lift(q)
        d = self.description(q)
        idents, alias_no = d["idents"], {lf["alias"]: lf["index"] for lf in d["leaves"]}
        table_of = {lf["alias"]: lf["table"] for lf in d["leaves"]}
        plan, items, done = Plan(ir), [], set()

        def name_of(leaves: list[int]) -> str:
            names = [idents.get(i) for i in leaves]
            if None in names:
                raise Refused("PostgreSQL's advice has no name for a derived table of this plan")
            if any(not isinstance(x, str) for x in names):     # a derived table named only by a join order (a list)
                raise Refused("PostgreSQL's advice names this join's inner side only through a join order")
            return names[0] if len(names) == 1 else "(" + " ".join(sorted(names)) + ")"
        for index in self._names[q]:
            reg = plan.region_of(index)

            def go(t) -> None:
                if t.kind != "join":
                    return
                m = t.dec.get("method", "").strip('"')
                if m:
                    inner = t.kids[1] if t.dec.get("build", "left") == "right" else t.kids[0]
                    items.append(f"{METHOD_TAG[m]}({name_of([index[x.name] for x in inner.leaves()])})")
                    done.add(id(t.op) if t.op is not None else id(t))
                go(t.kids[0])
                go(t.kids[1])
            go(reg.tree)
        for o in plan.ops:
            dec = decisions(o, ("method", "access", "access_index"))
            if o.kind == "join" and "method" in dec and o.join_kind != "inner":
                raise Refused(f"`{plan.name.get(id(o), o.kind)}`: the method of a join that is not an inner join of a block is no decision here")
            if o.kind != "scan" or "access" not in dec:
                continue
            alias = plan.name[id(o)]
            if alias not in alias_no:
                raise Refused(f"`{alias}`: no scan of that name in PostgreSQL's plan")
            acc, ix = dec["access"].strip('"'), dec.get("access_index", "").strip('"')
            own = self._indexes.get(table_of[alias], {})
            arg = name_of([alias_no[alias]])
            if acc in ("index", "index_only"):
                if not ix and len(own) == 1:
                    ix = next(iter(own))
                if ix not in own:
                    raise Refused(f"`{alias}`: access = {acc} needs access_index, one of " + ", ".join(sorted(own)) if own else
                                  f"`{alias}`: table {table_of[alias]} has no index")
                arg += f" public.{ix}"
            elif ix:
                raise Refused(f"`{alias}`: access_index goes with access = index or index_only")
            items.append(f"{ACCESS_TAG[acc]}({arg})")
        return items

    # -- run
    def reference_rows(self, q: str) -> list[tuple]:
        """The rows of the reference engine (DuckDB over the database this one was copied from)."""
        return reference.duck_rows(ldb.query_path(q).read_text())[1]

    def own_prepared(self, q: str, aliases: list[str], d: dict) -> str:
        """The arrangement of PostgreSQL's own plan of `q` as a prepared statement (cached). A prepared statement's plan
        can show join blocks that the plan of the bare statement does not (those of subqueries and common table
        expressions), and the blocks no region of the IR covers are compared with this plan, the one an execution of
        PostgreSQL's own plan runs."""
        cache = self.__dict__.setdefault("_own_prepared", {})
        if q not in cache:
            c = self.cur
            c.execute("select set_config('pg_plan_advice.advice', '', false)")
            c.execute("PREPARE dbq_own AS " + self.sql_of(q))
            try:
                cache[q] = self.read(with_names(self.explain(self.sql_of(q), "", statement="dbq_own"), d.get("generated", "")), aliases)["arrangement"]
            except Refused:
                cache[q] = d["arrangement"]
            finally:
                c.execute("DEALLOCATE dbq_own")
                c.execute("select set_config('pg_plan_advice.advice', '', false)")
        return cache[q]

    def run(self, q: str, ir: str | None, reps: int = 1, check_rows: list[tuple] | None = None, timeout: float | None = None) -> dict:
        """Execute query `q` under the plan `ir`, or under PostgreSQL's own plan if `ir` is None or the text NATIVE.
        The statement is prepared under the advice and planned once (EXPLAIN EXECUTE builds the plan that the
        executions reuse: a statement without parameters has one cached plan). It is refused unless every piece of
        advice is reported as matched, no node of the plan is disabled, and the plan has the arrangement asked for."""
        c, sql = self.cur, self.sql_of(q)
        try:
            under, ir = under_of(ir)
        except Refused as e:
            return {"ok": False, "error": f"not a plan this engine runs: {e}"[:600]}
        self.use(under)
        if ir is not None and ir.lstrip().startswith(NATIVE.strip()):
            ir = None
        try:
            hints = hints_of(ir) or []
        except Refused as e:
            return {"ok": False, "error": f"not a plan this engine runs: {e}"[:600]}
        if hints or (ir is not None and ir.lstrip().startswith(HINTS.strip())):
            ir = None                                    # PostgreSQL's own planner, under the flags of the hint set
        try:
            tree = None if ir is None else self.lower(q, ir)[0]
        except Refused as e:
            return {"ok": False, "error": f"not a plan this engine runs: {e}"[:600]}
        times, rows, cols, info = [], None, [], {}
        try:
            d = self.description(q)
            aliases = [lf["alias"] for lf in d["leaves"]]
            extra = self.advice_items(q, ir) if tree is not None else []
            fz = self.fence_decisions(ir) if tree is not None else []
            # (also a plan without blocks, when it decides a scan's access or a join outside the blocks)
            steer = bool(tree) or bool(extra) or bool(fz)
            advice = self.fence_advice(d, "\n".join([self.advice_of(d["idents"], tree or "")] + extra), fz) if steer else ""
            # the planner's own report on the advice (EXPLAIN of the statement; EXPLAIN EXECUTE shows a cached plan
            # without it), then the plan of the prepared statement itself, which is what the executions run
            jb = self.explain(sql, advice) if steer else {}
            said = self.read(jb, aliases)["feedback"] if steer else []
            c.execute("select set_config('pg_plan_advice.advice', %s, false)", [advice])
            for f in hints:                               # before the statement is planned: the cached plan keeps them
                c.execute(f"SET {f} = off")
            t0 = time.perf_counter()
            c.execute("PREPARE dbq_stmt AS " + sql)
            j = self.explain(sql, advice, statement="dbq_stmt")
            if steer:
                j = with_names(j, jb.get("Generated Plan Advice", ""))
            try:
                got = self.read(j, aliases)
            except Refused:
                if steer:
                    raise
                got = None                                # PostgreSQL's own plan in a shape the reader does not name: run it all the same
            info["plan_ms"] = (time.perf_counter() - t0) * 1e3
            info["planned"] = got["arrangement"] if got else None
            info["methods"] = self.methods(got) if got else None
            if hints:
                info["hints"] = hints
            if steer:
                bad = self.fence_mismatch(got, fz)
                if bad:
                    return {"ok": False, "error": f"the plan PostgreSQL prepared does not join outside the blocks as asked: {bad}"[:600]}
                asked_access = {m.group(2): m.group(1) for m in (re.match(r"(\w+)\((\w+)", x) for x in extra) if m and m.group(1) in ACCESS_TAG.values()}
                got_access = {lf["alias"]: ACCESS_TAG.get(lf.get("info", {}).get("pg_access", "")) for lf in got["leaves"]}
                if any(got_access.get(a) != tag for a, tag in asked_access.items()):
                    return {"ok": False, "error": f"the plan PostgreSQL prepared does not read the tables as asked: asked {asked_access}, planned {got_access}"[:600]}
                # (under planner flags, a node PostgreSQL could make no other way is disabled in its own plan as well)
                if not said or any(st != "matched" for _, st in said) or (got["disabled"] and not under) or (tree and not arrangement_kept(tree, got["arrangement"], self.own_prepared(q, aliases, d))):
                    return {"ok": False, "error": f"the plan PostgreSQL prepared is not the arrangement asked for: asked {tree}, planned "
                                                  f"{got['arrangement']}, feedback {said}, disabled nodes {got['disabled']}"[:600]}
            if timeout:
                c.execute(f"SET statement_timeout = {int(timeout * 1000)}")
            for _ in range(reps):
                t0 = time.perf_counter()
                c.execute("EXECUTE dbq_stmt")
                rows = c.fetchall()
                times.append((time.perf_counter() - t0) * 1e3)
                cols = [d.name for d in c.description]
        except psycopg.errors.QueryCanceled:
            return {"ok": False, "error": f"timeout after {timeout} s", "arrangement": tree}
        except (psycopg.Error, Refused) as e:
            return {"ok": False, "error": f"{type(e).__name__}: {e}"[:600]}
        finally:
            for s in ("DEALLOCATE dbq_stmt", "select set_config('pg_plan_advice.advice', '', false)", "SET statement_timeout = 0",
                      *[f"RESET {f}" for f in hints]):
                try:
                    c.execute(s)
                except psycopg.Error:
                    pass
        out = {"ok": True, "times": times, "rows": rows, "arrangement": tree, "threads": self.threads, **info}
        if check_rows is not None:
            # rows that are equal on every ORDER BY key may come in any order: compared as sets, as on LingoDB
            ok, msg = reference.compare([list(r) for r in rows], check_rows, reference.has_order_by(sql), printed=False,
                                        order_keys=reference.order_keys(sql, cols))
            out.update(ok=ok, msg=msg)
        return out

    def signature(self, q: str, flags) -> str:
        """PostgreSQL's plan of query q under the planner flags `flags` turned off, as a text of its operators, tables,
        join types, indexes and inputs (no costs, no row counts): two hint sets with one signature give one plan.
        Planning only."""
        c, sql = self.cur, self.sql_of(q)
        try:
            for f in flags:
                c.execute(f"SET {f} = off")
            c.execute("EXPLAIN (FORMAT JSON) " + sql)
            j = c.fetchone()[0][0]
        finally:
            for f in flags:
                c.execute(f"RESET {f}")
        return self.sig_of(j)

    @staticmethod
    def sig_of(j: dict, parallel: bool = True) -> str:
        """The signature of a plan as EXPLAIN (FORMAT JSON) gives it. `parallel=False`: without what parallel query
        adds to a plan (Gather nodes, the workers planned, partial and final aggregation as two nodes)."""
        keys = ("Node Type", "Join Type", "Parent Relationship", "Relation Name", "Alias", "Index Name", "Strategy",
                "Scan Direction", "Partial Mode", "Parallel Aware", "Workers Planned", "Subplan Name", "Inner Unique")
        if not parallel:
            keys = tuple(k for k in keys if k not in ("Partial Mode", "Parallel Aware", "Workers Planned", "Parent Relationship"))

        def sig(n: dict) -> str:
            kids = n.get("Plans", [])
            if not parallel and len(kids) == 1 and (n["Node Type"] in ("Gather", "Gather Merge") or
                                                    (n["Node Type"] == "Aggregate" and n.get("Partial Mode") == "Finalize")):
                return sig(kids[0])
            head = "|".join(f"{k}={n[k]}" for k in keys if k in n)
            return "(" + head + "".join(sig(k) for k in kids) + ")"
        return sig(j["Plan"])

    @staticmethod
    def methods(d: dict) -> list[str]:
        out = []

        def go(t: dict) -> None:
            if "leaf" not in t:
                out.append(t.get("method", "?"))
                go(t["left"])
                go(t["right"])
        for a in d["arrangements"]:
            go(a["tree"])
        return out


def main(argv: list[str]) -> int:
    if len(argv) < 2 or argv[0] not in ("lift", "view", "describe", "advice"):
        print(__doc__)
        return 2
    ldb.set_workload(os.environ.get("DBIR_WORKLOAD", "job"))
    eng = Pg(parallel=os.environ.get("DBQ_PG_PARALLEL", "1") != "0")
    for q in argv[1:]:
        if argv[0] == "describe":
            print(json.dumps(eng.description(q), indent=1))
        elif argv[0] == "advice":
            d = eng.description(q)
            print(eng.advice_of(d["idents"], d["arrangement"]).replace("\n", " "), "|", " ".join(ln for ln in d["generated"].splitlines() if ln.startswith("JOIN_ORDER")))
        elif argv[0] == "lift":
            print(eng.lift(q))
        else:
            from view import view
            print(view(Plan(eng.lift(q))))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
