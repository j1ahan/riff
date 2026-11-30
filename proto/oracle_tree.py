#!/usr/bin/env python3
"""Exhaustive join-tree oracle inside the decision IR: every cross-product-free bushy join tree over the
leaves of a plan's largest inner-join cluster, with every build-side assignment, generated through the
`tree` directive of proto/patch.py (the same mechanism the LLM uses), verified by struct_verify, and timed
on the execution worker in one `sweep` request per query. Answers "how far is the LLM's accepted plan from
the measured optimum of its own decision space (join tree + build side)".

    .venv/bin/python proto/oracle_tree.py --workload secedgar --run-dir proto/runs/device/place_secedgar_c \
        --out proto/runs/device/oracle_tree_secedgar --rpc-dir dbq/rpc [--queries 4 4b ...] [--reps 2] [--max 240]

Per query: start plan = <run-dir>/q<q>/optimizer_dbq.mlir (what the LLM saw), LLM plan = best.mlir (or the
start plan when the loop kept it). Plan 0 of the sweep is the start plan itself, plan 1 the LLM plan, then
the enumeration (the start plan's own tree appears again among them, a built-in noise check). The best
enumerated plan is re-timed against the start plan and against the LLM plan (interleaved, --retime-reps).
Output: <out>/q<q>/{candidates.json, sweep.md, oracle.mlir}, <out>/summary.{md,json}.
"""
from __future__ import annotations

import argparse
import itertools
import json
import random
import statistics
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parent / "device"))
import ldb  # noqa: E402
import patch as pt  # noqa: E402
from dbir_loop import reprint_dbq  # noqa: E402
import struct_verify as sv  # noqa: E402
from remote_rpc import Remote  # noqa: E402


# ---- enumeration ----
def largest_cluster(ir: str):
    """-> (root name, leaves, cluster ops, defs) of the inner-join cluster with the most leaves."""
    segs = pt._segments(ir)
    ops = [s.op for s in segs if s.op]
    defs = {r: op for op in ops for r in op.results}
    inner = [op for op in ops if op.kind == "join" and op.join_kind == "inner"]
    used = {v for op in inner for v in op.operands[:2]}
    roots = [op for op in inner if not any(r in used for r in op.results)]
    best = None
    for root in roots:
        cluster, leaves = [], []

        def collect(op):
            cluster.append(op)
            for v in op.operands[:2]:
                d = defs.get(v)
                if d is not None and d.kind == "join" and d.join_kind == "inner":
                    collect(d)
                else:
                    leaves.append(v)

        collect(root)
        if best is None or len(leaves) > len(best[1]):
            best = (root.results[0], leaves, cluster, defs)
    return best


def connectivity(leaves, cluster_ops, defs):
    """-> (avail per leaf, list of column sets that join leaves: equivalence classes and non-key predicate refs)."""
    memo: dict[int, set[str]] = {}
    avail = {v: sv._available(defs[v], defs, memo) for v in leaves}
    links = [set(c) for c in sv._partition(cluster_ops)]
    for op in cluster_ops:
        lines = op.text.splitlines()
        body = [l.strip() for l in lines[1:-1]]
        if body == ["tuples.return"] or sv._strip_equality_region(lines) is not lines:
            continue
        links.append(set(sv._COLREF.findall("\n".join(lines[1:-1]))))
    return avail, links


def trees(S: tuple, avail, links):
    """All cross-product-free bushy trees over the leaf tuple S (unordered splits), as nested tuples."""
    if len(S) == 1:
        yield S[0]
        return
    first, rest = S[0], S[1:]
    for k in range(0, len(rest)):
        for comb in itertools.combinations(rest, k):
            A = (first,) + comb
            B = tuple(x for x in rest if x not in comb)
            if not B:
                continue
            avA = set().union(*(avail[x] for x in A)); avB = set().union(*(avail[x] for x in B))
            if not any((l & avA) and (l & avB) for l in links):
                continue
            for ta in trees(A, avail, links):
                for tb in trees(B, avail, links):
                    yield (ta, tb)


def internal_nodes(t) -> int:
    return 0 if isinstance(t, str) else 1 + internal_nodes(t[0]) + internal_nodes(t[1])


def render(t, builds: list[str], pos: list[int]) -> str:
    if isinstance(t, str):
        return t
    l = render(t[0], builds, pos); r = render(t[1], builds, pos)
    b = builds[pos[0]]; pos[0] += 1
    return f"({l} {r} : build = {b})"


def candidates(start_ir: str, max_n: int, seed: int = 0):
    """-> (root, leaves, [(expr, ir)], n_total, skipped) over the largest inner-join cluster of the start plan."""
    found = largest_cluster(start_ir)
    if found is None:
        return None, [], [], 0, []
    root, leaves, cluster, defs = found
    avail, links = connectivity(leaves, cluster, defs)
    shapes = list(trees(tuple(leaves), avail, links))
    exprs = []
    for t in shapes:
        n = internal_nodes(t)
        for builds in itertools.product(("left", "right"), repeat=n):
            exprs.append(render(t, list(builds), [0]))
    n_total = len(exprs)
    if n_total > max_n:
        random.Random(seed).shuffle(exprs)
        exprs = exprs[:max_n]
    out, seen, skipped = [], set(), []
    for e in exprs:
        try:
            ir, _ = pt.apply(start_ir, f"tree {root} = {e}")
        except pt.PatchError as ex:
            skipped.append((e, f"patch: {ex}")); continue
        ok, ir = reprint_dbq(ir)   # dbq-opt re-print: numeric names, canonical layout (as the loop does)
        if not ok:
            skipped.append((e, "reprint: " + ir[-120:])); continue
        problems = sv.verify(start_ir, ir)
        if problems:
            skipped.append((e, "verify: " + problems[0][:120])); continue
        if ir in seen:
            continue
        seen.add(ir); out.append((e, ir))
    return root, leaves, out, n_total, skipped


# ---- main ----
def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", default=ldb.WORKLOAD, choices=list(ldb.WORKLOADS))
    ap.add_argument("--run-dir", type=Path, required=True, help="placement/CPU loop run dir with q<q>/optimizer_dbq.mlir and best.mlir")
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--queries", nargs="*", default=None)
    ap.add_argument("--reps", type=int, default=2)
    ap.add_argument("--retime-reps", type=int, default=5)
    ap.add_argument("--max", type=int, default=240, help="cap on enumerated candidates per query (random sample above it)")
    ap.add_argument("--budget", type=float, default=4.0, help="a candidate slower than budget x start time is not repeated")
    ap.add_argument("--timeout", type=float, default=120.0, help="seconds: a candidate execution longer than this is killed and counted as failed")
    ap.add_argument("--rpc-dir", default="dbq/rpc")
    ap.add_argument("--local-rpc", type=Path, default=None)
    ap.add_argument("--resume", action="store_true", help="keep the queries already in <out>/summary.json and skip them")
    args = ap.parse_args()
    ldb.set_workload(args.workload)
    rpc = Remote(local_dir=args.local_rpc) if args.local_rpc else Remote(rpc_dir=args.rpc_dir)
    print("worker:", rpc.call("ping"), flush=True)
    qs = args.queries or sorted((p.name[1:] for p in args.run_dir.glob("q*") if (p / "optimizer_dbq.mlir").exists()),
                                key=lambda s: (int("".join(ch for ch in s if ch.isdigit()) or 0), s))
    args.out.mkdir(parents=True, exist_ok=True)
    summary = []
    if args.resume and (args.out / "summary.json").exists():
        summary = json.loads((args.out / "summary.json").read_text())
        done = {r["q"] for r in summary}
        qs = [q for q in qs if q not in done]
        print(f"resume: {len(done)} queries kept, {len(qs)} to run", flush=True)
    for q in qs:
        t0 = time.time()
        qd = args.run_dir / f"q{q}"
        start = (qd / "optimizer_dbq.mlir").read_text()
        llm = (qd / "best.mlir").read_text() if (qd / "best.mlir").exists() else start
        root, leaves, cands, n_total, skipped = candidates(start, args.max)
        if root is None:
            print(f"q{q}: no inner-join cluster, skipped", flush=True); continue
        od = args.out / f"q{q}"; od.mkdir(parents=True, exist_ok=True)
        print(f"q{q}: cluster {root} over {len(leaves)} leaves, {n_total} trees x builds, {len(cands)} distinct verified candidates, "
              f"{len(skipped)} skipped", flush=True)
        plans = [start, llm] + [ir for _, ir in cands]
        first = rpc.call("sweep", q=q, plans=plans[:2], reps=args.reps)
        if not first.get("ok") or not first["results"][0].get("ok"):
            print(f"q{q}: start plan failed: {first}", flush=True); continue
        start_ms = first["results"][0]["ms"]
        llm_ms = first["results"][1]["ms"] if first["results"][1].get("ok") else None
        res = rpc.call("sweep", q=q, plans=plans[2:], reps=args.reps, budget=args.budget * start_ms, exec_timeout=args.timeout)["results"] if cands else []
        rows = []
        for (e, ir), r in zip(cands, res):
            rows.append({"expr": e, "ok": r.get("ok", False), "ms": r.get("ms"), "reps": r.get("reps"), "error": r.get("error")})
        ok_rows = [r for r in rows if r["ok"]]
        ok_rows.sort(key=lambda r: r["ms"])
        best = ok_rows[0] if ok_rows else None
        rec = {"q": q, "root": root, "leaves": leaves, "n_trees_builds": n_total, "n_candidates": len(cands), "n_skipped": len(skipped),
               "n_failed": len(rows) - len(ok_rows), "start_ms": start_ms, "llm_ms": llm_ms, "llm_changed": llm != start,
               "sweep": {"start_ms": start_ms, "llm_ms": llm_ms}}
        if best:
            best_ir = dict(cands)[best["expr"]]
            (od / "oracle.mlir").write_text(best_ir)
            pair = rpc.call("time_pair", q=q, ir_a=start, ir_b=best_ir, reps=args.retime_reps)
            rec["retime_start_ms"], rec["retime_oracle_ms"] = pair.get("a_ms"), pair.get("b_ms")
            if llm != start:
                pair2 = rpc.call("time_pair", q=q, ir_a=llm, ir_b=best_ir, reps=args.retime_reps)
                rec["retime_llm_ms"], rec["retime_oracle_ms_vs_llm"] = pair2.get("a_ms"), pair2.get("b_ms")
            rec["oracle_expr"] = best["expr"]; rec["oracle_sweep_ms"] = best["ms"]
            # rank of the LLM's time among the candidates (sweep timings)
            if llm_ms is not None:
                rec["llm_rank"] = 1 + sum(1 for r in ok_rows if r["ms"] < llm_ms)
        rec["seconds"] = time.time() - t0
        (od / "candidates.json").write_text(json.dumps({"rec": rec, "rows": rows, "skipped": skipped}, indent=1))
        md = [f"# q{q}: {len(cands)} candidates over {', '.join(leaves)} (root {root}); start {start_ms:.1f} ms, LLM {llm_ms if llm_ms is None else f'{llm_ms:.1f}'} ms", "",
              "| rank | ms | tree |", "|---|---|---|"]
        md += [f"| {i + 1} | {r['ms']:.1f} | `{r['expr']}` |" for i, r in enumerate(ok_rows[:25])]
        if len(ok_rows) > 25:
            md.append(f"| ... | {ok_rows[-1]['ms']:.1f} | slowest: `{ok_rows[-1]['expr']}` |")
        (od / "sweep.md").write_text("\n".join(md) + "\n")
        summary.append(rec)
        print(f"q{q}: start {start_ms:.1f}, LLM {llm_ms}, oracle {best['ms'] if best else None} ms "
              f"(re-timed start {rec.get('retime_start_ms')}, oracle {rec.get('retime_oracle_ms')}; LLM rank {rec.get('llm_rank')}/{len(ok_rows)}) "
              f"in {rec['seconds']:.0f} s", flush=True)
        write_summary(args, summary)
    return 0


def write_summary(args, summary):
    (args.out / "summary.json").write_text(json.dumps(summary, indent=1))
    L = [f"# Exhaustive join-tree oracle on {ldb.WORKLOADS[args.workload]['label']} ({args.run_dir}, sweep reps={args.reps}, re-time reps={args.retime_reps})", "",
         "start = LingoDB's plan as the LLM saw it; LLM = the loop's accepted plan; oracle = fastest of every cross-product-free bushy tree x build side "
         "of the largest inner-join cluster, generated with the `tree` directive and verified. Ratios from the interleaved re-timing; "
         "the LLM rank counts sweep timings (1 = the LLM plan is faster than every enumerated candidate).", "",
         "| Q | leaves | candidates | start ms | LLM ms | oracle ms | start / oracle | LLM / oracle | LLM rank | oracle tree |",
         "|---|---|---|---|---|---|---|---|---|---|"]
    g_so, g_lo = [], []
    for r in summary:
        so = (r["retime_start_ms"] / r["retime_oracle_ms"]) if r.get("retime_oracle_ms") else None
        if r.get("retime_llm_ms"):
            lo = r["retime_llm_ms"] / r["retime_oracle_ms_vs_llm"]
        elif so is not None and not r["llm_changed"]:
            lo = so
        else:
            lo = None
        if so: g_so.append(so)
        if lo: g_lo.append(lo)
        f = lambda v: "" if v is None else f"{v:.1f}"
        L.append(f"| {r['q']} | {len(r['leaves'])} | {r['n_candidates']} | {f(r.get('retime_start_ms'))} | "
                 f"{f(r.get('retime_llm_ms') if r['llm_changed'] else r.get('retime_start_ms'))}{'' if r['llm_changed'] else ' (kept)'} | "
                 f"{f(r.get('retime_oracle_ms'))} | {f(so) if so is None else f'{so:.2f}x'} | {'' if lo is None else f'{lo:.2f}x'} | "
                 f"{r.get('llm_rank', '')}/{r['n_candidates'] - r['n_failed']} | `{r.get('oracle_expr', '')}` |")
    if g_so:
        gm = lambda xs: statistics.geometric_mean(xs)
        L += ["", f"geo-mean start / oracle over {len(g_so)}: {gm(g_so):.3f}x; LLM / oracle over {len(g_lo)}: {gm(g_lo):.3f}x "
              f"(1.00x = the LLM reached the measured optimum of the tree x build space)"]
    (args.out / "summary.md").write_text("\n".join(L) + "\n")


if __name__ == "__main__":
    sys.exit(main())
