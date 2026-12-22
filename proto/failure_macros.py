#!/usr/bin/env python3
"""Section 6.2: the candidates that fail on the benchmark database, and the LingoDB mutants that are equivalent only under
NOT NULL constraints (NMutLdEquiv: `nullseq` mutants, gate_audit.null_equivalent, all rejected), as \\N macros.

6.1 says that candidates that fail to execute on the benchmark database are reported separately; the false positive rates of
6.2 count only candidates that execute. A failure here is an execution error (a crash or an error message); a timeout is not
counted, as in 6.1's definition of a counterexample.
  LingoDB mutants     proto/runs/mutants_<W>_vm/mutants.jsonl (copied from the vm): outcome `killed` whose `how` is not
                      "output differs" and not a timeout, on the queries of starts.json and the paper's lists; dbq's verdict
                      is the record's `verifier`
  DataFusion mutants  proto/runs/dfmut/<W>/mutants.jsonl outcome `fails`, verdict from verdicts_B3.jsonl (matched by query, kind, site)
  DBPlanBench         proto/runs/dfcounter_dbpb/stats_1219.json (proto/dbpb/dbpb_stats2.py, all 18 runs): `fails|rej`, `fails|acc`
The block between the markers in paper/vldb/gen/numbers.tex is replaced.

    .venv/bin/python proto/failure_macros.py [--write]
"""
import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "proto"))
import ldb  # noqa: E402
from gate_audit import null_equivalent  # noqa: E402

RUNS = ROOT / "proto" / "runs"
sys.path.insert(0, str(ROOT / "proto"))
from paper_paths import IN_PAPER, NUMS  # noqa: E402  (paper/vldb/gen/numbers.tex, or reproduce/numbers.tex in the artifact)
BEGIN, END = "% >>> section 6.2 failures (proto/failure_macros.py)", "% <<< section 6.2 failures"
WL = ("tpch10", "jcch10", "tpcds10", "job", "jobc", "secedgar")


def n(v: int) -> str:
    return f"{v:,}".replace(",", "{,}")


def site_key(r: dict) -> tuple:
    s = r["site"]
    if isinstance(s, str):
        s = json.loads(s.replace("'", '"'))
    return (str(r["q"]), r["kind"], json.dumps(s))


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--write", action="store_true")
    a = ap.parse_args()
    ld = ld_acc = ld_all = 0
    eq = eq_acc = 0                       # null-safe join keys where every key pair has a NOT NULL column: equivalent (6.1's correct)
    for w in WL:
        ldb.set_workload(w)
        lst = {str(q) for q in ldb.all_queries()}
        d = RUNS / f"mutants_{w}_vm"
        st = json.loads((d / "starts.json").read_text())
        for r in map(json.loads, (d / "mutants.jsonl").read_text().splitlines()):
            if r["q"] not in st or r["q"] not in lst:
                continue
            ld_all += 1
            if r["kind"] == "nullseq" and null_equivalent(r):
                eq += 1
                eq_acc += str(r.get("verifier")).startswith("accept")
                continue
            e = (r.get("exec") or {}).get(w) or {}
            how = str(e.get("how"))
            if e.get("outcome") == "killed" and "differs" not in how and "timeout" not in how:
                ld += 1
                ld_acc += str(r.get("verifier")).startswith("accept")
    df = df_acc = df_all = 0
    for w in WL:
        b3 = {site_key(v): v for v in map(json.loads, (RUNS / "dfmut" / w / "verdicts_B3.jsonl").read_text().splitlines())}
        for m in map(json.loads, (RUNS / "dfmut" / w / "mutants.jsonl").read_text().splitlines()):
            if m.get("kind") is None:       # a query whose reference plan fails or times out: not a mutant
                continue
            df_all += 1
            if m["outcome"] == "fails":
                df += 1
                v = b3.get(site_key(m))
                df_acc += bool(v) and str(v["verdict"]).startswith("accept")
    t = json.loads((RUNS / "dfcounter_dbpb" / "stats_1219.json").read_text())["totals"]["all"]
    pb_rej, pb_acc = t["fails|rej"], t["fails|acc"]
    if ld_all != 4025 or ld_acc or df_acc or eq_acc:
        raise SystemExit(f"unexpected: {ld_all} LingoDB mutants (4,025 in the text), accepted failing mutants {ld_acc} / {df_acc}")
    m = {"NMutLdEquiv": n(eq), "NFailLd": n(ld), "NFailDf": n(df), "NFailPb": n(pb_rej + pb_acc), "NFailPbAcc": n(pb_acc)}
    print(f"LingoDB {ld} of {ld_all}, DataFusion {df} of {df_all} (all rejected); DBPlanBench {pb_rej + pb_acc} ({pb_acc} accepted)")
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
