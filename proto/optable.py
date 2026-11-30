"""The operator table of the dbq decision IR: what an operator is to the check and to the schedule layer.

One row per operator kind, with the two properties that decide what may move where: the operator's class and the
columns it hands up. An operator that is not in the table is a fence that hands up everything (the conservative
reading: nothing moves across it), and adding an operator to the IR starts with its row here. What the table does not
hold: how an operator's signature is normalized for comparison, the key lists of joins, and the rule for index joins;
those are still code in struct_verify.py.

  cls     leaf    a scan: no input
          unary   one input, may sit anywhere in its region above the columns it reads (filter, map)
          join    an inner join or a cross product: its two inputs may be re-arranged within the region
          pjoin   a join that preserves its left input (semi, anti, mark, single, outer): movable along its left side
                  like a unary operator; its right operand is fenced
          fence   nothing below it moves above it and nothing above it moves below it; all its operands are fenced
  hands   the columns the operator hands to its consumer, from its own definitions (defs), the columns it references
          (refs) and what its inputs hand up:
          defs | inputs | inputs+defs | left+defs | groupby+defs | left+defs+rightkeys | refs | renamed
  prefix  the stem of the operator's schedule name (f1, semi2, agg1); scans are named by their alias

This module imports nothing of the project, so that struct_verify.py and proto/ir2/plan.py can both read it. An
operator is any object with `kind`, `join_kind`, `operands`, `defs`, `refs`, `text`.
"""
from __future__ import annotations

import re

OPS: dict[str, dict[str, str]] = {
    "scan":            {"cls": "leaf",  "hands": "defs",                  "prefix": ""},
    "filter":          {"cls": "unary", "hands": "inputs",                "prefix": "f"},
    "map":             {"cls": "unary", "hands": "inputs+defs",           "prefix": "m"},
    "crossproduct":    {"cls": "join",  "hands": "inputs",                "prefix": ""},
    "join/inner":      {"cls": "join",  "hands": "inputs+defs",           "prefix": ""},
    "join/semi":       {"cls": "pjoin", "hands": "left+defs",             "prefix": "semi"},
    "join/anti":       {"cls": "pjoin", "hands": "left+defs",             "prefix": "anti"},
    "join/mark":       {"cls": "pjoin", "hands": "left+defs",             "prefix": "mark"},
    "join/single":     {"cls": "pjoin", "hands": "inputs+defs",           "prefix": "single"},
    "join/outer":      {"cls": "pjoin", "hands": "inputs+defs",           "prefix": "outer"},
    "join/full":       {"cls": "fence", "hands": "inputs+defs",           "prefix": "full"},
    "join/collection": {"cls": "fence", "hands": "left+defs",             "prefix": "coll"},
    "aggregate":       {"cls": "fence", "hands": "groupby+defs",          "prefix": "agg"},
    "groupjoin":       {"cls": "fence", "hands": "left+defs+rightkeys",   "prefix": "gj"},
    "sort":            {"cls": "fence", "hands": "inputs",                "prefix": "sort"},
    "topk":            {"cls": "fence", "hands": "inputs",                "prefix": "topk"},
    "limit":           {"cls": "fence", "hands": "inputs",                "prefix": "limit"},
    "tmp":             {"cls": "fence", "hands": "refs",                  "prefix": "tmp"},
    "project":         {"cls": "fence", "hands": "refs",                  "prefix": "proj"},
    "rename":          {"cls": "fence", "hands": "renamed",               "prefix": "ren"},
    "result":          {"cls": "fence", "hands": "inputs+defs",           "prefix": "result"},
}
UNKNOWN = {"cls": "fence", "hands": "inputs+defs", "prefix": "op"}
# Why some rows are what they are:
#   join/semi, anti, mark, collection   the right side is only tested: its columns are not readable above the join
#                                       (mark and collection add a column of their own).
#   join/single, outer, full            `inputs+defs`: LingoDB's plans read the null-supplying side above the join
#                                       both through the join's `mapping` columns and, where no mapping exists, under
#                                       the original names.
#   groupjoin                           the right keys stay readable above it (TPC-H Q3 returns l_orderkey).
#   project, tmp                        exactly the listed columns.
#   rename                              the new names, and not the names it renames. Both results of a `dbq.tmp` carry
#                                       the same column names; the rename above one of them is what tells the two
#                                       streams apart, so the old names must not be readable through it. Found
#                                       on TPC-DS Q64: with the old row (`inputs+defs`) a random tree joined
#                                       the renamed stream with the other one on `hd_demo_sk = hd_demo_sk`, an equality
#                                       the query does not have, the check accepted it, and it returned 0 rows for 29.

_GROUP_BY = re.compile(r"(?:%\d+ = )?dbq\.aggregate %\S+ \[([^\]]*)\]")
_GJ_KEYS = re.compile(r"behavior = \w+ \[([^\]]*)\] = \[([^\]]*)\]")


def key(op) -> str:
    return f"join/{op.join_kind}" if op.kind == "join" else op.kind


def row(op) -> dict[str, str]:
    return OPS.get(key(op), UNKNOWN)


def cls(op) -> str:
    c = row(op)["cls"]
    return "fence" if c == "pjoin" and len(op.operands) != 2 else c


def fenced_operands(op) -> list[int]:
    """Positions of the operands below which nothing may change."""
    c = cls(op)
    return list(range(len(op.operands))) if c == "fence" else [1] if c == "pjoin" else []


def hands_up(op, avs: list[set[str]]) -> set[str]:
    """The columns `op` hands to its consumer, given what its inputs hand up (in operand order)."""
    rule = row(op)["hands"]
    left = avs[0] if avs else set()
    allin = set().union(*avs) if avs else set()
    if rule == "defs":
        return set(op.defs)
    if rule in ("inputs", "inputs+defs"):
        return allin | set(op.defs)
    if rule == "left+defs":
        return left | set(op.defs)
    if rule == "groupby+defs":
        m = _GROUP_BY.match(op.text.strip())
        return ({c.strip() for c in m.group(1).split(",") if c.strip()} if m else set()) | set(op.defs)
    if rule == "left+defs+rightkeys":      # the right keys of a groupjoin stay readable (TPC-H Q3 returns l_orderkey)
        m = _GJ_KEYS.search(op.text.splitlines()[0])
        return left | set(op.defs) | ({c.strip() for c in m.group(2).split(",") if c.strip()} if m else set())
    if rule == "refs":
        return set(op.refs)
    if rule == "renamed":                  # a rename hands up the new names and hides the ones it renames
        return (left - set(op.refs)) | set(op.defs)
    raise ValueError(rule)
