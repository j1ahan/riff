# Main results: tuned plans against each engine's own plan

Every timing comes from one machine: 8 dedicated cores of an AMD Ryzen 9 9950X (16 virtual CPUs), 128 GB, Ubuntu 24.04. DuckDB, DataFusion and LingoDB run with 8 threads; PostgreSQL uses its parallel query defaults. The tuner is Claude Haiku 5.5 behind the Lean verifier, 3 rounds of 4 schedules per query, on the optimizer's estimates only (the main loop of every engine).

A timing session runs each plan once untimed, then times every distinct plan of a query in five interleaved rounds; a plan's time is the median of its five executions. The engine's own plan is timed a second time (A/A) to show the noise. After tuning, a separate test keeps the tuned plan only if it is at least 3% faster than the engine's own plan over three interleaved pairs; otherwise the engine's own plan stays (`final`). A query that the engine's own plan cannot run within ten minutes, or that the adapter cannot translate, is not tuned and counts at 1.00x in the mean over the workload. Every execution's result is compared with DuckDB's. PostgreSQL: the queries whose translation changed with the adapter's later fixes (outer, semi and anti joins decided outside the reorderable blocks; result columns named) were tuned and timed again in a second session with the same budget; their rows come from that session, and the model calls of both passes are counted.

Cells finished: 24 of 24.

## Per cell

Totals are sums of the per-query medians over the queries timed. Mean speed-up: geometric mean of own / final over every query of the workload (untuned ones at 1.00x); before fallback: over the timed queries, tuned plan without the fallback test.

| engine | workload | queries timed / listed | own plans, total s | final plans, total s | total ratio | mean speed-up | before fallback | A/A | faster > 5% | slower > 5% | own plan kept by the fallback test | wrong results | model calls, $ |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| DuckDB 2.0.1 | JOB | 113 / 113 | 5.20 | 3.87 | 1.34x | 1.296x | 1.292x | 0.991x | 69 | 0 | 25 | 0 | 339, 1.10 |
| DataFusion 47 | JOB | 113 / 113 | 100.05 | 24.75 | 4.04x | 1.807x | 1.810x | 1.001x | 79 | 0 | 21 | 0 | 339, 0.95 |
| PostgreSQL 19 | JOB | 113 / 113 | 75.26 | 29.82 | 2.52x | 1.871x | 1.871x | 1.006x | 69 | 0 | 42 | 0 | 339, 1.33 |
| LingoDB | JOB | 113 / 113 | 7.10 | 3.88 | 1.83x | 1.563x | 1.569x | 0.994x | 86 | 0 | 23 | 0 | 339, 1.28 |
| DuckDB 2.0.1 | JOB-Complex | 30 / 30 | 1.60 | 1.20 | 1.33x | 1.286x | 1.287x | 0.998x | 21 | 1 | 6 | 0 | 90, 0.31 |
| DataFusion 47 | JOB-Complex | 30 / 30 | 79.17 | 11.65 | 6.79x | 2.178x | 2.175x | 0.998x | 19 | 0 | 9 | 0 | 90, 0.29 |
| PostgreSQL 19 | JOB-Complex | 30 / 30 | 53.01 | 13.98 | 3.79x | 2.586x | 2.589x | 1.008x | 25 | 0 | 5 | 0 | 90, 0.38 |
| LingoDB | JOB-Complex | 30 / 30 | 46.11 | 1.03 | 44.68x | 3.354x | 3.354x | 0.998x | 29 | 0 | 1 | 0 | 90, 0.35 |
| DuckDB 2.0.1 | SEC-EDGAR | 16 / 16 | 5.29 | 4.01 | 1.32x | 1.230x | 1.122x | 0.996x | 7 | 0 | 8 | 0 | 48, 0.09 |
| DataFusion 47 | SEC-EDGAR | 16 / 16 | 20.82 | 18.33 | 1.14x | 1.095x | 1.097x | 0.999x | 6 | 0 | 9 | 0 | 48, 0.08 |
| PostgreSQL 19 | SEC-EDGAR | 16 / 16 | 122.52 | 106.57 | 1.15x | 1.220x | 1.220x | 1.004x | 5 | 0 | 11 | 0 | 60, 0.14 |
| LingoDB | SEC-EDGAR | 16 / 16 | 11.11 | 6.51 | 1.71x | 1.551x | 1.565x | 0.995x | 13 | 0 | 3 | 0 | 48, 0.13 |
| DuckDB 2.0.1 | TPC-H SF10 | 22 / 22 | 1.77 | 1.77 | 1.00x | 1.013x | 1.002x | 0.992x | 2 | 1 | 12 | 0 | 66, 0.10 |
| DataFusion 47 | TPC-H SF10 | 22 / 22 | 14.65 | 12.45 | 1.18x | 1.185x | 1.180x | 1.002x | 7 | 0 | 11 | 0 | 66, 0.14 |
| PostgreSQL 19 | TPC-H SF10 | 20 / 22 | 163.16 | 76.75 | 2.13x | 1.369x | 1.411x | 0.999x | 7 | 0 | 13 | 0 | 84, 0.24 |
| LingoDB | TPC-H SF10 | 22 / 22 | 3.74 | 3.22 | 1.16x | 1.193x | 1.198x | 1.000x | 15 | 0 | 7 | 0 | 63, 0.20 |
| DuckDB 2.0.1 | JCC-H SF10 | 21 / 22 | 2.92 | 2.33 | 1.26x | 1.172x | 1.168x | 1.000x | 4 | 0 | 13 | 0 | 63, 0.10 |
| DataFusion 47 | JCC-H SF10 | 21 / 22 | 15.95 | 13.18 | 1.21x | 1.197x | 1.206x | 0.996x | 8 | 1 | 8 | 0 | 63, 0.13 |
| PostgreSQL 19 | JCC-H SF10 | 20 / 22 | 154.41 | 95.83 | 1.61x | 1.377x | 1.426x | 1.010x | 8 | 0 | 10 | 0 | 84, 0.22 |
| LingoDB | JCC-H SF10 | 21 / 22 | 9.01 | 6.98 | 1.29x | 1.204x | 1.215x | 1.010x | 13 | 0 | 8 | 0 | 60, 0.19 |
| DuckDB 2.0.1 | TPC-DS SF10 | 85 / 85 | 6.76 | 6.67 | 1.01x | 1.029x | 1.014x | 1.002x | 10 | 5 | 56 | 0 | 255, 0.57 |
| DataFusion 47 | TPC-DS SF10 | 84 / 85 | 49.35 | 38.50 | 1.28x | 1.314x | 1.320x | 1.002x | 45 | 0 | 31 | 0 | 252, 0.76 |
| PostgreSQL 19 | TPC-DS SF10 | 77 / 85 | 519.80 | 359.53 | 1.45x | 1.421x | 1.472x | 1.000x | 40 | 0 | 37 | 0 | 282, 1.07 |
| LingoDB | TPC-DS SF10 | 84 / 85 | 11.50 | 9.82 | 1.17x | 1.234x | 1.235x | 0.997x | 46 | 0 | 36 | 0 | 246, 1.06 |

## Other arms of the same sessions

Geometric mean of own / arm over the timed queries.

| engine | workload | arm | mean speed-up |
|---|---|---|---|
| DuckDB 2.0.1 | JOB | DuckDB re-planning its own plan with its estimates | 0.777x |
| DuckDB 2.0.1 | JOB | the tuned plan re-planned with DuckDB's estimates | 0.977x |
| PostgreSQL 19 | JOB | best of Bao's 49 hint sets per query | 1.563x |
| LingoDB | JOB | the loop with measured cardinalities | 1.709x |
| LingoDB | JOB | LingoDB's default rules alone | 1.181x |
| LingoDB | JOB | LingoDB's optimizer with the exact cardinality of every base table | 1.092x |
| DuckDB 2.0.1 | JOB-Complex | DuckDB re-planning its own plan with its estimates | 0.729x |
| DuckDB 2.0.1 | JOB-Complex | the tuned plan re-planned with DuckDB's estimates | 0.929x |
| PostgreSQL 19 | JOB-Complex | best of Bao's 49 hint sets per query | 1.824x |
| LingoDB | JOB-Complex | the loop with measured cardinalities | 3.114x |
| LingoDB | JOB-Complex | LingoDB's default rules alone | 1.944x |
| LingoDB | JOB-Complex | LingoDB's optimizer with the exact cardinality of every base table | 1.339x |
| DuckDB 2.0.1 | SEC-EDGAR | DuckDB re-planning its own plan with its estimates | 0.934x |
| DuckDB 2.0.1 | SEC-EDGAR | the tuned plan re-planned with DuckDB's estimates | 1.185x |
| PostgreSQL 19 | SEC-EDGAR | best of Bao's 49 hint sets per query | 1.672x |
| LingoDB | SEC-EDGAR | the loop with measured cardinalities | 1.614x |
| LingoDB | SEC-EDGAR | LingoDB's default rules alone | 1.077x |
| LingoDB | SEC-EDGAR | LingoDB's optimizer with the exact cardinality of every base table | 1.003x |
| DuckDB 2.0.1 | TPC-H SF10 | DuckDB re-planning its own plan with its estimates | 0.978x |
| DuckDB 2.0.1 | TPC-H SF10 | the tuned plan re-planned with DuckDB's estimates | 1.007x |
| PostgreSQL 19 | TPC-H SF10 | best of Bao's 49 hint sets per query | 1.662x |
| LingoDB | TPC-H SF10 | the loop with measured cardinalities | 1.191x |
| LingoDB | TPC-H SF10 | LingoDB's default rules alone | 1.021x |
| LingoDB | TPC-H SF10 | LingoDB's optimizer with the exact cardinality of every base table | 1.023x |
| DuckDB 2.0.1 | JCC-H SF10 | DuckDB re-planning its own plan with its estimates | 1.074x |
| DuckDB 2.0.1 | JCC-H SF10 | the tuned plan re-planned with DuckDB's estimates | 1.179x |
| PostgreSQL 19 | JCC-H SF10 | best of Bao's 49 hint sets per query | 1.500x |
| LingoDB | JCC-H SF10 | the loop with measured cardinalities | 1.228x |
| LingoDB | JCC-H SF10 | LingoDB's default rules alone | 1.045x |
| LingoDB | JCC-H SF10 | LingoDB's optimizer with the exact cardinality of every base table | 1.018x |
| DuckDB 2.0.1 | TPC-DS SF10 | DuckDB re-planning its own plan with its estimates | 0.954x |
| DuckDB 2.0.1 | TPC-DS SF10 | the tuned plan re-planned with DuckDB's estimates | 0.984x |
| PostgreSQL 19 | TPC-DS SF10 | best of Bao's 49 hint sets per query | 1.889x |
| LingoDB | TPC-DS SF10 | the loop with measured cardinalities | 1.271x |
| LingoDB | TPC-DS SF10 | LingoDB's default rules alone | 1.108x |
| LingoDB | TPC-DS SF10 | LingoDB's optimizer with the exact cardinality of every base table | 0.977x |

## Total time per engine and workload

For each engine (row) and workload: the total execution time of the engine's own plans (grey) and of the final plans with DBQ (blue), with the speed-up of the totals and the geometric mean over the workload's queries (`fig_totals.pdf`).

![Total execution time of the engine's own plans and of the final plans with DBQ](fig_totals.png)

## Per query

`main_per_query.csv`, one line per engine, workload and query timed, times in milliseconds (medians of five executions):
`own_plan_ms` the engine's own plan; `own_plan_again_ms` the same plan timed again (A/A); `own_plan_through_dbq_ms` the engine's own plan written into the IR and back; `tuned_plan_ms` the plan the tuner kept; `fallback_decision` and `final_ms` after the fallback test; `speedup_final` own / final; then the other arms where a session has them.

