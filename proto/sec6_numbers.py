#!/usr/bin/env python3
"""The numbers of Section 6.2 that the main table does not give, as \\N macros.

Every mean here is computed over every query of the workload's list, a query without a timed row at 1.00x (the main
table of proto/main_results.py leaves untuned queries out instead). An arm without an acceptance test (rules, measured cardinalities, one decision class,
random schedules, derived keys) is taken as timed; the loop's own arm is taken after the acceptance test only where the
main table does so (the repeated DuckDB runs). Comparisons between two arms are made inside one session.

Sessions (proto/runs/device):
  xd_job_duck_gate_cf{1,2,3}   three independent tuning runs of DuckDB on JOB (cf1 is the main table's)
  xl_<W>_cf1                   LingoDB's main-table session: arms loop (estimates only), loop_meas (measured cardinalities),
                               rules (the rule-based tuner)
  xa_<W>_cf1                   LingoDB attribution session: dc_arrangement (join trees, build sides, operator positions of the
                               final plan applied to the reference plan), dc_order (scan predicate order), dc_other
                               (composite-key order), dc_threads (degree of parallelism), loop; on JOB also random (the loop
                               with random schedules); on JOB-Complex rebuilt (the reference plan with its join keys derived)
Pay-back: the loops of the main table (their q*/log.json: seconds, and llm_seconds per round) against the totals of the
main table's figure (own and final plans over the queries tuned). Latency: proto/runs/gate_latency_cf/summary.json
and pairs.jsonl (written on the server by proto/gate_latency.py). Each timed plan contributes one ratio to the mean.

    .venv/bin/python proto/sec6_numbers.py [--write]   # --write: replace the block in paper/vldb/gen/numbers.tex
"""
from __future__ import annotations

import argparse
import json
import re
import statistics
from collections import Counter
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "proto"))
import ldb  # noqa: E402
import main_results as MR  # noqa: E402
import main_sessions  # noqa: E402

from paper_paths import IN_PAPER, NUMS  # noqa: E402  (paper/vldb/gen/numbers.tex, or reproduce/numbers.tex in the artifact)
BEGIN, END = "% >>> section 6.2 (proto/sec6_numbers.py)", "% <<< section 6.2"
# the measurement on the idle server: per candidate plan three complete checks
# (translation + verification), the median of the three (gate_latency_cf3b: the same measurement once more, as a check)
LAT = ROOT / "proto" / "runs" / "gate_latency_cf3" / "summary.json"


def listed(w: str) -> list[str]:
    ldb.set_workload(w)
    return [str(q) for q in ldb.all_queries()]


UNI = [False]   # --unified: every session below read from the unified sessions xu_<W>_<e>_u1, which hold the
                # same arms: LingoDB's main and attribution sessions are xu_<W>_lingo_u1, DuckDB's three JOB runs are the arms
                # loop, loop2 and loop3 of xu_job_duck_u1 (each with the acceptance decisions of its own run)
REMAP = {"xl_{w}_cf1": "xu_{w}_lingo_u1", "xa_{w}_cf1": "xu_{w}_lingo_u1"}


def sess(pattern: str) -> str:
    return REMAP.get(pattern, pattern) if UNI[0] else pattern


def arms(w: str, pattern: str) -> tuple[dict, dict]:
    """{query: {arm: ms or None}} of a session, and the session."""
    s = main_sessions.load(w, sess(pattern))
    out = {}
    for r in s["rows"]:
        out[str(r["q"])] = {arm: (r["plans"][i]["ms"] if r["plans"][i].get("ok") else None) for arm, i in r["slot"].items()}
    return out, s


def mean(w: str, pattern: str, arm: str, final: bool = False, own_set: set | None = None) -> dict:
    """The mean of own / arm (a query without a timed row at 1.00x), the totals over the rows timed, the per-query ratios. `own_set`: the queries whose
    own plan the acceptance test kept (default: the session's)."""
    rows, s = arms(w, pattern)
    if own_set is not None:
        s = dict(s, own=own_set)
    ratios, own_t, arm_t = {}, 0.0, 0.0
    for q, ms in rows.items():
        own, x = ms.get("start"), ms.get(arm)
        if own is None or x is None:
            continue
        if final and q in s["own"]:
            x = own
        ratios[q] = own / x
        own_t, arm_t = own_t + own, arm_t + x
    n = len(listed(w))
    return {"gm": MR.gm(list(ratios.values()) + [1.0] * (n - len(ratios))), "ratios": ratios, "own_t": own_t, "arm_t": arm_t,
            "timed": len(ratios), "n": n}


def between(w: str, pattern: str, a: str, b: str) -> dict:
    """Arm a against arm b in one session: geometric mean of b / a per query (a faster: > 1) and the totals."""
    rows, _ = arms(w, pattern)
    r = {q: ms[b] / ms[a] for q, ms in rows.items() if ms.get(a) and ms.get(b)}
    ta = sum(rows[q][a] for q in r)
    tb = sum(rows[q][b] for q in r)
    return {"gm": MR.gm(list(r.values())), "ratios": r, "tot": tb / ta if ta else None}


def x2(v: float) -> str:
    return f"{v:.2f}\\x"


def num(v: float) -> str:
    return f"{v:,.0f}".replace(",", "{,}") if v >= 1000 else f"{v:.0f}"


def payback() -> dict:
    """Runs of the workload after which tuning pays: T_tuning / (T_own - T_final), per pair with a gain."""
    out = []
    for w, _ in MR.WORKLOADS:
        for e, _, sess, loop in MR.ENGINES:
            s = main_sessions.load(w, sess)
            if s is None:
                continue
            m = mean(w, sess, "loop", final=True)
            rows, _ = arms(w, sess)
            own_t = fin_t = accept_s = 0.0
            slots = {str(r["q"]): r["slot"] for r in s["rows"] if "slot" in r}
            for q, ms in rows.items():
                own, x = ms.get("start"), ms.get("loop")
                if own is None or x is None or main_sessions.not_tuned(s, q):
                    continue
                own_t += own
                fin_t += own if q in s["own"] else x
                if slots.get(q, {}).get("loop", 0) != 0:   # the acceptance test after tuning: three interleaved pairs
                    accept_s += 3 * (own + x) / 1000.0
            gain_s = (own_t - fin_t) / 1000.0
            excl = wall = accept_s
            for lp in s["loops"] or [MR.D / loop.format(w=w)]:
                for lg in lp.glob("q*/log.json"):
                    L = json.loads(lg.read_text())
                    wall += L.get("seconds") or 0.0
                    excl += (L.get("seconds") or 0.0) - sum(r.get("llm_seconds") or 0.0 for r in L.get("rounds", []))
            if m["gm"] and m["gm"] > 1.05 and gain_s > 0:
                out.append({"cell": f"{e}/{w}", "gm": m["gm"], "excl": excl / gain_s, "wall": wall / gain_s})
    return {"cells": out, "n": len(out)}


def model_cost() -> tuple[float, int]:
    cost, queries = 0.0, 0
    for w, _ in MR.WORKLOADS:
        for e, _, sess, loop in MR.ENGINES:
            s = main_sessions.load(w, sess)
            if s is None:
                continue
            loops = [lp for lp in (s["loops"] or []) if (lp / "summary.md").exists()]
            if not loops:   # a merged loop folder has no summary: the loops it was merged from (PostgreSQL: cf1 and its rerun cf2)
                c1 = MR.D / loop.format(w=w)
                loops = [c1] + ([Path(str(c1).replace("_cf1", "_cf2"))] if Path(str(c1).replace("_cf1", "_cf2")).exists() else [])
            for lp in loops:
                txt = (lp / "summary.md").read_text() if (lp / "summary.md").exists() else ""
                m = re.search(r"(\d+) model calls, \$([\d.]+)", txt)
                q = re.search(r": (\d+) queries", txt)
                if m and q:
                    cost, queries = cost + float(m.group(2)), queries + int(q.group(1))
    return cost, queries


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--write", action="store_true")
    ap.add_argument("--unified", action="store_true", help="read the unified sessions xu_<W>_<e>_u1")
    a = ap.parse_args()
    if a.unified:
        UNI[0] = True
        MR.ENGINES = MR.ENGINES_U
    M, src = {}, {}

    def put(k: str, v: str, where: str) -> None:
        M[k], src[k] = v, where

    # three independent runs of DuckDB on JOB, as the main table (after the acceptance test)
    for i, name in ((1, "One"), (2, "Two"), (3, "Three")):
        if UNI[0]:
            fb = json.loads((MR.D / f"xd_job_duck_gate_cf{i}" / "fallback.json").read_text())   # that run's acceptance decisions
            arm = "loop" if i == 1 else f"loop{i}"
            put(f"NRepDkJob{name}", x2(mean("job", "xu_{w}_duck_u1", arm, final=True, own_set=set(map(str, fb["own"])))["gm"]),
                f"xu_job_duck_u1 {arm}, acceptance of xd_job_duck_gate_cf{i}")
        else:
            put(f"NRepDkJob{name}", x2(mean("job", f"xd_{{w}}_duck_gate_cf{i}", "loop", final=True)["gm"]), f"xd_job_duck_gate_cf{i}")
    # LingoDB's main-table session: the rule-based tuner, and measured cardinalities against estimates
    meas = {}
    for w, _ in MR.WORKLOADS:
        b = between(w, "xl_{w}_cf1", "loop_meas", "loop")       # loop / loop_meas: > 1 when measured is faster
        meas[w] = (b["gm"] - 1) * 100
    put("NRulesLdJob", x2(mean("job", "xl_{w}_cf1", "rules")["gm"]), "xl_job_cf1 rules")
    put("NMeasJobPct", f"{meas['job']:.0f}", "xl_job_cf1 loop vs loop_meas")
    others = [meas[w] for w in ("secedgar", "tpch10", "jcch10", "tpcds10")]
    put("NMeasOtherMaxPct", f"{max(others):.0f}", "xl_{secedgar,tpch10,jcch10,tpcds10}_cf1")
    put("NMeasJobcPct", f"{-meas['jobc']:.0f}", "xl_jobc_cf1 (measured lower by this many percent)")
    # LingoDB attribution session: one decision class of the final plan at a time
    for w, key in (("job", "Job"), ("jobc", "Jobc"), ("secedgar", "Sec"), ("tpcds10", "Tpcds"), ("tpch10", "Tpch"), ("jcch10", "Jcch")):
        for arm, ak in (("dc_arrangement", "Arr"), ("dc_threads", "Threads"), ("dc_order", "Order"), ("dc_other", "Other")):
            put(f"NCls{ak}{key}", x2(mean(w, "xa_{w}_cf1", arm)["gm"]), f"xa_{w}_cf1 {arm}")
    small = max(float(M[f"NCls{ak}Job"][:-2]) for ak in ("Order", "Other", "Threads"))
    put("NClsSmallMaxJob", x2(small), "xa_job_cf1 max of dc_order, dc_other, dc_threads")
    # random schedules (JOB)
    put("NRandLdJob", x2(mean("job", "xa_{w}_cf1", "random")["gm"]), "xa_job_cf1 random")
    put("NRandModelRatio", x2(between("job", "xa_{w}_cf1", "loop", "random")["gm"]), "xa_job_cf1 random / loop per query")
    # JOB-Complex on LingoDB: the reference plans with their join keys derived, and the tuner over them
    rb = mean("jobc", "xa_{w}_cf1", "rebuilt")
    put("NJcRebuiltGm", x2(rb["gm"]), "xa_jobc_cf1 rebuilt (main-table mean)")
    put("NJcRebuiltTot", f"{rb['own_t'] / rb['arm_t']:.1f}", "xa_jobc_cf1 own / rebuilt totals")
    big = sorted(rb["ratios"].values())[-3:]
    put("NJcRebuiltThreeMin", f"{big[0]:.0f}", "xa_jobc_cf1 the three largest own / rebuilt")
    put("NJcRebuiltThreeMax", f"{big[-1]:.0f}", "xa_jobc_cf1 the three largest own / rebuilt")
    ov = between("jobc", "xa_{w}_cf1", "loop", "rebuilt")
    put("NJcOverRebuiltGm", x2(ov["gm"]), "xa_jobc_cf1 rebuilt / loop per query")
    put("NJcOverRebuiltTot", f"{ov['tot']:.1f}", "xa_jobc_cf1 rebuilt / loop totals")
    # pay-back and cost
    pb = payback()
    ex = [c["excl"] for c in pb["cells"]]
    wa = [c["wall"] for c in pb["cells"]]
    put("NPayCells", str(pb["n"]), "pairs with a gain (main table > 1.05x)")
    put("NPayRunsMin", num(min(ex)), "loop time outside model calls / gain per run")
    put("NPayRunsMax", num(max(ex)), "")
    put("NPayRunsMed", num(statistics.median(ex)), "")
    put("NPayWallMinRuns", num(min(wa)), "loop wall-clock / gain per run")
    put("NPayWallMaxRuns", num(max(wa)), "")
    put("NPayWallMedRuns", num(statistics.median(wa)), "")
    cost, nq = model_cost()
    put("NModelCentsPerQuery", f"{100 * cost / nq:.1f}", f"${cost:.2f} over {nq} tuned queries of the main loops")
    # the verifier in the main loops: every candidate it judged (the latency below is measured on another set of pairs)
    judged = Counter()
    for w, _ in MR.WORKLOADS:
        for e, _, sess, loop in MR.ENGINES:
            s = main_sessions.load(w, sess)
            loops = [lp for lp in ((s or {}).get("loops") or [MR.D / loop.format(w=w)]) if lp.exists()]
            for lp in loops:
                for lg in lp.glob("q*/log.json"):
                    for rnd in json.loads(lg.read_text()).get("rounds", []):
                        for c in rnd.get("candidates", []):
                            v = str(c.get("lean", ""))
                            judged["accept" if v.startswith("accept") else
                                   "reject: reference" if v.startswith("reject: start plan not translatable") else
                                   "reject: check" if v.startswith("reject") else "-"] += 1
    n_j = judged["accept"] + judged["reject: reference"] + judged["reject: check"]
    put("NLoopCands", f"{n_j:,}".replace(",", "{,}"), "candidates judged by the verifier in the main loops")
    put("NLoopRejected", str(judged["reject: reference"] + judged["reject: check"]), "of them rejected")
    put("NLoopRejectedCheck", str(judged["reject: check"]), "rejected by the check")
    put("NLoopRejectedRef", str(judged["reject: reference"]), "rejected because the reference plan is not translatable")
    # the noise of the sessions per query: the own plan timed twice (A/A)
    aa_n = aa_far = 0
    for w, _ in MR.WORKLOADS:
        for e, _, sess, loop in MR.ENGINES:
            rows, s = arms(w, sess) if main_sessions.load(w, sess) else ({}, None)
            for q, ms in rows.items():
                t1, t2 = ms.get("start"), ms.get("start_again")
                if t1 and t2:
                    aa_n += 1
                    aa_far += abs(t1 / t2 - 1) > 0.05
    put("NAAQueries", f"{aa_n:,}".replace(",", "{,}"), "query rows of the sessions with both A/A timings")
    put("NAAFarQueries", str(aa_far), "of them more than 5% apart")
    # latency
    gate_ms = None
    if LAT.exists():
        L = json.loads(LAT.read_text())["all"]
        T, ratios = L["total_median_ms"], L["share_of_execution_median"]
        with LAT.with_name("pairs.jsonl").open() as records:
            pairs = list(map(json.loads, records))
        tot = sorted(r["total_median_ms"] for r in pairs)
        timed = [r for r in pairs if r.get("exec_ms")]
        shares = sorted(r["total_median_ms"] / r["exec_ms"] for r in timed)
        at = lambda xs, p: xs[min(len(xs) - 1, max(0, round(p * (len(xs) - 1))))]   # noqa: E731  (gate_latency.pct)
        if (len(tot) != L["pairs"] or len(shares) != ratios["n"] or at(tot, 0.5) != T["median"] or at(tot, 0.99) != T["p99"]
                or at(shares, 0.5) != ratios["median"] or at(shares, 0.99) != ratios["p99"]):
            raise SystemExit(f"{LAT.parent.name}: the records of the pairs do not match the recorded distribution")
        gate_ms = f"{T['median']:.1f}"
        put("NGateCands", f"{L['pairs']:,}".replace(",", "{,}"), LAT.parent.name)
        if not IN_PAPER:   # the paper's numbers.tex defines \\NGateMs outside this block (Section 4 uses it too): replaced in place below
            put("NGateMs", gate_ms, "total_median_ms median")
        put("NGateMsMean", f"{statistics.fmean(tot):.1f}", "mean over the plans of the median of three complete checks, ms")
        put("NGateMsPNinetyNine", f"{T['p99']:.1f}", "total_median_ms p99")
        put("NCheckMs", f"{L['check_ms']['median']:.1f}", "check_ms median")
        put("NGateSharePct", f"{100 * ratios['median']:.0f}", "share_of_execution_median median")
        put("NGateTimed", f"{ratios['n']:,}".replace(",", "{,}"), "plans with paired verification and execution times")
        put("NGateRatioMedian", f"{100 * ratios['median']:.2f}", "per-plan ratio to the execution time, median, percent")
        put("NGateRatioMean", f"{100 * statistics.fmean(shares):.2f}", "mean of the per-plan ratios, percent")
        put("NGateRatioPNinetyNine", f"{100 * ratios['p99']:.1f}", "per-plan ratio, p99, percent")
        top = sorted(timed, key=lambda r: -r["total_median_ms"] / r["exec_ms"])[:max(1, len(timed) // 100)]
        put("NGateTopExecMs", f"{statistics.median(r['exec_ms'] for r in top):.1f}", "median execution time of the 1% of plans with the highest ratio, ms")
        put("NGateAllExecMs", f"{statistics.median(r['exec_ms'] for r in timed):.1f}", "median execution time of all timed plans, ms")
    w = max(len(k) for k in M)
    for k in M:
        print(f"{k:<{w}}  {M[k]:<10}  {src[k]}")
    print("pay-back cells:", ", ".join(f"{c['cell']} {c['excl']:.0f}/{c['wall']:.0f}" for c in pb["cells"]))
    if a.write:
        block = [BEGIN] + [f"\\newcommand{{\\{k}}}{{{v}\\xspace}}" for k, v in M.items()] + [END]
        text = NUMS.read_text()
        if BEGIN in text:
            text = re.sub(re.escape(BEGIN) + r".*?" + re.escape(END), lambda m: "\n".join(block), text, flags=re.S)
        else:
            text = text.rstrip("\n") + "\n" + "\n".join(block) + "\n"
        if gate_ms and IN_PAPER:
            text, k = re.subn(r"(\\newcommand\{\\NGateMs\})\{[^}]*\}", lambda m: m.group(1) + "{" + gate_ms + "\\xspace}", text)
            if k != 1:
                raise SystemExit(f"\\NGateMs: {k} definitions in {NUMS}")
        NUMS.write_text(text)
        print(f"wrote {len(M)} macros into {NUMS}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
