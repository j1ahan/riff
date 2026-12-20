# Design

## The problem

A tuner that works from executions ends up holding a plan: the one that ran fastest. The places where it can hand that
plan to an engine each give up one thing. Through the optimizer's inputs (cardinalities, cost knobs, hints, a forced
plan) a tuner cannot change a result, because every plan the optimizer enumerates is a plan of the query; it reaches
only what the optimizer searches. On the engine's plan as text a tuner reaches everything, the semantics included,
and the usual safeguard is that the output still matches on one database.

RIFF draws a line through the plan instead. A tuner changes how a query is computed, never what.

## A plan is its semantics plus a schedule

| half | what belongs to it |
|---|---|
| semantics (fixed) | scans and the sets of their restrictions; filters and computed columns; joins with their kinds and key equalities; aggregations, sorts, limits |
| schedule (what a tuner writes) | the join tree of every cluster of inner joins; the build side and the algorithm of every join; the order of a composite key; the order in which a scan evaluates its restrictions; the place of a filter, a computed column or a semi join along the joins it commutes with; the worker threads |

Nobody writes the two halves apart. The optimizer produces a finished plan, the plan is *lifted* into RIFF's IR, where
every decision is an attribute with a closed set of values or the place of an operator among those it commutes with,
and the optimizer's choices are the default schedule. Lowering a lifted plan gives the engine's plan back.

## The schedule language

Five kinds of line. A line that is not written keeps what the plan has.

    workers 6                              worker threads
    order lineitem [3 1 2]                 evaluation order of a scan's restrictions
    keys gj1 [2 1]                         order of a composite key
    set semi1 build = right                a decision of a named operator
    set (a b c) build = right              ... of the inner join over the leaves a, b, c
    tree ((a f1(b)) (c d) : build=right)   the arrangement of one region
    tree a | f1(b) | (c d) : build=right   the same as a chain: `|` joins all that precedes with the next item

**Names.** An operator is named by what it is, not by where it stands: a scan by the alias of the query, a unary
operator or a fence by its kind and the rank of its signature among those of its kind (`f1`, `semi1`, `agg1`), an
inner join by the set of leaves below it. A schedule written against one plan of a query therefore applies to another
plan of the same query, or is refused because a name does not exist there.

**Regions and fences.** A fence (an aggregation, a sort, a limit, a rename, a shared intermediate, a full outer join,
and any operator the operator table does not list) cuts the plan: nothing moves across it, and from above it is a
leaf. So does the tested side of a semi, anti, mark, single or outer join. A region is what lies between fences.
Inside a region a `tree` line may re-arrange everything.

**What cannot be said.** A column, a predicate, a key equality, the kind of an operator, a move across a fence. Join
keys are not written: a join is keyed on the equalities of its region that have a column on each side, with equality
classes closed transitively. A tree that misses or repeats a leaf, places an operator below a column it reads, or joins
two sides with no key equality between them is refused, with the reason in the query's own names.

`proto/ir2/schedule.py` reads a schedule off a plan (`schedule_of`) and applies one (`apply`). `proto/optable.py` is
the one table of operators (class, the columns an operator hands up, how it is named) that the schedule layer and both
implementations of the check read. An operator without a row is a fence, which is the safe default.

## The check

The schedule language is not the guarantee: `apply` is code, and plans also arrive as whole modules. The guarantee is
a check of the new plan against the optimizer's plan, on structure alone and before compilation. It does not know
where the new plan came from. Two things may differ: the decisions, and the place of the movable operators (filters,
maps, cross products and inner joins commute with each other, and with a semi, anti, mark, single or outer join along
that join's preserved side). Everything else is fixed by six rules. The first three compare what the two plans
compute; the last three require each plan to be well formed.

1. **Operator signatures.** The multiset of operator signatures (kind and semantic attributes; decisions and
   estimates removed; an inner join without its key list) is that of the start plan.
2. **Column equivalence classes.** The key equalities of the inner joins generate the same equivalence classes of
   columns. Keys on which NULL equals NULL form classes of their own, so the NULL-equality flag of a join key is
   unchanged.
3. **Child regions.** Rules 1 and 2 hold again below every fenced operand, against the same operand of the start
   plan.
4. **Result consumption.** Every result is used, and used once.
5. **Column references.** Every column an operator reads is produced below it, and each join key by the operand of
   its side.
6. **Unique definitions.** Within a region, a column has one definition.

Two further rules, numbered 8 and 9 in the code, restrict decision values the host engine cannot be trusted with (LingoDB: at least two worker
threads; a new index nested-loop join must probe an index the catalog declares, on exactly its key columns).

The verifier executes the proven function itself. For a model of plans the rules are proven in Lean (`proofs/`): a
plan that passes denotes the start plan's bag on every database, applying a schedule is sound, and a schedule is
refused only when an operator would read a column where it does not exist. The check is compiled to a program
(`dbqcheck`), and a translator (`proto/lean_gate.py`) writes each pair of printed plans as terms of the model. The
translator is not proven; it is tested by generators that build plans to be wrong (`proto/mutants.py`,
`proto/adversaries.py`) and plans to be right in another arrangement (`proto/moves.py`). Two earlier implementations
of the rules, a pass over the IR (`dbq/lib/Transforms/VerifyEdit.cpp`) and a checker over the printed plan
(`proto/struct_verify.py`), remain in the code; no candidate is judged by them.

**What is trusted:** the optimizer's plan, the lift and the lowering, the engine's implementation of every decision
value, the translator into the model and the compilation of the proven check. **Not trusted:** whatever writes a schedule, and the code that applies it.

## Engines

| engine | how a plan is read | how an arrangement is imposed | what a schedule decides |
|---|---|---|---|
| LingoDB | the optimizer's MLIR module, lifted into the `dbq` dialect | the lowered module is compiled and run | every decision above |
| DuckDB 2.0.1 | an extension hook before the optimizer describes the plan as blocks of inner joins between fences | the block is rewritten into the tree asked for before the optimizer; a hook after it refuses the query if the tree was not kept | join tree, build sides, threads |
| PostgreSQL 19 | `EXPLAIN (FORMAT JSON, VERBOSE)` | its own plan advice (`JOIN_ORDER`), which reports whether it was followed | join tree, the sides of every join |
| DataFusion 47 | a program that links DataFusion reads its optimized logical plan as blocks of inner joins between fences, and the sides from its physical plan | the joins of a block are rebuilt in the logical plan in the tree asked for; DataFusion plans physically, with its rule that chooses sides kept from the rebuilt joins | join tree, build sides, threads |

On DuckDB, PostgreSQL and DataFusion only the arrangement crosses the interface. The engine side writes no predicate, so a plan
text cannot change what the engine computes. On PostgreSQL a schedule reaches what the planner searches itself and
nothing beyond.

## The loop

`proto/ir2/loop.py` tunes one query at a time. It starts from the optimizer's plan and spends a first round on two
default policies that need no model (the order of a scan's restrictions by the rank rule, the build side of a hash
join to the smaller input). Each further round asks a writer of schedules for four candidates. A candidate is applied
to the current plan, checked, executed with a time limit, and its result is compared with a reference engine's; the
fastest correct candidate is timed against the current plan in interleaved pairs and replaces it if it takes at most
97% of its time. The writer is a language model that sees a view of the plan (names, predicates, key equalities, the
current arrangement with estimated or measured rows) and no IR text, or a random generator.
