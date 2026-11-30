#!/usr/bin/env python3
"""PostgreSQL 19 as an engine under the schedule layer.

No code is added to PostgreSQL. Two facilities it ships are the whole interface:

  EXPLAIN (FORMAT JSON, VERBOSE)        the plan the planner chose: read here into the description that the DuckDB side
                                        gets from its extension (proto/duck/engine.py), so that lifting a description
                                        into the plan text, checking it and lowering a plan are that module's code;
  pg_plan_advice (contrib, new in 19)   `SET pg_plan_advice.advice = 'JOIN_ORDER(...)'` asks for a join order, and
                                        EXPLAIN reports for every piece of advice whether the plan follows it.

  lift      EXPLAIN -> description -> plan text: a `dbq.scan` per base table with the restrictions the plan puts on
            it, a `dbq.join inner` per join of PostgreSQL's own plan, one fence for what is above the joins.
  lower     a plan in that form -> one JOIN_ORDER item: the outer side of a join first, its inner side after it (in
            parentheses if it is a join itself). The inner side is what a schedule calls the build side: the side a
            hash join hashes, a nested loop scans again, a merge join may materialize.
  run       prepare the statement under the advice, read the plan PostgreSQL prepared (EXPLAIN EXECUTE), refuse it
            unless the advice is reported as matched and the plan has the arrangement asked for; then execute. A
            statement without parameters is planned once, so the executions that are timed do not plan.

What a schedule decides on this engine: the join tree and the sides of every join. What it does not: the join
algorithm, the scan method and the parallel workers, which PostgreSQL chooses by its cost model for the tree it is
given (it estimates an imposed tree as it estimates its own); the order of a scan's restrictions; the key list of a
join. PostgreSQL's documentation says of plan advice that it "can never force the choice of a plan which the planner
refused to consider in the first place": a decision outside the planner's search is out of reach here.

This first version takes plans that are one block of inner joins over base tables below operators with one input
(JOB's shape); anything else is refused when it is lifted, with the reason.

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
JOINS = {"Nested Loop", "Hash Join", "Merge Join"}
PASS = {"Hash", "Materialize", "Memoize", "Sort", "Incremental Sort", "Gather", "Gather Merge"}   # one input, no decision of ours
SCANS = {"Seq Scan", "Index Scan", "Index Only Scan", "Bitmap Heap Scan", "Tid Scan", "Tid Range Scan"}
TYPES = {"integer": "INTEGER", "int4": "INTEGER", "bigint": "BIGINT", "int8": "BIGINT", "smallint": "SMALLINT", "int2": "SMALLINT",
         "character varying": "VARCHAR", "varchar": "VARCHAR", "text": "VARCHAR", "character": "VARCHAR", "bpchar": "VARCHAR",
         "numeric": "DECIMAL", "double precision": "DOUBLE", "float8": "DOUBLE", "real": "FLOAT", "float4": "FLOAT", "date": "DATE",
         "boolean": "BOOLEAN", "bool": "BOOLEAN"}
_CAST = r"(?:::(?:character varying|double precision|[a-z_]\w*)(?:\(\d+(?:,\d+)?\))?(?:\[\])?)"
_KEY = re.compile(rf"^\(?(\w+)\.(\w+)\)?{_CAST}? = \(?(\w+)\.(\w+)\)?{_CAST}?$")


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


class Pg(Duck):
    def __init__(self, db: str | None = None, parallel: bool = True):
        self.db = db or ldb.WORKLOAD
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
        self._desc: dict[str, dict] = {}
        self._names: dict[str, list[dict[str, int]]] = {}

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

    def read(self, j: dict, aliases: list[str] | None = None) -> dict:
        """The description of a plan (the format of proto/duck/engine.py). Leaves are numbered by alias, in alphabetical
        order, so that the numbers of one query are those of every plan of it."""
        node, tops = j["Plan"], []
        while node["Node Type"] not in JOINS | SCANS:
            kids = node.get("Plans", [])
            if len(kids) != 1:
                raise Refused(f"`{node['Node Type']}` with {len(kids)} inputs above the joins")
            tops.append(node)
            node = kids[0]
        scans: list[dict] = []

        def find(n: dict) -> None:
            if n["Node Type"] in SCANS:
                scans.append(n)
                return
            for k in n.get("Plans", []):
                find(k)
        find(node)
        names = sorted(s.get("Alias") or s["Relation Name"] for s in scans)
        if len(set(names)) != len(names):
            raise Refused("an alias names two scans")
        if aliases is not None and names != aliases:
            raise Refused(f"the plan scans {names}, the query's own plan {aliases}")
        index = {a: i for i, a in enumerate(names)}
        ref_re = re.compile(r"(?<![\w.#])(" + "|".join(re.escape(a) for a in sorted(names, key=len, reverse=True)) + r")\.(\w+)")
        cols: dict[int, set[str]] = {i: set() for i in index.values()}

        def refs(expr: str) -> str:               # `mc.movie_id` -> `#2.movie_id`, outside string literals
            def one(part: str) -> str:
                def put(m: re.Match) -> str:
                    cols[index[m.group(1)]].add(m.group(2))
                    return f"#{index[m.group(1)]}.{m.group(2)}"
                return ref_re.sub(put, part)
            return outside_literals(expr, one)

        def leaves_of(expr: str) -> set[int]:
            return {int(i) for i in re.findall(r"#(\d+)\.", re.sub(r"'(?:[^']|'')*'", "''", expr))}

        leaves = {i: {"index": i, "table": None, "alias": a, "restrictions": []} for a, i in index.items()}
        equalities: list[list[str]] = []
        filters: list[str] = []

        def condition(expr: str | None, own: int | None) -> None:
            for c in conjuncts(expr) if expr else []:
                r = refs(c)
                used = leaves_of(r)
                if own is not None and used <= {own}:
                    if r not in leaves[own]["restrictions"]:
                        leaves[own]["restrictions"].append(r)
                    continue
                m = _KEY.match(c)
                if m and m.group(1) in index and m.group(3) in index and m.group(1) != m.group(3):
                    pair = [f"#{index[m.group(1)]}.{m.group(2)}", f"#{index[m.group(3)]}.{m.group(4)}"]
                    if pair not in equalities and pair[::-1] not in equalities:
                        equalities.append(pair)
                elif r not in filters:
                    filters.append(r)

        def tree(n: dict) -> dict:
            t = n["Node Type"]
            if t in PASS:
                return tree(n["Plans"][0])
            if t in SCANS:
                i = index[n.get("Alias") or n["Relation Name"]]
                leaves[i]["table"] = n["Relation Name"]
                for k in ("Index Cond", "Recheck Cond", "Filter"):
                    condition(n.get(k), i)
                return {"leaf": i, "rows": n["Plan Rows"], "operator": t}
            if t in JOINS:
                if n.get("Join Type") != "Inner":
                    raise Refused(f"a {n.get('Join Type')} join")
                side = {k.get("Parent Relationship"): k for k in n["Plans"]}
                if set(side) != {"Outer", "Inner"}:
                    raise Refused(f"`{t}` with inputs {sorted(side)}")
                for k in ("Hash Cond", "Merge Cond", "Join Filter"):
                    condition(n.get(k), None)
                for o in n.get("Output", []):
                    refs(o)
                # the outer side probes (left), the inner side is hashed or scanned again (right): the reader's convention
                return {"rows": n["Plan Rows"], "keys": [None], "left": tree(side["Outer"]), "right": tree(side["Inner"]), "method": t}
            raise Refused(f"`{t}` inside the join tree")
        arr = tree(node)

        def text(t: dict) -> str:
            return str(t["leaf"]) if "leaf" in t else f"({text(t['left'])} {text(t['right'])})"

        def disabled(n: dict) -> bool:
            return bool(n.get("Disabled")) or any(disabled(k) for k in n.get("Plans", []))
        # what is above the joins: one fence; its expressions are those of the topmost operator that lists any
        out_exprs = next((n["Output"] for n in tops if n.get("Output")), node.get("Output", []))
        agg = next((n for n in tops if n["Node Type"] == "Aggregate"), None)
        exprs = [[readable(refs(e)), f"c{k}", "VARCHAR"] for k, e in enumerate(out_exprs)]
        for n in tops:
            for k in ("Group Key", "Sort Key"):
                for e in n.get(k, []):
                    refs(e)
        nleaf = len(names)
        op = {"op": "AGGREGATE" if agg is not None else "PROJECTION", "exprs": exprs, "groups": len((agg or {}).get("Group Key", [])),
              "defs": [[f"#{nleaf}.c{k}", "VARCHAR"] for k in range(len(exprs))],
              "children": [{"block": 0, "inputs": [{"scan": i} for i in range(nleaf)]} if "leaf" not in arr else {"scan": arr["leaf"]}]}
        for i, lf in leaves.items():
            ty = self._types.get(lf["table"], {})
            lf["columns"] = [[c, ty.get(c, "VARCHAR")] for c in sorted(cols[i])]
        blocks = [] if "leaf" in arr else [{"leaves": [{"id": i, "base": True} for i in range(nleaf)], "equalities": equalities, "filters": filters}]
        return {"ok": True, "leaves": [leaves[i] for i in range(nleaf)], "blocks": blocks, "plan": op,
                "arrangements": [] if "leaf" in arr else [{"tree": arr, "arrangement": text(arr), "shared": False}],
                "arrangement": "" if "leaf" in arr else text(arr), "scans": {str(i): None for i in range(nleaf)}, "fixed": [],
                "feedback": self.feedback(j), "disabled": disabled(j["Plan"]), "generated": j.get("Generated Plan Advice", ""),
                "tops": [n["Node Type"] for n in tops], "optimizations": 1}

    def advice_of(self, aliases: list[str], tree: str) -> str:
        """An arrangement `(outer inner)` over leaf numbers as one JOIN_ORDER item: the outer side first, the inner side
        after it, in parentheses if it is a join itself."""
        toks = re.findall(r"\(|\)|\d+", tree)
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

        def order(t) -> list[str]:
            if isinstance(t, int):
                return [aliases[t]]
            outer, inner = t
            return order(outer) + ([aliases[inner]] if isinstance(inner, int) else ["(" + " ".join(order(inner)) + ")"])
        return "JOIN_ORDER(" + " ".join(order(parse())) + ")"

    def describe(self, sql: str, tree: str | None = None, aliases: list[str] | None = None) -> dict:
        """The description of PostgreSQL's plan of `sql` (planning only), under a join order if `tree` is given."""
        try:
            advice = self.advice_of(aliases, tree) if tree else ""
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
                s = self.read(self.explain(sql, self.advice_of(aliases, d["arrangement"]), serial=True), aliases)
                if s["arrangement"] == d["arrangement"]:
                    def rows(t: dict, u: dict) -> None:
                        if "leaf" not in t:
                            t["rows"] = u["rows"]
                            rows(t["left"], u["left"])
                            rows(t["right"], u["right"])
                    rows(d["arrangements"][0]["tree"], s["arrangements"][0]["tree"])
                d["estimates_from_serial_plan"] = s["arrangement"] == d["arrangement"]
            for lf in d["leaves"]:
                where = " AND ".join(f"({self.pg_text(r, aliases)})" for r in lf["restrictions"])
                j = self.explain(f"SELECT 1 FROM {lf['table']} AS {lf['alias']}" + (f" WHERE {where}" if where else ""), serial=True)
                d["scans"][str(lf["index"])] = j["Plan"]["Plan Rows"]
            for arr in d["arrangements"]:
                def leaf_rows(t: dict) -> None:
                    if "leaf" in t:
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
        tree, workers = super().lower(q, ir)
        if workers != self.threads:
            raise Refused("`workers` is no decision on this engine: PostgreSQL chooses the parallel workers of a plan")
        if ";" in tree:
            raise Refused("more than one block")
        return tree, workers

    # -- run
    def reference_rows(self, q: str) -> list[tuple]:
        """The rows of the reference engine (DuckDB over the database this one was copied from)."""
        return reference.duck_rows(ldb.query_path(q).read_text())[1]

    def run(self, q: str, ir: str | None, reps: int = 1, check_rows: list[tuple] | None = None, timeout: float | None = None) -> dict:
        """Execute query `q` under the plan `ir`, or under PostgreSQL's own plan if `ir` is None or the text NATIVE.
        The statement is prepared under the advice and planned once (EXPLAIN EXECUTE builds the plan that the
        executions reuse: a statement without parameters has one cached plan). It is refused unless every piece of
        advice is reported as matched, no node of the plan is disabled, and the plan has the arrangement asked for."""
        c, sql = self.cur, self.sql_of(q)
        if ir is not None and ir.lstrip().startswith(NATIVE.strip()):
            ir = None
        try:
            tree = None if ir is None else self.lower(q, ir)[0]
        except Refused as e:
            return {"ok": False, "error": f"not a plan this engine runs: {e}"[:600]}
        times, rows, info = [], None, {}
        try:
            aliases = [lf["alias"] for lf in self.description(q)["leaves"]]
            advice = self.advice_of(aliases, tree) if tree else ""
            # the planner's own report on the advice (EXPLAIN of the statement; EXPLAIN EXECUTE shows a cached plan
            # without it), then the plan of the prepared statement itself, which is what the executions run
            said = self.read(self.explain(sql, advice), aliases)["feedback"] if tree else []
            c.execute("select set_config('pg_plan_advice.advice', %s, false)", [advice])
            t0 = time.perf_counter()
            c.execute("PREPARE dbq_stmt AS " + sql)
            got = self.read(self.explain(sql, advice, statement="dbq_stmt"), aliases)
            info["plan_ms"] = (time.perf_counter() - t0) * 1e3
            info["planned"] = got["arrangement"]
            info["methods"] = self.methods(got)
            if tree:
                if not said or any(st != "matched" for _, st in said) or got["disabled"] or got["arrangement"] != tree:
                    return {"ok": False, "error": f"the plan PostgreSQL prepared is not the arrangement asked for: asked {tree}, planned "
                                                  f"{got['arrangement']}, feedback {said}, disabled nodes {got['disabled']}"[:600]}
            if timeout:
                c.execute(f"SET statement_timeout = {int(timeout * 1000)}")
            for _ in range(reps):
                t0 = time.perf_counter()
                c.execute("EXECUTE dbq_stmt")
                rows = c.fetchall()
                times.append((time.perf_counter() - t0) * 1e3)
        except psycopg.errors.QueryCanceled:
            return {"ok": False, "error": f"timeout after {timeout} s", "arrangement": tree}
        except (psycopg.Error, Refused) as e:
            return {"ok": False, "error": f"{type(e).__name__}: {e}"[:600]}
        finally:
            for s in ("DEALLOCATE dbq_stmt", "select set_config('pg_plan_advice.advice', '', false)", "SET statement_timeout = 0"):
                try:
                    c.execute(s)
                except psycopg.Error:
                    pass
        out = {"ok": True, "times": times, "rows": rows, "arrangement": tree, "threads": self.threads, **info}
        if check_rows is not None:
            ok, msg = reference.compare([list(r) for r in rows], check_rows, reference.has_order_by(sql), printed=False)
            out.update(ok=ok, msg=msg)
        return out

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
            print(eng.advice_of([lf["alias"] for lf in d["leaves"]], d["arrangement"]), "|", d["generated"].splitlines()[0])
        elif argv[0] == "lift":
            print(eng.lift(q))
        else:
            from view import view
            print(view(Plan(eng.lift(q))))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
