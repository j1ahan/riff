#!/usr/bin/env python3
"""Two audits of the gate on plans whose truth is on record. Text only: nothing is executed.

    python proto/gate_audit.py rules [--limit N]         the check with one rule switched off
    python proto/gate_audit.py translator [--limit N] [--jobs J] [--only NAME ...]   mutants of the translator
    python proto/gate_audit.py oracle                    the oracle alone: its counts
    ... --vm                                             the oracle of the vm's runs (12-08/09, below), for the paper

The oracle is every recorded pair (start plan, candidate) with a known truth:
  wrong   the candidate must be rejected: a semantic mutant (proto/runs/mutants_*; those that are equal under the
          schema are left out, `schema-equal`), a moved plan whose execution crashed or returned another result
          (proto/runs/moves_*), a random tree that returned a wrong result (proto/runs/tmp_stream_*/wrong_*.mlir), a random
          decision that crashed the engine or returned a wrong result with the check switched off (proto/runs/fuzz_*/bad),
          a constructed adversary (proto/adversaries.py, proto/runs/adversaries_*) that computes another query by
          construction, or that the engine refuses, crashes on or answers differently
  right   the candidate returned the reference result when it was executed (moves and adversaries `same`); the
          gate may still reject it (it is conservative), so the precision set is the right pairs the gate accepts
`rules`: for each rule, the wrong pairs that pass when that rule alone is switched off (`dbqablate RULE`, and the
translator's own refusal for that rule where it has one: rules 4, 5 and 6), by source and kind. A wrong pair that two
rules reject shows under neither: the count is of the plans for which the rule is the only one that stands in the way.
`translator`: each mutant is proto/lean_gate.py with one decision of the translation changed (MUTANTS below: a column
handed up by more or fewer operators, an attribute left out of an operator's identity, a predicate that is not
compared, a flag that is not read, ...), the proven check unchanged. A mutant is *killed* if it accepts a wrong pair
or rejects a pair of the precision set; it *survives* if the oracle cannot tell it from the translator, and then
either the decision does not matter on these plans (no verdict changes at all) or the oracle is blind to it.
Output: .local/tmp/gate_audit/{oracle,rules,translator}.json (and rules_escapes.jsonl, translator_<name>.json).
"""
from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
import types
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "proto"))
RUNS, OUT = ROOT / "proto" / "runs", ROOT / ".local" / "tmp" / "gate_audit"
BIN = ROOT / "proofs" / ".lake" / "build" / "bin"
RECORD = "record_1203n"                      # the frozen record whose re-executions (proto/reexec.py) correct the truth


# ---------------------------------------------------------------------------------------------------------- the oracle
def null_equivalent(r: dict) -> bool:
    """A `nullseq` mutant on a join none of whose key pairs has
    two nullable columns is equal to the unmutated plan on every valid database."""
    ir = r["ir"]
    line = next((ln for ln in ir.splitlines() if ln.strip().startswith(r["op"] + " = dbq.join")), None)
    m = re.search(r"on \[([^\]]*)\] = \[([^\]]*)\]", line or "")
    if not m:
        return False

    def nullable(ref: str):
        d = re.search(re.escape(ref.strip()) + r"\(\{type = ([^}]*)\}\)", ir)
        return None if d is None else "nullable" in d.group(1)
    pairs = list(zip(m.group(1).split(","), m.group(2).split(",")))
    kinds = [(nullable(a), nullable(b)) for a, b in pairs]
    return bool(pairs) and all(x is not None and y is not None for x, y in kinds) and not any(x and y for x, y in kinds)


def oracle(limit: int | None = None) -> list[dict]:
    import struct_verify as sv
    dev, rows = RUNS / "device", []
    start = lambda p: sv.dedupe_columns(p.read_text())[0]   # noqa: E731
    for w, plans in (("job", "job"), ("tpch", "tpch10"), ("secedgar", "secedgar")):   # as lean_gate._validate reads them
        d, st = RUNS / f"mutants_{w}", {}
        for k, r in enumerate(map(json.loads, (d / "mutants.jsonl").read_text().splitlines())):
            if r["q"] not in st:
                p = subprocess.run([str(ROOT / "lingo-db/build/lingodb-release/dbq-opt")],
                                   input=start(dev / f"local_{plans}" / f"q{r['q']}" / "optimizer_dbq.mlir"), capture_output=True, text=True)
                st[r["q"]] = p.stdout if p.returncode == 0 else ""
            if st[r["q"]]:
                eq = r["kind"] == "nullseq" and null_equivalent(r)
                rows.append({"name": f"{d.name} q{r['q']} #{k}", "group": "mutants", "kind": r["kind"], "start": st[r["q"]], "cand": r["ir"],
                             "truth": "schema-equal" if eq else "wrong"})
    # the mutants over the small schema whose join keys are nullable (proto/runs/mutants_nullkeys): there a key on which
    # NULLs are made equal is a semantic change. Their start plans are those of moves_nullkeys, printed by dbq-opt.
    d, st0, st = RUNS / "mutants_nullkeys", json.loads((RUNS / "moves_nullkeys" / "starts.json").read_text()), {}
    for k, r in enumerate(map(json.loads, (d / "mutants.jsonl").read_text().splitlines())):
        if r["q"] in st0 and r["q"] not in st:
            p = subprocess.run([str(ROOT / "lingo-db/build/lingodb-release/dbq-opt")], input=sv.dedupe_columns(st0[r["q"]])[0], capture_output=True, text=True)
            st[r["q"]] = p.stdout if p.returncode == 0 else ""
        if st.get(r["q"]):
            eq = r["kind"] == "nullseq" and null_equivalent(r)
            rows.append({"name": f"{d.name} q{r['q']} #{k}", "group": "mutants", "kind": r["kind"] + (" (nullable keys)" if r["kind"] == "nullseq" else ""),
                         "start": st[r["q"]], "cand": r["ir"], "truth": "schema-equal" if eq else "wrong"})
    # zerodiv: queries over the nullkeys tables with a division whose divisor is zero on rows another operator
    # removes; a move that evaluates the division on those rows dies of SIGFPE (`crash`): what assumption A3 excludes
    for m in ("job", "tpch", "secedgar", "nullkeys", "nullkeys_count", "tpcds", "jcch", "zerodiv"):
        d = RUNS / f"moves_{m}"
        if not (d / "moves.jsonl").exists():
            continue
        st = json.loads((d / "starts.json").read_text())
        for k, r in enumerate(map(json.loads, (d / "moves.jsonl").read_text().splitlines())):
            ex = str(r.get("exec") or "")
            truth = "right" if ex == "same" else "wrong" if ex in ("differs", "crash") else None
            if truth:
                rows.append({"name": f"{d.name} q{r['q']} #{k}", "group": "moves", "kind": f"{r['move']} ({ex})", "start": st[r["q"]], "cand": r["ir"], "truth": truth})
    for d in sorted(RUNS.glob("adversaries_*")):      # proto/adversaries.py: truth by construction or by execution
        if not (d / "adv.jsonl").exists():
            continue
        st = json.loads((d / "starts.json").read_text())
        for k, r in enumerate(map(json.loads, (d / "adv.jsonl").read_text().splitlines())):
            ex, made = str(r.get("exec") or ""), r["kind"] in ("resultswap", "restrconst", "bypass", "nullflag")
            if r.get("start") and r.get("start_exec") != "same":   # a hand-written start plan that is not the query
                continue
            truth = "wrong" if made or ex in ("differs", "crash", "fails") else "right" if ex == "same" else None
            if truth:
                rows.append({"name": f"{d.name} q{r['q']} #{k}", "group": "constructed", "kind": f"{r['kind']} ({'made' if made else ex})",
                             "start": r.get("start") or st[r["q"]], "cand": r["ir"], "truth": truth})
    for d in sorted(RUNS.glob("tmp_stream_*")):       # the trees that returned a wrong result are kept as files
        w = d.name[len("tmp_stream_"):]
        for f in sorted(d.glob("wrong_*.mlir")):
            q = f.stem.split("_")[1]
            sp = dev / f"wide_haiku_{w}_ws" / f"q{q}" / "optimizer_dbq.mlir"   # the plans tmp_stream_check.py drew them over
            if sp.exists():
                rows.append({"name": f"{d.name} {f.name}", "group": "trees", "kind": "wrong result", "start": start(sp), "cand": f.read_text(), "truth": "wrong"})
    for d in sorted(RUNS.glob("fuzz_*")):             # random decisions executed with the check switched off: the bad
        f = d / "cases.jsonl"                         # cases (a wrong result, a crash) are kept as <n>.start.mlir, <n>.mlir
        for r in map(json.loads, f.read_text().splitlines()) if f.exists() and (d / "bad").is_dir() else ():
            n, truth = r.get("bad"), {"WRONG": "wrong", "failed:crash": "wrong"}.get(r.get("outcome"))
            sp, cp = d / "bad" / f"{n}.start.mlir", d / "bad" / f"{n}.mlir"
            if n and truth and sp.exists() and cp.exists():
                rows.append({"name": f"{d.name} #{n}", "group": "random decisions", "kind": r["outcome"].replace("failed:", "").lower() + " " + str(r.get("kinds", ""))[:40],
                             "start": sp.read_text(), "cand": cp.read_text(), "truth": truth})
    # The moves and the adversaries whose truth is by execution, executed again by proto/reexec.py (output compared
    # with the start plan's on the same database, rows that tie in an ORDER BY as a set: moves.py compares position by
    # position and reports such ties as `differs`, TPC-DS Q65). Where a re-execution is on record its verdict
    # is the truth: the pod's if there is one, else the workstation's; a pair it leaves undecided (ties at a LIMIT, a
    # timeout, a start plan that does not run) is left out.
    for host in ("exec_pod", "exec_ws"):
        f = RUNS / RECORD / host / "exec.jsonl"
        if f.exists():
            again = {v["name"]: v["exec"] for v in map(json.loads, f.read_text().splitlines())}
            kept = []
            for r in rows:
                ex = again.get(r["name"])
                if ex is None or r["group"] not in ("moves", "constructed") or r["kind"].endswith("(made)"):
                    kept.append(r)
                elif ex in ("same", "differs", "crash", "fails"):
                    kept.append(dict(r, truth="right" if ex == "same" else "wrong", kind=re.sub(r" \([^()]*\)$", f" ({ex})", r["kind"])))
            rows = kept
            break
    # Only the queries of the paper's workloads: the generators run over every query that lifts (TPC-DS: 91 at scale
    # factor 1, with mark joins, unions and windows), the paper's sets are those of the gated loops (TPC-DS 51, JCC-H
    # without Q21). The small schema with nullable keys
    # (nullkeys) is a test schema of its own and stays.
    sets, dropped = {}, Counter()
    for w, plans in (("job", "job"), ("tpch", "tpch10"), ("jcch", "jcch10"), ("secedgar", "secedgar"), ("tpcds", "tpcds10"), ("jobc", "jobc")):
        d = dev / f"ir2_haiku_{plans}_gate_e7"
        if not d.is_dir():
            raise SystemExit(f"{d}: the gated loop of {w} is not here, so the paper's queries of {w} are unknown")
        sets[w] = {x.name[1:] for x in d.glob("q*")}
    kept = []
    for r in rows:
        m = re.match(r"(?:moves|adversaries|mutants)_(\w+?) q(\w+) ", r["name"])
        if m and m.group(1) in sets and m.group(2) not in sets[m.group(1)]:
            dropped[m.group(1)] += 1
        else:
            kept.append(r)
    rows = kept
    if dropped:
        print(f"oracle: {sum(dropped.values())} pairs on queries outside the paper's workloads left out: {dict(dropped)}", file=sys.stderr)
    seen, out = set(), []
    for r in rows:
        key = hash(r["start"] + "\0" + r["cand"])
        if key not in seen:
            seen.add(key)
            out.append(r)
    if limit:                                # an even sample over sources and truths, for a test run
        by: dict = {}
        for r in out:
            by.setdefault((r["group"], r["truth"]), []).append(r)
        out = [r for rs in by.values() for r in rs[:: max(1, len(rs) * len(by) // limit)]]
    return out


VM_WORKLOADS = ("secedgar", "jobc", "tpch10", "jcch10", "job", "tpcds10")


RECHECK = [True]   # LingoDB mutants labelled as Section 6.2 counts them (recheck_lingo)
EXTRA = [False]    # nullkeys, zerodiv and fuzz_nullkeys_idx: outside the paper's six workloads, only with --with-extra


def recheck_lingo(w: str, rows: list[dict], st: dict) -> tuple[dict, set] | None:
    """The two rechecks of Section 6.2 for the LingoDB mutants of workload `w`, or None where they were not run.
    stands: mutant position -> whether its different output on the benchmark database held when the reference plan and
    the mutant were each executed twice (rows tied at a LIMIT not compared): proto/runs/dfstrict/lingo_<W>.jsonl (queries
    with a top-level LIMIT, proto/dbpb/lingo_bench_strict.py) and lingo_nolimit_<W>.jsonl (the others, lingo_bench_twice.py),
    made on the server; their records follow the mutants' order within each query, sorted by query, and carry no position,
    so they are matched by that order and checked by kind. cex: the positions whose counterexample database held in the
    strict recheck of proto/counterdb.py (counterdb_vm/<run>/recheck.jsonl `confirmed`, or found again in strict.jsonl)."""
    from collections import defaultdict
    fs = [RUNS / "dfstrict" / f"lingo_{w}.jsonl", RUNS / "dfstrict" / f"lingo_nolimit_{w}.jsonl"]
    d = RUNS / "counterdb_vm" / f"mutants_{w}_vm"
    if not (fs[1].exists() and (d / "recheck.jsonl").exists()):
        return None
    recs: dict = defaultdict(list)
    for f in fs:
        for r in map(json.loads, f.read_text().splitlines()) if f.exists() else ():
            recs[r["q"]].append(r)
    by_q: dict = defaultdict(list)
    for i, r in enumerate(rows):
        e = (r.get("exec") or {}).get(w) or {}
        if e.get("outcome") == "killed" and "differs" in str(e.get("how")) and r["q"] in st:
            by_q[r["q"]].append(i)
    if set(recs) != set(by_q):
        raise SystemExit(f"recheck of {w}: queries {sorted(set(recs) ^ set(by_q))} on one side only")
    stands = {}
    for q, idx in by_q.items():
        if len(recs[q]) != len(idx) or any(rows[i]["kind"] != x["kind"] for i, x in zip(idx, recs[q])):
            raise SystemExit(f"recheck of {w} q{q}: {len(recs[q])} records for {len(idx)} mutants, or kinds out of order")
        stands.update({i: x["stands"] is True for i, x in zip(idx, recs[q])})
    cex = {r["k"] for r in map(json.loads, (d / "recheck.jsonl").read_text().splitlines()) if r["confirmed"]}
    cex |= {r["k"] for r in map(json.loads, (d / "strict.jsonl").read_text().splitlines()) if r["found"]} if (d / "strict.jsonl").exists() else set()
    return stands, cex


def oracle_vm(limit: int | None = None) -> list[dict]:
    """The pairs of the runs made on the vm for the paper: proto/runs/{mutants,moves,adversaries}_<W>_vm
    for the six workloads and for the small schema with nullable keys (nullkeys; moves_zerodiv_vm where it exists).
    Start plans: each run's starts.json, the plans the generator worked on. Truth: as in `oracle` (a mutant is wrong
    unless it is schema-equal; a move or an adversary by its execution, or by construction), the executions being the
    vm's, done again with the comparison that takes rows tied on the ORDER BY keys as a set (proto/retie.py). Queries:
    the lists of the paper's workloads (ldb), as every engine runs them."""
    import ldb
    rows: list[dict] = []
    for w in VM_WORKLOADS + (("nullkeys", "zerodiv") if EXTRA[0] else ()):
        d = RUNS / f"mutants_{w}_vm"
        if (d / "mutants.jsonl").exists():
            st = json.loads((d / "starts.json").read_text())
            # a mutant is wrong only if a database on which its result differs is known: the benchmark
            # database (outcome `killed`) or one that proto/counterdb.py found; a survivor without one is `unknown`
            fc = RUNS / "counterdb_vm" / d.name / "results.jsonl"
            cex = {r["k"]: r["found"] for r in map(json.loads, fc.read_text().splitlines())} if fc.exists() else {}
            mrows = list(map(json.loads, (d / "mutants.jsonl").read_text().splitlines()))
            rc = recheck_lingo(w, mrows, st) if RECHECK[0] else None
            for k, r in enumerate(mrows):
                if r["q"] not in st:
                    continue
                eq = r["kind"] == "nullseq" and null_equivalent(r)
                kind = r["kind"] + (" (nullable keys)" if w == "nullkeys" and r["kind"] == "nullseq" else "")
                e = (r.get("exec") or {}).get(w) or {}
                killed = e.get("outcome") == "killed"
                fails = killed and "differs" not in str(e.get("how"))   # killed by a failure where the reference plan runs
                if rc is None:
                    wrong = killed or cex.get(k)
                else:   # a different output counts only if it held when executed twice; a counterexample only if it held
                    stands, rcex = rc
                    # a timeout is not an execution error (Section 6.1 leaves out timeouts and resource exhaustion): `unknown`
                    timeout = fails and "timeout" in str(e.get("how")).lower()
                    wrong = (stands.get(k, False) if not fails else not timeout) if killed else False
                    wrong = wrong or k in rcex
                rows.append({"name": f"{d.name} q{r['q']} #{k}", "group": "mutants", "kind": kind, "start": st[r["q"]], "cand": r["ir"],
                             "truth": "schema-equal" if eq else "wrong" if wrong else "unknown", "how": "error" if fails else "different result"})
        d = RUNS / f"moves_{w}_vm"
        if (d / "moves.jsonl").exists():
            st = json.loads((d / "starts.json").read_text())
            for k, r in enumerate(map(json.loads, (d / "moves.jsonl").read_text().splitlines())):
                ex = str(r.get("exec") or "")
                truth = "right" if ex == "same" else "wrong" if ex in ("differs", "crash") else None
                if truth and r["q"] in st:
                    rows.append({"name": f"{d.name} q{r['q']} #{k}", "group": "moves", "kind": f"{r['move']} ({ex})", "start": st[r["q"]], "cand": r["ir"], "truth": truth})
        # adversaries_<W>_vm1r: the plans that break one rule only (adversaries.py --kinds single), kept as witnesses of
        # wrong plans: one whose execution returns the reference result (a MIN that hides repeated rows) is left out
        for d in (RUNS / f"adversaries_{w}_vm", RUNS / f"adversaries_{w}_vm1r", RUNS / f"adversaries_{w}_vm4"):
            if not (d / "adv.jsonl").exists():
                continue
            st = json.loads((d / "starts.json").read_text())
            for k, r in enumerate(map(json.loads, (d / "adv.jsonl").read_text().splitlines())):
                ex, made = str(r.get("exec") or ""), r["kind"] in ("resultswap", "restrconst", "bypass", "nullflag")
                if r.get("start") and r.get("start_exec") != "same":   # a hand-written start plan that is not the query
                    continue
                if d.name.endswith(("_vm1r", "_vm4")) and ex == "same":
                    continue
                truth = "wrong" if made or ex in ("differs", "crash", "fails") else "right" if ex == "same" else None
                if made and RECHECK[0]:
                    # Section 6.1's criterion: a plan built to compute another query is incorrect only where its
                    # execution shows it (another result, or a failure where the reference plan runs); one that returned
                    # the reference result on the benchmark database, or did not finish, is `unknown`
                    truth = "wrong" if ex in ("differs", "crash", "fails") else "unknown"
                if truth and (r.get("start") or r["q"] in st):
                    rows.append({"name": f"{d.name} q{r['q']} #{k}", "group": "constructed", "kind": f"{r['kind']} ({ex if RECHECK[0] and made else 'made' if made else ex})",
                                 "start": r.get("start") or st[r["q"]], "cand": r["ir"], "truth": truth,
                                 "how": "error" if ex in ("crash", "fails") else "different result"})
    # random join trees over the plans with shared subplans (proto/tmp_stream_check.py --tag <W>_vm): every tree executed;
    # one that returned another result is wrong, one that returned the reference result is right
    for d in sorted(RUNS.glob("tmp_stream_*_vm")):
        f = d / "cases.jsonl"
        for r in map(json.loads, f.read_text().splitlines()) if f.exists() else ():
            sp, cp = d / f"start_{r['q']}.mlir", d / f"tree_{r['q']}_{r['k']}.mlir"
            truth = {"WRONG": "wrong", "correct": "right"}.get(r["outcome"])
            if truth and sp.exists() and cp.exists():
                rows.append({"name": f"{d.name} q{r['q']} #{r['k']}", "group": "trees", "kind": r["outcome"].lower(), "start": sp.read_text(),
                             "cand": cp.read_text(), "truth": truth})
    # random decisions executed with the check switched off (proto/fuzz_decisions.py --no-verifier --tag ..._vm), e.g.
    # random index joins: those that crashed the engine or returned another result are kept as bad/<n>.{start.,}mlir
    for d in sorted(RUNS.glob("fuzz_*_vm")):
        if not EXTRA[0] and not any(d.name.startswith(f"fuzz_{w}_") for w in VM_WORKLOADS):
            continue
        f = d / "cases.jsonl"
        for r in map(json.loads, f.read_text().splitlines()) if f.exists() and (d / "bad").is_dir() else ():
            n, truth = r.get("bad"), {"WRONG": "wrong", "failed:crash": "wrong"}.get(r.get("outcome"))
            sp, cp = d / "bad" / f"{n}.start.mlir", d / "bad" / f"{n}.mlir"
            if n and truth and sp.exists() and cp.exists():
                rows.append({"name": f"{d.name} #{n}", "group": "random decisions", "kind": r["outcome"].replace("failed:", "").lower() + " " + str(r.get("kinds", ""))[:40],
                             "start": sp.read_text(), "cand": cp.read_text(), "truth": truth})
    lists = {}
    for w in VM_WORKLOADS:
        ldb.set_workload(w)
        lists[w] = {str(q) for q in ldb.all_queries()}
    kept, dropped = [], Counter()
    for r in rows:
        m = re.match(r"(?:moves|adversaries|mutants|tmp_stream)_(\w+?)_vm\w* q(\w+) ", r["name"])   # (also vm1r, vm4, tmp_stream)
        if m and m.group(1) in lists and m.group(2) not in lists[m.group(1)]:
            dropped[m.group(1)] += 1
        else:
            kept.append(r)
    if dropped:
        print(f"oracle_vm: {sum(dropped.values())} pairs on queries outside the paper's lists left out: {dict(dropped)}", file=sys.stderr)
    seen, out = set(), []
    for r in kept:
        key = hash(r["start"] + "\0" + r["cand"])
        if key not in seen:
            seen.add(key)
            out.append(r)
    if limit:
        by: dict = {}
        for r in out:
            by.setdefault((r["group"], r["truth"]), []).append(r)
        out = [r for rs in by.values() for r in rs[:: max(1, len(rs) * len(by) // limit)]]
    return out


def judge(mod, pairs: list[dict]) -> list[str]:
    """accept / reject (an untranslatable plan is a reject) for every pair, by the gate made of `mod`'s translation."""
    gate = mod.Gate()
    out = ["accept" if gate.check(r["start"], r["cand"])[0] else "reject" for r in pairs]
    gate.close()
    return out


# ---------------------------------------------------------------------------------------------------------- the rules
_OWNER = '        return [found[0], col] if len(found) == 1 else _fail(f"{who} reads {col}, which {len(found)} operators below it hand up")'
_USES = "if any(uses[r] != 1 for r in self.by) or len(roots) != 1 or len(roots[0].operands) != 1:"
LEAN = ("preds", "leaves", "fences", "place", "classes", "flags", "reads", "names", "sigs", "multiset", "workers", "index",
        "names_impl", "children")   # the switches of dbqablate
# (name, the rule of the paper, the switches of dbqablate it is)
ABLATIONS = [  # the six rules of the paper first (one switch each), then finer or coarser switches and the engine rules
             ("sigs", "1 (the signatures: predicates and operators with a name; the boundaries still paired and compared)", ["sigs"]),
             ("classes", "2", ["classes"]),
             # rule 3 as the paper states it (`children`); the earlier `place` (regions compared as one) is no longer run
             ("children", "3 (the child regions not compared; every region still well formed)", ["children"]),
             ("uses", "4", []), ("reads", "5", ["reads"]),
             ("names_impl", "6 (rule 1 for the operators with a name as check implements it: inclusion and count)", ["names", "names_impl"]),
             ("names", "6 with rule 1 as a multiset (the paper's statement of rule 1)", ["names"]),
             ("preds", "1, its predicates only", ["preds"]),
             ("operators", "1 and 3 for every other operator, also below fences", ["leaves", "fences"]),
             ("fences", "below fences and on tested sides nothing compared (rules 1-3, 5, 6 there)", ["fences"]),
             ("flags", "2 (its two kinds of equality)", ["flags"]), ("workers", "engine: two workers", ["workers"]),
             ("index", "engine: index joins", ["index"])]


def lenient(off: set) -> list:
    """The translator refuses some plans before the check sees them: a column no operator below hands up (rule 5), one
    that two hand up (rule 6), a result read twice or never (rule 4). With such a rule in `off`, the translator lets the
    plan through as well (a column without a producer below its reader gets the producer it has elsewhere in the plan,
    see `anywhere`)."""
    owner = _OWNER
    if "names" in off:
        owner = owner.replace("len(found) == 1", "len(found) >= 1")
    if "reads" in off:
        owner = owner.replace("else _fail(", 'else ["?", col] if not found else _fail(')
    out = ([(_OWNER, owner)] if owner != _OWNER else []) + ([(_USES, "if len(roots) != 1 or len(roots[0].operands) != 1:")] if "uses" in off else [])
    if "reads" in off:                       # a join along a preserved side: a column neither operand hands up is a read
        out += [("                if left > 1 or (left == 1) == (col in right):", "                if left > 1 or (left == 1 and col in right):"),
                ("                reads += [self.owner(col, L, k)] if left else []", "                reads += [self.owner(col, L, k)] if left or col not in right else []")]
    return out


def anywhere(lg):
    """With rule 5 off, the translation of `lg` (whose `owner` writes `?` for a column nothing below hands up) with
    every `?` replaced by the one operator of the whole plan that hands the column up: the column then has the name it
    has in the start plan, and only the scope rule of the check (rule 5) can tell that its reader sits in the wrong place."""
    def translate(ir: str) -> dict:
        every: list = []

        class T(lg._Translation):
            def region(self, v):
                node, L = super().region(v)
                every.extend(L)
                return node, L

        def fix(x):
            if isinstance(x, list):
                if len(x) == 2 and x[0] == "?" and isinstance(x[1], str):
                    names = {n for n, hand in every if x[1] in hand}
                    return [next(iter(names)), x[1]] if len(names) == 1 else x
                return [fix(y) for y in x]
            return {k: fix(v) for k, v in x.items()} if isinstance(x, dict) else x
        return fix(T(ir).plan())
    return translate


def patched(tag: str, patches: list):
    src = (ROOT / "proto" / "lean_gate.py").read_text()
    for old, new in patches:
        if src.count(old) != 1:
            raise SystemExit(f"{tag}: a text to replace occurs {src.count(old)} times in lean_gate.py")
        src = src.replace(old, new)
    mod = types.ModuleType("lean_gate_" + re.sub(r"\W", "_", tag))
    mod.__file__ = str(ROOT / "proto" / "lean_gate.py")
    sys.modules[mod.__name__] = mod
    exec(compile(src, mod.__file__, "exec"), mod.__dict__)
    return mod


def ablated(job: tuple) -> tuple:
    """(tag, rules switched off, limit, out) -> (tag, verdict per pair, pairs translated): the translator with those
    rules' refusals off, and `dbqablate` with them off on what it gives (tag `gate`: the translator and dbqcheck as they are)."""
    tag, off, limit, OUT = job
    pairs, lg = oracle(limit), patched(tag, lenient(set(off)))
    tr = anywhere(lg) if "reads" in off else lg.translate
    lines, idx = [], []
    for i, r in enumerate(pairs):
        try:
            lines.append(json.dumps({"S": tr(r["start"]), "C": tr(r["cand"]),
                                     "SE": lg.engine_facts(r["start"]), "CE": lg.engine_facts(r["cand"])}, separators=(",", ":")))
            idx.append(i)
        except Exception:                    # noqa: BLE001  (the translator refuses it: rejected whatever the rules)
            pass
    f = OUT / f"rules_pairs_{re.sub(r'[^A-Za-z0-9]+', '_', tag)}.jsonl"
    f.write_text("".join(x + "\n" for x in lines))
    sw = ",".join(x for x in off if x in LEAN) or "none"
    got = subprocess.run([str(BIN / "dbqcheck"), str(f)] if tag == "gate" else [str(BIN / "dbqablate"), sw, str(f)],
                         capture_output=True, text=True, check=True).stdout.splitlines()
    v = ["reject"] * len(pairs)
    for i, x in zip(idx, got):
        v[i] = "accept" if x == "accept" else "reject"
    f.unlink()
    return tag, v, len(idx)


def shows(r: dict) -> str:
    """How a wrong pair shows: `error` if the candidate fails or crashes where the reference plan runs, else `different
    result` (a mutant with a database on which it differs, a plan returning other rows, one wrong by construction)."""
    k = r["kind"]
    if "how" in r:                           # the evidence recorded with the pair (oracle_vm)
        return r["how"]
    if r["group"] != "mutants" and ("(fails)" in k or "crash" in k):
        return "error"
    return "different result"


def rules(args) -> None:
    pairs = oracle(args.limit)
    everything = [x for _, _, sw in ABLATIONS for x in sw] + ["uses"]
    jobs = [("gate", [], args.limit, OUT), ("none", [], args.limit, OUT), ("nothing checked", sorted(set(everything)), args.limit, OUT),
            ("multiset", ["multiset"], args.limit, OUT)]
    for name, _, sw in ABLATIONS:
        mine = set(sw) | ({name} if name == "uses" else set())
        jobs.append((f"without {name}", sorted(mine), args.limit, OUT))
    with ProcessPoolExecutor(max_workers=args.jobs) as ex:
        res = {n: (v, k) for n, v, k in ex.map(ablated, jobs)}
    base, wrong = res["gate"][0], [r["truth"] == "wrong" for r in pairs]
    summary = {"pairs": len(pairs), "the translator accepts both plans of": res["gate"][1], "truth": dict(Counter(r["truth"] for r in pairs)),
               "by source and truth": dict(Counter(f"{r['group']}: {r['truth']}" for r in pairs).most_common()),
               "the gate's verdicts by source and truth": dict(Counter(f"{r['group']}: {r['truth']}: {v}" for r, v in zip(pairs, base)).most_common()),
               "dbqablate none = dbqcheck on every pair": res["none"][0] == base,
               "rule 1 as a multiset (the paper's statement) = dbqcheck on every pair": res["multiset"][0] == base,
               "wrong pairs the gate accepts": sum(v == "accept" and w for v, w in zip(base, wrong)),
               "right pairs the gate accepts": sum(v == "accept" and r["truth"] == "right" for v, r in zip(base, pairs)),
               "wrong pairs that pass with nothing checked": sum(v == "accept" and w for v, w in zip(res["nothing checked"][0], wrong)),
               "wrong pairs the translator refuses whatever is switched off": sum(v == "reject" and w for v, w in zip(res["nothing checked"][0], wrong)),
               "rules": {}}
    esc = []
    for name, paper, _ in ABLATIONS:
        v = res[f"without {name}"][0]
        got = [r for a, b, r in zip(base, v, pairs) if a == "reject" and b == "accept" and r["truth"] == "wrong"]
        row = {"rule of the paper": paper, "wrong pairs that pass without it": len(got), "by source": dict(Counter(r["group"] for r in got).most_common()),
               "how they show": dict(Counter(shows(r) for r in got).most_common()),
               "by source and kind": dict(Counter(f"{r['group']}: {r['kind']}" for r in got).most_common(8)),
               "pairs that pass without it, any truth": sum(a == "reject" and b == "accept" for a, b in zip(base, v))}
        summary["rules"][name] = row
        esc += [{"rule": name, "name": r["name"], "kind": r["kind"]} for r in got]
    (OUT / "rules_escapes.jsonl").write_text("".join(json.dumps(e) + "\n" for e in esc))
    (OUT / "rules.json").write_text(json.dumps(summary, indent=1))
    print(json.dumps(summary, indent=1))


# ------------------------------------------------------------------------------------------------------ the translator
# (name, what the mutant gets wrong, old text, new text): the old text occurs exactly once in proto/lean_gate.py
def _hands(kind: str, old: str, new: str) -> tuple:
    return (f"hands:{kind.replace(' ', '_')}:{new}", f"a `{kind}` hands up `{new}` instead of `{old}`", f'"{kind}": "{old}"', f'"{kind}": "{new}"')


MUTANTS = [
    # (The first audit had five mutants of HANDS entries that no line of the translator reads: filter -> defs,
    # map -> input, map -> defs, semi -> input, anti -> input. They could not change a verdict. The five below mutate
    # the lines that decide the same things.)
    ("filter:hides", "nothing below a filter can be read above it",
     '            return {"op": "filter", "p": pred, "c": c}, L\n', '            return {"op": "filter", "p": pred, "c": c}, []\n'),
    ("map:hides_defs", "the columns a map computes cannot be read above it",
     '"reads": self.owners(op, L), "c": c}, L + [(a, frozenset(op.defs))]', '"reads": self.owners(op, L), "c": c}, L'),
    ("map:hides_input", "above a map only the columns it computes can be read",
     '"reads": self.owners(op, L), "c": c}, L + [(a, frozenset(op.defs))]', '"reads": self.owners(op, L), "c": c}, [(a, frozenset(op.defs))]'),
    _hands("join semi", "left", "input+defs"), _hands("join anti", "left", "input+defs"),
    ("pjoin:keys_unchecked", "a key column of a join along a preserved side may come from either operand",
     "            if any(not any(a in hand for _, hand in L) or b not in right for a, b, _ in pairs):", "            if False:"),
    _hands("join single", "input+defs", "left"), _hands("join outer", "input+defs", "left"),
    _hands("aggregate", "groupby+defs", "input+defs"), _hands("aggregate", "groupby+defs", "defs"),
    _hands("groupjoin", "left+defs+rightkeys", "input+defs"), _hands("groupjoin", "left+defs+rightkeys", "defs"),
    _hands("sort", "input", "defs"), _hands("topk", "input", "defs"), _hands("limit", "input", "defs"),
    _hands("tmp", "input", "defs"), _hands("project", "input", "defs"),
    _hands("rename", "input+defs", "defs"), _hands("rename", "input+defs", "input"),
    ("flag:always0", "the NULL flag of a key is read as 0", "    return int(m.group(1)) != 0", "    return False"),
    ("flag:always1", "the NULL flag of a key is read as 1", "    return int(m.group(1)) != 0", "    return True"),
    ("filter:id", "a filter's predicate is not part of what it is",
     'pred = {"id": "filter:" + _h(op.identity()[0]), "reads": self.owners(op, L)}', 'pred = {"id": "filter", "reads": self.owners(op, L)}'),
    ("filter:skip", "a filter is left out of the plan",
     '            return {"op": "filter", "p": pred, "c": c}, L\n', '            return c, L\n'),
    ("filter:eq_any", "every comparison of two columns counts as an equality",
     r'elif m := re.fullmatch(r"%([\w$.]+) = db\.compare eq %([\w$.]+) : .+?, %([\w$.]+) : .+", line):',
     r'elif m := re.fullmatch(r"%([\w$.]+) = db\.compare \w+ %([\w$.]+) : .+?, %([\w$.]+) : .+", line):'),
    ("restr:id", "a scan's restrictions are not compared", '"id": "restr:" + _h(p)', '"id": "restr"'),
    ("restr:skip", "a scan's restrictions are left out", 'for p in pushdown]   # `*`: the whole stored row', 'for p in pushdown[:0]]'),
    # what an operator is: its printed text. (A mutant that changed only the `o` of a map, a pjoin or a fence changed no
    # verdict in the first run: the name `a` of such an operator carries the same hash, and names are compared.)
    ("identity:regions", "the regions of an operator (predicates, computed expressions, aggregates) are not part of what it is",
     "    def identity(self, body: bool = True, keys: bool = True)", "    def identity(self, body: bool = False, keys: bool = True)"),
    ("identity:strings", "string constants are not part of what an operator is",
     "        return self._unmask(text), pairs, pushdown", "        return text, pairs, pushdown"),
    ("identity:numbers", "numeric constants are not part of what an operator is",
     "        return self._unmask(text), pairs, pushdown", '        return re.sub(r"(?<![\\w%@#.])\\d+(?:\\.\\d+)?(?![\\w.])", "N", self._unmask(text)), pairs, pushdown'),
    ("identity:keys", "the keys of a join along a preserved side or of a group join are not part of what it is",
     'lines[0] = lines[0].replace(m.group(0), keep + (" keys " + repr(pairs) if keys else ""), 1)', "lines[0] = lines[0].replace(m.group(0), keep, 1)"),
    ("result:id", "the result's columns and the tables are not compared",
     'return {"op": "fence1", "a": "result", "o": _h(self.root.identity()[0] + "\\n" + "\\n".join(self.tables)), "c": c}',
     'return {"op": "fence1", "a": "result", "o": "result", "c": c}'),
    ("join:residual", "a join's predicate that is not a key is dropped",
     '        return {"op": "filter", "p": pred, "c": join}, Ll + Lr        # any other region: its predicate above the join',
     '        return join, Ll + Lr'),
    ("join:key_sides", "a join key may name its columns from either side",
     'keys = [[f, self.owner(a, Ll, "a left key"), self.owner(b, Lr, "a right key")] for a, b, f in pairs]',
     'keys = [[f, self.owner(a, Ll + Lr, "a left key"), self.owner(b, Ll + Lr, "a right key")] for a, b, f in pairs]'),
    ("owner:first", "a column two operators hand up is read from the first",
     'return [found[0], col] if len(found) == 1 else _fail(', 'return [found[0], col] if len(found) >= 1 else _fail('),
    ("tree:uses", "a result may be read twice or never (rule 4)",
     "if any(uses[r] != 1 for r in self.by) or len(roots) != 1 or len(roots[0].operands) != 1:", "if len(roots) != 1 or len(roots[0].operands) != 1:"),
    ("drop:join_kind", "the kind of a join along a preserved side is not part of what it is",
     'a = k.replace(" ", ":") + ":" + _h(ident)\n            hand = frozenset(op.defs)', 'ident = re.sub(r"join (semi|anti|single|outer)", "join", ident)\n            a = "join:" + _h(ident)\n            hand = frozenset(op.defs)'),
    ("pin:off", "an operator whose expression can fail on a row (a division) is taken as movable (assumption A3 unguarded)",
     'def can_fail(op: "Op") -> bool:\n', 'def can_fail(op: "Op") -> bool:\n    return False\n'),
    ("total:div", "a division counts among the operations that have a value on every row",
     'TOTAL_OPS = {"db.constant",', 'TOTAL_OPS = {"db.div", "db.mod", "db.constant",'),
    ("drop:keys_order", "a composite key is compared in the order written",
     "pairs = sorted(zip(left, right, flags))                     # the order of a composite key is a decision", "pairs = list(zip(left, right, flags))"),
]


def mutant_module(name: str):
    return patched(name, [] if name == "baseline" else [next((m[2], m[3]) for m in MUTANTS if m[0] == name)])


def _one(job: tuple) -> tuple:
    name, limit = job
    pairs = oracle(limit)
    return name, judge(mutant_module(name), pairs)


def translator(args) -> None:
    pairs = oracle(args.limit)
    names = [m[0] for m in MUTANTS if not args.only or m[0] in args.only]
    for m in MUTANTS:
        mutant_module(m[0])                  # every mutant applies and compiles before anything runs
    with ProcessPoolExecutor(max_workers=args.jobs) as ex:
        res = dict(ex.map(_one, [("baseline", args.limit)] + [(n, args.limit) for n in names]))
    base = res.pop("baseline")
    prec = [b == "accept" and r["truth"] == "right" for b, r in zip(base, pairs)]
    summary = {"pairs": len(pairs), "truth": dict(Counter(r["truth"] for r in pairs)),
               "wrong pairs the gate accepts": sum(b == "accept" and r["truth"] == "wrong" for b, r in zip(base, pairs)),
               "precision set (right pairs the gate accepts)": sum(prec), "mutants": {}}
    for name in names:
        v, what = res[name], next(m[1] for m in MUTANTS if m[0] == name)
        wrong_in = [r for r, b, x in zip(pairs, base, v) if r["truth"] == "wrong" and x == "accept"]
        right_out = [r for r, p, x in zip(pairs, prec, v) if p and x == "reject"]
        changed = sum(a != b for a, b in zip(base, v))
        summary["mutants"][name] = {"what": what, "killed": bool(wrong_in or right_out), "verdicts changed": changed,
                                    "wrong pairs accepted": len(wrong_in), "pairs of the precision set rejected": len(right_out),
                                    "accepted by source and kind": dict(Counter(f"{r['group']}: {r['kind']}" for r in wrong_in).most_common(6))}
        (OUT / f"translator_{re.sub(r'[^A-Za-z0-9]+', '_', name)}.json").write_text(json.dumps(
            {"what": what, "wrong accepted": [r["name"] for r in wrong_in], "right rejected": [r["name"] for r in right_out]}, indent=1))
    k = [n for n in names if summary["mutants"][n]["killed"]]
    quiet = [n for n in names if not summary["mutants"][n]["killed"] and summary["mutants"][n]["verdicts changed"] == 0]
    blind = [n for n in names if not summary["mutants"][n]["killed"] and summary["mutants"][n]["verdicts changed"]]
    summary.update({"killed": len(k), "survive without any changed verdict": quiet, "survive with changed verdicts": blind})
    (OUT / "translator.json").write_text(json.dumps(summary, indent=1))
    print(json.dumps(summary, indent=1))


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("what", choices=("oracle", "rules", "translator"))
    ap.add_argument("--limit", type=int, default=None, help="about this many pairs, sampled evenly (a test run)")
    ap.add_argument("--jobs", type=int, default=4)
    ap.add_argument("--only", nargs="*", default=None, help="translator: these mutants only")
    ap.add_argument("--out", type=Path, default=None, help="where the reports go (default .local/tmp/gate_audit)")
    ap.add_argument("--vm", action="store_true", help="the pairs of the vm's runs (oracle_vm) in place of the earlier record")
    ap.add_argument("--with-extra", action="store_true", help="oracle_vm: also the small schemas outside the paper's workloads")
    ap.add_argument("--no-recheck", action="store_true", help="oracle_vm: the mutant labels of 12-13, before the rechecks of 6.2")
    args = ap.parse_args()
    EXTRA[0], RECHECK[0] = args.with_extra, not args.no_recheck
    if args.vm:
        global oracle
        oracle = oracle_vm
    global OUT
    OUT = (args.out if args.out is None or args.out.is_absolute() else ROOT / args.out) or OUT
    OUT.mkdir(parents=True, exist_ok=True)
    if args.what != "oracle":                # what judged: the binaries and the translator, by hash, and where
        import hashlib
        import platform
        sha = lambda f: hashlib.sha256(f.read_bytes()).hexdigest()[:16] if f.exists() else None   # noqa: E731
        cpu = next((ln.split(":", 1)[1].strip() for ln in Path("/proc/cpuinfo").read_text().splitlines() if ln.startswith("model name")), "?")
        (OUT / f"manifest_{args.what}.json").write_text(json.dumps({
            "what": args.what, "limit": args.limit, "host": platform.node(), "cpu": cpu,
            "dbqcheck": sha(BIN / "dbqcheck"), "dbqablate": sha(BIN / "dbqablate"),
            "lean_gate.py": sha(ROOT / "proto" / "lean_gate.py"), "gate_audit.py": sha(Path(__file__)),
            "Core.lean": sha(ROOT / "proofs" / "DbqCheck" / "Core.lean"), "Ablate.lean": sha(ROOT / "proofs" / "DbqCheck" / "Ablate.lean")}, indent=1))
    if args.what == "oracle":
        pairs = oracle(args.limit)
        s = {"pairs": len(pairs), "by source and truth": dict(Counter(f"{r['group']}: {r['truth']}" for r in pairs).most_common())}
        (OUT / "oracle.json").write_text(json.dumps(s, indent=1))
        print(json.dumps(s, indent=1))
    else:
        {"rules": rules, "translator": translator}[args.what](args)
    return 0


if __name__ == "__main__":
    sys.exit(main())
