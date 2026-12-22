#!/usr/bin/env python3
"""Section 6.6 (trusted components): its numbers as \\N macros.

  translator  proto/runs/gate_audit_vm_1221x/translator.json (proto/gate_audit.py translator --vm --with-extra, on the vm; the
              corpus of Section 6.5 plus the two small test schemas with nullable join keys and with divisions):
              NTransMut mutants of the translator, NTransKilled with a changed verdict on a labelled pair, NTransSurvive the rest
  reader      the DataFusion mutants of Section 6.2 (proto/runs/dfmut/<W>): verdicts_B2.jsonl (the reader before the fix) and
              verdicts_B3.jsonl (after), the execute-twice records proto/runs/dfstrict/mutants{,_rest}_<W>.jsonl, and the control
              control_dbq-df-B3.jsonl (each query's own plan read back):
              NReaderAgg aggregate-function mutants, NReaderAggAcc of them accepted before the fix, NReaderAggDiff of those, the
              ones whose different output on the benchmark database held when executed twice; NDfMutAll all DataFusion mutants
              (2,726, as in 6.2; the 10 records without a kind are queries whose reference plan fails or times out), none accepted after the fix; NReaderControl / NReaderControlAll own plans accepted / queries
  loops       the main tuning loops behind Figure fig:portability (the sessions of proto/main_results.py): NLoopExec candidates
              executed with the reference result, none with another result (checked); NLoopPgStopped PostgreSQL candidates the
              adapter stopped because the engine did not keep the decisions or they cannot be passed on (the other engines: 0)
The block between the markers in paper/vldb/gen/numbers.tex is replaced.

    .venv/bin/python proto/trusted_macros.py [--write]
"""
import argparse
import collections
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "proto"))
import main_results as MR  # noqa: E402
import main_sessions  # noqa: E402

RUNS = ROOT / "proto" / "runs"
sys.path.insert(0, str(ROOT / "proto"))
from paper_paths import IN_PAPER, NUMS  # noqa: E402  (paper/vldb/gen/numbers.tex, or reproduce/numbers.tex in the artifact)
BEGIN, END = "% >>> section 6.6 (proto/trusted_macros.py)", "% <<< section 6.6"
WL = ("tpch10", "jcch10", "tpcds10", "job", "jobc", "secedgar")


def n(v: int) -> str:
    return f"{v:,}".replace(",", "{,}")


def site_key(r: dict) -> tuple:
    s = r["site"]
    if isinstance(s, str):
        s = json.loads(s.replace("'", '"'))
    return (str(r["q"]), r["kind"], json.dumps(s))


def classify(c: dict) -> str | None:
    """as the per-engine counts (the candidates of the main loops by what stopped them)"""
    s, e = c.get("status"), str(c.get("error") or "")
    if s == "duplicate":
        return None
    if s in ("sched_error", "parse_error"):
        return "refused by construction"
    if s == "rejected":
        return "rejected by the verifier"
    if s == "wrong_result":
        return "wrong result"
    if s == "ok":
        return "executed"
    if s == "exec_error":
        if re.search(r"prepared (is not the arrangement|does not (read|join))|plans the joins outside the blocks otherwise|rules after join_selection changed", e):
            return "adapter: engine did not keep the decisions"
        if e.startswith("Refused") or "not a plan this engine runs" in e:
            return "adapter: decisions it cannot pass on"
        return "timeout or other execution error"
    return "other"


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--write", action="store_true")
    a = ap.parse_args()
    m = {}
    # the translator
    tr = json.loads((RUNS / "gate_audit_vm_1221x" / "translator.json").read_text())
    if tr["wrong pairs the gate accepts"] != 0:
        raise SystemExit("the gate accepts a wrong pair in the translator audit")
    survive = len(tr["survive without any changed verdict"]) + len(tr["survive with changed verdicts"])
    # caught by accepting a confirmed-incorrect pair, or only by rejecting pairs of the precision set (pairs the unmodified
    # verifier accepts and whose execution returned the reference result on the benchmark database: not shown correct otherwise)
    kw = sum(1 for v in tr["mutants"].values() if v["wrong pairs accepted"] > 0)
    kp = sum(1 for v in tr["mutants"].values() if v["wrong pairs accepted"] == 0 and v["pairs of the precision set rejected"] > 0)
    if kw + kp != tr["killed"]:
        raise SystemExit("translator: the two ways of being killed do not add up")
    m.update(NTransMut=str(len(tr["mutants"])), NTransKilled=str(tr["killed"]), NTransKilledWrong=str(kw), NTransKilledPrec=str(kp),
             NTransSurvive=str(survive))
    if tr["killed"] + survive != len(tr["mutants"]):
        raise SystemExit("translator: killed + surviving != mutants")
    # the DataFusion reader before and after the fix
    agg = agg_acc = agg_diff = df_all = df_acc = ctl = ctl_all = 0
    for w in WL:
        d = RUNS / "dfmut" / w
        b2 = {site_key(v): v for v in map(json.loads, (d / "verdicts_B2.jsonl").read_text().splitlines())}
        b3 = {site_key(v): v for v in map(json.loads, (d / "verdicts_B3.jsonl").read_text().splitlines())}
        st = {}
        for f in (RUNS / "dfstrict" / f"mutants_{w}.jsonl", RUNS / "dfstrict" / f"mutants_rest_{w}.jsonl"):
            for r in map(json.loads, f.read_text().splitlines()) if f.exists() else ():
                st[site_key(r)] = r["stands"]
        for mu in map(json.loads, (d / "mutants.jsonl").read_text().splitlines()):
            if mu.get("kind") is None:      # a query whose reference plan fails or times out here: a record, not a mutant
                continue
            k = site_key(mu)
            df_all += 1
            df_acc += str((b3.get(k) or {}).get("verdict")).startswith("accept")
            if mu["kind"] == "aggfn":
                agg += 1
                if str((b2.get(k) or {}).get("verdict")).startswith("accept"):
                    agg_acc += 1
                    agg_diff += mu["outcome"] == "differs" and st.get(k) is True
        before = {r["q"] for r in map(json.loads, (d / "control_dbq-df-A.jsonl").read_text().splitlines()) if r.get("verdict") == "accepted"}
        after = set()
        for r in map(json.loads, (d / "control_dbq-df-B3.jsonl").read_text().splitlines()):
            ctl_all += 1
            ctl += r.get("verdict") == "accepted"
            if r.get("verdict") == "accepted":
                after.add(r["q"])
        if before != after:                # the text: the fix preserves the acceptance of the same reference plans
            raise SystemExit(f"{w}: the reference plans accepted before and after the fix differ: {sorted(before ^ after)}")
    win = win_acc = win_acc_b2 = 0           # window-function mutants (to test the fix), kept apart from the 6.2 set
    d = RUNS / "dfmut" / "tpcds10_win"
    w2 = {site_key(v): v for v in map(json.loads, (d / "verdicts_B2.jsonl").read_text().splitlines())}
    w3 = {site_key(v): v for v in map(json.loads, (d / "verdicts_B3.jsonl").read_text().splitlines())}
    for mu in map(json.loads, (d / "mutants.jsonl").read_text().splitlines()):
        win += 1
        win_acc += str((w3.get(site_key(mu)) or {}).get("verdict")).startswith("accept")
        win_acc_b2 += str((w2.get(site_key(mu)) or {}).get("verdict")).startswith("accept")
    if df_acc or win_acc:
        raise SystemExit(f"the fixed reader accepts {df_acc} DataFusion mutants and {win_acc} window mutants")
    if win_acc_b2:
        raise SystemExit("the reader before the fix accepted window mutants: the text says the defect was in aggregate functions")
    m.update(NDfWinMut=n(win), NReaderAgg=n(agg), NReaderAggAcc=n(agg_acc), NReaderAggDiff=n(agg_diff), NDfMutAll=n(df_all),
             NReaderControl=n(ctl), NReaderControlAll=n(ctl_all))
    # the main loops
    per = collections.defaultdict(collections.Counter)
    judged = collections.Counter()
    for w, _ in MR.WORKLOADS:
        for e, _, sess, loop in MR.ENGINES:
            s = main_sessions.load(w, sess)
            for lp in [lp for lp in ((s or {}).get("loops") or [MR.D / loop.format(w=w)]) if lp.exists()]:
                for lg in lp.glob("q*/log.json"):
                    for rnd in json.loads(lg.read_text()).get("rounds", []):
                        for c in rnd.get("candidates", []):
                            k = classify(c)
                            if k:
                                per[e][k] += 1
                            v = str(c.get("lean", ""))          # the verifier's verdict (as sec6_numbers.py reads it)
                            if v.startswith("accept"):
                                judged["accept"] += 1
                            elif v.startswith("reject: start plan not translatable"):
                                judged["reference not translatable"] += 1
                            elif v.startswith("reject"):
                                judged["reject"] += 1
    for e, c in per.items():
        print(e, dict(c))
    if any(c["wrong result"] for c in per.values()):
        raise SystemExit("a candidate of the main loops returned another result")
    others = sum(c["adapter: engine did not keep the decisions"] + c["adapter: decisions it cannot pass on"] for e, c in per.items() if e != "postgres")
    if others:
        print(f"note: the adapters of the other engines stopped {others} candidates")
    pg = per["postgres"]
    # the full, typed recheck (proto/recheck_results.py on the server, outputs proto/runs/device/recheck_<W>_<e>.json): per
    # query, the reference plan and the loop's best plan executed again, whole results compared on typed values with DuckDB's
    rq = 0
    for f in sorted((RUNS / "device").glob("recheck_*.json")):
        if "bytes_unread" in f.name:
            continue
        bs = json.loads(f.read_text())["summary"]["by_status"]
        if set(bs) - {"own ok", "tuned ok", "tuned same as own"} or bs.get("own ok", 0) != bs.get("tuned ok", 0) + bs.get("tuned same as own", 0):
            raise SystemExit(f"{f.name}: a plan that does not return DuckDB's result, or a query left out: {bs}")
        rq += bs["own ok"]
    m["NRecheckQueries"] = n(rq)
    print("verifier verdicts in the loops:", dict(judged))
    # Section 4.4: of the candidates the verifier judged in the tuning loops, those it rejected (the check and its engine rules;
    # a reference plan that cannot be translated is not counted as a rejection of the candidate)
    m.update(NLoopJudged=n(judged["accept"] + judged["reject"]), NLoopRejCheck=n(judged["reject"]))
    m.update(NLoopExec=n(sum(c["executed"] for c in per.values())),
             NLoopPgStopped=n(pg["adapter: engine did not keep the decisions"] + pg["adapter: decisions it cannot pass on"]),
             NLoopAdapterOthers=n(others))
    for k, v in m.items():
        print(f"{k:18s} {v}")
    block = [BEGIN] + [f"\\newcommand{{\\{k}}}{{{v}\\xspace}}" for k, v in m.items()] + [END]
    text = NUMS.read_text()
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
