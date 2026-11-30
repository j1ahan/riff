#!/usr/bin/env python3
"""Two implementations of the verifier on the same (start plan, candidate) pairs.

  text   proto/struct_verify.py: regular expressions over the printed plan (what the loops call)
  IR     dbq-opt --dbq-verify-edit="start=..." (dbq/lib/Transforms/VerifyEdit.cpp): the same rules on the operations,
         their attributes and regions

They were written separately and share no code, so a pair on which they disagree is a defect in one of them (or a
rule one of them reads differently). Pairs:

  --candidates           every recorded candidate_*.mlir under proto/runs next to its optimizer_dbq.mlir
  --moves DIR ...        the moved plans of proto/moves.py runs (moves.jsonl + starts.json)
  --mutants DIR:WORKLOAD:PLANS ...   the mutants of proto/mutants.py runs (the start plan is produced again)

A candidate is first re-printed by dbq-opt (as the loops do); one that is not a module is skipped.

    python proto/verify_agree.py --candidates --moves proto/runs/moves_tpch --tag all [--jobs 8]

Output: proto/runs/agree_<tag>/{summary.md, disagreements.jsonl}.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import subprocess
import sys
import tempfile
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import dbir_loop  # noqa: E402
import ldb  # noqa: E402
import struct_verify as sv  # noqa: E402

RUNS = Path(__file__).resolve().parent / "runs"


def ir_verify(start_path: Path, cand: str) -> tuple[str, list[str]]:
    """-> ("accept" | "reject" | "not a module", problems)."""
    p = subprocess.run([str(dbir_loop.MLIR_DB_OPT), f"--dbq-verify-edit=start={start_path}", "-o", "/dev/null"],
                       input=cand, capture_output=True, text=True, env=ldb._base_env())
    if p.returncode == 0:
        return "accept", []
    probs = [line[len("dbq-verify: "):] for line in p.stderr.splitlines() if line.startswith("dbq-verify: ")]
    if probs:
        return "reject", probs
    return "not a module", [p.stderr.strip()[-300:]]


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


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--candidates", action="store_true")
    ap.add_argument("--moves", nargs="*", type=Path, default=[])
    ap.add_argument("--mutants", nargs="*", default=[])
    ap.add_argument("--jobs", type=int, default=8)
    ap.add_argument("--limit", type=int, default=0)
    ap.add_argument("--tag", required=True)
    args = ap.parse_args()
    work = RUNS / f"agree_{args.tag}"
    work.mkdir(parents=True, exist_ok=True)
    tmp = Path(tempfile.mkdtemp(prefix="dbq_agree_"))
    start_files: dict[str, Path] = {}

    def start_file(text: str) -> Path:
        h = hashlib.sha1(text.encode()).hexdigest()[:16]
        if h not in start_files:
            start_files[h] = tmp / f"{h}.mlir"
            start_files[h].write_text(text)
        return start_files[h]
    jobs = []
    if args.candidates:
        jobs += [("candidates",) + p for p in pairs_candidates()]
    for d in args.moves:
        jobs += [("moves",) + p for p in pairs_moves(d)]
    for spec in args.mutants:
        jobs += [("mutants",) + p for p in pairs_mutants(spec)]
    if args.limit:
        jobs = jobs[:args.limit]
    for j in jobs:
        start_file(j[2])
    print(f"{len(jobs)} pairs, {len(start_files)} start plans", flush=True)

    def one(job):
        src, label, start, cand = job
        ok, printed = dbir_loop.reprint_dbq(cand)
        if not ok:
            return src, label, "not a module", "not a module", "", ""
        py = sv.verify(start, printed)
        verdict, probs = ir_verify(start_file(start), printed)
        return src, label, "reject" if py else "accept", verdict, py[0][:240] if py else "", probs[0][:240] if probs else ""
    with ThreadPoolExecutor(args.jobs) as ex:
        res = list(ex.map(one, jobs))
    table = Counter((r[0], r[2], r[3]) for r in res)
    dis = [r for r in res if r[2] != r[3]]
    with open(work / "disagreements.jsonl", "w") as f:
        for r in dis:
            f.write(json.dumps(dict(zip(("source", "pair", "text", "ir", "text_problem", "ir_problem"), r))) + "\n")
    L = [f"# The verifier on the text and the verifier on the IR: {len(res)} pairs, {len(dis)} disagreements", "",
         "| pairs from | text | IR | pairs |", "|---|---|---|---|"]
    for (src, a, b), n in sorted(table.items()):
        L.append(f"| {src} | {a} | {b} | {n}{' **' if a != b else ''} |")
    rules = Counter((r[5].split(":")[0] if r[3] == "reject" else "") for r in res if r[3] == "reject")
    L += ["", "First rule the IR verifier names on the pairs it rejects: " + ", ".join(f"{k} {v}" for k, v in sorted(rules.items()))]
    L += [""] + [f"- {r[1]}: text {r[2]} ({r[4][:110]}) | IR {r[3]} ({r[5][:110]})" for r in dis[:40]]
    (work / "summary.md").write_text("\n".join(L) + "\n")
    print("\n".join(L))
    return 0 if not dis else 1


if __name__ == "__main__":
    sys.exit(main())
