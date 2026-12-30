# Specification of the RIFF IR and of the schedule language

This document says what a plan in the RIFF IR (the MLIR dialect `dbq`) is, which of its parts are fixed and which are decisions, and what a
schedule may say. `docs/DESIGN.md` gives the reasons; this file gives the rules. Where the two could differ, the code
named in each section decides, and the section says which file that is.

Contents: 1 plans, 2 columns and expressions, 3 operators, 4 the three kinds of field, 5 classes, regions and names,
6 the schedule language, 7 applying a schedule, 8 valid candidates, 9 engines, 10 an example.

Notation. `%7` is a value (the output of an operator), `@s::@c` a column, `[...]` a list, `{...}` a dictionary of
attributes or a block of expressions. In grammars, `{ x }` is zero or more `x`, `[ x ]` is an optional `x`, and words
in quotes stand for themselves.

## 1 Plans

A plan is one module in the textual format of MLIR:

    module {
      dbq.table @cast_info {columns = {movie_id = INTEGER, person_id = INTEGER}}
      ...
      func.func @main() {
        %0 = dbq.scan ...
        ...
        %13 = dbq.aggregate %12 ...
        dbq.result %13 ...
        return
      }
    }

* **Tables.** One `dbq.table @name {columns = {col = type, ...}}` line for every table the plan reads. It may also
  carry `primary_key = [...]`, `indexes = {name = [key columns in the index's order]}` and `sort_by = [...]`. These are
  catalog facts. A join that probes an index (Section 3) is checked against `indexes`.
* **Operators.** Inside `@main`, one operator per value: `%n = dbq.KIND operands fields`. An operator names its
  inputs by their values. The values are numbered in the order of the text and have no meaning of their own: two
  plans of one query generally use different numbers for the same operator (Section 5 gives the names that do not
  change).
* **Result.** Exactly one `dbq.result`. It names the output columns and their order.
* Every value is read exactly once, except the outputs of `dbq.tmp`, each of which is read once. A plan is therefore
  a tree, or a directed acyclic graph where a `dbq.tmp` is shared.

The dialect is defined in `dbq/include/dbq/IR/DBQOps.td`; parsing, printing and the operators' own verifiers are in
`dbq/lib/IR/DBQOps.cpp`. On LingoDB a plan is a module that these tools parse, and it is lowered to LingoDB's own
dialect and executed. For DuckDB, PostgreSQL and DataFusion, the adapter of each engine describes the engine's plan in
the same textual format, and carries the decisions of an accepted candidate back to the engine through the engine's
own planning interface (Section 9).

## 2 Columns and expressions

A column is `@scope::@name`. Where an operator introduces a column, the column is written with its attributes,
`@scope::@name({type = T})`; everywhere else it is a reference `@scope::@name`. A scan's scope is the alias the table
has in the query, so the columns of `cast_info AS ci` are `@ci::@movie_id`, `@ci::@person_id`. Two scans of one table
have different scopes. A column has one definition in a plan.

Predicates, computed columns and aggregate functions stand in a block after the operator's head:

    %2 = dbq.filter %0 (%arg0: !tuples.tuple){
      %15 = db.constant("%green%") : !db.string
      %16 = tuples.getcol %arg0 @part::@p_name : !db.string
      %17 = db.runtime_call "Like"(%16, %15) : (!db.string, !db.string) -> i1
      tuples.return %17 : i1
    }

The language inside a block belongs to the engine the plan comes from: LingoDB's scalar operations (`db.*`,
`tuples.*`, `relalg.aggrfn`), or one line per expression in the engine's own rendering for the other engines
(`duck.projection EXPR : TYPE`, `duck.aggregate ...`, `duck.filter ...`, `duck.sort ...`). The IR does not interpret a
block. A block is part of the operator's identity as text: two operators with different blocks are different
operators. The one question asked about a block is whether an expression in it can fail on some row (a division, a
cast of a string to a number); an operator with such a block does not move (Section 5).

## 3 Operators

Sixteen kinds. For each: the form of its line, then its fields by kind (Section 4 defines the kinds). `...` in a form
stands for the optional `attributes {...}` dictionary at the end of the line.

| operator | form | semantic | decision | 
|---|---|---|---|
| `table` | `dbq.table @name {columns = {...}, ...}` | name, columns, keys and indexes | none in this artifact |
| `scan` | `%r = dbq.scan {table_identifier = "T", pushdown = [...], ...} strategy = S columns: {col => @a::@col({type = T}), ...}` | the table, the columns read and their scope, the set of restrictions in `pushdown` | `strategy`; the order of `pushdown`; `access`, `access_index` (PostgreSQL); `virtual` |
| `filter` | `%r = dbq.filter %x (block)` | the predicate | where it stands |
| `map` | `%r = dbq.map %x computes : [defs] (block)` | the computed columns and their expressions | where it stands |
| `join` | `%r = dbq.join KIND %l, %r on [keys of l] = [keys of r] (block) mapping: {...} strategy = S build = B ...` | `KIND`; the key pairs with their `nulls_equal` flags; the block (a residual predicate); `mapping` | the two inputs of an inner join; `strategy`, `build`; `index`, `table`; `method` (PostgreSQL); the order of the key pairs |
| `crossproduct` | `%r = dbq.crossproduct %l, %r` | nothing but its kind | its two inputs |
| `groupjoin` | `%r = dbq.groupjoin %l, %r behavior = B [keys] = [keys] (block) mapped : [defs] (block) computes : [defs] (block)` | everything on the line | the order of the key pairs |
| `aggregate` | `%r = dbq.aggregate %x [group-by columns] computes : [defs] (block) strategy = S` | group-by columns, aggregate functions | `strategy` |
| `sort` | `%r = dbq.sort %x [(column, asc or desc), ...]` | the sort keys and directions | none |
| `topk` | `%r = dbq.topk N %x [(column, asc or desc), ...] strategy = S` | `N`, the sort keys and directions | `strategy` |
| `limit` | `%r = dbq.limit N %x` | `N` | none |
| `rename` | `%r = dbq.rename %x renamed : [@new::@c({type = T})=[@old::@c], ...]` | the renaming | none |
| `project` | `%r = dbq.project distinct or all [columns] %x` | the columns, `distinct` or `all` | none |
| `tmp` | `%r:2 = dbq.tmp %x [columns] -> types` | the columns; one output per consumer | none |
| `fence` | `%r = dbq.fence %a, %b, ... (block)` | its inputs in order and its block | `method`, `build` when it is a single outer, semi or anti join (PostgreSQL) |
| `result` | `dbq.result %x [columns] => ["name", ...] ...` | the output columns, their names and order | `workers` |

Notes on single operators.

* **`scan`.** `pushdown` lists the restrictions the scan applies itself, as SQL text. The scan evaluates them in list
  order: the first on every row, each later one on the rows that are left. The set of entries is semantic, their order
  is a decision. If one of the restrictions can fail, the order is semantic as well. On LingoDB the line ends with
  `datasource: "..."`, an opaque string that is copied unchanged.
* **`join`.** `KIND` is one of `inner`, `semi`, `anti`, `outer` (left outer), `full`, `single`, `mark`, `collection`.
  `build = left` means that the left input is materialized, as a hash table for `strategy = hash`, and the rows of the
  right input probe it; `build = right` is the opposite. `left` and `right` are the first and the second input.
  `nulls_equal = [f, ...]` has one flag per key pair: 1 if NULL is to equal NULL on that pair, 0 for SQL's `=`.
  `strategy = index_nl` needs `index = "T.name"` and `table = "T"`: the left input is a scan of `T`, which is not
  scanned; for every row of the right input the index is probed. `strategy = nested_loop` is for joins without key
  pairs. `mapping` renames the columns of the null-supplying side above an outer, single or full join.
* **`fence`.** An operator that the plan does not take apart. On LingoDB it holds one operator of LingoDB's own
  dialect (a set operation, a window function, a mark join). On the other engines the adapter keeps in fences the
  parts of a plan that lie outside its blocks of inner joins, as the engine describes them, and the line lists the
  columns the fence defines (`dbq.fence %a, %b computes : [defs] (block)`).
* **`tmp`.** A shared intermediate result. Its outputs are distinguished by the `rename` above them.
* **`topk`.** `strategy` is `heap` or `sort_limit`; LingoDB executes `heap` only.

## 4 The three kinds of field

Every field of an operator is of exactly one kind. The table below is complete; a field that it does not list is
semantic. It is the table that the translator of the verifier applies (`proto/lean_gate.py`: `KEYWORDS`, `DROP`,
`ESTIMATES`).

**Semantic properties.** What the operator computes: its kind; a join's kind; a scan's table, columns and set of
restrictions; key pairs and their `nulls_equal` flags; blocks; group-by columns; sort keys; `N` of a top-k or limit;
the output columns of the result; and, for an operator that does not move, its inputs. A candidate plan must have the
semantic properties of the reference plan (Section 8).

**Optimization decisions.** How the plan computes it. Each has a closed set of values.

| decision | where it is written | values | engines |
|---|---|---|---|
| join tree | the inputs of the inner joins and cross products of a region | any tree over the region's leaves in which the two sides of every join share a key equality or a residual predicate; cross products only as many as the reference plan's region has | all |
| operator placement | the input of a filter, a map, or a semi, anti, mark, single or outer join | any place in its region above the columns it reads | LingoDB |
| build side | `build` of a join | `left`, `right` | all |
| join algorithm | `strategy` of a join | `hash`, `index_nl`, `nested_loop` | LingoDB |
| | `method` of a join | `hash`, `merge`, `merge_materialize`, `nested_loop`, `nested_loop_materialize`, `nested_loop_memoize` | PostgreSQL |
| index of an index join | `index`, `table` of a join; `virtual` on the probed scan | an index that the table declares on exactly the join's key columns | LingoDB |
| access path | `strategy` of a scan | `full` | LingoDB, DuckDB, DataFusion |
| | `access`, `access_index` of a scan | `seq`, `index`, `index_only`, `bitmap`; the name of an index of the table | PostgreSQL |
| order of a scan's restrictions | the order of `pushdown` | any order, unless a restriction can fail | LingoDB |
| order of a composite key | the order of the key pairs of a join or groupjoin | any order | LingoDB |
| aggregation algorithm | `strategy` of an aggregate | `hash` | LingoDB |
| top-k algorithm | `strategy` of a top-k | `heap` | LingoDB |
| degree of parallelism | `workers` of the result | an integer, at least 2 on LingoDB | LingoDB, DuckDB, DataFusion |

The definition of the dialect also has decisions for an executor on a GPU (`device`, `gpu_exec`, `agg_strategy`,
`block_threads`, `sm_blocks`, `probe_filter`, `residency`, `string_predicates` of a table, and the join strategies
`domain_position` and `csr`). That executor is not part of this artifact, and no plan here carries them.

**Estimates and annotations.** Read by no engine and by no check; a tuner may read them. `rows` (the optimizer's
estimate of the operator's output), `total_rows` (the size of a table), `selectivity`, `evaluationCost`,
`rows_actual` (measured rows, where a plan was executed with counting), and what PostgreSQL chose by itself for the
reference plan: `pg_method`, `pg_build`, `pg_access`, `pg_index`, `pg_indexes`. Operators that a schedule creates
carry no estimates.

## 5 Classes, regions and names

**Classes.** Each operator kind has a class, which says what may move (`proto/optable.py`, one row per kind).

| class | kinds | what it means |
|---|---|---|
| leaf | `scan` | no input |
| unary | `filter`, `map` | may stand anywhere in its region above the columns it reads |
| join | `join inner`, `crossproduct` | its two inputs may be re-arranged within the region |
| preserved-side join | `join semi`, `anti`, `mark`, `single`, `outer` | moves like a unary operator along its left input, the preserved side; its right input, the tested side, is fixed |
| fence | everything else: `aggregate`, `groupjoin`, `sort`, `topk`, `limit`, `tmp`, `project`, `rename`, `join full`, `join collection`, `fence`, `result`, and any kind without a row | nothing below it moves above it and nothing above it moves below it |

Two cases narrow this. A unary operator, an inner join with a block, or a preserved-side join whose block can fail on
some row is treated as a fence. The verifier's translator refuses `mark` and `collection` joins.

The table also fixes which columns an operator hands to its consumer: a scan, a map and a join hand up their inputs'
columns and their own; a semi, anti or mark join hands up the left input only; an aggregate its group-by columns and
its aggregates; a project and a tmp the listed columns; a rename the new names and not the old ones.

**Regions.** A region is a maximal set of unary operators, joins and preserved-side joins that are connected through
their movable inputs, together with its leaves. A leaf of a region is a scan or a fence seen from above. Below every
input of a fence, and below the tested side of a preserved-side join, another region starts. A schedule re-arranges
one region at a time, and nothing moves from one region to another.

Within a region, the key pairs of its inner joins are key equalities. Equalities chain: `a.k = b.k` and `b.k = c.k`
put `a.k`, `b.k` and `c.k` in one equivalence class, and any two of them may be the key of a join.

**Names.** A schedule names operators, and a name does not depend on how the plan is arranged
(`proto/ir2/plan.py`):

| operator | name | example |
|---|---|---|
| scan | the scope of its columns, which is its alias in the query | `ci`, `lineitem` |
| filter, map | `f` or `m` and the rank of its signature among the operators of its kind | `f1`, `m1` |
| preserved-side join | its kind and the rank of its signature | `semi1`, `anti2`, `outer1`, `single1` |
| fence | a stem for its kind and the rank of its signature: `agg`, `gj`, `sort`, `topk`, `limit`, `proj`, `ren`, `full`, `tmp`, `result`, `op` for an unknown kind | `agg1`, `tmp1#0`, `tmp1#1` |
| inner join | none: an inner join is identified by the set of leaves below it | `(ci n)` |

`python proto/ir2/schedule.py show PLAN.mlir` prints the names of a plan and the schedule it has.

## 6 The schedule language

A schedule is text, one statement per line; a `;` outside a quoted string also ends a statement, so several statements can share a line. A statement that is not written keeps what the plan has. Blank lines are
ignored. A `#` that starts a line or follows a space, and is itself followed by a space, starts a comment that runs
to the end of the line. The parser and the semantics
are `proto/ir2/schedule.py` (`parse_tree`, `apply`).

    schedule   = { statement newline }
    statement  = "workers" INTEGER
               | "order" NAME "[" INTEGER { INTEGER } "]"
               | "keys"  NAME "[" INTEGER { INTEGER } "]"
               | "set" NAME KEY "=" VALUE
               | "set" "(" NAME { NAME } ")" KEY "=" VALUE
               | "tree" chain
    chain      = node { "|" node [ decisions ] }
    node       = NAME
               | NAME"(" operand ")"
               | "(" node ")"
               | "(" node "|" node [ decisions ] { "|" node [ decisions ] } ")"
               | "(" node node [ decisions ] { "|" node [ decisions ] } ")"
               | "(" join decisions { "|" node [ decisions ] } ")"
    operand    = chain | join decisions { "|" node [ decisions ] }
    decisions  = ":" KEY "=" VALUE { KEY "=" VALUE }
    KEY        = a decision: in a tree "build" | "strategy" | "index" | "table" | "method" | "on";
                 in a "set" statement the decisions of the operator addressed (see below)
    VALUE      = a word | a string in double quotes | "[" a.x "=" b.y { "," a.x "=" b.y } "]"   (the list: "on" only)

`join` in the last two rules is a `node` that is itself a join in parentheses. In `NAME"(" ... ")"` the parenthesis
follows the name without a space. A name consists of letters, digits, `_`, `$`, `#`, `~` and `.`.

**`tree`.** The arrangement of one region: an expression that names every leaf of that region exactly once.

    name                 a leaf
    f1(X)                the operator `f1` applied to X: a filter, a map, or a preserved-side join with X on its
                         preserved side
    (X Y)                an inner join of X and Y
    (X Y : build=right)  the same join with decisions; decisions stand after a join, inside its parentheses
    X | Y | Z            the same as ((X Y) Z); `| Z : build=right` decides the join that Z closes
    (X | Y | Z), f1(X | Y)    a chain inside parentheses, or as the input of an operator

A join without decisions is a hash join that builds on its left input. Join keys are not written: a join `(X Y)` is
keyed on the key equalities of the region that have a column on each side, with the equivalence classes of Section 5.
A residual predicate of the reference plan lands on the lowest join below which its columns exist.
`on=[a.x=b.y, ...]` may give the key pairs and their order explicitly; the first column of each pair must come from
the left input. An index join is written `(t X : strategy=index_nl index="title.pk" table="title")`, with the scan
first and no `build`. A filter, a map or a preserved-side join that the tree leaves out is placed at the lowest place
where the columns it reads exist.

**`set`.** One decision of one operator. `set NAME KEY = VALUE` addresses a named operator: `build` of a
preserved-side join (`left` is its input in the tree, `right` the side it tests against), `strategy` of an aggregate
or a top-k, `access` and `access_index` of a scan on PostgreSQL, `method` and `build` of a fence that is a single
outer, semi or anti join on PostgreSQL. `set (a b c) KEY = VALUE` addresses the inner join that joins exactly the
leaves `a`, `b` and `c` in the arrangement, which is the plan's own or the one a `tree` line of the same schedule
gives; its keys are `build`, `strategy`, `index`, `table` and `method`.

**`order`.** `order lineitem [3 1 2]`: the order in which the scan evaluates its restrictions. The numbers are
positions in the alphabetical list of the scan's restrictions, and all of them must appear.

**`keys`.** `keys gj1 [2 1]`: the order in which a named operator with two or more key pairs compares them, as
positions in the alphabetical list of its pairs. For an inner join the order is that of `on=[...]` in the tree.

**`workers`.** `workers 6`: the number of worker threads of the plan.

**What a schedule cannot say.** A column, a predicate, a key equality that the region does not have, the kind of an
operator, an operator that the plan does not have, a move across a fence.

## 7 Applying a schedule

`apply(reference, schedule)` returns a plan or refuses the schedule with a message in the names of the query.

1. The reference plan is read into regions and names (Section 5).
2. Each statement is resolved against it. `tree` selects the region that has exactly the named leaves.
3. For a `tree`, the new arrangement is built from the operators of the region: the leaves and the named operators
   are the reference plan's own, with their blocks unchanged; operators the tree leaves out are placed; every inner
   join is written anew with the key pairs derived for its two sides and with the decisions given, or the defaults.
4. `set (leaves)` statements are resolved after the trees, against the arrangement the schedule gives.
5. Everything outside the regions that a `tree` names, and every decision no statement names, is copied from the
   reference plan.

A schedule is refused if

* a statement is not one of the five, or a name is not a name of the plan;
* a `tree` does not name exactly the leaves of one region, names a leaf or an operator twice, or the schedule has two
  trees for one region;
* an operator would stand below a column it reads, or reads a column that nothing in its region produces;
* the two sides of a join share neither a key equality nor a residual predicate and the region of the reference
  plan has no cross product left for them, or two residual predicates would fall on one join;
* a region has key equalities with and without NULL = NULL on the same columns (its joins are not re-arranged);
* `order` or `keys` is not a permutation of the right length, or the operator has fewer than two key pairs;
* a `set` names a decision that the operator does not have, or `build` is neither `left` nor `right`.

Applying a schedule is not what makes a candidate valid. The plan it returns is checked like any other plan.

## 8 Valid candidates

A candidate plan is valid for a reference plan if the check accepts the pair. The check reads the two plans and
nothing else; it does not know whether a schedule produced the candidate. Its rules are listed in `docs/DESIGN.md`
("The check") and proven for a model of plans in `proofs/` (`proofs/README.md` maps each rule to its definition).
In the terms of this document:

1. **Operator signatures.** The multiset of operator signatures of a region is that of the reference plan. A
   signature is the operator's line with its blocks, without decisions and estimates, and with values renumbered. An
   inner join has no signature of its own: its key pairs count in rule 2, and a block that is not empty counts as a
   predicate.
2. **Column equivalence classes.** The key equalities of the inner joins of a region generate the same equivalence
   classes of columns, separately for key pairs with and without the NULL-equality flag.
3. **Child regions.** Rules 1 and 2 hold again below every fenced input, against the same input of the reference
   plan.
4. **Result consumption.** Every value is read, and read once.
5. **Column references.** Every column an operator reads is produced below it, and each join key by the input of its
   side.
6. **Unique definitions.** Within a region, a column has one definition.

Rules 1 to 3 say that the candidate has the semantic properties of the reference plan; rules 4 to 6 say that a plan
is well formed, and both plans must be.

Two rules of the host engine, numbered 8 and 9 in the code, are checked beside these on LingoDB: at least two worker
threads, and an index join probes an index that the table declares on exactly its key columns.

A plan that the translator cannot express in the model (an unknown operator, a `mark` or `collection` join, a value
read twice) is rejected.

## 9 Engines

The IR and the schedule language are the same for every engine, and so are the check and the code that applies a
schedule. An engine's adapter decides how a plan is obtained, how a candidate reaches the engine, and which
statements the engine takes. Because the adapters of DuckDB, DataFusion and PostgreSQL pass on optimization
decisions and no expression, a candidate cannot change what these engines compute.

| | LingoDB | DuckDB | DataFusion | PostgreSQL |
|---|---|---|---|---|
| operators a plan shows individually | all of Section 3 | scans and inner joins; the rest of the plan in `fence` and `aggregate` blocks | the same | the same; a single outer, semi or anti join in a fence keeps `method` and `build` |
| blocks | LingoDB's scalar operations | expressions as the engine describes them | the same | the same |
| how a candidate reaches the engine | the IR is lowered to LingoDB's dialect and executed | the adapter guides the engine's optimizer to the candidate's join tree and build sides, and confirms that the plan the engine runs has kept them | the same | the same, through the planner's own plan advice |
| `tree` | yes, with operator placement, `strategy`, index joins, `on=` | join tree and `build` | join tree and `build` | join tree and `build` |
| `set` | `build`, `strategy` | `build` of an inner join | `build` of an inner join | `build`, `method`, `access`, `access_index` |
| `order`, `keys` | yes | no | no | no |
| `workers` | yes | yes | yes | no |

Each engine's reference of the language, as a writer of schedules is given it, is `proto/ir2/schedule_ref.md`
(LingoDB), `proto/duck/schedule_ref.md`, `proto/df/schedule_ref.md` and `proto/pg/schedule_ref.md`.

## 10 An example

`examples/job17d/` holds Query 17d of the Join Order Benchmark on DuckDB: `optimizer.mlir` is the reference plan,
`schedule.txt` a schedule, `tuned.mlir` the plan the schedule gives.

    $ python proto/ir2/schedule.py show examples/job17d/optimizer.mlir
    ci: scan of cast_info
    cn: scan of company_name
    k: scan of keyword; restrictions 1: "keyword = 'character-name-in-title'"
    mc: scan of movie_companies
    mk: scan of movie_keyword
    n: scan of name; restrictions 1: "name LIKE '%Bert%'"
    t: scan of title
    agg1: %13 = dbq.aggregate %12 ...            (line shortened here)
    result1: dbq.result %13 ...                  (line shortened here)

    workers 8
    tree ((((((k mk) mc) cn) ci) n) t)

The plan has one region with seven leaves, below the fence `agg1`. Two of its operators in the reference plan:

    %5 = dbq.scan {pushdown = ["name LIKE '%Bert%'"], rows = 833498.0 : f64, table_identifier = "name",
                   total_rows = 4167491.0 : f64} strategy = full
                   columns: {id => @n::@id({type = INTEGER}), name => @n::@name({type = VARCHAR})}
    %11 = dbq.join inner %10, %5 on [@ci::@person_id] = [@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    } strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 270.0 : f64}

Semantic: the table `name`, its columns under the scope `n`, the restriction; the join's kind `inner`, its key pair
with flag 0, its empty block. Decisions: `strategy = full`; the inputs `%10, %5`, `strategy = hash`, `build = left`.
Estimates: `rows`, `total_rows`.

The schedule

    workers 8
    tree (((((k mk) mc) cn : build=right) (n ci)) t)

joins `n` with `ci` first and builds the join with `cn` on `cn`. In the plan it gives, the join above is

    %14 = dbq.join inner %5, %0 on [@n::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    } strategy = hash build = left attributes {nulls_equal = [0 : i8]}

with the same key equality, other inputs, and no estimate. The same plan results from the chain form
`tree k | mk | mc | cn : build=right | (n | ci) | t`, and from the tree without `: build=right` followed by
`set (cn k mc mk) build = right`. `schedule.txt` writes the tree with every key pair spelled out by `on=[...]`,
which is how a schedule is recorded.

    $ python proto/ir2/schedule.py apply examples/job17d/optimizer.mlir examples/job17d/schedule.txt

prints `tuned.mlir`. `apply` passes its result to the verifier, so the proofs must be built first (`docs/RUN.md`);
`show` needs nothing but Python.
