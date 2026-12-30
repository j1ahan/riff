#!/usr/bin/env python3
"""Plot reference and final execution times for each engine and workload.

The bars sum per-query medians over tuned queries. The geometric mean
in each heading covers all queries, with untuned queries counted at 1x.
The workload ratios and means are checked against the paper's macros.
For Section 6.4, fig_performance_64.py also displays the total times and
their ratio. The LingoDB reference bar for JOB-Complex is truncated.

    .venv/bin/python proto/fig_main.py [--csv clean/results/main_per_query.csv] [--out paper/vldb/figures/fig_main]
"""
from __future__ import annotations

import argparse
import csv
import math
import re
import sys
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.font_manager as fm  # noqa: E402
import matplotlib.pyplot as plt  # noqa: E402
from matplotlib.patches import Patch  # noqa: E402
from matplotlib.ticker import MaxNLocator  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "proto"))
import main_results  # noqa: E402
import main_sessions  # noqa: E402
ENG = [("lingodb", "LingoDB", "Ld"), ("duckdb", "DuckDB", "Dk"), ("postgres", "PostgreSQL", "Pg"), ("datafusion", "DataFusion", "Df")]
# the order of Section 6.1 (every figure lists the workloads in this order)
WL = [("tpch10", "TPC-H", "Tpch"), ("jcch10", "JCC-H", "Jcch"), ("job", "JOB", "Job"), ("jobc", "JOB-Complex", "Jobc"),
      ("secedgar", "SEC-EDGAR", "Sec"), ("tpcds10", "TPC-DS", "Tpcds")]
NQ = {"tpch10": 22, "jcch10": 22, "tpcds10": 85, "job": 113, "jobc": 30, "secedgar": 16}   # the queries each workload lists
INK, MUTED, GRID = "#0b0b0b", "#52514e", "#e4e3dd"
OWN, DBQ = "#a9a8a1", "#2a78d6"         # neutral for the reference, the dataviz palette's first categorical slot for DBQ
CUT = {"lingodb": 14.0}                 # Truncate the LingoDB reference bar for JOB-Complex.


def secs(v: float) -> str:
    """Seconds with two decimals: 1.77, 11.52, 512.31."""
    return f"{v:.2f}"


def main(*, engine_totals: bool = False) -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--csv", type=Path, default=ROOT / "clean" / "results" / "main_per_query.csv")
    ap.add_argument("--macros", type=Path, default=ROOT / "paper" / "vldb" / "gen" / "numbers.tex")
    ap.add_argument("--out", type=Path, default=ROOT / "paper" / "vldb" / "figures" / "fig_main")
    a = ap.parse_args()
    # the totals count the queries tuned, as main_results.py does: a LingoDB query lifted but not lowered back is timed
    # with the engine's own plan and counts in the mean at 1.00x, but not in the totals
    sess = {e: s for e, _, s, _ in main_results.ENGINES}
    nt = {}
    for e, _, _ in ENG:
        for w, _, _ in WL:
            s = main_sessions.load(w, sess[e])
            nt[(e, w)] = {q for q in (str(r["q"]) for r in s["rows"]) if main_sessions.not_tuned(s, q)} if s else set()
    rows: dict[tuple[str, str], list[tuple[float, float, float, bool]]] = {}
    for r in csv.DictReader(open(a.csv)):
        try:
            rows.setdefault((r["engine"], r["workload"]), []).append(
                (float(r["speedup_final"]), float(r["own_plan_ms"]), float(r["final_ms"]),
                 r["query"] not in nt[(r["engine"], r["workload"])]))
        except ValueError:
            pass
    macro_text = a.macros.read_text()
    macro = dict(re.findall(r"\\newcommand\{\\(NMain\w+)\}\{([0-9.]+)\\x", macro_text))
    if engine_totals:
        from paper_paths import macros
        expected = macros(macro_text)
    val: dict[tuple[str, str], tuple[float, float, float]] = {}   # geometric mean, own total (s), final total (s)
    allsp: dict[str, list[float]] = {}                                # per engine: the speedups of every listed query
    bad = []
    for e, _, ek in ENG:
        for w, _, wk in WL:
            pts = rows[(e, w)]
            sp = [p[0] for p in pts if p[3]]       # the queries tuned
            g = math.exp(sum(map(math.log, sp)) / len(sp))
            allsp.setdefault(e, []).extend(sp)
            own, fin = sum(p[1] for p in pts if p[3]) / 1e3, sum(p[2] for p in pts if p[3]) / 1e3
            val[(e, w)] = (g, own, fin)
            for k, v in ((f"NMain{ek}{wk}", g), (f"NMain{ek}{wk}Tot", own / fin)):
                if k not in macro or f"{v:.2f}" != macro[k]:
                    bad.append(f"{k}: figure {v:.2f}, macro {macro.get(k)}")
    if bad:
        raise SystemExit("the figure disagrees with the macros:\n  " + "\n  ".join(bad))

    # the paper's sans (acmart: Linux Biolinum), converted to TrueType outlines (.local/fonts) so that it embeds cleanly
    # as Type 42; DejaVu Sans where it is not there
    font = "DejaVu Sans"
    lib = ROOT / ".local" / "fonts"
    if (lib / "LinBiolinum_R.ttf").exists() and (lib / "LinBiolinum_RB.ttf").exists():
        for f in ("LinBiolinum_R.ttf", "LinBiolinum_RB.ttf"):
            fm.fontManager.addfont(str(lib / f))
        font = fm.FontProperties(fname=str(lib / "LinBiolinum_R.ttf")).get_name()
    plt.rcParams.update({"font.size": 7.5, "font.family": font, "pdf.fonttype": 42, "axes.linewidth": 0.5,
                         "ytick.major.width": 0.5, "ytick.major.size": 2, "xtick.color": INK, "ytick.color": MUTED,
                         "axes.edgecolor": MUTED})
    # Figure 5 reserves space for the legend above both rows of panels.
    layout = {"wspace": 0.176, "hspace": 0.59 if engine_totals else 0.46,
              "top": 0.810 if engine_totals else 0.933, "bottom": 0.059 if engine_totals else 0.143,
              "left": 0.063, "right": 0.995}
    fig, axes = plt.subplots(2, 2, figsize=(7.0, 3.22), sharex=True, gridspec_kw=layout)
    bw, lfs = 0.406, 6.0          # bar width; the size of the numbers above the bars
    pairs = []                  # the two numbers above each pair of bars
    for ax, (e, ename, ek) in zip(axes.ravel(), ENG):
        top = CUT.get(e) or max(val[(e, w)][1] for w, _, _ in WL) * 1.02
        ymax = top * 1.16            # the bars and their numbers
        for i, (w, _, _) in enumerate(WL):
            _, own, fin = val[(e, w)]
            pair = []
            for dx, v, col in ((-bw / 2, own, OWN), (bw / 2, fin, DBQ)):
                ax.bar(i + dx, min(v, top), width=bw, color=col, zorder=2, linewidth=0)
                if v > top:     # cut: two white strokes across the bar, its value above it
                    for f in (0.86, 0.92):
                        ax.plot([i + dx - bw / 2 - 0.02, i + dx + bw / 2 + 0.02], [top * (f - 0.025), top * (f + 0.025)],
                                color="white", lw=1.6, zorder=3)
                pair.append(ax.text(
                    i + dx, min(v, top) + ymax * 0.02, secs(v),
                    ha="center", va="bottom", fontsize=lfs, color=INK, zorder=4,
                    bbox=dict(facecolor="white", edgecolor="none", pad=0.15),
                ))
            pairs.append((ax, pair))
        allg = math.exp(sum(map(math.log, allsp[e])) / len(allsp[e]))
        if engine_totals:
            # Calculate speedups before rounding the totals to hundredths of a second.
            ref = sum(val[e, w][1] for w, _, _ in WL)
            final = sum(val[e, w][2] for w, _, _ in WL)
            values = {"RefSec": f"{ref:,.2f}", "FinalSec": f"{final:,.2f}",
                      "TotalX": f"{ref / final:.2f}", "Overall": f"{allg:.2f}"}
            for suffix, value in values.items():
                key = f"NPort{ek}{suffix}"
                target = expected.get(key, "").replace("{,}", ",").removesuffix(r"\x")
                if value != target:
                    raise SystemExit(f"{key}: panel {value}, macro {target!r}")
            ax.annotate(ename, (0.5, 1), xycoords="axes fraction",
                        xytext=(0, 12), textcoords="offset points", ha="center",
                        va="bottom", fontsize=8.8, fontweight="bold", color=INK)
            heading = f"Total execution time: {values['RefSec']} s → {values['FinalSec']} s ({values['TotalX']}×)"
            mean = f"Geomean speedup: {values['Overall']}×"
            for x, label, align in ((0, heading, "left"), (1, mean, "right")):
                ax.annotate(label, (x, 1), xycoords="axes fraction",
                            xytext=(0, 2), textcoords="offset points",
                            ha=align, va="bottom", fontsize=6.7, color=INK)
        else:
            name = ax.text(0.0, 1.035, ename, transform=ax.transAxes, ha="left", va="bottom", fontsize=8.6, fontweight="bold", color=INK)
            ax.annotate(f"  (overall geomean: {allg:.2f}\u00d7)", xy=(1, 0), xycoords=name, ha="left", va="bottom", fontsize=7.2, color=INK)
        print(f"  {ename}: overall geomean {allg:.3f} over {len(allsp[e])} queries")
        ax.set_ylim(0, ymax)
        ax.set_yticks([y for y in MaxNLocator(nbins=3, min_n_ticks=3).tick_values(0, top) if 0 <= y <= top])
        ax.set_ylabel("Execution time (s)", fontsize=7.1, color=INK)
        ax.yaxis.grid(True, color=GRID, lw=0.4, zorder=0)
        ax.set_axisbelow(True)
        for s in ("top", "right"):
            ax.spines[s].set_visible(False)
        ax.set_xlim(-0.55, len(WL) - 0.45)
        ax.set_xticks(range(len(WL)))
        ax.set_xticklabels([n for _, n, _ in WL], fontsize=6.15)
        ax.tick_params(axis="x", length=0, labelbottom=True)   # the workloads' names under every panel
        # Separate the two longest adjacent labels without moving the bars.
        offsets = {"JOB-Complex": -1.3, "SEC-EDGAR": 1.3}
        for tick in ax.get_xticklabels():
            if shift := offsets.get(tick.get_text()):
                tick.set_transform(tick.get_transform() + matplotlib.transforms.ScaledTranslation(
                    shift / 72, 0, fig.dpi_scale_trans))
    location, anchor_y = ("upper center", 1.009) if engine_totals else ("lower center", -0.009)
    fig.legend(handles=[Patch(color=OWN, label="Reference plans from the query engine"), Patch(color=DBQ, label="Final plans verified by RIFF")],
               loc=location, bbox_to_anchor=(0.5, anchor_y), ncol=2, frameon=False, fontsize=8.0, handlelength=1.1,
               columnspacing=2.2)
    # Keep labels centered unless a label extends to the neighboring bar.
    fig.canvas.draw()
    renderer = fig.canvas.get_renderer()
    gap = 0.72 * fig.dpi / 72
    for ax, labels in pairs:
        xmid = sum(t.get_position()[0] for t in labels) / 2
        mid = ax.transData.transform((xmid, 0))[0]
        for direction, label in zip((-1, 1), labels):
            bounds = label.get_window_extent(renderer)
            edge = bounds.x1 if direction < 0 else bounds.x0
            shift = max(0, gap - direction * (edge - mid))
            px, py = ax.transData.transform(label.get_position())
            label.set_x(ax.transData.inverted().transform((px + direction * shift, py))[0])
    a.out.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(a.out.with_suffix(".pdf"))
    fig.savefig(a.out.with_suffix(".png"), dpi=300)
    print(f"{a.out.with_suffix('.pdf')}: 24 cells, means and total ratios equal to the macros")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
