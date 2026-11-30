The IR is LingoDB's `relalg` dialect after query optimization. Operators form a tree of
`!tuples.tuplestream` values; column references look like `@scope::@name`. The following
attributes and structural choices are *physical decisions* that the lowering honors:

1. **Hash-join build side (inner joins).** For `relalg.join %left, %right ... {leftHash = [...], rightHash = [...], useHashJoin}`
   the lowering materializes the **left** operand into a hash table (build side, `subop.insert`)
   and streams the **right** operand through it (probe side, `subop.lookup`). Build the *smaller*
   input. To swap sides: swap the two operands AND swap the `leftHash` / `rightHash` array
   attributes (keep `nullsEqual` aligned). Measured on TPC-H Q3 at SF1: building the 150k-row
   customer side instead of the 1.5M-row orders side is 1.4x faster.
2. **Join order.** Nested `relalg.join` operators can be re-associated or re-ordered as long as every
   join predicate only references columns available from its two inputs. Joins with highly
   selective inputs should come first. Column references are global (`@scope::@col`), so moving a
   join does not require renaming.
3. **Join algorithm.** `useHashJoin` selects a hash join (requires `leftHash`/`rightHash` equi-key
   lists). Removing `useHashJoin`, `leftHash`, `rightHash` gives a nested-loop join (only sensible for
   tiny inputs). `useIndexNestedLoop` with `index = "<name>"` and `table = "<base table>"` probes a
   primary-key hash index of a base table and is already chosen by the optimizer where legal; do
   not introduce it unless the baseline already shows the attribute on some join of the same table.
4. **Semi/anti/outer/mark joins.** `reverseSides` on `relalg.semijoin`, `relalg.antisemijoin`,
   `relalg.outerjoin`, `relalg.markjoin` flips which input is materialized. Without it the right
   input is materialized.
5. **Selection placement and predicate order.** `relalg.selection` may be pushed below joins when the
   predicate only touches that input's columns, or split into several selections. Inside one
   selection, evaluate cheap and selective comparisons first. `selectivity` / `evaluationCost`
   float attributes are hints read by the lowering for ordering.
6. **Top-k.** `relalg.sort` followed by `relalg.limit` can be replaced by a single `relalg.topk`
   (heap based) and vice versa.
7. **Aggregation.** `relalg.aggregation` is always hash-based; keep it, but you may reorder it
   relative to joins only when semantics are preserved (e.g. pre-aggregating a join input whose
   group keys are a superset of the join key is NOT safe unless the join is key-foreign-key).

8. **Group-join.** `relalg.groupjoin %left, %right behavior = inner [keys] = [keys] ...` is a fused
   join + aggregation where the left input is built into a hash table keyed by the group columns and
   the right input is probed and aggregated in place. It can be replaced by `relalg.join` followed by
   `relalg.aggregation` (and vice versa when the group keys equal the join keys of the left side).

Everything else (expressions in `db.*`, `tuples.getcol`, types, `relalg.basetable` definitions
including their opaque `datasource: "..."` hex strings, which already encode pushed-down scan
predicates, and `relalg.materialize`) must stay byte-for-byte as it is. The `rows` / `total_rows`
attributes are cardinality estimates that you can use for reasoning; they may be left stale.
