"""The \\NPort macros of Section 6.4 from the data of Figure fig:portability.

Run from the repository root:  .venv/bin/python -B proto/portability_64.py [--write]
Default: a dry run that prints the values and the block. --write replaces the block "section 6.4" of paper/vldb/gen/numbers.tex.

Same data as fig_performance_64.py draws: proto/main_results.py --unified with LingoDB's capped sessions (performance_64.capped),
per-query medians; every listed query counts in a geometric mean, an untuned one at 1.00x; totals over the tuned queries.
  NPortDkOverall, NPortPgOverall   the overall geometric mean of DuckDB and PostgreSQL over all their queries (the figure's
                                   "overall geomean"); the text says the range runs from DuckDB to PostgreSQL, which is checked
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
            sp = [x[1] for x in p] + [1.0] * (fig_main.NQ[w] - len(p))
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
    m = {"NPortDkOverall": f"{overall['duckdb']:.2f}\\x", "NPortPgOverall": f"{overall['postgres']:.2f}\\x",
         "NPortImproved": str(len(better)), "NPortTotal": str(len(cells)),
         "NPortLdSavingsPct": f"{share('lingodb', {'10', '12', '14'}):.0f}", "NPortDfSavingsPct": f"{share('datafusion', {'25'}):.0f}",
         "NPortLdRetested": str(retested)}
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
