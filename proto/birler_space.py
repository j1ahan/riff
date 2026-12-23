"""Small-plan reference implementation of Birler & Neumann, DBPL 2025, §§2–5.

Each term is a binary predicate, with a fixed identity even when its join moves
or is mirrored. An ordered binary tree is either a relation number or a Join.
The transformation oracle and constructive enumerators share the algebraic
tables, but neither uses the other to construct, filter or repair a result.
All sets of relations below are integer bit masks.
"""
from functools import lru_cache
from itertools import product
from typing import NamedTuple, Union


# Tables 1–3. Z denotes the symbolic semi/anti/group class in the paper.
# N is left outer with a null-rejecting left argument. FL, FR and FB mark
# the left, right or both null-rejecting arguments of a full outer join.
PAPER = ('I', 'Z', 'L', 'N', 'F', 'FL', 'FR', 'FB')
RIFF = ('I', 'S', 'A', 'L')
ASSOC = ('++++----', '--------', '---+----', '---+----',
         '---+----', '---+----', '---+-+-+', '---+-+-+')
L_ASSCOM = ('++++----', '++++----', '++++----', '++++++++',
            '---+----', '---+-+-+', '---+----', '---+-+-+')
R_ASSCOM = ('+-------', '--------', '--------', '--------',
            '--------', '--------', '------++', '------++')
INDEX = {op: i for i, op in enumerate(PAPER)}
INDEX.update(S=INDEX['Z'], A=INDEX['Z'])


def allows(table, first, second):
    return table[INDEX[first]][INDEX[second]] == '+'


class Term(NamedTuple):
    op: str
    i: int
    j: int
    extra: bool = False


Tree = Union[int, 'Join']


class Join(NamedTuple):
    terms: tuple[Term, ...]
    left: Tree
    right: Tree

    @property
    def op(self):
        return self.terms[0].op


@lru_cache(maxsize=16384)
def visible(t: Tree) -> int:
    if isinstance(t, int):
        return 1 << t
    # In the paper's abstract query generator all leaf pairs are counted.
    # In the concrete RIFF fragment a semi/anti join hides its tested side.
    return visible(t.left) | (0 if t.op in ('S', 'A') else visible(t.right))


def bits(mask):
    while mask:
        bit = mask & -mask
        yield bit.bit_length() - 1
        mask ^= bit


def starts(lo, hi, ops, split=False):
    """Fixed leaf order. With split=True add one different conjunct to one
    inner join, retaining which predicate was added (§5.4)."""
    if hi == lo + 1:
        if not split:
            yield lo
        return
    for mid in range(lo + 1, hi):
        # Put the extra term in exactly one of the root, left or right.
        for where in (('root', 'left', 'right') if split else ('none',)):
            if (where == 'left' and mid - lo < 3) or (where == 'right' and hi - mid < 3):
                continue
            for l in starts(lo, mid, ops, where == 'left'):
                for r in starts(mid, hi, ops, where == 'right'):
                    endpoints = tuple(product(bits(visible(l)), bits(visible(r))))
                    if where == 'root':
                        if 'I' in ops:
                            for a, b in product(endpoints, repeat=2):
                                if a != b:
                                    yield Join((Term('I', *a), Term('I', *b, True)), l, r)
                    else:
                        for k, (i, j) in product(ops, endpoints):
                            yield Join((Term(k, i, j),), l, r)


def paper_counts(n):
    """Closed recurrence for §5.1 and §5.4 input counts, by size (no plan counts)."""
    plain, split = [0, 1], [0, 0]
    for size in range(2, n + 1):
        a = b = 0
        for l in range(1, size):
            r = size - l
            pairs = l * r
            a += len(PAPER) * pairs * plain[l] * plain[r]
            b += len(PAPER) * pairs * (split[l] * plain[r] + plain[l] * split[r])
            b += pairs * (pairs - 1) * plain[l] * plain[r]
        plain.append(a)
        split.append(b)
    return plain[n], split[n]


def inventory(t):
    """Check that each term is at the join separating its endpoints."""
    if isinstance(t, int):
        return (t,), ()
    l, r = visible(t.left), visible(t.right)
    if not t.terms or (len(t.terms) > 1 and t.op != 'I'):
        raise ValueError('empty join or a conjunct added to a non-inner join')
    for term in t.terms:
        k, i, j, _ = term
        if k != t.op or not ((l >> i & r >> j & 1) or (k == 'I' and l >> j & r >> i & 1)):
            raise ValueError(f'predicate outside its inputs: {term}')
    x, a = inventory(t.left)
    y, b = inventory(t.right)
    return tuple(sorted(x + y)), tuple(sorted(a + b + t.terms))


# Transformation-based reference (§§2.2, 4.5). Partition the upper conjuncts
# according to the grandchild whose columns they use. A pushed join needs a
# predicate. A residual may only be absorbed by another inner join.
def _push(upper, lower, target):
    mask = visible(target)
    moved, rest = [], []
    for edge in upper.terms:
        (moved if mask & ((1 << edge.i) | (1 << edge.j)) else rest).append(edge)
    if not moved or (rest and lower.op != 'I'):
        return None
    kept = lower.terms
    if rest:
        kept = tuple(sorted((*kept, *rest), key=lambda e: (e.extra, e.i, e.j)))
    return tuple(moved), kept


def moves(t, commute):
    if isinstance(t, int):
        return
    l, r = t.left, t.right
    for rule, x in moves(l, commute):
        yield 'l.' + rule, Join(t.terms, x, r)
    for rule, x in moves(r, commute):
        yield 'r.' + rule, Join(t.terms, l, x)
    if commute and t.op == 'I':
        yield 'comm', Join(t.terms, r, l)
    if isinstance(l, Join):
        x, y = l.left, l.right
        if allows(ASSOC, l.op, t.op) and (p := _push(t, l, y)):
            yield 'assoc', Join(p[1], x, Join(p[0], y, r))
        if allows(L_ASSCOM, l.op, t.op) and (p := _push(t, l, x)):
            yield 'l-asscom', Join(p[1], Join(p[0], x, r), y)
    if isinstance(r, Join):
        y, z = r.left, r.right
        if allows(ASSOC, t.op, r.op) and (p := _push(t, r, y)):
            yield 'assoc-inv', Join(p[1], Join(p[0], l, y), z)
        if allows(R_ASSCOM, t.op, r.op) and (p := _push(t, r, z)):
            yield 'r-asscom', Join(p[1], y, Join(p[0], l, z))


def closure(start, commute):
    """Return all reachable trees and one shortest rewrite trace per tree."""
    trace = {start: ()}
    pending = [start]
    signature = inventory(start)
    for t in pending:
        for rule, candidate in moves(t, commute):
            if candidate in trace:
                continue
            if (inventory(candidate) != signature or
                    visible(candidate) != visible(start)):
                raise ValueError(f'invalid transformation {rule}: {t!r} -> {candidate!r}')
            trace[candidate] = trace[t] + (rule,)
            pending.append(candidate)
    return trace


class Edge(NamedTuple):
    term: Term
    left: int    # original subtree masks
    right: int
    lhs: int     # current eligibility masks, initialized to SES
    rhs: int


def graph(start):
    """One edge per predicate, in postorder. Endpoints are leaf identifiers."""
    edges = []

    def visit(t):
        if isinstance(t, int):
            return 1 << t
        l, r = visit(t.left), visit(t.right)
        if l & r:
            raise ValueError('relation occurrences must have distinct aliases')
        for term in t.terms:
            x, y = 1 << term.i, 1 << term.j
            if not l & x:
                x, y = y, x
            edges.append(Edge(term, l, r, x, y))
        return l | r

    visit(start)
    return edges


class BridgeCuts:
    """CD-D, §4.4. Deleting a bridge separates its DFS subtree from the rest.
    For binary SES edges Tarjan low links and subtree masks give the same
    single-edge connectivity test as a bridge tree with midpoint/LCA queries.
    Index edges individually so parallel edges do not masquerade as bridges.
    """
    def __init__(self, edges):
        neighbors = {}
        for idx, edge in enumerate(edges):
            u, v = edge.term.i, edge.term.j
            neighbors.setdefault(u, []).append((idx, v))
            neighbors.setdefault(v, []).append((idx, u))
        arrived = {}
        self.cut = [0] * len(edges)

        def dfs(u, incoming):
            low = arrived[u] = len(arrived)
            members = 1 << u
            for idx, v in neighbors[u]:
                if idx == incoming:
                    continue
                if v in arrived:
                    low = min(low, arrived[v])
                else:
                    back, child = dfs(v, idx)
                    if back > arrived[u]:
                        self.cut[idx] = child
                    low = min(low, back)
                    members |= child
            return low, members

        dfs(next(iter(neighbors)), None)
        if len(arrived) != len(neighbors):
            raise ValueError('the initial join graph must be connected')

    def connected(self, x, y, excluded):
        cut = self.cut[excluded]
        return bool((x & cut and y & cut) or (x & ~cut and y & ~cut))


def connected(edges, x, y, excluded):
    """CD-E, Algorithms 4–5. Blocks represent the sets of a union-find.
    Premerge both inputs, then merge the two endpoints of any usable edge.
    """
    if x & y:
        return True
    blocks = [1 << i for i in range((edges[-1].left | edges[-1].right).bit_length())]

    def merge(mask):
        for i in bits(mask):
            blocks[i] = mask

    merge(x)
    merge(y)
    while True:
        changed = False
        for idx, edge in enumerate(edges):
            if idx == excluded:
                continue
            l = blocks[(edge.lhs & -edge.lhs).bit_length() - 1]
            r = blocks[(edge.rhs & -edge.rhs).bit_length() - 1]
            if l == r or edge.lhs & ~l or edge.rhs & ~r:
                continue
            if (l | r) & x and (l | r) & y:
                return True
            merge(l | r)
            changed = True
        if not changed:
            return False


def eligibility(start, method):
    """Algorithm 3 with exact connectivity (E) or the initial SES graph (D)."""
    edges = graph(start)
    if method == 'CD-D':
        linked = BridgeCuts(edges).connected
    elif method == 'CD-E':
        def linked(x, y, excluded):
            return connected(edges, x, y, excluded)
    else:
        raise ValueError(method)
    for j, b in enumerate(edges):
        bl, br = b.lhs, b.rhs
        for i in range(j):
            a = edges[i]
            subtree = a.left | a.right
            if not subtree & ~b.left:
                if not allows(ASSOC, a.term.op, b.term.op) and linked(a.right, b.right, i):
                    bl |= a.lhs
                if not allows(L_ASSCOM, a.term.op, b.term.op) and linked(a.left, b.right, i):
                    bl |= a.rhs
            elif not subtree & ~b.right:
                # X b (Y a Z) -> (X b Y) a Z requires assoc(b,a).
                if not allows(ASSOC, b.term.op, a.term.op) and linked(a.left, b.left, i):
                    br |= a.rhs
                if not allows(R_ASSCOM, b.term.op, a.term.op) and linked(a.right, b.left, i):
                    br |= a.lhs
        edges[j] = Edge(b.term, b.left, b.right, bl, br)
    return edges


def constructive(start, method, commute):
    """Enumerate all plans permitted by the hypergraph, without cost pruning.
    Exhaustive subset DP for small n. No transformation or RIFF calls.
    """
    edges = eligibility(start, method)
    full = edges[-1].left | edges[-1].right
    dp = {1 << i: [i] for i in bits(full)}
    for mask in range(1, full + 1):
        if mask & ~full or mask in dp:
            continue
        plans = []
        l = (mask - 1) & mask
        while l:
            r = mask ^ l
            if l in dp and r in dp:
                terms = []
                for e in edges:
                    x, y = 1 << e.term.i, 1 << e.term.j
                    if not ((x & l and y & r) or (x & r and y & l)):
                        continue
                    direct = not (e.lhs & ~l or e.rhs & ~r)
                    flipped = (commute and e.term.op == 'I' and
                               not (e.lhs & ~r or e.rhs & ~l))
                    if not (direct or flipped):
                        break
                    terms.append(e.term)
                else:
                    if terms and (len(terms) == 1 or all(t.op == 'I' for t in terms)):
                        on = tuple(sorted(terms, key=lambda e: (e.extra, e.i, e.j)))
                        plans.extend(Join(on, a, b) for a, b in product(dp[l], dp[r]))
            l = (l - 1) & mask
        if plans:
            dp[mask] = plans
    return set(dp.get(full, ()))
