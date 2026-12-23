#!/usr/bin/env python3
"""Compare Birler CD-D and CD-E with rule closure, then test RIFF on the latter.

    python3 -B proto/birler_rearrangements.py --n 4 --mode both --jobs 4
    python3 -B proto/birler_rearrangements.py --domain paper --n 4 --mode both
    python3 -B proto/birler_rearrangements.py --counts-only

The default domain follows classic_rearrangements.py. The paper domain is a
symbolic enumeration experiment only. See birler_rearrangements.md for scope,
counting conventions and how to interpret the examples in the summaries.
"""
import argparse
from collections import Counter
from contextlib import contextmanager, nullcontext
import hashlib
from itertools import islice
import json
from multiprocessing import get_context
from pathlib import Path
import subprocess
import time

if __package__:
    from .birler_space import PAPER, RIFF, closure, constructive, paper_counts, starts
else:
    from birler_space import PAPER, RIFF, closure, constructive, paper_counts, starts


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_EXE = ROOT / 'proofs' / '.lake' / 'build' / 'bin' / 'dbqcheck'
METHODS = ('CD-D', 'CD-E')


def model(t):
    """Match Classic.lean's binding conventions. Emit each equality at the
    current join, oriented toward its current children. Each relation pair
    has a distinct column. No key is inferred or discarded by this encoder.
    """
    if isinstance(t, int):
        name = f'r{t}'
        return dict(op='scan', a=name, t=f'T{t}', restr=[]), {t: name}
    left, ls = model(t.left)
    right, rs = model(t.right)
    if t.op == 'I':
        keys = []
        for term in t.terms:
            i, j = term.i, term.j
            col = f'c{i}_{j}'
            x, y = (i, j) if i in ls else (j, i)
            keys.append([False, [ls[x], f'r{x}.{col}'], [rs[y], f'r{y}.{col}']])
        return dict(op='join', keys=keys, l=left, r=right), ls | rs
    if t.op not in ('S', 'A', 'L'):
        raise ValueError(f'{t.op} is outside the RIFF controls')
    (term,) = t.terms
    i, j = term.i, term.j
    name = f'p{i}_{j}'
    outputs = ls | ({a: name for a in rs} if t.op == 'L' else {})
    return dict(op='pjoin', a=name, o=f'{t.op} {i} {j} {rs[j]}',
                reads=[[ls[i], f'r{i}.c{i}_{j}']], c=left, t=right), outputs


def together(t, pair):
    if isinstance(t, int):
        return False
    return t.terms == pair or together(t.left, pair) or together(t.right, pair)


def conjunction(t):
    if isinstance(t, int):
        return None
    if len(t.terms) == 2:
        return t.terms
    return conjunction(t.left) or conjunction(t.right)


@contextmanager
def checker(exe):
    """Use only the plan-model check in the Lean binary (no engine facts)."""
    if exe is None:
        yield None
        return
    with subprocess.Popen([str(exe), '-'], text=True, stdin=subprocess.PIPE,
                          stdout=subprocess.PIPE) as proc:
        def check(s, c):
            proc.stdin.write(json.dumps({'S': s, 'C': c}, separators=(',', ':')) + '\n')
            proc.stdin.flush()
            v = proc.stdout.readline().strip()
            if v not in ('accept', 'reject'):
                raise RuntimeError(f'unexpected dbqcheck response {v!r}')
            return v
        yield check
        proc.stdin.close()
        if proc.wait():
            raise RuntimeError(f'dbqcheck exited with status {proc.returncode}')


def compare(batch):
    seeds, commute, exe = batch
    counts, examples = Counter(), {}
    with checker(exe) as check:
        for seed in seeds:
            reference = closure(seed, commute)
            pair = conjunction(seed)
            counts['initial'] += 1
            counts['reachable'] += len(reference)
            counts['nonidentity'] += len(reference) - 1
            counts['with alternative'] += len(reference) > 1
            for method in METHODS:
                generated = constructive(seed, method, commute)
                extra = generated.difference(reference)
                missed = reference.keys() - generated
                counts[method + ' found'] += len(generated) - len(extra)
                counts[method + ' extra'] += len(extra)
                counts[method + ' missed'] += len(missed)
                counts[method + ' complete'] += not missed and not extra
                counts[method + ' lost seed'] += seed not in generated
                if extra and method + ' extra' not in examples:
                    examples[method + ' extra'] = dict(seed=seed, plan=min(extra, key=repr))
                if missed and method + ' missed' not in examples:
                    c = next(c for c in reference if c in missed)
                    examples[method + ' missed'] = dict(seed=seed, plan=c, steps=reference[c])

            # Use all reference alternatives, including any missed by both CDs.
            if check:
                s = model(seed)[0]
            for c, proof in reference.items():
                if c == seed:
                    continue
                moved = pair is not None and not together(c, pair)
                counts['conjuncts separated'] += moved
                if moved and 'separated' not in examples:
                    examples['separated'] = dict(seed=seed, plan=c, steps=proof)
                if check:
                    candidate = model(c)[0]
                    if s == candidate:
                        raise ValueError(f'encoder collapsed a nonidentity pair: {seed}, {c}')
                    result = check(s, candidate)
                    counts['Lean ' + result] += 1
                    if moved:
                        counts['separated Lean ' + result] += 1
                    if result == 'reject' and 'Lean reject' not in examples:
                        examples['Lean reject'] = dict(seed=seed, plan=c, steps=proof)
    return counts, examples


def batches(seeds, commute, exe):
    while batch := list(islice(seeds, 256)):
        yield batch, commute, exe


def run(n, domain, split, exe, jobs):
    if domain == 'paper' and exe is not None:
        raise ValueError('symbolic operator classes cannot be passed to RIFF')
    t0 = time.monotonic()
    commute = domain == 'riff' or split
    ops = RIFF if domain == 'riff' else PAPER
    work = batches(starts(0, n, ops, split), commute, exe)
    counts, examples = Counter(), {}
    with (get_context('spawn').Pool(jobs) if jobs > 1 else nullcontext()) as pool:
        for partial, witnesses in (pool.imap(compare, work) if pool else map(compare, work)):
            counts.update(partial)
            for title, example in witnesses.items():
                examples.setdefault(title, example)

    errors = []
    if domain == 'paper' and counts['initial'] != paper_counts(n)[int(split)]:
        errors.append('initial count disagrees with recurrence')
    summary = dict(domain=domain, n=n, operators=ops, inner_commutativity=commute,
                   mode='split' if split else 'plain',
                   initial=counts['initial'], with_alternative=counts['with alternative'],
                   reachable_including_seed=counts['reachable'],
                   nonidentity_pairs=counts['nonidentity'],
                   pairs_separating_original_conjuncts=counts['conjuncts separated'])
    for method in METHODS:
        summary[method] = {k: counts[method + ' ' + k] for k in
                           ('complete', 'found', 'missed', 'extra', 'lost seed')}
        if counts[method + ' extra'] or counts[method + ' lost seed']:
            errors.append(f'{method} produced an unexpected plan or lost the initial plan')
    if not split and counts['CD-E missed']:
        errors.append('CD-E missed a non-decomposable plan')
    if exe is not None:
        summary['Lean'] = dict(accept=counts['Lean accept'], reject=counts['Lean reject'],
                               separated_accept=counts['separated Lean accept'],
                               separated_reject=counts['separated Lean reject'])
        if counts['Lean accept'] != counts['nonidentity']:
            errors.append('a reference alternative did not pass the model check')
    elif domain == 'riff':
        summary['Lean'] = 'skipped'
    summary['examples'] = examples
    summary['errors'] = errors
    summary['seconds'] = round(time.monotonic() - t0, 3)
    return summary


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--domain', choices=['riff', 'paper'], default='riff')
    parser.add_argument('--n', type=int, default=4)
    parser.add_argument('--mode', choices=['plain', 'split', 'both'], default='both')
    parser.add_argument('--exe', type=Path, default=DEFAULT_EXE)
    parser.add_argument('--no-lean', action='store_true', help='enumerate without Lean checks')
    parser.add_argument('--jobs', type=int, default=1)
    parser.add_argument('--counts-only', action='store_true', help='derive Tables 4 and 5 input counts for n=2..7')
    parser.add_argument('--out', type=Path, default=ROOT / 'proto' / 'runs' / 'birler')
    args = parser.parse_args()
    if args.counts_only:
        rows = [paper_counts(n) for n in range(2, 8)]
        print(json.dumps({'n=2..7 (plain, split)': rows, 'total': list(map(sum, zip(*rows)))}, indent=2))
        return 0
    if args.n < 2 or args.jobs < 1:
        parser.error('use n >= 2 and a positive worker count')
    exe = args.exe.resolve() if args.domain == 'riff' and not args.no_lean else None
    if exe and not exe.is_file():
        parser.error(f'build dbqcheck or supply --exe, missing {exe}')
    modes = [False, True] if args.mode == 'both' else [args.mode == 'split']
    args.out.mkdir(exist_ok=True, parents=True)
    failed = False
    files = [Path(__file__), Path(__file__).with_name('birler_space.py')]
    if exe:
        files.append(exe)
    manifest = {f.name: hashlib.sha256(f.read_bytes()).hexdigest() for f in files}
    for split in modes:
        result = run(args.n, args.domain, split, exe, args.jobs)
        tag = '_unchecked' if args.domain == 'riff' and not exe else ''
        path = args.out / f"{args.domain}_{result['mode']}_n{args.n}{tag}.json"
        print(json.dumps({k: v for k, v in result.items() if k != 'examples'}), flush=True)
        result['sha256'] = manifest
        path.write_text(json.dumps(result, indent=2) + '\n')
        failed |= bool(result['errors'])
    return int(failed)


if __name__ == '__main__':
    raise SystemExit(main())
