# Engine settings of the evaluation

The paper's Section 6.1 gives the main settings. This page lists all of them, as the runs of the evaluation used them.

## Machine

One virtual machine with eight dedicated cores of an AMD Ryzen 9 9950X (16 virtual CPUs) and 128 GB of RAM, running
Ubuntu 24.04. Every timing of the paper comes from this machine (`results/README.md` describes the timing protocol).

## Common to the four engines

- Eight threads per engine: DuckDB's `threads`, DataFusion's `target_partitions`, LingoDB's `LINGODB_PARALLELISM`.
  PostgreSQL keeps its own parallel-query settings (below).
- A memory limit of 40 GB per execution. An execution above it fails and counts as a failed candidate; nothing spills to
  disk.
- The workers are started with `--threads 8` and `--memory-limit 40GB` (DuckDB), `--threads 8 --memory-gb 40`
  (DataFusion), and `--parallelism 8 --mem-gb 40` (LingoDB).

## PostgreSQL 19.0

From conda-forge; plans are imposed through the contrib module `pg_plan_advice`, with no code in the engine
(`proto/pg/setup.py`, profile `pod`).

| setting | value |
|---|---|
| `shared_buffers` | 16GB |
| `work_mem` | 2GB |
| `maintenance_work_mem` | 4GB |
| `effective_cache_size` | 48GB |
| `geqo` | off |
| `join_collapse_limit`, `from_collapse_limit` | 20 |
| `shared_preload_libraries` | `pg_plan_advice` |
| parallel query, JIT, everything else | PostgreSQL's defaults |

With GEQO off and both collapse limits at 20, the planner enumerates the join orders of every query exhaustively and
takes plan advice deterministically. The settings that only speed up loading (`wal_level` minimal, `synchronous_commit`
off, `max_wal_size` 16GB) do not affect query execution.

Indexes: the primary keys of each schema. JOB and JOB-Complex additionally have the 23 foreign-key indexes of
`proto/pg/fkindexes_job.sql`. TPC-H, JCC-H, TPC-DS and SEC-EDGAR have no other index, as their specifications define
none (`proto/pg/indexes_none.sql`, `proto/pg/indexes_secedgar.sql`).

## DuckDB 2.0.1

Through an extension built against DuckDB's headers (`dbq/duckdb/`, `proto/duck/`).

| setting | value |
|---|---|
| `threads` | 8 |
| `memory_limit` | 40GB |
| `max_temp_directory_size` | 0GB (no spilling: an execution over the limit fails) |

The database is opened read-only.

## DataFusion 47.0.0

Linked as a library by the program in `dbq/datafusion/` (`proto/df/`). Tables are Parquet files written by
`proto/df/setup.py`; there are no indexes.

| setting | value |
|---|---|
| `datafusion.execution.target_partitions` | 8 |
| memory pool | 40 GB |
| `datafusion.sql_parser.dialect` | `postgresql` |
| `datafusion.execution.parquet.schema_force_view_types` | `false` |
| `datafusion.optimizer.expand_views_at_output` | `true` |

The last three are DBPlanBench's session settings, so that DBPlanBench's plans and ours run under the same configuration.

## LingoDB 0.0.5 (development commit `fab813e`)

The commit is 26 commits after the release 0.0.5.

With the `dbq` dialect (`dbq/`), executed by `proto/device/exec_worker.py`.

| setting | value |
|---|---|
| `LINGODB_PARALLELISM` | 8 |
| `LINGODB_EXECUTION_MODE` | `SPEED` |
| memory | an execution whose anonymous memory exceeds 40 GB is killed and counts as failed |

A tuned plan's `workers` decision is at most eight in the timed runs, the number of threads the engine runs with.
