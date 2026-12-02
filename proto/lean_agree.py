#!/usr/bin/env python3
"""The proven check beside the verifier the loops call, on the recorded (start plan, candidate) pairs.

`proofs/DbqCheck/Soundness.lean` defines a model of plans and an executable `check`, and proves that a candidate
it accepts returns the bag of the start plan. `proto/struct_verify.py` is the verifier of the loops; it was written
from the same rules and not from that file. This script translates both plans of every recorded pair into the
model, lets the Lean function judge the pair (`lake env lean --run Main.lean`), and compares the verdict with
`struct_verify.verify` restricted to the rules the model has (1 to 7: the two engine rules, worker threads and
declared indexes, and the dialect's own value checks are left out on both sides).

What the comparison shares with struct_verify, and therefore does not test: the parser of the printed plan, the
normal form of an operator's signature, and `_available`, the table of what each operator hands up. What it does
test: the rules themselves, as struct_verify applies them, against a function with a proof.

The translation (one region of movable operators at a time):
  scan                      scan; its pushed restrictions become predicates on it
  filter                    filter; the predicate is the operator's signature, its reads the columns it references
  inner join, crossproduct  join; keys are the `on` pairs with their nulls_equal flags and the column equalities of a
                            region predicate, each oriented left / right; a region that is more than equalities is
                            also a predicate above the join
  map                       map
  semi, anti, mark, single, outer join   pjoin: left operand preserved, right operand tested; the nulls_equal flags
                            of such a join, and of a groupjoin, are part of the operator
  everything else           fence over its operands (aggregate, groupjoin, sort, topk, limit, tmp, rename, project,
                            result, full join)
A column is named by the leaf of its region that hands it up (a scan by what it defines, a map and a pjoin by what
they add, a fence by `_available`) and its printed name. A column no leaf hands up, or two leaves hand up, gets an
owner the model does not know, so the model rejects the plan as badly scoped. A start plan that cannot be
translated is outside the comparison and counted.

    python proto/lean_agree.py --candidates [--moves DIR ...] [--mutants DIR:WORKLOAD:PLANS ...] [--runs DIR ...] --tag all [--limit N]

Output: proto/runs/lean_agree_<tag>/{summary.json, summary.md, disagreements.jsonl}. Text only: nothing is executed.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import struct_verify as sv  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
RUNS = ROOT / "proto" / "runs"
ELAN = ROOT / ".local" / "elan"


class Outside(Exception):
    """The plan has something the translation does not cover."""


def h(text: str) -> str:
    return hashlib.sha1(text.encode()).hexdigest()[:16]


def translate(ir: str) -> dict:
    ops = sv.parse(ir)
    by = sv._by_result(ops)
    roots = [o for o in ops if o.kind == "result"]
    if len(roots) != 1:
        raise Outside(f"{len(roots)} dbq.result operators")
    av_memo: dict[int, set[str]] = {}

    def owners(cols, leaves) -> list[list[str]]:
        out = []
        for c in sorted(cols):
            who = [n for n, hand in leaves if c in hand]
            out.append([who[0] if len(who) == 1 else ("?nobody" if not who else "?several"), c])
        return out

    def region(op, v: str):
        """-> (plan, leaves of the region below and including op: [(name, columns handed up)])."""
        ins = [(by[w], w) for w in op.operands if w in by]
        if len(ins) != len(op.operands):
            raise Outside("an operand that is not defined")
        k, sig = op.kind, sv._cmp_sig(op)
        if k == "groupjoin" or (k == "join" and op.join_kind != "inner"):
            sig += " || " + " ".join(sorted(sv._nulls_equal_state([op])[0]))   # struct_verify strips the flags from the signature (its rule 7 reads them)
        if k == "scan":
            scopes = {c.split("::")[0] for c in op.defs}
            name = "scan:" + (scopes.pop() if len(scopes) == 1 else h(sig))
            span = sv.pushdown_span(op.text)
            restr = [{"id": "restr:" + h(item), "reads": [[name, "*"]]} for item in (span[2] if span else [])]
            return {"op": "scan", "a": name, "t": h(sig), "restr": restr}, [(name, set(op.defs))]
        if k == "filter":
            p, L = region(*ins[0])
            return {"op": "filter", "p": {"id": h(sig), "reads": owners(op.refs, L)}, "c": p}, L
        if k == "map":
            p, L = region(*ins[0])
            name = "map:" + h(sig)
            return {"op": "map", "a": name, "o": h(sig), "reads": owners(op.refs, L), "c": p}, L + [(name, set(op.defs))]
        if k == "crossproduct" or (k == "join" and op.join_kind == "inner"):
            if len(ins) != 2:
                raise Outside("a join without two operands")
            (pl, Ll), (pr, Lr) = region(*ins[0]), region(*ins[1])
            keys = []
            if k == "join":
                lk, rk = op.keys or ([], [])
                m = re.search(r"\bnulls_equal = \[([^\]]*)\]", op.text)
                flags = [bool(re.match(r"[1-9]", x.strip())) for x in m.group(1).split(",")] if m else []
                flags = flags if len(flags) == len(lk) else [False] * len(lk)
                own = lambda c, L: owners([c], L)[0]  # noqa: E731
                for a, b, f in zip(lk, rk, flags):
                    keys.append([f, own(a, Ll), own(b, Lr)])
                eqs, pure = sv._conjuncts(op.text.splitlines())
                for a, b in eqs:   # an equality of the region predicate: put the column of the left operand first
                    if any(a in hand for _, hand in Ll) or not any(b in hand for _, hand in Ll):
                        keys.append([False, own(a, Ll), own(b, Lr)])
                    else:
                        keys.append([False, own(b, Ll), own(a, Lr)])
            node = {"op": "join", "keys": keys, "l": pl, "r": pr}
            L = Ll + Lr
            if k == "join" and not pure and "tuples.return" != _region_body(op):
                body_refs = set(sv._COLREF.findall("\n".join(op.text.splitlines()[1:])))   # not the `on` lists: they are keys
                node = {"op": "filter", "p": {"id": h(op.sig_nokeys), "reads": owners(body_refs, L)}, "c": node}
            elif k == "crossproduct":
                node = {"op": "filter", "p": {"id": h(sig), "reads": []}, "c": node}   # the operator itself, for rule 1
            return node, L
        if k == "join" and op.join_kind in sv.LEFT_OPEN_JOINS and len(ins) == 2:
            pl, Ll = region(*ins[0])
            name = "pjoin:" + h(sig)
            hand = set(op.defs) | (sv._available(ins[1][0], by, av_memo) if op.join_kind in ("outer", "single") else set())
            reads = [o for o in owners(op.refs, Ll) if not o[0].startswith("?")]   # the other columns are the tested side's
            return ({"op": "pjoin", "a": name, "o": h(sig), "reads": reads, "c": pl, "t": region(*ins[1])[0]},
                    Ll + [(name, hand)])
        # a fence: its operands are regions of their own
        name = "fence:" + h(sig) + (v[v.index("#"):] if "#" in v else "")
        subs = [region(*i)[0] for i in ins]
        if len(subs) == 1:
            node = {"op": "fence1", "a": name, "o": h(sig), "c": subs[0]}
        elif len(subs) == 2:
            node = {"op": "fence2", "a": name, "o": h(sig), "c1": subs[0], "c2": subs[1]}
        else:
            raise Outside(f"dbq.{k} with {len(subs)} operands")
        return node, [(name, sv._available(op, by, av_memo))]

    return region(roots[0], "")[0]


def _region_body(op) -> str:
    """The first region of an operator as one line (`tuples.return` for an empty one)."""
    body = []
    for line in op.text.splitlines()[1:]:
        line = line.strip()
        if line.startswith("}"):
            break
        if line:
            body.append(line)
    return " ".join(body)


def text_verdict(start: str, cand: str) -> tuple[str, list[str]]:
    """struct_verify on rules 1 to 7: the dialect's value checks and the two engine rules are left out."""
    keep = sv.decision_problems
    sv.decision_problems = lambda ir: []
    try:
        probs = [p for p in sv.verify(start, cand) if not p.startswith("index nested-loop join over")]
    finally:
        sv.decision_problems = keep
    return ("reject" if probs else "accept"), probs


def lean_verdicts(pairs_file: Path) -> list[str]:
    env = dict(os.environ, ELAN_HOME=str(ELAN), PATH=f"{ELAN / 'bin'}:{os.environ['PATH']}", LEAN_NUM_THREADS="2")
    p = subprocess.run(["lake", "env", "lean", "--run", "Main.lean", str(pairs_file)], cwd=ROOT / "proofs", capture_output=True, text=True, env=env)
    if p.returncode != 0:
        raise RuntimeError("lean failed: " + (p.stderr or p.stdout)[-800:])
    return p.stdout.splitlines()


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--candidates", action="store_true")
    ap.add_argument("--moves", nargs="*", type=Path, default=[])
    ap.add_argument("--mutants", nargs="*", default=[])
    ap.add_argument("--runs", nargs="*", default=[], help="run directories of the loop or of the random search, DIR or DIR:STARTDIR: "
                    "every q*/cand_*.mlir and q*/rand_*.mlir against the q*/optimizer_dbq.mlir of DIR (or of STARTDIR, for a "
                    "random search, which keeps no copy of the start plans it took from the loop's run)")
    ap.add_argument("--old-rename", action="store_true", help="what a rename hands up as an earlier struct_verify had it: the new "
                    "names and the old ones (the defect behind the wrongly accepted TPC-DS Q64 plan). Both sides read this table.")
    ap.add_argument("--only", default=None, help="keep the pairs whose name contains this")
    ap.add_argument("--limit", type=int, default=0)
    ap.add_argument("--tag", required=True)
    a = ap.parse_args()
    import verify_agree as va
    if a.old_rename:
        today = sv._available

        def old_available(op, defs, memo):
            if id(op) in memo:
                return memo[id(op)]
            if op.kind != "rename":
                return today(op, defs, memo)   # its operands are looked up through sv._available, which is this function
            ins = [defs[v] for v in op.operands if v in defs]
            memo[id(op)] = (old_available(ins[0], defs, memo) if ins else set()) | op.defs
            return memo[id(op)]
        sv._available = old_available
    out = RUNS / f"lean_agree_{a.tag}"
    out.mkdir(parents=True, exist_ok=True)
    src = []
    if a.candidates:
        src.append(("candidates", va.pairs_candidates()))
    def pairs_run(spec: str):
        d, _, sd = spec.partition(":")
        d, sd = Path(d), Path(sd or d)
        for start_f in sorted(sd.glob("q*/optimizer_dbq.mlir")):
            start = sv.dedupe_columns(start_f.read_text())[0]
            qd = d / start_f.parent.name
            for c in sorted(list(qd.glob("cand_*.mlir")) + list(qd.glob("rand_*.mlir")) + list(qd.glob("best.mlir"))):
                yield f"{d.name}/{qd.name}/{c.name}", start, c.read_text()
    src += [(f"run {Path(x.split(':')[0]).name}", pairs_run(x)) for x in a.runs]
    src += [(f"moves {d.name}", va.pairs_moves(d)) for d in a.moves]
    src += [(f"mutants {s.split(':')[0].split('/')[-1]}", va.pairs_mutants(s)) for s in a.mutants]
    rows, tot, seen = [], Counter(), set()
    with (out / "pairs.jsonl").open("w") as f:
        for group, gen in src:
            for name, start, cand in gen:
                if a.only and a.only not in name:
                    continue
                key = h(start + "\0" + cand)
                if key in seen:
                    tot["duplicate pairs"] += 1
                    continue
                seen.add(key)
                if not sv.parse(cand):
                    tot["candidate is not a plan"] += 1
                    continue
                try:
                    S = translate(start)
                except Outside as e:
                    tot["start plan outside the translation"] += 1
                    tot[f"   {e}"] += 1
                    continue
                except Exception as e:   # a start plan the reader cannot follow
                    tot["start plan outside the translation"] += 1
                    tot[f"   {type(e).__name__}"] += 1
                    continue
                text, probs = text_verdict(start, cand)
                try:
                    C = translate(cand)
                except Exception as e:   # a candidate that is not a tree of operators: the model has no plan for it
                    C = None
                    why = f"{type(e).__name__}: {e}"
                if C is None:
                    rows.append({"name": name, "group": group, "text": text, "lean": "reject", "problems": probs[:3], "note": "not translatable: " + why[:120]})
                    continue
                f.write(json.dumps({"S": S, "C": C}) + "\n")
                rows.append({"name": name, "group": group, "text": text, "lean": None, "problems": probs[:3]})
                if a.limit and len(rows) >= a.limit:
                    break
            if a.limit and len(rows) >= a.limit:
                break
    verdicts = lean_verdicts(out / "pairs.jsonl")
    pending = [r for r in rows if r["lean"] is None]
    assert len(verdicts) == len(pending), (len(verdicts), len(pending))
    for r, v in zip(pending, verdicts):
        r["lean"] = v
    for r in rows:
        tot["pairs"] += 1
        tot[f"text {r['text']}, lean {r['lean'].split(' ')[0]}"] += 1
        tot[f"{r['group']}: {'agree' if r['text'] == r['lean'] else 'disagree'}"] += 1
    dis = [r for r in rows if r["text"] != r["lean"]]
    (out / "disagreements.jsonl").write_text("".join(json.dumps(r) + "\n" for r in dis))
    (out / "summary.json").write_text(json.dumps({"total": dict(tot), "disagreements": len(dis)}, indent=1))
    md = [f"# The Lean check beside struct_verify (rules 1 to 7): {tot['pairs']:,} pairs, {len(dis)} disagreements", ""]
    md += [f"- {k}: {v:,}" for k, v in sorted(tot.items())]
    md += ["", "## Disagreements (first 40)", ""] + [f"- {r['name']}: text {r['text']}, lean {r['lean']} | {(r['problems'] or [''])[0][:160]} {r.get('note', '')}" for r in dis[:40]]
    (out / "summary.md").write_text("\n".join(md) + "\n")
    print("\n".join(md[:60]))
    return 0


if __name__ == "__main__":
    sys.exit(main())
