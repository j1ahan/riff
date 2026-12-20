# Recorded plans

The start plan and the tuned plan of every query of the main tuning runs, four engines and six workloads, as they were
timed on the evaluation machine (8 dedicated cores of an AMD Ryzen 9 9950X, 8 threads per engine). They are text.

Per query, `q<Q>/` holds:

| file | what |
|---|---|
| `optimizer_dbq.mlir` | the engine's own plan of the query, read into the IR: the plan every candidate of the loop was checked against |
| `best.mlir` | the tuned plan: the last candidate the loop accepted, or the own plan when it accepted none |
| `schedule.txt` | where written, the decisions of the tuned plan as a schedule |

Whether the tuned plan or the engine's own plan is the final plan of a query (the acceptance test after tuning), and
the median time of every plan, is in `results/main_per_query.csv` (`fallback_decision`, `own_plan_ms`, `tuned_plan_ms`,
`final_ms`). On DuckDB, DataFusion and PostgreSQL the reference time is the engine running the SQL text itself; the
own plan read into the IR is timed beside it (`own_plan_through_dbq_ms`). On LingoDB the reference is
`optimizer_dbq.mlir`.

| directory | engine | the loop |
|---|---|---|
| `lingodb/ir2_haiku_<W>_lingo_blind_cf1` | LingoDB | schedules written by a small model, estimates only, three rounds |
| `lingodb/cap8_<W>_lingo` | LingoDB | the same tuned plans with the degree of parallelism capped at eight workers, as on the other engines: the plans that `results/README.md` times for LingoDB (a capped plan that fails the acceptance test again keeps the own plan) |
| `duckdb/ir2_haiku_<W>_duck_gate_cf1` | DuckDB 2.0.1 | the same loop; join trees, build sides, degree of parallelism |
| `datafusion/ir2_haiku_<W>_df_cf1` | DataFusion 47 | the same loop; join trees, build sides, degree of parallelism |
| `postgres/u1merged_<W>_pgm` | PostgreSQL 19 | the same loop with join algorithms and table accesses; queries the adapter could run only after its fixes come from a second run of the loop |

`<W>`: `job`, `jobc` (JOB-Complex, on the IMDB database of JOB), `secedgar`, `tpch10`, `jcch10`, `tpcds10` (scale
factor 10). A query without a folder was not tuned (the adapter does not read it, or its own plan runs for more than
ten minutes); it counts as 1.00x in the means of `results/README.md`.

A plan was made for the engine's own plan on the machine it ran on. An engine that samples a table when it loads it can
give another own plan elsewhere; the start plans here are the ones the tuned plans were found from.

## Timing them again (LingoDB, JOB)

```bash
R=recorded/lingodb/ir2_haiku_job_lingo_blind_cf1
python proto/device/exec_worker.py --workload job --backend numpy --rpc .local/rpc --parallelism 8 &
python proto/retime_set.py --start $R --arm loop=$R --out proto/runs/device/x_job_here --local-rpc .local/rpc --reps 5 --aa
touch .local/rpc/STOP
```

The other engines take the same command with their own worker (`proto/duck/worker.py`, `proto/df/df_worker.py`,
`proto/pg/pg_worker.py`); `proto/retime_set.py` compares every result with DuckDB.
