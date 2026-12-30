#!/usr/bin/env python3
"""Section 6.3: RIFF's tuner against the hint-based oracle on PostgreSQL, from the timing sessions.

    .venv/bin/python -B proto/oracle_63.py [--write]

Default: a dry run that prints the values and the block. --write replaces (or appends) the block "section 6.3" of
paper/vldb/gen/numbers.tex. paper/vldb/figures/fig_oracle_rounds.py draws its figure from `rounds()` of this file.

Sessions (proto/retime_set.py, five interleaved rounds, medians; proto/oracle_arms.py names the arms): per workload
xo_<W>_pg_o2 if it holds the ten-round arms, else xo_<W>_pg_o1. Arms read:
  start                    PostgreSQL's own plan, the reference of every speedup
  hints                    the hint-based oracle: per query the fastest of the 49 hint sets
  <m>10_r<k>               the tuner (m = haiku, sonnet) from the reference plan, the plan kept after round k = 1, 3, 5, 10
  ostart_<m>               the tuner started from the oracle's plan, three rounds
The acceptance test after tuning (proto/fallback_test.py on the server: proto/runs/device/acc63_<W>/<arm>/
fallback.json; three alternating pairs, the selected plan replaces the reference plan only below 97% of its time) is
applied here: a plan the test did not keep takes the time of the reference plan (arm start). It covers the final plans:
<m>10_r10 and the from-oracle arms. A plan of round 1, 3 or 5 takes the reference time only where it is the very plan
of round 10 and that plan was not kept; the other plans of these rounds have no test. The from-oracle arm of a query
whose oracle plan is the reference plan is the same model's three-round plan (proto/oracle_arms.py): Sonnet's is tested
in acc63_<W>/sonnet_r3 or sonnet3, Haiku's by the test of Section 6.4 (the session's fallback.json). --untested prints
the values without the test.
A workload whose session has no ten-round arms yet (JOB and JOB-Complex until xo_<W>_pg_o2 exists) is read with the
three-round arms (`loop` for Haiku, `sonnet3`) and every macro that depends on it is written inside \\pend{}.

Macros, W in Tpch Jcch Job Jobc Sec Tpcds, A in Or (oracle) Hk Sn (ten rounds) OsHk OsSn (from the oracle's plan):
  NOr<W>Q, NOr<W>RefSec           queries, total execution time of the reference plans (s)
  NOr<W><A>Geo / Sec / TotX       geometric mean speedup, total execution time (s), speedup in total execution time
  NOr<W>SnROneGeo, NOr<W>HkROneGeo  the geometric mean after round 1 (ten-round workloads)
  NOrQ, NOrAllRefSec, NOrAll<A>Geo / Sec / TotX   the same over all queries
  NOrSnWorkloads, NOrHkWorkloads  workloads where the model's ten-round plans are at least as good as the oracle's in both
                                  the geometric mean and the total execution time; NOrOsWorkloads: both models, from the
                                  oracle's plan; NOrWorkloads: all
  NOrSnFasterQ, NOrSnSlowerQ      queries whose Sonnet plan is more than 5% faster / slower than the oracle's
  TPC-DS: NOrTpcdsGapSec (Sonnet total - oracle total), NOrQfbRefSec / OrSec / SnSec (Query 14b), NOrQfbGapSec,
          NOrTpcdsSnFaster / Slower, NOrTpcdsSnOfOrPct (Sonnet's geometric mean as a percentage of the oracle's)
"""
from __future__ import annotations

import json
import math
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "proto"))
from paper_paths import IN_PAPER, NUMS  # noqa: E402

D = ROOT / "proto" / "runs" / "device"
WL = [("tpch10", "TPC-H", "Tpch"), ("jcch10", "JCC-H", "Jcch"), ("job", "JOB", "Job"), ("jobc", "JOB-Complex", "Jobc"),
      ("secedgar", "SEC-EDGAR", "Sec"), ("tpcds10", "TPC-DS", "Tpcds")]          # the order of Section 6.1
ROUNDS = (1, 3, 5, 10)
WEAK = ("tpch10", "jcch10", "secedgar", "tpcds10")      # proto/oracle_arms.py: Sonnet's three-round plans are <..>_r10_cf1_r3
TESTED = True                                           # apply the acceptance test after tuning (--untested: no)
BACK: dict = {}                                         # {workload: {arm: [queries back on the reference plan]}}
BEGIN, END = "% >>> section 6.3 (proto/oracle_63.py)", "% <<< section 6.3"


def decisions(w: str, arm: str) -> dict:
    """{query: "own" | "kept"} of the acceptance test of one arm. Later files replace earlier ones: _long is the test
    run again with a longer time limit (the reference plan of TPC-H Q9 and TPC-DS Q14b takes more than the first
    limit of 60 s), _qfix and _q64 are the TPC-DS queries tuned again after the adapter fixes."""
    out = {}
    for suffix in ("", "_long", "_qfix", "_qfix_long", "_q64"):
        f = D / f"acc63_{w}" / (arm + suffix) / "fallback.json"
        if f.exists():
            out.update({q: p["decision"] for q, p in json.loads(f.read_text())["pairs"].items()})
    return out


def oracle_source(w: str) -> dict:
    """{query: "run" | "scratch" | "oracle"}: where the from-oracle arms take a query's plan (proto/oracle_arms.py)."""
    out = {}
    for name in (f"oraclestart_{w}_cf", f"oraclestart_{w}_qfix_cf", f"oraclestart_{w}_q64_cf"):
        f = ROOT / "proto" / "runs" / "pg" / name / "summary.json"
        if f.exists():
            for q, r in json.loads(f.read_text())["queries"].items():
                out[q] = "oracle" if r.get("status") != "start" else "run" if r.get("flags") else "scratch"
    return out


def apply_test(w: str, name: str, ten: bool, ms: dict, slot: dict) -> dict:
    """Puts the queries whose plan the acceptance test did not keep back on the reference time; returns
    {arm: [queries]}."""
    ref, back = ms["start"], {}
    for m in ("haiku", "sonnet"):
        if ten:
            d = decisions(w, f"{m}10")
            own = [q for q in ref if d.get(q) == "own"]
            back[f"{m}10_r10"] = own
            for k in ROUNDS[:-1]:                                   # the same plan in an earlier round
                back[f"{m}10_r{k}"] = [q for q in own if slot[q][f"{m}10_r{k}"] == slot[q][f"{m}10_r10"]]
        src, run = oracle_source(w), decisions(w, f"ostart_{m}")
        if m == "sonnet":
            three = decisions(w, "sonnet_r3" if w in WEAK else "sonnet3")
        else:
            main_own = set(json.loads((D / name / "fallback.json").read_text())["own"])
            three = {q: "own" if q in main_own else "kept" for q in ref}
        back[f"ostart_{m}"] = [q for q in ref if {"run": run, "scratch": three}.get(src.get(q), {}).get(q) == "own"]
    for arm, qs in back.items():
        for q in qs:
            ms[arm][q] = ref[q]
    return back


def load(w: str) -> dict:
    """{"session", "ten": the ten-round arms exist, "q": [queries], "ms": {arm: {query: ms}}}; every arm read has a time
    for every query of the session."""
    for name in (f"xo_{w}_pg_o2", f"xo_{w}_pg_o1"):
        f = D / name / "retime_set.json"
        if not f.exists():
            continue
        rows = json.loads(f.read_text())["rows"]
        extra = D / (name + "c") / "retime_set.json"    # queries timed later in a session of their own, with the same
        if extra.exists():                              # arms (TPC-DS Q64: xo_tpcds10_pg_o1c)
            have = {str(r["q"]) for r in rows}
            rows = rows + [r for r in json.loads(extra.read_text())["rows"] if str(r["q"]) not in have]
        again = D / (name + "d") / "retime_set.json"    # queries run again after an adapter fix: their rows replace the
        if again.exists():                              # old ones (TPC-DS Q14b and Q90: xo_tpcds10_pg_o1d)
            new = {str(r["q"]): r for r in json.loads(again.read_text())["rows"]}
            rows = [new.pop(str(r["q"]), r) for r in rows] + list(new.values())
        ten = "sonnet10_r10" in rows[0]["slot"] and "haiku10_r10" in rows[0]["slot"]
        if name.endswith("_o2") and not ten:
            continue
        arms = ["start", "hints", "ostart_haiku", "ostart_sonnet"] + (
            [f"{m}10_r{k}" for m in ("haiku", "sonnet") for k in ROUNDS] if ten else ["loop", "sonnet3"])
        ms: dict[str, dict[str, float]] = {a: {} for a in arms}
        for r in rows:
            for a in arms:
                p = r["plans"][r["slot"][a]]
                if not p.get("ok"):
                    raise SystemExit(f"{name}: arm {a} of query {r['q']} did not execute")
                ms[a][str(r["q"])] = p["ms"]
        if TESTED:
            BACK[w] = apply_test(w, name, ten, ms, {str(r["q"]): r["slot"] for r in rows})
        return {"session": name, "ten": ten, "q": [str(r["q"]) for r in rows], "ms": ms}
    raise SystemExit(f"no session for {w}")


def final_arms(s: dict) -> dict[str, str]:
    return {"Or": "hints", "Hk": "haiku10_r10" if s["ten"] else "loop", "Sn": "sonnet10_r10" if s["ten"] else "sonnet3",
            "OsHk": "ostart_haiku", "OsSn": "ostart_sonnet"}


def stat(ref: dict, t: dict) -> tuple[float, float, float]:
    """(geometric mean speedup, total time in s, speedup in total time) of the times t against the reference times."""
    g = math.exp(sum(math.log(ref[q] / t[q]) for q in ref) / len(ref))
    return g, sum(t.values()) / 1e3, sum(ref.values()) / sum(t.values())


def rounds() -> dict:
    """For the figure: {label: {"oracle": the oracle's geometric mean, "ten": bool, model: [(round, geometric mean relative
    to the oracle, total time relative to the oracle)]}}, model in Haiku, Sonnet."""
    out = {}
    for w, label, _ in WL:
        s = load(w)
        ref, orc = s["ms"]["start"], s["ms"]["hints"]
        d = {"oracle": stat(ref, orc)[0], "ten": s["ten"]}
        for m, three in (("Haiku", "loop"), ("Sonnet", "sonnet3")):
            arms = [(k, f"{m.lower()}10_r{k}") for k in ROUNDS] if s["ten"] else [(3, three)]
            d[m] = [(k, stat(orc, s["ms"][a])[0], sum(orc.values()) / sum(s["ms"][a].values())) for k, a in arms]
        out[label] = d
    return out


def main() -> int:
    global TESTED
    args = sys.argv[1:]
    if "--untested" in args:
        TESTED = False
        args.remove("--untested")
    write = args == ["--write"]
    assert write or not args
    assert TESTED or not write, "the paper's numbers apply the acceptance test"
    x = lambda v: f"{v:.2f}\\x"                                     # noqa: E731
    sec = lambda v: f"{v:,.1f}".replace(",", "{,}")                 # noqa: E731
    m: dict[str, str] = {}
    pend: set[str] = set()                                          # macros that rest on a workload without ten rounds
    allms: dict[str, dict] = {a: {} for a in ("start", "Or", "Hk", "Sn", "OsHk", "OsSn")}
    wins = {"Sn": 0, "Hk": 0, "Os": 0}
    any_three = False
    for w, label, key in WL:
        s = load(w)
        ref, fa = s["ms"]["start"], final_arms(s)
        any_three |= not s["ten"]
        m[f"NOr{key}Q"], m[f"NOr{key}RefSec"] = str(len(ref)), sec(sum(ref.values()) / 1e3)
        st = {}
        for a, arm in fa.items():
            st[a] = stat(ref, s["ms"][arm])
            for suffix, v in (("Geo", x(st[a][0])), ("Sec", sec(st[a][1])), ("TotX", x(st[a][2]))):
                m[f"NOr{key}{a}{suffix}"] = v
                if a in ("Hk", "Sn") and not s["ten"]:
                    pend.add(f"NOr{key}{a}{suffix}")
            allms[a].update({(w, q): v for q, v in s["ms"][arm].items()})
        allms["start"].update({(w, q): v for q, v in ref.items()})
        ahead = lambda a: st[a][0] >= st["Or"][0] and st[a][1] <= st["Or"][1]   # noqa: E731
        wins["Sn"] += ahead("Sn")
        wins["Hk"] += ahead("Hk")
        wins["Os"] += ahead("OsHk") and ahead("OsSn")
        if s["ten"]:
            for a, mm in (("Sn", "sonnet"), ("Hk", "haiku")):
                m[f"NOr{key}{a}ROneGeo"] = x(stat(ref, s["ms"][f"{mm}10_r1"])[0])
        print(f"{label:12s} {s['session']:18s} q {len(ref):3d} ref {st['Or'][1] * st['Or'][2]:7.1f} s | " + " | ".join(
            f"{a} {st[a][0]:.3f}x {st[a][1]:6.1f} s" for a in fa) + ("" if s["ten"] else "   (three rounds)"))
        if TESTED:
            print(" " * 12, "back on the reference plan:", ", ".join(f"{a} {len(BACK[w].get(arm, []))}" for a, arm in fa.items() if a != "Or"))
        if w == "secedgar":
            # Haiku, ten rounds from the reference versus three from the oracle.
            m["NOrSecHkSavedSec"] = sec(st["Hk"][1] - st["OsHk"][1])
            if not s["ten"]:
                pend.add("NOrSecHkSavedSec")
        if w == "tpcds10":
            orc, sn = s["ms"]["hints"], s["ms"][fa["Sn"]]
            m["NOrTpcdsGapSec"] = sec((sum(sn.values()) - sum(orc.values())) / 1e3)
            m["NOrQfbRefSec"], m["NOrQfbOrSec"], m["NOrQfbSnSec"] = sec(ref["14b"] / 1e3), sec(orc["14b"] / 1e3), sec(sn["14b"] / 1e3)
            m["NOrQfbGapSec"] = sec((sn["14b"] - orc["14b"]) / 1e3)
            m["NOrTpcdsSnFaster"] = str(sum(sn[q] < 0.95 * orc[q] for q in ref))
            m["NOrTpcdsSnSlower"] = str(sum(sn[q] > 1.05 * orc[q] for q in ref))
            m["NOrTpcdsSnOfOrPct"] = f"{100 * st['Sn'][0] / st['Or'][0]:.0f}"
    ref = allms["start"]
    m["NOrQ"], m["NOrAllRefSec"], m["NOrWorkloads"] = str(len(ref)), sec(sum(ref.values()) / 1e3), str(len(WL))
    for a in ("Or", "Hk", "Sn", "OsHk", "OsSn"):
        g, t, tx = stat(ref, allms[a])
        for suffix, v in (("Geo", x(g)), ("Sec", sec(t)), ("TotX", x(tx))):
            m[f"NOrAll{a}{suffix}"] = v
            if a in ("Hk", "Sn") and any_three:
                pend.add(f"NOrAll{a}{suffix}")
    m["NOrSnWorkloads"], m["NOrHkWorkloads"], m["NOrOsWorkloads"] = str(wins["Sn"]), str(wins["Hk"]), str(wins["Os"])
    # Overall reduction relative to the oracle, rounded separately for each model.
    oracle_ms = sum(allms["Or"].values())
    reductions = {round(100 * (1 - sum(allms[a].values()) / oracle_ms)) for a in ("OsHk", "OsSn")}
    m["NOrOsSavingsPct"] = "--".join(map(str, sorted(reductions)))
    # The JOB-Complex Query 15 example compares the final Haiku plan directly with the oracle.
    q15 = ("jobc", "15")
    m["NOrJobcFifteenHkVsOracle"] = x(allms["Or"][q15] / allms["Hk"][q15])
    # Time saved on TPC-DS 22 after tuning the oracle's plan. Show a range if the rounded percentages differ.
    q22 = ("tpcds10", "22")
    savings = {round(100 * (1 - allms[a][q22] / allms["Or"][q22])) for a in ("OsHk", "OsSn")}
    m["NOrQTwentyTwoSavingsPct"] = "--".join(map(str, sorted(savings)))
    m["NOrSnFasterQ"] = str(sum(allms["Sn"][k] < 0.95 * allms["Or"][k] for k in ref))
    m["NOrSnSlowerQ"] = str(sum(allms["Sn"][k] > 1.05 * allms["Or"][k] for k in ref))
    if any_three:
        pend.update(("NOrSnWorkloads", "NOrHkWorkloads", "NOrSnFasterQ", "NOrSnSlowerQ"))
    block = [BEGIN] + [f"\\newcommand{{\\{k}}}{{{('\\pend{' + v + '}') if k in pend else v}\\xspace}}" for k, v in m.items()] + [END]
    print("\n".join(block))
    text = NUMS.read_text()
    if re.search(re.escape(BEGIN) + r".*?" + re.escape(END), text, re.S):
        new = re.sub(re.escape(BEGIN) + r".*?" + re.escape(END), lambda _: "\n".join(block), text, flags=re.S)
    else:
        new = text.rstrip("\n") + "\n" + "\n".join(block) + "\n"
    if write and new != text:
        NUMS.write_text(new)
        print("written", NUMS)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
