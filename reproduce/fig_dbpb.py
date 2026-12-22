#!/usr/bin/env python3
"""Figure fig:dbpb (Section 6.2): what each method does with the confirmed incorrect candidates of DBPlanBench, as one stacked bar
per method. It replaced Table tab:correctness.

    .venv/bin/python paper/vldb/figures/fig_dbpb.py      -> paper/vldb/figures/fig_dbpb.pdf (+ .png preview)

Numbers, counted per proposal, from proto/runs/dfcounter_dbpb/stats_1219.json (proto/dbpb/dbpb_stats2.py), totals over all runs:
  INCORRECT  confirmed incorrect candidates that execute on the benchmark database = "differs" - "result differs, not confirmed"
             + "pass, counterexample"                                                                      (236 + 36 = 272)
  RC_ACCEPTS of them, those that pass result comparison ("pass, counterexample")                         (36)
  DBQ accepts none of them.
State: all 18 runs (three per workload).
Colors as in fig_mutations.py: orange = accepted by result comparison (the pair orange/blue passes the dataviz validator). Gray is
not a series but the rejected rest of a bar, and carries its count as a label.
"""
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Patch

import sys

# the counts come from the \N macros that proto/dbpb_macros.py computes from the run records (NPbWrong, NPbRcAcc), read from
# paper/vldb/gen/numbers.tex here and from reproduce/numbers.tex in the artifact (proto/paper_paths.py)
_root = next(d for d in Path(__file__).resolve().parents if (d / "proto" / "paper_paths.py").is_file())
sys.path.insert(0, str(_root / "proto"))
import paper_paths  # noqa: E402
_m = paper_paths.macros()
SYS = "RIFF"
INCORRECT, RC_ACCEPTS = (int(_m[k].replace("{,}", "")) for k in ("NPbWrong", "NPbRcAcc"))
ROWS = [("Result comparison", RC_ACCEPTS), (SYS, 0)]
ORANGE, GRAY, INK, MUTE = "#eb6834", "#c9c8c3", "#0b0b0b", "#52514e"

plt.rcParams.update({"text.usetex": True, "font.family": "sans-serif", "font.size": 7.6, "axes.linewidth": 0.5,
                     "text.latex.preamble": r"\usepackage[T1]{fontenc}\usepackage[tt=false,type1=true]{libertine}"})

fig = plt.figure(figsize=(3.33, 0.86))
ax = fig.add_axes([0.268, 0.04, 0.722, 0.70])
H = 0.62
for y, (name, acc) in enumerate(ROWS):
    rej = INCORRECT - acc
    ax.barh([y], [rej], height=H, color=GRAY, zorder=2, linewidth=0)
    ax.text(rej / 2, y, f"Rejected ({rej})", va="center", ha="center", color=INK, zorder=5)
    if acc:
        ax.barh([y], [acc], left=[rej], height=H, color=ORANGE, zorder=2, linewidth=0)
        ax.plot([rej, rej], [y - H / 2, y + H / 2], color="white", lw=1.2, zorder=4, solid_capstyle="butt")   # the gap between the two fills
        ax.text(rej + acc / 2, y, f"{acc}", va="center", ha="center", color=INK, zorder=5)
ax.set_xlim(0, INCORRECT)
ax.set_ylim(len(ROWS) - 0.5, -0.5)
ax.set_xticks([])
ax.set_yticks(range(len(ROWS)))
ax.set_yticklabels([r[0] for r in ROWS], color=INK)
ax.tick_params(axis="y", length=0, pad=4)
for s in ax.spines.values():
    s.set_visible(False)
fig.text(0.012, 0.90, f"{INCORRECT} incorrect candidates", va="center", ha="left", color=INK)
fig.legend(handles=[Patch(facecolor=GRAY, edgecolor="none", label="Rejected"), Patch(facecolor=ORANGE, edgecolor="none", label="Accepted")],
           loc="center left", bbox_to_anchor=(0.50, 0.90), ncol=2, frameon=False, handlelength=1.5, handleheight=0.7,
           columnspacing=1.4, handletextpad=0.5, borderpad=0, borderaxespad=0)
out = Path(__file__).resolve().parent / "fig_dbpb.pdf"
fig.savefig(out)
import subprocess
subprocess.run(["pdftoppm", "-r", "300", "-png", "-singlefile", str(out), str(out.with_suffix(""))], check=False)   # preview
print("wrote", out)
