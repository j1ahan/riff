"""Rebuild the VLDB total-time figure using the Section 6.4 measurement sessions.

Run .venv/bin/python -B proto/fig_performance_64.py from the
repository root. Use --out /tmp/fig_main to preview the PDF and PNG elsewhere.
"""
import argparse
import sys
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch

import matplotlib.font_manager as fm

import performance_64 as measurements
import fig_main
import main_results
import main_sessions
from paper_paths import FIGS, NUMS


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=FIGS / "fig_portability")
    args = parser.parse_args()
    order = ("postgres", "duckdb", "datafusion", "lingodb")
    panels = {entry[0]: entry for entry in fig_main.ENG}

    # Prefer the TrueType copies that fig_main registers for PDF embedding.
    manager = fm.fontManager
    manager.ttflist[:] = [f for f in manager.ttflist if "Biolinum" not in f.name]
    measurements.load = main_sessions.load
    with TemporaryDirectory() as tmp, patch.object(main_sessions, "load", measurements.capped):
        # Use the same capped arm, fallback decisions, and untuned queries for
        # the per-query summaries and for both bars of each pair.
        with patch.object(sys, "argv", ["main_results.py", "--unified", "--out", tmp]):
            if main_results.main():
                raise SystemExit("Failed to collect the Section 6.4 measurements")
        plot = ["fig_main.py", "--csv", str(Path(tmp) / "main_per_query.csv"),
                "--macros", str(NUMS), "--out", str(args.out)]
        with patch.object(fig_main, "ENG", [panels[k] for k in order]), patch.object(sys, "argv", plot):
            return fig_main.main(engine_totals=True)


if __name__ == "__main__":
    raise SystemExit(main())
