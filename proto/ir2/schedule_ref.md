A plan has two parts. What it computes is fixed: its scans with their restrictions, its filters and computed columns,
its joins with their key equalities, its aggregations, sorts and limits. How it is arranged and run is its **schedule**,
and the schedule is all you write. Every operator has a name; the names are listed below with what they are.

Fixed points (aggregations, sorts, top-k, the side a semi or anti join tests against) cut the plan into **regions**. A
region is a set of leaves (scans, or fixed points seen from above) connected by inner joins, with filters, computed
columns and semi/anti joins applied somewhere on the way. Nothing moves from one region to another. Inside a region
everything may be re-arranged.

A schedule is a list of lines. A line you do not write keeps what the plan has now.

    tree ((a f1(b)) (c d) : build=right)
        The arrangement of one region: an expression that names every leaf of that region exactly once.
            name                 a leaf
            f1(X)                the operator `f1` applied to X (a filter, a computed column, a semi/anti/... join)
            (X Y)                an inner hash join of X and Y: the hash table is built on X, the rows of Y probe it
            (X Y : build=right)  the same join with the hash table built on Y
            X | Y | Z            a chain: every `|` joins everything before it with the next item, so this is
                                 ((X Y) Z). Write a left-deep order this way: there are no parentheses to count.
                                 `| Z : build=right` decides the join that Z closes. Items may be any of the forms
                                 above, and a chain may stand inside parentheses: `(a | b | c)`, `f1(a | b)`.
        Join keys are not written. A join (X Y) is keyed on the key equalities of the region that have a column on
        each side. Equalities chain (a.k = b.k and b.k = c.k give a.k = c.k), so any two inputs that hold columns of
        one equality class can be joined directly. A pair with no key equality between its two sides is refused.
        An operator you leave out of a tree is placed as low as it can go (a filter directly above the scan it reads).
        Writing it puts it where you write it; it must be above the leaves whose columns it reads.
        What pays: build the hash table on the smaller input; join small and selective inputs first so that
        intermediate results stay small; apply a selective filter or semi join before an expensive join.

    order lineitem [3 1 2]
        The order in which the scan `lineitem` evaluates its restrictions; the numbers are those of the list shown for
        that scan. The first restriction runs over every row, each later one only over the rows that are left.
        What pays: cheap and selective first. Integer, date and decimal comparisons are cheap, a string comparison
        costs several times more, an `in (...)` list one comparison per value.

    keys gj1 [2 1]
        The order in which a named operator with several key pairs compares them (numbers as listed for it). On a hash
        match the pairs are compared in this order and the comparison stops at the first difference: put the pair
        that most often differs first, and an integer before a string.

    set semi1 build = right
        The side a named join (semi, anti, mark, single, outer) builds its hash table on: `left` is its input in the
        tree, `right` the side it tests against. Build on the smaller side.

    set (a b c) build = right
        A decision of the inner join that joins exactly the leaves a, b and c in the tree as it stands (the current
        one, or the one you write in the same block): its build side, without rewriting the tree.

    workers 6
        Worker threads of the plan, at least 2. Scans of large tables want all of them; a plan that runs for a few
        milliseconds, or is dominated by one small hash table, can be faster with fewer.

The names in these examples (a, b, f1, gj1, semi1, lineitem) are placeholders. Use only the names listed for your plan,
and a line only if your plan has such an operator.

Index joins. `(t X : strategy=index_nl index="title.pk" table="title")` looks up, for every row of X, the matching rows
of the table of scan `t` in an index: the table is not scanned and no hash table is built. It is cheap when X is small
and loses to a hash join when X is large. The scan comes first and there is no `build`. @INDEX_RULE@

Every schedule is checked against the plan before anything runs; one that fails is refused with the reason, and
nothing is executed. Refused are: a name the plan does not have; a tree that misses a leaf of its region, names one
twice, or mixes leaves of two regions; an operator placed below a leaf whose columns it reads; a join whose two sides
share no key equality. Nothing you can write changes what the query computes.
