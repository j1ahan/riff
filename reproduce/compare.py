#!/usr/bin/env python3
"""Compare the numbers the scripts computed from the run records (reproduce/numbers.tex) with the submitted paper's
(reproduce/expected_numbers.tex), for every \\N macro the paper uses (reproduce/paper_macros.txt).

    .venv/bin/python reproduce/compare.py

Prints one line per macro (same / DIFFERS / not computed) and exits with 1 if any macro the paper uses differs or was not
computed. reproduce/README.md says which script computes which macro.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent


def macros(path: Path) -> dict[str, str]:
    out = {}
    for m in re.finditer(r"^\\newcommand\{\\(N\w+)\}\{(.*)\}$", path.read_text() if path.is_file() else "", re.M):
        out[m.group(1)] = re.sub(r"\\xspace$", "", m.group(2))
    return out


def main() -> int:
    used = []
    for line in (HERE / "paper_macros.txt").read_text().splitlines():
        if line.strip() and not line.startswith("#"):
            name, where = line.split("\t", 1)
            used.append((name, where))
    got, exp = macros(HERE / "numbers.tex"), macros(HERE / "expected_numbers.tex")
    bad = 0
    for name, where in used:
        if name not in got:
            state, bad = "not computed", bad + 1
        elif got[name] != exp.get(name):
            state, bad = f"DIFFERS: computed {got[name]!r}, paper {exp.get(name)!r}", bad + 1
        else:
            state = "same"
        print(f"{name:24s} {got.get(name, ''):>14s}  {state:12s}  ({where})")
    print(f"\n{len(used) - bad} of {len(used)} numbers of the paper reproduced from the records" + ("" if not bad else f"; {bad} not"))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
