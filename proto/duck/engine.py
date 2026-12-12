#!/usr/bin/env python3
"""DuckDB as a second engine under the schedule layer.

The extension dbq/duckdb/dbq_duck.cpp gives a description of DuckDB's plan and takes an arrangement; this module is
the rest of the engine side:

  lift      description -> the text form the checker and the schedule layer read (proto/struct_verify.py,
            proto/ir2/plan.py): `dbq.scan` per base table with the restrictions the query puts on it, `dbq.join inner`
            per join of a block of DuckDB's own plan, and one fence (`dbq.fence`, at the top `dbq.aggregate`) for every
            connected piece of other operators: aggregates, derived tables, outer and anti joins, joins on an
            inequality. A fence lists DuckDB's expressions as text and takes no decision.
  lower     a plan in that form -> the arrangement text of the extension (one tree per block over leaf numbers, the
            build side on the right) and a thread count. A plan this engine cannot run as written is refused here,
            with the reason.
  run       prepare the query under the arrangement, execute, time.

What a schedule decides on this engine: the join tree of every block, the build side of every join in it, the worker
threads. What it does not: the order of a scan's restrictions (DuckDB re-orders them itself, so a scan carries them as
one item), the key list of a join (DuckDB joins on every equality that connects the two inputs; a plan's `on` list is
not passed on), the join algorithm (hash joins only; DuckDB 2.0.1 has no index join), and the build side of a join
outside a block (DuckDB decides it after its own rewrites of outer joins). With an arrangement imposed, the two passes
that would re-arrange it are off for the whole statement, so such a join keeps the sides the earlier passes gave it;
`run` reports whether they are those of DuckDB's own plan (`outside_same`).

The extension is loaded into the DuckDB of the Python package. It is built against headers alone, so its DuckDB symbols
have to come from that package's library: the library is opened with RTLD_GLOBAL before `import duckdb`.

    python proto/duck/engine.py lift 1a            # the plan text of JOB 1a
    python proto/duck/engine.py view 1a            # what a writer of schedules reads
"""
from __future__ import annotations

import json
import os
import re
import sys
import threading
import time
from pathlib import Path

sys.setdlopenflags(os.RTLD_NOW | os.RTLD_GLOBAL)   # before the import: the extension resolves DuckDB's symbols from it
import duckdb  # noqa: E402

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(HERE.parent))
sys.path.insert(0, str(HERE.parent / "ir2"))
import ldb  # noqa: E402
import reference  # noqa: E402
import struct_verify as sv  # noqa: E402
import judge  # noqa: E402
from plan import Plan, T  # noqa: E402

VERSION = "2.0.1"
EXT = Path(os.environ.get("DBQ_DUCK_EXT", ROOT / ".local" / "build-duck" / "dbq.duckdb_extension"))
KEEP = "join_order,build_side_probe_side"   # the two passes that would re-arrange an imposed tree
KEEP_EST = "build_side_probe_side,projection_pullup"   # ... of a tree imposed with projections between its joins (ESTIMATES)
NATIVE = "// duckdb-native\n"               # in place of a plan text: DuckDB's own plan, nothing imposed
# in place of a plan text: DuckDB's own planner with some of its optimizer passes switched off (`disabled_optimizers`):
# a baseline that steers the optimizer the way QO-Advisor and AutoSteer do, by turning rules off (proto/steersets.py),
# e.g. "// duckdb-hints join_order,build_side_probe_side"
HINTS = "// duckdb-hints "


def hints_of(text: str | None) -> list[str] | None:
    """The optimizer passes a hint text switches off, or None if the text is not one."""
    s = (text or "").lstrip()
    if not s.startswith(HINTS.strip()):
        return None
    body = s[len(HINTS.strip()):].splitlines()[0].strip()
    out = [x.strip() for x in body.split(",") if x.strip()]
    if not all(re.fullmatch(r"[a-z_]+", x) for x in out):
        raise Refused(f"a hint text names optimizer passes; got `{body[:80]}`")
    return out


def hint_text(passes) -> str:
    return HINTS + ",".join(sorted(passes)) + "\n"
ESTIMATES = "// duckdb-estimates\n"         # first line of a plan text: impose it the second way (`dbq_estimates`): DuckDB's
#                                             join ordering stays on and estimates the tree; its runtime filters stop at the
#                                             projections this way needs. Not the default: it is the slower of the two.


class Refused(Exception):
    """A query or a plan this engine side does not take, with the reason."""


_REF = re.compile(r"#(\d+)\.(\w+)(?:\x01([^\x02]*)\x02)?")   # a column as the extension writes it


def _clean(expr: str) -> str:
    """A restriction as DuckDB prints it before optimization, made readable. Text only: nothing parses it back."""
    s = re.sub(r"#\d+\.", "", expr)
    s = re.sub(r"CAST\(('(?:[^']|'')*') AS VARCHAR\)", r"\1", s)
    s = s.replace(" !~~ ", " NOT LIKE ").replace(" ~~ ", " LIKE ").replace('"', "'")
    while s.startswith("(") and s.endswith(")") and _balanced(s[1:-1]):
        s = s[1:-1]
    return s


def _balanced(s: str) -> bool:
    depth, quote = 0, False
    for ch in s:
        if ch == "'":
            quote = not quote
        elif not quote:
            depth += ch == "("
            depth -= ch == ")"
            if depth < 0:
                return False
    return depth == 0 and not quote


def _classes(pairs) -> set[frozenset[str]]:
    """The classes of equal columns that a list of key equalities generates."""
    cl: list[set[str]] = []
    for a, b in pairs:
        hit = [c for c in cl if a in c or b in c]
        new = {a, b}.union(*hit) if hit else {a, b}
        cl = [c for c in cl if c not in hit] + [new]
    return {frozenset(c) for c in cl}


def _tree_keys(t: dict) -> list[tuple[str, str]]:
    return [] if "leaf" in t else [(a, b) for a, b in t["keys"]] + _tree_keys(t["left"]) + _tree_keys(t["right"])


class Duck:
    def __init__(self, db: Path | None = None, threads: int = 12, memory_limit: str | None = None, ext: Path = EXT):
        if duckdb.__version__ != VERSION:
            raise RuntimeError(f"this engine side is written against DuckDB {VERSION}; the package here is {duckdb.__version__}")
        cfg = {"allow_unsigned_extensions": True, "threads": threads}
        if memory_limit:
            # a limit is a limit: a plan that needs more ends with DuckDB's own error (a failed candidate) and does not
            # spill to the disk first. Without a limit DuckDB takes 80% of the machine's memory, which in a container
            # is more than the container may use: the kernel then kills the process (seen on TPC-DS SF10 with a random
            # arrangement of 70 GB).
            cfg["memory_limit"] = memory_limit
            cfg["max_temp_directory_size"] = "0GB"
        self.threads = threads
        self.con = duckdb.connect(str(db or ldb.REF_DB), read_only=True, config=cfg)
        self.con.execute(f"LOAD '{Path(ext).resolve()}'")
        self._tables = dict(self.con.execute("select table_name, estimated_size from duckdb_tables()").fetchall())
        self._desc: dict[str, dict] = {}
        self._names: dict[str, list[dict[str, int]]] = {}   # per query, per block: leaf name in a plan text -> leaf number

    # -- the query text
    @staticmethod
    def sql_of(q: str) -> str:
        return reference.for_duckdb(ldb.query_path(q).read_text()).strip().rstrip(";")

    def aliases(self, sql: str) -> list[tuple[str, str]]:
        """(table, alias) of every base table the statement names, in the order in which DuckDB numbers them: at every
        level of the statement the FROM clause first, left to right, then the subqueries of its other clauses."""
        tree = json.loads(self.con.execute("select json_serialize_sql(?)", [sql]).fetchone()[0])
        if tree.get("error"):
            raise Refused(f"the SQL does not parse: {tree.get('error_message', '')[:200]}")
        out: list[tuple[str, str]] = []

        def walk(t) -> None:
            if isinstance(t, list):
                for x in t:
                    walk(x)
            elif isinstance(t, dict):
                if t.get("type") == "BASE_TABLE" and "table_name" in t:
                    out.append((t["table_name"], t.get("alias") or t["table_name"]))
                    return
                first = [k for k in ("from_table", "left", "right") if k in t]
                for k in first + [k for k in t if k not in first]:
                    walk(t[k])

        walk(tree["statements"][0]["node"])
        return out

    # -- the extension
    def describe(self, sql: str, tree: str | None = None, estimates: bool = False, skip: str = "") -> dict:
        """The description of the plan of `sql` (planning only), under an imposed arrangement if `tree` is given.
        `skip`: blocks that are not offered, each by one of its leaves (`dbq_skip` of the extension)."""
        c = self.con
        try:
            if skip:
                c.execute(f"SET dbq_skip = '{skip}'")
            c.execute("SET dbq_lift = true")
            if tree:
                c.execute(f"SET disabled_optimizers = '{KEEP_EST if estimates else KEEP}'")
                c.execute(f"SET dbq_estimates = {'true' if estimates else 'false'}")
                c.execute(f"SET dbq_tree = '{tree}'")
            c.execute("EXPLAIN " + sql)
            d = json.loads(c.execute("SELECT dbq_last_plan()").fetchone()[0])
        except duckdb.Error as e:
            d = {"ok": False, "error": str(e)[:400]}
        finally:
            c.execute("SET dbq_lift = false")
            c.execute("SET dbq_tree = ''")
            c.execute("SET dbq_estimates = false")
            c.execute("SET disabled_optimizers = ''")
            if skip:
                c.execute("SET dbq_skip = ''")
        return d

    def description(self, q: str) -> dict:
        """The description of DuckDB's own plan of query `q`, with the aliases of its base tables (cached)."""
        if q not in self._desc:
            sql = self.sql_of(q)
            # A block is offered before DuckDB's optimizer runs. If the optimized plan does not hold it as one tree of
            # inner joins, or the keys of its joins are not the key equalities of the query, the block is left out
            # (`dbq_skip`) and the query described again: its joins are then part of a fence, as DuckDB plans them.
            skip: list[str] = []
            outside = False
            for _ in range(64):
                d = self.describe(sql, skip=",".join(skip))
                if not d.get("ok"):
                    m = re.findall(r"leaf (\d+)", d.get("error", ""))
                    if not m or m[-1] in skip:
                        raise Refused(d.get("error", "no description"))
                    skip.append(m[-1])
                    continue
                al = self.aliases(sql)
                if [t for t, _ in al] != [lf["table"] for lf in d["leaves"]]:
                    # the plan scans other tables than the text names one by one: a common table expression that the
                    # query uses twice is two scans, a view is the tables behind it. The scans are then named by their
                    # tables, in the order in which DuckDB numbers them, which does not depend on the arrangement.
                    al = [(lf["table"], lf["table"]) for lf in d["leaves"]]
                used: dict[str, int] = {}
                for lf, (_, a) in zip(d["leaves"], al):   # one alias in two subqueries: the later one gets a number
                    used[a] = used.get(a, 0) + 1
                    lf["alias"] = a if used[a] == 1 else f"{a}_{used[a]}"
                # which leaf of a block hands up a column: by the table index the column is written with
                for blk in d["blocks"]:
                    blk["owner"] = {}
                self._owners(d["plan"], d)
                bad = None
                for b in range(len(d["blocks"])):
                    before = _classes(d["blocks"][b]["equalities"])
                    try:
                        self._one_column_per_leaf(d, b)
                    except KeyError:      # a key column that no leaf of the block hands up
                        bad = b
                        break
                    if _classes(d["blocks"][b]["equalities"]) != _classes(_tree_keys(d["arrangements"][b]["tree"])) or not before:
                        bad = b
                        break
                if bad is None:
                    # and a block is offered only if DuckDB keeps it when its own arrangement is given back (with a
                    # tree imposed, two of its passes are off, and another pass may then put an aggregate between
                    # the joins of a block)
                    if not d["arrangement"]:
                        break
                    back = self.describe(sql, d["arrangement"], skip=",".join(skip))
                    if back.get("ok") and back.get("imposed") and back.get("arrangement") == d["arrangement"]:
                        if back.get("fixed") == d["fixed"]:
                            break
                        # With a tree imposed, DuckDB's join ordering is off for the whole statement, and the
                        # joins outside the offered blocks (a block with an inequality between two leaves, an outer
                        # join) are then planned in the order of the text: TPC-DS Q64 gets two cross products there
                        # and runs 100 times longer. A fence stands for DuckDB's own plan of these joins, so such a
                        # query offers no block at all: nothing is imposed and it runs as DuckDB plans it.
                        skip += [x for x in (str(b["leaves"][0]["id"]) for b in d["blocks"]) if x not in skip]
                        outside = True
                        continue
                    m = re.findall(r"block with leaf (\d+)", str(back.get("error", "")))
                    if not m or m[-1] in skip:
                        raise Refused(f"DuckDB does not keep its own arrangement when it is given back: {str(back.get('error', back.get('arrangement')))[:200]}")
                    skip.append(m[-1])
                    continue
                leaf = str(d["blocks"][bad]["leaves"][0]["id"])
                if leaf in skip:
                    raise Refused("the keys of DuckDB's joins do not give the key equalities of the query")
                skip.append(leaf)
            d["skip"] = ",".join(skip)
            d["outside_differs"] = outside
            self._desc[q] = d
        return self._desc[q]

    @staticmethod
    def _owners(node: dict, d: dict) -> set[int]:
        """The table indices of the columns defined in the subtree of `node`; fills `owner` of every block."""
        if "scan" in node:
            return {node["scan"]}
        if "block" in node:
            blk, out = d["blocks"][node["block"]], set()
            for lf, inp in zip(blk["leaves"], node["inputs"]):
                below = Duck._owners(inp, d)
                blk["owner"].update({i: lf["id"] for i in below})
                out |= below
            return out
        out = {int(c[1:].split(".", 1)[0]) for c, _ in node["defs"]}
        for ch in node["children"]:
            out |= Duck._owners(ch, d)
        return out

    @staticmethod
    def _one_column_per_leaf(d: dict, b: int) -> None:
        """A class of key equalities may hold two columns of one leaf (`cn.a = n.x AND cn.b = n.x`, JOB-Complex 12). Then
        `cn.a = cn.b` follows, and DuckDB itself applies it as a filter of that scan. The plan text says the same: the
        equality becomes a restriction of the leaf, and the class keeps one column of it. Every join of two inputs is
        then keyed by one pair per class, which is what the schedule layer derives for a join it writes."""
        blk, arr = d["blocks"][b], d["arrangements"][b]
        parent: dict[str, str] = {}

        def find(x: str) -> str:
            parent.setdefault(x, x)
            while parent[x] != x:
                parent[x] = parent[parent[x]]
                x = parent[x]
            return x
        for a, c in blk["equalities"]:
            parent[find(a)] = find(c)
        groups: dict[str, list[str]] = {}
        for x in sorted(parent):
            groups.setdefault(find(x), []).append(x)
        rep: dict[str, str] = {}
        scan = {lf["index"]: lf for lf in d["leaves"]}
        base = {lf["id"] for lf in blk["leaves"] if lf["base"]}
        for cols in groups.values():
            by_leaf: dict[int, list[str]] = {}
            for c in cols:
                by_leaf.setdefault(blk["owner"][int(c[1:].split(".", 1)[0])], []).append(c)
            for i, cs in by_leaf.items():
                for other in cs[1:]:
                    rep[other] = cs[0]
                    (scan[i]["restrictions"] if i in base else blk["filters"]).append(f"({cs[0]} = {other})")
        m = lambda c: rep.get(c, c)   # noqa: E731

        def pairs(ps):
            out = []
            for a, c in ps:
                pr = [m(a), m(c)]
                if pr[0] != pr[1] and pr not in out and pr[::-1] not in out:
                    out.append(pr)
            return out
        blk["equalities"] = pairs(blk["equalities"])
        classes: dict[str, set[str]] = {}
        for a, c in blk["equalities"]:
            classes.setdefault(find(a), set()).update((a, c))
        blk["classes"] = sorted(sorted(c) for c in classes.values())

        def walk(t: dict) -> set[int]:
            """The leaves below `t`; the keys of every join, in DuckDB's order (its left input's column first)."""
            if "leaf" in t:
                return {t["leaf"]}
            left, right = walk(t["left"]), walk(t["right"])
            if all(k is not None for k in t["keys"]):
                t["keys"] = pairs(t["keys"])
            else:   # a key read through another operator has no name in DuckDB's plan: one pair per class of the query
                t["keys"] = []
                for cl in blk["classes"]:
                    lo = [c for c in cl if blk["owner"][int(c[1:].split(".", 1)[0])] in left]
                    ro = [c for c in cl if blk["owner"][int(c[1:].split(".", 1)[0])] in right]
                    if lo and ro:
                        t["keys"].append([lo[0], ro[0]])
            return left | right
        walk(arr["tree"])

    @staticmethod
    def _cut_wide_fences(d: dict) -> None:
        """A fence of the plan text has one or two inputs, as the fences of the gate's model have. Where the operators
        outside the blocks would make one piece with more inputs, the piece is cut below its operators with several
        inputs: each input of such an operator that is an operator itself becomes a fence of its own (`cut`), which
        hands up its inputs' columns and what it defines. A piece with at most two inputs is left as it is, so the
        text of a plan that was lifted before this rule does not change."""
        def inputs_of(node: dict) -> list[dict]:
            out: list[dict] = []

            def go(x: dict, top: bool) -> None:
                if "op" in x and (top or not x.get("cut")):
                    for ch in x["children"]:
                        go(ch, False)
                else:
                    out.append(x)
            go(node, True)
            return out

        def has_inputs(x: dict) -> bool:
            """Whether a scan or a block is below: an operator over nothing (a constant table, a reference to a
            materialized subquery) cannot be a fence of its own, which would have no input, and stays in the piece
            of the operator above it."""
            return "op" not in x or any(has_inputs(ch) for ch in x["children"])

        def binary(x: dict) -> None:
            """An operator with more than two inputs (a union of three, a join with a subplan in its condition) is
            written as nested operators with two: `OP(a, b, c)` as `OP(OP_PART(a, b), c)`, where OP_PART stands for
            "the first inputs of the OP above" and has no expression of its own. The text stays a faithful record
            of the plan, and every fence has at most two inputs."""
            if "op" in x:
                while len(x["children"]) > 2:
                    part = {"op": x["op"] + "_PART", "exprs": [], "defs": [], "children": x["children"][:2]}
                    part["cut"] = has_inputs(part)
                    x["children"] = [part] + x["children"][2:]
                for ch in x["children"]:
                    binary(ch)
            elif "block" in x:
                for ch in x["inputs"]:
                    binary(ch)
        binary(d["plan"])

        def visit(node: dict) -> None:
            if "scan" in node:
                return
            if "block" in node:
                for inp in node["inputs"]:
                    visit(inp)
                return
            if len(inputs_of(node)) > 2:
                def mark(x: dict, top: bool) -> None:
                    if "op" in x and (top or not x.get("cut")):
                        if len(x["children"]) >= 2:
                            for ch in x["children"]:
                                if "op" in ch and has_inputs(ch):
                                    ch["cut"] = True
                        for ch in x["children"]:
                            mark(ch, False)
                mark(node, True)
            for x in inputs_of(node):
                visit(x)
        visit(d["plan"])

    # -- lift
    def lift(self, q: str, check: bool = True) -> str:
        """check=False: without check_lift, for a candidate written by another tool, whose keys need not give the key
        equalities of the query; the verifier decides on it."""
        d = self.description(q)
        self._cut_wide_fences(d)
        alias = {lf["index"]: lf["alias"] for lf in d["leaves"]}

        def col(tok: str) -> str:               # `#3.movie_id` -> `@mi_idx::@movie_id`; `#9.c2` of an operator -> `@t9::@c2`
            i, name = tok[1:].split(".", 1)
            return f"@{alias[int(i)]}::@{name}" if int(i) in alias else f"@t{i}::@{name}"

        def refs(expr: str, own: frozenset[int] = frozenset()) -> str:
            # a column of an operator of the same fence (`own`) is written with the name DuckDB prints, any other as above.
            # A `%` in front of a word (a LIKE pattern such as '%special%') would read as a value of the plan text
            # (`%7`): it is written as a full-width percent sign. The text of an expression is compared, never parsed back.
            s = _REF.sub(lambda m: m.group(3) if m.group(3) is not None and int(m.group(1)) in own else col(f"#{m.group(1)}.{m.group(2)}"),
                         expr).replace('"', "'")
            return re.sub(r"%(?=[\w$.])", "\uff05", s)

        num = lambda v: f"{float(v)!r} : f64"   # noqa: E731
        L = ["module {"]
        for t in sorted({lf["table"] for lf in d["leaves"]}):
            cols = sorted({(c, ty) for lf in d["leaves"] if lf["table"] == t for c, ty in lf["columns"]})
            L.append(f"  dbq.table @{t} {{columns = {{{', '.join(f'{c} = {ty}' for c, ty in cols)}}}}}")
        L.append("  func.func @main() {")
        n = [0]
        value: dict[int, str] = {}

        def fresh() -> str:
            n[0] += 1
            return f"%{n[0] - 1}"

        est: dict[int, float | None] = {int(i): r for i, r in d["scans"].items()}

        base_leaves = {lf["id"] for blk in d["blocks"] for lf in blk["leaves"] if lf["base"]}

        def leaf_rows(t: dict) -> None:           # a base-table leaf of a block: the estimate of the block's input
            if "leaf" in t:
                if t["leaf"] in base_leaves:
                    est[t["leaf"]] = t["rows"]
            else:
                leaf_rows(t["left"])
                leaf_rows(t["right"])
        for arr in d["arrangements"]:
            leaf_rows(arr["tree"])
        for lf in d["leaves"]:
            v = value[lf["index"]] = fresh()
            attrs = []
            if lf["restrictions"]:   # one item: this engine orders the restrictions of a scan itself
                items = [_clean(r) for r in lf["restrictions"]]
                attrs.append('pushdown = ["' + (items[0] if len(items) == 1 else " AND ".join(f"({x})" for x in items)) + '"]')
            if est.get(lf["index"]) is not None:
                attrs.append(f"rows = {num(est[lf['index']])}")
            attrs.append(f'table_identifier = "{lf["table"]}"')
            attrs.append(f"total_rows = {num(self._tables.get(lf['table'], 0))}")
            attrs += [f'{k} = "{v}"' for k, v in lf.get("info", {}).items()]   # read-only: what the engine chose (PostgreSQL)
            cols = ", ".join(f"{c} => @{lf['alias']}::@{c}({{type = {ty}}})" for c, ty in sorted(lf["columns"]))
            L.append(f"    {v} = dbq.scan  {{{', '.join(attrs)}}} strategy = full columns: {{{cols}}}")
        leaf_value: list[dict[int, str]] = [{} for _ in d["blocks"]]   # per block: leaf number -> the value it is read through

        def join(t: dict, vals: dict[int, str]) -> str:
            if "leaf" in t:
                return vals[t["leaf"]]
            # DuckDB's join probes with its left input and builds on its right one; the text form writes the build
            # side first, which is its default (`(X Y)`: the hash table is built on X)
            left, right = join(t["right"], vals), join(t["left"], vals)
            keys = [(col(b), col(a)) for a, b in t["keys"]]
            v = fresh()
            rows = f", rows = {num(t['rows'])}" if t["rows"] is not None else ""
            rows += "".join(f', {k} = "{v}"' for k, v in t.get("info", {}).items())   # read-only, as for a scan
            L.append(f"    {v} = dbq.join inner {left}, {right}  on [{','.join(a for a, _ in keys)}] = [{','.join(b for _, b in keys)}] (%arg0: !tuples.tuple){{")
            L.append("      tuples.return")
            L.append("    }  strategy = hash build = left attributes {nulls_equal = [" + ", ".join("0 : i8" for _ in keys) + f"]{rows}}}")
            return v

        def leaf_estimates(t: dict, out: dict[int, float | None]) -> dict[int, float | None]:
            if "leaf" in t:
                out[t["leaf"]] = t["rows"]
            else:
                leaf_estimates(t["left"], out)
                leaf_estimates(t["right"], out)
            return out

        def emit(node: dict, top: bool = False, rows: float | None = None) -> str:
            if "scan" in node:
                return value[node["scan"]]
            if "block" in node:
                blk, vals = d["blocks"][node["block"]], leaf_value[node["block"]]
                leaf_est = leaf_estimates(d["arrangements"][node["block"]]["tree"], {})
                for lf, inp in zip(blk["leaves"], node["inputs"]):
                    vals[lf["id"]] = emit(inp, rows=leaf_est.get(lf["id"]))
                return join(d["arrangements"][node["block"]]["tree"], vals)
            # operators outside the blocks: a connected piece of them is one fence over the blocks and scans below it
            ops, inputs = [], []

            def piece(x: dict) -> None:
                # an operator marked `cut` by its engine side is a fence of its own, an input of this one (the
                # DataFusion side marks the operators below one with several inputs, so that no fence has more
                # than two)
                if "op" in x and (x is node or not x.get("cut")):
                    ops.append(x)
                    for ch in x["children"]:
                        piece(ch)
                else:
                    inputs.append(x)
            piece(node)
            filters = [f for x in inputs if "block" in x for f in d["blocks"][x["block"]]["filters"]]
            vals = [emit(x) for x in inputs]
            # PostgreSQL: the one outer, semi or anti join of this fence, over exactly its two inputs, preserved side
            # first: what PostgreSQL chose for it (read-only); a schedule sets `method` and `build` beside them
            pj = [a for a in ops if a.get("pg_pjoin")]
            pj_attrs = ([f'pg_method = "{pj[0]["pg_pjoin"]["method"]}"', f'pg_build = "{pj[0]["pg_pjoin"]["build"]}"']
                        if len(pj) == 1 and [id(c) for c in pj[0]["children"]] == [id(x) for x in inputs] else [])
            own = frozenset(int(c[1:].split(".", 1)[0]) for a in ops for c, _ in a["defs"])
            body = [f"      duck.{a['op'].lower()}{' ' + a['join'].lower() if a.get('join') else ''} {refs(expr, own)} : {ty}" for a in ops for expr, _, ty in a["exprs"]]
            body += [f"      duck.filter {refs(f, own)} : BOOLEAN" for f in filters]
            if not top:
                defs = [(col(c), ty) for a in ops for c, ty in a["defs"]]
                v = fresh()
                L.append(f"    {v} = dbq.fence {', '.join(vals)} computes : [{','.join(f'{c}({{type = {ty}}})' for c, ty in defs)}] "
                         "(%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){")
                attrs = ([f"rows = {num(rows)}"] if rows is not None else []) + pj_attrs
                L.extend(body + ["      tuples.return", "    }" + (f" attributes {{{', '.join(attrs)}}}" if attrs else "")])
                return v
            # the result columns: those of the topmost projection (an order or a limit above it has no expressions)
            out = next((a["exprs"] for a in ops if a["op"] == "PROJECTION" and a["exprs"]), None) or \
                next((a["exprs"] for a in ops if a["exprs"]), None)
            if not out:      # the top fence was cut below an operator without expressions (a union): the columns of
                below: list[dict] = []          # the first operator below it that has some

                def walk(x: dict) -> None:
                    if "op" in x:
                        below.append(x)
                        for ch in x["children"]:
                            walk(ch)
                    elif "block" in x:
                        for ch in x["inputs"]:
                            walk(ch)
                walk(node)
                out = next((a["exprs"] for a in below if a["op"] == "PROJECTION" and a["exprs"]), None) or \
                    next((a["exprs"] for a in below if a["exprs"]), None)
            if not out:
                raise Refused("nothing above the joins")
            names, k = [], 0
            for _, name, _ in out:               # result column names, made unique and plain
                base = re.sub(r"\W", "_", name) or "c"
                k += 1
                names.append(base if base not in names else f"{base}_{k}")
            v = fresh()
            kind = f"dbq.aggregate {vals[0]} []" if len(vals) == 1 else f"dbq.fence {', '.join(vals)}"
            L.append(f"    {v} = {kind} computes : [{','.join(f'@out::@{nm}({{type = {ty}}})' for nm, (_, _, ty) in zip(names, out))}] "
                     "(%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){")
            L.extend(body)
            L.append("      tuples.return")
            attrs = (["rows = 1.0 : f64"] if any(a["op"] == "AGGREGATE" and not a.get("groups") for a in ops) and len(vals) == 1 else []) + \
                (pj_attrs if len(vals) != 1 else [])
            L.append("    }" + (f" attributes {{{', '.join(attrs)}}}" if attrs else ""))
            # `workers`: the threads DuckDB's own plan runs with here (a schedule may ask for fewer, never for more)
            L.append(f"    dbq.result {v} [{','.join(f'@out::@{nm}' for nm in names)}] => [{', '.join(json.dumps(nm) for nm in names)}] {{result_id = 0 : i32, workers = {self.threads}}}")
            return v

        if "op" not in d["plan"]:
            raise Refused("nothing above the joins")
        emit(d["plan"], top=True)
        L += ["    return", "  }", "}"]
        ir = "\n".join(L) + "\n"
        # the name each leaf of a block has in a plan text (a scan: its alias; another operator: its name by the table)
        plan = Plan(ir)
        self._names[q] = [{plan.name[id(plan.by[v])]: i for i, v in vals.items()} for vals in leaf_value]
        if check:
            self.check_lift(q, ir)
        return ir

    def check_lift(self, q: str, ir: str) -> None:
        """The lifted plan against the description it was written from: it reads back, it passes the checker against
        itself, the keys of its joins give the key equalities of the query, and it lowers to the arrangement DuckDB
        reported."""
        d = self.description(q)
        problems = judge.problems(ir, ir)
        if problems:
            raise Refused("the lifted plan does not pass the check against itself: " + problems[0][:200])

        def classes(pairs) -> set[frozenset[str]]:
            cl: list[set[str]] = []
            for a, b in pairs:
                hit = [c for c in cl if a in c or b in c]
                new = {a, b}.union(*hit) if hit else {a, b}
                cl = [c for c in cl if c not in hit] + [new]
            return {frozenset(c) for c in cl}

        def tree_keys(t: dict) -> list[tuple[str, str]]:
            return [] if "leaf" in t else [(a, b) for a, b in t["keys"]] + tree_keys(t["left"]) + tree_keys(t["right"])
        for blk, arr in zip(d["blocks"], d["arrangements"]):
            if classes(blk["equalities"]) != classes(tree_keys(arr["tree"])):
                raise Refused("the keys of DuckDB's joins do not give the key equalities of the query")
        tree, _ = self.lower(q, ir)
        if tree != d["arrangement"]:
            raise Refused(f"the lifted plan lowers to {tree}, DuckDB reported {d['arrangement']}")

    # -- lower
    def lower(self, q: str, ir: str, allow: tuple[str, ...] = ()) -> tuple[str, int]:
        """(arrangement text: one tree per block, threads) of a plan of query `q`. `allow`: the decisions of
        struct_verify that an engine side takes besides the tree, the build sides and the threads (PostgreSQL: the
        join `method`, the scan `access`); any other one is refused."""
        if q not in self._names:
            self.lift(q)
        plan = Plan(ir)
        if sum(r.tree.kind != "leaf" for r in plan.regions) != len(self._names[q]):
            raise Refused("the plan does not have the blocks of the query")
        if "fence_join" not in allow:
            for o in plan.ops:
                if o.kind == "fence" and re.search(r'\b(method|build) = "', o.text.splitlines()[-1]):
                    raise Refused(f"`{plan.name.get(id(o), 'fence')}`: the algorithm or side of a join inside a fence is no decision on this engine")

        def go(t: T, index: dict[str, int]) -> str:
            if t.kind == "leaf":
                if "access" not in allow and t.op is not None and re.search(r'\baccess(_index)? = "', t.op.text):
                    raise Refused(f"`{t.name}`: the table access is no decision on this engine")
                return str(index[t.name])
            if t.kind != "join":
                raise Refused(f"an operator `{t.name}` inside the join tree")
            if "method" in t.dec and "method" not in allow:
                raise Refused("the join method is no decision on this engine")
            if t.dec.get("strategy", "hash") != "hash":
                raise Refused(f"strategy = {t.dec.get('strategy')}: this engine has hash joins only")
            if not t.on:
                raise Refused("a join without a key equality")
            a, b = go(t.kids[0], index), go(t.kids[1], index)
            return f"({a} {b})" if t.dec.get("build", "left") == "right" else f"({b} {a})"   # DuckDB builds on the right
        trees = []
        for index in self._names[q]:
            reg = plan.region_of(index)
            if reg is None:
                raise Refused("the plan has no region over the leaves " + ", ".join(sorted(index)))
            trees.append(go(reg.tree, index))
        m = re.search(r"\bworkers = (\d+)", plan.root.text)
        workers = int(m.group(1)) if m else self.threads
        if workers > self.threads:
            raise Refused(f"workers = {workers}: DuckDB's own plan runs with {self.threads} threads here, and a plan gets no more")
        return ";".join(trees), workers

    # -- run
    def _optimized(self) -> tuple[int, float]:
        """(how many optimizations of queries over base tables this connection has timed, milliseconds of the last one)"""
        n, ms = self.con.execute("SELECT dbq_last_optimize()").fetchone()[0].split()
        return int(n), float(ms)

    def reference_rows(self, q: str) -> list[tuple]:
        """The rows of DuckDB's own plan (no arrangement, default settings)."""
        return self.con.execute(self.sql_of(q)).fetchall()

    def signature(self, q: str, passes) -> str:
        """DuckDB's physical plan of query q with the optimizer passes `passes` switched off, as a text of its operators
        and what they say of themselves without estimates: two hint texts with one signature give one plan. Planning
        only (EXPLAIN, JSON)."""
        c = self.con
        try:
            c.execute(f"SET disabled_optimizers = '{','.join(passes)}'")
            got = c.execute("EXPLAIN (FORMAT JSON) " + self.sql_of(q)).fetchall()
        finally:
            c.execute("SET disabled_optimizers = ''")
        plan = json.loads(got[-1][-1])

        def sig(n) -> str:
            if isinstance(n, list):
                return "".join(sig(x) for x in n)
            extra = {k: v for k, v in (n.get("extra_info") or {}).items() if "Estimated" not in k}
            return "(" + str(n.get("name")) + json.dumps(extra, sort_keys=True) + sig(n.get("children", [])) + ")"
        return sig(plan)

    def run(self, q: str, ir: str | None, reps: int = 1, check_rows: list[tuple] | None = None, timeout: float | None = None) -> dict:
        """Execute query `q`: under the plan `ir`, or DuckDB's own plan if `ir` is None or the text NATIVE. The
        statement is prepared once under the arrangement; the executions are timed. The arrangement stays set while
        they run, so that a statement that is planned again is planned the same way (and refused if DuckDB does not
        keep the tree). `timeout` (seconds) interrupts one execution."""
        c, sql = self.con, self.sql_of(q)
        if ir is not None and ir.lstrip().startswith(NATIVE.strip()):
            ir = None
        try:
            off = hints_of(ir) or []
        except Refused as e:
            return {"ok": False, "error": f"not a plan this engine runs: {e}"[:600]}
        if off or (ir is not None and ir.lstrip().startswith(HINTS.strip())):
            ir = None                                    # DuckDB's own planner, with those passes off
        estimates = ir is not None and ir.lstrip().startswith(ESTIMATES.strip())
        try:
            tree, threads = (None, self.threads) if ir is None else self.lower(q, ir)
        except Refused as e:
            return {"ok": False, "error": f"not a plan this engine runs: {e}"[:600]}
        times, rows, cols, info = [], None, [], {}
        timer = None
        try:
            c.execute(f"SET threads = {threads}")
            if off:
                c.execute(f"SET disabled_optimizers = '{','.join(off)}'")
                info["hints"] = off
            if tree:
                c.execute(f"SET disabled_optimizers = '{KEEP_EST if estimates else KEEP}'")
                c.execute(f"SET dbq_estimates = {'true' if estimates else 'false'}")
                if self.description(q).get("skip"):       # the blocks the description left out are left out here too
                    c.execute(f"SET dbq_skip = '{self.description(q)['skip']}'")
                c.execute(f"SET dbq_tree = '{tree}'")
                c.execute("SET dbq_lift = true")
            t0 = time.perf_counter()
            c.execute("PREPARE dbq_stmt AS " + sql)
            info["prepare_ms"] = (time.perf_counter() - t0) * 1e3
            if tree:
                got = json.loads(c.execute("SELECT dbq_last_plan()").fetchone()[0])
                if not got.get("ok") or got.get("arrangement") != tree or not got.get("imposed"):
                    return {"ok": False, "error": f"the plan DuckDB prepared is not the arrangement asked for: {str(got)[:200]}"}
                # the joins outside the blocks (an outer join, a join on an inequality): as in DuckDB's own plan, or not
                info["outside_same"] = got.get("fixed") == self.description(q)["fixed"]
                if not info["outside_same"]:    # See description(); a fence is DuckDB's own plan of these joins
                    return {"ok": False, "error": "under this arrangement DuckDB plans the joins outside the blocks otherwise than in its own plan: "
                                                  f"{got.get('fixed')} for {self.description(q)['fixed']}"[:400], "arrangement": tree}
                planned = got["optimizations"]
            wall, optimize = [], []
            for _ in range(reps):
                if timeout:
                    timer = threading.Timer(timeout, c.interrupt)
                    timer.start()
                n0 = self._optimized()[0]
                t0 = time.perf_counter()
                rows = c.execute("EXECUTE dbq_stmt").fetchall()
                w = (time.perf_counter() - t0) * 1e3
                cols = [d[0] for d in c.description]
                if timer is not None:
                    timer.cancel()
                n1, ms = self._optimized()
                # DuckDB plans a prepared statement again when it is executed. A plan of the interface skips the join
                # ordering (or gives it nothing to order) and DuckDB's own plan does not, so the optimizer's time is taken
                # out of both: what is timed is the execution (with parsing, binding and the physical plan, which are the
                # same work for both).
                opt = ms if n1 > n0 else 0.0
                wall.append(w); optimize.append(opt); times.append(w - opt)
            info.update(wall=wall, optimize=optimize)
            if tree:   # executions that planned the statement again (each of them under the same arrangement)
                info["planned_again"] = json.loads(c.execute("SELECT dbq_last_plan()").fetchone()[0])["optimizations"] - planned
        except duckdb.InterruptException:
            return {"ok": False, "error": f"timeout after {timeout} s", "arrangement": tree}
        except duckdb.Error as e:
            return {"ok": False, "error": f"{type(e).__name__}: {e}"[:600]}
        finally:
            if timer is not None:
                timer.cancel()
            for s in ("DEALLOCATE PREPARE dbq_stmt", "SET dbq_tree = ''", "SET dbq_estimates = false", "SET dbq_lift = false", "SET disabled_optimizers = ''", f"SET threads = {self.threads}",
                      "SET dbq_skip = ''"):
                try:
                    c.execute(s)
                except duckdb.Error:
                    pass
        out = {"ok": True, "times": times, "rows": rows, "arrangement": tree, "threads": threads, **info}
        if check_rows is not None:
            # rows that are equal on every ORDER BY key may come in any order: compared as sets, as on LingoDB
            ok, msg = reference.compare([list(r) for r in rows], check_rows, reference.has_order_by(sql), printed=False,
                                        order_keys=reference.order_keys(sql, cols))
            out.update(ok=ok, msg=msg)
        return out


def main(argv: list[str]) -> int:
    if len(argv) < 2 or argv[0] not in ("lift", "view", "describe"):
        print(__doc__)
        return 2
    ldb.set_workload(os.environ.get("DBIR_WORKLOAD", "job"))
    eng = Duck(threads=int(os.environ.get("DBQ_DUCK_THREADS", "2")), memory_limit=os.environ.get("DBQ_DUCK_MEMORY", "4GB"))
    for q in argv[1:]:
        if argv[0] == "describe":
            print(json.dumps(eng.description(q), indent=1))
        elif argv[0] == "lift":
            print(eng.lift(q))
        else:
            from view import view
            print(view(Plan(eng.lift(q))))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
