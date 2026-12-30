#!/usr/bin/env python3
"""Section 6.2, equivalent plan rearrangements on the benchmark queries.

For each of the 288 queries, LingoDB's reference plan (as IR) is the reference plan. A candidate plan is obtained by one
join transformation of proto/birler_space.py (associativity, l-asscom, r-asscom; no exchange of the two inputs of a
join) applied to two adjacent joins, i.e. a `dbq.join` that reads the result of another `dbq.join`. Its equivalence
comes from the rule, whose conditions on join types and predicates birler_space.moves checks; the verifier is asked
only afterwards. Nothing is timed.

Two generators run on every reference plan; a candidate both produce is kept once:
  keyed     (rotations) both joins are hash joins with plain column equalities as keys, no residual predicate, ordinary
            equality on every key, one key for a non-inner join. The key pairs are the predicate terms, so the terms of
            a conjunction may end at different joins (`split`), and all four join types take part.
  whole     (extended) each join keeps its whole condition (keys and residual predicate), its strategy, its index and
            the side of each input; the condition is one edge between the two inputs it reads. The upper join is an
            inner join, the lower one an inner, semi or anti join whose preserved side the upper join reads. An index
            nested-loop join keeps its indexed input. The predicates that move are built from comparisons, Boolean
            connectives, casts and a multiplication (BODY); a plan with any other operation there is left alone.
In both, the lower join has no other reader, the three inputs are distinct, and every column a condition reads is
handed up by exactly one of the three inputs; every other operator of the plan keeps its text. This is a one-step
sample of the equivalent plans, not an enumeration. A query without a pair has no `dbq.join` that reads another one
(joins fused with an aggregation, `groupjoin`, and cross products are other operators and are not counted).

Steps (default: gather generate verify audit), outputs under proto/runs/rearr_bench/:
  gather    inputs/<workload>/<query>.mlir, sources.json   286 reference plans from the mutation runs
                                                           (proto/runs/mutants_<W>_vm/starts.json), JOB-Complex 19 from
                                                           the tuning run, JCC-H 21 from an optimizer snapshot taken
                                                           without executing the query (snap/)
  generate  candidates/<workload>/<query>/<k>.mlir, generated.jsonl, coverage.json
  verify    verdicts.jsonl (lean_gate.Gate.check per pair; `distinct`: the two plans differ in the plan model),
            lower.json (every IR file lowers to relational algebra with dbq-opt)
  execute   execution/<workload>/results.json: a cross-check, not the source of the labels. Each reference plan and
            candidate plan of the chosen pairs runs on LingoDB and is compared with DuckDB's result of the SQL query
            (--exec whole: the pairs of the second generator and the queries of --exec-also; --exec all: every pair)
  audit     summary.json; asserts that a pair changes exactly the two joins, keeps every operator, column and key pair,
            and that its verdict is the reference plan's own when the reference plan is not translatable

    .venv/bin/python -B proto/rearr_bench.py [--steps gather generate verify audit] [--steps execute --exec whole]
"""
import argparse
import hashlib
import json
import re
import subprocess
import sys
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "proto"))
from birler_space import Join, Term, inventory, moves, visible  # noqa: E402

P = ROOT / "proto" / "runs" / "rearr_bench"
W = "tpch10 jcch10 tpcds10 job jobc secedgar".split()
TYPES = dict(inner="I", outer="L", semi="S", anti="A")
SSA = r"%[0-9]+(?:#[0-9]+)?"
HEAD = re.compile(r"^    (%[0-9]+)(?::([0-9]+))? = dbq\.(\w+) (.*)$")
COLUMN = r"@\w+::@\w+"
JOIN = re.compile(r"(inner|semi|anti|outer) (" + SSA + "), (" + SSA + r") +on \[([^\]]+)\] = \[([^\]]+)\] "
                  r"(\(%arg0: !tuples.tuple\)\{)")


# ------------------------------------------------------------------------------------------------------------ gather
def gather() -> None:
    import ldb
    import struct_verify
    sources = {}
    for w in W:
        ldb.set_workload(w)
        queries = set(map(str, ldb.all_queries()))
        starts = ROOT / "proto" / "runs" / f"mutants_{w}_vm" / "starts.json"
        data = json.loads(starts.read_text())
        assert not data.keys() - queries, (w, data.keys() - queries)
        for q in sorted(queries):
            if q in data:
                ir, src = data[q], str(starts.relative_to(ROOT))
            elif (w, q) == ("jobc", "19"):
                f = ROOT / "proto/runs/device/ir2_haiku_jobc_lingo_blind_cf1/q19/optimizer_dbq.mlir"
                ir, src = f.read_text(), str(f.relative_to(ROOT))
            elif (w, q) == ("jcch10", "21"):
                snap = P / "snap"
                snap.mkdir(parents=True, exist_ok=True)
                qopt = snap / "important-snapshot-qopt.mlir"
                if not qopt.exists():       # the optimizer's plan only: LINGODB_EXECUTION_MODE=NONE does not run the query
                    env = ldb._base_env(8, {"LINGODB_SNAPSHOT_PASSES": "true", "LINGODB_SNAPSHOT_LEVEL": "important",
                                            "LINGODB_EXECUTION_MODE": "NONE", "LINGODB_SNAPSHOT_DIR": snap})
                    subprocess.run([ldb.RUN_SQL, ldb.query_path(q), ldb.DB_DIR], env=env, capture_output=True, check=True)
                p = subprocess.run([ldb.DBQ_OPT, "--relalg-to-dbq"], input=ldb.strip_locations(qopt.read_text()),
                                   text=True, capture_output=True, check=True)
                ir, src = struct_verify.dedupe_columns(p.stdout)[0], "optimizer snapshot, LINGODB_EXECUTION_MODE=NONE"
            else:
                raise ValueError((w, q))
            out = P / "inputs" / w
            out.mkdir(parents=True, exist_ok=True)
            (out / f"{q}.mlir").write_text(ir)
            sources[f"{w}/{q}"] = src
    assert len(sources) == 288, len(sources)
    (P / "sources.json").write_text(json.dumps(sources, indent=2))
    print("gather: 288 reference plans", dict(Counter(v.split("/q19/")[0] for v in sources.values())), flush=True)


# ---------------------------------------------------------------------------------------------------------- generate
def parse(txt: str):
    """Lines, the columns each value hands up, how often each value is read, and the joins the generator may move."""
    lines = txt.splitlines(keepends=True)
    by, sites, uses = {}, {}, Counter()
    for i, line in enumerate(lines):
        m = HEAD.match(line)
        if not m:
            continue
        v, n, kind, tail = m.groups()
        args = re.findall(SSA, re.sub(r'"[^"]*"', "", tail))
        uses.update(args)
        cols = set(re.findall(COLUMN + r"(?=\(\{type)", line))
        if kind == "join":
            cols.update(re.findall(COLUMN + r"(?=\(\{type)", lines[i + 2]))
        for arg in args:
            cols.update(by[arg])
        if n:
            for j in range(int(n)):
                by[f"{v}#{j}"] = cols
        else:
            by[v] = cols
        if kind != "join" or n:
            continue
        z = JOIN.fullmatch(tail)
        if not z or lines[i + 1].strip() != "tuples.return":            # a residual predicate
            continue
        k, a, b, x, y, _ = z.groups()
        bottom = lines[i + 2]
        if "strategy = hash build" not in bottom:                       # index nested-loop joins stay where they are
            continue
        left, right = [s.strip() for s in x.split(",")], [s.strip() for s in y.split(",")]
        if len(left) != len(right) or not all(re.fullmatch(COLUMN, s) for s in left + right):
            continue
        if k != "inner" and len(left) != 1:
            continue
        if "nulls_equal = [" + ", ".join("0 : i8" for _ in left) + "]" not in bottom:
            continue
        sites[v] = (i, k, (a, b), list(zip(left, right)), bottom)
    return lines, by, uses, sites


def rotations(txt: str):
    """Every (description, candidate IR) from one transformation of two adjacent joins of `txt`."""
    lines, by, uses, sites = parse(txt)
    for u, (i, k, inp, kys, foot) in sites.items():
        for side, low in enumerate(inp):
            if low not in sites or uses[low] != 1:
                continue
            j, h, ins, kh, foth = sites[low]
            leaves = (*ins, inp[1]) if side == 0 else (inp[0], *ins)
            if len(set(leaves)) != 3:
                continue
            cols = [by[x] for x in leaves]
            pairs = kh + kys

            def owner(name):
                idx = [a for a in range(3) if name in cols[a]]
                return idx[0] if len(idx) == 1 else -1
            if any(owner(a) < 0 or owner(b) < 0 for a, b in pairs):
                continue
            terms = [Term(TYPES[h if t < len(kh) else k], owner(a), owner(b), t) for t, (a, b) in enumerate(pairs)]
            a, b = tuple(terms[:len(kh)]), tuple(terms[len(kh):])
            seed = Join(b, Join(a, 0, 1), 2) if side == 0 else Join(b, 0, Join(a, 1, 2))
            try:
                inv = inventory(seed)
            except ValueError:
                continue
            for rule, c in moves(seed, False):
                assert inv == inventory(c) and visible(c) == visible(seed)
                lower = c.left if isinstance(c.left, Join) else c.right
                assert {lower.left, lower.right} != ({0, 1} if side == 0 else {1, 2})

                # each join keeps its type, its equality pairs, its null flags and its last line
                def emit(t, out, kind, last):
                    assert t.op == TYPES[kind]

                    def name(x):
                        return leaves[x] if isinstance(x, int) else low
                    x, y = [], []
                    for edge in t.terms:
                        a1, b1 = pairs[edge.extra]
                        if not visible(t.left) & (1 << edge.i):
                            assert t.op == "I"
                            a1, b1 = b1, a1
                        x.append(a1)
                        y.append(b1)
                    last = re.sub(r"nulls_equal = \[[^\]]+\]",
                                  "nulls_equal = [" + ", ".join("0 : i8" for _ in x) + "]", last)
                    return (f"    {out} = dbq.join {kind} {name(t.left)}, {name(t.right)}  on [{','.join(x)}] = "
                            f"[{','.join(y)}] (%arg0: !tuples.tuple){{\n      tuples.return\n" + last)
                # both joins go below the definitions of all three inputs; the upper one keeps its SSA name
                cand = "".join(lines[:j] + lines[j + 3:i]) + emit(lower, low, k, foot) + emit(c, u, h, foth) \
                    + "".join(lines[i + 3:])
                assert cand != txt
                yield dict(upper=u, lower=low, rule=rule, kinds=h + k, inputs=leaves,
                           new_inputs=(leaves[lower.left], leaves[lower.right]), split=len(lower.terms) < len(b)), cand


BODY = {"tuples.getcol", "db.compare", "db.constant", "db.cast", "db.and", "db.or", "db.between", "db.mul", "db.oneof"}


def operators(txt: str):
    """Lines, the operators in order, the operator behind each value, and the columns each value hands up."""
    lines = txt.splitlines(keepends=True)
    ops, by, cols = [], {}, {}
    for i, line in enumerate(lines):
        m = HEAD.match(line)
        if not m:
            continue
        v, n, kind, tail = m.groups()
        args = re.findall(SSA, re.sub(r'"[^"]*"', "", tail))
        j = i + 1
        if line.rstrip().endswith("{"):
            while not lines[j].startswith("    }"):
                j += 1
            j += 1
        chunk = "".join(lines[i:j])
        own = set(re.findall(COLUMN + r"(?=\(\{type)", chunk))
        refs = set(re.findall(COLUMN, chunk)) - own
        jk = tail.split()[0] if kind == "join" else None
        hands = set(own)
        if kind == "aggregate":                         # only the keys and the computed columns leave an aggregate
            hands.update(re.findall(COLUMN, tail.split("computes")[0]))
        elif kind == "tmp":                             # the columns of its projection
            hands.update(re.findall(COLUMN, tail))
        elif kind == "fence" and "relalg.union " in chunk:
            pass                                        # a union hands up the columns it defines
        elif kind == "join" and jk in ("semi", "anti"):
            hands |= cols[args[0]]                      # the preserved side only
        else:
            for x in args:
                hands |= cols[x]
        op = dict(id=v, i=i, j=j, kind=kind, jk=jk, args=args, chunk=chunk, refs=refs)
        ops.append(op)
        for k in ([v] if not n else [f"{v}#{k}" for k in range(int(n))]):
            cols[k], by[k] = hands, op
    return lines, ops, by, cols


def extended(txt: str):
    """(number of dbq.join, number of adjacent pairs, [(description, candidate IR)]): the two joins exchange their
    places with their whole conditions."""
    lines, ops, by, cols = operators(txt)
    uses = Counter(a for o in ops for a in o["args"])
    joins = [o for o in ops if o["kind"] == "join"]
    adjacent = [(by[a], hi, d) for hi in joins for d, a in enumerate(hi["args"]) if by[a]["kind"] == "join"]

    def body(o):
        return set(re.findall(r"= ([\w.]+) ", "\n".join(o["chunk"].splitlines()[1:-1])))

    def rewrite(o, v, args):
        old = f"    {o['id']} = dbq.join {o['jk']} " + ", ".join(o["args"])
        assert o["chunk"].startswith(old)
        return f"    {v} = dbq.join {o['jk']} " + ", ".join(args) + o["chunk"][len(old):]
    found = []
    for lo, hi, d in adjacent:
        if hi["jk"] != "inner" or lo["jk"] not in ("inner", "semi", "anti") or uses[lo["id"]] != 1:
            continue
        if (body(lo) | body(hi)) - BODY:
            continue
        outer = hi["args"][1 - d]
        leaves = lo["args"] + [outer] if d == 0 else [outer] + lo["args"]
        if len(set(leaves)) != 3:
            continue

        def endpoints(o):                           # the inputs whose columns the condition reads
            at = set()
            for k in o["refs"]:
                owners = [t for t in leaves if k in cols[t]]
                if len(owners) != 1:
                    return set()
                at.update(owners)
            return at
        if endpoints(lo) != set(lo["args"]):
            continue
        moved = endpoints(hi)
        if len(moved) != 2 or outer not in moved:
            continue
        hub = next(iter(moved - {outer}))
        if lo["jk"] != "inner" and (d != 0 or hub != lo["args"][0]):
            continue
        p, q = map(leaves.index, lo["args"])
        x, y = (leaves.index(hub), leaves.index(outer)) if d == 0 else (leaves.index(outer), leaves.index(hub))
        below = Join((Term(TYPES[lo["jk"]], p, q, 0),), p, q)
        seed = Join((Term("I", x, y, 1),), below if d == 0 else x, y if d == 0 else below)
        newlo = [leaves[x], leaves[y]]
        newhi = [lo["id"] if a == hub else a for a in lo["args"]]
        rules = []
        for rule, c in moves(seed, False):
            child = c.left if isinstance(c.left, Join) else c.right
            if (child.left, child.right) != (x, y):
                continue
            if [lo["id"] if isinstance(a, Join) else leaves[a] for a in (c.left, c.right)] != newhi:
                continue
            assert c.op == TYPES[lo["jk"]] and child.op == "I"
            rules.append(rule)
        if not rules:
            continue
        assert hi["refs"] <= cols[hub] | cols[outer] and lo["refs"] <= cols[lo["args"][0]] | cols[lo["args"][1]]
        if any("strategy = index_nl" in o["chunk"] and (args[0] != o["args"][0] or "virtual" not in by[args[0]]["chunk"])
               for o, args in ((hi, newlo), (lo, newhi))):      # the indexed input stays the same index scan
            continue
        cand = "".join(lines[:lo["i"]] + lines[lo["j"]:hi["i"]]) + rewrite(hi, lo["id"], newlo) \
            + rewrite(lo, hi["id"], newhi) + "".join(lines[hi["j"]:])
        _, ops2, _, cols2 = operators(cand)
        rest = lambda xs: sorted((a["id"], a["chunk"]) for a in xs if a["id"] not in (lo["id"], hi["id"]))  # noqa: E731
        assert rest(ops) == rest(ops2) and cols[hi["id"]] == cols2[hi["id"]]
        assert set(newlo) != set(lo["args"]) and set(newlo + newhi) == set(lo["args"] + hi["args"])
        strategy = lambda o: re.search(r"strategy = (\w+)", o["chunk"]).group(1)                           # noqa: E731
        found.append((dict(upper=hi["id"], lower=lo["id"], rule=rules[0], kinds=lo["jk"] + hi["jk"], inputs=tuple(leaves),
                           new_inputs=tuple(newlo), split=False, strategies=[strategy(lo), strategy(hi)],
                           residual=sorted(body(lo) | body(hi))), cand))
    return len(joins), len(adjacent), found


def generate() -> None:
    records, cov = [], []
    for w in W:
        for path in sorted((P / "inputs" / w).glob("*.mlir")):
            txt, q, seen, moved = path.read_text(), path.stem, set(), set()
            joins, adjacent, whole = extended(txt)
            for gen, pairs in (("keyed", rotations(txt)), ("whole", whole)):
                for meta, cand in pairs:
                    key = hashlib.sha256(cand.encode()).hexdigest()
                    same = (meta["lower"], meta["upper"], frozenset(meta["new_inputs"]))   # the same two joins and inputs
                    if key in seen or (gen == "whole" and same in moved):
                        continue
                    seen.add(key)
                    moved.add(same)
                    dest = P / "candidates" / w / q / f"{len(seen)}.mlir"
                    dest.parent.mkdir(parents=True, exist_ok=True)
                    dest.write_text(cand)
                    records.append(dict(w=w, q=q, source=str(path.relative_to(P)), candidate=str(dest.relative_to(P)),
                                        sha256=key, generator=gen, **meta))
            cov.append(dict(w=w, q=q, n=len(seen), joins=joins, adjacent=adjacent))
    assert len(cov) == 288, len(cov)
    (P / "generated.jsonl").write_text("".join(json.dumps(r) + "\n" for r in records))
    (P / "coverage.json").write_text(json.dumps(cov, indent=2))
    print("generate:", len(records), "pairs from", sum(c["n"] > 0 for c in cov), "queries",
          dict(Counter(r["generator"] for r in records)), dict(Counter(r["kinds"] for r in records)),
          dict(Counter(r["rule"] for r in records)), flush=True)


# ------------------------------------------------------------------------------------------------------------ verify
def records() -> list:
    return [json.loads(x) for x in (P / "generated.jsonl").read_text().splitlines()]


def verify() -> None:
    from lean_gate import Gate, translate
    gate, verdicts = Gate(), []
    for r in records():
        x, y = (P / r["source"]).read_text(), (P / r["candidate"]).read_text()
        ok, why = gate.check(x, y)
        verdicts.append(dict(**r, ok=ok, reason=why, distinct=translate(x) != translate(y) if ok else None))
    gate.close()
    (P / "verdicts.jsonl").write_text("".join(json.dumps(r) + "\n" for r in verdicts))
    print("verify:", Counter((r["reason"][:60], r["distinct"]) for r in verdicts).most_common(5), flush=True)
    dbq_opt = ROOT / "lingo-db/build/lingodb-release/dbq-opt"
    if not dbq_opt.exists():       # the verdicts need only the verifier; lowering every file needs LingoDB's build
        print("verify: dbq-opt is not built, lower.json is left as it is", flush=True)
        return

    def lower(f):
        p = subprocess.run([dbq_opt, "--dbq-to-relalg", P / f, "-o", "/dev/null"], capture_output=True, timeout=15)
        return f, p.returncode, p.stderr.decode(errors="replace")[:290]
    files = sorted(str(f.relative_to(P)) for f in (P / "inputs").glob("*/*.mlir")) + [r["candidate"] for r in verdicts]
    with ThreadPoolExecutor(4) as pool:
        out = list(pool.map(lower, files))
    (P / "lower.json").write_text(json.dumps(out))
    print("verify: lowered to relational algebra", len(out), dict(Counter(v for _, v, _ in out)), flush=True)


# ----------------------------------------------------------------------------------------------------------- execute
def chosen(v: list, what: str, also: list) -> list:
    return [r for r in v if what == "all" or r["generator"] == "whole" or f"{r['w']}/{r['q']}" in also]


def execute(what: str, also: list, timeout: int) -> None:
    """Run the reference plan and the candidate plans of the chosen pairs on LingoDB; compare with DuckDB's result."""
    import duckdb
    import pyarrow as pa
    import ldb
    import reference
    v = [json.loads(x) for x in (P / "verdicts.jsonl").read_text().splitlines()]
    todo = chosen(v, what, also)

    def rows(srv, path, where):
        if where.exists():
            where.unlink()
        res = srv.run_file(path, print_result=False, result_arrow=where, timeout=timeout)
        if not res.ok or not where.exists():
            raise RuntimeError(res.stderr or res.stats)
        with pa.ipc.open_file(str(where)) as f:
            tab = f.read_all()
        fix = lambda x: x.decode("utf-8", "replace").rstrip("\x00") if isinstance(x, (bytes, bytearray)) else x  # noqa: E731
        return [tuple(map(fix, row)) for row in zip(*(c.to_pylist() for c in tab.columns))]
    for w in W:
        group = {}
        for r in todo:
            if r["w"] == w:
                group.setdefault(r["q"], []).append(r)
        if not group:
            continue
        ldb.set_workload(w)
        d = P / "execution" / w
        d.mkdir(parents=True, exist_ok=True)
        done = json.loads((d / "results.json").read_text()) if (d / "results.json").exists() else []
        have = {(x["query"], x["plan"]) for x in done if "error" not in x}
        done = [x for x in done if "error" not in x]
        for q, pairs in sorted(group.items()):
            plans = [("ref", P / pairs[0]["source"])] + [(Path(r["candidate"]).stem, P / r["candidate"]) for r in pairs]
            if all((q, tag) in have for tag, _ in plans):
                continue
            sql = ldb.query_path(q).read_text()
            with duckdb.connect(str(ldb.REF_DB), read_only=True) as db:
                db.execute("SET threads=4")
                db.execute("SET memory_limit='8GB'")
                db.execute(f"SET temp_directory='{d}/tmp'")
                cur = db.execute(reference.for_duckdb(sql))
                names = [a[0] for a in cur.description]
                truth = cur.fetchall()

            def same(a, b):
                return reference.compare(a, b, reference.has_order_by(sql), printed=False,
                                         order_keys=reference.order_keys(sql, names))
            ref = None
            done = [x for x in done if x["query"] != q]
            with ldb.Server(parallelism=8, log=d / "ldb.log") as srv:
                for tag, path in plans:
                    rec = dict(query=q, plan=tag, truth_rows=len(truth))
                    try:
                        got = rows(srv, path, d / f"{q}-{tag}.arrow")
                        ref = got if tag == "ref" else ref
                        eq, msg = same(got, truth)
                        rec.update(rows=len(got), match_sql=eq, message=msg,
                                   match_ref=same(got, ref)[0] if ref is not None else None,
                                   same_bag=Counter(got) == Counter(ref) if ref is not None else None)
                    except Exception as e:  # noqa: BLE001  (a failure is a result here, recorded and reported)
                        rec.update(error=str(e)[-350:])
                    done.append(rec)
                    (d / "results.json").write_text(json.dumps(done, indent=2))
                    print("execute:", w, rec, flush=True)


def executed(v: list) -> dict:
    """What the execute step has recorded so far, per pair of verdicts.jsonl."""
    out = Counter()
    for w in W:
        f = P / "execution" / w / "results.json"
        got = {(x["query"], x["plan"]): x for x in json.loads(f.read_text())} if f.exists() else {}
        for r in v:
            if r["w"] != w:
                continue
            x, ref = got.get((r["q"], Path(r["candidate"]).stem)), got.get((r["q"], "ref"))
            if x is None:
                continue
            if ref is None or "error" in ref or "error" in x:       # a plan that did not finish (time limit) or failed
                out["pairs with a plan that did not complete"] += 1
                continue
            ok = x["match_sql"] and ref["match_sql"] and x["match_ref"] and x["same_bag"]
            out["pairs executed"] += 1
            out["pairs executed: both plans return DuckDB's result" if ok else "pairs executed: NOT matching"] += 1
            out[f"{r['generator']} pairs executed"] += 1
    return dict(out)


# ------------------------------------------------------------------------------------------------------------- audit
def audit() -> None:
    import struct_verify as sv
    from lean_gate import Gate
    cov = json.loads((P / "coverage.json").read_text())
    gen = records()
    v = [json.loads(x) for x in (P / "verdicts.jsonl").read_text().splitlines()]
    assert len(gen) == len(v) and all(all(r[k] == val for k, val in x.items()) for r, x in zip(v, gen))
    assert all(e == 0 for _, e, _ in json.loads((P / "lower.json").read_text()))

    def names(t):
        return Counter(re.findall(r"(?:dbq\.\w+|@\w+::@\w+)", t))

    def keys(ops):
        c = Counter()
        for o in ops:
            if o.join_kind and o.keys:
                for x, y in zip(*o.keys):
                    if o.join_kind == "inner":
                        x, y = sorted((x, y))
                    c[o.join_kind, x, y] += 1
        return c
    gate, selfs, skips = Gate(), {}, Counter()
    for r in cov:                                   # each reference plan against itself, and why a query has no pair
        s = (P / "inputs" / r["w"] / f"{r['q']}.mlir").read_text()
        selfs[r["w"], r["q"]] = r["self"], r["self_reason"] = gate.check(s, s)
        if not r["n"]:
            r["skip"] = ("no dbq.join" if r["joins"] == 0 else "one dbq.join" if r["joins"] == 1 else
                         "no dbq.join reads another one" if not r["adjacent"] else "adjacent joins, no pair")
            skips[r["skip"]] += 1
    gate.close()
    seen = set()
    for r in v:
        s, c = (P / r["source"]).read_text(), (P / r["candidate"]).read_text()
        assert hashlib.sha256(c.encode()).hexdigest() == r["sha256"]
        assert selfs[r["w"], r["q"]][0] == r["ok"], r          # a pair is refused only where its reference plan is
        assert names(s) == names(c)
        so, co = sv.parse(s), sv.parse(c)
        assert keys(so) == keys(co)
        assert [o.text for o in so if o.kind != "join"] == [o.text for o in co if o.kind != "join"]
        old = {o.results[0]: o for o in so if o.kind == "join"}
        new = {o.results[0]: o for o in co if o.kind == "join"}
        assert {k for k in old if old[k].text != new[k].text} == {r["upper"], r["lower"]}
        assert set(old[r["lower"]].operands) != set(new[r["lower"]].operands)
        assert set(old[r["lower"]].operands + old[r["upper"]].operands) == \
            set(new[r["lower"]].operands + new[r["upper"]].operands)
        key = (r["w"], r["q"], r["lower"], r["upper"], tuple(sorted(r["new_inputs"])))
        assert key not in seen
        seen.add(key)
        assert not r["ok"] or r["distinct"]

    def row(w):
        rows = [r for r in cov if w in ("all", r["w"])]
        pairs = [r for r in v if w in ("all", r["w"])]
        other = [r for r in pairs if r["kinds"] != "innerinner"]
        return dict(workload=w, queries=len(rows), with_pairs=sum(x["n"] > 0 for x in rows), pairs=len(pairs),
                    join_pairs=len({(r["w"], r["q"], r["upper"], r["lower"]) for r in pairs}),
                    accepted=sum(r["ok"] for r in pairs),
                    reference_not_translatable=sum(r["reason"].startswith("start plan not translatable:") for r in pairs),
                    other_rejections=sum(not r["ok"] and not r["reason"].startswith("start plan not translatable:")
                                         for r in pairs),
                    non_inner=len(other), non_inner_queries=len({(r["w"], r["q"]) for r in other}),
                    split=sum(r["split"] for r in pairs), with_adjacent_joins=sum(x["adjacent"] > 0 for x in rows),
                    keyed=sum(r["generator"] == "keyed" for r in pairs), whole=sum(r["generator"] == "whole" for r in pairs),
                    whole_with_residual=sum(bool(r.get("residual")) for r in pairs))
    out = dict(totals=[row(w) for w in W + ["all"]], skip=dict(skips),
               reference_not_translatable=sorted(f"{w}/{q}" for (w, q), (ok, _) in selfs.items() if not ok),
               kinds=dict(Counter(r["kinds"] for r in v)), rules=dict(Counter(r["rule"] for r in v)),
               strategies=dict(Counter("/".join(r["strategies"]) for r in v if r["generator"] == "whole")),
               executed=executed(v), queries=cov)
    (P / "summary.json").write_text(json.dumps(out, indent=2))
    for z in out["totals"]:
        print("audit:", z, flush=True)
    print("audit: no pair", dict(skips), "| reference plan not translatable", out["reference_not_translatable"], flush=True)


STEPS = dict(gather=gather, generate=generate, verify=verify, execute=None, audit=audit)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--steps", nargs="+", choices=list(STEPS), default=["gather", "generate", "verify", "audit"])
    ap.add_argument("--exec", choices=("whole", "all"), default="whole", help="execute: which pairs")
    ap.add_argument("--exec-also", nargs="*", default=["tpch10/21", "jcch10/21"], help="execute: also these queries' pairs")
    ap.add_argument("--timeout", type=int, default=900, help="execute: seconds per plan")
    a = ap.parse_args()
    P.mkdir(parents=True, exist_ok=True)
    for s in a.steps:
        execute(a.exec, a.exec_also, a.timeout) if s == "execute" else STEPS[s]()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
