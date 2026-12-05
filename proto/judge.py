"""The check that the generators of attack plans ask: the gate, and nothing else.

One check is reported: the function `check` proven sound in Lean, in front of it the translator of
proto/lean_gate.py, and the two engine rules (at least two workers; index joins). Every generator (mutants.py,
mutants_bind.py, moves.py, tmp_stream_check.py, fuzz_decisions.py, verify_optimizer_plans.py, duck/engine.py) calls
`problems(start, candidate)` and records its verdict. Before that they called struct_verify.verify, an earlier
checker; outputs made then carry that checker's verdicts.
"""
from __future__ import annotations

NAME = "the gate: proto/lean_gate.py, dbqcheck (Lean), two engine rules"
_GATE = None


def problems(start_ir: str, cand_ir: str) -> list[str]:
    """[] when the gate accepts `cand_ir` as a plan of the query of `start_ir`, else [the reason it gives]."""
    global _GATE
    if _GATE is None:
        from lean_gate import Gate
        _GATE = Gate()
    ok, why = _GATE.check(start_ir, cand_ir)
    return [] if ok else [why]
