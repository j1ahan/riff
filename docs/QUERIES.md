# Workloads and their queries

The paper's Section 6.1 refers here for the 288 queries of the six workloads. Each list is the one the code reads
(`all_queries` in `proto/ldb.py`): every `<name>.sql` file of the workload's query directory. All four engines run
the same list. The last two sections list the queries left out of single experiments, with the reason for each.

| workload | queries | query directory |
|---|---|---|
| TPC-H (scale factor 10) | 22 | `lingo-db/resources/sql/tpch/` |
| JCC-H (scale factor 10) | 22 | `proto/sql/jcch_sf10/` |
| TPC-DS (scale factor 10) | 85 | `proto/sql/tpcds_sf10/` |
| JOB | 113 | `lingo-db/resources/sql/job/` |
| JOB-Complex | 30 | `proto/sql/job_complex/` |
| SEC-EDGAR | 16 | `proto/sql/secedgar/` |

`lingo-db/` is LingoDB's checkout, fetched by `scripts/get-lingodb.sh` (see the README).

## TPC-H (scale factor 10): 22 queries

```
1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20
21 22
```

## JCC-H (scale factor 10): 22 queries

```
1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20
21 22
```

## TPC-DS (scale factor 10): 85 queries

LingoDB's repository holds 103 TPC-DS queries (`lingo-db/resources/sql/tpcds/`). The list keeps the 85 on which
LingoDB returns DuckDB's result and whose LingoDB plan RIFF can read, verify against itself and execute
(`proto/tpcds_cover.py` performs these checks). The other 18 are left out:

```
4 9 11 21 31 34 36 44 47 49 51 54 57 71 73 74 78 83
```

On ten of them the engines return different results: LingoDB's result differs from DuckDB's (21 34 36 49 51 54 71
73 78 83). The LingoDB reference plans of the other eight assign the same identifier to distinct columns (4 9 11 31 44
47 57 74): a column defined in two branches of the plan, or column names carried across a union. These plans violate
the column uniqueness requirement of the plan model (Section 4.1 of the paper), so RIFF cannot track their column
references across plan rearrangements.

The 85 queries:

```
1 2 3 5 6 7 8 10 12 13 14a 14b 15 16 17 18 19 20 22 23a
23b 24a 24b 25 26 27 28 29 30 32 33 35 37 38 39a 39b 40 41 42 43
45 46 48 50 52 53 55 56 58 59 60 61 62 63 64 65 66 67 68 69
70 72 75 76 77 79 80 81 82 84 85 86 87 88 89 90 91 92 93 94
95 96 97 98 99
```

## JOB: 113 queries

```
1a 1b 1c 1d 2a 2b 2c 2d 3a 3b 3c 4a 4b 4c 5a 5b 5c 6a 6b 6c
6d 6e 6f 7a 7b 7c 8a 8b 8c 8d 9a 9b 9c 9d 10a 10b 10c 11a 11b 11c
11d 12a 12b 12c 13a 13b 13c 13d 14a 14b 14c 15a 15b 15c 15d 16a 16b 16c 16d 17a
17b 17c 17d 17e 17f 18a 18b 18c 19a 19b 19c 19d 20a 20b 20c 21a 21b 21c 22a 22b
22c 22d 23a 23b 23c 24a 24b 25a 25b 25c 26a 26b 26c 27a 27b 27c 28a 28b 28c 29a
29b 29c 30a 30b 30c 31a 31b 31c 32a 32b 33a 33b 33c
```

## JOB-Complex: 30 queries

The 30 queries of JOB-Complex, copied unchanged; `proto/sql/job_complex/SOURCE.md` gives their source and licence.

```
1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20
21 22 23 24 25 26 27 28 29 30
```

## SEC-EDGAR: 16 queries

Six query templates (1, 2, 3, 4, 6, 24); templates 2, 3, 4, 6 and 24 have three bindings each (`<n>`, `<n>b`,
`<n>c`).

```
1 2 2b 2c 3 3b 3c 4 4b 4c 6 6b 6c 24 24b 24c
```

## Queries that are not tuned on one engine

The 288 queries on four engines give 1,152 engine-query combinations. RIFF tunes 1,132 of them. The other 20 keep
their reference plan and are left out of the numbers of Section 6.4 (total execution times and geometric means). The
11 combinations on PostgreSQL are also the queries left out of Section 6.3, which reports the other 277.

| Engine | Workload | Queries | Reason |
|---|---|---|---|
| PostgreSQL | TPC-H | 17, 20 | the reference plan does not finish within ten minutes |
| PostgreSQL | JCC-H | 17, 20 | the reference plan does not finish within ten minutes |
| PostgreSQL | TPC-DS | 1, 6, 81, 95 | the reference plan does not finish within ten minutes |
| PostgreSQL | TPC-DS | 30 | timing the reference plan exceeds the time limit |
| PostgreSQL | TPC-DS | 70, 86 | PostgreSQL rejects the query text (the alias `lochierarchy` inside an `ORDER BY` expression) |
| DuckDB | JCC-H | 21 | the reference plan does not finish within ten minutes |
| DataFusion | JCC-H | 21 | the reference plan does not finish within ten minutes |
| DataFusion | TPC-DS | 72 | timing the reference plan exceeds the time limit |
| LingoDB | JCC-H | 21 | the reference plan does not finish within ten minutes |
| LingoDB | TPC-DS | 23b | the reference plan reuses column identifiers (a column defined in two branches), and the adapter cannot give the plan back to LingoDB |
| LingoDB | TPC-H | 8 | the reference plan reuses column identifiers, and the plan that RIFF gives back to LingoDB does not reproduce it; the query is timed with its reference plan |
| LingoDB | JCC-H | 8 | as TPC-H 8 |
| LingoDB | TPC-DS | 8, 23a | as TPC-H 8 |

By reason: 13 combinations whose reference plan exceeds the time limits (the first, second, third, fourth, sixth, seventh,
eighth and ninth rows), two whose text PostgreSQL rejects, and five on LingoDB whose reference plan reuses column
identifiers. By engine: 11 on PostgreSQL, one on DuckDB, two on DataFusion and six on LingoDB.

`results/README.md` gives, for each engine and workload, how many of the listed queries were timed (column
`queries timed / listed`), and `results/main_per_query.csv` the time of every query.

## The queries of the experiment with DBPlanBench (Section 6.2): 273 of the 288

DBPlanBench's search runs on the queries that both DBPlanBench and RIFF's DataFusion adapter support. Fifteen of the
288 queries are left out:

| workload | queries | reason |
|---|---|---|
| TPC-H | 11 | the result is empty, which DBPlanBench's validation refuses |
| JCC-H | 21 | the execution does not finish |
| TPC-DS | 2 5 23a 23b 64 66 | DBPlanBench's DataFusion build fails on them |
| TPC-DS | 24a | the result is empty |
| TPC-DS | 14b 39a 39b | two result columns have the same name, which DBPlanBench's validation refuses |
| TPC-DS | 8 59 95 | RIFF's DataFusion adapter cannot translate the reference plan |
