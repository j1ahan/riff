# PostgreSQL under the schedule layer

PostgreSQL 19 as an engine under `proto/ir2`. No code is added to PostgreSQL; two facilities it ships are the
interface.

| step | PostgreSQL's facility | here |
|---|---|---|
| read the plan | `EXPLAIN (FORMAT JSON, VERBOSE)` | `pg_engine.Pg.read`: the plan as the description that the DuckDB side gets from its extension; lifting it into the plan text, checking it and lowering a plan are `proto/duck/engine.py`'s code, inherited |
| impose an arrangement | `pg_plan_advice` (contrib, new in 19): `SET pg_plan_advice.advice = 'JOIN_ORDER(...) HASH_JOIN(...) INDEX_SCAN(...)'` | `Pg.advice_of`: one `JOIN_ORDER` item per block of inner joins (the outer side first, the inner side after it, in parentheses if it is a join); a join algorithm, named by the join's inner side, and a table access, when the plan sets them |
| was it kept | EXPLAIN's `Supplied Plan Advice: ... /* matched */`, and the plan of the prepared statement | `Pg.run`: refused unless matched, no disabled node, same arrangement |

Files: `pg_engine.py` (the engine side), `pg_worker.py` (the requests of the loop and of `retime_set.py`),
`roundtrip.py` (the audit), `setup.py` (cluster, load, comparison with DuckDB), `hintsets.py` (a baseline on the same
engine: the hint sets that Bao chooses among), `schedule_ref.md` (what a model is told), `schema_job.sql` and
`fkindexes_job.sql` (the Join Order Benchmark's schema and its 23 foreign-key indexes), `schema_secedgar.sql` and
`indexes_secedgar.sql` (SEC-EDGAR's schema and its primary keys).

## What a schedule decides here

The join tree and the sides of every join (`build` is the inner side: hashed in a hash join, read again for every
outer row in a nested loop), the algorithm of a join and the access of a table:

    set (t mi_idx it) method = hash            # hash | merge | merge_materialize | nested_loop | nested_loop_materialize | nested_loop_memoize
    set mi_idx access = index                  # seq | index | index_only | bitmap
    set mi_idx access_index = movie_id_movie_info_idx

What a plan leaves unset, PostgreSQL chooses by cost for the tree it is given; PostgreSQL's own choices are written
into the lifted plan as read-only attributes (`pg_method`, `pg_access`, `pg_index`), which a tuner sees and no lowering
reads. The structural check treats the algorithm and the access as decisions: they change no row. Not decided here:
the parallel workers, the order of a scan's restrictions, and the algorithm of a join that is not an inner join (it
stays in a fence). PostgreSQL estimates an imposed tree as it estimates its own. Its documentation says of plan advice that it "can never force the choice of a plan which the
planner refused to consider in the first place": a schedule reaches what the planner searches and nothing beyond.

## Which plans are taken

A plan may have several blocks of inner joins: the query's own and one per subquery, each lowered to its own
`JOIN_ORDER` item (PostgreSQL's advice names the tables of a subquery `alias@subquery`). A derived table can be an
input of a block; the advice names it by its alias. Joins that are not inner joins (outer, semi, anti) and the
operators with one input stay where PostgreSQL puts them, in fences. An aggregate that PostgreSQL places below a join
(a partial aggregate) counts as part of that join's input. What the reader cannot name is refused when it is lifted,
with the reason: for example a derived table the advice has no name for, or a condition over two tables outside a
block of joins.

## Setup (no root, everything under `.local/`)

    micromamba create -y -p .local/envs/pg19 -c conda-forge postgresql=19.0
    python proto/pg/setup.py init --profile small|ws|pod && python proto/pg/setup.py start
    python proto/pg/setup.py load --workload job          # or secedgar, with data/secedgar_ref.duckdb in place

- The cluster is in `.local/pg/data`, its unix socket in `.local/pg/run`; it listens on no TCP address. Locale C:
  DuckDB compares strings by bytes, and with another locale `MIN` of a string differs.
- The tables are the DuckDB reference database copied value by value (written by DuckDB with every field quoted and
  NULL as `\N`), then the workload's indexes, `VACUUM (ANALYZE)`. JOB: primary keys and the 23 foreign-key indexes.
  SEC-EDGAR: the primary keys of `scripts/secedgar_init.sql` and no other index, since the benchmark has no agreed set.
  `load` ends with a comparison of every column with DuckDB (rows, non-null values, sum or total length).
- Settings: memory by profile (`shared_buffers` 2 / 4 / 16 GB, `work_mem` 256 MB / 512 MB / 2 GB,
  `effective_cache_size` 8 / 16 / 48 GB); `geqo = off` and both collapse limits at 20, so that the planner searches
  every join order of a query and takes advice deterministically; parallel query, JIT and everything else are
  PostgreSQL's defaults. The same settings for PostgreSQL's own plans and for imposed ones.

## How an execution is timed

`PREPARE` under the advice, `EXPLAIN EXECUTE` (which builds the one plan a statement without parameters has), then
`EXECUTE`: the timed executions do not plan. Rows are fetched and compared with DuckDB's.

## A baseline on the same engine: Bao's hint sets

Bao (Marcus et al., SIGMOD 2021) steers PostgreSQL's planner with hint sets: each turns off some of the join methods
{hash, merge, nested loop} and some of the scan methods {sequential, index, index only}. `hintsets.py` tries every
subset that leaves at least one of each on (49 sets, a family that contains Bao's 48) and keeps, per query, the
fastest by measured time. No learned model is involved: this is an upper bound of what a selector of hint sets reaches
on the same queries.

Per query, the hint sets are planned (EXPLAIN only) and grouped by the plan they give (`Pg.signature`: node types,
join types, relations, indexes, no costs). Each distinct plan is executed once, compared with DuckDB's rows, and stopped
after `max(--floor, --factor x the best time so far)`. The three fastest that beat PostgreSQL's own plan are executed
twice more, and the best by the median of three is kept; if none beats it, the own plan is kept.

The output directory is an arm for `proto/retime_set.py`. `q<Q>/best.mlir` holds the choice as a plan text,
`// postgres-hints enable_nestloop=off,enable_seqscan=off`, which the engine side runs by turning those planner flags
off for the statement (`SET` before `PREPARE`, `RESET` after); only the six flags above are taken, and only `off`.
`// postgres-native` is PostgreSQL's own plan with no advice and no flag.

    python proto/pg/hintsets.py --workload job --out proto/runs/pg/hints_job_here [--queries 1a 6d] [--floor 0.5 --factor 2]
    python proto/retime_set.py --start RUN --arm loop=RUN --arm hints=proto/runs/pg/hints_job_here --out SESSION \
        --local-rpc .local/rpc_pg --reps 5 --aa

## Limits

- Joins that are not inner joins are not reordered, and nothing moves across a fence.
- The plan of a candidate is not described back to the tuner with PostgreSQL's estimates for it, although PostgreSQL
  estimates the imposed tree.
- The hint-set baseline executes every distinct plan of every query to find the fastest: it bounds what a selector
  could reach, it is not a selector.
