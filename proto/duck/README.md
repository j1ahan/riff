# DuckDB under the schedule layer

DuckDB 2.0.1 as an engine under `proto/ir2`. DuckDB has no IR like LingoDB's; what crosses the interface is the
arrangement of its join blocks.

## How a plan is read

A plan is read as **blocks** and **fences**. A block is a tree of inner joins (or cross products) with the filter on
it; its leaves are base-table scans or any other operator, such as a derived table. Everything else is a fence: an
aggregation, an outer or anti join, a join on an inequality, and a block that has a predicate over two leaves which is
no column equality. A fence is described as it stands and takes no decision. A plan may have several blocks, or none;
two identical blocks that DuckDB plans once are read as each other.

## The engine side

`dbq/duckdb/dbq_duck.cpp` is a loadable extension with two optimizer hooks (`scripts/build-duckdb-ext.sh`).

- **Before the optimizer** it describes the binder's plan (the leaves, the restrictions the query puts on every scan,
  the key equalities of every block) and, if an arrangement is asked for (`SET dbq_tree = '...'`), imposes it by two
  rewrites that change no row: an inner join becomes a cross product with its conditions in the filter above, and the
  cross products are re-ordered into the tree. DuckDB's own passes then make joins of them.
- **After the optimizer** it reads the tree DuckDB produced for every block and raises an error if an arrangement was
  imposed and the tree is another one. Nothing runs under an arrangement other than the one that was checked.

There are two ways to keep DuckDB from re-arranging an imposed tree. By default its join-order pass is disabled for
the statement, and the tree is planned without that pass's estimates. With `SET dbq_estimates = true` the extension
puts a projection above every join that feeds another join, so that the join-order pass stays on, finds two relations
at every join and estimates the tree; DuckDB's runtime join filters then reach fewer scans. The first way is the
faster one.

`engine.py` is the Python side: `lift` (description to plan text), `lower` (plan text to an arrangement and a thread
count), `run` (prepare under the arrangement, execute, time). `worker.py` answers the requests of the loop and of the
timing tool. `roundtrip.py`, `identity_plans.py`, `scan_rows.py`, `lift_compare.py` and `refusals.py` are audits.

## What a schedule decides here

The join tree of every block, the build side of every join in it, the worker threads. Not: the order of a scan's
restrictions (DuckDB orders them itself while it runs), the key list of a join (DuckDB joins on every equality that
connects the two inputs), the join algorithm (hash joins only), the build side of a join outside a block.

## Running

    python3 -m venv .local/envs/duck201 && .local/envs/duck201/bin/python -m pip install duckdb==2.0.1 numpy pyarrow
    scripts/build-duckdb-ext.sh
    .local/envs/duck201/bin/python proto/duck/engine.py view 1a          # what a writer of schedules reads
    .local/envs/duck201/bin/python proto/duck/refusals.py                # what is refused
    .local/envs/duck201/bin/python proto/duck/roundtrip.py run --workload job --out DIR

The extension is loaded into the DuckDB of the Python package and resolves DuckDB's symbols from it, so the package
version has to be exactly the version the extension was built against.
