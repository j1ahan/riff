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
        You decide the tree and which side of every join is the inner one. Unless you set it (below), PostgreSQL
        chooses the algorithm of each join and how each table is read by its cost model; the view shows what it
        chooses now. Which side is the inner one matters for every algorithm:
            hash join            the hash table is built on the inner side; the outer side probes it
            nested loop          the inner side is read again for every row of the outer side. This is fast when the
                                 inner side is one table read through an index on the join key and the outer side
                                 has few rows; it is very slow when the outer side has many rows.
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

    set (a b c) method = hash
        The algorithm of that join, one of:
            hash                       hash join, hash table on the inner side
            merge                      merge join
            merge_materialize          merge join over a materialized inner side
            nested_loop                nested loop, the inner side read again for every outer row
            nested_loop_materialize    nested loop over a materialized (computed once, kept) inner side
            nested_loop_memoize        nested loop with a cache of inner results per outer key
        The same inside a tree: `(a b : method=hash)`, `| c : build=right method=nested_loop`.

    set a access = seq
    set a access = index
    set a access_index = title_pkey
        How the scan `a` reads its table: seq (every row), index or index_only (through the index you name with a
        second line `set a access_index = NAME`, one of the table's indexes listed in the view; index_only only
        when the index holds every column the query reads of the table), or bitmap (an index collects the
        matching rows, then they are read in table order). A nested loop whose inner side is a table read through
        an index on the join key looks each outer row up instead of reading the table.

A setting you do not write is PostgreSQL's choice for the tree you give. An algorithm or an access that PostgreSQL
cannot carry out for your tree (for example an index the join key is not in, or index_only when the index lacks a
column) is refused before anything runs, with the reason.

The names in these examples (a, b, c, d) are placeholders. Use only the names listed for your plan. On this engine a
schedule has `tree` lines and `set` lines for build, method, access and access_index only: no `workers`, no
`strategy`, no `order`, no `keys`.

Every schedule is checked against the plan before anything runs; one that fails is refused with the reason, and
nothing is executed. Refused are: a name the plan does not have; a tree that misses a leaf or names one twice; a join
whose two sides share no key equality. Nothing you can write changes what the query computes.
