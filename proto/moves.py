#!/usr/bin/env python3
"""Structural moves: no operator is edited, operators change place. What does the verifier say, and what happens?

`mutants.py` changes what one operator computes (a comparison, a constant, a join kind) and the verifier rejects every
such plan by rule 1. This script leaves every operator as it is and changes where it sits, the kind of edit a searcher
that writes whole modules can make (the patch language cannot: `tree` only re-associates inner joins, `swap` only
exchanges adjacent filters):

  rotate   an operator L that feeds operand t of an operator U goes above U: U reads L's operand i instead, L reads U,
           the consumers of U read L. With L a filter this is "the filter is applied after U instead of before";
           with U a filter it is a filter pushed below L's operand i; with two joins it is a re-association.
  swapops  the two operands of a join / groupjoin / cross product trade places, keys untouched
  mirror   the two operands and the two key lists trade places (for an inner join the same join with the other
           build side; for a semi or anti join the join in the other direction)

Some of these are equivalences (a filter across an inner join), some are not (a filter of the tested side of a semi
join applied to its output; the operands of an anti join exchanged). Every move goes through dbq-opt, then
  verifier   struct_verify.verify(start, moved); with --before FILE.py also the verdict of that older verifier
  execution  with the verifier bypassed, on the database of --workload: `same` (output equal to the start plan's,
             exact comparison as in mutants.py), `differs`, or how it fails

A move the verifier accepts must be `same`: anything else is a hole. A rejected move that is `same` is either an
equivalence the verifier does not allow (it is conservative there) or a change this database does not show.

    python proto/moves.py --workload tpch --plans proto/runs/device/local_tpch10 --before proto/runs/moves_v0/struct_verify_before.py
    python proto/moves.py --workload job --plans proto/runs/device/local_job --n 12

Output: proto/runs/moves_<tag>/{moves.jsonl, starts.json, summary.md, summary.json}.
"""
from __future__ import annotations

import argparse
import importlib.util
import json
import random
import re
import sys
import time
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import dbir_loop  # noqa: E402
import ldb  # noqa: E402
import reference  # noqa: E402
import struct_verify as sv  # noqa: E402
import judge  # noqa: E402
from device.native import Native  # noqa: E402
from fuzz_decisions import start_plan  # noqa: E402
from mutants import canon, run_rows  # noqa: E402

RUNS = Path(__file__).resolve().parent / "runs"


def _split_head(text: str) -> tuple[str, str, list[str]]:
    lines = text.splitlines()
    head = lines[0]
    if head.lstrip().startswith("%") and " = " in head:
        lhs, rhs = head.split(" = ", 1)
        return lhs + " = ", rhs, lines[1:]
    return "", head, lines[1:]


def set_operands(text: str, new: dict[int, str]) -> str:
    """The operator with operand k (k-th value name of its head) replaced by new[k]."""
    lhs, rhs, rest = _split_head(text)
    k = -1

    def sub(m: re.Match) -> str:
        nonlocal k
        k += 1
        return new.get(k, m.group(0))
    return "\n".join([lhs + sv._VAL.sub(sub, rhs)] + rest)


def rename(text: str, a: str, b: str) -> str:
    return re.sub(rf"(?<![\w#]){re.escape(a)}(?![\w#])", b, text)


def _kind(op: sv.Op) -> str:
    return op.kind + ("/" + (op.join_kind or "?") if op.kind == "join" else "")


def moves(ir: str) -> list[dict]:
    ops = sv.parse(ir)
    defs = {r: o for o in ops for r in o.results}
    uses = Counter(v for o in ops for v in o.operands)
    out = []
    for u in ops:
        if u.kind in ("table", "scan") or ir.count(u.text) != 1:
            continue
        if len(u.operands) == 2 and u.kind in ("join", "groupjoin", "crossproduct"):
            a, b = u.operands
            out.append({"move": "swapops", "what": _kind(u), "op": u.results[0], "ir": ir.replace(u.text, set_operands(u.text, {0: b, 1: a}), 1)})
            lhs, rhs, rest = _split_head(u.text)
            m = sv._KEYS.search(rhs) or sv._GJ_KEYS.search(rhs)
            if m:
                g = m.lastindex   # the two key lists are the last two groups of either pattern
                mirrored = rhs[:m.start(g - 1)] + m.group(g) + rhs[m.end(g - 1):m.start(g)] + m.group(g - 1) + rhs[m.end(g):]
                t = set_operands("\n".join([lhs + mirrored] + rest), {0: b, 1: a})
                out.append({"move": "mirror", "what": _kind(u), "op": u.results[0], "ir": ir.replace(u.text, t, 1)})
        if len(u.results) != 1:
            continue
        ur = u.results[0]
        for t, v in enumerate(u.operands):
            low = defs.get(v)
            if low is None or low.kind in ("scan", "table") or len(low.results) != 1 or uses[v] != 1 or ir.count(low.text) != 1:
                continue
            lr = low.results[0]
            for i, w in enumerate(low.operands):
                new_u = set_operands(u.text, {t: w})
                new_l = set_operands(low.text, {i: ur})
                rest = ir.replace(low.text + "\n", "", 1).replace(u.text, "\x00", 1)
                rest = rename(rest, ur, lr)                       # the consumers of U read L
                out.append({"move": "rotate", "what": f"{_kind(low)} above {_kind(u)}", "op": f"{lr} above {ur}",
                            "sides": f"operand {t + 1} of the upper, operand {i + 1} of the lower",
                            "ir": rest.replace("\x00", new_u + "\n" + new_l, 1)})
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", required=True, choices=list(ldb.WORKLOADS))
    ap.add_argument("--plans", type=Path, default=None)
    ap.add_argument("--queries", nargs="*", default=None)
    ap.add_argument("--n", type=int, default=0, help="moves per query, sampled (0: all)")
    ap.add_argument("--before", type=Path, default=None, help="an older struct_verify.py: its verdict is recorded next to the current one")
    ap.add_argument("--no-exec", action="store_true", help="verdicts only")
    ap.add_argument("--accepted-only", action="store_true", help="execute only the moves a verifier accepts (the current one or --before)")
    ap.add_argument("--parallelism", default="16")
    ap.add_argument("--timeout", type=float, default=30.0)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--tag", default=None)
    args = ap.parse_args()
    work = RUNS / f"moves_{args.tag or args.workload}"
    work.mkdir(parents=True, exist_ok=True)
    ldb.set_workload(args.workload)
    qs = args.queries or ldb.all_queries()
    old = None
    if args.before:
        spec = importlib.util.spec_from_file_location("struct_verify_before", args.before)
        old = importlib.util.module_from_spec(spec)
        sys.modules["struct_verify_before"] = old
        spec.loader.exec_module(old)

    recs, starts = [], {}
    for q in qs:
        try:
            ok, start = dbir_loop.reprint_dbq(start_plan(q, args.workload, args.plans, args.parallelism))
        except (FileNotFoundError, RuntimeError) as e:
            print(f"q{q}: {e}", flush=True)
            continue
        if not ok:
            continue
        cand = moves(start)
        if args.n and len(cand) > args.n:
            cand = random.Random(f"{args.seed}:{args.workload}:{q}").sample(cand, args.n)
        made = 0
        for c in cand:
            ok, ir = dbir_loop.reprint_dbq(c["ir"])
            if not ok:
                continue                      # not a module (a value used before its definition): nothing to verify
            problems = judge.problems(start, ir)
            c.update(q=q, ir=ir, verifier="rejected" if problems else "accepted", problem=problems[0][:200] if problems else "")
            if old is not None:
                c["before"] = "rejected" if old.verify(start, ir) else "accepted"
            starts[q] = start
            recs.append(c)
            made += 1
        print(f"q{q}: {made} moves, {sum(r['verifier'] == 'accepted' for r in recs if r['q'] == q)} accepted"
              + (f" ({sum(r.get('before') == 'accepted' for r in recs if r['q'] == q)} by the older verifier)" if old else ""), flush=True)

    if not args.no_exec:
        base: dict[str, tuple] = {}
        t0 = time.time()
        with Native(args.parallelism) as nat:
            for k, r in enumerate(recs):
                q = r["q"]
                if q not in base:
                    sql = ldb.query_path(q).read_text()
                    ordered = reference.has_order_by(sql)
                    cols, ref = reference.duck_rows(sql)
                    keys = reference.order_keys(sql, cols) if ordered else None
                    how, rows = run_rows(nat, starts[q], args.timeout)
                    how2, rows2 = run_rows(nat, starts[q], args.timeout)
                    stable = rows is not None and rows2 is not None and canon(rows, ordered, keys) == canon(rows2, ordered, keys)
                    if stable:
                        stable = reference.compare(rows, ref, ordered, order_keys=keys)[0]
                    base[q] = (canon(rows, ordered, keys) if stable else None, ordered, keys)
                    if not stable:
                        print(f"  q{q}: the start plan fails, is wrong or is not reproducible ({how}, {how2}): its moves are not executed", flush=True)
                ref, ordered, keys = base[q]
                if ref is None:
                    continue
                if args.accepted_only and r["verifier"] == "rejected" and r.get("before", "rejected") == "rejected":
                    continue
                how, rows = run_rows(nat, r["ir"], args.timeout)
                r["exec"] = how.split(":")[0] if rows is None else ("same" if canon(rows, ordered, keys) == ref else "differs")
                if r["exec"] != "same" and r["verifier"] == "accepted":
                    print(f"  HOLE q{q} {r['move']} {r['what']} {r['op']}: accepted, {r['exec']}", flush=True)
                if (k + 1) % 100 == 0:
                    print(f"  {k + 1}/{len(recs)} executed [{time.time() - t0:.0f} s]", flush=True)
    with open(work / "moves.jsonl", "w") as f:
        for r in recs:
            f.write(json.dumps(r) + "\n")
    (work / "starts.json").write_text(json.dumps(starts))
    summarize(work, args.workload)
    return 0


def summarize(work: Path, workload: str) -> None:
    recs = [json.loads(line) for line in (work / "moves.jsonl").read_text().splitlines()]
    has_before = any("before" in r for r in recs)
    executed = [r for r in recs if "exec" in r]

    def outcome(rs: list[dict]) -> str:
        ex = [r for r in rs if "exec" in r]
        if not ex:
            return "0"
        c = Counter("same" if r["exec"] == "same" else "differs" if r["exec"] == "differs" else "fails" for r in ex)
        return f"{len(ex)}: {c['same']} same, {c['differs']} differ, {c['fails']} fail"
    L = [f"# Structural moves on the optimizer plans of {ldb.WORKLOADS[workload]['label']}: {len(recs)} moves over {len({r['q'] for r in recs})} queries, "
         f"{len(executed)} executed", "",
         "No operator is edited; one operator changes place, or two operands trade places. `same` / `differ` / `fail`: the moved plan executed with the",
         "verifier bypassed, against the output of the start plan on the same database.", "",
         "| move | operators | moves | " + ("accepted before | of those, executed | " if has_before else "") + "accepted now | of those, executed | rejected now, executed |",
         "|---|---|---|" + ("---|---|" if has_before else "") + "---|---|---|"]

    def row(name: str, what: str, rs: list[dict]) -> str:
        acc = [r for r in rs if r["verifier"] == "accepted"]
        rej = [r for r in rs if r["verifier"] == "rejected"]
        cells = [name, what, str(len(rs))]
        if has_before:
            b = [r for r in rs if r.get("before") == "accepted"]
            cells += [str(len(b)), outcome(b)]
        return "| " + " | ".join(cells + [str(len(acc)), outcome(acc), outcome(rej)]) + " |"
    for key in sorted({(r["move"], r["what"]) for r in recs}):
        L.append(row(key[0], key[1], [r for r in recs if (r["move"], r["what"]) == key]))
    L.append(row("**all**", "", recs))
    holes = [r for r in executed if r["verifier"] == "accepted" and r["exec"] != "same"]
    L += ["", f"Accepted by the verifier and not the same output (holes): {len(holes)}"] + [f"- q{r['q']} {r['move']} {r['what']} {r['op']}: {r['exec']}" for r in holes[:40]]
    if has_before:
        b = [r for r in executed if r.get("before") == "accepted" and r["exec"] != "same"]
        wrong = [r for r in b if r["exec"] == "differs"]
        L += ["", f"Accepted by the older verifier and not the same output: {len(b)} ({len(wrong)} with a different output, {len(b) - len(wrong)} fail: "
                  f"{dict(Counter(r['exec'] for r in b if r['exec'] != 'differs'))}); queries with a different output: "
                  + ", ".join(sorted({r['q'] for r in wrong}, key=ldb.qkey))]
        L += [f"- q{r['q']} {r['move']} {r['what']} {r['op']}" for r in wrong[:40]]
    cons = [r for r in executed if r["verifier"] == "rejected" and r["exec"] == "same"]
    L += ["", f"Rejected and the same output on this database: {len(cons)} ({dict(Counter(r['move'] + ' ' + r['what'] for r in cons).most_common(12))})"]
    (work / "summary.md").write_text("\n".join(L) + "\n")
    (work / "summary.json").write_text(json.dumps({
        "moves": len(recs), "executed": len(executed), "accepted": sum(r["verifier"] == "accepted" for r in recs),
        "holes": len(holes), "rejected_same": len(cons),
        "before_accepted": sum(r.get("before") == "accepted" for r in recs),
        "before_differs": sum(r.get("before") == "accepted" and r.get("exec") == "differs" for r in recs),
        "before_fails": sum(r.get("before") == "accepted" and r.get("exec") not in (None, "same", "differs") for r in recs)}, indent=1))
    print("\n".join(L))


if __name__ == "__main__":
    if len(sys.argv) >= 4 and sys.argv[1] == "--summarize":
        ldb.set_workload(sys.argv[3])
        summarize(Path(sys.argv[2]), sys.argv[3])
        sys.exit(0)
    sys.exit(main())
