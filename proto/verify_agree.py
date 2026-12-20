#!/usr/bin/env python3
"""The corpus of (start plan, candidate) pairs on which the checks were compared (proto/lean_agree.py):

  pairs_candidates()     every recorded candidate_*.mlir under proto/runs next to its optimizer_dbq.mlir
  pairs_moves(DIR)       the moved plans of proto/moves.py runs (moves.jsonl + starts.json)
  pairs_mutants(DIR:WORKLOAD:PLANS)   the mutants of proto/mutants.py runs (the start plan is produced again)
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import dbir_loop  # noqa: E402
import ldb  # noqa: E402
import struct_verify as sv  # noqa: E402

RUNS = Path(__file__).resolve().parent / "runs"


def pairs_candidates():
    for start_f in sorted(RUNS.rglob("optimizer_dbq.mlir")):
        cands = sorted(start_f.parent.glob("candidate_*.mlir"))
        if not cands:
            continue
        start = sv.dedupe_columns(start_f.read_text())[0]
        for c in cands:
            yield str(c.relative_to(RUNS)), start, c.read_text()


def pairs_moves(d: Path):
    starts = json.loads((d / "starts.json").read_text())
    for k, line in enumerate((d / "moves.jsonl").read_text().splitlines()):
        r = json.loads(line)
        yield f"{d.name} q{r['q']} #{k} {r['move']} {r['what']}", starts[r["q"]], r["ir"]


def pairs_mutants(spec: str):
    from fuzz_decisions import start_plan
    d, workload, plans = (spec.split(":") + ["", ""])[:3]
    d = Path(d)
    ldb.set_workload(workload)
    starts: dict[str, str] = {}
    for k, line in enumerate((d / "mutants.jsonl").read_text().splitlines()):
        r = json.loads(line)
        if r["q"] not in starts:
            ok, s = dbir_loop.reprint_dbq(start_plan(r["q"], workload, Path(plans) if plans else None, "16"))
            starts[r["q"]] = s if ok else ""
        if starts[r["q"]]:
            yield f"{d.name} q{r['q']} #{k} {r['kind']}", starts[r["q"]], r["ir"]
