#!/usr/bin/env python3
"""Figure fig:mutations (Section 6.2): false positive rate of each method (the share of the confirmed incorrect mutants that it
accepts, among those that execute on the benchmark database), per engine and workload.

    .venv/bin/python paper/vldb/figures/fig_mutations.py      -> paper/vldb/figures/fig_mutations.pdf (+ .png preview)

Numbers: [accepted by result comparison, incorrect mutants that execute on the benchmark database]. The last row gives the totals per engine
(149/1,528 and 248/1,830).
  DataFusion  2,726 mutants (proto/dbpb/df_mutants.py, runs dfmut/<W>, verdicts_B3.jsonl): differ 1,410; counterexamples validated
              against DuckDB's full result (proto/runs/dfcounter_duck) whose rows differ 149; the 66 that only violate ORDER BY are left out.
  LingoDB     4,025 mutants (proto/mutants.py, runs mutants_<W>_vm): differ on the benchmark database 1,613; with a counterexample among
              those that return the reference result 248 (proto/runs/counterdb_vm/recheck_summary_1220.json, "final").
  DBQ accepts none of them (LingoDB: the verifier of proto/mutants.py; DataFusion: reader dbq-df-B3).
Every mutant whose output differs on the benchmark database was executed twice with its reference
plan (server logs verify_mut_1220 / verify_lingo_1220 / verify_rest_1220, outputs proto/runs/dfstrict/). All stand except on TPC-DS:
LingoDB 805 -> 774 (22 differ only in rows tied at the LIMIT, 9 show no difference again), DataFusion 513 -> 482 (26 tied rows,
5 whose reference plan fails on the benchmark database: not decided, left out). The 248 and 149 counterexamples are unchanged.
Colors: slots 1 and 2 of the dataviz palette, checked with its validator (light surface).
"""
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D
from matplotlib.patches import Patch

SYS = "RIFF"
ORDER = ["TPC-H", "JCC-H", "JOB", "JOB-Complex", "SEC-EDGAR", "TPC-DS"]   # the order of Section 6.1
DATA = {
    "DataFusion": {"TPC-H": (5, 127), "JCC-H": (4, 108), "TPC-DS": (21, 503), "JOB": (79, 540), "JOB-Complex": (27, 141), "SEC-EDGAR": (13, 109)},
    "LingoDB": {"TPC-H": (9, 149), "JCC-H": (12, 124), "TPC-DS": (70, 844), "JOB": (94, 463), "JOB-Complex": (48, 161), "SEC-EDGAR": (15, 89)},
}
BLUE, ORANGE, INK, MUTE, GRID, RULE = "#2a78d6", "#eb6834", "#0b0b0b", "#52514e", "#d9d8d4", "#8f8e89"

# Text is set by LaTeX with the fonts of the paper (Biolinum, Libertine), so that the PDF embeds the same Type 1 fonts as the paper.
plt.rcParams.update({"text.usetex": True, "font.family": "sans-serif", "font.size": 7.6, "axes.linewidth": 0.5,
                     "text.latex.preamble": r"\usepackage[T1]{fontenc}\usepackage[tt=false,type1=true]{libertine}"})
B = lambda s: r"\textbf{" + s + "}"          # noqa: E731
HALO = dict(boxstyle="square,pad=0.10", facecolor="white", edgecolor="none")

fig = plt.figure(figsize=(3.33, 2.16))
TOP, BOT = 0.725, 0.03
RIGHT = 0.995
gs = fig.add_gridspec(1, 2, left=0.215, right=RIGHT, top=TOP, bottom=BOT, wspace=0.10)
ys = list(range(len(ORDER)))
Y_ALL = len(ORDER) + 0.75
XMAX = 39.0
for i, eng in enumerate(DATA):
    ax = fig.add_subplot(gs[0, i])
    d = DATA[eng]
    pct = [100.0 * d[w][0] / d[w][1] for w in ORDER]
    a, n = sum(d[w][0] for w in ORDER), sum(d[w][1] for w in ORDER)
    for x in (0, 10, 20, 30):
        ax.plot([x, x], [-0.62, len(ORDER) - 0.38], color=GRID, lw=0.5, zorder=0, solid_capstyle="butt")
    ax.plot([0, 0], [Y_ALL - 0.42, Y_ALL + 0.42], color=GRID, lw=0.5, zorder=0, solid_capstyle="butt")   # the zero line of the overall row
    ax.barh(ys + [Y_ALL], pct + [100.0 * a / n], height=0.46, color=ORANGE, zorder=2, linewidth=0)
    for y, v in zip(ys, pct):
        ax.text(v + 1.1, y, f"{v:.1f}\\%", va="center", ha="left", color=INK, bbox=HALO)   # the white backing interrupts the grid lines
    v = 100.0 * a / n
    t = ax.text(v + 1.1, Y_ALL, B(f"{v:.1f}\\%"), va="center", ha="left", color=INK)
    ax.annotate(f"({a:,}/{n:,})", xy=(1, 0.5), xycoords=t, xytext=(2.6, 0), textcoords="offset points", va="center", ha="left", color=MUTE)
    ax.plot([0] * (len(ORDER) + 1), ys + [Y_ALL], linestyle="none", marker="D", markersize=3.6, markerfacecolor=BLUE,
            markeredgecolor="white", markeredgewidth=0.5, zorder=4, clip_on=False)
    ax.set_xlim(-1.4, XMAX)
    ax.set_ylim(Y_ALL + 0.55, -0.62)
    ax.set_xticks([0, 10, 20, 30])
    ax.set_xticklabels(["0\\%", "10\\%", "20\\%", "30\\%"], color=MUTE)
    ax.xaxis.tick_top()
    ax.tick_params(axis="x", length=0, pad=1.5)
    ax.tick_params(axis="y", length=0, pad=3)
    if i == 0:
        ax.set_yticks(ys + [Y_ALL])
        ax.set_yticklabels(ORDER + [B("Overall")], color=INK)
    else:
        ax.set_yticks([])
    for s in ax.spines.values():
        s.set_visible(False)
    ax.set_title(B(eng), fontsize=8.6, pad=10, x=0.40, color=INK)
    if i == 0:
        first = ax
# the rule above the overall row, across both panels
# The rule spans the content: from the left edge of the widest workload name to the right edge of the right panel.
fig.canvas.draw()
rend = fig.canvas.get_renderer()
x_left = min(t.get_window_extent(rend).x0 for t in first.get_yticklabels()) / fig.bbox.width
y_rule = BOT + (TOP - BOT) * (1 - (len(ORDER) - 0.15 + 0.62) / (Y_ALL + 0.55 + 0.62))
fig.add_artist(Line2D([x_left, RIGHT], [y_rule, y_rule], color=RULE, lw=0.45))
# header: the measure at the top left (bold, on the left edge of the names), the legend at the top right
fig.text(x_left, 0.962, B("False positive rate"), va="center", ha="left", color=INK)
fig.legend(handles=[Patch(facecolor=ORANGE, edgecolor="none", label="Result comparison"),
                    Line2D([], [], linestyle="none", marker="D", markersize=3.6, markerfacecolor=BLUE, markeredgecolor="white",
                           markeredgewidth=0.5, label=f"{SYS} (0\\%)")],
           loc="center right", bbox_to_anchor=(RIGHT, 0.962), ncol=2, frameon=False, handlelength=1.5, handleheight=0.7,
           columnspacing=1.2, handletextpad=0.5, borderpad=0, borderaxespad=0)
out = Path(__file__).resolve().parent / "fig_mutations.pdf"
fig.savefig(out)
import subprocess
subprocess.run(["pdftoppm", "-r", "300", "-png", "-singlefile", str(out), str(out.with_suffix(""))], check=False)   # preview
print("wrote", out)
