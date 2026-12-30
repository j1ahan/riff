#!/usr/bin/env python3
"""The numbers of Section 6.5 (Table tab:ablation) as \\N macros, from the rule ablation.

Source: proto/runs/gate_audit_vm_1224/rules.json, written on the vm by
    proto/gate_audit.py oracle --vm --out proto/runs/gate_audit_vm_1224; proto/gate_audit.py rules --vm --jobs 8 --out ...
(untimed: verdicts only). The pairs are the six workloads' (no extra schemas); a LingoDB mutant is incorrect as Section 6.2
counts it (difference that held when executed twice, or a counterexample that held in the strict recheck; killed by a
failure where the reference plan runs), a constructed candidate only by its execution (another result, or a failure).
The first row reports the full verifier. Each subsequent row counts incorrect pairs accepted with one rule disabled.
A pair can be in more than one row (rule 3 switches off the comparison of child regions,
where rules 1 and 2 also apply). Rule 6 is `names_impl` (rule 1 as the check implements it: membership and count).
The block between the markers in paper/vldb/gen/numbers.tex is replaced.

    .venv/bin/python proto/ablation_macros.py [--write]
"""
import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "proto" / "runs" / "gate_audit_vm_1224" / "rules.json"
sys.path.insert(0, str(ROOT / "proto"))
from paper_paths import IN_PAPER, NUMS  # noqa: E402  (paper/vldb/gen/numbers.tex, or reproduce/numbers.tex in the artifact)
BEGIN, END = "% >>> section 6.5 (proto/ablation_macros.py)", "% <<< section 6.5"
ROWS = (("One", "sigs"), ("Two", "classes"), ("Three", "children"), ("Four", "uses"), ("Five", "reads"), ("Six", "names_impl"))


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--write", action="store_true")
    a = ap.parse_args()
    s = json.loads(SRC.read_text())
    if s["wrong pairs the gate accepts"] != 0 or not s["dbqablate none = dbqcheck on every pair"]:
        raise SystemExit("the full gate accepts a wrong pair, or the ablation binary differs from dbqcheck")
    if s["rules"]["names"]["wrong pairs that pass without it"] != 0:
        raise SystemExit("rule 6 with rule 1 as a multiset lets wrong pairs through: the text says it does not")
    n = lambda v: f"{v:,}".replace(",", "{,}")   # noqa: E731
    m = {"NAblPairs": n(s["pairs"]), "NAblWrong": n(s["truth"]["wrong"])}
    # The zero total checked above implies zero accepted plans in each error category.
    m["NAblFullAcc"] = n(s["wrong pairs the gate accepts"])
    for name, key in ROWS:
        r = s["rules"][key]
        how = r["how they show"]
        m[f"NAbl{name}Diff"] = n(how.get("different result", 0))
        m[f"NAbl{name}Err"] = n(how.get("error", 0))
        m[f"NAbl{name}Tot"] = n(r["wrong pairs that pass without it"])
    # rule 5's escapes that come from the structural rearrangements (proto/moves.py: an operator moved, a join's inputs exchanged)
    m["NAblFiveMoves"] = n(s["rules"]["reads"]["by source"].get("moves", 0))
    for k, v in m.items():
        print(f"{k:16s} {v}")
    block = [BEGIN] + [f"\\newcommand{{\\{k}}}{{{v}\\xspace}}" for k, v in m.items()] + [END]
    text = NUMS.read_text()
    for k in m:
        if re.search(r"\\newcommand\{\\" + k + r"\}", re.sub(re.escape(BEGIN) + r".*?" + re.escape(END), "", text, flags=re.S)):
            raise SystemExit(f"{k} is defined outside the block")
    if BEGIN in text:
        text = re.sub(re.escape(BEGIN) + r".*?" + re.escape(END), lambda _: "\n".join(block), text, flags=re.S)
    else:
        text = text.rstrip("\n") + "\n" + "\n".join(block) + "\n"
    if a.write:
        NUMS.write_text(text)
        print("written", NUMS)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
