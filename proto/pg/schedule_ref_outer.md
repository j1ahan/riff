    set (a b) method = hash
    set (a b) build = right
        An outer, semi or anti join outside the regions (the view lists it under its fixed point: "its left join of
        (a) (kept) with (b) (tested)") takes the same two decisions: its algorithm, from the list above, and its
        inner side, `left` for the kept side, `right` for the tested side. Name it by all the leaves below it. Which
        rows it keeps does not change; how fast it runs may, a great deal (a hash anti join instead of a merge anti
        join over two large inputs; a merge left join over an index instead of hashing the large kept side).
