"""Rule-based baseline for phase C: the same interface as the LLM, no LLM.

Given the annotated start plan (every operator carries `rows_actual`), it applies one rule:

    for every `dbq.join` with `strategy = hash`, hash the input with fewer measured rows
    (`build = left` if rows_actual(left) < rows_actual(right), else `build = right`).

Nothing else changes (no join reordering, no strategy changes, no top-k changes). Whatever this
rule finds, the LLM should find too; what the LLM finds beyond it (join order, anti-join position,
strategies) is the LLM's contribution. Used through `dbir_loop.py --backend rule --actuals`.

`reply(ir)` returns the edited module in a ```mlir block, exactly like an LLM reply, so the rest of
the loop (re-print, structural verifier, execution, DuckDB diff, timing) is identical.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import actuals  # noqa: E402
import struct_verify  # noqa: E402

_BUILD = re.compile(r"\bbuild = (left|right)\b")


def rewrite(ir: str) -> tuple[str, list[str]]:
    """Returns (edited ir, list of human-readable edits)."""
    stats = actuals.stats_from_ir(ir)
    by_res = {s.result: s for s in stats}
    edits: list[str] = []
    out = ir
    for s in stats:
        if s.kind != "join" or "strategy = hash" not in s.text or len(s.operands) < 2:
            continue
        l, r = by_res.get(s.operands[0]), by_res.get(s.operands[1])
        if l is None or r is None or l.actual is None or r.actual is None:
            continue
        m = _BUILD.search(s.text)
        if not m:
            continue
        cur = m.group(1)
        want = "left" if l.actual < r.actual else "right"
        if l.actual == r.actual or want == cur:
            continue
        new_text = s.text[:m.start()] + f"build = {want}" + s.text[m.end():]
        assert s.text in out, "op text not found verbatim in module"
        out = out.replace(s.text, new_text, 1)
        edits.append(f"{s.result}: build {cur} -> {want} (left {l.actual} rows, right {r.actual} rows)")
    return out, edits


def reply(ir: str) -> str:
    new_ir, edits = rewrite(ir)
    note = "\n".join(f"- {e}" for e in edits) if edits else "- no hash join builds the larger measured input; plan returned unchanged"
    return f"Rule: hash the smaller measured input.\n{note}\n\n```mlir\n{new_ir}\n```\n"


if __name__ == "__main__":
    print(reply(Path(sys.argv[1]).read_text()))
