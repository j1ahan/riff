#!/usr/bin/env python3
"""Structural verifier for dbq candidates: an earlier implementation of the rules of the check, on the printed plan.

A candidate plan produced by the LLM may differ from the start plan only in *decisions*
(join strategy / build side / nulls_equal, top-k strategy, aggregate strategy) and in the
*shape of the join tree*. Everything else is semantics and must be preserved. The check is
purely textual over the dbq pretty-printed form, so it runs in milliseconds and before any
compilation or execution; the DuckDB differential test stays as the second gate.

Rules (each produces a human-readable problem string):
  1. operator signatures: the multiset of semantic operator signatures is identical: filter / map / aggregate /
     groupjoin / sort / topk / limit / rename / project / tmp / scan / table / result and
     non-inner joins are compared with their full normalized text (regions with SSA names
     renumbered, decision and estimate attributes stripped); inner joins are compared
     without their key lists.
  2. column equivalence classes: inner-join key equalities generate the same column partition (re-association may
     regroup `a=b, b=c` into `a=c, c=b`), in the whole plan and below every fenced operand (rule 3). `nulls_equal` of
     a join belongs to its keys (NULL = NULL matches or not): an entry that is set must be on an identical join of
     the start plan, and no join may lose the attribute.
  3. child regions ("fences"): filters, maps, cross products and inner joins may change place. Below every operand of an
     aggregate / groupjoin / sort / topk / limit / tmp / rename / project / full join, and below the right operand
     of a semi / anti / mark / single / outer join, the multiset of signatures is unchanged: nothing crosses an
     operator whose result depends on its whole input (a filter above a top-k is not the same query), nothing
     enters or leaves the tested side of a semi join, and the operands of such a join never trade places.
  4. result consumption: every value is consumed (an operator that is still printed but no longer feeds the
     plan counts as deleted) and every operand is defined.
  5. column references: every column an operator references is handed up by its inputs, and the keys of a join
     by the operand of their side. A start plan that does not pass is refused (the rule is never skipped).
  6. unique definitions: no column is defined by two operators of which neither is below the other
     (two branches that meet at a join would both provide it, and which one a reference reads then depends on
     the build side). A start plan that has such a column is refused as well: `dedupe_columns` repairs the
     one case LingoDB's optimizer produces (a base-table scan that also lists a column of another alias of
     the same table, TPC-H Q8).
  Two rules of the host engine follow, under the numbers the code and the Lean model use for them:
  8. `workers` on dbq.result is at least 2 (LingoDB fab813e returns wrong results with one worker).
  9. an index nested-loop join (`strategy = index_nl`) is one of the start plan's (same index, table, key pairs,
     build side and probed scan), or one the plan's own declarations allow: `dbq.table` declares the indexes of a
     table with their key columns (`indexes = {orders.pk = ["o_orderkey"]}`, a catalog fact the lift writes and
     rule 1 keeps), and the join is an inner join whose left operand is a scan of `table` that nothing else reads
     and that has no pushed-down restriction (the engine replaces that scan by lookups in the index and would
     drop the restriction), whose left keys are that scan's columns for exactly the key columns of `index`, and
     whose predicate reads no other column of that scan. Before the declarations existed the rule was the first
     half alone: `index` and `table` are free strings, and an index that does not cover the join keys returns
     other rows or stops the server.

Usage:
    struct_verify.py START.mlir CANDIDATE.mlir      # prints problems, exit 1 if any
    struct_verify.py --runs [DIR ...]               # replay over proto/runs/*/candidate_*.mlir
"""
from __future__ import annotations

import json
import optable
import re
import sys
from collections import Counter
from dataclasses import dataclass, field
from pathlib import Path

ESTIMATE_ATTRS = ("rows", "total_rows", "selectivity", "evaluationCost", "rows_actual",  # rows_actual: phase-C feedback, read-only
                  "pg_method", "pg_access", "pg_index", "pg_indexes", "pg_build")  # pg_*: what PostgreSQL chose for a join or a scan, read-only
DECISION_RES = {
    # index / table only exist for strategy = index_nl, so they go with the decision
    "join": [r"\bstrategy = \w+", r"\bbuild = \w+", r"\bnulls_equal = \[[^\]]*\]",
             r"\bindex = \"[^\"]*\"", r"\btable = \"[^\"]*\"",
             r"\bmethod = \"\w+\""],          # an engine's join algorithm, by its own names (PostgreSQL: DECISION_ENUMS)
    "topk": [r"\bstrategy = \w+"],
    "aggregate": [r"\bstrategy = \w+"],
    # `virtual` marks a scan that is only probed through an index: it follows the join strategy (index_nl vs hash)
    "scan": [r"\bstrategy = \w+", r"\bvirtual\b",
             r"\baccess = \"\w+\"", r"\baccess_index = \"[^\"]*\""],   # how an engine reads the table (PostgreSQL)
    # PostgreSQL: the algorithm and the inner side of the one outer, semi or anti join of a fence (lean_gate.DROP)
    "fence": [r"\bmethod = \"\w+\"", r"\bbuild = \"\w+\""],
    # storage decisions on dbq.table (consumed by the device executor)
    "table": [r"\bstring_predicates = \"\w+\""],
    # number of LingoDB workers for this plan (read by the harness before execution)
    "result": [r"\bworkers = \d+(?: : i\d+)?"],
}
# placement decision, legal on every operator (the device executor runs the marked subtrees), and the decisions
# of the device engine itself: how a device operator is executed (`gpu_exec`: one kernel per operator, or fused into
# the kernel of the next pipeline breaker), how an aggregation accumulates (`agg_strategy`, `block_threads`,
# `sm_blocks`), whether a selective probe goes through a key bitmap (`probe_filter`), where a table's columns live
# (`residency`). All are closed enumerations (DECISION_ENUMS) and none changes a result.
COMMON_DECISION_RES = [r"\bdevice = \"\w+\"", r"\bgpu_exec = \"\w+\"", r"\bagg_strategy = \"\w+\"", r"\bblock_threads = \d+(?: : i\d+)?",
                       r"\bsm_blocks = \d+(?: : i\d+)?", r"\bprobe_filter = \"\w+\"", r"\bresidency = \"\w+\""]
DECISION_ENUMS = {
    "device": {"gpu"},
    "gpu_exec": {"cub", "fused_jit"},
    "agg_strategy": {"hash", "shared_warp", "sort_reduce"},
    "block_threads": {"64", "128", "256", "512"},
    "sm_blocks": {"1", "2", "4", "6", "12", "24"},
    "probe_filter": {"bitmap", "none"},
    "residency": {"vram", "pinned_stream", "host"},
    "string_predicates": {"dictionary", "row"},
    # PostgreSQL's join algorithms and table accesses (its plan advice: HASH_JOIN, MERGE_JOIN_*, NESTED_LOOP_*,
    # SEQ_SCAN, INDEX_SCAN, INDEX_ONLY_SCAN, BITMAP_HEAP_SCAN); an engine side that does not take them refuses them
    "method": {"hash", "merge", "merge_materialize", "nested_loop", "nested_loop_materialize", "nested_loop_memoize"},
    "access": {"seq", "index", "index_only", "bitmap"},
}
_DECISION_VALUE = re.compile(r"\b(" + "|".join(DECISION_ENUMS) + r") = (\"\w*\"|[\w.+-]+)")


_STR = re.compile(r'"[^"]*"')
MIN_WORKERS = 2   # LingoDB fab813e with one worker: missing hash-join matches on 31 of 113 JOB queries,
                  # and a table handed over from the device is read several times (proto/runs/fuzz_v0)
_WORKERS_VALUE = re.compile(r"\bworkers = (\d+)")


def strip_strings(line: str) -> str:
    """The line without the contents of its string literals."""
    return _STR.sub('""', line)


def outside_strings(text: str, fn) -> str:
    """`fn` applied to the parts of `text` that are not inside a string literal. A value name is `%` and digits, and so
    is the inside of a LIKE pattern (`"note LIKE '%2005%'"`): what is quoted is never a value. (The scans
    lifted from DuckDB carry such patterns on their first line; no plan lifted from LingoDB has one there.)"""
    parts = re.split(r'("[^"]*")', text)
    return "".join(p if i % 2 else fn(p) for i, p in enumerate(parts))


def decision_problems(ir: str) -> list[str]:
    """Decisions whose value is outside its closed enumeration."""
    out = []
    for line in ir.splitlines():
        if line.lstrip().startswith("dbq.result"):
            m = _WORKERS_VALUE.search(line)
            if m and int(m.group(1)) < MIN_WORKERS:
                out.append(f"decision workers = {m.group(1)} is below {MIN_WORKERS} (this LingoDB returns wrong results with one worker)")
    for m in _DECISION_VALUE.finditer(ir):
        key, val = m.group(1), m.group(2).strip('"')
        if val not in DECISION_ENUMS[key]:
            out.append(f"decision {key} = {m.group(2)} is not one of {sorted(DECISION_ENUMS[key])}")
    return out
# Operators that may change place: filters, maps, cross products and inner joins commute with each other as long as
# every column they read is produced below them. Every other operator is a fence: what is below a fenced operand is
# fixed (rule 3). All operands of the kinds in FENCES are fenced (`result` is the outermost one), and so is the right
# operand of a semi / anti / mark / single / outer join: such a join keeps (or extends) the rows of its left operand
# and only tests its right one, so it commutes on its left side with the movable operators
# ((A semi C) join B = (A join B) semi C when the semi join reads nothing of B), but nothing enters or leaves its
# right side and its two operands never trade places. Any other join kind (full, collection) is fenced on both sides.
# These classes, and what every operator hands up (_available), are read from the operator table
# proto/optable.py.
FENCES = tuple(k for k, r in optable.OPS.items() if r["cls"] == "fence" and "/" not in k)            # read from the operator table
LEFT_OPEN_JOINS = tuple(k.split("/")[1] for k, r in optable.OPS.items() if r["cls"] == "pjoin")
_VAL = re.compile(r"(?<![\w#])%\d+(?:#\d+)?")
_HEAD = re.compile(r"^(?:(%\d+)(?::(\d+))? = )?dbq\.(\w+)")
_COLDEF = re.compile(r"@\w+::@\w+(?=\(\{type)")
# `\b`: without it the engine backtracks one character into a definition (`@t::@count_0({type`) and reports the
# truncated `@t::@count_` as a reference, which no input produces: every start plan then failed its own
# availability check and rule 5 was skipped for it (found by proto/moves.py)
_COLREF = re.compile(r"@\w+::@\w+\b(?!\(\{type)")
_KEYS = re.compile(r" on \[([^\]]*)\] = \[([^\]]*)\]")
_GJ_KEYS = re.compile(r"(behavior = \w+) \[([^\]]*)\] = \[([^\]]*)\]")   # groupjoin key lists


@dataclass
class Op:
    kind: str
    results: list[str]
    operands: list[str]
    text: str
    sig: str = ""
    sig_nokeys: str = ""
    join_kind: str | None = None
    keys: tuple[list[str], list[str]] | None = None
    defs: set[str] = field(default_factory=set)
    refs: set[str] = field(default_factory=set)

    def short(self) -> str:
        head = self.text.splitlines()[0].strip()
        head = re.sub(r"\s*datasource: \"[^\"]*\"", "", head)
        head = re.sub(r"\{type = [^}]*\}", "", head)
        if self.kind in ("filter", "map", "aggregate", "groupjoin") and self.refs:
            head += "  (refs " + ", ".join(sorted(self.refs)) + ")"
        return head[:220]


def pushdown_span(text: str) -> tuple[int, int, list[str]] | None:
    """(start, end, items) of the `pushdown = [...]` list in text: the quoted entries may contain brackets
    (`"country_code == '[de]'"`), so the list is scanned instead of matched up to the first bracket."""
    k = text.find("pushdown = [")
    if k < 0:
        return None
    i, items, cur, in_str = k + len("pushdown = ["), [], None, False
    while i < len(text):
        ch = text[i]
        if in_str:
            if ch == '"':
                items.append('"' + "".join(cur) + '"'); cur, in_str = None, False
            else:
                cur.append(ch)
        elif ch == '"':
            cur, in_str = [], True
        elif ch == "]":
            return k, i + 1, items
        i += 1
    return None


def _brace_delta(line: str) -> int:
    s = _STR.sub("", line)
    return s.count("{") - s.count("}")


def parse(ir: str) -> list[Op]:
    ops: list[Op] = []
    lines = ir.splitlines()
    i = 0
    while i < len(lines):
        s = lines[i].strip()
        if not s.startswith("%") and not s.startswith("dbq."):
            i += 1
            continue
        if s.startswith("%") and "dbq." not in s:
            i += 1  # not a dbq op (should not happen at top level)
            continue
        depth = _brace_delta(lines[i])
        chunk = [lines[i]]
        i += 1
        while depth > 0 and i < len(lines):
            depth += _brace_delta(lines[i])
            chunk.append(lines[i])
            i += 1
        text = "\n".join(chunk)
        head = chunk[0].strip()
        m = _HEAD.match(head)
        if not m:
            continue
        res_base, nres, kind = m.group(1), m.group(2), m.group(3)
        results = [] if res_base is None else ([res_base] if nres is None else [f"{res_base}#{k}" for k in range(int(nres))])
        head_rhs = head.split(" = ", 1)[1] if res_base else head
        operands = _VAL.findall(strip_strings(head_rhs))
        ops.append(Op(kind=kind, results=results, operands=operands, text=text))
    for op in ops:
        _annotate(op)
    return ops


_R_GETCOL = re.compile(r"^(%\d+) = tuples\.getcol %arg\d+ (@\w+::@\w+) : .+$")
_R_CMP_EQ = re.compile(r"^(%\d+) = db\.compare eq (%\d+) : .+?, (%\d+) : .+$")
_R_AND = re.compile(r"^(%\d+) = db\.and ((?:%\d+, )*%\d+) : .+$")
_R_RETURN = re.compile(r"^tuples\.return (%\d+) : .+$")


def _conjuncts(lines: list[str]) -> tuple[list[tuple[str, str]], bool]:
    """Column equalities `a = b` that the first region of an operator enforces: the returned value is such an
    equality or a conjunction (db.and, nested) that contains it. An equality under an `or` or a `not`, or one that is
    computed and not returned, is not enforced and does not count. -> (equalities, the region is nothing else).
    LingoDB writes an equijoin either as `on` keys (hash, index_nl) or as such a region (nested_loop)."""
    body = []
    for l in lines[1:]:
        l = l.strip()
        if l.startswith("}"):
            break                      # the first region only (a groupjoin has three)
        if l:
            body.append(l)
    cols, eqs, ands, ret, other = {}, {}, {}, None, False
    for l in body:
        if (m := _R_GETCOL.match(l)):
            cols[m.group(1)] = m.group(2)
        elif (m := _R_CMP_EQ.match(l)):
            eqs[m.group(1)] = (m.group(2), m.group(3))
        elif (m := _R_AND.match(l)):
            ands[m.group(1)] = m.group(2).split(", ")
        elif (m := _R_RETURN.match(l)):
            ret = m.group(1)
        elif l != "tuples.return":
            other = True
    out, used, stack, pure = [], set(), [ret] if ret else [], not other and ret is not None
    while stack:
        v = stack.pop()
        if v in ands:
            used.add(v)
            stack += ands[v]
        elif v in eqs and eqs[v][0] in cols and eqs[v][1] in cols:
            used.add(v)
            out.append((cols[eqs[v][0]], cols[eqs[v][1]]))
        else:
            pure = False               # a conjunct that is not a column equality
    pure = pure and bool(out) and used == set(eqs) | set(ands)   # nothing computed and left out of the returned value
    return out, pure


def _strip_equality_region(lines: list[str]) -> list[str]:
    """For an inner join whose region is exactly a conjunction of column equalities: drop the predicate; the
    equalities themselves are checked by the key partition (rule 2)."""
    if not _conjuncts(lines)[1]:
        return lines
    return [lines[0], "tuples.return"] + [l.strip() for l in lines[1:] if l.strip().startswith("}")]


def _normalize(op: Op, strip_eq_region: bool = False) -> str:
    lines = op.text.splitlines()
    if strip_eq_region:
        lines = _strip_equality_region(lines)
    head = lines[0].strip()
    if " = dbq." in head and head.startswith("%"):
        head = head.split(" = ", 1)[1]
    # the order of a composite join key is a decision (LingoDB hashes and compares the keys in list order):
    # compare the key pairs as a set
    head = _KEYS.sub(lambda m: " on [" + ",".join(a for a, _ in sorted(zip(m.group(1).split(","), m.group(2).split(",")))) + "] = ["
                     + ",".join(b for _, b in sorted(zip(m.group(1).split(","), m.group(2).split(",")))) + "]", head)
    head = _GJ_KEYS.sub(lambda m: m.group(1) + " [" + ",".join(a for a, _ in sorted(zip(m.group(2).split(","), m.group(3).split(",")))) + "] = ["
                        + ",".join(b for _, b in sorted(zip(m.group(2).split(","), m.group(3).split(",")))) + "]", head)
    head = outside_strings(head, lambda s: _VAL.sub("_", s))
    body = "\n".join(l.strip() for l in lines[1:])
    text = head + "\n" + body
    # renumber region-local SSA values in order of first appearance
    names: dict[str, str] = {}
    def ren(m):
        v = m.group(0)
        if v == "_":
            return v
        if v not in names:
            names[v] = f"%v{len(names)}"
        return names[v]
    text = outside_strings(text, lambda s: _VAL.sub(ren, s))

    def strip_attributes(text: str) -> str:
        for a in ESTIMATE_ATTRS:
            text = re.sub(rf"\b{a} = (\[[^\]]*\]|[^,{{}}]+)", "", text)  # rows_actual may be an array (multi-result ops)
        # the order of the pushed-down scan restrictions is a decision (their evaluation order inside the scan;
        # LingoDB's own order is non-deterministic from run to run), the set is semantics: compare it as a set
        span = pushdown_span(text)
        if span:
            s, e, items = span
            text = text[:s] + "pushdown = [" + ", ".join(sorted(items)) + "]" + text[e:]
        for pat in DECISION_RES.get(op.kind, []) + COMMON_DECISION_RES:
            text = re.sub(pat, "", text)
        while True:  # stripping several adjacent attributes leaves `{, , }`: clean up until stable
            t = re.sub(r"\{\s*,\s*", "{", text)   # a stripped first attribute must not leave `{ pushdown`
            t = re.sub(r",\s*\}", "}", t)
            t = re.sub(r",\s*,", ",", t)
            t = re.sub(r"attributes\s*\{[ \t]*\}", "", t)
            t = re.sub(r"[ \t]*\{[ \t]*\}[ \t]*$", "", t, flags=re.M)   # an attribute dict holding only decisions (`strategy = heap {device = "gpu"}`)
            if t == text:
                break
            text = t
        return text
    # Decisions and estimates are attributes of the operator: they are on its first line and, after its regions, on
    # its last one. The lines in between are predicates and expressions (semantics): a constant "rows = 5" or
    # "device = \"gpu\"" in a predicate is not an attribute and must not be stripped.
    parts = text.split("\n")
    parts[0] = strip_attributes(parts[0])
    if len(parts) > 1:
        parts[-1] = strip_attributes(parts[-1])
    return re.sub(r"\s+", " ", "\n".join(parts)).strip()


def _annotate(op: Op) -> None:
    op.sig = _normalize(op)
    op.defs = set(_COLDEF.findall(op.text))
    op.refs = set(_COLREF.findall(op.text)) - op.defs
    if op.kind == "join":
        m = re.match(r"(?:%\d+ = )?dbq\.join (\w+)", op.text.strip())
        op.join_kind = m.group(1) if m else None
        k = _KEYS.search(op.text.splitlines()[0])
        if k:
            op.keys = ([c.strip() for c in k.group(1).split(",") if c.strip()],
                       [c.strip() for c in k.group(2).split(",") if c.strip()])
        # An inner join is compared without its key list, and without its predicate when that is a conjunction of column
        # equalities: whether an equality stands in the `on` list or in the region is a decision of the optimizer (a
        # nested-loop join keeps it in the region), and rule 2 compares the equalities themselves. The key list is
        # removed, not replaced by a marker: with a marker a start join that has its equality in the region never
        # matched the keyed join a `tree` directive builds (JOB 8b, TPC-H Q7; the IR verifier had it right).
        op.sig_nokeys = _KEYS.sub("", _normalize(op, strip_eq_region=(op.join_kind == "inner")))
    else:
        op.sig_nokeys = op.sig


def _cmp_sig(op: Op) -> str:
    return op.sig_nokeys if op.kind == "join" and op.join_kind == "inner" else op.sig


def _region_equalities(op: Op) -> list[tuple[str, str]]:
    """Column equalities enforced by the predicate of an inner join or a filter (see _conjuncts). A re-planned tree
    may move an equality between the `on` keys and the region of a nested-loop join."""
    return _conjuncts(op.text.splitlines())[0]


def _partition(ops: list[Op]) -> set[frozenset[str]]:
    """Equivalence classes of columns equated by inner-join keys or by column-equality predicates in
    inner-join / filter regions. A legal re-plan may express an equality differently or drop one that the
    others imply (LingoDB's own optimizer does both), so the classes, not the edges, are compared."""
    parent: dict[str, str] = {}
    def find(x):
        parent.setdefault(x, x)
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x
    for op in ops:
        if op.kind == "join" and op.join_kind == "inner" and op.keys:
            for a, b in zip(*op.keys):
                parent[find(a)] = find(b)
        if (op.kind == "join" and op.join_kind == "inner") or op.kind == "filter":
            for a, b in _region_equalities(op):
                parent[find(a)] = find(b)
    classes: dict[str, set[str]] = {}
    for x in list(parent):
        classes.setdefault(find(x), set()).add(x)
    return {frozenset(c) for c in classes.values() if len(c) > 1}


def _by_result(ops: list[Op]) -> dict[str, Op]:
    return {r: op for op in ops for r in op.results}


def _subtree_sigs(op: Op, defs: dict[str, Op], memo: dict[int, Counter]) -> Counter:
    if id(op) in memo:
        return memo[id(op)]
    c: Counter = Counter()
    for v in op.operands:
        d = defs.get(v)
        if d is not None:
            c[_cmp_sig(d)] += 1
            c += _subtree_sigs(d, defs, memo)
    memo[id(op)] = c
    return c


def _fenced_operands(op: Op) -> list[int]:
    """Positions of the operands below which nothing may change (rule 3), by the operator table."""
    return optable.fenced_operands(op)


def _key_sides(op: Op) -> tuple[list[str], list[str]] | None:
    """(left key columns, right key columns) of a join or a groupjoin, None without keys."""
    if op.kind == "join":
        return op.keys
    if op.kind == "groupjoin":
        m = _GJ_KEYS.search(op.text.splitlines()[0])
        if m:
            return ([c.strip() for c in m.group(2).split(",") if c.strip()], [c.strip() for c in m.group(3).split(",") if c.strip()])
    return None


def _available(op: Op, defs: dict[str, Op], memo: dict[int, set[str]]) -> set[str]:
    """Columns an operator hands to its consumer, by the operator table (proto/optable.py: one row per operator kind
    says its class and what it hands up; the comments on the rows that were found the hard way are there)."""
    if id(op) not in memo:
        memo[id(op)] = optable.hands_up(op, [_available(defs[v], defs, memo) for v in op.operands if v in defs])
    return memo[id(op)]


def _diff_counter(a: Counter, b: Counter) -> tuple[Counter, Counter]:
    return a - b, b - a


def _describe(sig: str, ops: list[Op]) -> str:
    for op in ops:
        if _cmp_sig(op) == sig:
            return op.short()
    return sig[:200]


def _below(ops: list[Op]) -> dict[str, set[str]]:
    """result name -> the result names of every operator below it (transitive inputs)."""
    defs = _by_result(ops)
    memo: dict[str, set[str]] = {}

    def walk(r: str) -> set[str]:
        if r not in memo:
            memo[r] = set()
            acc: set[str] = set()
            for v in (defs[r].operands if r in defs else []):
                acc.add(v)
                acc |= walk(v)
            memo[r] = acc
        return memo[r]
    for o in ops:
        for r in o.results:
            walk(r)
    return memo


def ambiguous_columns(ops: list[Op]) -> dict[str, list[Op]]:
    """Columns defined by two operators of which neither is below the other (rule 6). A redefinition along one path
    (a rename above the scan it renames) is not ambiguous: the upper one shadows the lower one for everything above."""
    who: dict[str, list[Op]] = {}
    for o in ops:
        if o.kind == "table":
            continue
        for c in o.defs:
            who.setdefault(c, []).append(o)
    below = None
    out = {}
    for c, defs in who.items():
        if len(defs) < 2:
            continue
        below = below or _below(ops)
        names = [d.results[0] for d in defs if d.results]
        if any(a != b and a not in below.get(b, ()) and b not in below.get(a, ()) for a in names for b in names):
            out[c] = defs
    return out


def dedupe_columns(ir: str) -> tuple[str, list[str]]:
    """Repair of a start plan for rule 6: a scan that lists a column of another scope (`n_name => @n2::@n_name`
    in the scan of `n1`) next to the scan that owns that scope loses the entry. -> (ir, what was removed).
    LingoDB's own plan is correct only as long as the owning scan is the one LingoDB happens to read last."""
    ops = parse(ir)
    amb = ambiguous_columns(ops)
    log = []
    for col, defs in amb.items():
        scope = col.split("::")[0]
        scans = [d for d in defs if d.kind == "scan"]
        if len(scans) != len(defs):
            continue

        def own(d: Op) -> bool:   # the scan whose other columns are of this scope
            others = [c.split("::")[0] for c in d.defs if c != col]
            return bool(others) and all(x == scope for x in others)
        owners = [d for d in scans if own(d)]
        if len(owners) != 1:
            continue
        for d in scans:
            if d is owners[0]:
                continue
            pat = re.compile(r"\w+ => " + re.escape(col) + r"\(\{type = [^}]*\}\)(, )?")
            new_text, n = pat.subn("", d.text, count=1)
            new_text = new_text.replace(", }", "}")
            if n and new_text != d.text and ir.count(d.text) == 1:
                ir = ir.replace(d.text, new_text)
                log.append(f"{d.results[0]}: removed the stray definition of {col} (owned by {owners[0].results[0]})")
    return ir, log


def _nulls_equal_state(ops: list[Op]) -> tuple[Counter, int]:
    """(joins with a set entry: signature and the flag of each key pair, number of keyed joins without the attribute).
    The flags go with their key pairs: reordering the keys of `on [a,b] = [c,d]` with nulls_equal = [1, 0] and leaving
    the vector as it is would move NULL = NULL from a = c to b = d."""
    set_, absent = Counter(), 0
    for o in ops:
        if o.kind not in ("join", "groupjoin"):
            continue
        m = re.search(r"\bnulls_equal = \[([^\]]*)\]", o.text)
        if m is None:
            absent += 1 if (o.keys and o.keys[0]) or o.kind == "groupjoin" else 0
        elif re.search(r"\b[1-9]\d* : i8|(?<![\w.])[1-9]\d*(?![\w.:])", m.group(1)):
            flags = [x.strip().split(" ")[0] for x in m.group(1).split(",") if x.strip()]
            ks = _key_sides(o)
            pairs = sorted(zip(ks[0], ks[1], flags)) if ks and len(ks[0]) == len(flags) else [("?", "?", f) for f in flags]
            set_[o.sig + " || nulls_equal = " + ", ".join(f"{a} = {b}: {f}" for a, b, f in pairs)] += 1
    return set_, absent


def _is_index_join(o: Op) -> bool:
    return o.kind == "join" and bool(re.search(r"\bstrategy = index_nl\b", o.text))


def _index_join_key(o: Op, defs: dict[str, Op]) -> tuple:
    """An index nested-loop join as (kind, index, table, key pairs, build side, the scans of that table it reads)."""
    idx, tab = re.search(r'\bindex = "([^"]*)"', o.text), re.search(r'\btable = "([^"]*)"', o.text)
    build = re.search(r"\bbuild = (\w+)", o.text)
    pairs = tuple(sorted(zip(*o.keys))) if o.keys else ()
    tname = tab.group(1) if tab else ""
    scans = tuple(sorted((defs[v].sig, bool(re.search(r"\bvirtual\b", defs[v].text.splitlines()[0])), k)
                         for k, v in enumerate(o.operands)
                         if v in defs and defs[v].kind == "scan" and f'table_identifier = "{tname}"' in defs[v].text))
    return (o.join_kind, idx.group(1) if idx else "", tname, pairs, build.group(1) if build else "", scans)


def _index_joins(ops: list[Op]) -> Counter:
    """Every index nested-loop join of a plan (_index_join_key)."""
    defs = _by_result(ops)
    return Counter(_index_join_key(o, defs) for o in ops if _is_index_join(o))


_TABLE_HEAD = re.compile(r"^\s*dbq\.table @(\w+) \{")
_INDEXES = re.compile(r"\bindexes = \{([^{}]*)\}")
_INDEX_ENTRY = re.compile(r'("[^"]*"|[\w$.]+) = \[([^\]]*)\]')
_SCAN_COLUMN = re.compile(r"(\w+) => (@\w+::@\w+)\(\{type")
_BARE_ID = re.compile(r"[A-Za-z_][\w$.]*")


def declared_indexes(ops: list[Op]) -> dict[str, dict[str, list[str]]]:
    """{table: {index: [key columns]}} as the plan's dbq.table operators declare them."""
    out: dict[str, dict[str, list[str]]] = {}
    for o in ops:
        if o.kind != "table":
            continue
        head = o.text.splitlines()[0]
        m, ix = _TABLE_HEAD.match(head), _INDEXES.search(head)
        if m and ix:
            out[m.group(1)] = {k.strip('"'): [c.strip().strip('"') for c in v.split(",") if c.strip()] for k, v in _INDEX_ENTRY.findall(ix.group(1))}
    return out


def declare_indexes(ir: str, catalog: dict[str, dict[str, list[str]]]) -> str:
    """The plan with `indexes = {...}` on every dbq.table the catalog has an index for (ldb.table_indexes), printed as
    the lift prints it. For a plan that was lifted without the catalog; a table that already declares is left alone."""
    out = []
    for line in ir.splitlines():
        m = _TABLE_HEAD.match(line)
        idx = catalog.get(m.group(1)) if m else None
        if idx and not _INDEXES.search(line):
            c = re.search(r"\bcolumns = \{[^{}]*\}", line)
            if c:
                decl = ", ".join(f'{k if _BARE_ID.fullmatch(k) else chr(34) + k + chr(34)} = [' + ", ".join(f'"{x}"' for x in cols) + "]"
                                 for k, cols in sorted(idx.items()) if cols)
                if decl:
                    line = line[: c.end()] + ", indexes = {" + decl + "}" + line[c.end():]
        out.append(line)
    return "\n".join(out) + ("\n" if ir.endswith("\n") else "")


def plan_tables(ir: str) -> list[str]:
    return [m.group(1) for m in (_TABLE_HEAD.match(l) for l in ir.splitlines()) if m]


def index_problem(o: Op, defs: dict[str, Op], uses: Counter, declared: dict[str, dict[str, list[str]]]) -> str:
    """Rule 9, the check: why this index nested-loop join is not one the declared indexes allow ('' if it is)."""
    idx, tab = re.search(r'\bindex = "([^"]*)"', o.text), re.search(r'\btable = "([^"]*)"', o.text)
    index, table = idx.group(1) if idx else "", tab.group(1) if tab else ""
    if o.join_kind != "inner":
        return f"a {o.join_kind} join does not probe an index"
    d = defs.get(o.operands[0]) if o.operands else None
    head = d.text.splitlines()[0] if d is not None else ""
    if d is None or d.kind != "scan" or f'table_identifier = "{table}"' not in head:
        return f"its left operand is not a scan of {table}"
    if re.search(r"\bpushdown = \[", head):
        return f"the probed scan of {table} has a pushed-down restriction, which an index lookup drops"
    if uses[o.operands[0]] != 1:
        return f"the probed scan of {table} has another reader"
    cols = declared.get(table, {}).get(index)
    if not cols:
        return f"dbq.table @{table} declares no index {index}"
    base = {attr: col for col, attr in _SCAN_COLUMN.findall(head)}
    left = o.keys[0] if o.keys else []
    for k in left:
        if k not in base:
            return f"its key {k} is not a column of the probed scan"
    if sorted(base[k] for k in left) != sorted(cols):
        return f"its keys are not exactly the key columns of {index}"
    extra = sorted((o.refs & d.defs) - set(left))
    if extra:
        return f"its predicate reads {extra[0]}, a column of the probed scan that is not an index key"
    return ""


def verify(start_ir: str, cand_ir: str) -> list[str]:
    """Return a list of problems; empty means the candidate is structurally acceptable."""
    S, C = parse(start_ir), parse(cand_ir)
    problems: list[str] = []
    if not C or not any(op.kind == "result" for op in C):
        return ["candidate has no dbq operators / no dbq.result (truncated or not dbq IR?)"]
    problems += decision_problems(cand_ir)

    # rule 1: multiset of semantic signatures
    cs, cc = Counter(_cmp_sig(o) for o in S), Counter(_cmp_sig(o) for o in C)
    missing, extra = _diff_counter(cs, cc)
    for sig, n in missing.items():
        problems.append(f"missing or altered semantic operator (x{n}): {_describe(sig, S)}")
    for sig, n in extra.items():
        problems.append(f"operator not in the start plan (x{n}): {_describe(sig, C)}")

    # rule 2: inner-join key partition and key-less inner join count
    ps, pc = _partition(S), _partition(C)
    if ps != pc:
        problems.append("inner-join key equalities changed: start classes " +
                        "; ".join(sorted(",".join(sorted(c)) for c in ps - pc)) +
                        " | candidate classes " + "; ".join(sorted(",".join(sorted(c)) for c in pc - ps)))
    # (an inner join's equalities may move between `on` keys and a nested-loop region predicate, so the
    # number of key-less inner joins is not compared; the partition above covers the equalities)

    # rule 4: every value used, every operand defined
    defs_c = _by_result(C)
    uses = Counter(v for o in C for v in o.operands)
    for o in C:
        for r in o.results:
            if uses[r] == 0:
                problems.append(f"operator result {r} is never used (operator effectively deleted): {o.short()}")
        for v in o.operands:
            if v not in defs_c:
                problems.append(f"operand {v} of `{o.short()}` is not defined")
    if problems:
        return problems  # the remaining rules assume a well-formed, op-complete candidate

    # rule 3: child regions (fences). For every fenced operand (_fenced_operands): the operators below it (multiset of signatures) and
    # the key equalities they establish (rule 2, evaluated below that operand) are those of the start plan. Nothing
    # crosses a fence and two operands of a non-inner join never trade places.
    defs_s = _by_result(S)

    def fence_state(ops: list[Op], defs: dict[str, Op]) -> dict[str, list[tuple]]:
        memo: dict[int, Counter] = {}
        below_ops: dict[str, list[Op]] = {}

        def below(v: str) -> list[Op]:
            if v not in below_ops:
                d = defs.get(v)
                acc, seen = [], set()
                for x in ([d] + [y for w in d.operands for y in below(w)] if d is not None else []):
                    if id(x) not in seen:
                        seen.add(id(x)); acc.append(x)
                below_ops[v] = acc
            return below_ops[v]
        out: dict[str, list[tuple]] = {}
        for o in ops:
            fenced = _fenced_operands(o)
            if not fenced:
                continue
            sides = []
            for v in (o.operands[k] for k in fenced):
                d = defs.get(v)
                cnt = Counter()
                if d is not None:
                    cnt[_cmp_sig(d)] += 1
                    cnt += _subtree_sigs(d, defs, memo)
                part = tuple(sorted(",".join(sorted(c)) for c in _partition(below(v))))
                sides.append((tuple(sorted(cnt.items())), part))
            out.setdefault(o.sig, []).append(tuple(sides))
        return out
    fence_s, fence_c = fence_state(S, defs_s), fence_state(C, defs_c)
    for sig, subs in fence_s.items():
        subc = fence_c.get(sig, [])
        if sorted(subs) != sorted(subc):
            op = next(o for o in S if o.sig == sig)
            det = []
            for k in range(max(len(subs[0]), len(subc[0]) if subc else 0)):
                a = sum((Counter(dict(x[k][0])) for x in subs if k < len(x)), Counter())
                b = sum((Counter(dict(x[k][0])) for x in subc if k < len(x)), Counter())
                out_, in_ = a - b, b - a
                side = f"operand {_fenced_operands(op)[k] + 1}: " if len(op.operands) > 1 else ""
                if out_:
                    det.append(side + "no longer below it: " + "; ".join(_describe(s_, S) for s_ in out_))
                if in_:
                    det.append(side + "newly below it: " + "; ".join(_describe(s_, C) for s_ in in_))
            if not det:
                det.append("the key equalities established below it changed")
            problems.append(f"operators moved across `{op.short()}` ({' | '.join(det)})")

    # rule 5: column availability. Every column an operator reads is handed up by its inputs, and the keys of a join
    # by the operand of their side (a join whose operands traded places reads its left keys from the right input).
    def avail_problems(ops: list[Op], defs: dict[str, Op]) -> list[str]:
        memo: dict[int, set[str]] = {}
        out = []
        for o in ops:
            if o.kind in ("table", "scan"):
                continue
            av = [_available(defs[v], defs, memo) for v in o.operands if v in defs]
            miss = o.refs - set().union(*av)
            if miss:
                out.append(f"`{o.short()}` references columns not produced by its inputs: {', '.join(sorted(miss))}")
            ks = _key_sides(o)
            if ks and len(av) == 2:
                for name, cols, have in (("left", ks[0], av[0]), ("right", ks[1], av[1])):
                    bad = [c for c in cols if c not in have]
                    if bad:
                        out.append(f"`{o.short()}`: {name} key {', '.join(bad)} is not produced by the {name} operand")
            # a column handed up by both operands names two streams (the two results of a `dbq.tmp` without a rename
            # between them): what reads it, here or above, is ambiguous
            if len(av) == 2 and o.kind in ("join", "groupjoin", "crossproduct"):
                both = av[0] & av[1]
                if both:
                    out.append(f"`{o.short()}`: both operands produce {', '.join(sorted(both)[:4])}")
        return out
    start_av = avail_problems(S, defs_s)
    for p_ in start_av:   # fail closed: a start plan the model cannot follow is not a plan to edit
        problems.append("the start plan does not pass the availability check (verifier model, not the candidate): " + p_)
    if not start_av:
        problems += avail_problems(C, defs_c)

    # rule 6: one definition per column
    for col, ds in ambiguous_columns(S).items():
        problems.append(f"the start plan defines {col} in two branches ({', '.join(d.results[0] for d in ds)}): no decision on it is safe; "
                        "repair it with struct_verify.dedupe_columns")
    for col, ds in ambiguous_columns(C).items():
        problems.append(f"column {col} is defined in two branches ({', '.join(d.results[0] for d in ds)})")

    # rule 2, the NULL-equality flags: nulls_equal is semantics
    (set_s, absent_s), (set_c, absent_c) = _nulls_equal_state(S), _nulls_equal_state(C)
    if set_s != set_c:
        problems.append("nulls_equal changed (NULL = NULL semantics of a join are not a decision): "
                        + "; ".join(k.split(" || ")[1] for k in list((set_c - set_s).keys()) + list((set_s - set_c).keys())))
    if absent_c > absent_s:
        problems.append("a join lost its nulls_equal attribute (keep it as the start plan has it)")

    # rule 9: an index nested-loop join is one of the start plan's, or one the declared indexes allow. (`virtual` on a
    # scan is not checked beyond that: the lowering does not read it, only the row counters skip such a scan, so it
    # cannot change a result.)
    start_ij, seen, declared = _index_joins(S), Counter(), declared_indexes(C)
    for o in C:
        if not _is_index_join(o):
            continue
        key = _index_join_key(o, defs_c)
        seen[key] += 1
        if seen[key] <= start_ij[key]:
            continue   # kept from the start plan
        why = index_problem(o, defs_c, uses, declared)
        if why:
            kind, idx, tab, pairs, build, scans = key
            problems.append(f'index nested-loop join over "{idx}" on ' + ", ".join(f"{a} = {b}" for a, b in pairs)
                            + f" (build = {build}) is neither a join of the start plan nor allowed by the declared indexes: {why}")
    return problems


def replay(dirs: list[Path], reprint=None) -> int:
    """Replay the verifier over recorded runs and cross-check with the recorded statuses.
    `reprint(ir) -> ir` (e.g. a dbq-opt round trip) canonicalizes candidate text first; a candidate it
    cannot parse is reported as `parse_error`."""
    rows = []
    for d in sorted(dirs):
        start = d / "optimizer_dbq.mlir"
        logf = d / "log.json"
        if not start.exists() or not logf.exists():
            continue
        log = json.loads(logf.read_text())
        status = {a["round"]: a["status"] for a in log.get("attempts", [])}
        self_p = verify(start.read_text(), start.read_text())
        if self_p:
            rows.append((d.name, 0, "self", "REJECT", self_p[0]))
        for cand in sorted(d.glob("candidate_*.mlir")):
            r = int(cand.stem.split("_")[1])
            text = cand.read_text()
            if reprint is not None:
                try:
                    text = reprint(text)
                except Exception as e:  # noqa: BLE001
                    rows.append((d.name, r, status.get(r, "?"), "parse_error", str(e)[:150]))
                    continue
            if text.strip() == start.read_text().strip():
                rows.append((d.name, r, status.get(r, "?"), "same", "identical after re-printing"))
                continue
            p = verify(start.read_text(), text)
            rows.append((d.name, r, status.get(r, "?"), "reject" if p else "pass", p[0] if p else ""))
    agree = Counter()
    for name, r, st, verdict, why in rows:
        flag = ""
        if st == "wrong_result" and verdict == "pass":
            flag = "  <-- wrong result not caught"
        elif st == "ok" and verdict == "reject":
            flag = "  <-- correct candidate rejected"
        agree[(st, verdict)] += 1
        print(f"{name:34s} r{r} {st:22s} {verdict:7s} {why[:150]}{flag}")
    print("\n(status, verdict) counts:")
    for k, v in sorted(agree.items()):
        print(f"  {k[0]:22s} {k[1]:7s} {v}")
    return 0


def main(argv: list[str]) -> int:
    if argv and argv[0] == "--runs":
        reprint = None
        if "--reprint" in argv:  # --reprint <dbq-opt>: canonicalize candidates through a parse/print round trip
            i = argv.index("--reprint")
            opt = argv[i + 1]
            argv = argv[:i] + argv[i + 2:]
            import subprocess
            def reprint(ir: str) -> str:
                p = subprocess.run([opt], input=ir, capture_output=True, text=True)
                if p.returncode != 0:
                    raise RuntimeError(p.stderr.strip().splitlines()[-1] if p.stderr.strip() else "parse error")
                return p.stdout
        dirs = [Path(a) for a in argv[1:]] or [p for p in (Path(__file__).resolve().parent / "runs").iterdir() if p.is_dir()]
        return replay(dirs, reprint)
    if len(argv) != 2:
        print(__doc__)
        return 2
    problems = verify(Path(argv[0]).read_text(), Path(argv[1]).read_text())
    if problems:
        print("\n".join(problems))
        return 1
    print("OK: candidate differs from the start plan only in decisions / join-tree shape")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
