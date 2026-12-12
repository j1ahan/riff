#!/usr/bin/env python3
"""The decision loop for a small model: several candidate patches per round, all of them measured.

The loop of place_loop.py --cpu-only asks the model for one edit per round and takes "the plan is already good" for
an answer. A large model uses that well; a small one keeps the plan on queries where an edit pays (TPC-H Q12 at
SF10: three rounds, no patch, where a reordered scan restriction is 1.8x). Here the model is not asked to judge:
every round it returns `--k` different patches of the current best plan, each is applied, re-printed, checked by
the structural verifier, executed on the box (`sweep`, every result compared with DuckDB) and timed; the fastest,
if it is 3% ahead, is confirmed against the current best in interleaved pairs and becomes the next plan, with the
rows measured on it. The model reads the plan, the measured rows and what the earlier candidates did.

    JHUB_TOKEN_FILE=... python proto/device/wide_loop.py --workload tpch10 --rpc-dir dbq/rpc_ws --tag haiku_tpch10 \
        [--model haiku --rounds 3 --k 4 --queries 12 18] [--resume] [--effort high]

CPU decisions only (knobs_dbq.md; a candidate with `device` is rejected). The start plan is LingoDB's optimizer
plan lifted on the box. Reported per query: LingoDB's plan and the accepted plan timed in `--final-reps` interleaved
pairs at the end (a query whose plan did not change counts 1.0).
Output: proto/runs/device/wide_<tag>/q<q>/{optimizer_dbq.mlir, prompt_r.md, reply_r.md, cand_r_i.mlir, best.mlir,
log.json}, summary.{md,json}.
"""
from __future__ import annotations

import argparse
import json
import math
import os
import re
import statistics
import subprocess
import sys
import time
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import dbir_loop  # noqa: E402
import ldb  # noqa: E402
import patch as patchmod  # noqa: E402
import struct_verify  # noqa: E402
from device.remote_rpc import Remote  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent.parent
RUNS = ROOT / "proto" / "runs" / "device"
KNOBS = ROOT / "proto" / "knobs_dbq.md"
KNOBS_PATCH = ROOT / "proto" / "knobs_patch.md"
ACCEPT = 0.97   # a candidate replaces the best plan when it takes at most this fraction of its time

# --indexes: the one sentence of knobs_dbq.md that closes index joins to the model, and the text that opens them.
# The plans then declare the catalog's indexes on their dbq.table operators, and rule 9 of the verifier checks a new
# index join against those declarations.
INDEX_CLOSED = ("An `index_nl` join can only be one of the baseline's (same index, table, keys and build side): the verifier rejects any other, "
                "because an index that does not cover the join keys returns other rows. Keep such a join or make it `hash`.")
INDEX_OPEN = (
    "`index_nl` is an index nested-loop join: for every row of its RIGHT operand it looks up the matching rows of a base table in an\n"
    "     index. No hash table is built and the table is not scanned, so its cost grows with the right operand only: it pays when the\n"
    "     right operand is small (read `rows_actual`) and the table is large, and it loses to a hash join when the right operand is large.\n"
    "     You may turn an INNER join into an index join where all of this holds: its LEFT operand is a `dbq.scan` of a table whose\n"
    "     `dbq.table` declares an index (`indexes = {title.pk = [\"id\"]}`); that scan has no `pushdown` restriction and no other consumer;\n"
    "     and the join's left keys are exactly the key columns of that index (for `title.pk`: the one key `id` of that scan).\n"
    "     In a `tree` directive write `(%scan %other : strategy = index_nl index = \"title.pk\" table = \"title\")`, the scan first and no\n"
    "     `build`. On an existing join whose left operand already is such a scan, write three lines in one block:\n"
    "     `set %j strategy = index_nl`, `set %j index = \"title.pk\"`, `set %j table = \"title\"`.\n"
    "     The verifier rejects every other index join, because an index that does not cover the join keys returns other rows.\n"
    "     An index join of the current plan may be kept or turned back into `strategy = hash`.")

# --blind: the model sees no measured row count. No plan is executed with tuple counting (neither the start plan nor an
# accepted one), the prompt has no "Measured cardinalities" section, and the paragraph of knobs_dbq.md about
# `rows_actual` is replaced by this one. What remains: the SQL, the plan with the optimizer's `rows` estimates and
# `selectivity`, the table sizes (the catalog's, which the optimizer has too), and the time of every candidate.
MEASURED_PARA = (
    "When the harness has executed the plan with tuple counting, every operator also carries\n"
    "`rows_actual` (the measured number of rows this operator produced in this exact plan) and the prompt\n"
    "lists the operators whose `rows` estimate is furthest from `rows_actual`, plus the measured size of\n"
    "both inputs of every join. Decide build sides and join orders from `rows_actual`: hash the smaller\n"
    "*measured* input, put the most selective joins first. `rows_actual` is read-only; copy it or drop it.\n")
BLIND_PARA = (
    "In this run no plan is executed with tuple counting: the only row counts you get are the optimizer's\n"
    "`rows` estimates and the table sizes, and the estimates can be wrong by orders of magnitude. What you do\n"
    "get is the measured time of every candidate. Decide build sides and join orders from the query, the\n"
    "estimates and those times.\n")


def patch_doc(k: int, blind: bool = False) -> str:
    """knobs_patch.md with the answer format of this loop: k patch blocks, no full module, no 'keep the plan'."""
    doc = KNOBS_PATCH.read_text()
    head, _, rest = doc.partition("Directives:")
    tail_cut = rest.rsplit("A change the directives cannot express", 1)[0]
    inputs = "two estimated inputs (`rows`)" if blind else "two measured inputs"
    return (f"## How to answer: {k} candidate patches\n\n"
            f"Answer with {k} ```patch blocks, each a different candidate edit of the IR below (one directive per line, `%names` are those\n"
            "of the IR below, `#` starts a comment; several directives in one block are applied together). Each block is applied\n"
            "to the IR below on its own, verified, executed and timed; the fastest becomes the next plan. Directives:" + tail_cut
            + "You are not asked whether the plan is already good: the measurements decide that. Use every block. A block that\n"
            "changes nothing, repeats another block, or repeats a candidate listed under the earlier attempts is wasted.\n"
            "When the obvious ideas are used up, spend the remaining blocks on the alternatives you find less likely: another\n"
            "order of a scan's restrictions (the most selective first, or the cheapest first), the other build side of a join\n"
            f"whose {inputs} are within 10x of each other, another join tree, the other order of a composite key or of\n"
            "two chained filters, fewer `workers` on a plan that runs for a few milliseconds. Write one line before each block\n"
            "saying what it changes. Only the ```patch blocks are parsed.\n")


OPENROUTER = "openrouter/"   # --model openrouter/<slug>, e.g. openrouter/anthropic/claude-sonnet-5.5
OR_LEDGER = ROOT / ".local" / "openrouter_spend.jsonl"   # one line per call: what it cost


def _or_key() -> str:
    key = os.environ.get("OPENROUTER_API_KEY", "").strip()
    path = ROOT / ".local" / "openrouter_key"
    if not key and path.exists():
        key = path.read_text().strip()
    if not key:
        raise RuntimeError("no OpenRouter key: OPENROUTER_API_KEY or .local/openrouter_key")
    return key


def or_spent() -> float:
    """What the calls of this machine cost so far, by the ledger."""
    if not OR_LEDGER.exists():
        return 0.0
    return sum(json.loads(ln).get("cost") or 0.0 for ln in OR_LEDGER.read_text().splitlines() if ln.strip())


def llm_openrouter(prompt: str, slug: str, effort: str | None, timeout: int = 900) -> tuple[str, dict]:
    """One pure-generation call through OpenRouter: the prompt as the only message, no system prompt, no tools, reasoning
    on (as `claude -p` thinks by default), served by one provider without fallback (OPENROUTER_PROVIDER, default
    anthropic). OPENROUTER_CAP_USD: no call once the ledger of this machine has reached it."""
    import urllib.error
    import urllib.request
    cap = float(os.environ.get("OPENROUTER_CAP_USD") or 0)
    if cap and or_spent() >= cap:
        raise RuntimeError(f"the OpenRouter spending cap of ${cap:.2f} is reached ({or_spent():.2f} by {OR_LEDGER})")
    payload = {"model": slug, "messages": [{"role": "user", "content": prompt}], "max_tokens": 32000,
               "reasoning": {"enabled": True, **({"effort": effort} if effort else {})}, "usage": {"include": True},
               "provider": {"order": [os.environ.get("OPENROUTER_PROVIDER", "anthropic")], "allow_fallbacks": False}}
    req = urllib.request.Request("https://openrouter.ai/api/v1/chat/completions", data=json.dumps(payload).encode(),
                                 headers={"Authorization": f"Bearer {_or_key()}", "Content-Type": "application/json"})
    last = None
    for attempt in range(3):
        t0 = time.time()
        try:
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                d = json.loads(resp.read())
        except urllib.error.HTTPError as e:
            last = f"HTTP {e.code}: {e.read()[:300]!r}"
            if e.code in (400, 401, 402, 403, 404):   # a request or a key that a retry does not mend
                break
            time.sleep(20)
            continue
        except Exception as e:  # noqa: BLE001 - a timeout or a dropped connection is retried
            last = f"{type(e).__name__}: {e}"[:300]
            time.sleep(20)
            continue
        if "error" in d or not d.get("choices"):
            last = str(d.get("error", d))[:300]
            time.sleep(20)
            continue
        u = d.get("usage") or {}
        usage = {"input_tokens": u.get("prompt_tokens"), "output_tokens": u.get("completion_tokens"),
                 "reasoning_tokens": (u.get("completion_tokens_details") or {}).get("reasoning_tokens"),
                 "cache_read_input_tokens": (u.get("prompt_tokens_details") or {}).get("cached_tokens"),
                 "total_cost_usd": u.get("cost"), "duration_api_ms": round((time.time() - t0) * 1e3),
                 "models": [d.get("model")], "provider": d.get("provider"),
                 "finish_reason": d["choices"][0].get("finish_reason")}
        OR_LEDGER.parent.mkdir(parents=True, exist_ok=True)
        with OR_LEDGER.open("a") as f:
            f.write(json.dumps({"t": time.strftime("%Y-%m-%dT%H:%M:%S"), "model": d.get("model"), "provider": d.get("provider"),
                                "cost": u.get("cost"), "in": u.get("prompt_tokens"), "out": u.get("completion_tokens")}) + "\n")
        return d["choices"][0]["message"].get("content") or "", usage
    raise RuntimeError(f"OpenRouter failed: {last}")


def llm(prompt: str, model: str, effort: str | None, timeout: int = 600) -> tuple[str, dict]:
    """One pure-generation call through the local `claude -p` (no tools, an empty directory), or through OpenRouter
    for a model named openrouter/<slug>."""
    if model.startswith(OPENROUTER):
        return llm_openrouter(prompt, model[len(OPENROUTER):], effort)
    cmd =["claude", "-p", "--model", model, "--output-format", "json", "--tools", ""] + (["--effort", effort] if effort else [])
    for attempt in range(3):
        try:
            p = subprocess.run(cmd, input=prompt, capture_output=True, text=True, timeout=timeout, cwd=dbir_loop.neutral_cwd())
        except subprocess.TimeoutExpired:
            continue
        if p.returncode == 0:
            try:
                d = json.loads(p.stdout)
            except json.JSONDecodeError:
                return p.stdout, {}
            u = d.get("usage") or {}
            models = sorted((d.get("modelUsage") or {}).keys())
            return d.get("result") or "", {"input_tokens": u.get("input_tokens"), "output_tokens": u.get("output_tokens"),
                                           "cache_read_input_tokens": u.get("cache_read_input_tokens"),
                                           "cache_creation_input_tokens": u.get("cache_creation_input_tokens"),
                                           "total_cost_usd": d.get("total_cost_usd"), "duration_api_ms": d.get("duration_api_ms"), "models": models}
        time.sleep(20)
    raise RuntimeError("claude -p failed 3 times")


def run_query(q: str, rpc: Remote, args, out_dir: Path) -> dict:
    out_dir.mkdir(parents=True, exist_ok=True)
    t0 = time.time()
    sql = ldb.query_path(q).read_text()
    log: dict = {"q": q, "model": args.model, "k": args.k, "rounds": [], "llm_calls": 0, "cost_usd": 0.0, "executed": 0}
    if args.catalog:
        log["indexes_offered"] = True
    if args.blind:
        log["blind"] = True
    b = rpc.call("baseline", q=q, reps=args.reps, track=not args.blind, timeout=args.timeout)
    if not b.get("ok"):
        log["error"] = "baseline: " + str(b.get("msg") or b.get("error"))[:400]
        (out_dir / "log.json").write_text(json.dumps(log, indent=1))
        print(f"[q{q}] baseline failed: {log['error'][:160]}", flush=True)
        return log
    decl = (lambda ir: struct_verify.declare_indexes(ir, args.catalog) if ir else ir) if args.catalog else (lambda ir: ir)
    opt_ir = decl(b["ir"])   # with --indexes the start plan declares the catalog's indexes (rule 1 keeps the declarations)
    (out_dir / "optimizer_dbq.mlir").write_text(opt_ir)
    base_ms = b["exec_ms"]
    log["baseline_ms"] = base_ms
    stats = b.get("stats", "")
    best = {"ms": base_ms, "ir": opt_ir, "annotated": decl(b.get("annotated")), "actuals_md": b.get("actuals_md", ""), "round": 0}
    seen = {dbir_loop.canon(opt_ir)}
    ok0, opt_printed = dbir_loop.reprint_dbq(opt_ir)   # a patch that changes nothing comes back as this text
    if ok0:
        seen.add(dbir_loop.canon(opt_printed))
    feedback: list[str] = []
    doc = patch_doc(args.k, args.blind)
    for r in range(1, args.rounds + 1):
        src = best.get("annotated") or best["ir"]
        shown, ds_table = dbir_loop.hide_datasources(src)
        prompt = dbir_loop.build_prompt(sql, shown, stats, feedback, KNOBS, actuals_md=best.get("actuals_md", "") if best.get("annotated") else "", patch_doc=doc)
        prompt = prompt.replace("## Baseline qopt IR", f"## Current plan (LingoDB's own plan: {base_ms:.0f} ms; this plan: {best['ms']:.0f} ms)")
        prompt = re.sub(r"- Answer with one ```patch block[^\n]*\n", f"- Answer with {args.k} ```patch blocks as described above. Nothing else is parsed.\n", prompt)
        prompt = prompt.replace("- If you believe the baseline is already optimal, return it unchanged.\n", "- Do not return the plan unchanged: propose alternatives, they are measured.\n")
        if args.catalog:
            assert prompt.count(INDEX_CLOSED) == 1, "the sentence of knobs_dbq.md about index joins is not in the prompt"
            prompt = prompt.replace(INDEX_CLOSED, INDEX_OPEN)
        if args.blind:
            assert prompt.count(MEASURED_PARA) == 1, "the paragraph of knobs_dbq.md about rows_actual is not in the prompt"
            prompt = prompt.replace(MEASURED_PARA, BLIND_PARA)
            leak = [w for w in ("rows_actual", "Measured cardinalities", "tuple counting\n", "measured input", "actual rows") if w in prompt]
            assert not leak, f"--blind: the prompt still shows measured rows ({leak})"
        (out_dir / f"prompt_{r}.md").write_text(prompt)
        t1 = time.time()
        reply, usage = llm(prompt, args.model, args.effort)
        log["llm_calls"] += 1
        log["cost_usd"] += usage.get("total_cost_usd") or 0.0
        (out_dir / f"reply_{r}.md").write_text(reply)
        rnd: dict = {"round": r, "llm_seconds": time.time() - t1, "usage": usage, "candidates": []}
        blocks = dbir_loop._PATCH_BLOCK.findall(reply)[: args.k + 2]
        plans, idx = [], []
        for i, text in enumerate(blocks):
            c: dict = {"i": i, "patch": text.strip()[:1200]}
            rnd["candidates"].append(c)
            if not text.strip():
                c["status"] = "empty"
                continue
            try:
                ir, plog = patchmod.apply(src, text)
            except patchmod.PatchError as e:
                c.update(status="patch_error", error=str(e)[:300])
                continue
            except Exception as e:  # noqa: BLE001
                c.update(status="patch_error", error=f"{type(e).__name__}: {e}"[:300])
                continue
            ir = dbir_loop.strip_actuals(dbir_loop.restore_datasources(ir, ds_table))
            ok, ir_or_err = dbir_loop.reprint_dbq(ir)
            if not ok:
                m = re.search(r"error: (.*)", ir_or_err)
                c.update(status="parse_error", error=(m.group(1) if m else ir_or_err[-300:])[:300])
                continue
            ir = ir_or_err
            key = dbir_loop.canon(ir)
            if key in seen:
                c["status"] = "duplicate"
                continue
            seen.add(key)
            problems = struct_verify.verify(opt_ir, ir) + struct_verify.decision_problems(ir)
            if 'device = "gpu"' in ir:
                problems = ["`device` is not available on this CPU-only run"] + problems
            if problems:
                c.update(status="rejected", error=problems[0][:300])
                continue
            (out_dir / f"cand_{r}_{i}.mlir").write_text(ir)
            c["status"] = "to_run"
            plans.append(ir)
            idx.append(i)
        if plans:
            sw = rpc.call("sweep", q=q, plans=plans, reps=args.reps, budget=3 * best["ms"],
                          exec_timeout=max(30.0, 20 * base_ms / 1e3), timeout=args.timeout)
            res = sw.get("results") or [{"ok": False, "error": str(sw.get("error"))[:300]}] * len(plans)
            log["executed"] += len(plans)
            for i, ir, x in zip(idx, plans, res):
                c = rnd["candidates"][i]
                if x.get("ok"):
                    c.update(status="ok", ms=x["ms"])
                else:
                    err = str(x.get("error") or "")
                    wrong = "row" in err and ("differ" in err or "mismatch" in err) and "timeout" not in err
                    c.update(status="wrong_result" if wrong else "exec_error", error=err[:300])
            ok_c = [(rnd["candidates"][i]["ms"], i, ir) for i, ir in zip(idx, plans) if rnd["candidates"][i]["status"] == "ok"]
            if ok_c:
                ms, i, ir = min(ok_c)
                if ms < best["ms"] * ACCEPT:
                    tp = rpc.call("time_pair", q=q, ir_a=best["ir"], ir_b=ir, reps=args.pair_reps, timeout=args.timeout)
                    if tp.get("ok"):
                        rnd["pair"] = {"i": i, "best_ms": tp["a_ms"], "cand_ms": tp["b_ms"]}
                        if tp["b_ms"] < tp["a_ms"] * ACCEPT:
                            # --blind: the accepted plan is not executed with tuple counting; it is shown with the
                            # estimates it carries (those of the optimizer's plan, on the operators the patch kept)
                            tr = {} if args.blind else rpc.call("run", q=q, ir=ir, reps=1, track=True, timeout=args.timeout)
                            best = {"ms": tp["b_ms"], "ir": ir, "annotated": decl(tr.get("annotated")), "actuals_md": tr.get("actuals_md", ""), "round": r}
                            rnd["accepted"] = i
        st = Counter(c["status"] for c in rnd["candidates"])
        lines = []
        for c in rnd["candidates"]:
            what = " | ".join(l.strip() for l in c["patch"].splitlines() if l.strip() and not l.strip().startswith("#"))[:260]
            if c["status"] == "ok":
                lines.append(f"- `{what}`: correct, {c['ms']:.1f} ms" + (" -> accepted, it is the plan shown now" if rnd.get("accepted") == c["i"] else ""))
            elif c["status"] in ("duplicate", "empty"):
                lines.append(f"- `{what}`: wasted ({'changes nothing or repeats an earlier candidate' if c['status'] == 'duplicate' else 'empty block'})")
            else:
                lines.append(f"- `{what}`: {c['status'].replace('_', ' ')}: {c.get('error', '')[:220]}")
        if not blocks:
            lines.append("- (no ```patch block in the reply: nothing was measured)")
        feedback.append(f"Round {r} (the plan then: {rnd.get('pair', {}).get('best_ms', best['ms']):.1f} ms). Candidates and what happened:\n" + "\n".join(lines)
                        + ("\nThe `%names` of the plan shown now are those of the accepted candidate." if "accepted" in rnd else ""))
        log["rounds"].append(rnd)
        print(f"[q{q} r{r}] {len(blocks)} blocks: {dict(st)}" + (f" | accepted #{rnd['accepted']}: {best['ms']:.1f} ms" if "accepted" in rnd else f" | best stays {best['ms']:.1f} ms"), flush=True)
    (out_dir / "best.mlir").write_text(best["ir"])
    log["best_round"] = best["round"]
    if best["round"]:
        tp = rpc.call("time_pair", q=q, ir_a=opt_ir, ir_b=best["ir"], reps=args.final_reps, timeout=args.timeout)
        if tp.get("ok"):
            log["final"] = {"start_ms": tp["a_ms"], "best_ms": tp["b_ms"], "speedup": tp["a_ms"] / tp["b_ms"]}
        else:
            log["final"] = {"error": str(tp)[:300]}
    log["seconds"] = time.time() - t0
    (out_dir / "log.json").write_text(json.dumps(log, indent=1))
    f = log.get("final", {})
    print(f"[q{q}] LingoDB {base_ms:.1f} ms | " + (f"accepted plan of round {best['round']}: {f.get('start_ms', 0):.1f} -> {f.get('best_ms', 0):.1f} ms ({f.get('speedup', 0):.2f}x)" if best["round"] else "unchanged")
          + f" | {log['executed']} executed, {log['seconds'] / 60:.1f} min, ${log['cost_usd']:.3f}", flush=True)
    return log


def summary(out: Path, queries: list[str]) -> None:
    logs = []
    for q in queries:
        f = out / f"q{q}" / "log.json"
        if f.exists():
            logs.append(json.loads(f.read_text()))
    done = [lg for lg in logs if "baseline_ms" in lg]
    rows, sp, t_start, t_best = [], [], 0.0, 0.0
    status = Counter()
    for lg in done:
        f = lg.get("final") or {}
        s = f.get("speedup") if lg.get("best_round") and "speedup" in f else 1.0
        a = f.get("start_ms", lg["baseline_ms"])
        b = f.get("best_ms", a) if lg.get("best_round") else a
        sp.append(s); t_start += a; t_best += b
        for rnd in lg["rounds"]:
            status.update(c["status"] for c in rnd["candidates"])
        rows.append({"q": lg["q"], "lingodb_ms": a, "best_ms": b, "speedup": s, "round": lg.get("best_round", 0), "executed": lg["executed"], "cost_usd": lg["cost_usd"]})
    if not rows:
        return
    geo = math.exp(statistics.mean(math.log(x) for x in sp))
    tot = {"queries": len(rows), "geomean": geo, "total_start_ms": t_start, "total_best_ms": t_best, "total_speedup": t_start / t_best,
           "changed": sum(1 for r in rows if r["round"]), "at_least_1_05": sum(1 for x in sp if x >= 1.05), "at_most_0_95": sum(1 for x in sp if x <= 0.95),
           "max": max(sp), "min": min(sp), "candidates": dict(status), "executed": sum(r["executed"] for r in rows),
           "llm_calls": sum(lg["llm_calls"] for lg in done), "cost_usd": sum(lg["cost_usd"] for lg in done),
           "minutes": sum(lg.get("seconds", 0) for lg in done) / 60, "failed_baselines": [lg["q"] for lg in logs if "baseline_ms" not in lg]}
    md = [f"# {out.name}: {len(rows)} queries, model {done[0]['model']}, {done[0]['k']} candidates per round", "",
          "| Q | start plan ms | accepted plan ms | start / accepted | round | executed |", "|---|---|---|---|---|---|"]
    md += [f"| {r['q']} | {r['lingodb_ms']:.1f} | {r['best_ms']:.1f} | {r['speedup']:.2f}x | {r['round'] or ''} | {r['executed']} |" for r in rows]
    md += ["", f"- geo-mean start / accepted: {geo:.3f}x; total {t_start:.0f} ms -> {t_best:.0f} ms ({t_start / t_best:.3f}x); changed {tot['changed']}, "
               f"at >= 1.05x {tot['at_least_1_05']}, at <= 0.95x {tot['at_most_0_95']}, max {tot['max']:.2f}x, min {tot['min']:.2f}x",
           f"- candidates: {dict(status)}; executed {tot['executed']}; wrong results: {status.get('wrong_result', 0)}",
           f"- {tot['llm_calls']} model calls, ${tot['cost_usd']:.2f}; {tot['minutes']:.0f} min in all" + (f"; baselines that failed: {tot['failed_baselines']}" if tot["failed_baselines"] else "")]
    (out / "summary.md").write_text("\n".join(md) + "\n")
    (out / "summary.json").write_text(json.dumps({"total": tot, "rows": rows}, indent=1))


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", required=True)
    ap.add_argument("--queries", nargs="*")
    ap.add_argument("--model", default="haiku")
    ap.add_argument("--effort", default=None, help="claude -p --effort (the model's default when not given)")
    ap.add_argument("--rounds", type=int, default=3)
    ap.add_argument("--k", type=int, default=4, help="candidate patches per round")
    ap.add_argument("--reps", type=int, default=2, help="executions of a candidate in the sweep")
    ap.add_argument("--pair-reps", type=int, default=3)
    ap.add_argument("--final-reps", type=int, default=5)
    ap.add_argument("--tag", required=True)
    ap.add_argument("--resume", action="store_true", help="skip the queries that have a log.json")
    ap.add_argument("--timeout", type=float, default=3600, help="seconds to wait for one remote call")
    ap.add_argument("--local-rpc", type=Path, default=None)
    ap.add_argument("--rpc-dir", default=os.environ.get("JHUB_RPC_DIR", "dbq/rpc_ws"))
    ap.add_argument("--indexes", type=Path, default=None,
                    help="offer index nested-loop joins: a JSON file {workload: {table: {index: [key columns]}}} with the catalog's indexes "
                         "(ldb.table_indexes on the box); the plans declare them and the prompt says how an index join is written")
    ap.add_argument("--blind", action="store_true",
                    help="no measured row counts for the model: no tuple counting, the optimizer's estimates and the candidates' times only")
    args = ap.parse_args()
    if args.blind and args.indexes:
        ap.error("--blind with --indexes: the text that opens index joins refers to rows_actual")
    args.catalog = json.loads(args.indexes.read_text())[args.workload] if args.indexes else None
    ldb.set_workload(args.workload)
    qs = args.queries or ldb.all_queries()
    rpc = Remote(local_dir=args.local_rpc) if args.local_rpc else Remote(rpc_dir=args.rpc_dir)
    ping = rpc.call("ping", timeout=600)
    print("worker:", ping, flush=True)
    if ping.get("workload") != args.workload:
        print(f"the worker serves {ping.get('workload')}, not {args.workload}", file=sys.stderr)
        return 2
    out = RUNS / f"wide_{args.tag}"
    out.mkdir(parents=True, exist_ok=True)
    for q in qs:
        if args.resume and (out / f"q{q}" / "log.json").exists():
            continue
        try:
            run_query(q, rpc, args, out / f"q{q}")
        except Exception as e:  # noqa: BLE001  (one query must not end the run)
            if isinstance(e, RuntimeError) and re.search(r"\b(put|get) \S+ failed: 40[13]\b", str(e)):
                # The hub refuses the request (its tokens expire some hours after the login).
                # No record is written, so --resume takes this query and the following ones again.
                print(f"[q{q}] STOPPED: the hub refuses the request ({str(e)[:160]}); the run ends here", flush=True)
                summary(out, qs)
                return 3
            print(f"[q{q}] FAILED: {type(e).__name__}: {str(e)[:300]}", flush=True)
            (out / f"q{q}").mkdir(parents=True, exist_ok=True)
            (out / f"q{q}" / "log.json").write_text(json.dumps({"q": q, "model": args.model, "k": args.k, "rounds": [], "llm_calls": 0, "cost_usd": 0.0, "executed": 0, "error": f"{type(e).__name__}: {e}"[:400]}, indent=1))
        summary(out, qs)
    print((out / "summary.md").read_text() if (out / "summary.md").exists() else "no summary")
    return 0


if __name__ == "__main__":
    sys.exit(main())
