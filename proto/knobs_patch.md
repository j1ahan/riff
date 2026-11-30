## How to answer: a decision patch (preferred) or a full module

Answer with one ```patch block: one directive per line, `%names` are those of the IR below, `#` starts a
comment. The harness applies it to the IR below and the result goes through the same verifier, execution and
differential test as a full module. Directives:

    set %5 build = right                  a decision attribute of one operator (build, strategy, device)
    set result workers = 4                LingoDB worker threads for this plan (an attribute of dbq.result), at least 2
    unset %7 device                       remove a decision attribute
    keys %5 [2, 1]                        order of a composite join or groupjoin key: 1-based positions in its key lists
    swap %2 %3                            exchange two adjacent dbq.filter ops (%3 consumes %2) so that the
                                          predicate now on %2 is evaluated first
    pushdown %3 [2, 3, 1]                 evaluation order of the scan's restrictions: 1-based positions in the
                                          `pushdown` list shown on that scan (a permutation of them), or the quoted
                                          entries themselves in the new order
    tree %11 = ((%2 %3 : build = right) (%8 %1))
                                          re-associate the cluster of inner joins rooted at %11: name every leaf of the
                                          cluster (the operands that are not inner joins) exactly once; `(L R)` is a
                                          new inner join of L and R (hash, build = left unless `: build = ...
                                          strategy = ...` follows inside the parentheses); the root keeps its name.
                                          Join keys are derived from the start plan's key equalities, a non-key join
                                          predicate stays at the lowest new join that can evaluate it.

A change the directives cannot express (a filter moved below a join, a non-inner join moved) may be sent as one
complete module in a ```mlir block instead; never send both. To keep the current plan, say so without a block.
