#!/usr/bin/env python3
"""Soundness fuzzing of the decision space: random decision patches, every one checked, executed and compared.

The claim under test: a decision patch (proto/patch.py) can change how a plan runs, not what it returns. The LLM
loops support it only as far as an LLM is careful. Here the searcher is a random generator that draws directives
of every kind the patch language has, with every value it accepts, on every operator - including the operators
where a directive makes no sense - and several per patch. Every patch must end in exactly one of

  rejected:patch      proto/patch.py refuses a directive (not a decision, value outside its enumeration, bad tree)
  rejected:dialect    dbq-opt does not parse the patched module (the dialect's own verifier)
  rejected:verifier   struct_verify finds a semantic difference from the start plan
  rejected:cut        dbq-device-cut refuses the placement (the device rules, checked before execution)
  failed:oom          the device engine stops: the plan does not fit the device-memory budget
  failed:unsupported  the device engine stops: an operator or expression it does not execute
  failed:timeout      slower than --timeout seconds (a random join tree, a nested-loop join)
  failed:memory       more than --mem-gb of memory (a random join tree with an intermediate of billions of rows)
  failed:error        any other error of the execution           <- a defect of the system, listed in the summary
  failed:crash        the server process died                    <- a defect of the system, listed in the summary
  same                the patch changes nothing (every directive already holds)
  correct             executed, result equal to DuckDB's
  WRONG               executed, result differs from DuckDB's     <- the claim fails; must stay at 0

--no-verifier executes the patches struct_verify rejects as well: the summary then says how those end (the wrong
results and server crashes the verifier stands in front of).

    python proto/fuzz_decisions.py --workload tpch --n 40 --profile cpu [--tag sf1_cpu]
    python proto/fuzz_decisions.py --workload tpch10 --plans proto/runs/device/local_tpch10 --n 40 --profile device \
        [--vram-budget-mb 800] [--hostile 0.15] [--seed 1] [--queries ...] [--timeout 30] [--resume]

Profiles: `cpu` = join tree, build side, restriction order, key order, filter order, join / top-k strategy,
nulls_equal, workers, string_predicates; `device` = those plus placement (whole subtrees, single operators, removal),
residency of a table, and the kernel decisions on any operator. A fraction --hostile of the directives is
malformed on purpose (unknown names, values outside the enumerations, attributes that are not decisions, a tree
that drops or repeats a leaf): they must be rejected before anything runs.
Start plan per query: --plans DIR (q<q>/optimizer_dbq.mlir) or the workload's recorded optimizer plan; with the
`device` profile half of the patches start from the fully marked plan (mark_all) so that kernel decisions land
on device operators. Times are of one execution and are not a measurement.

Output: proto/runs/fuzz_<tag>/{cases.jsonl, summary.md, summary.json, bad/<n>.{mlir,patch}} (bad: WRONG, crash, error).
"""
from __future__ import annotations

import argparse
import json
import os
import random
import re
import subprocess
import sys
import tempfile
import threading
import time
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import dbir_loop  # noqa: E402
import ldb  # noqa: E402
import patch as pt  # noqa: E402
import reference  # noqa: E402
import struct_verify as sv  # noqa: E402
from device import mark  # noqa: E402
from device.native import Native, arrow_rows, load_plan  # noqa: E402
from oracle_tree import connectivity, largest_cluster  # noqa: E402
from random_search import sample_build, sample_pushdown, sample_tree  # noqa: E402

RUNS = Path(__file__).resolve().parent / "runs"
JOIN_STRATEGIES = ["hash", "index_nl", "nested_loop", "domain_position", "csr"]
TOPK_STRATEGIES = ["heap", "sort_limit"]


# ---- samplers: (ir, rng) -> directive line, or None when the plan offers nothing of that kind ----
def _ops(ir: str, *kinds: str):
    return [op for op in sv.parse(ir) if op.results and (not kinds or op.kind in kinds)]


def sample_keys(ir, rng):
    js = [op for op in _ops(ir, "join") if op.keys and len(op.keys[0]) >= 2]
    if not js:
        return None
    op = rng.choice(js)
    order = list(range(1, len(op.keys[0]) + 1))
    rng.shuffle(order)
    return f"keys {op.results[0]} [{', '.join(map(str, order))}]"


def sample_swap(ir, rng):
    ops = _ops(ir)
    by = {op.results[0]: op for op in ops}
    pairs = [(by[op.operands[0]].results[0], op.results[0]) for op in ops
             if op.kind == "filter" and op.operands and op.operands[0] in by and by[op.operands[0]].kind == "filter"]
    if not pairs:
        return None
    a, b = rng.choice(pairs)
    return f"swap {a} {b}"


def sample_join_strategy(ir, rng):
    js = _ops(ir, "join")
    if not js:
        return None
    return f"set {rng.choice(js).results[0]} strategy = {rng.choices(JOIN_STRATEGIES, weights=[4, 2, 1, 1, 1])[0]}"


def sample_index_nl(ir, rng):
    """A join turned into an index nested-loop join over the primary-key index of some table of the plan - the
    right one or not: `index` and `table` are free strings in the patch language."""
    js = [op for op in _ops(ir, "join") if op.keys and op.keys[0]]
    ts = _tables(ir)
    if not js or not ts:
        return None
    j, t = rng.choice(js).results[0], rng.choice(ts).lstrip("@")
    return f'set {j} strategy = index_nl\nset {j} index = "{t}.pk"\nset {j} table = "{t}"' + (f"\nset {j} build = {rng.choice(['left', 'right'])}" if rng.random() < 0.5 else "")


def sample_index_probe(ir, rng):
    """New index nested-loop joins the way an edit writes them: the largest cluster of inner joins re-associated at
    random (a `tree`), and where a base-table scan meets the rest, that join made an index join with the scan as
    its left operand, over the index the table declares (`<table>.pk` without a declaration). Some are right (an
    unrestricted scan joined on exactly the index's columns), most are near misses: a scan with a pushed-down
    restriction, a join on other columns or on part of the key, and (one time in six) the index of another table."""
    found = largest_cluster(ir)
    if found is None or len(found[1]) < 2:
        return None
    root, leaves, cluster, defs = found
    avail, links = connectivity(leaves, cluster, defs)
    declared = sv.declared_indexes(sv.parse(ir))
    table_of = {}
    for v in leaves:
        m = re.search(r'table_identifier = "(\w+)"', defs[v].text.splitlines()[0]) if v in defs and defs[v].kind == "scan" else None
        if m:
            table_of[v] = m.group(1)
    if not table_of:
        return None
    comps = [(v, set(avail[v])) for v in leaves]
    made = 0

    def fits(leaf: str, other: set[str]) -> bool:
        """The scan is unrestricted and what joins it to `other` is exactly the key of one of its table's indexes."""
        head = defs[leaf].text.splitlines()[0]
        if "pushdown = [" in head:
            return False
        base = {attr: col for col, attr in sv._SCAN_COLUMN.findall(head)}
        mine = [sorted({base.get(c, "?") for c in l & avail[leaf]}) for l in links if (l & avail[leaf]) and (l & other)]
        cols = sorted(c for m in mine for c in m)
        return bool(mine) and all(len(m) == 1 for m in mine) and any(sorted(k) == cols for k in declared.get(table_of[leaf], {}).values())

    aim = rng.random() < 0.5
    while len(comps) > 1:
        pairs = [(i, j) for i in range(len(comps)) for j in range(i + 1, len(comps))
                 if any((l & comps[i][1]) and (l & comps[j][1]) for l in links)]
        if not pairs:
            return None
        # prefer a pair with a scan leaf while no index join was made
        scan_pairs = [(i, j) for i, j in pairs if comps[i][0] in table_of or comps[j][0] in table_of]
        good = [(i, j) for i, j in scan_pairs if (comps[i][0] in table_of and fits(comps[i][0], comps[j][1])) or (comps[j][0] in table_of and fits(comps[j][0], comps[i][1]))]
        if aim and good and made == 0:
            i, j = rng.choice(good)
            if not (comps[i][0] in table_of and fits(comps[i][0], comps[j][1])):
                i, j = j, i
            a, b = comps[i], comps[j]
            names = sorted(k for k, v in declared[table_of[a[0]]].items())
            merged = (f'({a[0]} {b[0]} : strategy = index_nl index = "{rng.choice(names)}" table = "{table_of[a[0]]}")', a[1] | b[1])
            made += 1
            comps = [c for k, c in enumerate(comps) if k not in (i, j)] + [merged]
            continue
        i, j = rng.choice(scan_pairs if scan_pairs and made == 0 and rng.random() < 0.8 else pairs)
        a, b = comps[i], comps[j]
        if b[0] in table_of and (a[0] not in table_of or rng.random() < 0.5):
            a, b = b, a
        if a[0] in table_of and made < 2 and rng.random() < (0.9 if made == 0 else 0.3):
            tab = table_of[a[0]] if rng.random() < 5 / 6 else rng.choice(sorted(set(table_of.values())))
            names = sorted(declared.get(tab, {})) or [f"{tab}.pk"]
            merged = (f'({a[0]} {b[0]} : strategy = index_nl index = "{rng.choice(names)}" table = "{tab}")', a[1] | b[1])
            made += 1
        else:
            if rng.random() < 0.5:
                a, b = b, a
            merged = (f"({a[0]} {b[0]} : build = {rng.choice(('left', 'right'))})", a[1] | b[1])
        comps = [c for k, c in enumerate(comps) if k not in (i, j)] + [merged]
    return f"tree {root} = {comps[0][0]}" if made else None


def sample_topk_strategy(ir, rng):
    ts = _ops(ir, "topk")
    return f"set {rng.choice(ts).results[0]} strategy = {rng.choice(TOPK_STRATEGIES)}" if ts else None


def sample_nulls_equal(ir, rng):
    js = [op for op in _ops(ir, "join", "groupjoin") if op.keys and op.keys[0]]
    if not js:
        return None
    op = rng.choice(js)
    if rng.random() < 0.3:
        return f"unset {op.results[0]} nulls_equal"
    return f"set {op.results[0]} nulls_equal = [{', '.join(str(rng.randint(0, 1)) for _ in op.keys[0])}]"


def sample_workers(ir, rng):
    return f"set result workers = {rng.choice([1, 2, 4, 8, 16])}"


def _tables(ir):
    return re.findall(r"^\s*dbq\.table (@\w+)", ir, re.M)


def sample_string_predicates(ir, rng):
    ts = _tables(ir)
    return f'set {rng.choice(ts)} string_predicates = "{rng.choice(sorted(sv.DECISION_ENUMS["string_predicates"]))}"' if ts else None


def sample_residency(ir, rng):
    ts = _tables(ir)
    return f'set {rng.choice(ts)} residency = "{rng.choice(sorted(sv.DECISION_ENUMS["residency"]))}"' if ts else None


def sample_mark_subtree(ir, rng):
    """A whole subtree on the device: one directive per operator below a random root."""
    info = [(res, operands) for _, res, op, operands in mark.top_level_ops(ir) if op != "result"]
    if not info:
        return None
    below = dict(info)
    sel, stack = [], [rng.choice(info)[0]]
    while stack:
        r = stack.pop()
        if r in sel or r not in below:
            continue
        sel.append(r)
        stack.extend(below[r])
    return "\n".join(f'set {r} device = "gpu"' for r in sel)


def sample_mark_one(ir, rng):
    ops = _ops(ir)
    return f'set {rng.choice(ops).results[0]} device = "gpu"' if ops else None


def sample_unmark(ir, rng):
    ms = [op for op in _ops(ir) if 'device = "gpu"' in op.text]
    return f"unset {rng.choice(ms).results[0]} device" if ms else None


def sample_kernel(ir, rng):
    ops = _ops(ir)
    marked = [op for op in ops if 'device = "gpu"' in op.text]
    pool = marked if marked and rng.random() < 0.8 else ops
    if not pool:
        return None
    op = rng.choice(pool)
    key = rng.choice(["gpu_exec", "agg_strategy", "block_threads", "sm_blocks", "probe_filter"])
    if rng.random() < 0.15:
        return f"unset {op.results[0]} {key}"
    val = rng.choice(sorted(sv.DECISION_ENUMS[key]))
    return f"set {op.results[0]} {key} = " + (val if key in ("block_threads", "sm_blocks") else f'"{val}"')


def sample_hostile(ir, rng):
    """A directive that must not get through: it names nothing, leaves an enumeration, or is not a decision."""
    ops = _ops(ir)
    if not ops:
        return None
    op = rng.choice(ops)
    n = op.results[0]
    ts = _tables(ir) or ["@nosuch"]
    choices = [
        f"set {n} rows = 1.0",                                   # an estimate, not a decision
        f"set {n} behavior = outer",                             # semantics of a groupjoin
        f"set {n} kind = semi",
        f'set {n} device = "fpga"',
        f'set {n} agg_strategy = "radix"',
        f"set {n} block_threads = 100",
        f"set {n} sm_blocks = 3",
        f'set {n} gpu_exec = "interpreted"',
        f'set {n} probe_filter = "bloom"',
        f"set {n} build = both",
        f"set {n} strategy = merge",
        f"set %9999 build = left",
        f'set {rng.choice(ts)} residency = "disk"',
        f'set @nosuch residency = "vram"',
        f"set {n} workers = 4",
        f"set result workers = 0",
        f"pushdown {n} [1, 1]",
        f"keys {n} [3, 2, 1, 9]",
        f"swap {n} {rng.choice(ops).results[0]}",
        f"unset {n} rows",
        f"drop {n}",
    ]
    t = sample_tree(ir, rng)
    if t:   # a tree that drops its last leaf, or repeats one
        leaves = re.findall(r"%[\w#]+", t.split("=", 1)[1])
        if len(leaves) >= 3:
            choices.append(re.sub(rf"\s*{re.escape(leaves[-1])}(?![\w#])", " " + leaves[0], t, count=1))
            choices.append(t.rsplit(")", 1)[0])                  # unbalanced
    return rng.choice(choices)


CPU = [("tree", sample_tree, 3), ("pushdown", sample_pushdown, 3), ("build", sample_build, 3), ("keys", sample_keys, 1),
       ("swap", sample_swap, 1), ("join_strategy", sample_join_strategy, 1), ("index_nl", sample_index_nl, 1), ("index_probe", sample_index_probe, 1), ("topk_strategy", sample_topk_strategy, 0.5),
       ("nulls_equal", sample_nulls_equal, 0.3), ("workers", sample_workers, 0.5), ("string_predicates", sample_string_predicates, 0.5)]
DEVICE = CPU + [("mark_subtree", sample_mark_subtree, 4), ("mark_one", sample_mark_one, 2), ("unmark", sample_unmark, 2),
                ("residency", sample_residency, 3), ("kernel", sample_kernel, 5)]


def random_patch(ir: str, rng: random.Random, samplers, hostile: float) -> tuple[str, list[str]]:
    """-> (patch text, the kinds drawn)."""
    lines, kinds = [], []
    n = min(6, 1 + int(rng.expovariate(0.7)))
    for _ in range(n):
        if rng.random() < hostile:
            kind, fn = "hostile", sample_hostile
        else:
            kind, fn, _ = rng.choices(samplers, weights=[w for _, _, w in samplers])[0]
        d = fn(ir, rng)
        if d is None or (kind in ("tree", "index_probe") and ("tree" in kinds or "index_probe" in kinds)):
            continue
        lines.append(d)
        kinds.append(kind)
    return "\n".join(lines), kinds


# ---- one case ----
FULL = [False]          # --full: compare every row of a result (written as an Arrow file), not the printed window
NO_VERIFIER = [False]   # --no-verifier: execute what struct_verify rejects (the ablation of the verifier)
MEM_GB = [10.0]   # anonymous memory of an executing process above which it is killed (--mem-gb)


def _anon_gb(pid: int) -> float:
    try:
        for line in open(f"/proc/{pid}/status"):
            if line.startswith("RssAnon:"):
                return int(line.split()[1]) / 2**20
    except OSError:
        pass
    return 0.0


class MemGuard:
    """Kills the executing process when its anonymous memory passes MEM_GB: a random join tree can produce an
    intermediate of billions of rows, and the kernel's OOM killer would otherwise pick a victim on its own."""

    def __init__(self, get_pid):
        self.get_pid, self.tripped, self._stop = get_pid, False, threading.Event()

    def __enter__(self):
        def watch():
            while not self._stop.wait(0.2):
                pid = self.get_pid()
                if pid and _anon_gb(pid) > MEM_GB[0]:
                    self.tripped = True
                    try:
                        os.kill(pid, 9)
                    except OSError:
                        pass
        self._t = threading.Thread(target=watch, daemon=True)
        self._t.start()
        return self

    def __exit__(self, *a):
        self._stop.set()
        self._t.join()


def _guarded_run(cmd, env, cwd=None, timeout=600):
    """ldb._run with the memory guard and the fuzzer's timeout (plans with a `workers` decision run in a process of their own)."""
    p = subprocess.Popen(cmd, env=env, cwd=cwd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    with MemGuard(lambda: p.pid if p.poll() is None else None) as g:
        try:
            out, err = p.communicate(timeout=_RUN_TIMEOUT[0] or timeout)
        except subprocess.TimeoutExpired:
            p.kill()
            p.communicate()
            raise
    if g.tripped:
        return ldb.RunResult(ok=False, rows=[], columns=[], timing={}, stdout="", stderr="memory limit", returncode=-9)
    columns, rows, timing = ldb._parse_output(out)
    ok = p.returncode == 0 and "error" not in err.lower()[:2000] and bool(timing)
    return ldb.RunResult(ok=ok, rows=rows, columns=columns, timing=timing, stdout=out, stderr=err, returncode=p.returncode)


_RUN_TIMEOUT: list[float | None] = [None]
ldb._run = _guarded_run


def execute(nat: Native, par: str, ir: str, ref, ordered, okeys, timeout: float) -> tuple[str, str, float | None]:
    gpu = 'device = "gpu"' in ir
    workers = dbir_loop.plan_workers(ir)
    t0 = time.time()
    if not gpu and workers and str(workers) != str(par):   # the plan's own worker count: a process of its own
        _RUN_TIMEOUT[0] = timeout + 15                     # (it loads the database first)
        try:
            r = ldb.run_mlir(ir, skip_optimizer=True, parallelism=workers)
        except subprocess.TimeoutExpired:
            return "failed:timeout", "run-mlir timeout", None
        finally:
            _RUN_TIMEOUT[0] = None
        if not r.ok:
            if r.stderr == "memory limit":
                return "failed:memory", f"more than {MEM_GB[0]:.0f} GB", None
            return "failed:error", (r.stderr or r.stdout)[-400:], None
        ms = r.exec_ms
    else:
        try:
            nat.prepare(ir)
        except (RuntimeError, NotImplementedError) as e:
            return "rejected:cut", str(e)[-400:], None
        fp = Path(tempfile.gettempdir()) / f"fuzz_{os.getpid()}.arrow" if FULL[0] else None
        with MemGuard(lambda: nat.server.proc.pid if nat.server.proc is not None and nat.server.proc.poll() is None else None) as g:
            r = nat.server.run(ir, timeout=timeout, **({"result_arrow": fp, "print_result": False} if fp else {}))
        if fp is not None and r.stats and r.stats.get("ok"):   # --full: every row of the result, not the printed window
            r.ok = True
        if not r.ok:
            err = str((r.stats or {}).get("error") or r.stderr or "")
            if g.tripped:
                return "failed:memory", f"more than {MEM_GB[0]:.0f} GB", None
            if "died or timed out" in err or r.returncode == -1:
                return ("failed:timeout" if time.time() - t0 >= timeout - 1 else "failed:crash"), (r.stderr or err)[-600:], None
            if "out of memory" in err:
                return "failed:oom", err[-300:], None
            if (r.stats or {}).get("unsupported") or "unsupported" in err or "not supported" in err:
                return "failed:unsupported", err[-300:], None
            return "failed:error", err[-600:], None
        ms = ldb.total_ms(r)
        if fp is not None:
            ok, msg = reference.compare(arrow_rows(fp), ref, ordered, printed=False, order_keys=okeys)
            return ("correct" if ok else "WRONG"), msg[:400], ms
    ok, msg = reference.compare(r.rows, ref, ordered, order_keys=okeys)
    return ("correct" if ok else "WRONG"), msg[:400], ms


def one_case(nat, par, start: str, patch_text: str, ref, ordered, okeys, timeout) -> tuple[str, str, float | None, str | None]:
    try:
        ir, _ = pt.apply(start, patch_text)
    except pt.PatchError as e:
        return "rejected:patch", str(e)[:300], None, None
    except Exception as e:  # noqa: BLE001 - the patch layer must not fall over on any input
        return "failed:error", f"patch.apply raised {type(e).__name__}: {e}"[:300], None, None
    ok, out = dbir_loop.reprint_dbq(ir)
    if not ok:
        m = re.search(r"error: (.*)", out)
        return "rejected:dialect", (m.group(1) if m else out.strip()[-300:])[:300], None, ir
    ir = out
    ok0, start_c = dbir_loop.reprint_dbq(start)
    if ok0 and ir == start_c:
        return "same", "", None, ir
    problems = sv.verify(start, ir) + sv.decision_problems(ir)
    if problems and not NO_VERIFIER[0]:
        return "rejected:verifier", problems[0][:300], None, ir
    outcome, detail, ms = execute(nat, par, ir, ref, ordered, okeys, timeout)
    if problems:   # --no-verifier: what the verifier would have stopped, and what it did when it ran
        detail = f"[verifier: {problems[0][:120]}] " + detail
    return outcome, detail, ms, ir


INDEXES = [False]   # --indexes: the start plans declare the catalog's indexes on their dbq.table operators


def start_plan(q: str, workload: str, plans: Path | None, par: str) -> str:
    """The recorded optimizer plan, or (no recorded one) LingoDB's optimizer plan of the query, lifted now."""
    if plans or workload == "tpch":   # (without --plans, load_plan looks for the recorded runs of TPC-H SF1 only)
        try:
            return load_plan(q, workload, plans, indexes=INDEXES[0])
        except FileNotFoundError:
            if plans:
                raise
    import tempfile
    with tempfile.TemporaryDirectory() as d:
        base = ldb.run_sql_file(ldb.query_path(q), snapshot_dir=Path(d), parallelism=par)
        if not base.ok:
            raise RuntimeError(f"run-sql failed: {base.stderr[-300:]}")
        ir = dbir_loop.lift_to_dbq(ldb.strip_locations(ldb.snapshot("qopt", Path(d))))
        return sv.declare_indexes(ir, ldb.table_indexes(sv.plan_tables(ir))) if INDEXES[0] else ir


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", default="tpch", choices=list(ldb.WORKLOADS))
    ap.add_argument("--plans", type=Path, default=None)
    ap.add_argument("--queries", nargs="*", default=None)
    ap.add_argument("--n", type=int, default=40, help="patches per query")
    ap.add_argument("--profile", default="cpu", choices=["cpu", "device"])
    ap.add_argument("--full", action="store_true", help="compare every row of the result with DuckDB (the result as an Arrow file); without it a result of more than 201 rows is compared by its first and last 100 and its row count")
    ap.add_argument("--no-verifier", action="store_true", help="execute the patches struct_verify rejects as well (ablation: what reaches execution without it)")
    ap.add_argument("--only", nargs="*", default=None, help="draw only these directive kinds (names of the summary table)")
    ap.add_argument("--indexes", action="store_true", help="the start plans declare the catalog's indexes on dbq.table (what struct_verify rule 9 checks a new index join against)")
    ap.add_argument("--hostile", type=float, default=0.12)
    ap.add_argument("--vram-budget-mb", type=float, default=None)
    ap.add_argument("--parallelism", default="16", help="LingoDB workers of the server (never OFF / 1: that mode of LingoDB fab813e returns wrong results)")
    ap.add_argument("--timeout", type=float, default=30.0)
    ap.add_argument("--mem-gb", type=float, default=10.0)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--tag", default=None)
    ap.add_argument("--resume", action="store_true")
    args = ap.parse_args()
    ldb.set_workload(args.workload)
    MEM_GB[0] = args.mem_gb
    NO_VERIFIER[0] = args.no_verifier
    FULL[0] = args.full
    INDEXES[0] = args.indexes
    par = str(args.parallelism)
    qs = args.queries or ldb.all_queries()
    work = RUNS / f"fuzz_{args.tag or args.workload + '_' + args.profile}"
    (work / "bad").mkdir(parents=True, exist_ok=True)
    cases_path = work / "cases.jsonl"
    done: dict[str, int] = {}   # query -> the last case number recorded
    if args.resume and cases_path.exists():
        for line in cases_path.read_text().splitlines():
            c = json.loads(line)
            done[c["q"]] = max(done.get(c["q"], -1), c["k"])
    elif cases_path.exists():
        cases_path.unlink()
    samplers = DEVICE if args.profile == "device" else CPU
    if args.only:
        samplers = [x for x in samplers if x[0] in args.only]
    n_bad = len(list((work / "bad").glob("*.patch")))
    t_start = time.time()
    with Native(par, vram_budget_mb=args.vram_budget_mb) as nat, open(cases_path, "a") as out:
        for q in qs:
            if done.get(q, -1) >= args.n - 1:
                continue
            try:
                start = start_plan(q, args.workload, args.plans, par)
            except (FileNotFoundError, RuntimeError) as e:
                print(f"q{q}: {e}", flush=True)
                continue
            sql = ldb.query_path(q).read_text()
            cols, ref = reference.duck_rows(sql)
            ordered, okeys = reference.has_order_by(sql), reference.order_keys(sql, cols)
            starts = [start]
            if args.profile == "device":
                starts.append(mark.mark_all(start, native=True))
            rng = random.Random(f"{args.seed}:{args.workload}:{args.profile}:{q}")
            tally = Counter()
            for k in range(args.n):
                base = starts[k % len(starts)]
                text, kinds = random_patch(base, rng, samplers, args.hostile)
                if k <= done.get(q, -1):   # resume: the generator is replayed so that the remaining cases are the same ones
                    continue
                if not text:
                    continue
                t0 = time.time()
                outcome, detail, ms, ir = one_case(nat, par, base, text, ref, ordered, okeys, args.timeout)
                rec = {"q": q, "k": k, "base": "marked" if base is not start else "optimizer", "kinds": kinds, "patch": text,
                       "outcome": outcome, "detail": detail, "ms": ms, "seconds": round(time.time() - t0, 2)}
                if ir is not None and outcome not in ("rejected:patch", "rejected:dialect"):   # index joins the patched plan has and its base has not; the verifier's first problem
                    rec["new_index_joins"] = sum((sv._index_joins(sv.parse(ir)) - sv._index_joins(sv.parse(base))).values())
                    if rec["new_index_joins"]:
                        vp = sv.verify(base, ir) + sv.decision_problems(ir)
                        rec["verifier"] = vp[0][:300] if vp else ""
                        ops_ = sv.parse(ir)
                        rec["index_join_keys"] = max((len(o.keys[0]) if o.keys else 0) for o in ops_ if sv._is_index_join(o))
                if outcome in ("WRONG", "failed:crash", "failed:error"):
                    n_bad += 1
                    rec["bad"] = n_bad
                    (work / "bad" / f"{n_bad}.patch").write_text(f"# q{q} k{k} {outcome}: {detail}\n{text}\n")
                    (work / "bad" / f"{n_bad}.start.mlir").write_text(base)
                    if ir:
                        (work / "bad" / f"{n_bad}.mlir").write_text(ir)
                out.write(json.dumps(rec) + "\n")
                out.flush()
                tally[outcome] += 1
            print(f"q{q}: " + ", ".join(f"{o} {c}" for o, c in sorted(tally.items())) + f"  [{time.time() - t_start:.0f} s]", flush=True)
    summarize(work, args)
    return 0


def summarize(work: Path, args=None) -> dict:
    cases = list({(c["q"], c["k"]): c for c in (json.loads(line) for line in (work / "cases.jsonl").read_text().splitlines())}.values())
    tot = Counter(c["outcome"] for c in cases)
    by_kind: dict[str, Counter] = {}
    for c in cases:
        for kind in set(c["kinds"]):
            by_kind.setdefault(kind, Counter())[c["outcome"]] += 1
    order = ["correct", "same", "rejected:patch", "rejected:dialect", "rejected:verifier", "rejected:cut", "failed:oom",
             "failed:unsupported", "failed:timeout", "failed:memory", "failed:error", "failed:crash", "WRONG"]
    hostile = [c for c in cases if "hostile" in c["kinds"]]
    hostile_through = [c for c in hostile if c["outcome"] in ("correct", "WRONG", "same") or c["outcome"].startswith("failed")]
    executed = sum(tot[o] for o in ("correct", "WRONG"))
    L = [f"# Decision fuzzing: {len(cases)} random patches over {len({c['q'] for c in cases})} queries"
         + (f" ({ldb.WORKLOADS[args.workload]['label']}, profile {args.profile}, hostile {args.hostile}, seed {args.seed}"
            + (f", device budget {args.vram_budget_mb:.0f} MiB" if args.vram_budget_mb else "") + ")" if args else ""), "",
         f"**executed and compared with DuckDB: {executed}; wrong results: {tot['WRONG']}**; crashes {tot['failed:crash']}, other execution errors {tot['failed:error']}", "",
         "| outcome | patches | share |", "|---|---|---|"]
    L += [f"| {o} | {tot[o]} | {100 * tot[o] / max(1, len(cases)):.1f}% |" for o in order if tot[o]]
    stopped = [c for c in cases if c["detail"].startswith("[verifier:")]
    if stopped:
        L += ["", f"Run with --no-verifier: {len(stopped)} of these patches are ones struct_verify rejects; executed anyway they ended as "
                  f"{dict(Counter(c['outcome'] for c in stopped))}"]
    L += ["", f"Patches with a malformed directive: {len(hostile)}; rejected before execution: {len(hostile) - len(hostile_through)}"
              f" (the others: {dict(Counter(c['outcome'] for c in hostile_through))}; a malformed directive that does not apply to the operator can be a no-op,"
              " and the rest of the patch then runs)", "",
          "| directive kind (patches containing it) | " + " | ".join(o for o in order if tot[o]) + " |", "|---|" + "---|" * sum(1 for o in order if tot[o])]
    for kind in sorted(by_kind):
        L.append(f"| {kind} | " + " | ".join(str(by_kind[kind][o]) for o in order if tot[o]) + " |")
    for label, key in (("Wrong results", "WRONG"), ("Crashes", "failed:crash"), ("Other execution errors", "failed:error")):
        bad = [c for c in cases if c["outcome"] == key]
        if bad:
            L += ["", f"## {label}", ""] + [f"- q{c['q']} (bad/{c.get('bad')}): `{c['patch'].replace(chr(10), '; ')[:160]}` -> {c['detail'][:200]}" for c in bad[:40]]
    reasons = Counter()
    for c in cases:
        if c["outcome"].startswith("rejected") or c["outcome"] in ("failed:unsupported",):
            reasons[(c["outcome"], re.sub(r"%\d+(#\d+)?|@\w+(::@\w+)?|\d+", "_", c["detail"])[:90])] += 1
    L += ["", "## Most frequent rejections", ""] + [f"- {n} x {o}: {d}" for (o, d), n in reasons.most_common(25)]
    (work / "summary.md").write_text("\n".join(L) + "\n")
    s = {"cases": len(cases), "executed": executed, "outcomes": dict(tot), "by_kind": {k: dict(v) for k, v in by_kind.items()}}
    (work / "summary.json").write_text(json.dumps(s, indent=1))
    print("\n".join(L[:22]))
    return s


def replay(work: Path, workload: str, plans: Path | None, q: str, upto: int, budget: float | None, timeout: float, only: list[int] | None, par: str = "16") -> None:
    """Triage: the recorded cases of one query, in order, in a fresh server (`only`: just these case numbers)."""
    ldb.set_workload(workload)
    cases = [json.loads(line) for line in (work / "cases.jsonl").read_text().splitlines()]
    cases = [c for c in cases if c["q"] == q and c["k"] <= upto and (only is None or c["k"] in only)]
    start = start_plan(q, workload, plans, par)
    marked = mark.mark_all(start, native=True)
    sql = ldb.query_path(q).read_text()
    cols, ref = reference.duck_rows(sql)
    ordered, okeys = reference.has_order_by(sql), reference.order_keys(sql, cols)
    with Native(par, vram_budget_mb=budget) as nat:
        for c in cases:
            base = marked if c["base"] == "marked" else start
            outcome, detail, ms, _ = one_case(nat, par, base, c["patch"], ref, ordered, okeys, timeout)
            flag = "" if outcome == c["outcome"] else f"   (recorded: {c['outcome']})"
            print(f"k{c['k']} {outcome} {'' if ms is None else round(ms)}{flag} | {c['patch'].replace(chr(10), '; ')[:120]} | {detail[:120]}", flush=True)


def table(dirs: list[Path]) -> None:
    """One row per run directory (python proto/fuzz_decisions.py --table proto/runs/fuzz_a proto/runs/fuzz_b ...)."""
    print("| run | queries | patches | rejected before execution | no change | failed loudly (oom / unsupported / timeout / memory) | executed and compared | wrong | crashes / other errors |")
    print("|---|---|---|---|---|---|---|---|---|")
    tot = Counter()
    for d in dirs:
        cases = list({(c["q"], c["k"]): c for c in (json.loads(line) for line in (d / "cases.jsonl").read_text().splitlines())}.values())
        o = Counter(c["outcome"] for c in cases)
        rej = sum(v for k, v in o.items() if k.startswith("rejected"))
        loud = [o["failed:oom"], o["failed:unsupported"], o["failed:timeout"], o["failed:memory"]]
        ex = o["correct"] + o["WRONG"]
        print(f"| `{d.name[5:]}` | {len({c['q'] for c in cases})} | {len(cases):,} | {rej:,} ({100 * rej / len(cases):.0f}%) | {o['same']} | "
              f"{sum(loud)} ({' / '.join(map(str, loud))}) | {ex:,} | {o['WRONG']} | {o['failed:crash']} / {o['failed:error']} |")
        tot.update(patches=len(cases), rej=rej, same=o["same"], loud=sum(loud), ex=ex, wrong=o["WRONG"], crash=o["failed:crash"], err=o["failed:error"])
    print(f"| **all** | | **{tot['patches']:,}** | {tot['rej']:,} | {tot['same']} | {tot['loud']} | **{tot['ex']:,}** | **{tot['wrong']}** | {tot['crash']} / {tot['err']} |")


def reverify(work: Path, workload: str, plans: Path | None, par: str = "16") -> Counter:
    """The verifier of today on the recorded patches of a run, nothing executed: every patch that reached the verifier
    is applied again and verified. -> Counter of (recorded outcome, verdict now). A recorded `correct` that is now
    rejected is a plan the rules no longer allow; a recorded `rejected:verifier` that is now accepted must be run."""
    ldb.set_workload(workload)
    cases = list({(c["q"], c["k"]): c for c in (json.loads(line) for line in (work / "cases.jsonl").read_text().splitlines())}.values())
    out: Counter = Counter()
    starts: dict[str, tuple[str, str]] = {}
    for c in cases:
        if c["outcome"] in ("rejected:patch", "rejected:dialect", "same"):
            continue
        q = c["q"]
        if q not in starts:
            start = start_plan(q, workload, plans, par)
            starts[q] = (start, mark.mark_all(start, native=True))
        base = starts[q][1] if c["base"] == "marked" else starts[q][0]
        try:
            ir, _ = pt.apply(base, c["patch"])
        except Exception:  # noqa: BLE001
            out[(c["outcome"], "patch no longer applies")] += 1
            continue
        ok, ir = dbir_loop.reprint_dbq(ir)
        if not ok:
            out[(c["outcome"], "not a module")] += 1
            continue
        problems = sv.verify(base, ir) + sv.decision_problems(ir)
        out[(c["outcome"], "rejected" if problems else "accepted")] += 1
        if problems and c["outcome"] != "rejected:verifier":
            print(f"  {work.name} q{q} k{c['k']} recorded {c['outcome']}, now rejected: {problems[0][:160]} | {c['patch'][:100]!r}", flush=True)
        if not problems and c["outcome"] == "rejected:verifier":
            print(f"  {work.name} q{q} k{c['k']} recorded rejected:verifier, now accepted | {c['patch'][:100]!r}", flush=True)
    print(f"{work.name}: " + ", ".join(f"{a} -> {b}: {n}" for (a, b), n in sorted(out.items())), flush=True)
    return out


if __name__ == "__main__":
    if len(sys.argv) >= 3 and sys.argv[1] == "--reverify":
        rp = argparse.ArgumentParser()
        rp.add_argument("--reverify", type=Path, required=True)
        rp.add_argument("--workload", required=True)
        rp.add_argument("--plans", type=Path, default=None)
        a = rp.parse_args()
        reverify(a.reverify, a.workload, a.plans)
        sys.exit(0)
    if len(sys.argv) >= 3 and sys.argv[1] == "--table":
        table([Path(a) for a in sys.argv[2:]])
        sys.exit(0)
    if len(sys.argv) >= 2 and sys.argv[1] == "--replay":
        rp = argparse.ArgumentParser()
        rp.add_argument("--replay", type=Path, required=True)
        rp.add_argument("--workload", required=True)
        rp.add_argument("--plans", type=Path, default=None)
        rp.add_argument("--q", required=True)
        rp.add_argument("--upto", type=int, default=10**9)
        rp.add_argument("--only", nargs="*", type=int, default=None)
        rp.add_argument("--vram-budget-mb", type=float, default=None)
        rp.add_argument("--timeout", type=float, default=30.0)
        rp.add_argument("--parallelism", default="16")
        a = rp.parse_args()
        replay(a.replay, a.workload, a.plans, a.q, a.upto, a.vram_budget_mb, a.timeout, a.only, a.parallelism)
        sys.exit(0)
    if len(sys.argv) >= 3 and sys.argv[1] == "--summarize":
        summarize(Path(sys.argv[2]))
        sys.exit(0)
    sys.exit(main())
