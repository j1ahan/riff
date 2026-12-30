#!/usr/bin/env python3
"""Figure 5 (Section 6.3): RIFF's tuner against the hint-based oracle on PostgreSQL as tuning proceeds.
One panel per workload; x: tuning rounds; y: speedup of the tuner's plan after that round relative to the oracle's plan
(1x, the dashed line: equal to the oracle). Two lines: Haiku and Sonnet.

    .venv/bin/python paper/vldb/figures/fig_oracle_rounds.py            -> figures/fig_oracle_rounds.pdf (+ .png), geometric mean
    .venv/bin/python paper/vldb/figures/fig_oracle_rounds.py total      -> figures/fig_oracle_rounds_total.pdf, total time

Numbers: proto/oracle_63.py (`rounds`), from the timing sessions xo_<W>_pg_o2 / xo_<W>_pg_o1. Each point: (round, geometric mean
over the queries of oracle time / tuner time, oracle total time / tuner total time). A workload without ten-round arms yet has one
point, the three-round run.
Colors: slots 2 (orange, the oracle), 3 (aqua), 1 (blue) of the dataviz palette, checked with its validator; the two lines
also differ by marker, and the last point of each line carries its value.
"""
import sys
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D

SYS = "RIFF"
TOTAL = sys.argv[1:] == ["total"]
ORDER = ["TPC-H", "JCC-H", "JOB", "JOB-Complex", "SEC-EDGAR", "TPC-DS"]   # the order of Section 6.1
# proto/ of the repository this file is in (the paper's tree: three levels up; the artifact: one level up)
sys.path.insert(0, str(next(p for p in Path(__file__).resolve().parents if (p / "proto" / "oracle_63.py").is_file()) / "proto"))
import oracle_63  # noqa: E402   (the timing sessions of Section 6.3; the same numbers as the macros \\NOr...)
_R = oracle_63.rounds()
ORACLE = {w: _R[w]["oracle"] for w in ORDER}
DATA = {m: {w: _R[w][m] for w in ORDER} for m in ("Haiku", "Sonnet")}
ORANGE, AQUA, BLUE, INK, MUTE, GRID = "#eb6834", "#1baf7a", "#2a78d6", "#0b0b0b", "#52514e", "#d9d8d4"
STYLE = {"Haiku": dict(color=AQUA, marker="o"), "Sonnet": dict(color=BLUE, marker="s")}
# One scale for all panels, wide enough for JOB-Complex (1.91x) and for a label under the lowest end point (0.75x).
YLIM, YT = ((0.3, 2.7), [0.5, 1.0, 1.5, 2.0, 2.5]) if TOTAL else ((0.4, 2.2), [0.5, 1.0, 1.5, 2.0])
XEND, XMAX = 10.45, 13.6        # the lines and the grid end at XEND; the values of the last points stand to its right

# Text is set by LaTeX with the fonts of the paper (Biolinum, Libertine), so that the PDF embeds the same Type 1 fonts as the paper.
plt.rcParams.update({"text.usetex": True, "font.family": "sans-serif", "font.size": 7.6, "axes.linewidth": 0.5,
                     "text.latex.preamble": r"\usepackage[T1]{fontenc}\usepackage[tt=false,type1=true]{libertine}"})
B = lambda s: r"\textbf{" + s + "}"          # noqa: E731

fig = plt.figure(figsize=(3.33, 2.55))
LEFT, RIGHT, TOP, BOTTOM = 0.165, 0.985, 0.865, 0.125
gs = fig.add_gridspec(2, 3, left=LEFT, right=RIGHT, top=TOP, bottom=BOTTOM, hspace=0.62, wspace=0.14)
for i, w in enumerate(ORDER):
    ax = fig.add_subplot(gs[i // 3, i % 3])
    for y in YT:
        ax.plot([0.3, XEND], [y, y], color=GRID, lw=0.5, zorder=0)
    ax.plot([0.3, XEND], [1.0, 1.0], color=ORANGE, lw=0.9, zorder=1, linestyle=(0, (3, 2)))        # the oracle's plan
    ends = []
    for m, st in STYLE.items():
        pts = DATA[m][w]
        if not pts:
            continue
        xs, ys = [p[0] for p in pts], [p[2 if TOTAL else 1] for p in pts]
        ax.plot(xs, ys, lw=1.0, markersize=2.9, markeredgecolor="white", markeredgewidth=0.4, zorder=3, clip_on=False, **st)
        ends.append((ys[-1], xs[-1], m))
    # the value of the last point, to the right of it; one label if both round to the same value, and two labels are
    # moved apart (around their mean) when they would overlap
    ends.sort()
    if len(ends) == 2 and f"{ends[0][0]:.2f}" == f"{ends[1][0]:.2f}":
        ends = ends[:1]
    at = [e[0] for e in ends]
    gap = (YLIM[1] - YLIM[0]) * 0.135
    if len(at) == 2 and at[1] - at[0] < gap:
        mid = sum(at) / 2
        at = [mid - gap / 2, mid + gap / 2]
    for (y, x, m), ty in zip(ends, at):
        ax.annotate(f"{y:.2f}", xy=(x, ty), xytext=(4.0, 0), textcoords="offset points", ha="left", va="center", color=INK, fontsize=6.2)
    if ORACLE[w] is None or not ends:
        ax.text(5.5, sum(YLIM) / 2 + 0.12, "pending", ha="center", va="center", color=MUTE, fontsize=6.6)
    ax.set_xlim(0.3, XMAX)
    ax.set_ylim(*YLIM)
    ax.set_xticks([1, 3, 5, 10])
    ax.set_xticklabels(["1", "3", "5", "10"], color=MUTE)          # on both rows
    ax.set_yticks(YT)
    ax.set_yticklabels([f"{t:g}$\\times$" for t in YT] if i % 3 == 0 else [], color=MUTE)
    ax.tick_params(axis="both", length=0, pad=2)
    for s in ("top", "right", "left"):
        ax.spines[s].set_visible(False)
    ax.spines["bottom"].set_color(MUTE)
    ax.spines["bottom"].set_bounds(0.3, XEND)
    ax.set_title(B(w), fontsize=7.4, loc="left", pad=3, color=INK)

# the two axes, named once each: x under the bottom row, y along the left edge over both rows
fig.text(LEFT + (RIGHT - LEFT) / 2, 0.008, "Tuning rounds", ha="center", va="bottom", color=INK)
fig.text(0.004, BOTTOM + (TOP - BOTTOM) / 2, "Speedup relative to the oracle (" + ("total execution time" if TOTAL else "geometric mean") + ")",
         ha="left", va="center", rotation=90, color=INK)
fig.legend(handles=[Line2D([], [], color=ORANGE, lw=0.9, linestyle=(0, (3, 2)), label="Oracle"),
                    Line2D([], [], lw=1.0, markersize=2.9, markeredgecolor="white", markeredgewidth=0.4, label=f"{SYS} with Haiku", **STYLE["Haiku"]),
                    Line2D([], [], lw=1.0, markersize=2.9, markeredgecolor="white", markeredgewidth=0.4, label=f"{SYS} with Sonnet", **STYLE["Sonnet"])],
           loc="upper center", bbox_to_anchor=(0.5, 0.995), ncol=3, frameon=False, handlelength=1.9, columnspacing=1.2,
           handletextpad=0.5, borderpad=0, borderaxespad=0)
out = Path(__file__).resolve().parent / ("fig_oracle_rounds_total.pdf" if TOTAL else "fig_oracle_rounds.pdf")
fig.savefig(out)
import subprocess
subprocess.run(["pdftoppm", "-r", "300", "-png", "-singlefile", str(out), str(out.with_suffix(""))], check=False)   # preview
print("wrote", out)
