#!/usr/bin/env python3
"""The main figure of Section 6.4 (fig:portability), a full-width bar chart: one panel per engine, two
per row; per workload, the total execution time of the queries tuned with the engine's own plans (left bar) and with
the final plans (right bar), each with its time in seconds (two decimals) above it. Above the bars, the geometric mean
speedup of each workload (every listed query, an untuned one at 1.00x: \\NMain<E><W>), and next to the engine's name the
geometric mean over all queries of the six workloads. The totals' ratios (\\NMain<E><W>Tot) and the
means are checked here against the macros so that the figure and the text come from the same data.
LingoDB's own plans on JOB-Complex are cut (the hash defect of Section 6.2).
Data: clean/results/main_per_query.csv, written by proto/main_results.py from the timing sessions. Every bar is checked
against the macros in paper/vldb/gen/numbers.tex, so the figure cannot disagree with the text.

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
WL = [("tpch10", "TPC-H", "Tpch"), ("jcch10", "JCC-H", "Jcch"), ("tpcds10", "TPC-DS", "Tpcds"), ("job", "JOB", "Job"),
      ("jobc", "JOB-Complex", "Jobc"), ("secedgar", "SEC-EDGAR", "Sec")]
NQ = {"tpch10": 22, "jcch10": 22, "tpcds10": 85, "job": 113, "jobc": 30, "secedgar": 16}   # the queries each workload lists
INK, MUTED, GRID = "#0b0b0b", "#52514e", "#e4e3dd"
OWN, DBQ = "#a9a8a1", "#2a78d6"         # neutral for the reference, the dataviz palette's first categorical slot for DBQ
CUT = {"lingodb": 14.0}                 # LingoDB's axis ends here: its own plans on JOB-Complex take 46 s (hash defect)


def secs(v: float) -> str:
    """Seconds with two decimals: 1.77, 11.52, 512.31."""
    return f"{v:.2f}"


def main() -> int:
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
    macro = dict(re.findall(r"\\newcommand\{\\(NMain\w+)\}\{([0-9.]+)\\x", a.macros.read_text()))
    val: dict[tuple[str, str], tuple[float, float, float]] = {}   # geometric mean, own total (s), final total (s)
    allsp: dict[str, list[float]] = {}                                # per engine: the speedups of every listed query
    bad = []
    for e, _, ek in ENG:
        for w, _, wk in WL:
            pts = rows[(e, w)]
            sp = [p[0] for p in pts] + [1.0] * (NQ[w] - len(pts))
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
    fig, axes = plt.subplots(2, 2, figsize=(7.0, 3.45), sharex=True,
                             gridspec_kw={"wspace": 0.19, "hspace": 0.42, "top": 0.89, "bottom": 0.065, "left": 0.07, "right": 0.995})
    bw, lfs = 0.4, 5.4          # bar width; the size of the numbers above the bars
    pairs = []                  # the two numbers above each pair of bars
    for k, (ax, (e, ename, _)) in enumerate(zip(axes.ravel(), ENG)):
        top = CUT.get(e) or max(val[(e, w)][1] for w, _, _ in WL) * 1.02
        ymax = top * 1.16            # the bars and their numbers
        yrule, ygeo = top * 1.21, top * 1.27   # above them: a rule and the workloads' geometric means
        for i, (w, _, _) in enumerate(WL):
            g, own, fin = val[(e, w)]
            pair = []
            for dx, v, col in ((-bw / 2, own, OWN), (bw / 2, fin, DBQ)):
                ax.bar(i + dx, min(v, top), width=bw, color=col, zorder=2, linewidth=0)
                if v > top:     # cut: two white strokes across the bar, its value above it
                    for f in (0.86, 0.92):
                        ax.plot([i + dx - bw / 2 - 0.02, i + dx + bw / 2 + 0.02], [top * (f - 0.025), top * (f + 0.025)],
                                color="white", lw=1.6, zorder=3)
                pair.append(ax.text(i + dx, min(v, top) + ymax * 0.02, secs(v), ha="center", va="bottom", fontsize=lfs, color=INK, zorder=4))
            pairs.append((ax, pair))
            ax.text(i, ygeo, f"{g:.2f}\u00d7", ha="center", va="center", fontsize=6.6, color=INK, zorder=4)
        ax.plot([-0.45, len(WL) - 0.55], [yrule, yrule], color=MUTED, lw=0.5, clip_on=False, zorder=3)
        # the row's name beside every panel (also on the right)
        ax.text(-0.012, ygeo, "geomean", transform=ax.get_yaxis_transform(), ha="right", va="center", fontsize=6.6, color=INK)
        allg = math.exp(sum(map(math.log, allsp[e])) / len(allsp[e]))
        name = ax.text(0.0, 1.035, ename, transform=ax.transAxes, ha="left", va="bottom", fontsize=8, fontweight="bold", color=INK)
        ax.annotate(f"  (overall geomean: {allg:.2f}\u00d7)", xy=(1, 0), xycoords=name, ha="left", va="bottom", fontsize=7.2, color=INK)
        print(f"  {ename}: overall geomean {allg:.3f} over {len(allsp[e])} queries")
        ax.set_ylim(0, ygeo + (ygeo - yrule))
        ax.set_yticks([y for y in MaxNLocator(nbins=3, min_n_ticks=3).tick_values(0, top) if 0 <= y <= top])
        # the axis title of every panel, centred on the bars (not on the band of means above them)
        ax.set_ylabel("execution time (s)", fontsize=6.6, color=INK)
        ax.yaxis.label.set_y(top / 2 / (ygeo + (ygeo - yrule)))   # x stays automatic: left of the widest tick label
        ax.yaxis.grid(True, color=GRID, lw=0.4, zorder=0)
        ax.set_axisbelow(True)
        for s in ("top", "right"):
            ax.spines[s].set_visible(False)
        ax.set_xlim(-0.55, len(WL) - 0.45)
        ax.set_xticks(range(len(WL)))
        ax.set_xticklabels([n for _, n, _ in WL], fontsize=6.1)
        ax.tick_params(axis="x", length=0, labelbottom=True)   # the workloads' names under every panel
    fig.legend(handles=[Patch(color=OWN, label="Reference plans from query engine"), Patch(color=DBQ, label="Final plans verified by RIFF")],
               loc="upper center", bbox_to_anchor=(0.53, 1.0), ncol=2, frameon=False, fontsize=7.5, handlelength=1.1,
               columnspacing=1.6)
    # each number is centred on its bar; only where the two numbers of a pair would overlap do they move apart, each by half
    # the overlap plus 0.6 pt (numbers off their bars look crooked)
    fig.canvas.draw()
    r = fig.canvas.get_renderer()
    gap = 0.6 * fig.dpi / 72
    for ax, (lt, rt) in pairs:
        bl, br = lt.get_window_extent(r), rt.get_window_extent(r)
        over = bl.x1 + gap - br.x0
        if over > 0 and min(bl.y1, br.y1) > max(bl.y0, br.y0):
            inv = ax.transData.inverted()
            for t, d in ((lt, -over / 2), (rt, over / 2)):
                x, y = t.get_position()
                px, py = ax.transData.transform((x, y))
                t.set_x(inv.transform((px + d, py))[0])
            print(f"  moved apart by {over * 72 / fig.dpi:.1f} pt: {lt.get_text()} / {rt.get_text()}")
    a.out.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(a.out.with_suffix(".pdf"))
    fig.savefig(a.out.with_suffix(".png"), dpi=300)
    print(f"{a.out.with_suffix('.pdf')}: 24 cells, means and total ratios equal to the macros")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
