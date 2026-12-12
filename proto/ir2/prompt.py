#!/usr/bin/env python3
"""dbq v2, the prompt of a model that writes schedules: the query, the schedule language (schedule_ref.md) and the
plan as view.py prints it. No IR text goes to the model and none comes back: its answer is ```schedule blocks, each
applied by schedule.apply to the plan shown.

    python proto/ir2/prompt.py PLAN.mlir QUERY.sql [ANNOTATED.mlir]     # print the prompt
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import struct_verify as sv  # noqa: E402
from plan import Plan  # noqa: E402
from view import indexes, rows_of, view  # noqa: E402

INDEX_CLOSED = ("An index join of the plan may be kept: the same scan first, and an X that contains the very column the scan is joined with now "
                "(the outline below shows it after `on`), not another column of its equality class. Or drop it by writing a plain join. "
                "You cannot add one: this plan declares no index.")
INDEX_OPEN = ("You may write one wherever a scan is listed below with an index and the key equality between that scan and X is on exactly "
              "the columns of the index. An index join of the plan may also be dropped by writing a plain join.")
_BLOCK = re.compile(r"```schedule[ \t]*\n(.*?)```", re.S)


def blocks(reply: str) -> list[str]:
    return _BLOCK.findall(reply)


REFERENCE = (HERE / "schedule_ref.md").read_text()   # read once: a run keeps the reference it started with, like its parser
# A second engine under the same language (proto/duck/): what a schedule decides there is a subset (join tree, build
# side, worker threads), so its reference and its hints are shorter. The texts for LingoDB are not touched by this.
DUCK_REFERENCE = (HERE.parent / "duck" / "schedule_ref.md").read_text() if (HERE.parent / "duck" / "schedule_ref.md").exists() else ""


def reference(plan: Plan) -> str:
    return REFERENCE.replace("@INDEX_RULE@", INDEX_OPEN if indexes(plan) else INDEX_CLOSED)


def answer_one() -> str:
    return ("Answer with one ```schedule block that holds the lines you change, one per line (`#` starts a comment). It is applied to the\n"
            "plan below, checked, executed and timed. To keep the plan as it is, say so without a block. Nothing else is parsed.")


def answer_many(k: int) -> str:
    return (f"Answer with {k} ```schedule blocks, each a different candidate: the lines it changes, one per line (`#` starts a comment;\n"
            "several lines in one block are applied together). Each block is applied on its own to the plan below, checked, executed\n"
            "and timed; the fastest becomes the next plan. You are not asked whether the plan is already good: the measurements\n"
            "decide that. Use every block. A block that changes nothing, repeats another block, or repeats a candidate listed under the\n"
            "earlier attempts is wasted. When the obvious ideas are used up, spend the remaining blocks on the alternatives you find\n"
            "less likely: another order of a scan's restrictions (the most selective first, or the cheapest first), the other build\n"
            "side of a join whose two inputs are within 10x of each other, another join tree, another place for a filter or a semi\n"
            "join, fewer `workers` on a plan that runs for a few milliseconds. Write one line before each block saying what it changes.\n"
            "Only the ```schedule blocks are parsed.")


def answer_many_duck(k: int) -> str:
    return (f"Answer with {k} ```schedule blocks, each a different candidate: the lines it changes, one per line (`#` starts a comment;\n"
            "several lines in one block are applied together). Each block is applied on its own to the plan below, checked, executed\n"
            "and timed; the fastest becomes the next plan. You are not asked whether the plan is already good: the measurements\n"
            "decide that. Use every block. A block that changes nothing, repeats another block, or repeats a candidate listed under the\n"
            "earlier attempts is wasted. When the obvious ideas are used up, spend the remaining blocks on the alternatives you find\n"
            "less likely: the other build side of a join whose two inputs are within 10x of each other, another join tree (a bushy\n"
            "one, or another first join), fewer `workers` on a plan that runs for a few milliseconds. Write one line before each\n"
            "block saying what it changes. Only the ```schedule blocks are parsed.")


PG_REFERENCE = (HERE.parent / "pg" / "schedule_ref.md").read_text() if (HERE.parent / "pg" / "schedule_ref.md").exists() else ""
# The decisions on an outer, semi or anti join outside the regions: written into the reference (before `set a access`)
# only for a plan that has such a join, so that every other prompt stays as it was before these decisions existed.
PG_REFERENCE_OUTER = (HERE.parent / "pg" / "schedule_ref_outer.md").read_text() if (HERE.parent / "pg" / "schedule_ref_outer.md").exists() else ""
PG_OUTER_ANCHOR = "    set a access = seq\n"


def pg_reference(view_text: str) -> str:
    if PG_REFERENCE_OUTER and ") (tested) runs now as " in view_text:
        assert PG_REFERENCE.count(PG_OUTER_ANCHOR) == 1, "proto/pg/schedule_ref.md: the anchor of the outer-join section"
        return PG_REFERENCE.replace(PG_OUTER_ANCHOR, PG_REFERENCE_OUTER + "\n" + PG_OUTER_ANCHOR)
    return PG_REFERENCE


def answer_many_pg(k: int) -> str:
    return (f"Answer with {k} ```schedule blocks, each a different candidate: the lines it changes, one per line (`#` starts a comment;\n"
            "several lines in one block are applied together). Each block is applied on its own to the plan below, checked, executed\n"
            "and timed; the fastest becomes the next plan. You are not asked whether the plan is already good: the measurements\n"
            "decide that. Use every block. A block that changes nothing, repeats another block, or repeats a candidate listed under the\n"
            "earlier attempts is wasted. When the obvious ideas are used up, spend the remaining blocks on the alternatives you find\n"
            "less likely: the other inner side of a join whose two inputs are within 10x of each other, another join tree (a bushy\n"
            "one, or another first join), an indexed table as the inner side of a join whose outer side is small. Write one line\n"
            "before each block saying what it changes. Only the ```schedule blocks are parsed.")


def build_pg(sql: str, plan: Plan, k: int = 1, feedback: list[str] | None = None, times: tuple[float, float] | None = None) -> str:
    """The prompt for PostgreSQL (estimates only: nothing is counted on this engine). The view is the shared one; its
    lines on a join say which input is the inner side, since the algorithm of a join is PostgreSQL's choice here, and
    the `workers` line, which is no decision on this engine, is left out."""
    head = "## The plan now" + (f" (PostgreSQL's own plan: {times[0]:.0f} ms; this plan: {times[1]:.0f} ms)" if times else " (PostgreSQL's planner chose it)")
    fb = "\n\n".join((feedback or [])[-3:])
    v = view(plan, None)
    v = v.replace("hash join, hash table on the first input", "join, the first input is the inner side")
    v = v.replace("hash join, hash table on the second input", "join, the second input is the inner side")
    v = re.sub(r"\n### Other lines of the schedule now\n(?:    workers \d+\n?)+", "\n", v)
    return f"""You are tuning the join order of one analytical SQL query in PostgreSQL 19.
PostgreSQL's planner has produced a plan. You do not edit the plan: you write its schedule, described below. PostgreSQL
keeps the join tree and the inner side of every join you write; it does not choose a join order again. It still
chooses the algorithm of every join, the scan of every table and the parallel workers itself.

## The schedule language
{pg_reference(v)}
## How to answer
{answer_one() if k == 1 else answer_many_pg(k)}

## SQL
```sql
{sql.strip()}
```

{head}
{v}
{('## Earlier attempts' + chr(10) + fb + chr(10)) if fb else ''}"""


DF_REFERENCE = (HERE.parent / "df" / "schedule_ref.md").read_text() if (HERE.parent / "df" / "schedule_ref.md").exists() else ""


def build_df(sql: str, plan: Plan, k: int = 1, feedback: list[str] | None = None, times: tuple[float, float] | None = None) -> str:
    """The prompt for DataFusion (estimates only: nothing is counted on this engine). The decisions are DuckDB's
    (join tree, build sides, workers), so the answer format is that engine's."""
    head = "## The plan now" + (f" (DataFusion's own plan: {times[0]:.0f} ms; this plan: {times[1]:.0f} ms)" if times else " (DataFusion's optimizer chose it)")
    fb = "\n\n".join((feedback or [])[-3:])
    return f"""You are tuning the physical execution of one analytical SQL query in Apache DataFusion, a vectorized query engine.
DataFusion's optimizer has produced a plan: it joins the tables in the order the query text gives and chooses the build
side of every hash join from the sizes it estimates. You do not edit the plan: you write its schedule, described below.
DataFusion keeps the join tree, the build sides and the partition count you write; it does not choose them again.

## The schedule language
{DF_REFERENCE}
## How to answer
{answer_one() if k == 1 else answer_many_duck(k)}

## SQL
```sql
{sql.strip()}
```

{head}
{view(plan, None)}
{('## Earlier attempts' + chr(10) + fb + chr(10)) if fb else ''}"""


def build_duck(sql: str, plan: Plan, k: int = 1, feedback: list[str] | None = None, times: tuple[float, float] | None = None) -> str:
    """The prompt for DuckDB (estimates only: nothing is counted on this engine)."""
    head = "## The plan now" + (f" (DuckDB's own plan: {times[0]:.0f} ms; this plan: {times[1]:.0f} ms)" if times else " (DuckDB's optimizer chose it)")
    fb = "\n\n".join((feedback or [])[-3:])
    return f"""You are tuning the physical execution of one analytical SQL query in DuckDB, a vectorized query engine.
DuckDB's optimizer has produced a plan. You do not edit the plan: you write its schedule, described below. DuckDB
keeps the join tree, the build sides and the thread count you write; it does not choose a join order again.

## The schedule language
{DUCK_REFERENCE}
## How to answer
{answer_one() if k == 1 else answer_many_duck(k)}

## SQL
```sql
{sql.strip()}
```

{head}
{view(plan, None)}
{('## Earlier attempts' + chr(10) + fb + chr(10)) if fb else ''}"""


def build(sql: str, plan: Plan, rows: dict | None = None, k: int = 1, feedback: list[str] | None = None, times: tuple[float, float] | None = None) -> str:
    """times: (the optimizer's plan, the plan shown) in ms, when they were measured."""
    head = "## The plan now" + (f" (LingoDB's own plan: {times[0]:.0f} ms; this plan: {times[1]:.0f} ms)" if times else " (LingoDB's optimizer chose it)")
    fb = "\n\n".join((feedback or [])[-3:])
    return f"""You are tuning the physical execution of one analytical SQL query in LingoDB, a compiling query engine.
LingoDB's optimizer has produced a plan. You do not edit the plan: you write its schedule, described below. The
engine will not run its optimizer again; what you write is what runs.

## The schedule language
{reference(plan)}
## How to answer
{answer_one() if k == 1 else answer_many(k)}

## SQL
```sql
{sql.strip()}
```

{head}
{view(plan, rows)}
{('## Earlier attempts' + chr(10) + fb + chr(10)) if fb else ''}"""


def main(argv: list[str]) -> int:
    if len(argv) < 3:
        print(__doc__)
        return 2
    p = Plan(sv.dedupe_columns(Path(argv[1]).read_text())[0])
    rows = rows_of(p, Path(argv[3]).read_text()) if len(argv) > 3 else None
    sys.stdout.write(build(Path(argv[2]).read_text(), p, rows))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
