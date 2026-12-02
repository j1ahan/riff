#!/usr/bin/env python3
"""dbq v2, the plan side: one table of operator properties, regions, and names that do not depend on the arrangement.

The first version of the IR put decisions on the operators of one printed plan and addressed them by SSA names. This
version reads a plan as semantics plus a schedule (proto/ir2/schedule.py); this file is the semantics side.

  operator table   For every operator kind: its class and what it hands up to its consumer. The checker, the schedule
  (OPS)            and the model of proofs/DbqCheck/Soundness.lean all read a plan through these two properties:
                     leaf    a scan
                     unary   a filter or a map: one input, moves freely inside its region
                     join    an inner join or a cross product: two inputs, moves freely
                     pjoin   a semi, anti, mark, single or left outer join: moves along its first operand (the
                             preserved side); its second operand (the tested side) is fenced
                     fence   everything else: every operand is fenced, nothing crosses it
                   `selftest.py` checks that this table gives exactly what struct_verify computes in code
                   (`_available`, `_fenced_operands`) on every operator of the recorded plans.

  region           A maximal set of movable operators, with its leaves: scans, and fences as seen from above. Below a
                   fence, and below the tested side of a pjoin, another region starts. A schedule arranges one region
                   at a time and nothing else.

  names            Every operator a schedule can mention has a name that is the same in every arrangement of the same
                   query: a scan is named by the scope of its columns (its SQL alias); a filter, a map and a pjoin by
                   kind and rank of their signature among the operators of that kind (f1, f2, m1, semi1); a fence by
                   kind and rank of its signature and of the scans below it (agg1, sort1, ren2; the outputs of a shared
                   intermediate are tmp1#0, tmp1#1). Inner joins have no name: a join is the pair of things it joins.
"""
from __future__ import annotations

import re
import sys
from collections import Counter
from dataclasses import dataclass, field
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import patch as pt  # noqa: E402
import struct_verify as sv  # noqa: E402

# ---------------------------------------------------------------------------------------------------------------
# The operator table lives in proto/optable.py: the verifier reads the same rows.
from optable import OPS, UNKNOWN, cls, fenced_operands, hands_up, key, row  # noqa: E402,F401


def short(col: str) -> str:
    """`@ci::@movie_id` -> `ci.movie_id`"""
    return col.replace("@", "").replace("::", ".")


def long(col: str) -> str:
    """`ci.movie_id` -> `@ci::@movie_id`"""
    if col.startswith("@"):
        return col
    scope, _, name = col.partition(".")
    return f"@{scope}::@{name}"


_JOIN_DECISIONS = ("strategy", "build", "index", "table", "method")   # method: an engine's own join algorithm (PostgreSQL)
_SCAN_DECISIONS = ("access", "access_index")                         # how an engine reads a table (PostgreSQL)
_COMMON_DECISIONS = ("device", "gpu_exec", "agg_strategy", "block_threads", "sm_blocks", "probe_filter", "residency")


def attr_lines(op: sv.Op) -> str:
    """The lines of an operator that carry attributes: the first one and, after its regions, the last one."""
    lines = op.text.splitlines()
    return lines[0] + ("\n" + lines[-1] if len(lines) > 1 else "")


def decisions(op: sv.Op, keys=_JOIN_DECISIONS + _COMMON_DECISIONS) -> dict[str, str]:
    out, text = {}, attr_lines(op)
    for k in keys:
        m = re.search(rf"\b{k} = (\"[^\"]*\"|[\w.+-]+)", text)
        if m:
            out[k] = m.group(1)
    return out


@dataclass
class T:
    """A node of a region's arrangement."""
    kind: str                                   # leaf | un | join
    name: str = ""                              # leaf, un
    op: sv.Op | None = None                     # the operator of the plan this node was read from (None: a new join)
    value: str = ""                             # leaf: the SSA value it is read through (`%12#1` for a tmp output)
    kids: list["T"] = field(default_factory=list)
    dec: dict[str, str] = field(default_factory=dict)   # join: its decisions
    on: list[tuple[str, str]] | None = None     # join: its key pairs (left column, right column); None = to be derived

    def leaves(self) -> list["T"]:
        return [self] if self.kind == "leaf" else [x for k in self.kids for x in k.leaves()]

    def unaries(self) -> list["T"]:
        return ([self] if self.kind == "un" else []) + [x for k in self.kids for x in k.unaries()]

    def joins(self) -> list["T"]:
        return [x for k in self.kids for x in k.joins()] + ([self] if self.kind == "join" else [])


@dataclass
class Region:
    consumer: sv.Op        # the fence, or the pjoin, that reads this region
    slot: int              # through which operand
    tree: T

    def leaf_names(self) -> frozenset[str]:
        return frozenset(x.name for x in self.tree.leaves())


class Plan:
    def __init__(self, ir: str):
        self.ir = ir
        self.segs = pt._segments(ir)
        self.ops = [s.op for s in self.segs if s.op is not None and s.op.kind != "table"]
        self.seg_of = {id(s.op): s for s in self.segs if s.op is not None}
        self.by = {r: o for o in self.ops for r in o.results}
        roots = [o for o in self.ops if o.kind == "result"]
        if len(roots) != 1:
            raise ValueError(f"{len(roots)} dbq.result operators")
        self.root = roots[0]
        for o in self.ops:
            if any(v not in self.by for v in o.operands):
                raise ValueError(f"an operand of {o.short()[:60]} is not defined")
        self._av: dict[int, set[str]] = {}
        self._scans: dict[int, frozenset[str]] = {}
        self.name: dict[int, str] = {}
        self._names()
        self.named = {n: o for o in self.ops for n in [self.name.get(id(o))] if n}
        self.regions: list[Region] = []
        self._regions()

    # -- what an operator hands up, by the table
    def avail(self, op: sv.Op) -> set[str]:
        if id(op) not in self._av:
            self._av[id(op)] = hands_up(op, [self.avail(self.by[v]) for v in op.operands])
        return self._av[id(op)]

    def scans_below(self, op: sv.Op) -> frozenset[str]:
        if id(op) not in self._scans:
            self._scans[id(op)] = (frozenset([self.name[id(op)]]) if op.kind == "scan" else
                                   frozenset().union(*[self.scans_below(self.by[v]) for v in op.operands]) if op.operands else frozenset())
        return self._scans[id(op)]

    # -- names
    def _names(self) -> None:
        used: Counter = Counter()
        for o in self.ops:
            if o.kind == "scan":
                scopes = {c.split("::")[0].lstrip("@") for c in o.defs}
                m = re.search(r'table_identifier = "([^"]+)"', o.text)
                base = scopes.pop() if len(scopes) == 1 else (m.group(1) if m else "scan")
                used[base] += 1
                self.name[id(o)] = base if used[base] == 1 else f"{base}~{used[base]}"
        groups: dict[str, list[tuple[tuple, int, sv.Op]]] = {}
        for i, o in enumerate(self.ops):
            c = cls(o)
            if c in ("leaf", "join"):
                continue
            sig = sv._cmp_sig(o)
            if c == "unary":
                k = (sig,)
            elif c == "pjoin":   # the tested side cannot change, so its scans are part of what the operator is
                k = (sig, tuple(sorted(self.scans_below(self.by[o.operands[1]]))))
            else:
                k = (sig, tuple(sorted(self.scans_below(o))))
            groups.setdefault(row(o)["prefix"], []).append((k, i, o))
        for prefix, items in groups.items():
            for n, (_, _, o) in enumerate(sorted(items, key=lambda x: (x[0], x[1])), 1):
                self.name[id(o)] = f"{prefix}{n}"

    # -- regions
    def shape(self, v: str) -> T:
        op = self.by[v]
        c = cls(op)
        if c == "leaf":
            return T("leaf", self.name[id(op)], op, v)
        if c == "fence":
            return T("leaf", self.name[id(op)] + (v[v.index("#"):] if "#" in v else ""), op, v)
        if c in ("unary", "pjoin"):
            return T("un", self.name[id(op)], op, v, [self.shape(op.operands[0])])
        eqs, pure = sv._conjuncts(op.text.splitlines()) if op.kind == "join" else ([], False)
        # the key pairs of the join: its `on` lists, or the column equalities of a predicate that is nothing else (a
        # nested-loop join keeps its equality there, written in either direction: here the left input's column first)
        av_l = self.avail(self.by[op.operands[0]])
        return T("join", "", op, v, [self.shape(op.operands[0]), self.shape(op.operands[1])], decisions(op),
                 list(zip(*op.keys)) if op.keys else ([(a, b) if a in av_l else (b, a) for a, b in eqs] if pure else []))

    def _regions(self) -> None:
        seen: set[int] = set()

        def region(consumer: sv.Op, slot: int, v: str) -> None:
            reg = Region(consumer, slot, self.shape(v))
            self.regions.append(reg)
            for leaf in reg.tree.leaves():
                if cls(leaf.op) == "fence":
                    fence(leaf.op)
            for u in reg.tree.unaries():
                if cls(u.op) == "pjoin":
                    region(u.op, 1, u.op.operands[1])

        def fence(op: sv.Op) -> None:
            if id(op) in seen:
                return
            seen.add(id(op))
            for k, v in enumerate(op.operands):
                region(op, k, v)

        fence(self.root)

    def region_of(self, leaf_names) -> Region | None:
        want = frozenset(leaf_names)
        for r in self.regions:
            if r.leaf_names() == want:
                return r
        return None

    # -- the content of a region that a schedule cannot change: key equalities and join predicates
    def region_keys(self, reg: Region) -> list[tuple[str, str, bool]]:
        """(column, column, NULLs are equal) for every key equality of the region's inner joins: `on` pairs with their
        flags, and the column equalities of a join predicate that is nothing else."""
        out = []
        for j in reg.tree.joins():
            op = j.op
            if op.kind != "join":
                continue
            if op.keys:
                m = re.search(r"\bnulls_equal = \[([^\]]*)\]", op.text)
                flags = [bool(re.match(r"\s*[1-9]", x)) for x in m.group(1).split(",")] if m else []
                flags = flags if len(flags) == len(op.keys[0]) else [False] * len(op.keys[0])
                out += [(a, b, f) for (a, b), f in zip(zip(*op.keys), flags)]
            eqs, pure = sv._conjuncts(op.text.splitlines())
            if pure:
                out += [(a, b, False) for a, b in eqs]
        return out

    def region_join_preds(self, reg: Region) -> list[tuple[list[str], set[str]]]:
        """Join predicates that are more than key equalities: (the lines of the region, the columns they read)."""
        out = []
        for j in reg.tree.joins():
            op = j.op
            if op.kind != "join":
                continue
            lines = op.text.splitlines()
            body = [ln.strip() for ln in lines[1:-1]]
            if body == ["tuples.return"] or sv._conjuncts(lines)[1]:
                continue
            out.append((lines[1:-1], set(sv._COLREF.findall("\n".join(lines[1:-1])))))
        return out

    def restrictions(self, scan: sv.Op) -> list[str]:
        sp = sv.pushdown_span(scan.text)
        return list(sp[2]) if sp else []
