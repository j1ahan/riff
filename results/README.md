# Main results: tuned plans against each engine's own plan

Every timing comes from one machine: 8 dedicated cores of an AMD Ryzen 9 9950X (16 virtual CPUs), 128 GB, Ubuntu 24.04. DuckDB, DataFusion and LingoDB run with 8 threads; PostgreSQL uses its parallel query defaults. The tuner is Claude Haiku 5.5 behind the Lean verifier, 3 rounds of 4 schedules per query, on the optimizer's estimates only (the main loop of every engine).

A timing session runs each plan once untimed, then times every distinct plan of a query in five interleaved rounds; a plan's time is the median of its five executions. The engine's own plan is timed a second time (A/A) to show the noise. After tuning, a separate test keeps the tuned plan only if it is at least 3% faster than the engine's own plan over three interleaved pairs; otherwise the engine's own plan stays (`final`). A query that the engine's own plan cannot run within ten minutes, or that the adapter cannot translate, is not tuned and counts at 1.00x in the mean over the workload. Every execution's result is compared with DuckDB's. PostgreSQL: the queries whose translation changed with the adapter's later fixes (outer, semi and anti joins decided outside the reorderable blocks; result columns named) were tuned and timed again in a second session with the same budget; their rows come from that session, and the model calls of both passes are counted.

Cells finished: 24 of 24.

## Per cell

Totals are sums of the per-query medians over the queries timed. Mean speed-up: geometric mean of own / final over every query of the workload (untuned ones at 1.00x); before fallback: over the timed queries, tuned plan without the fallback test.

| engine | workload | queries timed / listed | own plans, total s | final plans, total s | total ratio | mean speed-up | before fallback | A/A | faster > 5% | slower > 5% | own plan kept by the fallback test | wrong results | model calls, $ |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| DuckDB 2.0.1 | JOB | 113 / 113 | 5.51 | 4.09 | 1.35x | 1.302x | 1.298x | 1.010x | 68 | 1 | 25 | 0 | 339, 1.10 |
| DataFusion 47 | JOB | 113 / 113 | 102.96 | 25.90 | 3.97x | 1.810x | 1.801x | 0.996x | 77 | 1 | 21 | 0 | 339, 0.95 |
| PostgreSQL 19 | JOB | 113 / 113 | 77.17 | 30.11 | 2.56x | 1.876x | 1.885x | 1.010x | 67 | 1 | 42 | 0 | 339, 1.33 |
| LingoDB | JOB | 113 / 113 | 6.76 | 3.71 | 1.82x | 1.558x | 1.564x | 1.005x | 87 | 1 | 23 | 0 | 339, 1.28 |
| DuckDB 2.0.1 | JOB-Complex | 30 / 30 | 1.82 | 1.35 | 1.35x | 1.281x | 1.279x | 1.024x | 21 | 1 | 6 | 0 | 90, 0.31 |
| DataFusion 47 | JOB-Complex | 30 / 30 | 74.46 | 10.34 | 7.20x | 2.174x | 2.183x | 0.993x | 19 | 0 | 9 | 0 | 90, 0.29 |
| PostgreSQL 19 | JOB-Complex | 30 / 30 | 49.30 | 13.24 | 3.72x | 2.566x | 2.569x | 1.002x | 25 | 0 | 5 | 0 | 90, 0.38 |
| LingoDB | JOB-Complex | 30 / 30 | 54.65 | 1.00 | 54.51x | 3.462x | 3.462x | 0.994x | 29 | 0 | 1 | 0 | 90, 0.35 |
| DuckDB 2.0.1 | SEC-EDGAR | 16 / 16 | 5.28 | 4.00 | 1.32x | 1.229x | 1.128x | 0.998x | 7 | 0 | 8 | 0 | 48, 0.09 |
| DataFusion 47 | SEC-EDGAR | 16 / 16 | 20.94 | 18.40 | 1.14x | 1.094x | 1.092x | 1.000x | 6 | 0 | 9 | 0 | 48, 0.08 |
| PostgreSQL 19 | SEC-EDGAR | 16 / 16 | 111.18 | 97.78 | 1.14x | 1.205x | 1.201x | 0.994x | 5 | 0 | 11 | 0 | 60, 0.14 |
| LingoDB | SEC-EDGAR | 16 / 16 | 10.09 | 5.88 | 1.71x | 1.559x | 1.570x | 1.000x | 13 | 0 | 3 | 0 | 48, 0.13 |
| DuckDB 2.0.1 | TPC-H SF10 | 22 / 22 | 1.85 | 1.86 | 1.00x | 1.017x | 0.994x | 0.999x | 3 | 2 | 12 | 0 | 66, 0.10 |
| DataFusion 47 | TPC-H SF10 | 22 / 22 | 14.04 | 12.01 | 1.17x | 1.179x | 1.178x | 0.996x | 7 | 0 | 11 | 0 | 66, 0.14 |
| PostgreSQL 19 | TPC-H SF10 | 20 / 22 | 159.43 | 83.15 | 1.92x | 1.354x | 1.398x | 1.000x | 7 | 0 | 13 | 0 | 84, 0.24 |
| LingoDB | TPC-H SF10 | 22 / 22 | 3.21 | 2.76 | 1.16x | 1.192x | 1.199x | 0.996x | 15 | 0 | 7 | 0 | 63, 0.20 |
| DuckDB 2.0.1 | JCC-H SF10 | 21 / 22 | 2.92 | 2.33 | 1.25x | 1.167x | 1.173x | 0.996x | 6 | 1 | 13 | 0 | 63, 0.10 |
| DataFusion 47 | JCC-H SF10 | 21 / 22 | 15.96 | 13.13 | 1.22x | 1.203x | 1.214x | 1.005x | 8 | 0 | 8 | 0 | 63, 0.13 |
| PostgreSQL 19 | JCC-H SF10 | 20 / 22 | 148.26 | 92.39 | 1.60x | 1.369x | 1.416x | 1.002x | 8 | 0 | 10 | 0 | 84, 0.22 |
| LingoDB | JCC-H SF10 | 21 / 22 | 8.88 | 7.00 | 1.27x | 1.195x | 1.205x | 1.003x | 11 | 0 | 8 | 0 | 60, 0.19 |
| DuckDB 2.0.1 | TPC-DS SF10 | 85 / 85 | 6.65 | 6.55 | 1.01x | 1.029x | 1.012x | 0.997x | 11 | 2 | 56 | 0 | 255, 0.57 |
| DataFusion 47 | TPC-DS SF10 | 84 / 85 | 48.16 | 37.81 | 1.27x | 1.306x | 1.308x | 1.002x | 42 | 0 | 31 | 0 | 252, 0.76 |
| PostgreSQL 19 | TPC-DS SF10 | 77 / 85 | 557.28 | 368.47 | 1.51x | 1.432x | 1.486x | 1.002x | 39 | 0 | 37 | 0 | 282, 1.07 |
| LingoDB | TPC-DS SF10 | 84 / 85 | 11.05 | 9.48 | 1.17x | 1.232x | 1.234x | 1.001x | 45 | 0 | 36 | 0 | 246, 1.06 |

## Other arms of the same sessions

Geometric mean of own / arm over the timed queries.

| engine | workload | arm | mean speed-up |
|---|---|---|---|
| DuckDB 2.0.1 | JOB | the rule-based tuner (the loop's default policies alone) | 1.001x |
| DataFusion 47 | JOB | the rule-based tuner (the loop's default policies alone) | 1.000x |
| PostgreSQL 19 | JOB | best of Bao's 49 hint sets per query | 1.585x |
| PostgreSQL 19 | JOB | the rule-based tuner (the loop's default policies alone) | 1.134x |
| LingoDB | JOB | the loop with measured cardinalities | 1.710x |
| LingoDB | JOB | the rule-based tuner (the loop's default policies alone) | 1.177x |
| DuckDB 2.0.1 | JOB-Complex | the rule-based tuner (the loop's default policies alone) | 1.000x |
| DataFusion 47 | JOB-Complex | the rule-based tuner (the loop's default policies alone) | 1.000x |
| PostgreSQL 19 | JOB-Complex | best of Bao's 49 hint sets per query | 1.824x |
| PostgreSQL 19 | JOB-Complex | the rule-based tuner (the loop's default policies alone) | 1.369x |
| LingoDB | JOB-Complex | the loop with measured cardinalities | 3.218x |
| LingoDB | JOB-Complex | the rule-based tuner (the loop's default policies alone) | 2.001x |
| DuckDB 2.0.1 | SEC-EDGAR | the rule-based tuner (the loop's default policies alone) | 1.000x |
| DataFusion 47 | SEC-EDGAR | the rule-based tuner (the loop's default policies alone) | 1.000x |
| PostgreSQL 19 | SEC-EDGAR | best of Bao's 49 hint sets per query | 1.637x |
| PostgreSQL 19 | SEC-EDGAR | the rule-based tuner (the loop's default policies alone) | 1.043x |
| LingoDB | SEC-EDGAR | the loop with measured cardinalities | 1.629x |
| LingoDB | SEC-EDGAR | the rule-based tuner (the loop's default policies alone) | 1.087x |
| DuckDB 2.0.1 | TPC-H SF10 | the rule-based tuner (the loop's default policies alone) | 1.000x |
| DataFusion 47 | TPC-H SF10 | the rule-based tuner (the loop's default policies alone) | 1.000x |
| PostgreSQL 19 | TPC-H SF10 | best of Bao's 49 hint sets per query | 1.705x |
| PostgreSQL 19 | TPC-H SF10 | the rule-based tuner (the loop's default policies alone) | 1.054x |
| LingoDB | TPC-H SF10 | the loop with measured cardinalities | 1.195x |
| LingoDB | TPC-H SF10 | the rule-based tuner (the loop's default policies alone) | 1.019x |
| DuckDB 2.0.1 | JCC-H SF10 | the rule-based tuner (the loop's default policies alone) | 1.000x |
| DataFusion 47 | JCC-H SF10 | the rule-based tuner (the loop's default policies alone) | 1.009x |
| PostgreSQL 19 | JCC-H SF10 | best of Bao's 49 hint sets per query | 1.496x |
| PostgreSQL 19 | JCC-H SF10 | the rule-based tuner (the loop's default policies alone) | 1.017x |
| LingoDB | JCC-H SF10 | the loop with measured cardinalities | 1.236x |
| LingoDB | JCC-H SF10 | the rule-based tuner (the loop's default policies alone) | 1.041x |
| DuckDB 2.0.1 | TPC-DS SF10 | the rule-based tuner (the loop's default policies alone) | 1.000x |
| DataFusion 47 | TPC-DS SF10 | the rule-based tuner (the loop's default policies alone) | 1.000x |
| PostgreSQL 19 | TPC-DS SF10 | best of Bao's 49 hint sets per query | 1.904x |
| PostgreSQL 19 | TPC-DS SF10 | the rule-based tuner (the loop's default policies alone) | 1.150x |
| LingoDB | TPC-DS SF10 | the loop with measured cardinalities | 1.264x |
| LingoDB | TPC-DS SF10 | the rule-based tuner (the loop's default policies alone) | 1.106x |

## Total time per engine and workload

For each engine (row) and workload: the total execution time of the engine's own plans (grey) and of the final plans with DBQ (blue), with the speed-up of the totals and the geometric mean over the workload's queries (`fig_totals.pdf`).

![Total execution time of the engine's own plans and of the final plans with DBQ](fig_totals.png)

## Per query

`main_per_query.csv`, one line per engine, workload and query timed, times in milliseconds (medians of five executions):
`own_plan_ms` the engine's own plan; `own_plan_again_ms` the same plan timed again (A/A); `own_plan_through_dbq_ms` the engine's own plan written into the IR and back; `tuned_plan_ms` the plan the tuner kept; `fallback_decision` and `final_ms` after the fallback test; `speedup_final` own / final; then the other arms where a session has them.

