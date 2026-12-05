A plan has two parts. What it computes is fixed: its scans with their restrictions, its joins with their key equalities,
its aggregation. How it is arranged and run is its **schedule**, and the schedule is all you write. Every scan has a
name; the names are listed below with what they are.

The plan has **regions**. A region is a set of leaves connected by inner hash joins, and inside a region everything may
be re-arranged. A leaf is a scan, or a fixed point of the plan (`op1`: a derived table, an aggregate, a join that is not
an inner join), which is read as it is. A scan applies its own restrictions; you cannot move or re-order them. Most
plans have one region; a plan with a subquery may have two, and each is arranged on its own. A plan without a region
takes a `workers` line only.

A schedule is a list of lines. A line you do not write keeps what the plan has now.

    tree ((a b) (c d) : build=right)
        The arrangement of one region: an expression that names every leaf of that region exactly once (one `tree`
        line per region you change).
            name                 a leaf
            (X Y)                an inner hash join of X and Y: the hash table is built on X, the rows of Y probe it
            (X Y : build=right)  the same join with the hash table built on Y
            X | Y | Z            a chain: every `|` joins everything before it with the next item, so this is
                                 ((X Y) Z). Write a left-deep order this way: there are no parentheses to count.
                                 `| Z : build=right` decides the join that Z closes. Items may be any of the forms
                                 above, and a chain may stand inside parentheses: `(a | b | c)`.
        Join keys are not written. A join (X Y) is keyed on the key equalities of the region that have a column on
        each side. Equalities chain (a.k = b.k and b.k = c.k give a.k = c.k), so any two inputs that hold columns of
        one equality class can be joined directly. A pair with no key equality between its two sides is refused.
        What pays: build the hash table on the smaller input; join small and selective inputs first so that
        intermediate results stay small; keep a large scan on the probing side.

    set (a b c) build = right
        A decision of the inner join that joins exactly the leaves a, b and c in the tree as it stands (the current
        one, or the one you write in the same block): its build side, without rewriting the tree.

    workers 6
        The partitions the plan runs in (DataFusion's `target_partitions`, one thread each): at least 2, and at most
        the number the plan has now (shown below; more is refused). Scans of large tables want all of them; a plan
        that runs for a few milliseconds, or is dominated by one small hash table, can be faster with fewer.

The names in these examples (a, b, c, d) are placeholders. Use only the names listed for your plan. This engine has
hash joins only: there is no `strategy`, no index join, no `order` and no `keys` line.

Every schedule is checked against the plan before anything runs; one that fails is refused with the reason, and
nothing is executed. Refused are: a name the plan does not have; a tree that misses a leaf of its region or names one
twice; a join whose two sides share no key equality. Nothing you can write changes what the query computes.
