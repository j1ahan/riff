#!/usr/bin/env bash
# PostgreSQL 19 under the schedule layer, on JOB, on one machine. Nothing is built: PostgreSQL comes from conda-forge
# (x86-64 and arm64, Linux and macOS), the rest is Python. Everything lands under this checkout (.venv, .local/, data/).
#
#   scripts/pg_job.sh setup              Python environment, PostgreSQL 19, the IMDB data, the cluster (about 15 minutes,
#                                        14 GB of disk: 1.2 GB download, 3.7 GB of CSV, 2.4 GB DuckDB, 8.5 GB PostgreSQL)
#   scripts/pg_job.sh audit              per query: lift PostgreSQL's plan, give its join order back, three random
#                                        arrangements; every result compared with DuckDB's
#   scripts/pg_job.sh loop random        the tuning loop with random schedules in place of a model's (no model, no cost)
#   scripts/pg_job.sh loop haiku         the tuning loop with a model (needs the `claude` command; about 1.5 USD for JOB)
#   scripts/pg_job.sh hints              a baseline on the same engine: per query the fastest of 49 hint sets (Bao's
#                                        family of planner flags), found by executing them
#   scripts/pg_job.sh session random     time the loop's plans beside PostgreSQL's own join order: five interleaved rounds
#                                        (with the hint sets as one more arm once `hints` has run)
#   scripts/pg_job.sh stop               stop the PostgreSQL server
#
# Environment: TAG (default: the host name) names the output directories; QUERIES="1a 6a" limits a step to some
# queries; PROFILE=small|ws|pod sizes PostgreSQL's memory at `setup` (default small: 2 GB of shared buffers).
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
PY="$ROOT/.venv/bin/python"
TAG="${TAG:-$(hostname -s 2>/dev/null || echo host)}"
RPC="$ROOT/.local/rpc_pg"
RUNS="$ROOT/proto/runs/device"
HINTS="$ROOT/proto/runs/pg/hints_job_$TAG"
say() { echo "== $* ($(date +%H:%M:%S))"; }

setup() {
  command -v python3 > /dev/null || { echo "python3 (3.10 or later) is needed"; exit 1; }
  [ -x "$PY" ] || python3 -m venv .venv
  "$PY" -m pip install -q -r requirements.txt
  if [ ! -x .local/envs/pg19/bin/postgres ] && [ -z "${DBQ_PG_BIN:-}" ]; then
    CONDA="$(command -v micromamba || command -v mamba || command -v conda || true)"
    [ -n "$CONDA" ] || { echo "micromamba, mamba or conda is needed for PostgreSQL 19 (https://mamba.readthedocs.io); or set DBQ_PG_BIN to the bin directory of a PostgreSQL 19 with pg_plan_advice"; exit 1; }
    "$CONDA" create -y -q -p "$ROOT/.local/envs/pg19" -c conda-forge postgresql=19.0
  fi
  scripts/get-lingodb.sh               # the query texts and the schema of JOB are LingoDB's (no build)
  if [ ! -e data/job_ref.duckdb ]; then
    "$PY" proto/job_setup.py download
    "$PY" proto/job_setup.py load-duckdb
  fi
  "$PY" proto/pg/setup.py init --profile "${PROFILE:-small}"
  "$PY" proto/pg/setup.py start
  "$PY" proto/pg/setup.py load --workload job
}

worker_start() {
  "$PY" proto/pg/setup.py start > /dev/null
  rm -rf "$RPC"; mkdir -p "$RPC/req" "$RPC/res" .local/logs
  nohup "$PY" proto/pg/pg_worker.py --workload job --rpc "$RPC" > .local/logs/pg_worker.log 2>&1 &
  for _ in $(seq 60); do grep -q 'worker ready' .local/logs/pg_worker.log 2> /dev/null && return 0; sleep 1; done
  echo "the worker did not get ready:"; tail -5 .local/logs/pg_worker.log; exit 1
}
worker_stop() { touch "$RPC/STOP"; sleep 2; }

case "${1:-}" in
  setup) setup ;;
  audit)
    "$PY" proto/pg/setup.py start > /dev/null
    "$PY" proto/pg/roundtrip.py --workload job --out "proto/runs/pg/roundtrip_job_$TAG" --random 3 --run --reps 3 ${QUERIES:+--queries $QUERIES}
    ;;
  loop)
    MODEL="${2:-random}"
    worker_start
    trap worker_stop EXIT
    "$PY" proto/ir2/loop.py --workload job --engine postgres --blind --local-rpc "$RPC" --model "$MODEL" --rounds 3 --k 4 \
        --tag "pg_${MODEL}_job_$TAG" --resume ${QUERIES:+--queries $QUERIES}
    say "plans in $RUNS/ir2_pg_${MODEL}_job_$TAG (summary.md)"
    ;;
  hints)
    "$PY" proto/pg/setup.py start > /dev/null
    "$PY" proto/pg/hintsets.py --workload job --out "$HINTS" ${QUERIES:+--queries $QUERIES}
    say "choices in $HINTS (summary.json; q<Q>/hints.json: every hint set)"
    ;;
  session)
    MODEL="${2:-random}"
    RUN="$RUNS/ir2_pg_${MODEL}_job_$TAG"
    [ -d "$RUN" ] || { echo "$RUN does not exist: run \`scripts/pg_job.sh loop $MODEL\` first"; exit 1; }
    OUT="$RUNS/x_pg_${MODEL}_job_$TAG"
    [ ! -e "$OUT" ] || { echo "$OUT exists: remove it to time again"; exit 1; }
    ARMS=(--arm "loop=$RUN")
    [ -d "$HINTS" ] && ARMS+=(--arm "hints=$HINTS")
    worker_start
    trap worker_stop EXIT
    "$PY" proto/retime_set.py --start "$RUN" "${ARMS[@]}" --out "$OUT" --local-rpc "$RPC" --reps 5 --aa
    say "timings in $OUT (summary.md, retime_set.json)"
    ;;
  stop) "$PY" proto/pg/setup.py stop ;;
  *) sed -n 2,18p "$ROOT/scripts/pg_job.sh" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
