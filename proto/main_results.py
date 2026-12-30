#!/usr/bin/env python3
"""The main table as it stands: every finished timing session of the main runs (four engines x six workloads), per
query and per cell, written for the clean repository (clean/results/README.md, clean/results/main_per_query.csv).

Sessions (proto/runs/device): DuckDB xd_<W>_duck_gate_cf1, DataFusion xd_<W>_df_cf1, PostgreSQL xp_<W>_pgm_cf1,
LingoDB xl_<W>_cf1; each with retime_set.json (per query and arm the median of five interleaved executions) and
fallback.json (the separate test after tuning: the tuned plan is kept only if it is at least 3% faster than the
engine's own plan over three interleaved pairs). The loops: ir2_haiku_<W>_<engine tag>_cf1/summary.md. PostgreSQL's
rerun (xp_<W>_pgm_cf2) is spliced in per query by proto/main_sessions.py.

    .venv/bin/python proto/main_results.py [--out clean/results]
"""
from __future__ import annotations

import argparse
import csv
import json
import math
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "proto"))
import ldb  # noqa: E402
import main_sessions  # noqa: E402

D = ROOT / "proto" / "runs" / "device"
ENGINES = [("duckdb", "DuckDB 2.0.1", "xd_{w}_duck_gate_cf1", "ir2_haiku_{w}_duck_gate_cf1"),
           ("datafusion", "DataFusion 47", "xd_{w}_df_cf1", "ir2_haiku_{w}_df_cf1"),
           ("postgres", "PostgreSQL 19", "xp_{w}_pgm_cf1", "ir2_haiku_{w}_pgm_cf1"),
           ("lingodb", "LingoDB", "xl_{w}_cf1", "ir2_haiku_{w}_lingo_blind_cf1")]
WORKLOADS = [("job", "JOB"), ("jobc", "JOB-Complex"), ("secedgar", "SEC-EDGAR"), ("tpch10", "TPC-H SF10"), ("jcch10", "JCC-H SF10"),
             ("tpcds10", "TPC-DS SF10")]
# The unified final timing (xu_1214.sh + xu_fix_1214.sh): one session per cell, xu_<W>_<e>_u1, with every arm
# Section 6 compares; PostgreSQL's loop arm is u1merged_<W>_pgm (the rerun spliced in), so nothing is spliced here.
ENGINES_U = [("duckdb", "DuckDB 2.0.1", "xu_{w}_duck_u1", "ir2_haiku_{w}_duck_gate_cf1"),
             ("datafusion", "DataFusion 47", "xu_{w}_df_u1", "ir2_haiku_{w}_df_cf1"),
             ("postgres", "PostgreSQL 19", "xu_{w}_pg_u1", "ir2_haiku_{w}_pgm_cf1"),
             ("lingodb", "LingoDB", "xu_{w}_lingo_u1", "ir2_haiku_{w}_lingo_blind_cf1")]
EXTRA = {"hints": "hints_ms", "loop_meas": "loop_measured_ms", "rules": "rules_ms", "oracle1": "exact_base_cardinalities_ms",
         "identity_est": "duckdb_estimates_identity_ms", "loop_est": "duckdb_estimates_loop_ms"}


def gm(xs: list[float]) -> float | None:
    xs = [x for x in xs if x and x > 0]
    return math.exp(sum(map(math.log, xs)) / len(xs)) if xs else None


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", type=Path, default=ROOT / "clean" / "results")
    ap.add_argument("--macros", type=Path, help="also write the paper's \\NMain... macros to this file")
    ap.add_argument("--unified", action="store_true", help="the unified sessions xu_<W>_<e>_u1 instead of the first ones")
    a = ap.parse_args()
    global ENGINES
    if a.unified:
        ENGINES = ENGINES_U
    rows, cells = [], {}
    for w, wl in WORKLOADS:
        ldb.set_workload(w)
        listed = [str(q) for q in ldb.all_queries()]
        for e, el, sess, loop in ENGINES:
            s = main_sessions.load(w, sess)
            if s is None:
                continue
            fb = s["fallback"]
            own_set = s["own"]
            c = {"queries": len(listed), "timed": 0, "own": 0.0, "tuned": 0.0, "final": 0.0, "ratios": [], "ratios_final": [],
                 "aa": [], "faster": 0, "slower": 0, "fallback_own": len(own_set), "failed": 0, "extra": {}, "fallback": fb,
                 "wrong": s["wrong"], "sessions": s["sessions"]}
            for r in sorted(s["rows"], key=lambda r: ldb.qkey(str(r["q"]))):
                q, slot, plans = str(r["q"]), r["slot"], r["plans"]
                ms = {arm: (plans[i]["ms"] if plans[i].get("ok") else None) for arm, i in slot.items()}
                own, tuned = ms.get("start"), ms.get("loop")
                if own is None or tuned is None:
                    c["failed"] += 1
                    continue
                kept = q not in own_set
                final = tuned if kept else own
                c["timed"] += 1
                nt = main_sessions.not_tuned(s, q)   # LingoDB: lifted but not lowered back, so not tuned
                c["not_tuned"] = c.get("not_tuned", 0) + nt
                if not nt:   # the figure's totals (make_main_fig.py): over the queries tuned
                    c["own_t"], c["final_t"] = c.get("own_t", 0.0) + own, c.get("final_t", 0.0) + final
                c["own"] += own
                c["tuned"] += tuned
                c["final"] += final
                c["ratios"].append(own / tuned)
                c["ratios_final"].append(own / final)
                if not nt:
                    c.setdefault("ratios_tuned", []).append(own / final)
                if ms.get("start_again"):
                    c["aa"].append(own / ms["start_again"])
                c["faster"] += own / final > 1.05
                c["slower"] += own / final < 1 / 1.05
                for arm in EXTRA:
                    if arm in ms and ms[arm]:
                        c["extra"].setdefault(arm, []).append(own / ms[arm])
                row = {"engine": e, "workload": w, "query": q, "own_plan_ms": round(own, 3),
                       "own_plan_again_ms": round(ms["start_again"], 3) if ms.get("start_again") else "",
                       "own_plan_through_dbq_ms": round(ms["identity"], 3) if ms.get("identity") else "",
                       "tuned_plan_ms": round(tuned, 3), "fallback_decision": ("kept" if kept else "own plan") if fb else "",
                       "final_ms": round(final, 3), "speedup_final": round(own / final, 4)}
                for arm, col in EXTRA.items():
                    row[col] = round(ms[arm], 3) if ms.get(arm) else ""
                rows.append(row)
            c["calls"] = c["cost"] = c["executed"] = None   # every loop the cell's rows come from (a rerun's included)
            loops = [lp for lp in (s["loops"] or []) if (lp / "summary.md").exists()]
            if not loops or any(not (lp / "summary.md").exists() for lp in (s["loops"] or [])):
                # a merged loop folder has no summary: the loops it was merged from (PostgreSQL: cf1 and its rerun cf2), beside
                # the later loops of single queries, which have their own
                first = [D / loop.format(w=w)] + ([D / loop.format(w=w).replace("_cf1", "_cf2")] if (D / loop.format(w=w).replace("_cf1", "_cf2")).exists() else [])
                loops = first + [lp for lp in loops if lp not in first]
            for lp in loops:
                txt = (lp / "summary.md").read_text() if (lp / "summary.md").exists() else ""
                m = re.search(r"(\d+) model calls, \$([\d.]+)", txt)
                if m:
                    c["calls"], c["cost"] = (c["calls"] or 0) + int(m.group(1)), (c["cost"] or 0.0) + float(m.group(2))
                m = re.search(r"executed (\d+)", txt)
                if m:
                    c["executed"] = (c["executed"] or 0) + int(m.group(1))
            # the mean over the queries tuned (an untuned query is left out of the means as it is left out of the totals)
            c["gm_all"] = gm(c.get("ratios_tuned", []))
            c["gm_listed"] = gm(c["ratios_final"] + [1.0] * (len(listed) - c["timed"]))
            c["gm_timed_before"] = gm(c["ratios"])
            c["gm_aa"] = gm(c["aa"])
            c["by_q"] = {r["query"]: r for r in rows if r["engine"] == e and r["workload"] == w}
            cells[(w, e)] = c
    a.out.mkdir(parents=True, exist_ok=True)
    cols = ["engine", "workload", "query", "own_plan_ms", "own_plan_again_ms", "own_plan_through_dbq_ms", "tuned_plan_ms", "fallback_decision",
            "final_ms", "speedup_final"] + list(EXTRA.values())
    with open(a.out / "main_per_query.csv", "w", newline="") as fo:
        wr = csv.DictWriter(fo, fieldnames=cols)
        wr.writeheader()
        wr.writerows(rows)
    fx = lambda x, d=2: "" if x is None else f"{x:.{d}f}"   # noqa: E731
    L = ["# Main results: tuned plans against each engine's own plan", "",
         "Every timing comes from one machine: 8 dedicated cores of an AMD Ryzen 9 9950X (16 virtual CPUs), 128 GB, Ubuntu 24.04. "
         "DuckDB, DataFusion and LingoDB run with 8 threads; PostgreSQL uses its parallel query defaults. The tuner is Claude Haiku 5.5 "
         "behind the Lean verifier, 3 rounds of 4 schedules per query, on the optimizer's estimates only (the main loop of every engine).",
         "",
         "A timing session runs each plan once untimed, then times every distinct plan of a query in five interleaved rounds; a plan's "
         "time is the median of its five executions. The engine's own plan is timed a second time (A/A) to show the noise. After tuning, "
         "a separate test keeps the tuned plan only if it is at least 3% faster than the engine's own plan over three interleaved pairs; "
         "otherwise the engine's own plan stays (`final`). A query that the engine's own plan cannot run within the time limits, or that the "
         "adapter cannot translate, is not tuned and is left out of the totals and of the means (docs/QUERIES.md lists these queries). "
         "Every execution's result is compared "
         "with DuckDB's. PostgreSQL: the queries whose translation changed with the adapter's later fixes (outer, semi and anti joins "
         "decided outside the reorderable blocks; result columns named) were tuned and timed again in a second session with the same "
         "budget; their rows come from that session, and the model calls of both passes are counted.", "",
         f"Cells finished: {len(cells)} of {len(ENGINES) * len(WORKLOADS)}."
         + (" The others are running or queued." if len(cells) < len(ENGINES) * len(WORKLOADS) else ""), "",
         "## Per cell", "",
         "Totals are sums of the per-query medians over the queries tuned (a LingoDB query whose plan the adapter reads but cannot "
         "lower back is timed, not tuned, and left out of the totals). Mean speed-up: geometric mean of own / final over the queries "
         "tuned; before fallback: over the timed queries, tuned plan without the fallback test.", "",
         "| engine | workload | queries timed / listed | own plans, total s | final plans, total s | total ratio | mean speed-up | before fallback | A/A | faster > 5% | slower > 5% | own plan kept by the fallback test | wrong results | model calls, $ |",
         "|---|---|---|---|---|---|---|---|---|---|---|---|---|---|"]
    for w, wl in WORKLOADS:
        for e, el, _, _ in ENGINES:
            c = cells.get((w, e))
            if c is None:
                L.append(f"| {el} | {wl} | (running or queued) | | | | | | | | | | | |")
                continue
            calls = f"{c['calls']}, {c['cost']:.2f}" if c["calls"] is not None else ""
            own_t, fin_t = c.get("own_t", 0.0), c.get("final_t", 0.0)   # the totals over the queries tuned, as the figure's
            L.append(f"| {el} | {wl} | {c['timed']} / {c['queries']} | {own_t / 1000:.2f} | {fin_t / 1000:.2f} | "
                     f"{own_t / max(fin_t, 1e-9):.2f}x | {fx(c['gm_all'], 3)}x | {fx(c['gm_timed_before'], 3)}x | {fx(c['gm_aa'], 3)}x | "
                     f"{c['faster']} | {c['slower']} | {c['fallback_own']} | {c['wrong']} | {calls} |")
    L += ["", "## Other arms of the same sessions", "",
          "Geometric mean of own / arm over the timed queries.", "",
          "| engine | workload | arm | mean speed-up |", "|---|---|---|---|"]
    names = {"hints": "best of Bao's 49 hint sets per query", "loop_meas": "the loop with measured cardinalities",
             "rules": "the rule-based tuner (the loop's default policies alone)", "oracle1": "LingoDB's optimizer with the exact cardinality of every base table",
             "identity_est": "DuckDB re-planning its own plan with its estimates", "loop_est": "the tuned plan re-planned with DuckDB's estimates"}
    for (w, e), c in cells.items():
        for arm, xs in c["extra"].items():
            L.append(f"| {dict((x[0], x[1]) for x in ENGINES)[e]} | {dict(WORKLOADS)[w]} | {names.get(arm, arm)} | {fx(gm(xs), 3)}x |")
    if (a.out / "fig_totals.png").exists():
        L += ["", "## Total time per engine and workload", "",
              "For each engine and workload: the total execution time, in seconds, of the reference plans (the engine's own plans, "
              "grey) and of the final plans with RIFF (blue), over the queries tuned; the totals of the table above (`fig_totals.pdf`). "
              "Above the bars, the geometric mean speedup of each workload (the table's mean speed-up); next to each engine's name, "
              "the geometric mean over all queries of the six workloads.", "",
              "![Total execution time of the reference plans and of the final plans with RIFF](fig_totals.png)"]
    L += ["", "## Per query", "",
          "`main_per_query.csv`, one line per engine, workload and query timed, times in milliseconds (medians of five executions):",
          "`own_plan_ms` the engine's own plan; `own_plan_again_ms` the same plan timed again (A/A); `own_plan_through_dbq_ms` the engine's own "
          "plan written into the IR and back; `tuned_plan_ms` the plan the tuner kept; `fallback_decision` and `final_ms` after the fallback "
          "test; `speedup_final` own / final; then the other arms where a session has them.", ""]
    (a.out / "README.md").write_text("\n".join(L) + "\n")
    print(f"{len(cells)} cells, {len(rows)} query rows -> {a.out}")
    if a.macros:
        write_macros(cells, a.macros)
        print(f"macros -> {a.macros}")
    for (w, e), c in sorted(cells.items()):
        print(f"  {e:10s} {w:9s} timed {c['timed']:3d}/{c['queries']:3d}  own {c['own'] / 1000:8.2f} s  final {c['final'] / 1000:8.2f} s  "
              f"mean {fx(c['gm_all'], 3)}x  before {fx(c['gm_timed_before'], 3)}x  A/A {fx(c['gm_aa'], 3)}x")
    return 0


EKEY = {"duckdb": "Dk", "datafusion": "Df", "postgres": "Pg", "lingodb": "Ld"}
WKEY = {"job": "Job", "jobc": "Jobc", "secedgar": "Sec", "tpch10": "Tpch", "jcch10": "Jcch", "tpcds10": "Tpcds"}
WSHORT = {"job": "JOB", "jobc": "JOB-Complex", "secedgar": "SEC-EDGAR", "tpch10": "TPC-H", "jcch10": "JCC-H", "tpcds10": "TPC-DS"}


def write_macros(cells: dict, path: Path) -> None:
    """The main result as \\N macros for paper/vldb/gen/numbers.tex (same numbers as README.md):
      NMain<E><W>       geometric mean of own / final over every query of the workload (untuned at 1.00x), e.g. NMainPgJobc
      NMain<E><W>Tuned  queries tuned (timed, and not marked not_tuned by the loop) of NMain<E><W>Q listed
      NMain<E><W>Tot    total time of the own plans / total time of the final plans, over the queries tuned (as Figure fig:main)
      NMain<E><W>Before geometric mean over the queries timed, tuned plan before the fallback test
      NMainMin/Max(+Cell "DuckDB, TPC-H"), NMainTotMax(+Cell), NMainAAPct (largest |A/A - 1| of a cell, %), NMainWrong
      NMainDkId<W>      DuckDB's own plan written into the IR and back: own / identity over the queries timed (and Min/Max)
      NMainHints<W>     PostgreSQL, best of Bao's hint sets per query, own / hints, over the queries timed with a hint plan
      NMainPgLoop<W>    PostgreSQL's tuned plans (before the fallback test) over the same queries
    """
    names = {e: el.split()[0] for e, el, _, _ in ENGINES}
    m: dict[str, str] = {}
    xv = lambda v: f"{v:.2f}\\x"   # noqa: E731
    for (w, e), c in cells.items():
        k = f"NMain{EKEY[e]}{WKEY[w]}"
        m[k] = xv(c["gm_all"])
        m[k + "Tuned"], m[k + "Q"] = str(c["timed"] - c.get("not_tuned", 0)), str(c["queries"])
        m[k + "Tot"] = xv(c["own_t"] / c["final_t"])
        m[k + "Before"] = xv(c["gm_timed_before"])
    cell = lambda w, e: f"{names[e]}, {WSHORT[w]}"   # noqa: E731
    lo = min(cells, key=lambda k: cells[k]["gm_all"])
    hi = max(cells, key=lambda k: cells[k]["gm_all"])
    tot = max(cells, key=lambda k: cells[k]["own_t"] / cells[k]["final_t"])
    m.update({"NMainMin": xv(cells[lo]["gm_all"]), "NMainMinCell": cell(*lo), "NMainMax": xv(cells[hi]["gm_all"]),
              "NMainMaxCell": cell(*hi), "NMainTotMax": xv(cells[tot]["own_t"] / cells[tot]["final_t"]), "NMainTotMaxCell": cell(*tot),
              "NMainAAPct": f"{max(abs(c['gm_aa'] - 1) for c in cells.values() if c['gm_aa']) * 100:.1f}",
              "NMainWrong": str(sum(c["wrong"] for c in cells.values()))})
    ids = {}
    for (w, e), c in cells.items():
        if e == "duckdb":
            xs = [float(r["own_plan_ms"]) / float(r["own_plan_through_dbq_ms"]) for r in c["by_q"].values() if r["own_plan_through_dbq_ms"]]
            if xs:
                ids[w] = gm(xs)
                m[f"NMainDkId{WKEY[w]}"] = xv(ids[w])
        if e == "datafusion":   # the own plan run through dbq against the engine running the SQL text, and the tuning over it
            rs = [r for r in c["by_q"].values() if r["own_plan_through_dbq_ms"]]
            if rs:
                own_t, id_t, fin_t = (sum(float(r[k]) for r in rs) for k in ("own_plan_ms", "own_plan_through_dbq_ms", "final_ms"))
                m[f"NMainDfId{WKEY[w]}"] = xv(gm([float(r["own_plan_ms"]) / float(r["own_plan_through_dbq_ms"]) for r in rs]))
                m[f"NMainDfId{WKEY[w]}Tot"] = xv(own_t / id_t)
                m[f"NMainDfOverId{WKEY[w]}"] = xv(gm([float(r["own_plan_through_dbq_ms"]) / float(r["final_ms"]) for r in rs]))
                m[f"NMainDfOverId{WKEY[w]}Tot"] = xv(id_t / fin_t)
        if e == "postgres":
            both = [r for r in c["by_q"].values() if r["hints_ms"]]
            if both:
                m[f"NMainHints{WKEY[w]}"] = xv(gm([float(r["own_plan_ms"]) / float(r["hints_ms"]) for r in both]))
                m[f"NMainPgLoop{WKEY[w]}"] = xv(gm([float(r["own_plan_ms"]) / float(r["tuned_plan_ms"]) for r in both]))
    if ids:
        m["NMainDkIdMin"], m["NMainDkIdMax"] = xv(min(ids.values())), xv(max(ids.values()))
    path.write_text("% the main result (proto/main_results.py --macros); generated, do not edit by hand\n"
                    + "".join(f"\\newcommand{{\\{k}}}{{{v}\\xspace}}\n" for k, v in sorted(m.items())))


if __name__ == "__main__":
    raise SystemExit(main())
