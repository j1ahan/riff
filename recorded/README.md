# Recorded plans

The start plan (`optimizer_dbq.mlir`) and the tuned plan (`best.mlir`) of every query of the main tuning runs, as
they were executed on the evaluation machine (AMD EPYC 7443, 12 threads). They are text. To execute them again on
another machine, the engine has to be set up there with the same data (`docs/RUN.md`); `proto/retime_set.py` then
times any of these directories against any other in interleaved rounds and compares every result with DuckDB.

A plan was made for the optimizer's plan of the machine it ran on. LingoDB samples a table when it loads it, so
another load can give another optimizer plan; the start plans here are the ones the tuned plans were found from.

## `lingodb/`

| directory | what | workloads |
|---|---|---|
| `ir2_haiku_<W>_e7` | the tuning loop: schedules written by a small model, three calls per query | all five |
| `ir2_haiku_<W>_blind_e7` | the same loop on estimates only (no counted row) | all five |
| `ir2_policy_<W>_e9` | the default policies alone (`best.mlir`), and the optimizer's plan the sessions start from (`optimizer_dbq.mlir`) | all five |
| `oracle1_<W>_e7` | LingoDB's enumerator given the exact cardinality of every base table after its restrictions | all five |
| `oracle3_job_e7` | the enumerator given the exact cardinality of every connected set of relations | JOB |
| `ir2_haiku_job_r2_e7`, `ir2_haiku_job_blind_r2_e7` | both loops run a second time | JOB |
| `ir2_haiku_job_x3_e7` | the loop started from the plans of `oracle3_job_e7` | JOB |
| `ir2_haiku_jobc_e7`, `ir2_haiku_jobc_blind_e7`, `ir2_policy_jobc_e7` | the loop, the loop on estimates only, the default policies | JOB-Complex |

`<W>`: `tpch10`, `jcch10` (scale factor 10), `job`, `secedgar`, `tpcds10`. JOB-Complex was added after the system was
fixed; it reads the IMDB database of JOB.

## `duckdb/`

| directory | what |
|---|---|
| `ir2_haiku_job_duck_e7` | the loop on DuckDB 2.0.1, JOB |
| `ir2_haiku_secedgar_duck_l3` | the loop on DuckDB 2.0.1, SEC-EDGAR |
| `ir2_haiku_jobc_duck_l3` | the loop on DuckDB 2.0.1, JOB-Complex |

A plan of this engine is the schedule layer's own text; `proto/duck/engine.py` lowers it to an arrangement.

## `postgres/`

| directory | what |
|---|---|
| `ir2_haiku_<W>_pg_e7` | the loop on PostgreSQL 19: join trees and the sides of every join |
| `ir2_haiku_<W>_pgm_e7` | the same loop with join algorithms and table accesses as decisions too, behind the Lean gate |

`<W>`: `job`, `secedgar`; for JOB-Complex `ir2_haiku_jobc_pgm_e7`. `optimizer_dbq.mlir` is PostgreSQL's own plan as read; `proto/pg/pg_engine.py` lowers a plan to
`pg_plan_advice`.

## `timings/`

The median time per query of the own plan, the tuned plan and the other plans of the session that `docs/RESULTS.md`
reports, one file per engine and workload (`<engine>_job.csv`, `<engine>_jobcomplex.csv`).

## Example: a JOB session on another machine (LingoDB)

```bash
R=recorded/lingodb
python proto/device/exec_worker.py --workload job --backend numpy --rpc .local/rpc --parallelism 12 &
python proto/retime_set.py --start $R/ir2_policy_job_e9 \
    --arm rules=$R/ir2_policy_job_e9 --arm exact=$R/oracle1_job_e7 \
    --arm loop=$R/ir2_haiku_job_e7 --arm estimates=$R/ir2_haiku_job_blind_e7 \
    --out proto/runs/device/x_job_here --local-rpc .local/rpc --reps 5 --aa
touch .local/rpc/STOP
```
