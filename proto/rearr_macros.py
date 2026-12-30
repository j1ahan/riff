#!/usr/bin/env python3
"""Section 6.2, equivalent plan rearrangements: its numbers as \\N macros.

Source (no SQL is run on an engine; nothing is timed):
  proto/runs/rearr_ir/summary_n{4,5}.json        rule-derived join trees written as IR and judged by the verifier, with controls
                                                 confirmed by a counterexample database (proto/rearr_ir.py)
  proto/runs/rearr_bench/summary.json             one join transformation of two adjacent hash joins in LingoDB's reference
                                                 plan of each of the 288 queries (proto/rearr_bench.py)
Macros:
  NRearrPairs     rule-derived plan pairs (initial tree, rearrangement), counted without exchanges of inner-join inputs: every one accepted
  NRearrSplit     of them, those that put the two terms of a conjunction at different joins
  NRearrIncorrect pairs from a step the rules exclude that differ on a counterexample database: every one rejected
  NRearrBenchPairs    plan pairs (reference plan, rearrangement) on the benchmark queries
  NRearrBenchQueries  queries with at least one pair; they must be exactly the queries whose reference plan has a join
                      that reads the output of another join. NRearrBenchNoPair: the other queries
  NRearrBenchAcc      pairs accepted; NRearrBenchUntrans pairs whose reference plan is not translatable. The text says
                      that every pair is accepted: the script stops if that is not so
  NRearrBenchNonInner pairs in which one of the two joins is a semi, anti or left outer join
  NRearrBenchExec     pairs whose two plans were executed on LingoDB and returned DuckDB's result (a cross-check)

    .venv/bin/python -B proto/rearr_macros.py [--write]
"""
import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "proto"))
from paper_paths import NUMS  # noqa: E402
R = ROOT / "proto" / "runs"
BEGIN, END = "% >>> section 6.2 rearrangements (proto/rearr_macros.py)", "% <<< section 6.2 rearrangements"
BENCH = ("% >>> section 6.2 rearrangements of benchmark plans (proto/rearr_macros.py)",
         "% <<< section 6.2 rearrangements of benchmark plans")


def n(v: int) -> str:
    return f"{v:,}".replace(",", "{,}")


def load(p: Path):
    return json.loads(p.read_text())


def write_block(m: dict, begin: str, end: str, write: bool) -> None:
    """Print the macros and, with `write`, put them into the numbers file as the block between `begin` and `end`."""
    for k, v in m.items():
        print(f"{k:20s} {v}")
    block = [begin] + [f"\\newcommand{{\\{k}}}{{{v}\\xspace}}" for k, v in m.items()] + [end]
    text = NUMS.read_text()
    if begin in text:
        text = re.sub(re.escape(begin) + r".*?" + re.escape(end), lambda _: "\n".join(block), text, flags=re.S)
    else:
        text = text.rstrip("\n") + "\n" + "\n".join(block) + "\n"
    if write:
        NUMS.write_text(text)
        print("written", NUMS)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--write", action="store_true")
    a = ap.parse_args()
    pairs = split = incorrect = 0
    for k in (4, 5):
        d = load(R / "rearr_ir" / f"summary_n{k}.json")["all"]
        if d["valid pairs"] != d.get("valid: accept") or d.get("valid, executed: results differ"):
            raise SystemExit(f"n={k}: a rule-derived pair is not accepted, or differs on a random database")
        if d.get("incorrect: accept"):
            raise SystemExit(f"n={k}: a pair with a counterexample is accepted")
        pairs += d["valid pairs"]
        split += d["valid, terms of a conjunction at different joins"]
        incorrect += d["incorrect pairs"]
    write_block({"NRearrPairs": n(pairs), "NRearrSplit": n(split), "NRearrIncorrect": n(incorrect)}, BEGIN, END, a.write)
    b = load(R / "rearr_bench" / "summary.json")
    t = b["totals"][-1]
    if t["workload"] != "all" or t["queries"] != 288:
        raise SystemExit("benchmark rearrangements: not 288 queries")
    if t["accepted"] != t["pairs"] or b["reference_not_translatable"]:
        raise SystemExit(f"benchmark rearrangements: {t['pairs'] - t['accepted']} pairs are not accepted, reference plans "
                         f"not translatable: {b['reference_not_translatable']}; the text says that every pair is accepted")
    if t["with_pairs"] != t["with_adjacent_joins"]:
        raise SystemExit("benchmark rearrangements: a query with adjacent joins has no pair; the text says all of them have one")
    ex = b.get("executed", {})
    if ex.get("pairs executed: NOT matching"):
        raise SystemExit(f"benchmark rearrangements: {ex['pairs executed: NOT matching']} executed pairs do not match")
    write_block({"NRearrBenchPairs": n(t["pairs"]), "NRearrBenchQueries": n(t["with_pairs"]),
                 "NRearrBenchNoPair": n(t["queries"] - t["with_pairs"]), "NRearrBenchAcc": n(t["accepted"]),
                 "NRearrBenchUntrans": n(t["reference_not_translatable"]), "NRearrBenchNonInner": n(t["non_inner"]),
                 "NRearrBenchExec": n(ex.get("pairs executed: both plans return DuckDB's result", 0))},
                *BENCH, a.write)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
