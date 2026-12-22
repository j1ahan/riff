"""Where the scripts behind the paper's numbers and figures read and write.

In the authors' tree the paper's sources are under paper/vldb: the \\N macros go into paper/vldb/gen/numbers.tex and the
figures into paper/vldb/figures. The artifact has no paper sources: there the same scripts write the macros into
reproduce/numbers.tex (created empty on first use, then filled script by script) and the figures into reproduce/, where
reproduce/expected_numbers.tex holds the macros of the submitted paper for comparison.
"""
from __future__ import annotations

from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PAPER = ROOT / "paper" / "vldb"
IN_PAPER = (PAPER / "gen" / "numbers.tex").is_file()
REPRO = ROOT / "reproduce"
NUMS = PAPER / "gen" / "numbers.tex" if IN_PAPER else REPRO / "numbers.tex"
FIGS = PAPER / "figures" if IN_PAPER else REPRO

if not IN_PAPER:
    REPRO.mkdir(exist_ok=True)
    NUMS.touch(exist_ok=True)


def macros(text: str | None = None) -> dict[str, str]:
    """The \\N macros defined in the numbers file (or in `text`), name -> value without the trailing \\xspace."""
    import re
    t = NUMS.read_text() if text is None else text
    out = {}
    for m in re.finditer(r"^\\newcommand\{\\(N\w+)\}\{(.*)\}$", t, re.M):
        out[m.group(1)] = re.sub(r"\\xspace$", "", m.group(2))
    return out
