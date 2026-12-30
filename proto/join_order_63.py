#!/usr/bin/env python3
"""Section 6.3: for how many queries the tuner's plan changes the join order of PostgreSQL's reference plan.

    .venv/bin/python -B proto/join_order_63.py [--write]

Default: a dry run that prints the values and the block. --write replaces (or appends) the block "section 6.3 join order"
of paper/vldb/gen/numbers.tex.

Reads, per query of the sessions of Section 6.3 (proto/oracle_63.py `load`), two files of Sonnet's ten-round run
(proto/runs/device/ir2_sonnet_<W>_pgm_r10_cf1; TPC-DS Q14b, Q90 from ..._qfix_r10_cf3 and Q64 from ..._q64_r10_cf3):
  optimizer_dbq.mlir   PostgreSQL's reference plan in the IR; its schedule is printed by proto/ir2/schedule.py
  schedule.txt         the plan selected after ten rounds, as a complete schedule
The join order of a plan is the set of table sets that its joins produce, over all `tree` statements of the schedule
(the reorderable joins of every region; which input is left or right does not count). A query "changes the join order"
when this set differs between the two plans.
A query whose selected plan the acceptance test after tuning did not keep (proto/oracle_63.py, BACK) has the reference
plan as its final plan and counts as unchanged.

Macros:
  NOrSnOrderJobPct   queries of JOB and JOB-Complex whose selected plan changes the join order, percent
  NOrSnOrderTpcPct   the same for TPC-H and TPC-DS
  NOrJobJoins, NOrJobcJoins, NOrTpchJoins, NOrTpcdsJoins   reorderable joins per query in the reference plans (one decimal)
"""
from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "proto"))
sys.path.insert(0, str(ROOT / "proto" / "ir2"))
import oracle_63  # noqa: E402
import schedule as S  # noqa: E402
from paper_paths import NUMS  # noqa: E402
from plan import Plan  # noqa: E402

D = ROOT / "proto" / "runs" / "device"
BEGIN, END = "% >>> section 6.3 join order (proto/join_order_63.py)", "% <<< section 6.3 join order"


def core(t):
    while t.kind == "un" and t.kids:
        t = t.kids[0]
    return t


def table_sets(t) -> tuple[frozenset, set]:
    t = core(t)
    if t.kind == "leaf":
        return frozenset([t.name]), set()
    here, acc = frozenset(), set()
    for k in t.kids:
        ls, sub = table_sets(k)
        here, acc = here | ls, acc | sub
    if t.kind == "join":
        acc.add(here)
    return here, acc


def join_order(schedule_text: str) -> frozenset:
    out: set = set()
    for line in schedule_text.splitlines():
        if line.startswith("tree "):
            out |= table_sets(S.parse_tree(line[5:].strip()))[1]
    return frozenset(out)


def per_workload(model: str = "sonnet") -> dict[str, tuple[int, int, int]]:
    """{workload: (queries, queries whose selected plan changes the join order, joins of the reference plans)}"""
    res = {}
    for w, _, _ in oracle_63.WL:
        n = changed = joins = 0
        qs = oracle_63.load(w)["q"]
        back = set(oracle_63.BACK.get(w, {}).get(f"{model}10_r10", []))
        for q in qs:
            d = next((x for x in (D / f"ir2_{model}_{w}_pgm_{t}" / f"q{q}" for t in ("qfix_r10_cf3", "q64_r10_cf3", "r10_cf1"))
                      if (x / "schedule.txt").is_file()), None)
            if d is None:
                raise SystemExit(f"{w} q{q}: no schedule.txt of the ten-round run")
            ref = join_order(S.schedule_of(Plan((d / "optimizer_dbq.mlir").read_text()), complete=True))
            fin = join_order((d / "schedule.txt").read_text())
            n, changed, joins = n + 1, changed + (fin != ref and q not in back), joins + len(ref)
        res[w] = (n, changed, joins)
    return res


def main() -> int:
    write = sys.argv[1:] == ["--write"]
    assert write or not sys.argv[1:]
    r = per_workload()
    for w, (n, c, j) in r.items():
        print(f"{w:9s} queries {n:3d}  join order changed {c:3d} ({100 * c / n:.0f}%)  joins per query {j / n:.1f}")
    pct = lambda ws: f"{100 * sum(r[w][1] for w in ws) / sum(r[w][0] for w in ws):.0f}"   # noqa: E731
    m = {"NOrSnOrderJobPct": pct(("job", "jobc")), "NOrSnOrderTpcPct": pct(("tpch10", "tpcds10"))}
    for w, k in (("job", "Job"), ("jobc", "Jobc"), ("tpch10", "Tpch"), ("tpcds10", "Tpcds")):
        m[f"NOr{k}Joins"] = f"{r[w][2] / r[w][0]:.1f}"
    block = "\n".join([BEGIN] + [f"\\newcommand{{\\{k}}}{{{v}\\xspace}}" for k, v in m.items()] + [END])
    print(block)
    if write:
        t = NUMS.read_text()
        if BEGIN in t:
            a, b = t.index(BEGIN), t.index(END) + len(END)
            t = t[:a] + block + t[b:]
        else:
            t = t.rstrip("\n") + "\n" + block + "\n"
        NUMS.write_text(t)
        print("written", NUMS)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
