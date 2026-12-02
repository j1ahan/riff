# Results: JOB and JOB-Complex

Every number below comes from one timing session per engine and workload, on an AMD EPYC 7443 (24 cores). LingoDB
and DuckDB ran with 12 threads, PostgreSQL 19 with its default settings. In a session every plan of every arm is run
once to warm up, then in five interleaved rounds; the median of the five is the plan's time. **Every execution is
compared with DuckDB's result for the query: 11,695 timed executions, 0 wrong results, 0 failures.**

- *own plan*: the plan the engine's optimizer chose.
- *tuned plan*: the plan the tuning loop kept. A small language model (Claude Haiku) writes schedules for the
  optimizer's plan, three calls per query. Every schedule is checked before it runs; the loop keeps a candidate only
  when it is faster in paired timings, and keeps the own plan otherwise.
- *total*: the sum over the queries of the median time per query. *Speed-up of the total* = own total / tuned total.
  The total is set by the longest queries. The per-query view does not depend on that: the geometric mean of
  (own time / tuned time) over the queries, with a 95% bootstrap interval over the queries, and the median.
- The plans are in `recorded/`, and the per-query times in `recorded/timings/`.

## Summary

| engine | workload | queries | own plans, total | tuned plans, total | speed-up of the total | per query, geometric mean [95%] | per query, median | at least 5% faster / slower | timed executions / wrong |
|---|---|---|---|---|---|---|---|---|---|
| LingoDB | JOB | 113 | 12.1 s | 6.99 s | **1.73x** | **1.59x** [1.45, 1.75] | 1.34x | 91 / 4 | 3,255 / 0 |
| LingoDB | JOB-Complex | 28 of 30 | 57.1 s | 2.05 s | **27.8x** | **2.63x** [1.66, 4.90] | 1.68x | 27 / 0 | 1,065 / 0 |
| LingoDB | JOB-Complex, against the own plan with the hashing defect avoided (see below) | 28 of 30 | 3.60 s | 2.05 s | **1.75x** | **1.70x** [1.51, 1.92] | 1.67x | 27 / 0 | same session |
| DuckDB | JOB | 113 | 12.8 s | 9.20 s | **1.39x** | **1.31x** [1.21, 1.44] | 1.12x | 66 / 19 | 3,000 / 0 |
| DuckDB | JOB-Complex | 30 | 3.91 s | 3.31 s | **1.18x** | **1.17x** [1.06, 1.31] | 1.05x | 15 / 7 | 770 / 0 |
| PostgreSQL | JOB | 113 | 115.8 s | 58.1 s | **1.99x** | **1.65x** [1.41, 1.97] | 1.15x | 70 / 11 | 2,925 / 0 |
| PostgreSQL | JOB-Complex | 30 | 93.5 s | 21.3 s | **4.40x** | **2.65x** [2.00, 3.49] | 2.83x | 23 / 3 | 680 / 0 |

Running the own plan a second time in the same session (the noise floor) gives
LingoDB JOB 1.00x, LingoDB JOB-Complex 1.01x, DuckDB JOB 1.00x, DuckDB JOB-Complex 1.01x, PostgreSQL JOB 1.01x, PostgreSQL JOB-Complex 1.00x. On DuckDB and PostgreSQL the tuned plan reaches the
engine through the schedule layer (an optimizer hook, plan advice); passing the own plan through it unchanged gives
DuckDB JOB 0.99x, DuckDB JOB-Complex 0.98x, PostgreSQL JOB 0.99x, PostgreSQL JOB-Complex 1.00x.

## Other plans timed in the same sessions

| engine | workload | plans | total | speed-up of the total | per query, geometric mean [95%] | at least 5% faster / slower |
|---|---|---|---|---|---|---|
| LingoDB | JOB | the loop on estimates only | 7.43 s | 1.63x | 1.49x [1.37, 1.64] | 83 / 1 |
| LingoDB | JOB | LingoDB's optimizer given exact base-table cardinalities | 10.9 s | 1.11x | 1.08x [1.03, 1.12] | 38 / 19 |
| LingoDB | JOB-Complex | LingoDB's own plan with the hashing defect avoided | 3.60 s | 15.9x | 1.55x [1.01, 2.71] | 7 / 3 |
| LingoDB | JOB-Complex | the loop on estimates only | 1.89 s | 30.2x | 2.87x [1.80, 5.29] | 25 / 0 |
| LingoDB | JOB-Complex | LingoDB's optimizer given exact base-table cardinalities | 12.7 s | 4.50x | 1.39x [1.04, 2.24] | 13 / 7 |
| PostgreSQL | JOB | the loop, join trees and sides only | 55.8 s | 2.07x | 1.49x [1.34, 1.68] | 67 / 11 |
| PostgreSQL | JOB | the best of Bao's 49 hint sets per query | 67.0 s | 1.73x | 1.50x [1.29, 1.76] | 46 / 7 |
| PostgreSQL | JOB | per query, the faster of the tuned plan and the best hint set | 49.6 s | 2.34x | 1.99x [1.67, 2.40] | |
| PostgreSQL | JOB-Complex | the best of Bao's 49 hint sets per query | 41.0 s | 2.28x | 1.64x [1.33, 2.06] | 17 / 2 |
| PostgreSQL | JOB-Complex | per query, the faster of the tuned plan and the best hint set | 20.2 s | 4.63x | 2.75x [2.05, 3.65] | |

## What to keep in mind

1. **The totals are set by a few long queries.** On LingoDB JOB-Complex, Q12 and Q14 are
   53.4 s of the 57.1 s; on PostgreSQL JOB, 16b alone is
   11.6 s of 115.8 s. The per-query geometric mean and median are the
   measures to compare across rows.
2. **LingoDB JOB-Complex: most of the total comes from a defect in LingoDB, not from a better join order.** LingoDB
   hashes a composite key so that two equal short strings cancel, and every row falls into one hash chain. Q12 takes
   29.1 s with its own plan and 245 ms once the key keeps one pair per class of equal columns;
   Q14 24.4 s and 100 ms. The schedule layer keeps one key pair per class by construction,
   so every tuned plan avoids the defect. The row "against the own plan with the hashing defect avoided" is the fair
   comparison: 1.75x on the total, 1.70x [1.51, 1.92] per query, 27 of 28 queries faster, none slower.
3. **LingoDB JOB-Complex has 28 of the 30 queries.** Q19: LingoDB's own plan goes above the worker's 20 GB memory limit
   and is stopped, so there is no plan to start from. Q17 is left out because one of the comparison arms (exact
   cardinalities) has no plan for it that runs within the memory limit. An earlier session of the same tuned plans
   with Q17 (29 queries) gives 1.19x on Q17 and 2.50x over the 29. DuckDB and PostgreSQL have all 30.
4. **A few queries gain very much.** PostgreSQL JOB 1b 119x (48 ms to 0.4 ms), 1d 118x (50 ms to 0.4 ms);
   DuckDB JOB 5a 42.9x (438 ms to 10 ms). Without the three largest per row, the
   geometric mean is LingoDB JOB 1.52x, DuckDB JOB 1.24x, PostgreSQL JOB 1.48x,
   PostgreSQL JOB-Complex 2.33x.
5. **Some tuned plans are slower than the own plan in the session.** The loop judged each plan on its own timings;
   a session is a later, separate run. Slower by 5% or more: LingoDB JOB 4 (10a 0.89x, 14b 0.93x, 31b 0.93x),
   LingoDB JOB-Complex 0, DuckDB JOB 19 (24b 0.81x, 26b 0.85x, 29a 0.87x), DuckDB JOB-Complex 7 (5 0.88x, 7 0.91x, 17 0.91x),
   PostgreSQL JOB 11 (33b 0.76x, 7c 0.81x, 24a 0.83x), PostgreSQL JOB-Complex 3 (14 0.93x, 8 0.94x, 1 0.95x).
6. **PostgreSQL: Bao's hint sets are the baseline.** The best of the 49 sets per query is found by executing all of
   them (1,544 executions on JOB, 470 on JOB-Complex; the loop executed 1,387 and 372).
   Query by query, tuned plan over best hint set: JOB 1.10x [0.94, 1.28] (the interval includes 1: level),
   JOB-Complex 1.62x [1.31, 2.02]. The tuned plan is ahead by 5% or more on 51 JOB and 19 JOB-Complex queries,
   the hint set on 30 JOB and 6 JOB-Complex queries (Q1, Q5, Q8, Q14, Q25, Q26); on Q5 the hint set reaches
   10.5x and the tuned plan 6.86x. The two win on different queries: taking the faster per query gives
   1.99x on JOB and 2.75x on JOB-Complex.
7. **PostgreSQL JOB-Complex Q5.** In a first probe, Q5's own plan was stopped at the probe's limit (600 s); that
   was its untimed first run, with the data most likely not yet in memory. Run again with the same settings it took
   11.6 s, and in this session 8.27 s. It is included like every other query.
8. **The engines are not compared with one another.** Each engine runs its own plans with its own settings, and the
   sessions ran on different days on the same model of machine. All times are with warm caches.
9. **Cost of tuning** (language-model calls, their price, plans executed by the loop):
   LingoDB JOB 339 calls, 1.47 USD, 1,456 executions; LingoDB JOB-Complex 87 calls, 0.41 USD, 391 executions; DuckDB JOB 339 calls, 1.10 USD, 1,269 executions; DuckDB JOB-Complex 90 calls, 0.30 USD, 358 executions; PostgreSQL JOB 339 calls, 1.32 USD, 1,387 executions; PostgreSQL JOB-Complex 90 calls, 0.39 USD, 372 executions.

## Per-query times

| engine | workload | file |
|---|---|---|
| LingoDB | JOB | `recorded/timings/lingodb_job.csv` |
| LingoDB | JOB-Complex | `recorded/timings/lingodb_jobcomplex.csv` |
| DuckDB | JOB | `recorded/timings/duckdb_job.csv` |
| DuckDB | JOB-Complex | `recorded/timings/duckdb_jobcomplex.csv` |
| PostgreSQL | JOB | `recorded/timings/postgresql_job.csv` |
| PostgreSQL | JOB-Complex | `recorded/timings/postgresql_jobcomplex.csv` |

Columns: the query, the median time of the own plan and of the tuned plan in milliseconds, the speed-up, then the other plans of the session. A query where the loop kept the own plan has the same time in both columns.
