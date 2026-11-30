A plan has two parts. What it computes is fixed: its scans with their restrictions, its joins with their key equalities,
its aggregation. How it is arranged is its **schedule**, and the schedule is all you write. Every scan has a name; the
names are listed below with what they are.

The plan has one **region**: a set of leaves connected by inner joins, and inside it everything may be re-arranged. A
leaf is a scan of a table. A scan applies its own restrictions; you cannot move or re-order them.

A schedule is a list of lines. A line you do not write keeps what the plan has now.

    tree ((a b) (c d) : build=right)
        The arrangement of the region: an expression that names every leaf exactly once.
            name                 a leaf
            (X Y)                an inner join of X and Y with X as its inner side and Y as its outer side
            (X Y : build=right)  the same join with Y as its inner side
            X | Y | Z            a chain: every `|` joins everything before it with the next item, so this is
                                 ((X Y) Z). Write a left-deep order this way: there are no parentheses to count.
                                 `| Z : build=right` decides the join that Z closes. Items may be any of the forms
                                 above, and a chain may stand inside parentheses: `(a | b | c)`.
        You decide the tree and which side of every join is the inner one. PostgreSQL then chooses the algorithm of
        each join by its cost model, and it matters which side you make the inner one:
            hash join            the hash table is built on the inner side; the outer side probes it
            nested loop          the inner side is read again for every row of the outer side. This is fast when the
                                 inner side is one table with an index on the join key (every table here has an index
                                 on its `id` and on every column ending in `_id`) and the outer side has few rows.
            merge join           both sides sorted on the key
        Join keys are not written. A join (X Y) is keyed on the key equalities of the region that have a column on
        each side. Equalities chain (a.k = b.k and b.k = c.k give a.k = c.k), so any two inputs that hold columns of
        one equality class can be joined directly. A pair with no key equality between its two sides is refused.
        What pays: join small and selective inputs first so that intermediate results stay small; make a small input
        the inner side of a join with a large one, or make an indexed table the inner side when the outer side is
        small; a join of two joins (a bushy tree) keeps two selective parts apart until both are small.

    set (a b c) build = right
        The inner side of the join that joins exactly the leaves a, b and c in the tree as it stands (the current
        one, or the one you write in the same block), without rewriting the tree.

The names in these examples (a, b, c, d) are placeholders. Use only the names listed for your plan. On this engine a
schedule has `tree` and `set ... build` lines only: no `workers`, no `strategy`, no `order`, no `keys`.

Every schedule is checked against the plan before anything runs; one that fails is refused with the reason, and
nothing is executed. Refused are: a name the plan does not have; a tree that misses a leaf or names one twice; a join
whose two sides share no key equality. Nothing you can write changes what the query computes.
