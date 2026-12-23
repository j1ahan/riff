#!/usr/bin/env python3
"""Audit the RIFF split corpus for duplicate conjunctions and mirrored joins.

Rebuild both derivation sets for each unordered pair of predicates. Runs
independently of dbqcheck. Only counts from an all-accepted RIFF run can
be interpreted as counts of accepted pairs after this normalization.
"""
import argparse
from collections import defaultdict, Counter
from functools import lru_cache
import json

if __package__:
    from .birler_space import RIFF, closure, starts
    from .birler_rearrangements import conjunction, together
else:
    from birler_space import RIFF, closure, starts
    from birler_rearrangements import conjunction, together


@lru_cache(maxsize=32768)
def canonical(t, ignore_swaps=False):
    """Drop the extra marker but keep predicate endpoints and every alias."""
    if isinstance(t, int):
        return (t,)
    l = canonical(t.left, ignore_swaps)
    r = canonical(t.right, ignore_swaps)
    if ignore_swaps and t.op == 'I' and l > r:
        l, r = r, l
    return (-1, tuple(sorted(term[:3] for term in t.terms)), l, r)


def audit(n):
    groups = defaultdict(list)
    for seed in starts(0, n, RIFF, split=True):
        groups[canonical(seed)].append(seed)
    totals = Counter()
    for seeds in groups.values():
        a, b = seeds
        p, q = conjunction(a), conjunction(b)
        if p[0][:3] != q[1][:3] or p[1][:3] != q[0][:3]:
            raise ValueError(f'not a reversal of the two conjuncts: {seeds}')
        first, second = closure(a, True), closure(b, True)
        pairs = {canonical(c): not together(c, p) for c in first}
        if (len(first) != len(second) or len(pairs) != len(first) or
                pairs != {canonical(c): not together(c, q) for c in second}):
            raise ValueError(f'the added-term marker changed the reachable set: {seeds}')
        shapes = {canonical(c, True): not together(c, p) for c in first}
        totals['distinct_inputs'] += 1
        totals['nonidentity'] += len(pairs) - 1
        totals['separated'] += sum(pairs.values())
        totals['regrouped_ignoring_inner_swaps'] += len(shapes) - 1
        totals['separated_ignoring_inner_swaps'] += sum(shapes.values())
    return dict(totals)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--n', type=int, default=4)
    args = parser.parse_args()
    if args.n < 3:
        parser.error('at least three relations are needed to separate conjuncts')
    print(json.dumps({'n': args.n, **audit(args.n)}, indent=2))
