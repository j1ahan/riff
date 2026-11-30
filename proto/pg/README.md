# PostgreSQL under the schedule layer

PostgreSQL 19 as an engine under `proto/ir2`. No code is added to PostgreSQL; two facilities it ships are the
interface.

| step | PostgreSQL's facility | here |
|---|---|---|
| read the plan | `EXPLAIN (FORMAT JSON, VERBOSE)` | `pg_engine.Pg.read`: the plan as the description that the DuckDB side gets from its extension; lifting it into the plan text, checking it and lowering a plan are `proto/duck/engine.py`'s code, inherited |
| impose an arrangement | `pg_plan_advice` (contrib, new in 19): `SET pg_plan_advice.advice = 'JOIN_ORDER(...)'` | `Pg.advice_of`: the outer side first, the inner side after it, in parentheses if it is a join |
| was it kept | EXPLAIN's `Supplied Plan Advice: ... /* matched */`, and the plan of the prepared statement | `Pg.run`: refused unless matched, no disabled node, same arrangement |

Files: `pg_engine.py` (the engine side), `pg_worker.py` (the requests of the loop and of `retime_set.py`),
`roundtrip.py` (the audit), `setup.py` (cluster, load, comparison with DuckDB), `schedule_ref.md` (what a model is
told), `schema_job.sql` and `fkindexes_job.sql` (the Join Order Benchmark's schema and its 23 foreign-key indexes).

## What a schedule decides here

The join tree and the sides of every join (`build` is the inner side: hashed in a hash join, read again for every
outer row in a nested loop). Not: the join algorithm, the scan method, the parallel workers, which PostgreSQL chooses
by cost for the tree it is given; the order of a scan's restrictions. PostgreSQL estimates an imposed tree as it
estimates its own. Its documentation says of plan advice that it "can never force the choice of a plan which the
planner refused to consider in the first place": a schedule reaches what the planner searches and nothing beyond.

This version takes plans that are one block of inner joins over base tables below operators with one input. Anything
else is refused when it is lifted, with the reason.

## Setup (no root, everything under `.local/`)

    micromamba create -y -p .local/envs/pg19 -c conda-forge postgresql=19.0
    python proto/pg/setup.py init --profile small|ws|pod && python proto/pg/setup.py start
    python proto/pg/setup.py load --workload job

- The cluster is in `.local/pg/data`, its unix socket in `.local/pg/run`; it listens on no TCP address. Locale C:
  DuckDB compares strings by bytes, and with another locale `MIN` of a string differs.
- The tables are the DuckDB reference database copied value by value (written by DuckDB with every field quoted and
  NULL as `\N`), then primary keys, the foreign-key indexes, `VACUUM (ANALYZE)`. `load` ends with a comparison of
  every column with DuckDB (rows, non-null values, sum or total length).
- Settings: memory by profile (`shared_buffers` 2 / 4 / 16 GB, `work_mem` 256 MB / 512 MB / 2 GB,
  `effective_cache_size` 8 / 16 / 48 GB); `geqo = off` and both collapse limits at 20, so that the planner searches
  every join order of a query and takes advice deterministically; parallel query, JIT and everything else are
  PostgreSQL's defaults. The same settings for PostgreSQL's own plans and for imposed ones.

## How an execution is timed

`PREPARE` under the advice, `EXPLAIN EXECUTE` (which builds the one plan a statement without parameters has), then
`EXECUTE`: the timed executions do not plan. Rows are fetched and compared with DuckDB's.

## Limits

- One block of inner joins per plan; no outer joins or subqueries yet.
- The plan of a candidate is not described back to the tuner with PostgreSQL's estimates for it, although PostgreSQL
  estimates the imposed tree.
