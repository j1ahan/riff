#!/usr/bin/env python3
"""Semantic mutants: what the structural verifier stops, against what a comparison of results stops.

A searcher that edits a plan freely (a whole module, a JSON patch on a serialized plan) can change the query. The
usual safety net is to execute the candidate and keep it only when its output equals the baseline's on the
database at hand. This script measures how tight that net is, and how tight the verifier is, on plans edited the
way a careless edit would: one small semantic change per mutant, none of them a decision.

  cmp        one comparison of a predicate flipped: lt <-> lte, gt <-> gte, eq <-> neq
  const      one constant of a predicate or expression moved: integer + 1, date + 1 day, decimal + 1 unit
  logic      one db.and <-> db.or
  aggfn      one aggregate function replaced: sum -> max, min <-> max
  joinkind   semi <-> anti, groupjoin inner <-> outer
  nullseq    nulls_equal of a join set (NULL = NULL matches)
  sortdir    one sort key asc <-> desc
  limit      the row count of a top-k / limit + 1
  dropfilter one dbq.filter removed (its consumers read its input)

(The restrictions pushed into a scan are not mutated: they live in the scan's binary `datasource`, the readable
`pushdown` list only orders them.) Every mutant goes through dbq-opt (a mutant that is no longer a module is
dropped), then
  verifier   struct_verify.verify(start, mutant): `rejected`, or `ACCEPTED` (a hole in the verifier)
  execution  on each database of --exec, verifier bypassed: `killed` (the plan fails, or its output differs from
             the output of the unmutated plan on the same database) or `survives` (the same output: on this
             database a check of results lets the mutant through). The comparison is exact on the printed rows
             (numbers to 12 significant digits; as a set when the query has no ORDER BY), i.e. stricter than the
             tolerance the DuckDB comparison of the other scripts needs.

    python proto/mutants.py --workload tpch10 --plans proto/runs/device/local_tpch10 --exec tpch10 tpch [--n 40]
    python proto/mutants.py --workload job --plans proto/runs/device/local_job --exec job --n 12

--exec lists the workloads whose database executes the mutants (same schema as --workload: the plan of TPC-H SF10 on
the SF1 data is the "found at a small scale, used at a large one" case). Output: proto/runs/mutants_<tag>/
{mutants.jsonl, summary.md, summary.json}.
"""
from __future__ import annotations

import argparse
import datetime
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
from fuzz_decisions import MemGuard, start_plan  # noqa: E402

RUNS = Path(__file__).resolve().parent / "runs"
_CMP = {"lt": "lte", "lte": "lt", "gt": "gte", "gte": "gt", "eq": "neq", "neq": "eq"}
_AGG = {"sum": "max", "min": "max", "max": "min"}


def _sub_nth(text: str, pat: re.Pattern, k: int, repl) -> str | None:
    ms = list(pat.finditer(text))
    if k >= len(ms):
        return None
    m = ms[k]
    new = repl(m)
    return None if new is None or new == m.group(0) else text[: m.start()] + new + text[m.end():]


def _const(m: re.Match) -> str | None:
    v = m.group(1)
    if re.fullmatch(r"-?\d+", v):
        return m.group(0).replace(v, str(int(v) + 1), 1)
    d = re.fullmatch(r'"(\d{4}-\d{2}-\d{2})"', v)
    if d:
        nd = datetime.date.fromisoformat(d.group(1)) + datetime.timedelta(days=1)
        return m.group(0).replace(d.group(1), nd.isoformat(), 1)
    f = re.fullmatch(r'"(-?\d+)\.(\d+)"', v)
    if f:
        frac = str(int(f.group(2)) + 1).zfill(len(f.group(2)))
        if len(frac) > len(f.group(2)):
            return None
        return m.group(0).replace(f"{f.group(1)}.{f.group(2)}", f"{f.group(1)}.{frac}", 1)
    return None


_P_CMP = re.compile(r"db\.compare (lt|lte|gt|gte|eq|neq)\b")
_P_CONST = re.compile(r"db\.constant\((-?\d+|\"[^\"]*\")(?= : | *\))")
_P_LOGIC = re.compile(r"db\.(and|or)\b")
_P_AGG = re.compile(r"relalg\.aggrfn (sum|min|max)\b")
_P_SORT = re.compile(r"\b(asc|desc)\b")
_P_LIMIT = re.compile(r"(dbq\.(?:topk|limit) )(\d+)")
_P_NE = re.compile(r"nulls_equal = \[([^\]]*)\]")


def sites(ir: str) -> list[tuple[str, str, int]]:
    """Every (kind, operator result, occurrence) a mutation applies to."""
    out = []
    for op in sv.parse(ir):
        if op.kind in ("table", "result") or not op.results:
            continue
        r, head, body = op.results[0], op.text.splitlines()[0], "\n".join(op.text.splitlines()[1:])
        out += [("cmp", r, k) for k in range(len(_P_CMP.findall(body)))]
        out += [("const", r, k) for k, m in enumerate(_P_CONST.finditer(body)) if _const(m)]
        out += [("logic", r, k) for k in range(len(_P_LOGIC.findall(body)))]
        if op.kind in ("aggregate", "groupjoin"):
            out += [("aggfn", r, k) for k in range(len(_P_AGG.findall(body)))]
        if op.kind == "join" and op.join_kind in ("semi", "anti"):
            out.append(("joinkind", r, 0))
        if op.kind == "groupjoin" and re.search(r"behavior = (inner|outer)", head):
            out.append(("joinkind", r, 0))
        if op.kind in ("join", "groupjoin") and _P_NE.search(op.text) and (op.keys and op.keys[0] or op.kind == "groupjoin"):
            out.append(("nullseq", r, 0))
        if op.kind in ("sort", "topk"):
            out += [("sortdir", r, k) for k in range(len(_P_SORT.findall(head)))]
        if op.kind in ("topk", "limit") and _P_LIMIT.search(head):
            out.append(("limit", r, 0))
        if op.kind == "filter":
            out.append(("dropfilter", r, 0))
    return out


def mutate(ir: str, kind: str, res: str, k: int) -> str | None:
    ops = {op.results[0]: op for op in sv.parse(ir) if op.results}
    op = ops[res]
    lines = op.text.splitlines()
    head, body = lines[0], "\n".join(lines[1:])
    new = None
    if kind == "cmp":
        b = _sub_nth(body, _P_CMP, k, lambda m: f"db.compare {_CMP[m.group(1)]}")
        new = None if b is None else head + "\n" + b
    elif kind == "const":
        cands = [i for i, m in enumerate(_P_CONST.finditer(body)) if _const(m)]
        b = _sub_nth(body, _P_CONST, cands[k], _const) if k < len(cands) else None
        new = None if b is None else head + "\n" + b
    elif kind == "logic":
        b = _sub_nth(body, _P_LOGIC, k, lambda m: "db.or" if m.group(1) == "and" else "db.and")
        new = None if b is None else head + "\n" + b
    elif kind == "aggfn":
        b = _sub_nth(body, _P_AGG, k, lambda m: f"relalg.aggrfn {_AGG[m.group(1)]}")
        new = None if b is None else head + "\n" + b
    elif kind == "joinkind":
        if op.kind == "join":
            h = re.sub(r"dbq\.join (semi|anti)", lambda m: "dbq.join " + ("anti" if m.group(1) == "semi" else "semi"), head, count=1)
        else:
            h = re.sub(r"behavior = (inner|outer)", lambda m: "behavior = " + ("outer" if m.group(1) == "inner" else "inner"), head, count=1)
        new = h + ("\n" + body if body else "")
    elif kind == "nullseq":
        new = _P_NE.sub(lambda m: "nulls_equal = [" + re.sub(r"\b0\b", "1", m.group(1)) + "]", op.text, count=1)
    elif kind == "sortdir":
        h = _sub_nth(head, _P_SORT, k, lambda m: "asc" if m.group(1) == "desc" else "desc")
        new = None if h is None else h + ("\n" + body if body else "")
    elif kind == "limit":
        h = _P_LIMIT.sub(lambda m: m.group(1) + str(int(m.group(2)) + 1), head, count=1)
        new = h + ("\n" + body if body else "")
    elif kind == "dropfilter":
        if ir.count(op.text) != 1 or not op.operands:
            return None
        rest = ir.replace(op.text + "\n", "", 1)
        return re.sub(rf"(?<![\w#]){re.escape(res)}(?![\w#])", op.operands[0], rest)
    if new is None or new == op.text or ir.count(op.text) != 1:
        return None
    return ir.replace(op.text, new, 1)


def canon(rows: list[list[str]], ordered: bool, keys: list[int] | None = None) -> list[tuple]:
    """Printed rows for an exact comparison: numbers to 12 significant digits, a set when the query has no order. With
    the indices of the ORDER BY columns (reference.order_keys), each run of rows that are equal on all of them is sorted:
    such rows may come in any order (as reference.compare treats them), e.g. a ROLLUP subtotal and a group whose key is
    NULL, both ordered by that key."""
    from decimal import Decimal, InvalidOperation
    out = []
    for row in rows:
        cells = []
        for v in row:
            try:
                cells.append(f"{Decimal(str(v)):.11e}")
            except (InvalidOperation, ValueError):
                cells.append(str(v))
        out.append(tuple(cells))
    if not ordered:
        return sorted(out)
    if not keys:
        return out
    res, i = [], 0
    key = lambda row: tuple(row[c] for c in keys if c < len(row))  # noqa: E731
    while i < len(out):
        j = i
        while j < len(out) and key(out[j]) == key(out[i]):
            j += 1
        res.extend(sorted(out[i:j]))
        i = j
    return res


def run_rows(nat: Native, ir: str, timeout: float) -> tuple[str, list | None]:
    """-> ("ok", rows) or (why it failed, None)."""
    try:
        nat.prepare(ir)
    except (RuntimeError, NotImplementedError) as e:
        return "fails: " + str(e)[:80], None
    t0 = time.time()
    with MemGuard(lambda: nat.server.proc.pid if nat.server.proc is not None and nat.server.proc.poll() is None else None) as g:
        r = nat.server.run(ir, timeout=timeout)
    if not r.ok:
        err = str((r.stats or {}).get("error") or r.stderr or "")
        if g.tripped:
            return "memory", None
        if r.returncode == -1:
            return ("timeout" if time.time() - t0 >= timeout - 1 else "crash"), None
        return "fails: " + err.strip().splitlines()[-1][:80] if err.strip() else "fails", None
    return "ok", r.rows


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", required=True, choices=list(ldb.WORKLOADS))
    ap.add_argument("--plans", type=Path, default=None)
    ap.add_argument("--exec", nargs="+", default=None, help="workloads whose database executes the mutants (default: --workload)")
    ap.add_argument("--queries", nargs="*", default=None)
    ap.add_argument("--n", type=int, default=40, help="mutants per query (sampled over kinds, then sites)")
    ap.add_argument("--parallelism", default="16")
    ap.add_argument("--timeout", type=float, default=60.0)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--tag", default=None)
    ap.add_argument("--reuse", action="store_true", help="do not generate: execute the mutants on file (mutants.jsonl, starts.json of the "
                    "tag) on the databases of --exec that they have not seen, e.g. the same mutants at another scale factor on another machine")
    ap.add_argument("--forget", action="store_true", help="with --reuse: drop the executions on file first (another machine executes all of --exec itself)")
    ap.add_argument("--no-exec", action="store_true", help="generate and judge only; another machine executes (--reuse --forget)")
    args = ap.parse_args()
    execs = [] if args.no_exec else (args.exec or [args.workload])
    work = RUNS / f"mutants_{args.tag or args.workload}"
    work.mkdir(parents=True, exist_ok=True)
    ldb.set_workload(args.workload)
    qs = args.queries or ldb.all_queries()

    # ---- generate ----
    muts = []
    starts: dict[str, str] = {}
    if args.reuse:
        muts = [json.loads(line) for line in (work / "mutants.jsonl").read_text().splitlines()]
        starts = json.loads((work / "starts.json").read_text())
        if args.forget:
            for m in muts:
                m["exec"] = {}
        execs = [w for w in execs if any(w not in m["exec"] for m in muts)]
        qs = []
        print(f"reusing {len(muts)} mutants of {work.name}; to execute on: {execs}", flush=True)
    for q in qs:
        try:
            ok, start = dbir_loop.reprint_dbq(start_plan(q, args.workload, args.plans, args.parallelism))
        except (FileNotFoundError, RuntimeError) as e:
            print(f"q{q}: {e}", flush=True)
            continue
        if not ok:
            continue
        rng = random.Random(f"{args.seed}:{args.workload}:{q}")
        by_kind: dict[str, list] = {}
        for s in sites(start):
            by_kind.setdefault(s[0], []).append(s)
        for v in by_kind.values():
            rng.shuffle(v)
        picked, kinds = [], sorted(by_kind)
        while kinds and len(picked) < args.n:      # round-robin over the kinds, so that rare kinds are not drowned
            for kd in list(kinds):
                if by_kind[kd]:
                    picked.append(by_kind[kd].pop())
                else:
                    kinds.remove(kd)
                if len(picked) >= args.n:
                    break
        made = 0
        for kind, res, k in picked:
            m = mutate(start, kind, res, k)
            if m is None:
                continue
            ok, m2 = dbir_loop.reprint_dbq(m)
            if not ok:
                continue                        # not a module any more: nothing to verify or execute
            problems = judge.problems(start, m2)
            starts[q] = start
            muts.append({"q": q, "kind": kind, "op": res, "k": k, "ir": m2, "verifier": "rejected" if problems else "ACCEPTED",
                         "problem": problems[0][:160] if problems else "", "exec": {}})
            made += 1
        print(f"q{q}: {made} mutants ({dict(Counter(m['kind'] for m in muts if m['q'] == q))})", flush=True)

    if not args.reuse:
        (work / "starts.json").write_text(json.dumps(starts))
        if not execs:           # --no-exec: the mutants are written here, executed elsewhere
            with open(work / "mutants.jsonl", "w") as f:
                for m in muts:
                    f.write(json.dumps(m) + "\n")
    # ---- execute on every database ----
    # the query texts of --workload: the mutants are plans of its queries, and a database of another scale factor of the
    # same schema (TPC-H, TPC-DS) may list fewer queries of its own
    qtext = {q: ldb.query_path(q).read_text() for q in starts}
    for wl in execs:
        ldb.set_workload(wl)
        base: dict[str, tuple] = {}
        t0 = time.time()
        with Native(args.parallelism) as nat:
            for i, m in enumerate(muts):
                q = m["q"]
                if q not in base:   # the unmutated plan on this database, twice: its output must be reproducible and DuckDB's
                    ordered = reference.has_order_by(qtext[q])
                    cols, ref = reference.duck_rows(qtext[q])
                    keys = reference.order_keys(qtext[q], cols) if ordered else None
                    how, rows = run_rows(nat, starts[q], args.timeout)
                    how2, rows2 = run_rows(nat, starts[q], args.timeout)
                    stable = rows is not None and rows2 is not None and canon(rows, ordered, keys) == canon(rows2, ordered, keys)
                    if stable:
                        stable = reference.compare(rows, ref, ordered, order_keys=keys)[0]
                    base[q] = (canon(rows, ordered, keys) if stable else None, ordered, keys)
                    if not stable:
                        print(f"  {wl} q{q}: the start plan fails, is wrong or is not reproducible here ({how}, {how2}): its mutants are not executed", flush=True)
                ref, ordered, keys = base[q]
                if ref is None:
                    continue
                how, rows = run_rows(nat, m["ir"], args.timeout)
                if rows is None:
                    m["exec"][wl] = {"outcome": "killed", "how": how.split(":")[0]}
                else:
                    same = canon(rows, ordered, keys) == ref
                    m["exec"][wl] = {"outcome": "survives" if same else "killed", "how": "same output" if same else "output differs"}
                if (i + 1) % 100 == 0:
                    print(f"  {wl}: {i + 1}/{len(muts)} executed [{time.time() - t0:.0f} s]", flush=True)
        with open(work / "mutants.jsonl", "w") as f:
            for m in muts:
                f.write(json.dumps(m) + "\n")
    if not execs and not any(m["exec"] for m in muts):     # --no-exec: nothing to summarize yet
        rej = sum(m["verifier"] == "rejected" for m in muts)
        print(f"{len(muts)} mutants over {len({m['q'] for m in muts})} queries written to {work.name}; the gate rejects {rej}; "
              f"by kind {dict(Counter(m['kind'] for m in muts))}", flush=True)
        return 0
    summarize(work, args.workload, sorted({w for m in muts for w in m["exec"]}, key=lambda w: (len(w), w)) or execs)
    return 0


def summarize(work: Path, workload: str, execs: list[str]) -> None:
    muts = [json.loads(line) for line in (work / "mutants.jsonl").read_text().splitlines()]
    kinds = sorted({m["kind"] for m in muts})
    L = [f"# Semantic mutants of the optimizer plans of {ldb.WORKLOADS[workload]['label']}: {len(muts)} mutants over {len({m['q'] for m in muts})} queries", "",
         "One semantic change per mutant (not a decision). `verifier`: struct_verify against the start plan. `survives`: executed with the verifier",
         "bypassed, the output equals the unmutated plan's on that database (exact), so a check of results alone lets the mutant through.", "",
         "| kind | mutants | verifier rejects | " + " | ".join(f"survive on {ldb.WORKLOADS[w]['label']}" for w in execs) + " |", "|---|---|---|" + "---|" * len(execs)]

    def row(name, ms):
        if not ms:
            return None
        rej = sum(m["verifier"] == "rejected" for m in ms)
        cells = []
        for w in execs:
            ex = [m for m in ms if w in m["exec"]]
            s = sum(m["exec"][w]["outcome"] == "survives" for m in ex)
            cells.append(f"{s} of {len(ex)} ({100 * s / max(1, len(ex)):.0f}%)")
        return f"| {name} | {len(ms)} | {rej} ({100 * rej / len(ms):.0f}%) | " + " | ".join(cells) + " |"
    for kd in kinds:
        L.append(row(kd, [m for m in muts if m["kind"] == kd]))
    L.append(row("**all**", muts))
    acc = [m for m in muts if m["verifier"] == "ACCEPTED"]
    L += ["", f"Verifier holes (mutants it accepts): {len(acc)}"] + [f"- q{m['q']} {m['kind']} on {m['op']}" for m in acc[:30]]
    if len(execs) >= 2:
        a, b = execs[0], execs[1]
        only_b = [m for m in muts if m["exec"].get(b, {}).get("outcome") == "survives" and m["exec"].get(a, {}).get("outcome") == "killed"]
        both = [m for m in muts if all(m["exec"].get(w, {}).get("outcome") == "survives" for w in (a, b))]
        L += ["", f"Survive on {ldb.WORKLOADS[b]['label']} and are killed on {ldb.WORKLOADS[a]['label']} (accepted by a result check at the one scale, "
                  f"wrong at the other): {len(only_b)} of {len(muts)} ({dict(Counter(m['kind'] for m in only_b))}); survive on both: {len(both)}"]
    per_q = Counter()
    tot_q = Counter()
    for m in muts:
        tot_q[m["q"]] += 1
        per_q[m["q"]] += m["exec"].get(execs[0], {}).get("outcome") == "survives"
    L += ["", f"Survivors per query on {ldb.WORKLOADS[execs[0]]['label']} (survive / mutants): "
          + ", ".join(f"{q} {per_q[q]}/{tot_q[q]}" for q in sorted(tot_q, key=ldb.qkey) if per_q[q])]
    how = Counter(m["exec"].get(execs[0], {}).get("how") for m in muts if m["exec"].get(execs[0], {}).get("outcome") == "killed")
    L += ["", f"How the killed ones die on {ldb.WORKLOADS[execs[0]]['label']}: {dict(how)}"]
    (work / "summary.md").write_text("\n".join(x for x in L if x is not None) + "\n")
    (work / "summary.json").write_text(json.dumps({"mutants": len(muts), "rejected": sum(m["verifier"] == "rejected" for m in muts),
                                                    "survive": {w: sum(m["exec"].get(w, {}).get("outcome") == "survives" for m in muts) for w in execs}}, indent=1))
    print("\n".join(x for x in L if x is not None))


if __name__ == "__main__":
    if len(sys.argv) >= 4 and sys.argv[1] == "--summarize":
        summarize(Path(sys.argv[2]), sys.argv[3], sys.argv[4:] or [sys.argv[3]])
        sys.exit(0)
    sys.exit(main())
