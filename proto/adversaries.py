#!/usr/bin/env python3
"""Constructed adversaries for the audit of the gate (proto/gate_audit.py): plans written to hit the decisions of the
translator and the rules of the check that the recorded mutants (mutants.py) and moves (moves.py) do not reach.

A first audit of the gate left 16 of 36 mutants of the translator alive and five rules
(3, 5, 6, 7, workers) with no wrong plan for which they are the only barrier. Most of that was the oracle, not the
gate: the recorded mutants edit only the regions of operators (never a scan's restrictions or the result's columns),
and the moves never permute a composite key or name a key from the wrong side. The kinds below fill those holes.

  kind         what is changed                                                         truth
  resultswap   two result columns of the same type trade places                        wrong, by construction
  restrconst   a string constant of a scan's restriction, in the datasource and in     wrong, by construction
               `pushdown` alike (the scan filters on another value)
  restrtext    the same constant in `pushdown` only (the datasource keeps the old one) by execution
  restrdrop    one entry of `pushdown` removed                                         by execution
  keyorder     the pairs of a composite key (and their NULL flags) in reverse order    by execution (expected: same)
  keysides     the two columns of one key pair trade sides, operands untouched         by execution
  workers1     the result asks for one worker thread                                   by execution
  bypass       the consumer of a filter reads the filter's operand; the filter stays   wrong, by construction
               in the plan, read by nothing (rule 4, "never"; the plan without the filter)
  reread       a join reads its left operand twice, its right operand never (rule 4)   by execution
  alias        one of two scans of a table takes the other's column scope (rule 6)     by execution
  nullflag     the NULL flag of an inner join's key set to 1, over a start plan        wrong, by construction
               written by hand: the optimizer's plan without the IS NOT NULL            (the hand-written start must
               restrictions it pushes below the join, so that the key is nullable       return the reference result)
`by execution`: with the check bypassed, on the workload's database, exactly as moves.py: `same` (a right pair),
`differs`, `crash`, or `fails` (the engine's lowering refuses the plan). `by construction`: the candidate computes
another query; it is executed too, and whether its output differs on this database is recorded, not used.

    python proto/adversaries.py --workload job [--n 2] [--queries 1a 2b]      starts: proto/runs/moves_<workload>/starts.json

Output: proto/runs/adversaries_<workload>/{adv.jsonl, starts.json, summary.json}.
"""
from __future__ import annotations

import argparse
import json
import random
import re
import struct
import sys
import time
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import dbir_loop  # noqa: E402
import ldb  # noqa: E402
import reference  # noqa: E402
import struct_verify as sv  # noqa: E402
from device.native import Native  # noqa: E402
from moves import rename, set_operands  # noqa: E402
from mutants import canon, run_rows  # noqa: E402

RUNS = Path(__file__).resolve().parent / "runs"
BY_CONSTRUCTION = ("resultswap", "restrconst", "bypass", "nullflag")
EMPTY_DATASOURCE = "0000FEFF000000000000000000000000FFFF0000"
_STR = r'"(?:[^"\\]|\\.)*"'
_PUSH = re.compile(rf"pushdown = \[({_STR}(?:, {_STR})*)\], ")
_ON = re.compile(r" on \[([^\]]*)\] = \[([^\]]*)\]")
_NE = re.compile(r"nulls_equal = \[([^\]]*)\]")
_RESULT = re.compile(r"^(\s*dbq\.result %\d+(?:#\d+)? \[)([^\]]*)(\] => \[[^\]]*\] : !subop\.local_table<\[)(.*)(\], \[[^\]]*\]> \{)([^}]*)(\})\s*$", re.M)


def _split_top(s: str) -> list[str]:
    out, depth, cur = [], 0, ""
    for ch in s:
        depth += (ch in "<[({") - (ch in ">])}")
        if ch == "," and depth == 0:
            out.append(cur.strip())
            cur = ""
        else:
            cur += ch
    return out + [cur.strip()] if cur.strip() else out


def _edit(ir: str, op: sv.Op, new: str) -> str | None:
    return None if new == op.text or ir.count(op.text) != 1 else ir.replace(op.text, new, 1)


def adversaries(ir: str) -> list[dict]:
    ops = sv.parse(ir)
    uses = Counter(v for o in ops for v in o.operands)
    out: list[dict] = []

    def add(kind: str, what: str, op: str, new: str | None) -> None:
        if new and new != ir:
            out.append({"kind": kind, "what": what, "op": op, "ir": new})

    # the result: two columns of one type trade places; one worker thread
    m = _RESULT.search(ir)
    if m:
        cols, types = [c.strip() for c in m.group(2).split(",")], [t.split(" : ", 1)[-1] for t in _split_top(m.group(4))]
        pair = next(((i, j) for i in range(len(cols)) for j in range(i + 1, len(cols))
                     if len(types) == len(cols) and types[i] == types[j] and cols[i] != cols[j]), None)
        if pair:
            i, j = pair
            cols[i], cols[j] = cols[j], cols[i]
            add("resultswap", f"columns {i + 1} and {j + 1}", "result", ir[:m.start(2)] + ",".join(cols) + ir[m.end(2):])
        attrs = re.sub(r",?\s*workers = \d+ : i64", "", m.group(6)).strip()
        add("workers1", "workers = 1", "result", ir[:m.start(6)] + attrs + ", workers = 1 : i64" + ir[m.end(6):])

    scopes: dict[str, list[str]] = {}
    for o in ops:
        r = o.results[0] if o.results else "?"
        head = o.text.splitlines()[0]
        if o.kind == "scan":
            t, s = re.search(r'table_identifier = "([^"]+)"', head), re.search(r"=> @([\w$]+)::@", head)
            if t and s:
                scopes.setdefault(t.group(1), []).append(s.group(1))
            p, d = _PUSH.search(head), re.search(r'datasource: "([0-9A-Fa-f]+)"', head)
            if p:
                entries = re.findall(_STR, p.group(1))
                for k, e in enumerate(entries):
                    c = re.search(r"'([^']{2,})'", e)
                    if c:
                        old = c.group(1)
                        new = old[:-1] + ("x" if old[-1] != "x" else "y")
                        e2 = e.replace(f"'{old}'", f"'{new}'", 1)
                        text = head.replace(e, e2, 1)
                        add("restrtext", f"restriction {k + 1}: '{old[:20]}' -> '{new[:20]}' in pushdown only", r, _edit(ir, o, text))
                        hx, hn = old.encode().hex().upper(), new.encode().hex().upper()
                        if d and d.group(1).upper().count(hx) == 1 and d.group(1).upper().index(hx) % 2 == 0:
                            add("restrconst", f"restriction {k + 1}: '{old[:20]}' -> '{new[:20]}'", r,
                                _edit(ir, o, text.replace(d.group(1), d.group(1).upper().replace(hx, hn), 1)))
                    else:
                        n = list(re.finditer(r"(?<![\w.])\d+(?![\w.])", e))
                        if n:
                            e2 = e[:n[-1].start()] + str(int(n[-1].group(0)) + 1) + e[n[-1].end():]
                            add("restrtext", f"restriction {k + 1}: {e[1:41]} -> {e2[1:41]} in pushdown only", r, _edit(ir, o, head.replace(e, e2, 1)))
                for k in range(len(entries)):
                    rest = entries[:k] + entries[k + 1:]
                    text = head.replace(p.group(0), f"pushdown = [{', '.join(rest)}], " if rest else "", 1)
                    add("restrdrop", f"restriction {k + 1} of {len(entries)} left out of pushdown", r, _edit(ir, o, text))
        if o.kind == "join":
            on, ne = _ON.search(head), _NE.search(o.text)
            if on:
                left, right = ([c.strip() for c in g.split(",") if c.strip()] for g in on.groups())
                if len(left) == len(right) >= 2 and ne:
                    flags = [f.strip() for f in ne.group(1).split(",")]
                    if len(flags) == len(left):
                        h = head.replace(on.group(0), f" on [{','.join(reversed(left))}] = [{','.join(reversed(right))}]", 1)
                        text = "\n".join([h] + o.text.splitlines()[1:]).replace(ne.group(0), f"nulls_equal = [{', '.join(reversed(flags))}]", 1)
                        add("keyorder", f"{len(left)} key pairs reversed", r, _edit(ir, o, text))
                if left and len(left) == len(right):
                    l2, r2 = [right[0]] + left[1:], [left[0]] + right[1:]
                    h = head.replace(on.group(0), f" on [{','.join(l2)}] = [{','.join(r2)}]", 1)
                    add("keysides", f"{o.join_kind}: {left[0]} and {right[0]} trade sides", r, _edit(ir, o, "\n".join([h] + o.text.splitlines()[1:])))
            if o.join_kind == "inner" and len(o.operands) == 2 and o.operands[0] != o.operands[1]:
                add("reread", "the left operand read twice", r, _edit(ir, o, set_operands(o.text, {1: o.operands[0]})))
        if o.kind == "filter" and len(o.results) == 1 and len(o.operands) == 1 and uses[r] == 1 and ir.count(o.text) == 1:
            rest = rename(ir.replace(o.text, "\x00", 1), r, o.operands[0])
            add("bypass", "the filter is read by nothing", r, rest.replace("\x00", o.text, 1))
    for t, ss in scopes.items():
        if len(set(ss)) >= 2:
            a, b = sorted(set(ss))[:2]
            add("alias", f"table {t}: scope {b} written as {a}", f"@{b}", re.sub(rf"@{re.escape(b)}::@", f"@{a}::@", ir))
    return out


_COLS = re.compile(r"[\w$]+ => @([\w$]+)::@([\w$]+)\(\{type = ([^}]*)\}\)")
_ROWS = re.compile(r"\brows = ([-+.\w]+) : f64")
MOVABLE = ("scan", "filter", "map", "crossproduct")


def _rows(head: str) -> float | None:
    m = _ROWS.search(head)
    if not m:
        return None
    v = m.group(1)
    return struct.unpack(">d", bytes.fromhex(v[2:]))[0] if v.startswith("0x") else float(v)


def single_rule(ir: str, small: float = 100.0) -> list[dict]:
    """Wrong plans that break one rule only (the ablation of the rules: a rule is needed if some wrong plan passes
    without it and no other rule stops it).

      keycol   rule 2: one column of an inner join key replaced by another column of the same scan and type, the
               scan reached from that side of the join through movable operators only (so the column is available:
               rule 5 holds; names, signatures and boundaries are those of the start plan)       by execution
      dupscan  rule 6: a scan without restrictions of at most `small` rows, scanned a second time under the same
               scope and joined to the first by a cross product (each row repeated once per row of the table; the
               restrictions, keys and signatures of the region are unchanged)                     by execution
    """
    ops = sv.parse(ir)
    by_res = {o.results[0]: o for o in ops if o.results}
    uses = Counter(v for o in ops for v in o.operands)
    out: list[dict] = []
    scans = {}                                   # scope -> (op, {column: type})
    for o in ops:
        if o.kind == "scan":
            head = o.text.splitlines()[0]
            cols = {}
            for scope, col, ty in _COLS.findall(head):
                cols[col] = ty
                scans.setdefault(scope, (o, cols))

    def reaches(v: str, target: sv.Op) -> bool:
        o = by_res.get(v)
        if o is None:
            return False
        if o is target:
            return True
        if not (o.kind in MOVABLE or (o.kind == "join" and o.join_kind == "inner")):
            return False
        return any(reaches(x, target) for x in o.operands)

    for o in ops:
        r = o.results[0] if o.results else "?"
        head = o.text.splitlines()[0]
        if o.kind == "join" and o.join_kind == "inner" and len(o.operands) == 2:
            on = _ON.search(head)
            if not on:
                continue
            groups = [[c.strip() for c in g.split(",") if c.strip()] for g in on.groups()]
            for side in (1, 0):
                for k, c in enumerate(groups[side]):
                    m = re.fullmatch(r"@([\w$]+)::@([\w$]+)", c)
                    if not m or m.group(1) not in scans:
                        continue
                    sop, cols = scans[m.group(1)]
                    if not reaches(o.operands[side], sop):
                        continue
                    alt = sorted(x for x, ty in cols.items() if x != m.group(2) and ty == cols.get(m.group(2)))
                    if not alt:
                        continue
                    g2 = [list(groups[0]), list(groups[1])]
                    g2[side][k] = f"@{m.group(1)}::@{alt[0]}"
                    h = head.replace(on.group(0), f" on [{','.join(g2[0])}] = [{','.join(g2[1])}]", 1)
                    new = _edit(ir, o, "\n".join([h] + o.text.splitlines()[1:]))
                    if new:
                        out.append({"kind": "keycol", "what": f"{c} -> @{m.group(1)}::@{alt[0]}", "op": r, "ir": new})
        if o.kind == "scan" and "pushdown" not in head and o.results and uses[r] == 1 and ir.count(o.text) == 1:
            n = _rows(head)
            if n is None or n > small:
                continue
            dup, cp = "%dupscan0", "%dupscancp0"
            body = o.text.split("=", 1)[1]
            extra = f"\n    {dup} ={body}\n    {cp} = dbq.crossproduct {r}, {dup}"
            rest = rename(ir.replace(o.text, "\x00", 1), r, cp)
            out.append({"kind": "dupscan", "what": f"{r} scanned again under its scope ({n:.0f} rows)", "op": r,
                        "ir": rest.replace("\x00", o.text + extra, 1)})
    return out


def dead_branch(ir: str) -> list[dict]:
    """A plan that breaks rule 4 only (the ablation of the rules, 12-13): after a scan, a map whose result nothing
    reads, dividing a non-null integer column of the scan by zero. The translator builds the model plan from the
    result, so with rule 4 off the map is not in it: names, signatures, classes and scopes are those of the start
    plan. The plan is wrong if the engine computes the map anyway (it fails); if the engine drops the unread map, the
    plan returns the reference result and is no witness.                                                by execution"""
    out = []
    for o in sv.parse(ir):
        if o.kind != "scan" or not o.results or ir.count(o.text) != 1:
            continue
        head = o.text.splitlines()[0]
        col = next(((sc, c, ty.strip()) for sc, c, ty in _COLS.findall(head) if ty.strip() in ("i32", "i64")), None)
        if col is None:
            continue
        sc, c, ty = col
        r, n = o.results[0], _rows(head) or 1.0
        dead = (f"\n    %deadmap0 = dbq.map {r} computes : [@deadmap::@z0({{type = {ty}}})] (%arg0: !tuples.tuple){{\n"
                f"      %dz0 = tuples.getcol %arg0 @{sc}::@{c} : {ty}\n"
                f"      %dz1 = db.constant(0 : {ty}) : {ty}\n"
                f"      %dz2 = db.div %dz0 : {ty}, %dz1 : {ty}\n"
                f"      tuples.return %dz2 : {ty}\n"
                f"    }} attributes {{rows = {n:e} : f64}}")
        out.append({"kind": "deadmap", "what": f"an unread map dividing @{sc}::@{c} of {r} by zero", "op": r,
                    "ir": ir.replace(o.text, o.text + dead, 1)})
    return out


def denull(ir: str) -> str | None:
    """The plan without the IS NOT NULL restrictions the optimizer pushes into a scan below an inner join: such a scan
    (all its restrictions are `<column> not null`, and the column is read by join keys only) is read whole, and its
    column is nullable again. None if the plan has no such scan."""
    changed = False
    for o in sv.parse(ir):
        head = o.text.splitlines()[0]
        p, t = _PUSH.search(head), re.search(r'table_identifier = "([^"]+)"', head)
        if o.kind != "scan" or not p or not t:
            continue
        entries = [e.strip('"') for e in re.findall(_STR, p.group(1))]
        cols = {e[:-len(" not null")] for e in entries if e.endswith(" not null")}
        if len(cols) != 1 or any(not e.endswith(" not null") for e in entries):
            continue
        c = next(iter(cols))
        d = re.search(rf"\b{re.escape(c)} => (@[\w$]+::@[\w$]+)\(\{{type = ([^}}]*)\}}\)", head)
        if not d or "nullable" in d.group(2):
            continue
        name, typ = d.group(1), d.group(2)
        reads = len(re.findall(re.escape(name) + r"(?![\w$])", ir)) - 1
        in_keys = sum(len(re.findall(re.escape(name) + r"(?![\w$])", m.group(0))) for m in _ON.finditer(ir))
        if reads != in_keys or reads == 0:
            continue
        new = head.replace(p.group(0), "", 1).replace(d.group(0), f"{c} => {name}({{type = !db.nullable<{typ}>}})", 1)
        new = re.sub(r'datasource: "[0-9A-Fa-f]+"', f'datasource: "{EMPTY_DATASOURCE}"', new, count=1)
        if ir.count(o.text) != 1:
            continue
        ir = ir.replace(o.text, "\n".join([new] + o.text.splitlines()[1:]), 1)
        decl = re.search(rf"^(\s*dbq\.table @{re.escape(t.group(1))} .*?\b{re.escape(c)} = ){re.escape(typ)}(?=[,}}])", ir, re.M)
        if decl:
            ir = ir[:decl.end(1)] + f"!db.nullable<{typ}>" + ir[decl.end():]
        changed = True
    return ir if changed else None


def nullflags(start: str) -> list[dict]:
    """Over a start plan with nullable inner-join keys: each such key pair's NULL flag set to 1."""
    out = []
    nullable = lambda c: (d := re.search(re.escape(c) + r"\(\{type = ([^}]*)\}\)", start)) is not None and "nullable" in d.group(1)  # noqa: E731
    for o in sv.parse(start):
        head = o.text.splitlines()[0]
        on, ne = _ON.search(head), _NE.search(o.text)
        if o.kind != "join" or o.join_kind != "inner" or not on or not ne:
            continue
        left, right = ([c.strip() for c in g.split(",") if c.strip()] for g in on.groups())
        flags = [f.strip() for f in ne.group(1).split(",")]
        for k, (a, b) in enumerate(zip(left, right)):
            if len(flags) == len(left) and nullable(a) and nullable(b) and flags[k].startswith("0"):
                f2 = flags[:k] + ["1" + flags[k][1:]] + flags[k + 1:]
                new = _edit(start, o, o.text.replace(ne.group(0), f"nulls_equal = [{', '.join(f2)}]", 1))
                if new:
                    out.append({"kind": "nullflag", "what": f"NULL = NULL on {a} = {b}", "op": o.results[0], "ir": new})
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", required=True, choices=list(ldb.WORKLOADS))
    ap.add_argument("--starts", type=Path, default=None, help="starts.json of a moves run (default proto/runs/moves_<workload>/starts.json)")
    ap.add_argument("--queries", nargs="*", default=None)
    ap.add_argument("--n", type=int, default=2, help="adversaries per kind and query, sampled (0: all)")
    ap.add_argument("--no-exec", action="store_true")
    ap.add_argument("--parallelism", default="16")
    ap.add_argument("--timeout", type=float, default=30.0)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--tag", default=None)
    ap.add_argument("--kinds", choices=("default", "single", "rule4"), default="default",
                    help="single: the plans that break one rule only (single_rule), for the ablation of the rules; "
                         "rule4: an unread map that fails (dead_branch)")
    args = ap.parse_args()
    work = RUNS / f"adversaries_{args.tag or args.workload}"
    work.mkdir(parents=True, exist_ok=True)
    ldb.set_workload(args.workload)
    starts = json.loads((args.starts or RUNS / f"moves_{args.workload}" / "starts.json").read_text())
    recs = []
    for q, start in starts.items():
        if args.queries and q not in args.queries:
            continue
        gen = {"default": adversaries, "single": single_rule, "rule4": dead_branch}[args.kinds]
        cand = [dict(c, start=None) for c in gen(start)]
        hand = denull(start) if args.kinds == "default" else None
        if hand:
            ok, hand = dbir_loop.reprint_dbq(hand)
            cand += [dict(c, start=hand) for c in nullflags(hand)] if ok else []
        by: dict[str, list] = {}
        for c in cand:
            by.setdefault(c["kind"], []).append(c)
        made = Counter()
        for kind, cs in by.items():
            if args.n and len(cs) > args.n:
                cs = random.Random(f"{args.seed}:{args.workload}:{q}:{kind}").sample(cs, args.n)
            for c in cs:
                ok, ir = dbir_loop.reprint_dbq(c["ir"])
                if not ok:
                    err = next((ln.split("error: ", 1)[1] for ln in ir.splitlines() if "error: " in ln), "")
                    c.update(q=q, exec="fails", how="the dialect refuses it: " + err[:140])
                else:
                    c.update(q=q, ir=ir)
                recs.append(c)
                made[kind] += 1
        print(f"q{q}: {dict(made)}", flush=True)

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
                        print(f"  q{q}: the start plan fails, is wrong or is not reproducible ({how}, {how2}): nothing of it is executed", flush=True)
                ref, ordered, keys = base[q]
                if ref is None or "exec" in r:
                    continue
                if r["start"]:               # a start plan written by hand must itself return the reference result
                    how, rows = run_rows(nat, r["start"], args.timeout)
                    r["start_exec"] = how.split(":")[0] if rows is None else ("same" if canon(rows, ordered, keys) == ref else "differs")
                how, rows = run_rows(nat, r["ir"], args.timeout)
                r["exec"] = how.split(":")[0] if rows is None else ("same" if canon(rows, ordered, keys) == ref else "differs")
                if rows is None:
                    r["how"] = how[:160]
                if (k + 1) % 100 == 0:
                    print(f"  {k + 1}/{len(recs)} executed [{time.time() - t0:.0f} s]", flush=True)
    with open(work / "adv.jsonl", "w") as f:
        for r in recs:
            f.write(json.dumps(r) + "\n")
    (work / "starts.json").write_text(json.dumps(starts))
    s = {"adversaries": len(recs), "by kind and execution": {f"{k}: {e}": n for (k, e), n in sorted(Counter((r["kind"], r.get("exec", "not executed")) for r in recs).items())}}
    (work / "summary.json").write_text(json.dumps(s, indent=1))
    print(json.dumps(s, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main())
