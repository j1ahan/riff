#!/usr/bin/env python3
"""Level-1 truth files (true filtered base-table cardinalities) from the first prompt of the schedule loop.

proto/truth_from_rows.py reads the plan with `rows_actual` that the patch loop put into its prompts. The schedule loop
(proto/ir2/loop.py) shows the same counts as text: under "### Scans" every leaf with its table and, when it has
restrictions, "after them N rows"; under every region "this arrangement with the rows MEASURED on it", an indented
tree in which a filter placed directly above a scan is the parent of that scan's line. Per scan this script takes
what truth_from_rows takes: the rows of the topmost of the filters stacked directly on it, else the rows after its
restrictions, else the rows of the table. The count belongs to the data and the predicates, not to the plan.

    python proto/truth_from_view.py --run proto/runs/device/ir2_haiku_tpch10b_e7 --out proto/truth/tpch10b
    python proto/truth_from_view.py --run proto/runs/device/ir2_haiku_tpch10_e7 --compare proto/truth/tpch10

Writes <out>/<q>.json = {"query", "card": {leaf name: rows}, "level": 1, "source"}; the leaf names of the view are
the scopes of the scans' columns, which is how the enumerator's oracle keys a relation. A query whose prompt has no
measured rows (the loop on estimates only) gets no file, and neither does a query with a relation that is read
through an index and so has no count of its own (truth_from_rows leaves those out too). With --compare nothing is written: the counts are set
beside the files of that directory. Text only.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

SCAN = re.compile(r"^- `([^`]+)`: table (\S+), ([\d,]+) rows(.*)$")
AFTER = re.compile(r"after them ([\d,]+) rows")
NODE = re.compile(r"^(\s*)(.*): ([\d,]+) rows\s*$")
UNCOUNTED = re.compile(r"^\s+\S+: read through its index, not scanned\s*$", re.M)
UNCOUNTED_LINE = re.compile(r"^(\s+)(\S+): read through its index, not scanned\s*$")
num = lambda s: int(s.replace(",", ""))  # noqa: E731


def cards(prompt: str, uncounted_ok: bool = False) -> dict[str, int] | None:
    """{leaf: rows after its own predicates}, or None when the prompt shows no measured rows. With uncounted_ok a
    relation read through an index keeps the rows of its scan line (proto/truth_fill_indexed.py then gives it its
    own count); without, such a prompt gives None."""
    if "rows MEASURED on it" not in prompt:
        return None
    plan = prompt.split("## The plan now", 1)[1] if "## The plan now" in prompt else prompt
    plan = plan.split("\n## ", 1)[0]
    if UNCOUNTED.search(plan) and not uncounted_ok:   # a relation read through an index has no count of its own: no file, as truth_from_rows
        return None
    out: dict[str, int] = {}
    for line in plan.splitlines():
        m = SCAN.match(line)
        if m:
            a = AFTER.search(m.group(4))
            out[m.group(1)] = num(a.group(1)) if a else num(m.group(3))
    # the measured trees: a stack of (indent, label, rows, number of children)
    in_tree, stack = False, []
    nodes: list[dict] = []
    for line in plan.splitlines():
        if "rows MEASURED on it" in line:
            in_tree, stack = True, []
            continue
        if not in_tree:
            continue
        m = NODE.match(line)
        u = UNCOUNTED_LINE.match(line) if uncounted_ok else None
        if not (m or u) or not line.startswith(" "):
            in_tree = False
            continue
        ind = len((m or u).group(1))
        while stack and stack[-1]["ind"] >= ind:
            stack.pop()
        if u:                              # a child of its index join, without a count: it stays what its scan line says
            if stack:
                stack[-1]["kids"] += 1
            continue
        node = {"ind": ind, "label": m.group(2).strip(), "rows": num(m.group(3)), "parent": stack[-1] if stack else None, "kids": 0}
        if stack:
            stack[-1]["kids"] += 1
        nodes.append(node)
        stack.append(node)
    for n in nodes:
        if n["label"] in out and n["kids"] == 0:
            top = n
            while top["parent"] is not None and re.fullmatch(r"f\d+", top["parent"]["label"]) and top["parent"]["kids"] == 1:
                top = top["parent"]
            out[n["label"]] = max(1, top["rows"])
    return {k: max(1, v) for k, v in out.items()}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--run", type=Path, required=True)
    ap.add_argument("--out", type=Path, default=None)
    ap.add_argument("--compare", type=Path, default=None, help="truth files to set the counts beside; nothing is written")
    a = ap.parse_args()
    if (a.out is None) == (a.compare is None):
        ap.error("give --out or --compare")
    made = skipped = 0
    same_q = diff_q = same_n = diff_n = only = 0
    worst: list[tuple[float, str]] = []
    for pf in sorted(a.run.glob("q*/prompt_1.md")):
        q = pf.parent.name[1:]
        card = cards(pf.read_text())
        if card is None:
            skipped += 1
            continue
        if a.compare is not None:
            f = a.compare / f"{q}.json"
            if not f.exists():
                only += 1
                continue
            ref = {k: v for k, v in json.loads(f.read_text())["card"].items() if "," not in k}
            bad = [(k, card.get(k), ref.get(k)) for k in sorted(set(card) | set(ref)) if card.get(k) != ref.get(k)]
            same_n += len(set(card) | set(ref)) - len(bad)
            diff_n += len(bad)
            same_q += not bad
            diff_q += bool(bad)
            for k, mine, theirs in bad:
                worst.append((abs((mine or 1) / (theirs or 1) - 1) if mine and theirs else float("inf"), f"q{q} {k}: view {mine}, file {theirs}"))
            continue
        a.out.mkdir(parents=True, exist_ok=True)
        (a.out / f"{q}.json").write_text(json.dumps({"query": q, "card": card, "level": 1, "source": str(pf)}, indent=1))
        made += 1
    if a.compare is not None:
        print(f"{a.run.name} against {a.compare}: {same_q} queries with every relation equal, {diff_q} with a difference "
              f"({same_n} relations equal, {diff_n} differ); {only} queries without a file, {skipped} prompts without measured rows or with an uncounted relation")
        for _, line in sorted(worst, reverse=True)[:12]:
            print("   " + line)
    else:
        print(f"{made} truth files written to {a.out}, {skipped} prompts without measured rows or with an uncounted relation")
    return 0


if __name__ == "__main__":
    sys.exit(main())
