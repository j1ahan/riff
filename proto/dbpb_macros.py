#!/usr/bin/env python3
"""Section 6.2, DBPlanBench: its numbers as \\N macros, all 18 runs (three per workload).

Sources (copied from the server, where proto/dbpb/dbpb_stats2.py writes them; not run there again while timed experiments run):
  proto/runs/dfcounter_dbpb/stats_1219.json      totals over all runs, per workload, and the counterexample search
  proto/runs/dbpb_rejected/rejected585_1221.json  the distinct plans that pass result comparison, differ from the reference,
                                                 are rejected by the proven check, and have no counterexample, one entry each
                                                 (written by proto/dbpb/rejected_nocex.py on the server)
  NPbQueries      queries searched: proposals / (20 per query and run x 3 runs)
  NPbProposals    all proposals (20 per query and run)
  NPbCands        candidate plans (proposals that are plans)
  NPbWrong        confirmed incorrect: result differs (confirmed by executing again) + passes with a counterexample
  NPbRcAcc / NPbRcRej   of them, those accepted / rejected by result comparison; NPbFpr: NPbRcAcc / NPbWrong in percent
  NPbRcAccDiff / NPbRcAccFail   of NPbRcAcc, those that return a different result on a counterexample database / fail to execute on it
  NPbQueryRuns    queries x runs (proposals / 20)
  NPbRcAccAuto / NPbRcAccManual  of NPbRcAcc, those whose counterexample the automated search found / found only on hand-built instances
  NPbRcAccJob     of NPbRcAcc, those on JOB;  NPbRejCheck / NPbRejEngine: of NPbRcAcc, rejected by the proven check / by an engine rule
  NPbFinalWrong   runs whose final plan is incorrect (in words)
  NPbDistinct     distinct plans (over all runs) that pass result comparison and differ from the reference; NPbAcc of them accepted
  NPbRejNoCex     of them, rejected by the proven check without a counterexample; percentages NPbAccPct, NPbRejNoCexPct
The block between the markers in paper/vldb/gen/numbers.tex is replaced.

    .venv/bin/python proto/dbpb_macros.py [--write]
"""
import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
STATS = ROOT / "proto" / "runs" / "dfcounter_dbpb" / "stats_1219.json"
REJ = ROOT / "proto" / "runs" / "dbpb_rejected" / "rejected585_1221.json"
sys.path.insert(0, str(ROOT / "proto"))
from paper_paths import IN_PAPER, NUMS  # noqa: E402  (paper/vldb/gen/numbers.tex, or reproduce/numbers.tex in the artifact)
WORDS = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine"]
BEGIN, END = "% >>> section 6.2 DBPlanBench (proto/dbpb_macros.py)", "% <<< section 6.2 DBPlanBench"


FAILS_THERE = "pass, counterexample: of the hand-built ones, the candidate fails there"


def n(v: int) -> str:
    return f"{v:,}".replace(",", "{,}")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--write", action="store_true")
    a = ap.parse_args()
    s = json.loads(STATS.read_text())
    t, job, search = s["totals"]["all"], s["workloads"]["JOB"], s["search"]
    g = lambda d, k: d.get(k) or 0   # noqa: E731
    runs = sum(w["runs"] for w in s["workloads"].values())
    if runs != 18 or search.get("not searched"):
        raise SystemExit(f"{runs} runs (18 expected), {search.get('not searched')} plans not searched")
    wrong = g(t, "differs|acc") + g(t, "differs|rej") - g(t, "result differs, not confirmed") + g(t, "pass, counterexample|acc") + g(t, "pass, counterexample|rej")
    rc = g(t, "pass, counterexample|acc") + g(t, "pass, counterexample|rej")
    if g(t, "pass, counterexample: generated (rows)") + g(t, "pass, counterexample: hand-built only") != rc:
        raise SystemExit("automated + hand-built counterexamples do not add up to NPbRcAcc")
    if g(t, "differs|acc") or g(t, "pass, counterexample|acc"):
        raise SystemExit("dbq accepts an incorrect candidate: the text says it accepts none")
    distinct, acc = search["distinct plans, over all runs"], search["accepted, over all runs"]
    rej = len(json.loads(REJ.read_text()))
    final_wrong = g(t, "queries whose final plan (DBPlanBench's choice) is incorrect")
    m = {"NPbQueries": n(t["proposals"] // 60), "NPbProposals": n(t["proposals"]), "NPbCands": n(t["candidate plans"]), "NPbWrong": n(wrong), "NPbRcAcc": n(rc),
         "NPbRcRej": n(wrong - rc), "NPbFpr": f"{100 * rc / wrong:.1f}",
         "NPbRcAccDiff": n(rc - g(t, FAILS_THERE)), "NPbRcAccFail": WORDS[g(t, FAILS_THERE)], "NPbQueryRuns": n(t["proposals"] // 20),
         "NPbRcAccAuto": n(g(t, "pass, counterexample: generated (rows)")), "NPbRcAccManual": WORDS[g(t, "pass, counterexample: hand-built only")], "NPbRcAccJob": n(g(job, "pass, counterexample|acc") + g(job, "pass, counterexample|rej")),
         "NPbRejCheck": n(g(t, "pass, counterexample, verdict rejected: check")), "NPbRejEngine": n(g(t, "pass, counterexample, verdict rejected: engine rule")),
         "NPbFinalWrong": WORDS[final_wrong],
         "NPbDistinct": n(distinct), "NPbAcc": n(acc), "NPbAccPct": f"{100 * acc / distinct:.0f}",
         "NPbRejNoCex": n(rej), "NPbRejNoCexPct": f"{100 * rej / distinct:.0f}"}
    for k, v in m.items():
        print(f"{k:16s} {v}")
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
