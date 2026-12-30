#!/usr/bin/env python3
"""The proven plan check as the gate of a tuning loop: printed dbq plan -> the model of proofs/DbqCheck -> dbqcheck.

`proofs/DbqCheck/Core.lean` defines plans and `check S C`; `Soundness.lean` proves that a candidate C it accepts returns
the bag of the start plan S; `proofs/.lake/build/bin/dbqcheck -` runs that function on one JSON pair a line. This file is
the part of the gate the proof does not cover, the translation of a printed plan into the model. It imports nothing of
proto/ (no parser, signature or column table shared with struct_verify.py) and is meant to be read line by line.

    gate = Gate(); ok, why = gate.check(start_ir, candidate_ir)     # an untranslatable plan is a reject, with the reason
    python proto/lean_gate.py [all_1126 runs_1126 random_1126]      # validation against lean_agree.py, text only

One region of movable operators at a time (a fence and the tested side of a join start a new region):
  dbq.scan          scan a t restr: t is the scan's identity, which holds the datasource (the restriction the engine
                    applies); each `pushdown` entry is also a restriction on the scan, so the entries must be the same
                    multiset (their order is a decision; DBQToRelAlg.cpp refuses a list that is not a permutation)
  dbq.filter        filter: the predicate is the operator's identity, its reads the columns it names; when its region
                    is nothing but one equality of two columns, it also carries that equality (`eq`, flag 0), which the
                    model counts with the join keys (a join may then leave out a key that the filter makes redundant)
  dbq.map           map: hands up its `computes` columns under its own name
  inner join, crossproduct   join. Keys: the `on` pairs with their nulls_equal flags (absent: all 0, as DBQToRelAlg.cpp
                    lowers it), and, if the predicate region is nothing but a conjunction of equalities of a left and a
                    right column, those with flag 0 (SQL `=`). Any other non-empty region is a filter above the join (it
                    is a conjunct of the join condition). Anything else on the join is refused.
  semi, anti, single, outer join   pjoin, left preserved, right tested; the identity keeps the key pairs (canonical order,
                    each with its flag), the region and the mapping
  everything else   a fence over its operands: aggregate, groupjoin, sort, topk, limit, tmp (one fence per result, named
                    by its index), project, rename, full join; dbq.result is the root and its identity holds the dbq.table
                    declarations
  an operator above whose regions hold an operation that may fail (a division; TOTAL_OPS below) is a fence as well,
                    and a scan with such a restriction keeps the order of its restrictions
  refused           mark and collection joins, unknown operators, lines outside the module skeleton, a result read twice
                    or never, a region that uses a value from outside it, a column read that no operator below hands up
                    or that two hand up (HANDS), a column a pjoin reads that both of its operands carry.
  shared inputs    A left-built hash semi/anti join with a fully renamed copy of a shared input can instead be
                   a binary fence. See shared_input_fence for the assumptions on the two inputs and their names.
A column is (the operator that hands it up in the region, its printed name `@scope::@name`). An operator's identity is
its printed text with SSA names renumbered in order of appearance and only the entries of DROP / KEYWORDS removed: an
attribute not listed there is kept, so an unknown one makes the identity differ. Names and ids are sha256 prefixes (96 bits).
"""
from __future__ import annotations

import hashlib
import json
import re
import subprocess
import sys
import time
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DBQCHECK = ROOT / "proofs" / ".lake" / "build" / "bin" / "dbqcheck"

# Decisions and estimates (DBQOps.td: decisions are closed enumerations, each with a semantics-preserving lowering;
# estimates are read by no lowering): dictionary entries by kind (None: every kind), then the keyword decisions of the
# assembly formats. `index`/`table` go with `strategy = index_nl`: that the index covers the keys is struct_verify's
# engine rule 9, outside the model. nulls_equal and pushdown are removed from the text and translated (see above).
ESTIMATES = {"rows", "total_rows", "selectivity", "evaluationCost", "rows_actual",
             "pg_method", "pg_access", "pg_index", "pg_indexes", "pg_build"}   # pg_*: what PostgreSQL chose, written read-only by its lift
DEVICE = {"device", "gpu_exec", "agg_strategy", "block_threads", "sm_blocks", "probe_filter", "residency"}
# PostgreSQL's decisions: a join's algorithm, a scan's access path (proto/pg/pg_engine.py turns them into
# plan advice; an engine side that does not take them refuses them)
DROP = {None: ESTIMATES | DEVICE, "join": {"nulls_equal", "index", "table", "method"}, "groupjoin": {"nulls_equal"},
        "scan": {"virtual", "pushdown", "access", "access_index"}, "table": {"string_predicates"}, "result": {"workers"},
        # PostgreSQL: the algorithm and the inner side of the one outer, semi or anti join of a fence whose
        # two inputs are that join's preserved and tested sides (proto/pg/pg_engine.py writes the join in its logical
        # orientation, so neither decision changes the fence's text; the PostgreSQL side alone lowers them)
        "fence": {"method", "build"}}
KEYWORDS = {"join": ("strategy", "build"), "scan": ("strategy",), "aggregate": ("strategy",), "topk": ("strategy",)}

# What an operator hands to its consumer: the columns a reader above it may name. Each row is LingoDB's
# getAvailableColumns (lingo-db/src/compiler/Dialect/RelAlg/OperatorInterfaceImpl.cpp) or a superset of it. A column
# handed up too often only makes a read ambiguous, which is refused; one handed up too rarely could give a read the
# wrong producer. At run time a column is looked up by name and the first definition wins (ColumnMapping::define and
# merge in SubOpToControlFlow.cpp never overwrite). Never guess between two producers. For the special case of
# a fully renamed shared input we check physical binding locally and keep the join fixed as a fence.
HANDS = {
    "scan": "defs", "filter": "input", "map": "input+defs", "crossproduct": "input", "join inner": "input",
    "join semi": "left", "join anti": "left",                  # the tested side is not handed up
    "join single": "input+defs", "join outer": "input+defs",   # LingoDB: left + mapping; plans also read the right side
    "join full": "input+defs",                                 # LingoDB: the mapping
    "aggregate": "groupby+defs",                               # exactly
    "groupjoin": "left+defs+rightkeys",                        # LingoDB: the keys of both sides + computes
    "sort": "input", "topk": "input", "limit": "input",
    "tmp": "input", "project": "input",                        # LingoDB: the listed columns
    "rename": "input+defs",   # LingoDB's availability hides the renamed names, but its RenameLowering keeps them defined
    "fence": "input+defs",    # the generic fence of the DuckDB and PostgreSQL sides (proto/duck/engine.py): one piece of
                              # operators the plan does not take apart; the operator table's row for any other operator
}
PJOINS = ("join semi", "join anti", "join single", "join outer")

# Expressions that cannot fail (assumption A3 asks for total expressions; the gate does not assume it). An
# operator that moves (a filter, a map, an inner join with a predicate, a join along its preserved side) is evaluated
# on other rows after a move: on rows that a filter or a join below it used to remove. That is harmless for an
# expression that has a value on every row, and not for one that can fail (a division by a divisor the removed rows
# held at zero). So an operator whose regions hold anything outside this list is not movable: it is translated as a
# fence, which keeps the bag below it, hence the rows it is evaluated on. The list is every scalar operation of the
# start plans of the six workloads except db.div (and db.mod, which none of them has); anything unknown is taken to fail.
# Measured on this LingoDB (small databases): integer and decimal add, sub and mul wrap on overflow, a cast
# between numeric types does not check the range, a float division by zero gives inf, a substring beyond the end is
# empty: all have a value on every row. An integer or decimal division by zero ends the process (SIGFPE), and so does
# a cast of a string that is not a number (std::invalid_argument): db.cast counts as total only when it does not read
# a number or a date out of a string or char (the workloads cast between numbers and from char<n> to string only).
TOTAL_OPS = {"db.constant", "tuples.getcol", "tuples.return", "db.compare", "db.cast", "db.or", "db.and", "db.not", "db.between",
             "db.mul", "db.sub", "db.add", "db.as_nullable", "db.isnull", "db.derive_truth", "db.null", "db.oneof", "db.nullable_get_val",
             "scf.if", "scf.yield", "arith.extui", "arith.constant", "arith.select", "db.runtime_call"}
TOTAL_CALLS = {"Like", "Substring", "ExtractFromDate", "Sqrt", "ToUpper", "DateAdd", "Concatenate"}
_TEXT = re.compile(r"!db\.(?:string|char)\b")
_OPNAME = re.compile(r"(?:%[\w$.]+(?:, %[\w$.]+)*(?::\d+)? = )?([a-z_]+\.[a-z_]+)\b")


def can_fail(op: "Op") -> bool:
    """Does a region of `op` hold an operation that may fail on some row (anything outside TOTAL_OPS / TOTAL_CALLS)?"""
    for j, line in enumerate(op.lines):
        if j in op.frame:
            continue
        m = _OPNAME.match(line)
        if not m:
            if line.strip("{} ") not in ("", "else"):
                return True                  # a line of a region that is not read: taken to fail
            continue
        if m.group(1) not in TOTAL_OPS:
            return True
        if m.group(1) == "db.runtime_call":
            c = re.search(r'db\.runtime_call "(\d+)"', line)
            if not c or op.strings[int(c.group(1))].strip('"') not in TOTAL_CALLS:
                return True
        if m.group(1) == "db.cast":          # total between numbers and from a char to a string; reading a number or a
            c = re.search(r"db\.cast %[\w$.#]+ : (.+) -> (.+)$", line.strip())    # date out of a string fails on a row
            if not c or (_TEXT.search(c.group(1)) and not _TEXT.search(c.group(2))):
                return True
    return False


def restriction_can_fail(p: str) -> bool:
    """A scan's restriction with arithmetic that may fail: a `/` or `%` outside its quoted constants."""
    return bool(re.search(r"[/%]", re.sub(r"'(?:[^']|'')*'", "", p.strip('"'))))

_STRING = re.compile(r'"(?:[^"\\]|\\.)*"')
_COL = r"@[\w$]+::@[\w$]+"
_DEF = re.compile(rf"({_COL})(?=\(\{{type)")          # a column definition: `@s::@c({type = T})`
_REF = re.compile(rf"({_COL})(?![\w$]|\(\{{type)")    # any other mention is a read (never a prefix of a definition)
_SSA = re.compile(r"%([\w$.]+)")                        # an SSA name; a result index `#k` is not part of it
_HEAD = re.compile(r"(?:%(\d+)(?::(\d+))? = )?dbq\.(\w+)\b(?: (\w+))?")


class Untranslatable(Exception):
    """The plan has something the translation does not cover; the gate rejects it."""


def _fail(why: str):
    raise Untranslatable(why)


def _h(text: str) -> str:
    return hashlib.sha256(text.encode()).hexdigest()[:24]


def _renumber(text: str) -> str:
    """SSA names replaced by %v0, %v1, ... in order of first appearance."""
    names: dict[str, str] = {}
    return _SSA.sub(lambda m: "%" + names.setdefault(m.group(1), f"v{len(names)}"), text)


def _balanced(s: str, i: int, step: int) -> int:
    """Index of the brace matching the one at s[i], scanning forward (step 1) or backward (step -1)."""
    depth = 0
    while 0 <= i < len(s):
        depth += {"{": step, "}": -step}.get(s[i], 0)
        if depth == 0:
            return i
        i += step
    raise Untranslatable("unbalanced braces")


def _flag(entry: str) -> bool:
    """One nulls_equal entry (`0 : i8`, `1`): does NULL equal NULL on this key pair."""
    m = re.fullmatch(r"\s*(\d+)(?:\s*:\s*i\d+)?\s*", entry) or _fail(f"nulls_equal entry {entry!r}")
    return int(m.group(1)) != 0


class Op:
    """One top-level operator. Its lines have their string literals masked as `"<index>"` (braces, `%` and `@` inside a
    LIKE pattern are not syntax); frame lines are the operator's own syntax (the first line and those that close one of
    its regions), the others are the regions' contents."""

    def __init__(self, lines: list[str], strings: list[str]):
        m = _HEAD.match(lines[0])
        self.kind = m.group(3) + (" " + (m.group(4) or "?") if m.group(3) == "join" else "")
        n, k = m.group(1), m.group(2)
        self.results = [] if n is None else [f"%{n}"] if k is None else [f"%{n}#{j}" for j in range(int(k))]
        self.lines, self.strings, self.frame, depth = lines, strings, [], 0
        for j, line in enumerate(lines):
            if depth == 0 or (depth == 1 and line.startswith("}")):
                self.frame.append(j)
            depth += line.count("{") - line.count("}")
        rhs = lines[0].split(" = ", 1)[1] if n is not None else lines[0]
        self.operands = re.findall(r"%\d+(?:#\d+)?(?![\w:#])", rhs)
        text = "\n".join(lines) if self.kind != "table" else re.sub(r"^dbq\.table @[\w$.]+", "", lines[0])
        if text.count("@") != 2 * len(re.findall(_COL, text)):
            raise Untranslatable(f"dbq.{self.kind}: a symbol that is not a column `@scope::@name`")
        self.defs, self.refs = set(_DEF.findall(text)), set(_REF.findall(text))
        if self.defs & self.refs and self.kind != "groupjoin":   # (a groupjoin aggregates the columns it maps)
            raise Untranslatable(f"dbq.{self.kind} reads a column it defines")
        # A region uses only values defined in it (block arguments `%arg0: T`, results `%7 = `, `%7:2 = `): one that used
        # a value of the plan would have an operand the tree does not show.
        known = set(re.findall(r"%([\w$.]+):\s", text)) | {d.group(1) for line in lines[1:] if (d := re.match(r"%([\w$.]+)(?::\d+)? = ", line))}
        operands = {v[1:].split("#")[0] for v in self.operands}
        for j, line in enumerate([rhs] + lines[1:]):
            used = set(_SSA.findall(re.sub(r"%[\w$.]+:\s", "", re.sub(r"^%[\w$.]+(?::\d+)? = ", "", line)))) - known
            if used - (operands if j == 0 else set()):
                raise Untranslatable(f"dbq.{self.kind}: a value from outside the operator: {sorted(used)}")

    def identity(self, body: bool = True, keys: bool = True) -> tuple[str, list[tuple[str, str, bool]], list[str]]:
        """-> (identity text, key pairs (left, right, nulls_equal) in canonical order, pushdown entries)."""
        kind, lines, f, captured = self.kind.split(" ")[0], list(self.lines), self.frame, {}
        # operands are structure, not identity, and so is which result of a tmp they read (its fence carries `#k`)
        lines[0] = re.sub(r"(%\d+)#\d+", r"\1", re.sub(r"^%\d+(?::\d+)? = ", "", lines[0]))
        if kind == "scan":                   # a scan prints its attribute dictionary right after its name ...
            if m := re.match(r"dbq\.scan\s+\{", lines[0]):
                i, e = m.end() - 1, _balanced(lines[0], m.end() - 1, 1)
                lines[0] = lines[0][:i] + self._dict(lines[0][i:e + 1], kind, captured) + lines[0][e + 1:]
        else:                                # ... any other operator last, after the `}` that closes its last region
            j = f[-1]
            cut = 1 if j else 0
            tail = lines[j][cut:].rstrip()
            if tail.endswith("}"):
                i = _balanced(tail, len(tail) - 1, -1)
                lines[j] = lines[j][:cut] + re.sub(r"\battributes\s*$", "", tail[:i]) + self._dict(tail[i:], kind, captured)
        for j in f:
            for word in KEYWORDS.get(kind, ()):
                lines[j] = re.sub(rf"(?<![\w@]){word} = \w+", "", lines[j])
        pairs: list[tuple[str, str, bool]] = []
        m = re.search(r" (?:on|behavior = \w+) \[([^\]]*)\] = \[([^\]]*)\]", lines[0])
        if m and kind in ("join", "groupjoin"):
            left, right = ([c.strip() for c in g.split(",") if c.strip()] for g in m.groups())
            flags = [False] * len(left)      # no attribute: NULL never equals NULL (DBQToRelAlg.cpp)
            if "nulls_equal" in captured:
                flags = [_flag(x) for x in captured["nulls_equal"].strip("[]").split(",") if x.strip()]
            if len(left) != len(right) or len(flags) != len(left) or not all(re.fullmatch(_COL, c) for c in left + right):
                raise Untranslatable(f"dbq.{self.kind}: keys {m.group(0)} with nulls_equal {captured.get('nulls_equal')}")
            pairs = sorted(zip(left, right, flags))                     # the order of a composite key is a decision
            keep = m.group(0)[:m.group(0).index("[")].rstrip() if kind == "groupjoin" else ""
            lines[0] = lines[0].replace(m.group(0), keep + (" keys " + repr(pairs) if keys else ""), 1)
        elif captured.get("nulls_equal", "[]").strip("[] "):
            raise Untranslatable(f"dbq.{self.kind}: nulls_equal without keys")
        text = re.sub(r"\s+", " ", _renumber("\n".join(line for j, line in enumerate(lines) if body or j in f))).strip()
        pushdown = [self._unmask(s) for s in re.findall(r'"\d+"', captured.get("pushdown", ""))]
        return self._unmask(text), pairs, pushdown

    def _dict(self, group: str, kind: str, captured: dict[str, str]) -> str:
        """An attribute dictionary `{k = v, unit, ...}` without its decisions and estimates, entries sorted."""
        entries, depth, cur = [], 0, ""
        for ch in group[1:-1] + ",":
            depth += (ch in "[{(<") - (ch in "]})>")
            if depth < 0:
                raise Untranslatable(f"dbq.{self.kind}: an attribute dictionary that does not parse")
            entries, cur = (entries + [cur.strip()], "") if ch == "," and depth == 0 else (entries, cur + ch)
        keep = []
        for e in filter(None, entries):
            key = (re.match(r"[\w$.]+|\"\d+\"", e) or _fail(f"dbq.{self.kind}: attribute {e[:40]}")).group(0)
            if key in DROP[None] | DROP.get(kind, set()):
                captured[key] = e[len(key):].strip().removeprefix("=").strip()
            else:
                keep.append(e)
        return " {" + ", ".join(sorted(keep)) + "}" if keep else ""

    def _unmask(self, text: str) -> str:
        return re.sub(r'"(\d+)"', lambda m: self.strings[int(m.group(1))], text)


def parse(ir: str) -> tuple[list[Op], list[str]]:
    """-> (top-level operators in order, identities of the dbq.table declarations). Every other line must be part of the
    skeleton `module { func.func @main() { ... return } }`."""
    strings: list[str] = []
    text = _STRING.sub(lambda m: strings.append(m.group(0)) or f'"{len(strings) - 1}"', ir)
    lines, ops, tables, seen, i = [line.strip() for line in text.splitlines()], [], [], Counter(), 0
    while i < len(lines):
        if not _HEAD.match(lines[i]):
            if lines[i] not in ("", "}", "module {", "func.func @main() {", "return"):
                raise Untranslatable(f"line {i + 1} is not part of a dbq plan: {lines[i][:60]}")
            seen[lines[i]] += 1
            i += 1
            continue
        chunk, depth = [], 0
        while not chunk or depth > 0:        # an operator ends where its braces balance
            if i == len(lines):
                raise Untranslatable("an operator is not closed")
            chunk.append(lines[i])
            depth += lines[i].count("{") - lines[i].count("}")
            i += 1
        if depth < 0:
            raise Untranslatable("unbalanced braces")
        op = Op(chunk, strings)
        (tables.append(op.identity()[0]) if op.kind == "table" else ops.append(op))
    if [seen[k] for k in ("module {", "func.func @main() {", "return", "}")] != [1, 1, 1, 2]:
        raise Untranslatable("not one module with one func.func @main")
    return ops, sorted(tables)


class _Translation:
    def __init__(self, ir: str):
        self.ops, self.tables = parse(ir)
        self.by: dict[str, Op] = {}
        uses: Counter = Counter()
        for op in self.ops:                  # SSA order: an operand is defined above its reader, and once
            for v in op.operands:
                uses[v] += 1 if v in self.by else _fail(f"operand {v} of dbq.{op.kind} is not defined above it")
            if any(r in self.by for r in op.results):
                raise Untranslatable(f"{op.results[0]} is defined twice")
            self.by.update({r: op for r in op.results})
        # the model's plans are trees: every result is read exactly once (twice would be a DAG; never, an operator that
        # struct_verify counts as deleted). With SSA order, every operator is then below the one dbq.result.
        roots = [op for op in self.ops if op.kind == "result"]
        if any(uses[r] != 1 for r in self.by) or len(roots) != 1 or len(roots[0].operands) != 1:
            raise Untranslatable(f"not a tree below one dbq.result: {sorted(r for r in self.by if uses[r] != 1)[:4]}")
        self.root = roots[0]

    def plan(self) -> dict:
        c, L = self.region(self.root.operands[0])
        self.owners(self.root, L)            # what the result names is produced below it, once
        return {"op": "fence1", "a": "result", "o": _h(self.root.identity()[0] + "\n" + "\n".join(self.tables)), "c": c}

    @staticmethod
    def owner(col: str, leaves: list, who: str) -> list[str]:
        """The model column of `col`: [the one leaf of `leaves` that hands it up, its printed name]."""
        found = [name for name, hand in leaves if col in hand]
        return [found[0], col] if len(found) == 1 else _fail(f"{who} reads {col}, which {len(found)} operators below it hand up")

    def owners(self, op: Op, leaves: list, cols=None) -> list[list[str]]:
        return [self.owner(c, leaves, f"dbq.{op.kind}") for c in sorted(op.refs if cols is None else cols)]

    def region(self, v: str) -> tuple[dict, list]:
        """-> (model plan of the region whose top operator defines `v`, its leaves [(name, columns handed up)])."""
        op = self.by[v]
        k, ins = op.kind, op.operands
        if k == "scan":
            ident, _, pushdown = op.identity()
            if any(restriction_can_fail(p) for p in pushdown):   # then the order of the restrictions is no decision
                ident += " in the order " + repr(pushdown)
            a = "scan:" + _h(ident)
            restr = [{"id": "restr:" + _h(p), "reads": [[a, "*"]]} for p in pushdown]   # `*`: the whole stored row
            return {"op": "scan", "a": a, "t": _h(ident), "restr": restr}, [(a, frozenset(op.defs))]
        if k in ("filter", "map", "join inner", "crossproduct") + PJOINS and len(ins) == (1 if k in ("filter", "map") else 2) and can_fail(op):
            return self.fence(op, v)         # not movable: the rows it is evaluated on are those of the start plan
        if k == "filter" and len(ins) == 1 and not op.defs:
            c, L = self.region(ins[0])
            pred = {"id": "filter:" + _h(op.identity()[0]), "reads": self.owners(op, L)}
            # a filter that is nothing but one equality of two columns says so (`eq`, flag 0: SQL `=`): the model then
            # counts it with the join keys in rule 2 (Core.lean `ties`), and its meaning includes the equality
            eqs = _equalities([line for j, line in enumerate(op.lines) if j not in op.frame])
            if eqs and len(eqs) == 1 and eqs[0][0] != eqs[0][1]:
                pred["eq"] = [False, self.owner(eqs[0][0], L, "an equality"), self.owner(eqs[0][1], L, "an equality")]
            return {"op": "filter", "p": pred, "c": c}, L
        if k == "map" and len(ins) == 1:
            c, L = self.region(ins[0])
            ident = op.identity()[0]
            a = "map:" + _h(ident)
            return {"op": "map", "a": a, "o": _h(ident), "reads": self.owners(op, L), "c": c}, L + [(a, frozenset(op.defs))]
        if k in ("join inner", "crossproduct") and len(ins) == 2:
            return self.inner(op)
        if k in PJOINS and len(ins) == 2:
            (c, L), (t, T) = self.region(ins[0]), self.region(ins[1])
            ident, pairs, _ = op.identity()
            right = frozenset().union(*(hand for _, hand in T))
            if any(op.refs & hand & right for _, hand in L):
                fixed = self.shared_input_fence(op, pairs, c, L, t, right)
                if fixed is not None:
                    return fixed
            reads = []
            for col in sorted(op.refs):      # every column it reads is the preserved side's or the tested side's
                left = sum(col in hand for _, hand in L)
                if left > 1 or (left == 1) == (col in right):
                    raise Untranslatable(f"dbq.{k} reads {col}: {left} producers on the left, {int(col in right)} on the right")
                reads += [self.owner(col, L, k)] if left else []
            if any(not any(a in hand for _, hand in L) or b not in right for a, b, _ in pairs):
                raise Untranslatable(f"dbq.{k}: a key column is not handed up by the operand of its side")
            a = k.replace(" ", ":") + ":" + _h(ident)
            hand = frozenset(op.defs) | (right if HANDS[k] == "input+defs" else frozenset())
            return {"op": "pjoin", "a": a, "o": _h(ident), "reads": reads, "c": c, "t": t}, L + [(a, hand)]
        if k in HANDS and k not in PJOINS + ("scan", "filter", "map", "join inner", "crossproduct"):
            return self.fence(op, v)
        raise Untranslatable(f"dbq.{k} with {len(ins)} operands is not covered")

    def shared_input_fence(self, op, pairs, c, L, t, right):
        """Recognize a fully renamed second use of a materialized input, with no other name collisions.

        For a left-built hash semi/anti join, RelAlgToSubOp::translateHJWithMarker gathers the left row
        before combining it with the probe tuple. getRequired includes left keys and predicate reads.
        PrepareForLowering imports only columns missing from the gathered row. Thus a source name still
        present in RenameLowering's mapping cannot shadow a required left column. Keep this exact physical
        join over two independently checked children. Other ambiguous references still fail closed.
        """
        if (op.kind not in ("join semi", "join anti") or not pairs or op.defs
                or not re.match(r"^}\s+strategy = hash build = left(?:\s|$)", op.lines[-1])):
            return None
        left, tested = op.operands
        rename = self.by[tested]
        if rename.kind != "rename" or len(rename.operands) != 1:
            return None
        tmp = self.by[rename.operands[0]]
        if tmp.kind != "tmp" or len(tmp.results) != 2 or len(tmp.operands) != 1:
            return None
        source = self.by[tmp.operands[0]]
        while source.kind == "filter" and len(source.operands) == 1:
            source = self.by[source.operands[0]]
        if (source.kind != "scan" or source.defs != tmp.refs or tmp.refs != rename.refs
                or len(rename.defs) != len(rename.refs) or right != rename.defs | rename.refs):
            return None
        # Set equality alone does not exclude repeated aliases, repeated sources, or a many-to-one mapping.
        mapping = re.findall(rf"({_COL})\(\{{type = [^{{}}]+\}}\)=\[({_COL})\]", "\n".join(rename.lines))
        if (len(mapping) != len(rename.defs) or {a for a, _ in mapping} != rename.defs
                or {b for _, b in mapping} != rename.refs or len(_DEF.findall("\n".join(rename.lines))) != len(mapping)
                or len(_REF.findall("\n".join(rename.lines))) != len(mapping)):
            return None
        # Both views must originate at this very tmp. Allow no projection, other rename, or
        # column-hiding operator on the path from the preserved use to this join.
        pending, leaves = [left], []
        while pending:
            v = pending.pop()
            child = self.by[v]
            if child.kind == "join inner":
                pending.extend(child.operands)
            elif child.kind == "scan" or child is tmp:
                leaves.append(child)
            else:
                return None
        cols = frozenset().union(*(h for _, h in L))
        if (leaves.count(tmp) != 1 or len(cols) != sum(len(h) for _, h in L)
                or not tmp.refs <= cols or cols & rename.defs or not op.refs <= cols | rename.defs
                or any(a not in cols or b not in rename.defs for a, b, _ in pairs)):
            return None
        # Include the implementation, build side, key order and predicate in the fence identity.
        tag = _h(op._unmask(_renumber("\n".join(op.lines))))
        name = "shared:" + tag
        return {"op": "fence2", "a": name, "o": tag, "c1": c, "c2": t}, [(name, cols)]

    def inner(self, op: Op) -> tuple[dict, list]:
        (l, Ll), (r, Lr) = self.region(op.operands[0]), self.region(op.operands[1])
        residue, pairs, _ = op.identity(body=False, keys=False)
        if residue != {"crossproduct": "dbq.crossproduct %v0, %v1", "join inner": "dbq.join inner %v0, %v1 (%v2: !tuples.tuple){ }"}[op.kind]:
            raise Untranslatable(f"dbq.{op.kind} with more than keys, a predicate and decisions: {residue[:160]}")
        keys = [[f, self.owner(a, Ll, "a left key"), self.owner(b, Lr, "a right key")] for a, b, f in pairs]
        join = {"op": "join", "keys": keys, "l": l, "r": r}
        body = [line for j, line in enumerate(op.lines) if j not in op.frame]
        eqs = _equalities(body)
        side = lambda c: (any(c in h for _, h in Ll), any(c in h for _, h in Lr))   # noqa: E731
        one = ((True, False), (False, True))  # handed up by exactly one of the operands
        if body in ([], ["tuples.return"]):  # no predicate
            return join, Ll + Lr
        if eqs and all(side(a) in one and side(b) in one and side(a) != side(b) for a, b in eqs):
            for a, b in eqs:                 # a conjunction of left = right equalities: keys on which NULL != NULL
                a, b = (a, b) if side(a)[0] else (b, a)
                keys.append([False, self.owner(a, Ll, "an equality"), self.owner(b, Lr, "an equality")])
            return join, Ll + Lr
        pred = {"id": "region:" + _h(op._unmask(re.sub(r"\s+", " ", _renumber("\n".join(body))))),
                "reads": self.owners(op, Ll + Lr, set(_REF.findall("\n".join(body))))}
        return {"op": "filter", "p": pred, "c": join}, Ll + Lr        # any other region: its predicate above the join

    def fence(self, op: Op, v: str) -> tuple[dict, list]:
        subs = [self.region(w) for w in op.operands]
        if len(subs) not in (1, 2):
            raise Untranslatable(f"dbq.{op.kind} with {len(subs)} operands")
        self.owners(op, [leaf for _, L in subs for leaf in L], op.refs - op.defs)   # what it reads is produced, once
        ident, pairs, _ = op.identity()
        a = op.kind.replace(" ", ":") + ":" + _h(ident) + (v[v.index("#"):] if "#" in v else "")
        hands = [frozenset().union(*(h for _, h in L)) for _, L in subs]
        rule = HANDS[op.kind]
        hand = set(op.defs) if "defs" in rule else set()
        hand |= set().union(*hands) if rule.startswith("input") else hands[0] if rule.startswith("left") else set()
        if "groupby" in rule:
            m = re.match(r"%\d+ = dbq\.aggregate %\d+(?:#\d+)? \[([^\]]*)\]", op.lines[0]) or _fail("aggregate without group-by")
            hand |= set(re.findall(_COL, m.group(1)))
        if "rightkeys" in rule:
            hand |= {b for _, b, _ in pairs}
        node = {"op": "fence1", "a": a, "o": _h(ident), "c": subs[0][0]} if len(subs) == 1 else \
            {"op": "fence2", "a": a, "o": _h(ident), "c1": subs[0][0], "c2": subs[1][0]}
        return node, [(a, frozenset(hand))]


def _equalities(body: list[str]) -> list[tuple[str, str]] | None:
    """The column equalities of a predicate region that is exactly their conjunction: every value is a column read, an
    `eq` of two of them or a `db.and`, and all of them feed the returned value. None for any other region."""
    cols, eqs, ands, ret = {}, {}, {}, None
    for line in body:
        if m := re.fullmatch(rf"%([\w$.]+) = tuples\.getcol %[\w$.]+ ({_COL}) : .+", line):
            cols[m.group(1)] = m.group(2)
        elif m := re.fullmatch(r"%([\w$.]+) = db\.compare eq %([\w$.]+) : .+?, %([\w$.]+) : .+", line):
            eqs[m.group(1)] = (m.group(2), m.group(3))
        elif m := re.fullmatch(r"%([\w$.]+) = db\.and ((?:%[\w$.]+, )*%[\w$.]+) : .+", line):
            ands[m.group(1)] = re.findall(r"%([\w$.]+)", m.group(2))
        elif m := re.fullmatch(r"tuples\.return %([\w$.]+) : .+", line):
            ret = m.group(1)
        else:
            return None
    out, used, todo = [], set(), [ret] if ret else []
    while todo:
        v = todo.pop()
        used.add(v)
        if v in ands:
            todo += ands[v]
        elif v in eqs and all(x in cols for x in eqs[v]):
            used |= set(eqs[v])
            out.append((cols[eqs[v][0]], cols[eqs[v][1]]))
        else:
            return None
    return out if used == set(cols) | set(eqs) | set(ands) else None


def engine_facts(ir: str) -> dict:
    """What the two engine rules of proofs/DbqCheck/Core.lean (`engineOk`) read of a plan: the worker threads written on
    dbq.result, and every index nested-loop join (`strategy = index_nl`) with the facts rule 9 needs. Written apart from
    the translation above and from struct_verify.py."""
    ops, _ = parse(ir)
    by = {r: op for op in ops for r in op.results}
    readers = Counter(v for op in ops for v in op.operands)
    unmask = lambda op, s: re.sub(r'"(\d+)"', lambda m: op.strings[int(m.group(1))], s)  # noqa: E731  (the literals back in)
    root = next(op for op in ops if op.kind == "result")
    w = re.search(r"\bworkers = (\d+)", "\n".join(root.lines[i] for i in root.frame))
    # the indexes the plan's catalog declares: dbq.table @T {..., indexes = {name = ["col", ...], "a.b" = [...]}}
    declared: dict[tuple[str, str], list[str]] = {}
    for line in ir.splitlines():
        m = re.match(r'\s*dbq\.table @([\w$.]+) .*\bindexes = \{(.*?\])\}', line)
        if m:
            for name, cols in re.findall(r'("[^"]+"|[\w.$]+) = \[([^\]]*)\]', m.group(2)):
                declared[(m.group(1), name.strip('"'))] = re.findall(r'"([^"]+)"', cols)
    joins = []
    for op in ops:
        frame = unmask(op, "\n".join(op.lines[i] for i in op.frame))
        if not op.kind.startswith("join") or not re.search(r"\bstrategy = index_nl\b", frame):
            continue
        ix, tb = re.search(r'\bindex = "([^"]*)"', frame), re.search(r'\btable = "([^"]*)"', frame)
        index, table = (ix.group(1) if ix else ""), (tb.group(1) if tb else "")
        build = re.search(r"\bbuild = (\w+)", frame)
        on = re.search(r"\bon \[([^\]]*)\] = \[([^\]]*)\]", op.lines[0])
        left = [c.strip() for c in on.group(1).split(",") if c.strip()] if on else []
        right = [c.strip() for c in on.group(2).split(",") if c.strip()] if on else []
        scan = by.get(op.operands[0]) if op.operands else None
        head = unmask(scan, scan.lines[0]) if scan is not None else ""
        is_scan = scan is not None and scan.kind == "scan" and f'table_identifier = "{table}"' in head
        # the scan's columns: `name => @scope::@col({type = ...})`
        base = {f"@{s}::@{c}": n for n, s, c in re.findall(r"([\w$]+) => @([\w$]+)::@([\w$]+)\(", head)} if is_scan else {}
        key_cols = [base.get(k) for k in left]
        extra = sorted((op.refs & (scan.defs if is_scan else set())) - set(left))
        probed = sorted((_h(by[v].identity()[0]), k) for k, v in enumerate(op.operands)
                        if v in by and by[v].kind == "scan" and f'table_identifier = "{table}"' in unmask(by[v], by[v].lines[0]))
        joins.append({"key": "|".join([op.kind, index, table, repr(sorted(zip(left, right))), build.group(1) if build else "", repr(probed)]),
                      "inner": op.kind == "join inner", "probesScanOfTable": is_scan,
                      "pushdown": bool(re.search(r"\bpushdown = \[", head)) if is_scan else False,
                      "readers": readers[op.operands[0]] if op.operands else 0,
                      "declared": declared.get((table, index), []),
                      "keyCols": None if None in key_cols or not is_scan else key_cols, "extraReads": bool(extra)})
    return {"workers": int(w.group(1)) if w else None, "joins": joins}


def translate(ir: str) -> dict:
    """The model plan (proofs/DbqCheck/Cli.lean, planOfJson) of a printed dbq plan; Untranslatable for anything else."""
    return _Translation(ir).plan()


class Gate:
    """One persistent `dbqcheck -`: check(start, candidate) -> (accepted, reason). Fails closed on everything."""

    def __init__(self, exe: Path = DBQCHECK):
        self.exe, self.proc, self.memo = exe, None, ("", None)

    def check(self, start_ir: str, cand_ir: str) -> tuple[bool, str]:
        try:
            if self.memo[0] != start_ir:     # the loop checks many candidates against one start plan
                self.memo = (start_ir, translate(start_ir))
            S = self.memo[1]
            SE = engine_facts(start_ir)
        except Exception as e:               # noqa: BLE001  (a translator defect must reject, not stop the loop)
            return False, f"start plan not translatable: {type(e).__name__}: {e}"
        try:
            C, CE = translate(cand_ir), engine_facts(cand_ir)
        except Exception as e:               # noqa: BLE001
            return False, f"candidate not translatable: {type(e).__name__}: {e}"
        try:
            if self.proc is None or self.proc.poll() is not None:
                self.proc = subprocess.Popen([str(self.exe), "-"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
            self.proc.stdin.write(json.dumps({"S": S, "C": C, "SE": SE, "CE": CE}, separators=(",", ":")) + "\n")
            self.proc.stdin.flush()
            out = self.proc.stdout.readline().strip()
        except OSError as e:
            self.proc = None
            return False, f"dbqcheck failed: {e}"
        return (True, "accept") if out == "accept" else (False, "rejected by the proven check" if out == "reject" else f"dbqcheck: {out!r}")

    def close(self) -> None:
        if self.proc is not None:
            self.proc.stdin.close()
            self.proc.wait()


def _validate(tags: list[str]) -> None:
    """The pairs lean_agree.py judged, gathered as its main gathers them, judged by this gate and by
    dbqcheck on lean_agree's translation. Text only; only this function imports lean_agree and struct_verify.
    Output: .local/tmp/lean_gate_check/{summary,diff}_<tag>.*"""
    sys.path.insert(0, str(ROOT / "proto"))
    import lean_agree as la
    import struct_verify as sv
    out, runs = ROOT / ".local" / "tmp" / "lean_gate_check", ROOT / "proto" / "runs"
    out.mkdir(parents=True, exist_ok=True)
    dev, cutoff, start = runs / "device", (runs / "lean_agree_all_1126" / "pairs.jsonl").stat().st_mtime, lambda p: sv.dedupe_columns(p.read_text())[0]

    def candidates():                        # verify_agree.pairs_candidates, as when they were judged
        for s in sorted(runs.rglob("optimizer_dbq.mlir")):
            yield from ((str(c.relative_to(runs)), start(s), c.read_text()) for c in sorted(s.parent.glob("candidate_*.mlir")) if c.stat().st_mtime <= cutoff)

    def moves(d):                            # verify_agree.pairs_moves
        st = json.loads((d / "starts.json").read_text())
        yield from ((f"{d.name} q{r['q']} #{k} {r['move']}", st[r["q"]], r["ir"]) for k, r in enumerate(map(json.loads, (d / "moves.jsonl").read_text().splitlines())))

    def mutants(d, plans):                   # verify_agree.pairs_mutants: the start plan re-printed by dbq-opt (parse, print)
        st = {}
        for k, r in enumerate(map(json.loads, (d / "mutants.jsonl").read_text().splitlines())):
            if r["q"] not in st:
                p = subprocess.run([str(ROOT / "lingo-db/build/lingodb-release/dbq-opt")], input=start(plans / f"q{r['q']}" / "optimizer_dbq.mlir"), capture_output=True, text=True)
                st[r["q"]] = p.stdout if p.returncode == 0 else ""
            yield from [(f"{d.name} q{r['q']} #{k} {r['kind']}", st[r["q"]], r["ir"])] if st[r["q"]] else []

    def run(d, sd):                          # lean_agree --runs DIR:STARTDIR
        for s in sorted(sd.glob("q*/optimizer_dbq.mlir")):
            yield from ((f"{d.name}/{s.parent.name}/{c.name}", start(s), c.read_text()) for c in sorted((d / s.parent.name).glob("cand_*.mlir")) + sorted((d / s.parent.name).glob("rand_*.mlir")))
    ws = ["tpch10", "jcch10", "job", "secedgar", "tpcds10"]   # the order of lean_agree's arguments then
    sources = {"all_1126": [candidates()] + [moves(runs / f"moves_{m}") for m in ("job", "tpch", "secedgar", "nullkeys", "nullkeys_count")]
               + [mutants(runs / f"mutants_{w}", dev / f"local_{p}") for w, p in (("job", "job"), ("tpch", "tpch10"), ("secedgar", "secedgar"))],
               "runs_1126": [run(dev / f"wide_haiku_{w}_{x}", dev / f"wide_haiku_{w}_{x}") for w in ws for x in ("ws", "pod")] + [run(dev / "wide_haiku_job_idx_e9", dev / "wide_haiku_job_idx_e9")],
               "random_1126": [run(dev / f"random12_{w}_{x}", dev / f"wide_haiku_{w}_{x[:-3] if x.endswith('_v2') else x}") for w in ws for x in ("ws", "pod", "ws_v2")]}
    gate = Gate()
    for tag in tags:
        rows, seen, tot = [], set(), Counter()
        for name, s, c in (p for src in sources[tag] for p in src):
            key = la.h(s + "\0" + c)
            tot["duplicate pairs"] += key in seen
            if key in seen or not sv.parse(c) or seen.add(key):
                continue
            S = la.translate(s)              # every start plan of these sets is inside lean_agree's translation
            try:
                line = json.dumps({"S": S, "C": la.translate(c)})
            except Exception:                # noqa: BLE001  (lean_agree counts such a candidate as a Lean reject)
                line = None
            rows.append({"name": name, "start": s, "cand": c, "line": line})
        (out / f"lean_agree_{tag}.jsonl").write_text("".join(r["line"] + "\n" for r in rows if r["line"]))
        judge = lambda f: subprocess.run([str(DBQCHECK), str(f)], capture_output=True, text=True, check=True).stdout.splitlines()  # noqa: E731
        today, then = judge(out / f"lean_agree_{tag}.jsonl"), judge(runs / f"lean_agree_{tag}" / "pairs.jsonl")
        tot["lean verdict as on 11-26"] = sum(a == b for a, b in zip(today, then)) if len(today) == len(then) else -1
        verdicts, times = iter(today), []
        for r in rows:
            r["lean"] = next(verdicts) if r["line"] else "reject"
            t0 = time.perf_counter()
            ok, r["why"] = gate.check(r["start"], r["cand"])
            times.append(time.perf_counter() - t0)
            r["gate"] = "accept" if ok else "reject"
            tot[f"lean {r['lean']}{'' if r['line'] else ' (lean_agree: not translatable)'}, gate {r['gate']}"] += 1
            tot["gate: " + r["why"].split(":")[0]] += 1
        times.sort()
        tot.update({f"ms p{int(100 * q)}": round(1e3 * times[int(q * (len(times) - 1))], 2) for q in (0.5, 0.9, 0.99, 1.0)})
        tot.update({"pairs": len(rows), "differ": sum(r["gate"] != r["lean"] for r in rows), "ms mean": round(1e3 * sum(times) / len(times), 2)})
        (out / f"diff_{tag}.jsonl").write_text("".join(json.dumps({k: r[k] for k in ("name", "lean", "gate", "why")}) + "\n" for r in rows if r["gate"] != r["lean"]))
        (out / f"summary_{tag}.json").write_text(json.dumps(dict(tot), indent=1))
        print(f"== {tag}\n" + json.dumps(dict(tot), indent=1), flush=True)
    gate.close()


if __name__ == "__main__":
    _validate(sys.argv[1:] or ["all_1126", "runs_1126", "random_1126"])
