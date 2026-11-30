#!/usr/bin/env python3
"""dbq v2, default policies: the value a decision takes when nobody chose it.

A decision of the schedule has a rule that needs no model and no search, only numbers about the data:

  order of a scan's restrictions   rank ordering of independent predicates: ascending (selectivity - 1) / cost, with
                                   the selectivity of each restriction counted in the data and the cost of a comparison
                                   per kind as measured in this engine (proto/rank_order.py writes both, rank.json)
  build side of a hash join        the input with fewer rows, by the rows measured on the plan (view.rows_of)

A policy returns schedule lines. They go through schedule.apply and the check like anyone's lines, and a tuner starts
from the plan they give: what it finds beyond them is what tuning adds to rules.

    python proto/ir2/policy.py PLAN.mlir ANNOTATED.mlir [RANK.json]      # print the lines
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import struct_verify as sv  # noqa: E402
from plan import Plan, cls  # noqa: E402
from schedule import canonical_order, show  # noqa: E402
from view import rows_of  # noqa: E402


def load_stats(path: Path) -> dict[tuple[str, str], tuple[float, float]]:
    """(table, restriction) -> (selectivity, cost in ns per row), from the rank.json of proto/rank_order.py."""
    out = {}
    for q in json.loads(path.read_text())["queries"]:
        for s in q["scans"]:
            for r in s.get("restrictions", []):
                out[(s["table"], r["text"])] = (r["selectivity"], r["cost"])
    return out


def _table(op: sv.Op) -> str:
    m = re.search(r'table_identifier = "([^"]+)"', op.text)
    return m.group(1) if m else "?"


def rank_orders(plan: Plan, stats: dict) -> list[str]:
    """`order` lines for the scans whose restrictions are not in rank order (a scan with a restriction that has no
    statistics keeps its order)."""
    out = []
    for o in plan.ops:
        items = plan.restrictions(o) if o.kind == "scan" else []
        if len(items) < 2:
            continue
        info = [stats.get((_table(o), it.strip().strip('"'))) for it in items]
        if any(x is None for x in info):
            continue
        order = sorted(range(len(items)), key=lambda i: ((info[i][0] - 1) / info[i][1], i))   # ties keep their place
        ranked = [items[i] for i in order]
        if ranked != items:
            out.append(f"order {plan.name[id(o)]} [{' '.join(map(str, canonical_order(ranked)))}]")
    return out


def build_sides(plan: Plan, rows: dict[int, float]) -> list[str]:
    """`tree` lines (inner joins) and `set NAME build` lines (semi and anti joins) that put the hash table of every hash
    join on its smaller measured input. Joins with an input that was not counted keep their side."""
    out = []
    count = lambda t: rows.get(id(t.op)) if t.op is not None else None  # noqa: E731
    for reg in plan.regions:
        if reg.tree.kind == "leaf":
            continue
        undo = []
        for j in reg.tree.joins():
            if j.op is None or j.op.kind != "join" or not j.on or j.dec.get("strategy", "hash") != "hash":
                continue
            a, b = count(j.kids[0]), count(j.kids[1])
            if a is None or b is None or a == b:
                continue
            want = "left" if a < b else "right"
            if j.dec.get("build", "left") != want:
                undo.append((j, j.dec.get("build")))
                j.dec["build"] = want
        if undo:
            out.append("tree " + show(reg.tree))
        for j, old in undo:   # the plan object is the caller's: leave it as it was
            if old is None:
                j.dec.pop("build", None)
            else:
                j.dec["build"] = old
        for u in reg.tree.unaries():
            op = u.op
            if cls(op) != "pjoin" or op.join_kind not in ("semi", "anti") or not op.keys:
                continue
            dec = dict(re.findall(r"\b(strategy|build) = (\w+)", op.text.splitlines()[-1]))
            if dec.get("strategy", "hash") != "hash":
                continue
            a, b = count(u.kids[0]), rows.get(id(plan.by[op.operands[1]]))
            if a is None or b is None or a == b:
                continue
            want = "left" if a < b else "right"
            if dec.get("build", "left") != want:
                out.append(f"set {u.name} build = {want}")
    return out


def candidates(plan: Plan, rows: dict[int, float], stats: dict | None) -> list[tuple[str, str]]:
    """(name, schedule text) of the policy candidates for a plan: each policy alone, and all of them together."""
    o = rank_orders(plan, stats) if stats else []
    b = build_sides(plan, rows) if rows else []
    out = [("restriction order by rank", o), ("build side by measured rows", b)]
    if o and b:
        out.append(("both policies", o + b))
    return [(name, "\n".join(lines) + "\n") for name, lines in out if lines]


def main(argv: list[str]) -> int:
    if len(argv) < 3:
        print(__doc__)
        return 2
    p = Plan(sv.dedupe_columns(Path(argv[1]).read_text())[0])
    rows = rows_of(p, Path(argv[2]).read_text())
    stats = load_stats(Path(argv[3])) if len(argv) > 3 else None
    for name, text in candidates(p, rows, stats):
        print(f"# {name}\n{text}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
