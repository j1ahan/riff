#!/usr/bin/env python3
"""True cardinalities for the oracle join-order baseline (Leis et al. 2015 methodology).

    .venv/bin/python proto/truecard.py [--queries 1a 2b ...] [--budget 300] [--threads 8]

For every JOB query: parse FROM/WHERE (JOB's SQL is regular: `table AS alias`, conjunction of
single-alias filters and `a.x = b.y` join predicates), then count in DuckDB (same data as the
reference database) the rows of every connected alias set S:
    SELECT count(*) FROM <tables of S> WHERE <filters on S> AND <join predicates inside S>
Singletons (L1) and pairs (L2) are always computed; larger sets by increasing size until --budget
sets have been counted (L3, complete when `full` is true). With --singletons only L1 is counted (JOB-Complex, where a pair can
join on a column that is not a key, so that the count of a pair is itself a large join).
With --plan-dir DIR the count of a relation also applies what LingoDB's optimizer adds to that relation in
DIR/q<Q>/optimizer_dbq.mlir: the restrictions pushed into its scan (a join key that must not be NULL, a constant
carried over an equality) and an equality between two of its own columns that a filter enforces. These are predicates
of the relation in the optimizer's query graph that the SQL text does not spell out; without them the count is the
one of the text's own predicates (Leis et al.) and can be far above the cardinality of the node (JOB-Complex). Output proto/truth/job/<q>.json:
    {"aliases": {alias: table}, "card": {"a": n, "a,b": n, ...}, "complete_upto": k, "full": bool}
Keys are alias names sorted and joined by ','; the C++ pass keys LingoDB's query-graph nodes the same way
(the column scope of a base table is the SQL alias).
"""
from __future__ import annotations

import argparse
import itertools
import json
import re
import sys
import time
from pathlib import Path

import duckdb

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ldb  # noqa: E402
import reference  # noqa: E402

OUT_DIR = ldb.ROOT / "proto" / "truth"


def split_top_level(s: str, sep_re: str) -> list[str]:
    """Split on a regex separator at parenthesis depth 0 and outside single quotes."""
    parts, depth, inq, start, i = [], 0, False, 0, 0
    pat = re.compile(sep_re, re.I)
    while i < len(s):
        c = s[i]
        if c == "'":
            inq = not inq
        elif not inq:
            if c == "(":
                depth += 1
            elif c == ")":
                depth -= 1
            elif depth == 0:
                m = pat.match(s, i)
                if m:
                    parts.append(s[start:i])
                    i = m.end()
                    start = i
                    continue
        i += 1
    parts.append(s[start:])
    return [p.strip() for p in parts if p.strip()]


def aliases_in(pred: str) -> set[str]:
    nolit = re.sub(r"'[^']*'", "''", pred)
    return set(re.findall(r"\b([A-Za-z_]\w*)\.\w+", nolit))


def parse(sql: str) -> dict:
    sql = " ".join(sql.strip().rstrip(";").split())
    m = re.search(r"\bFROM\b(.*?)\bWHERE\b(.*)$", sql, re.I | re.S)
    if not m:
        raise ValueError("no FROM/WHERE")
    aliases = {}
    for item in split_top_level(m.group(1), r","):
        mm = re.match(r"(\w+)\s+(?:AS\s+)?(\w+)$", item, re.I)
        if not mm:
            raise ValueError(f"cannot parse FROM item {item!r}")
        aliases[mm.group(2)] = mm.group(1)
    filters: dict[str, list[str]] = {a: [] for a in aliases}
    joins: list[tuple[frozenset, str]] = []
    where = re.sub(r"(\bBETWEEN\s+(?:'[^']*'|\S+)\s+)AND\b", r"\1__AND__", m.group(2), flags=re.I)  # BETWEEN x AND y
    for pred in split_top_level(where, r"\bAND\b"):
        pred = pred.replace("__AND__", "AND")
        als = aliases_in(pred)
        if len(als) == 1:
            filters[als.pop()].append(pred)
        elif len(als) >= 2:
            joins.append((frozenset(als), pred))
        else:
            raise ValueError(f"predicate without alias: {pred!r}")
    return {"aliases": aliases, "filters": filters, "joins": joins}


def connected_sets(aliases: list[str], joins: list[tuple[frozenset, str]], budget: int) -> tuple[list[frozenset], int, bool]:
    """Connected alias sets by increasing size; all singletons and pairs, then sizes until budget."""
    adj = {a: set() for a in aliases}
    for als, _ in joins:
        for a, b in itertools.permutations(als, 2):
            adj[a].add(b)
    level = {frozenset([a]) for a in aliases}
    out = sorted(level, key=lambda s: sorted(s))
    size, full = 1, True
    while level and size < len(aliases):
        nxt = set()
        for s in level:
            for a in s:
                for b in adj[a]:
                    if b not in s:
                        nxt.add(s | {b})
        size += 1
        if size > 2 and len(out) + len(nxt) > budget:
            full = False
            break
        out.extend(sorted(nxt, key=lambda s: sorted(s)))
        level = nxt
    return out, (size if full else size - 1), full


def implied_filters(ir: str, aliases: dict) -> tuple[dict[str, list[str]], list[str]]:
    """Per alias, the single-relation predicates of LingoDB's plan as SQL: the scan's pushed restrictions
    (`col not null`, `col == 'x'`, `col in (...)`, comparisons with a literal) and column equalities inside one
    relation that a filter enforces. -> ({alias: [predicate]}, [restriction texts that were not understood])."""
    import struct_verify as sv
    out: dict[str, list[str]] = {a: [] for a in aliases}
    unknown: list[str] = []
    for line in ir.splitlines():
        m = re.search(r"dbq\.scan\s+\{(.*?)\}\s+strategy", line)
        sc = re.search(r"=> @([\w$]+)::@", line)
        if not m or not sc or sc.group(1) not in out:
            continue
        pd = re.search(r"pushdown = \[(.*?)\], rows", m.group(1))
        for item in re.findall(r'"((?:[^"\\]|\\.)*)"', pd.group(1)) if pd else []:
            mm = re.fullmatch(r"(\w+) (not null|(?:==|!=|<=|>=|<|>) (?:'(?:[^']|'')*'|-?\d+(?:\.\d+)?)|in \((?:'(?:[^']|'')*'|-?\d+(?:\.\d+)?)(?:, (?:'(?:[^']|'')*'|-?\d+(?:\.\d+)?))*\))", item)
            if not mm:
                unknown.append(item)
                continue
            rest = "IS NOT NULL" if mm.group(2) == "not null" else re.sub(r"^==", "=", mm.group(2))
            out[sc.group(1)].append(f"{sc.group(1)}.{mm.group(1)} {rest}")
    for op in sv.parse(ir):
        if op.kind != "filter":
            continue
        for a, b in sv._conjuncts(op.text.splitlines())[0]:
            ma, mb = re.fullmatch(r"@([\w$]+)::@(\w+?)(?:__notnull)?", a), re.fullmatch(r"@([\w$]+)::@(\w+?)(?:__notnull)?", b)
            if ma and mb and ma.group(1) == mb.group(1) and ma.group(1) in out:
                out[ma.group(1)].append(f"{ma.group(1)}.{ma.group(2)} = {mb.group(1)}.{mb.group(2)}")
    return out, unknown


def count_sql(s: frozenset, p: dict) -> str:
    frm = ", ".join(f"{p['aliases'][a]} AS {a}" for a in sorted(s))
    conds = [f for a in s for f in p["filters"][a]] + [pred for als, pred in p["joins"] if als <= s]
    return f"SELECT count(*) FROM {frm}" + (" WHERE " + " AND ".join(conds) if conds else "")


def main(argv) -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", default="job", choices=list(ldb.WORKLOADS))
    ap.add_argument("--queries", nargs="*", default=None)
    ap.add_argument("--budget", type=int, default=300, help="max connected sets per query (singletons+pairs always)")
    ap.add_argument("--threads", type=int, default=8)
    ap.add_argument("--force", action="store_true", help="recompute even if the json exists")
    ap.add_argument("--plan-dir", type=Path, default=None,
                    help="a run directory with q<Q>/optimizer_dbq.mlir: add the predicates the optimizer gives each relation")
    ap.add_argument("--out-dir", type=Path, default=None, help="where the files go (default proto/truth/<workload>)")
    ap.add_argument("--singletons", action="store_true",
                    help="count single relations only (level 1: what proto/oracle_run.py --levels 1 reads); no join is executed")
    args = ap.parse_args(argv)
    ldb.set_workload(args.workload)
    out_dir = args.out_dir or OUT_DIR / args.workload
    out_dir.mkdir(parents=True, exist_ok=True)
    con = duckdb.connect(str(ldb.REF_DB), read_only=True)
    con.execute(f"PRAGMA threads={args.threads}")
    for q in args.queries or ldb.all_queries():
        out = out_dir / f"{q}.json"
        if out.exists() and not args.force:
            print(f"{q}: exists", flush=True)
            continue
        p = parse(ldb.query_path(q).read_text())
        implied, unknown = {}, []
        if args.plan_dir is not None:
            pf = args.plan_dir / f"q{q}" / "optimizer_dbq.mlir"
            if not pf.exists():
                print(f"{q}: no plan in {args.plan_dir}, skipped", flush=True)
                continue
            implied, unknown = implied_filters(pf.read_text(), p["aliases"])
            for a, preds in implied.items():
                p["filters"][a] = p["filters"][a] + [x for x in preds if x not in p["filters"][a]]
        sets, upto, full = connected_sets(list(p["aliases"]), p["joins"], args.budget)
        if args.singletons:
            sets, upto, full = [x for x in sets if len(x) == 1], 1, False
        t0 = time.time()
        card = {}
        for s in sets:
            card[",".join(sorted(s))] = con.execute(reference.for_duckdb(count_sql(s, p))).fetchone()[0]
        rec = {"query": q, "aliases": p["aliases"], "filters": p["filters"],
               "joins": [[sorted(a), pred] for a, pred in p["joins"]], "card": card,
               "complete_upto": upto, "full": full, "n_sets": len(sets), "seconds": round(time.time() - t0, 1)}
        if args.plan_dir is not None:
            rec.update(implied={a: v for a, v in implied.items() if v}, not_understood=unknown, plan=str(args.plan_dir))
            if unknown:
                print(f"{q}: restrictions not understood: {unknown}", flush=True)
        out.write_text(json.dumps(rec, indent=1))
        print(f"{q}: {len(p['aliases'])} relations, {len(sets)} sets (complete up to size {upto}{', full' if full else ''}), {rec['seconds']}s", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
