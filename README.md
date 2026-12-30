# RIFF: a Reusable, Independent Framework for Formal verification of query plans in offline query optimization

RIFF lets an untrusted tuner, such as a search procedure or a language model, explore alternative execution plans for a
recurring query, and verifies every candidate plan against the reference plan of the engine's optimizer before the
candidate runs. Plans are represented in a common intermediate representation (IR, the MLIR dialect `dbq`) that records
the semantic properties of each operator separately from its optimization decisions. A tuner changes only the
decisions, through a short **schedule**; RIFF constructs the candidate plan, and a **verifier**, whose check is proven
sound in Lean, accepts the candidate only if it preserves the semantics of the reference plan. It reads no data and
does not depend on how the candidate was found. The engines' optimizers are not modified, and the reference plan
remains the fallback when no verified candidate is faster.

## The paper and this repository

This repository accompanies the paper *Decoupling Plan Search from Verification in Offline Query Optimization*.

| paper | what | where |
|---|---|---|
| Section 3 | the IR and the engine adapters | `dbq/` (the dialect, `dbq-opt`, `dbq-run`), `proto/ir2/plan.py` (plans as regions with named operators); adapters: `proto/pg/`, `proto/duck/` with `dbq/duckdb/`, `proto/df/` with `dbq/datafusion/`, LingoDB through `dbq/` and `proto/device/exec_worker.py` |
| Section 4 | the plan model, the six rules, the verification function `check` | `proofs/DbqCheck/Core.lean`; the translator from the IR into the plan model: `proto/lean_gate.py`; the entry point the tools call: `proto/judge.py` |
| Theorem 1 | soundness | `check_sound` in `proofs/DbqCheck/Soundness.lean` |
| Theorem 2 | completeness for the class of plan rearrangements | `compose_boundary` in `proofs/DbqCheck/Compose.lean` |
| Section 5 | the schedule language, candidate construction, join-key derivation | `proto/ir2/schedule.py`; `docs/SPEC.md`, sections 6 and 7 |
| Theorem 3 | derived join keys suffice | `rekey` in `proofs/DbqCheck/Schedule.lean`, `applySchedule_complete` in `proofs/DbqCheck/Complete.lean` |
| Section 6.1 | workloads, engines, settings | `docs/QUERIES.md`, `docs/ENGINES.md` |
| Section 6 | the tuning loop, timing, acceptance of a tuned plan | `proto/ir2/loop.py`, `proto/retime_set.py`, `proto/fallback_test.py` |
| Section 6.2 | equivalent plan rearrangements of the benchmark plans; plan mutants; plans of another tool through the verifier | `proto/rearr_bench.py` with `proto/birler_space.py` ([the 1,349 plan pairs and how to verify them again](reproduce/README.md#verifying-the-equivalent-plan-rearrangements-again)); `proto/mutants.py`; `proto/dbpb/verdict.py` |
| Section 6.2 | DBPlanBench plans that passed verification but failed at execution | [Results and proposal identifiers](reproduce/README.md#dbplanbench-execution-failures) |
| Section 6.3 | the hint-based oracle on PostgreSQL and the tuner against it | `proto/pg/hintsets.py`, `proto/oracle_63.py`, `proto/join_order_63.py` |
| Section 6.4 | reference and tuned plan of every query, per-query times | `recorded/` (`recorded/README.md`), `results/` (`results/README.md`) |
| Section 6.5 | rule ablation; latency of translation and verification | `proto/gate_audit.py`, `proofs/DbqCheck/Ablate.lean`; `proto/gate_latency.py` |
| all numbers | every `\N` macro of the paper and Figures 4, 5 and 6, recomputed from the run records | `reproduce/` (`reproduce/README.md`) |

The proofs build with `lake build` in `proofs/` (Lean 4, no `sorry`, no axioms beyond Lean's standard ones); RIFF runs
the verified function compiled to native code (`docs/RUN.md`, section 7).

## Documents

| document | content |
|---|---|
| `docs/DESIGN.md` | the design: semantics and schedule, the check, the engines, the loop |
| `docs/SPEC.md` | the IR and the schedule language, specified |
| `docs/RUN.md` | how to set up and run each engine, and how to build the proofs |
| `docs/ENGINES.md` | the engine settings of the evaluation |
| `docs/QUERIES.md` | the 288 queries of the six workloads, and the queries left out of single experiments |
| `results/README.md` | the main results, per engine and workload |
| `recorded/README.md` | the recorded plans |
| `reproduce/README.md` | recomputing every number and the figures of Section 6 from the records of our runs |

## What is here

| path | content |
|---|---|
| `proto/ir2/` | the schedule layer: the schedule language and `apply` (`schedule.py`), the plan reader (`plan.py`), what a tuner reads (`view.py`), the default policies (`policy.py`), the tuning loop (`loop.py`), prompts (`prompt.py`) |
| `proto/struct_verify.py`, `proto/optable.py` | functions over the printed plan (its columns, indexes and decision values) and the operator table; `struct_verify.verify` is an earlier implementation of the check, by which no candidate is judged |
| `proto/pg/` | PostgreSQL 19 under the schedule layer: no code in the engine, its own plan advice is the interface; a baseline of Bao's hint sets on the same engine |
| `proto/duck/`, `dbq/duckdb/` | DuckDB 2.0.1 under the schedule layer: a C++ extension with two optimizer hooks, and its Python side |
| `proto/df/`, `dbq/datafusion/` | DataFusion 47 under the schedule layer: a Rust program that links DataFusion as the library it is, and its Python side |
| `dbq/` | the `dbq` MLIR dialect above LingoDB's relational algebra: lift, lowering, the tools `dbq-opt` and `dbq-run` |
| `proto/device/exec_worker.py`, `proto/*.py` | the LingoDB worker, the timing tool (`retime_set.py`), the round trip, the baselines, the generators that attack the check (`mutants.py`, `moves.py`) |
| `proofs/` | Lean 4: the check is sound for a model of plans, applying a schedule is sound, and for candidates over the same tables and predicates (moves across a fence excepted) the check is exact: it refuses a candidate only when some database tells it apart from the optimizer's plan, and the proof builds that database (no `sorry`); on the classical reordering tables of cross products, inner, semi, anti and left outer joins the check accepts exactly the instances that hold without a condition (`proofs/DbqCheck/Classic.lean`) |
| `proto/lean_gate.py`, `proto/judge.py` | the verifier: the check compiled from the Lean definitions (`dbqcheck`) behind its own translator of a plan into the model, a few milliseconds a pair; every candidate of the tuning loop passes it (`loop.py --gate lean`, the default); `judge.py` is the one entry the generators of attack plans ask |
| `proto/fallback_test.py`, `proto/probe_native.py` | after tuning, the tuned plan against the engine's own plan by the loop's acceptance rule (three interleaved pairs, at least 3% faster, else the engine's own plan stays); whether the engine's own plan of a query finishes within a time limit |
| `proto/sql/`, `proto/truth/` | query texts; the exact cardinalities of the queries' relations, counted with DuckDB (`proto/truecard.py`) |
| `scripts/` | `pg_job.sh` (PostgreSQL, one command per step), the builds of LingoDB with the `dbq` dialect and of the DuckDB extension |

## Four engines, four amounts of setup

| engine | what a schedule decides there | what it takes to run | tested on |
|---|---|---|---|
| PostgreSQL 19 | join tree, the sides of every join, join algorithms, table accesses | nothing to build: PostgreSQL from conda-forge, Python | x86-64 Linux |
| DuckDB 2.0.1 | join tree, build sides, threads | one C++ file built against DuckDB's headers | x86-64 Linux |
| DataFusion 47.0.0 | join tree, build sides, threads | one Rust file built with `cargo` against the DataFusion crates | x86-64 Linux |
| LingoDB 0.0.5 (development commit `fab813e`, May 2026) | all of it: join tree, build side, join algorithm, key and restriction orders, place of filters, threads | LingoDB and the dialect built with LLVM/MLIR 20 | x86-64 Linux |

Nothing here has been run on another architecture or on macOS. Apart from the verifier, which is built from the Lean
sources (`proofs/`, below), the PostgreSQL path has no compiled part of ours, and conda-forge ships PostgreSQL 19 for
`linux-aarch64`, `osx-arm64` and `osx-64`, so it is the one expected to work there as it is. The DuckDB extension is built for the platform named in `DUCKDB_PLATFORM`; the DataFusion program
is plain Rust. LingoDB's own build decides where its path runs.

## Quick start: PostgreSQL on JOB, on any machine

```bash
(cd proofs && lake build)          # the verifier the loop runs every candidate through (Lean 4, elan); docs/RUN.md section 7
scripts/pg_job.sh setup            # Python, PostgreSQL 19, the IMDB data, the cluster: about 15 minutes, 14 GB
scripts/pg_job.sh audit            # 113 queries: lift, identity, random arrangements, every result against DuckDB
scripts/pg_job.sh loop random      # the tuning loop without a model: random schedules, checked, executed, timed
scripts/pg_job.sh hints            # baseline: per query the fastest of Bao's hint sets, found by executing them
scripts/pg_job.sh session random   # the loop's plans (and the hint sets) beside PostgreSQL's own, five interleaved rounds
scripts/pg_job.sh stop
```

`loop haiku` runs the same loop with a language model writing the schedules; it calls the `claude` command and costs
about 1.5 USD for the 113 queries. `QUERIES="1a 6a 17a" scripts/pg_job.sh audit` limits a step to some queries.
Results are written under `proto/runs/` (`summary.md` in every run directory).

## How results are kept honest

Every plan that is executed, in every experiment, is compared with DuckDB's result for the query, as a multiset and in
order where the query orders its result (rows that are equal on every key of the ORDER BY may come in any order). The check is what is meant to make a plan safe before it runs; the comparison
is the test of the check itself.

## License

The code and documents of this repository are under the Apache License 2.0 (`LICENSE`). Parts that come from elsewhere
keep their own terms: the query texts under `proto/sql/` those of their sources (the JOB-Complex queries CC BY 4.0, see
`proto/sql/job_complex/SOURCE.md`), and LingoDB, to which the patches in `scripts/patches/` apply, its MIT licence;
LingoDB itself is not copied here.

## Built on

- [LingoDB](https://github.com/lingo-db/lingo-db) 0.0.5 at the development commit
  [`fab813e`](https://github.com/lingo-db/lingo-db/commit/fab813e87b9461ca041cf2943d6b03e1f4d1d386) (May 2026), fetched by
  `scripts/get-lingodb.sh` and built with the patches in `scripts/patches/`. The `dbq` dialect sits above its relational
  algebra dialect. M. Jungmair, A. Kohn, J. Giceva: Designing an Open Framework for Query Optimization and Compilation.
  PVLDB 15(11), 2022.
- [DuckDB](https://github.com/duckdb/duckdb) 2.0.1, through an extension built against its headers.
- [PostgreSQL](https://www.postgresql.org/) 19.0 from conda-forge, through its contrib module
  [`pg_plan_advice`](https://www.postgresql.org/docs/19/pgplanadvice.html); no code in the engine.
- [Apache DataFusion](https://github.com/apache/datafusion) 47.0.0, linked as a library by `dbq/datafusion`.

## Notes

- LingoDB is not copied here. `scripts/get-lingodb.sh` fetches it at the commit this work is built against (one
  commit, 27 MB); `scripts/patches/` has the patches the build applies to its own copy. The checkout is needed on every
  path, also for PostgreSQL, DuckDB and DataFusion: the query texts and schemas of JOB, TPC-H and TPC-DS are LingoDB's
  (`lingo-db/resources/sql/`).
- The query sets under `proto/sql/` come from their public sources and carry those sources' terms.
- A loop with a model executes each query a few dozen times and calls a paid model. The audit and the random loop
  call nothing.
- Comments in the code name run directories of the original experiments (`proto/runs/...`). Those are not part of
  this repository.
