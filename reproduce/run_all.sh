#!/usr/bin/env bash
# Recompute the numbers and figures of the paper's Section 6 from the run records, and compare the numbers with the
# submitted paper's. Run from the repository root:
#     reproduce/run_all.sh            # numbers, figures, comparison
#     NO_FIGURES=1 reproduce/run_all.sh
# Needs: the Python packages of requirements.txt; LingoDB's checkout for the query lists of TPC-H and JOB
# (scripts/get-lingodb.sh); for the figures also matplotlib with a LaTeX installation (the figures set their text in LaTeX).
set -euo pipefail
cd "$(dirname "$0")/.."
PY="${PYTHON:-.venv/bin/python}"
[ -x "$PY" ] || PY=python3
[ -d lingo-db/resources/sql ] || { echo "lingo-db/ is missing: run scripts/get-lingodb.sh first (the query lists of TPC-H and JOB are LingoDB's)"; exit 1; }
if [ ! -f proto/runs/rearr_bench/summary.json ]; then
    echo "unpacking reproduce/records.tar.gz into proto/runs/"
    tar xzf reproduce/records.tar.gz
fi
rm -f reproduce/numbers.tex
for s in rearr_macros failure_macros dbpb_macros ablation_macros trusted_macros sec6_numbers portability_64 performance_64 abstract_mutant_macros \
         oracle_63 join_order_63 cost_64 example_17d_numbers; do
    echo "== proto/$s.py"
    "$PY" -B "proto/$s.py" --write > "reproduce/$s.log" 2>&1 || { echo "failed, see reproduce/$s.log"; exit 1; }
done
# Two numbers of Section 6.4 are row counts of JOB-Complex Query 24, computed from the JOB data when it is here.
if [ -f data/job-parquet/cast_info.parquet ]; then
    echo "== proto/jobc_first_join.py"
    "$PY" -B proto/jobc_first_join.py --write > reproduce/jobc_first_join.log 2>&1 || { echo "failed, see reproduce/jobc_first_join.log"; exit 1; }
fi
if [ -z "${NO_FIGURES:-}" ]; then
    for f in reproduce/fig_mutations.py reproduce/fig_oracle_rounds.py proto/fig_performance_64.py; do
        echo "== $f"
        "$PY" -B "$f" > "reproduce/$(basename "$f" .py).log" 2>&1 || { echo "failed, see reproduce/$(basename "$f" .py).log"; exit 1; }
    done
fi
"$PY" -B reproduce/compare.py
