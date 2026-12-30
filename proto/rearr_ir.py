#!/usr/bin/env python3
"""Section 6.2, equivalent plan rearrangements: rule-derived join trees written as IR and judged by the verifier (translator + Lean check).

For n = 4 and n = 5, proto/birler_space.py enumerates binary reference trees in a fixed leaf order with inner, semi,
anti and left outer joins. Each join tests equality on a distinct pair of columns. In a second pass, one inner join
has two equalities, so a transformation can move the two conjuncts to different joins.

Starting from each reference tree, we repeatedly apply inner-join commutativity, associativity in either direction,
l-asscom and r-asscom, subject to the join-type and predicate conditions in birler_space.py. We exclude cross products.
The canonical form in proto/birler_distinct.py ignores conjunct order and exchanges of inner-join inputs. We count
each distinct nonidentity rearrangement once per reference tree. The pairs (R,C) and (C,R) count separately when
both occur. We encode both trees in the IR and call proto/lean_gate.py Gate.check, the entry point used during tuning.

Labels do not come from the verifier:
  correct    the tree is reached by a sequence of rules (Moerkotte et al. 2013; Birler and Neumann 2025); in addition `--confirm K` executes
             K pairs per chunk with the evaluator below on random databases and fails on any difference;
  incorrect  a tree obtained by one step that the rules do not allow (a non-inner join commuted, assoc / r-asscom for a pair of operators
             that the tables exclude, one term of a conjunction dropped) AND for which the evaluator finds a database on which the two
             trees return different bags. A step the tables exclude can still be an equivalence here (all predicates are equalities,
             which reject NULLs): such pairs have no counterexample and are counted apart, with what the verifier says about them.
The evaluator is a direct implementation of the four joins on lists of rows; it shares no code with the verifier or the rule closure.

    python3 -B proto/rearr_ir.py --n 5 --jobs 6      ->  proto/runs/rearr_ir/summary_n5.json
"""
import argparse, collections, hashlib, json, random, time
from itertools import islice
from multiprocessing import get_context
from pathlib import Path

if __package__:
    from .birler_space import RIFF, ASSOC, R_ASSCOM, Join, Term, _push, allows, closure, inventory, starts, visible
    from .birler_distinct import canonical
    from .birler_rearrangements import conjunction, together
    from .lean_gate import DBQCHECK, Gate
else:
    from birler_space import RIFF, ASSOC, R_ASSCOM, Join, Term, _push, allows, closure, inventory, starts, visible
    from birler_distinct import canonical
    from birler_rearrangements import conjunction, together
    from lean_gate import DBQCHECK, Gate

ROOT = Path(__file__).resolve().parent.parent
NAMES = {'S': 'semi', 'A': 'anti', 'L': 'outer', 'I': 'inner'}


def col(term):
    """The column a predicate reads on each of its two relations: named by the pair of relations, whichever side each is on."""
    return f'c{min(term.i, term.j)}_{max(term.i, term.j)}'


def columns(t):
    leaves, terms = inventory(t)
    return {x: sorted(col(a) for a in terms if x in (a.i, a.j)) for x in leaves}


def ir(t):
    """The tree as a printed dbq plan: one table per relation, one i32 column per predicate endpoint."""
    cols = columns(t)
    rows = ['module {']
    for x in cols:
        rows.append(f'  dbq.table @r{x} {{columns = {{{", ".join(f"{v} = i32" for v in cols[x])}}}}}')
    rows.append('  func.func @main() {')
    k = 0

    def emit(u):
        nonlocal k
        if isinstance(u, int):
            pool = {(u, c): (f'@r{u}::@{c}', 'i32') for c in cols[u]}
            defs = ', '.join(f'{c} => {q}({{type = i32}})' for (_, c), (q, _) in pool.items())
            rows.append(f'    %{k} = dbq.scan  {{table_identifier = "r{u}"}} strategy = full columns: {{{defs}}} '
                        'datasource: "0000FEFF000000000000000000000000FFFF0000"')
            k += 1
            return k - 1, pool
        a, ls = emit(u.left)
        b, rs = emit(u.right)
        lk, rk = [], []
        for term in u.terms:
            x, y = (term.i, term.j) if (term.i, col(term)) in ls else (term.j, term.i)
            lk.append(ls[x, col(term)][0])
            rk.append(rs[y, col(term)][0])
        out = dict(ls)
        mapping = ''
        if u.op == 'I':
            out.update(rs)
        if u.op == 'L':
            (term,) = u.terms
            parts = []
            for (p, c), (q, _) in sorted(rs.items()):
                z = f'@oj{min(term.i, term.j)}_{max(term.i, term.j)}::@r{p}_{c}'
                parts.append(f'{z}({{type = !db.nullable<i32>}})=[{q}]')
                out[p, c] = z, '!db.nullable<i32>'
            mapping = 'mapping: {' + ', '.join(parts) + '} '
        flags = ', '.join('0 : i8' for _ in lk)
        rows.append(f'    %{k} = dbq.join {NAMES[u.op]} %{a}, %{b}  on [{",".join(lk)}] = [{",".join(rk)}] (%arg0: !tuples.tuple){{')
        rows.append('      tuples.return')
        rows.append(f'    }}  {mapping}strategy = hash build = right attributes {{nulls_equal = [{flags}]}}')
        k += 1
        return k - 1, out
    r, pool = emit(t)
    out = sorted(pool.items())
    labels = ', '.join(f'"v{x}"' for x in range(len(out)))
    types = ', '.join(f'v{x}$0 : {ty}' for x, (_, (_, ty)) in enumerate(out))
    rows.append(f'    dbq.result %{r} [{",".join(q for _, (q, _) in out)}] => [{labels}] : '
                f'!subop.local_table<[{types}], [{labels}]> {{result_id = 0 : i32}}')
    rows.extend(['    return', '  }', '}'])
    return '\n'.join(rows) + '\n'


def seeds(n, split):
    seen = set()
    for s in starts(0, n, RIFF, split):
        key = canonical(s)
        if key not in seen:
            seen.add(key)
            yield s


def alternatives(s, valid):
    used = {canonical(s, True)}
    for c in valid:
        sig = canonical(c, True)
        if sig not in used:
            used.add(sig)
            yield c


def excluded_steps(t):
    """One step that the rules do not allow, at any node."""
    if isinstance(t, int):
        return
    l, r = t.left, t.right
    for k, x in excluded_steps(l):
        yield k, Join(t.terms, x, r)
    for k, x in excluded_steps(r):
        yield k, Join(t.terms, l, x)
    if t.op != 'I':
        (term,) = t.terms
        yield 'a non-inner join commuted', Join((Term(term.op, term.j, term.i, term.extra),), r, l)
    if isinstance(l, Join) and not allows(ASSOC, l.op, t.op) and (p := _push(t, l, l.right)):
        yield 'assoc for an excluded pair', Join(p[1], l.left, Join(p[0], l.right, r))
    if isinstance(r, Join):
        if not allows(ASSOC, t.op, r.op) and (p := _push(t, r, r.left)):
            yield 'inverse assoc for an excluded pair', Join(p[1], Join(p[0], l, r.left), r.right)
        if not allows(R_ASSCOM, t.op, r.op) and (p := _push(t, r, r.right)):
            yield 'r-asscom for an excluded pair', Join(p[1], r.left, Join(p[0], l, r.right))
    if len(t.terms) == 2:
        for k in (0, 1):
            yield 'one term of a conjunction dropped', Join((t.terms[k],), l, r)


def is_plan(t):
    try:
        inventory(t)
        return True
    except ValueError:
        return False


# ---------------------------------------------------------------- the evaluator: bags of rows on small random databases
def evaluate(db, cols, t):
    if isinstance(t, int):
        return [{(t, c): v for c, v in row.items()} for row in db[t]]
    left, right = evaluate(db, cols, t.left), evaluate(db, cols, t.right)

    def match(a, b):
        for term in t.terms:
            x, y = ((term.i, col(term)), (term.j, col(term))) if (term.i, col(term)) in a else ((term.j, col(term)), (term.i, col(term)))
            if a[x] is None or b[y] is None or a[x] != b[y]:
                return False
        return True
    nulls = {(x, c): None for x in cols if visible(t.right) >> x & 1 for c in cols[x]}
    out = []
    for a in left:
        ms = [b for b in right if match(a, b)]
        if t.op == 'I':
            out += [{**a, **b} for b in ms]
        elif t.op == 'S':
            out += [a] if ms else []
        elif t.op == 'A':
            out += [] if ms else [a]
        else:
            out += [{**a, **b} for b in ms] or [{**a, **nulls}]
    return out


def bag(db, cols, t):
    return collections.Counter(tuple(sorted(r.items(), key=str)) for r in evaluate(db, cols, t))


def counterexample(s, c, tries):
    """True when some random database gives the two trees different bags. Deterministic per pair."""
    rng = random.Random(repr((canonical(s), canonical(c))))
    cols = columns(s)
    for _ in range(tries):
        db = {x: [{col: rng.randint(0, 1) for col in cols[x]} for _ in range(rng.randint(1, 3))] for x in cols}
        if bag(db, cols, s) != bag(db, columns(c), c):
            return True
    return False


def work(batch):
    chunk, exe, tries, confirm = batch
    gate, res = Gate(exe), collections.Counter()
    rng = random.Random(repr(canonical(chunk[0])))
    try:
        for s in chunk:
            ref, valid, pair = ir(s), closure(s, True), conjunction(s)
            res['initial trees'] += 1
            for c in alternatives(s, valid):
                ok, why = gate.check(ref, ir(c))
                res['valid pairs'] += 1
                res['valid: ' + ('accept' if ok else why.split(':')[0])] += 1
                if pair and not together(c, pair):
                    res['valid, terms of a conjunction at different joins'] += 1
                if confirm and rng.random() < confirm:
                    res['valid, executed on random databases'] += 1
                    res['valid, executed: results differ'] += counterexample(s, c, tries)
            seen = {canonical(c, True) for c in valid}
            for rule, c in excluded_steps(s):
                sig = canonical(c, True)
                if sig in seen or not is_plan(c):
                    continue
                seen.add(sig)
                ok, why = gate.check(ref, ir(c))
                kind = 'incorrect' if counterexample(s, c, tries) else 'excluded step without a counterexample'
                res[kind + ' pairs'] += 1
                res[kind + ': ' + ('accept' if ok else why.split(':')[0])] += 1
                res[kind + ' by step: ' + rule] += 1
    finally:
        gate.close()
    return res


def chunks(n, split, exe, tries, confirm):
    it = seeds(n, split)
    while chunk := list(islice(it, 64)):
        yield chunk, exe, tries, confirm


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--n', type=int, default=4)
    ap.add_argument('--jobs', type=int, default=4)
    ap.add_argument('--tries', type=int, default=40, help='random databases per pair')
    ap.add_argument('--confirm', type=float, default=0.02, help='share of the valid pairs executed by the evaluator')
    ap.add_argument('--exe', type=Path, default=DBQCHECK)
    ap.add_argument('--out', type=Path, default=ROOT / 'proto' / 'runs' / 'rearr_ir')
    a = ap.parse_args()
    t0 = time.time()
    total = {}
    with get_context('fork').Pool(a.jobs) as pool:
        for split in (False, True):
            res = collections.Counter()
            for part in pool.imap_unordered(work, chunks(a.n, split, a.exe, a.tries, a.confirm)):
                res.update(part)
            total['two equalities at one inner join' if split else 'one equality per join'] = dict(sorted(res.items()))
    both = collections.Counter()
    for v in total.values():
        both.update(v)
    out = dict(n=a.n, tries=a.tries, confirm=a.confirm, seconds=round(time.time() - t0, 1), all=dict(sorted(both.items())), **total,
               sha256={p.name: hashlib.sha256(p.read_bytes()).hexdigest()[:16] for p in (a.exe, Path(__file__))})
    a.out.mkdir(parents=True, exist_ok=True)
    (a.out / f'summary_n{a.n}.json').write_text(json.dumps(out, indent=1) + '\n')
    print(json.dumps(out['all'], indent=1))
    bad = both['valid pairs'] != both['valid: accept'] or both['incorrect: accept'] or both['valid, executed: results differ']
    return int(bool(bad))


if __name__ == '__main__':
    raise SystemExit(main())
