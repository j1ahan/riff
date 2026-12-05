# Running it

Everything is installed under the checkout: `.venv/` (Python), `.local/` (environments, the PostgreSQL cluster, build
trees, logs), `data/` (databases). Nothing needs root. All commands are run from the repository root.

Three pieces are the same for every engine:

- **a worker** executes plans of one workload on one engine and answers requests that arrive as files in a directory
  (`--rpc DIR`): the engine's own plan, a set of candidate plans, two plans in interleaved pairs, several plans in
  interleaved rounds. It compares the result of every execution with DuckDB's result for the query;
- **the loop** (`proto/ir2/loop.py`) tunes one query at a time through a worker: the default policies first, then
  rounds in which a writer of schedules proposes four candidates. Each candidate is applied to the plan, checked
  (`proto/struct_verify.py`; with `--gate lean` also by the check compiled from the Lean proofs, section 8),
  executed and timed; the fastest replaces the plan if it takes at most 97% of its time;
- **a session** (`proto/retime_set.py`) times plans on record against each other, five interleaved rounds per query.

`--model haiku` makes a language model the writer of schedules. It is called through the `claude` command, from an
empty directory, with no tools; the loop reports what the calls cost. `--model random` draws the schedules at random
and calls nothing.

## 0. Python and the reference database

```bash
python3 -m venv .venv && .venv/bin/python -m pip install -r requirements.txt
scripts/get-lingodb.sh                             # LingoDB's checkout: the query texts and schemas (23 MB, nothing is built)
.venv/bin/python proto/job_setup.py download       # the IMDB tables as CSV, 1.2 GB download (needs curl and zstd)
.venv/bin/python proto/job_setup.py load-duckdb    # data/job_ref.duckdb: the reference of every comparison
```

JOB is the workload all four engines run. JCC-H, TPC-DS and SEC-EDGAR have their own setup scripts
(`proto/jcch_setup.py`, `proto/tpcds_setup.py`, `scripts/secedgar_csv.py`); the header of each says what it needs.
`proto/ldb.py` names the database every workload is expected in.

## 1. PostgreSQL 19 (`proto/pg/`)

Nothing is built. `scripts/pg_job.sh` runs the steps below in order; this is what they are.

```bash
micromamba create -y -p .local/envs/pg19 -c conda-forge postgresql=19.0     # mamba or conda work the same
.venv/bin/python proto/pg/setup.py init --profile small                     # small | ws | pod: memory settings
.venv/bin/python proto/pg/setup.py start
.venv/bin/python proto/pg/setup.py load --workload job                      # 2 minutes; ends by comparing every column with DuckDB
```

The cluster is in `.local/pg/`, listens on a unix socket only, and uses locale C (DuckDB compares strings by bytes).
`proto/pg/README.md` has the settings and why. Then:

```bash
.venv/bin/python proto/pg/roundtrip.py --workload job --out proto/runs/pg/roundtrip_job_here --random 3 --run
.venv/bin/python proto/pg/pg_worker.py --workload job --rpc .local/rpc_pg &
.venv/bin/python proto/ir2/loop.py --workload job --engine postgres --blind --local-rpc .local/rpc_pg \
    --model random --rounds 3 --k 4 --tag pg_random_job_here --resume
.venv/bin/python proto/retime_set.py --start proto/runs/device/ir2_pg_random_job_here \
    --arm loop=proto/runs/device/ir2_pg_random_job_here --out proto/runs/device/x_pg_random_job_here \
    --local-rpc .local/rpc_pg --reps 5 --aa
touch .local/rpc_pg/STOP
```

The audit (`roundtrip.py`) must end with `identity_failed` empty and `"wrong_result": 0`. A random arrangement may be
slow; it is stopped at 20 seconds or 50 times the time of PostgreSQL's own plan (`--limit-factor`) and counted as
`timeout`.

A baseline on the same engine: per query the fastest of 49 hint sets (Bao's family: some join methods and some scan
methods turned off), found by executing them. Its directory is one more arm of a session:

```bash
.venv/bin/python proto/pg/hintsets.py --workload job --out proto/runs/pg/hints_job_here
.venv/bin/python proto/retime_set.py --start proto/runs/device/ir2_pg_random_job_here \
    --arm loop=proto/runs/device/ir2_pg_random_job_here --arm hints=proto/runs/pg/hints_job_here \
    --out proto/runs/device/x2_pg_random_job_here --local-rpc .local/rpc_pg --reps 5 --aa
```

SEC-EDGAR runs the same way with `--workload secedgar` in every command, once `data/secedgar_ref.duckdb` exists
(`scripts/secedgar_csv.py`) and `setup.py load --workload secedgar` has copied it; only its primary keys are indexed.

## 2. DuckDB 2.0.1 (`proto/duck/`, `dbq/duckdb/`)

The engine side is a loadable extension, built against DuckDB's headers and loaded into the DuckDB of a Python
package of exactly that version.

```bash
python3 -m venv .local/envs/duck201 && .local/envs/duck201/bin/python -m pip install duckdb==2.0.1 numpy pyarrow
DUCKDB_PLATFORM=linux_amd64 scripts/build-duckdb-ext.sh     # g++ and cmake; fetches DuckDB's headers; other platforms: linux_arm64, osx_arm64, ...
.local/envs/duck201/bin/python proto/duck/refusals.py       # what the extension refuses (seconds)
.local/envs/duck201/bin/python proto/duck/roundtrip.py run --workload job --out proto/runs/duck/roundtrip_job_here
.local/envs/duck201/bin/python proto/duck/worker.py --workload job --rpc .local/rpc_duck --threads 12 &
.venv/bin/python proto/ir2/loop.py --workload job --engine duckdb --blind --local-rpc .local/rpc_duck \
    --model haiku --rounds 3 --k 4 --tag duck_job_here --resume
```

`proto/duck/README.md` describes how a plan is read (blocks of inner joins between fences), the two ways a tree is
imposed, and what each costs.

## 3. DataFusion 47 (`proto/df/`, `dbq/datafusion/`)

The engine side is a program that links DataFusion (`dbq-df`); DataFusion reads one Parquet file per table, written
from the reference database.

```bash
cargo build --release --manifest-path dbq/datafusion/Cargo.toml --target-dir .local/build-df    # Rust and cargo; fetches the crates Cargo.lock pins
.venv/bin/python proto/df/setup.py export --workload job    # data/job-parquet
.venv/bin/python proto/df/roundtrip.py --workload job --out proto/runs/df/roundtrip_job_here --random 3 --run
.venv/bin/python proto/df/df_worker.py --workload job --rpc .local/rpc_df --threads 12 --memory-gb 40 &
.venv/bin/python proto/ir2/loop.py --workload job --engine datafusion --blind --local-rpc .local/rpc_df \
    --model haiku --rounds 3 --k 4 --tag df_job_here --resume
```

`proto/df/README.md` describes how a plan is read and how an arrangement is imposed. DataFusion's own plan keeps the
join order of the query text, so a speed-up over it is larger than on an engine that orders joins by cost.

## 4. LingoDB with the `dbq` dialect (`dbq/`)

This is the engine of the main evaluation. The build needs clang, LLVM and MLIR 20.1, Arrow 24 and Boost;
`scripts/build-linux-conda.sh` takes them from a conda-forge environment and builds LingoDB at the pinned commit
together with the dialect and the tools `dbq-opt` and `dbq-run`.

```bash
micromamba create -y -p .local/envs/ldb -c conda-forge clangdev=20.1 llvmdev=20.1 mlir=20.1 lld=20.1 \
    libarrow=24 libarrow-compute=24 libboost-devel cmake ninja flex bison make
scripts/build-linux-conda.sh                                # into lingo-db/build/lingodb-release
.venv/bin/python proto/job_setup.py load-lingodb            # data/job-ldb
.venv/bin/python proto/roundtrip.py --workload job --reps 5 --parallelism 12 --tag here    # lift and lower again, per query
.venv/bin/python proto/device/exec_worker.py --workload job --backend numpy --rpc .local/rpc --parallelism 12 &
.venv/bin/python proto/ir2/loop.py --workload job --local-rpc .local/rpc --model haiku --rounds 3 --k 4 \
    --tag haiku_job_here --resume
```

Without `--blind` the loop executes every accepted plan once with tuple counting and shows the counted rows to the
writer of schedules; with it the writer sees the optimizer's estimates and the times only. `--start-dir DIR` starts
every query from `DIR/q<Q>/best.mlir` in place of the optimizer's plan. One worker thread is refused by the check on
this engine (this LingoDB loses matches of hash joins with one worker).

## 5. The plans on record, on another machine

`recorded/` has the start plan and the tuned plan of every query of the main tuning runs. With an engine set up as above,
a session times any of them here; `recorded/README.md` lists the directories and has an example. A tuned plan stays a
plan of its query on any machine, since the check reads no data; what a session on another machine measures is whether
its speed carries over.

## 6. What a run leaves

| file | content |
|---|---|
| `proto/runs/device/ir2_<tag>/q<Q>/optimizer_dbq.mlir`, `best.mlir` | the start plan and the plan the loop kept |
| `.../schedule.txt` | the complete schedule of the kept plan |
| `.../log.json` | every candidate with its schedule, its status (`ok`, `duplicate`, `sched_error`: refused by the schedule layer, `rejected`: by the check, `exec_error`, `wrong_result`) and its time |
| `.../prompt_<r>.md`, `reply_<r>.md` | what a model was shown and what it answered |
| `proto/runs/device/ir2_<tag>/summary.md` | per query and in total |
| `<session>/retime_set.json`, `summary.md` | every timed execution of a session; per arm the geometric mean over the start plan |

A `wrong_result` anywhere is a defect of the check or of an engine side, and the reason this comparison is kept in
every experiment.

## 7. A worker on another machine

The loop can drive a worker on a machine it reaches only through a JupyterHub (`--rpc-dir` in place of
`--local-rpc`): requests and answers are then files put and fetched through the hub's API. Set `JHUB_BASE`
(`https://<hub>/user/<name>`) and `JHUB_TOKEN_FILE`. The timing of a session should run on the worker's own machine.

## 8. The proofs and the gate

```bash
cd proofs && lake build        # Lean 4 with Mathlib (the toolchain is pinned in lean-toolchain)
```

`proofs/README.md` says what each file proves. The build also makes `proofs/.lake/build/bin/dbqcheck`, the proven
check as a program. `--gate lean` makes the loop of any engine judge every candidate with it
(`proto/lean_gate.py` translates the plan pair) before the candidate is executed.
