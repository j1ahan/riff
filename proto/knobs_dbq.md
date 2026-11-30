The IR is the `dbq` decision dialect. Operands, `on [...] = [...]` key lists, predicate / map /
aggregation regions, column definitions (`@scope::@col(...)`), `dbq.table` and `dbq.result` are
**semantics** and must not change. The following are **decisions** you may change:

1. `dbq.join ... strategy = <hash | index_nl | nested_loop> build = <left | right>`
   - `build = left` materializes the left operand into a hash table and streams the right operand
     through it; `build = right` the opposite. Build the smaller input. This single attribute is the
     whole decision; operand order never changes.
   - `strategy = hash` needs the `on` keys (always present when the optimizer chose hash).
     `nested_loop` is only sensible for tiny inputs and is only legal on joins **without** `on [...] = [...]` keys (the verifier rejects keyed nested-loop joins because the keys would be lost). An `index_nl` join can only be one of the baseline's (same index, table, keys and build side): the verifier rejects any other, because an index that does not cover the join keys returns other rows. Keep such a join or make it `hash`.
   - Applies to every `kind`: `inner`, `semi`, `anti`, `mark`, `outer`, `single`, `collection`.
     (`full` only supports build = left.)
   - `domain_position` and `csr` are device-executor strategies (position table over the integer key domain
     when one side has unique keys / CSR over the build side); they are legal only on a join that also carries
     `device = "gpu"` and have no LingoDB implementation. On a CPU-only plan never use them.
2. `dbq.topk N %x [...] strategy = heap`: the only executable top-k strategy on this backend (`sort_limit` is rejected by the verifier: LingoDB's limit does not preserve order). Leave top-k as is.
3. `dbq.aggregate ... strategy = hash`: only one option in this version; keep it.
4. `dbq.groupjoin %l, %r`: fused join+aggregation, builds the left input. You may leave it or you
   may not reorder its operands (the aggregation is defined over the right input).
5. Join tree shape: nested `dbq.join` operators may be re-associated as long as every join's `on`
   keys are available from its two inputs (column references are global `@scope::@col` names, so no
   renaming is needed). Keep `kind` of every join unchanged.
6. `dbq.filter` placement: a filter may move below a join when its predicate only references columns
   of that input.
7. `dbq.table @t {string_predicates = "dictionary" | "row", ...}`: storage decision consumed only by the
   device executor (how string predicates on that table are evaluated); ignored by the LingoDB backend.
   `primary_key`, `indexes`, `sort_by` are declared only. Do not edit table declarations on CPU-only plans.

8. `dbq.scan ... {pushdown = ["l_shipdate >= '1994-01-01'", "l_shipmode in ('MAIL', 'SHIP')", ...]}`: the
   scan's pushed-down restrictions in **evaluation order**. The scan applies them one after another as
   selection-vector filters on every batch: the first restriction runs over the whole batch, each later
   one only over the rows that survived. Reorder the list so that cheap and selective restrictions come
   first (date / integer / decimal comparisons before string equality, string `in (...)` last unless it
   is far more selective). The set of entries is semantics (the verifier compares it as a set, the
   lowering refuses anything that is not a permutation); only the order is yours.

9. Order of a composite join key, `on [a, b] = [c, d]`: LingoDB hashes the keys and, on every probe match,
   compares them in list order with short-circuit, so put the key that most often distinguishes two rows
   first (the high-cardinality one, and a cheap integer before a string). The set of key pairs is semantics;
   only their order is yours (`keys %5 [2, 1]` in the patch syntax).
10. Order of a chain of `dbq.filter` operators (one feeding the next): they are evaluated in chain order,
    each only on the rows the previous one kept. Put the cheaper and more selective predicate first
    (`swap %2 %3`). Filters inside one `dbq.filter` region joined by `db.and` are ordered by LingoDB itself
    (by type), that order is not yours.
11. `workers = N` on `dbq.result`: the number of LingoDB worker threads this plan runs with (default: the
    harness's setting, 12 on the box). Short queries and plans dominated by a small hash table may run faster
    with fewer threads; scans of large tables want all of them (`set result workers = 4`). At least 2: this LingoDB returns wrong results with one worker.

12. `device = "gpu"` on an operator: run it on the GPU device executor instead of LingoDB (placement). The
   harness explains the device executor, its cost model and the measured hand-off feedback in a separate
   section when a device is available; on a CPU-only run never add `device`.

Read-only information you can use for reasoning: `rows` (optimizer cardinality estimate),
`total_rows` (table size), `selectivity`, `evaluationCost`. The `datasource: "..."` string on `dbq.scan` is opaque; copy it verbatim.

When the harness has executed the plan with tuple counting, every operator also carries
`rows_actual` (the measured number of rows this operator produced in this exact plan) and the prompt
lists the operators whose `rows` estimate is furthest from `rows_actual`, plus the measured size of
both inputs of every join. Decide build sides and join orders from `rows_actual`: hash the smaller
*measured* input, put the most selective joins first. `rows_actual` is read-only; copy it or drop it.

A structural verifier (`proto/struct_verify.py`) compares your IR with the start plan *before* it is
compiled: every semantic operator (scan with its `pushdown` set, filter, map, aggregate, groupjoin, sort,
top-k, rename, tmp, result; the regions and key lists of all of them) must still be present, used, and
unchanged, nothing may move across an aggregate / groupjoin / sort / top-k / limit / tmp / rename / project,
nothing may enter or leave the right (tested) side of a semi / anti / mark / single / outer join and the two
operands of such a join stay where they are (filters and inner joins may move along its left side), every
operator must find the columns it reads below it (join keys on their own side), and inner-join re-association
must keep the same key equalities. Anything else is rejected without being run.
