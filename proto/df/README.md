# DataFusion under the schedule layer

DataFusion 47.0.0 as an engine under `proto/ir2`. DataFusion is a library, and nothing in it is changed: the program
`dbq-df` (`dbq/datafusion/src/main.rs`, Rust) links it, reads the plans it makes and gives it plans back. As on DuckDB,
what crosses the interface is the arrangement of the join blocks.

## How a plan is read

The semantics are read from the optimized logical plan, where columns have qualified names. A **block** is a maximal
tree of inner joins on column equalities, read through projections that only select columns. Its leaves are scans of
base tables with the filters DataFusion puts on them, or anything else (a derived table, an aggregation, a join that
is no inner join), which is a **fence**: it is described as it stands and takes no decision.

The arrangement is read from the physical plan. DataFusion fixes the join tree in its logical plan and chooses the
build side (the left input of a hash join) and the mode of every hash join in one rule of its physical optimizer,
`join_selection`. `dbq-df` runs the rules of the physical optimizer one by one, as DataFusion runs them; around that
rule the leaves of the blocks carry a mark, so that the sides it chose can be read.

## The engine side

`dbq-df` is one process that answers requests, one JSON object per line: `describe` (DataFusion's own plan of a
query as blocks, fences and the arrangement it chose), `run` (execute under an arrangement, or DataFusion's own plan;
a fresh physical plan per execution, only the execution is timed, the rows go to an Arrow file), `explain`, `tables`.

An arrangement is imposed in DataFusion's own pipeline. The joins of a block are rebuilt in the logical plan in the
tree asked for, with the keys derived from the key equalities of the block; DataFusion's rule prunes the columns
again, its planner makes the physical plan, and `join_selection` runs with the rebuilt joins hidden from it, so that
it decides every other join as it does in its own plan. Every other rule of the physical optimizer runs unchanged.

`df_engine.py` is the Python side. It is a subclass of the DuckDB side's reader (`proto/duck/engine.py`): lifting a
description into the plan text, checking a plan and lowering it are that module's code. `df_worker.py` answers the
requests of the loop and of the timing tool. `roundtrip.py` is the audit: lift, identity (the arrangement given back
gives DataFusion's own physical plan, text for text), the plan's own schedule, random arrangements. `setup.py` writes
the Parquet files DataFusion reads, one per table, from the reference database of a workload.

## What a schedule decides here

The join tree of every block, the build side of every join in it, the worker threads (`target_partitions`). Not: the
mode of a hash join (one hash table collected from the build side, or one per partition; DataFusion's threshold on
the estimated size of the build side decides it, as in its own plans), the order of a scan's filters, the key list
of a join (every key equality is applied at the join where its two columns meet), the join algorithm (hash joins
only).

DataFusion 47 does not order joins by cost: the join tree of its own plan follows the query text. A query written in
an unfavourable order therefore leaves much to gain, and a speed-up over DataFusion's own plan is to be read with
that in mind.

## Running

    cargo build --release --manifest-path dbq/datafusion/Cargo.toml --target-dir .local/build-df
    .venv/bin/python proto/df/setup.py export --workload job             # data/job-parquet, from data/job_ref.duckdb
    .venv/bin/python proto/df/df_engine.py view 1a                       # what a writer of schedules reads
    .venv/bin/python proto/df/roundtrip.py --workload job --out DIR --random 3 --run

`Cargo.lock` pins every crate; the build fetches them. `DBQ_DF_BIN` names another place of the program and
`DBQ_DF_DATA` another data directory. The time limit of a run stops waiting for the query, but its tasks may go on
computing inside the process; the engine side therefore starts a new `dbq-df` after every execution that hit the time
limit or the memory limit (`--memory-gb`).
