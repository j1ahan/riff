"""The \\NPort macros of Section 6.4 from the data of Figure fig:portability.

Run from the repository root:  .venv/bin/python -B proto/portability_64.py [--write]
Default: a dry run that prints the values and the block. --write replaces the block "section 6.4" of paper/vldb/gen/numbers.tex.

Same data as fig_performance_64.py draws: proto/main_results.py --unified with LingoDB's capped sessions (performance_64.capped),
per-query medians; geometric means and totals over the tuned queries (an untuned query is in neither).
  NPort*Overall                    overall geometric mean over all queries (the figure's "overall geomean")
  NPort*RefSec / FinalSec / TotalX sums of per-query medians in seconds (two decimals), and the ratio of the unrounded sums
  NPort*Best / BestX               workload with the largest geometric mean speedup and that speedup
  NPortImproved / NPortTotal       engine-workload cells whose total time drops by more than 5% and whose geometric mean exceeds
                                   1.05x / all cells; the text names the exceptions (DuckDB TPC-H and TPC-DS), which is checked
  NPortLdSavingsPct                LingoDB, JOB-Complex: Queries 10, 12, 14 as a share of the net time saved (sum of own - final)
  NPortDfSavingsPct                DataFusion, JOB-Complex: Query 25 as a share of the net time saved
  NPortLdRetested                  LingoDB plans changed by the eight-worker cap whose acceptance test was repeated
                                   (proto/runs/device/x8fb_<W>_lingo/fallback.json, `pairs`)
"""
import csv
import json
import math
import re
import sys
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch

import performance_64 as measurements

ROOT = measurements.ROOT
sys.path.insert(0, str(ROOT / "proto"))
import fig_main  # noqa: E402
import main_results  # noqa: E402
import main_sessions  # noqa: E402

from paper_paths import IN_PAPER, NUMS  # noqa: E402
BEGIN, END = "% >>> section 6.4", "% <<< section 6.4"
HEADER = BEGIN + " (proto/portability_64.py: same capped sessions and per-query medians as fig_portability.pdf)"


def main() -> int:
    write = sys.argv[1:] == ["--write"]
    assert write or not sys.argv[1:]
    measurements.load = main_sessions.load
    with TemporaryDirectory() as tmp, patch.object(main_sessions, "load", measurements.capped):
        with patch.object(sys, "argv", ["main_results.py", "--unified", "--out", tmp]):
            if main_results.main():
                raise SystemExit("main_results.py failed")
        rows = list(csv.DictReader(open(Path(tmp) / "main_per_query.csv")))
        sess = {e: s for e, _, s, _ in main_results.ENGINES}
        nt = {}
        for e, _, _ in fig_main.ENG:
            for w, _, _ in fig_main.WL:
                s = main_sessions.load(w, sess[e])
                nt[(e, w)] = {q for q in (str(r["q"]) for r in s["rows"]) if main_sessions.not_tuned(s, q)} if s else set()
    pts: dict = {}
    for r in rows:
        try:
            pts.setdefault((r["engine"], r["workload"]), []).append(
                (r["query"], float(r["speedup_final"]), float(r["own_plan_ms"]), float(r["final_ms"]), r["query"] not in nt[(r["engine"], r["workload"])]))
        except ValueError:
            pass
    allsp, cells = {}, {}
    for e, _, _ in fig_main.ENG:
        for w, _, _ in fig_main.WL:
            p = pts[(e, w)]
            sp = [x[1] for x in p if x[4]]         # the queries tuned
            g = math.exp(sum(map(math.log, sp)) / len(sp))
            own, fin = sum(x[2] for x in p if x[4]), sum(x[3] for x in p if x[4])
            allsp.setdefault(e, []).extend(sp)
            cells[(e, w)] = (g, own, fin)
    overall = {e: math.exp(sum(map(math.log, v)) / len(v)) for e, v in allsp.items()}
    if min(overall, key=overall.get) != "duckdb" or max(overall, key=overall.get) != "postgres":
        raise SystemExit(f"the range no longer runs from DuckDB to PostgreSQL: {overall}")
    better = {c for c, (g, own, fin) in cells.items() if g > 1.05 and fin < 0.95 * own}
    if set(cells) - better != {("duckdb", "tpch10"), ("duckdb", "tpcds10")}:
        raise SystemExit(f"the exceptions are no longer DuckDB TPC-H and TPC-DS: {sorted(set(cells) - better)}")

    def share(e: str, qs: set) -> float:
        saved = {x[0]: x[2] - x[3] for x in pts[(e, "jobc")]}
        return 100.0 * sum(v for q, v in saved.items() if q in qs) / sum(saved.values())
    retested = sum(len(json.loads((main_sessions.DEV / f"x8fb_{w}_lingo/fallback.json").read_text())["pairs"]) for w, _, _ in fig_main.WL)
    m = {"NPortImproved": str(len(better)), "NPortTotal": str(len(cells)),
         "NPortLdSavingsPct": f"{share('lingodb', {'10', '12', '14'}):.0f}", "NPortDfSavingsPct": f"{share('datafusion', {'25'}):.0f}",
         "NPortLdRetested": str(retested)}
    # the engine-query combinations tuned and not tuned (a query without a timing, or one the loop marks as not tuned)
    tuned = sum(1 for p in pts.values() for x in p if x[4])
    listed = len(fig_main.ENG) * sum(fig_main.NQ[w] for w, _, _ in fig_main.WL)
    if (tuned, listed) != (1132, 1152):
        raise SystemExit(f"tuned combinations: {tuned} of {listed}; the text says 1,132 of 1,152, 20 untuned")
    m.update(NPortCombos=f"{listed:,}".replace(",", "{,}"), NPortTuned=f"{tuned:,}".replace(",", "{,}"), NPortUntuned=str(listed - tuned))
    # Check the exclusions against the cases documented in docs/QUERIES.md.
    # Q30 on PostgreSQL and Q72 on DataFusion timed out during tuning.
    excluded = set()
    for (engine, workload), plans in pts.items():
        main_results.ldb.set_workload(workload)
        done = {q for q, _, _, _, is_tuned in plans if is_tuned}
        excluded.update((engine, workload, q) for q in set(main_results.ldb.all_queries()) - done)
    timeouts = ({("postgres", w, q) for w in ("tpch10", "jcch10") for q in ("17", "20")}
                | {("postgres", "tpcds10", q) for q in ("1", "6", "30", "81", "95")}
                | {(e, "jcch10", "21") for e in ("duckdb", "datafusion", "lingodb")}
                | {("datafusion", "tpcds10", "72")})
    pg_sql = {("postgres", "tpcds10", q) for q in ("70", "86")}
    ld_columns = ({("lingodb", w, "8") for w in ("tpch10", "jcch10", "tpcds10")}
                  | {("lingodb", "tpcds10", q) for q in ("23a", "23b")})
    changed = excluded ^ (timeouts | pg_sql | ld_columns)
    if changed:
        raise SystemExit(f"Review the Section 6.4 exclusions: {sorted(changed)}")
    m.update(NPortTimeouts=str(len(timeouts)), NPortLdDuplicates=str(len(ld_columns)))
    names = dict(tpch10="TPC-H", jcch10="JCC-H", tpcds10="TPC-DS", job="JOB", jobc="JOB-Complex", secedgar="SEC-EDGAR")
    for engine, code in (("postgres", "Pg"), ("duckdb", "Dk"), ("lingodb", "Ld"), ("datafusion", "Df")):
        workloads = {w: v for (e, w), v in cells.items() if e == engine}
        best = max(workloads, key=lambda w: workloads[w][0])
        ref = sum(v[1] for v in workloads.values())
        final = sum(v[2] for v in workloads.values())
        prefix = f"NPort{code}"
        m[prefix + "RefSec"] = f"{ref / 1000:,.2f}".replace(",", "{,}")
        m[prefix + "FinalSec"] = f"{final / 1000:,.2f}".replace(",", "{,}")
        m[prefix + "TotalX"] = f"{ref / final:.2f}\\x"
        m[prefix + "Overall"] = f"{overall[engine]:.2f}\\x"
        m[prefix + "Best"] = names[best]
        m[prefix + "BestX"] = f"{workloads[best][0]:.2f}\\x"
    print(f"overall {({e: round(v, 3) for e, v in overall.items()})}; LingoDB JOB-C share {share('lingodb', {'10', '12', '14'}):.1f}%, "
          f"DataFusion Q25 share {share('datafusion', {'25'}):.1f}%")
    block = [HEADER, "% JOB-Complex shares of net time saved: LingoDB Q10/12/14 and DataFusion Q25."]
    block += [f"\\newcommand{{\\{k}}}{{{v}\\xspace}}" for k, v in m.items()] + [END]
    text = NUMS.read_text()
    if not re.search(re.escape(BEGIN) + r".*?" + re.escape(END), text, re.S):
        if IN_PAPER:
            raise SystemExit(f"no block {BEGIN!r} in {NUMS}")
        text = text.rstrip("\n") + ("\n" if text.strip() else "") + BEGIN + "\n" + END + "\n"   # the artifact: a new block
    new = re.sub(re.escape(BEGIN) + r".*?" + re.escape(END), lambda _: "\n".join(block), text, flags=re.S)
    print("\n".join(block))
    if write and new != text:
        NUMS.write_text(new)
        print("written", NUMS)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
