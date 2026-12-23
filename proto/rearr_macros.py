#!/usr/bin/env python3
"""Section 6.2, equivalent plan rearrangements: its numbers as \\N macros.

Source (no SQL is run on an engine; nothing is timed):
  proto/runs/rearr_ir/summary_n{4,5}.json        rule-derived join trees written as IR and judged by the verifier, with controls
                                                 confirmed by a counterexample database (proto/rearr_ir.py)
Macros:
  NRearrPairs     rule-derived plan pairs (initial tree, rearrangement), counted without exchanges of inner-join inputs: every one accepted
  NRearrSplit     of them, those that put the two terms of a conjunction at different joins
  NRearrIncorrect pairs from a step the rules exclude that differ on a counterexample database: every one rejected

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


def n(v: int) -> str:
    return f"{v:,}".replace(",", "{,}")


def load(p: Path):
    return json.loads(p.read_text())


def write_block(m: dict, begin: str, end: str, write: bool) -> None:
    """Print the macros and, with `write`, put them into the numbers file as the block between `begin` and `end`."""
    for k, v in m.items():
        print(f"{k:14s} {v}")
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
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
