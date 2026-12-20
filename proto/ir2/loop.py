#!/usr/bin/env python3
"""dbq v2, the tuning loop over schedules: policies first, then a model that writes schedule lines.

The loop of proto/device/wide_loop.py showed the model the plan as IR text and took decision patches addressed to
printed SSA names. Here nothing of the IR goes to the model or comes back:

  round 0   no model: the default policies (proto/ir2/policy.py: restriction order by rank from counted
            selectivities with --stats, build side by the rows measured on the plan). Their candidates are executed
            and timed like any other, and the best becomes the plan if it is 3% ahead.
  rounds    the model reads the query, the schedule language (schedule_ref.md) and the current plan as names, regions
            and measured rows (view.py), and answers with `--k` ```schedule blocks. Each block is applied to the
            current plan by schedule.apply, re-printed by the dialect, checked against the OPTIMIZER's plan by the
            verifier (proto/lean_gate.py: the check proven sound in Lean, with the engine rules; nothing else judges a
            candidate), executed on the box (every result compared with DuckDB) and timed; the fastest, if 3% ahead and
            confirmed in interleaved pairs, becomes the plan.

Reported per query: the optimizer's plan against the accepted plan in `--final-reps` interleaved pairs, and, when a
model round improved on an accepted policy plan, the policy plan against the accepted plan in the same way (what the
model adds to the rules).

    JHUB_TOKEN_FILE=... python proto/ir2/loop.py --workload tpch10 --rpc-dir dbq/rpc_ws --tag haiku_tpch10_e9 \
        [--model haiku --rounds 3 --k 4 --stats proto/runs/device/rank_tpch10_e9/rank.json --queries 12 18] [--resume]
    --rounds 0: the policies only.

Output: proto/runs/device/ir2_<tag>/q<q>/{optimizer_dbq.mlir, prompt_r.md, reply_r.md, cand_r_i.mlir, cand_r_i.sched,
best.mlir, schedule.txt (the accepted plan as a complete schedule), log.json}, summary.{md,json} (the format of
wide_loop.py, so the same tools read both).
"""
from __future__ import annotations

import argparse
import json
import os
import random
import re
import sys
import time
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import dbir_loop  # noqa: E402
import ldb  # noqa: E402
import struct_verify as sv  # noqa: E402
from device import wide_loop as wl  # noqa: E402
from device.remote_rpc import Remote  # noqa: E402
import policy  # noqa: E402
import prompt as pr  # noqa: E402
from plan import Plan  # noqa: E402
from schedule import Keys, ScheduleError, apply, canonical, canonical_order, schedule_of  # noqa: E402
from plan import attr_lines  # noqa: E402
from view import number, rows_of  # noqa: E402

RUNS = HERE.parent / "runs" / "device"
ACCEPT = wl.ACCEPT


def est_rows(plan: Plan) -> dict[int, float]:
    """--blind: the optimizer's row estimate (`rows`) of every operator that has one, in the form of view.rows_of, so
    that the build-side policy decides on estimates where it would otherwise decide on measured rows."""
    out = {}
    for o in plan.ops:
        v = number(attr_lines(o), "rows")
        if v is not None:
            out[id(o)] = v
    return out


def decisions_key(ir: str) -> str:
    return json.dumps(canonical(Plan(ir)), sort_keys=True, default=str)


GATE = None         # the verifier (--gate lean, the default): proto/lean_gate.Gate, the function proven sound in Lean
ENGINE = "lingodb"   # --engine: "duckdb" runs the same loop on proto/duck/worker.py (join tree, build side, workers; --blind),
#                      "postgres" on proto/pg/pg_worker.py (join tree and the sides of every join; --blind)
#                      "datafusion" on proto/df/df_worker.py (join tree, build side, workers; --blind)
_ENGINE_LINES = {"duckdb": ("tree", "set", "workers"), "postgres": ("tree", "set"), "datafusion": ("tree", "set", "workers")}
_ENGINE_NAME = {"duckdb": "DuckDB", "postgres": "PostgreSQL", "datafusion": "DataFusion"}


def reprint(ir: str) -> tuple[bool, str]:
    """The plan as its engine's printer writes it. LingoDB: through the dialect (dbq-opt). DuckDB: the text is the
    schedule layer's own and no dialect prints it, so it is taken as it is."""
    return (True, ir) if ENGINE != "lingodb" else dbir_loop.reprint_dbq(ir)


def duck_key(ir: str) -> str:
    """What DuckDB or PostgreSQL is given of a plan: the join tree with every join written build side first (and, on
    PostgreSQL, its `method`), every scan's `access` and `access_index` (PostgreSQL), and the workers. The key list of a
    join is not passed on (the engine joins on every equality between the two inputs), so it is not in the key."""
    from plan import decisions
    p = Plan(ir)

    def tree(t):
        if t.kind != "join":   # a unary operator in the region (on PostgreSQL an outer, semi or anti join): with its decisions
            return t.name if t.kind == "leaf" else (t.name, sorted(decisions(t.op).items()) if t.op is not None else [], tree(t.kids[0]))
        a, b = tree(t.kids[0]), tree(t.kids[1])
        m = t.dec.get("method", "")
        return ("join", b, a, m) if t.dec.get("build", "left") == "right" else ("join", a, b, m)
    access = sorted((p.name[id(o)], tuple(sorted(decisions(o, ("access", "access_index")).items()))) for o in p.ops if o.kind == "scan")
    m = re.search(r"\bworkers = (\d+)", p.root.text)
    # the decisions of every named operator outside the trees too (PostgreSQL: the algorithm and the sides of an outer,
    # semi or anti join that consumes a region), so that two plans differing only there are not taken for one
    named = sorted((n, sorted(decisions(o).items())) for n, o in p.named.items() if o.kind not in ("scan", "result"))
    return json.dumps([[tree(r.tree) for r in p.regions], m.group(1) if m else None, [a for a in access if a[1]],
                       [x for x in named if x[1]]], default=str)


def duck_problems(text: str, ir: str, opt_ir: str) -> list[str]:
    """What a schedule may not ask of DuckDB (text only; the worker refuses the same things when it lowers the plan)."""
    out = []
    w, w0 = (re.search(r"dbq\.result .*\bworkers = (\d+)", x) for x in (ir, opt_ir))
    if w and w0 and int(w.group(1)) > int(w0.group(1)):
        out.append(f"workers {w.group(1)}: {_ENGINE_NAME.get(ENGINE, 'DuckDB')}'s own plan runs with {w0.group(1)} threads here, and a plan gets no more")
    for ln in text.splitlines():
        s = ln.split("#", 1)[0].strip()
        if not s:
            continue
        head = s.split(" ", 1)[0]
        if head not in _ENGINE_LINES[ENGINE]:
            out.append(f"`{head}`: this engine takes " + ("`tree`, `set (leaves) build = ...` and `workers`" if "workers" in _ENGINE_LINES[ENGINE]
                                                         else "`tree` and `set (leaves) build = ...`") + " lines only")
        elif re.search(r"\b(strategy|index|table|on)\s*=", s):
            out.append("this engine has hash joins only and derives the join keys itself: no `strategy`, `index`, `table` or `on=`")
        elif head == "set" and not (re.fullmatch(r"set\s+\([^()]*\)\s+build\s*=\s*(left|right)", s) or ENGINE == "postgres" and (
                re.fullmatch(r"set\s+\([^()]*\)\s+method\s*=\s*\"?\w+\"?", s)
                or re.fullmatch(r"set\s+[\w$.#]+\s+(access|access_index)\s*=\s*\"?[\w.$]+\"?", s))):
            out.append("`set`: only `set (leaf leaf ...) build = left|right` on this engine" if ENGINE != "postgres" else
                       "`set`: only `set (leaf leaf ...) build = left|right`, `set (leaf leaf ...) method = M`, `set NAME access = A` and "
                       "`set NAME access_index = INDEX` on this engine, one decision a line")
    if re.search(r"\bstrategy = (?!hash\b|full\b)\w+", ir):
        out.append("the plan has a join that is not a hash join")
    return out


RANDOM_KINDS = {"lingodb": (("tree", "order", "build"), (0.4, 0.4, 0.2)),
                "postgres": (("tree", "build", "method"), (0.4, 0.2, 0.2)),
                "duckdb": (("tree", "build"), (0.4, 0.2)), "datafusion": (("tree", "build"), (0.4, 0.2))}
RANDOM_METHODS = ("hash", "merge", "nested_loop")


def random_block(plan: Plan, rng: random.Random) -> str | None:
    """One schedule block drawn at random, from the decisions and with the weights proto/random_search.py drew its
    patches with: 0.4 a bushy join tree with random build sides for the region with the most leaves (three or more),
    among the trees its key equalities allow; 0.4 another evaluation order for the restrictions of one scan; 0.2 the
    other build side of one hash join among the inner joins. None when the plan offers nothing of the kind drawn.
    Only the decisions the engine takes are drawn: on DuckDB and DataFusion the join tree and the build side
    (the same weights, 0.4 and 0.2); on PostgreSQL also the algorithm of one inner join (0.2), one of hash, merge and
    nested loop other than the one the schedule set before. On LingoDB the draws are those of the runs before."""
    kinds, weights = RANDOM_KINDS[ENGINE]
    kind = rng.choices(kinds, weights=weights)[0]
    if kind == "tree":
        regs = [r for r in plan.regions if r.tree.kind != "leaf" and len(r.tree.leaves()) >= 3]
        if not regs:
            return None
        reg = max(regs, key=lambda r: len(r.tree.leaves()))
        keys = Keys(plan, reg)
        comps = [(lf.name, set(plan.avail(lf.op))) for lf in reg.tree.leaves()]
        while len(comps) > 1:
            pairs = [(i, j) for i in range(len(comps)) for j in range(i + 1, len(comps))
                     if any(c & comps[i][1] and c & comps[j][1] for c in keys.classes)]
            if not pairs:
                return None
            i, j = rng.choice(pairs)
            a, b = (comps[i], comps[j]) if rng.random() < 0.5 else (comps[j], comps[i])
            text = f"({a[0]} {b[0]}" + (" : build=right" if rng.random() < 0.5 else "") + ")"
            comps = [c for n, c in enumerate(comps) if n not in (i, j)] + [(text, a[1] | b[1])]
        return "tree " + comps[0][0]
    if kind == "order":
        scans = [(plan.name[id(o)], plan.restrictions(o)) for o in plan.ops if o.kind == "scan" and len(set(plan.restrictions(o))) >= 2]
        if not scans:
            return None
        name, items = rng.choice(scans)
        order = list(items)
        for _ in range(20):
            rng.shuffle(order)
            if order != items:
                break
        return f"order {name} [{' '.join(map(str, canonical_order(order)))}]"
    joins = [j for r in plan.regions if r.tree.kind != "leaf" for j in r.tree.joins()
             if j.op is not None and j.op.kind == "join" and j.on and j.dec.get("strategy", "hash") == "hash"]
    if not joins:
        return None
    j = rng.choice(joins)
    leaves = " ".join(lf.name for lf in j.leaves())
    if kind == "method":
        now = str(j.dec.get("method", "")).strip('"')
        return f"set ({leaves}) method = {rng.choice([m for m in RANDOM_METHODS if m != now])}"
    return f"set ({leaves}) build = {'left' if j.dec.get('build', 'left') == 'right' else 'right'}"


def candidate(text: str, best_ir: str, opt_ir: str, seen: set[str]) -> dict:
    """A block of schedule lines -> {"status": to_run, "ir": plan} or why it is not executed."""
    lines = [ln for ln in text.splitlines() if ln.strip() and not ln.strip().startswith("#")]
    if not lines:
        return {"status": "empty"}
    try:
        ir, _ = apply(best_ir, text, check=False)
    except ScheduleError as e:
        return {"status": "sched_error", "error": str(e)[:300]}
    except Exception as e:  # noqa: BLE001
        return {"status": "sched_error", "error": f"{type(e).__name__}: {e}"[:300]}
    if ENGINE != "lingodb":
        refused = duck_problems(text, ir, opt_ir)
        if refused:
            return {"status": "sched_error", "error": refused[0][:300]}
    ok, ir_or_err = reprint(ir)
    if not ok:
        m = re.search(r"error: (.*)", ir_or_err)
        return {"status": "parse_error", "error": (m.group(1) if m else ir_or_err[-300:])[:300]}
    ir = ir_or_err
    try:
        key = duck_key(ir) if ENGINE != "lingodb" else decisions_key(ir)
    except Exception as e:  # noqa: BLE001
        return {"status": "parse_error", "error": f"the re-printed plan is not read back: {type(e).__name__}: {e}"[:300]}
    if key in seen:
        return {"status": "duplicate"}
    seen.add(key)
    # The verifier is the Lean check alone; struct_verify.verify does not judge candidates. Decision values are closed by
    # the schedule layer (patch._set_attr), and the worker minimum is an engine rule of the check (engineOk).
    problems = ["`device` is not available on this CPU-only run"] if 'device = "gpu"' in ir else []
    lean = {}
    if GATE is not None:
        ok, why = GATE.check(opt_ir, ir)
        lean = {"lean": "accept" if ok else "reject: " + why[:200]}
        if not ok:
            problems.append("the Lean gate rejects it: " + why)
    if problems:
        return {"status": "rejected", "error": problems[0][:300], **lean}
    return {"status": "to_run", "ir": ir, **lean}


class UnderRpc:
    """The engine's requests for one query whose start plan is PostgreSQL's plan under some planner flags (a text that
    begins with pg_engine.UNDER, made by proto/pg/oracle_start.py): every plan text sent carries that line, so that
    the worker plans every candidate under the same flags."""

    def __init__(self, rpc, line: str):
        self.rpc, self.line = rpc, line

    def call(self, op: str, **kw):
        for k in ("ir", "ir_a", "ir_b"):
            if isinstance(kw.get(k), str):
                kw[k] = self.line + kw[k]
        if isinstance(kw.get("plans"), list):
            kw["plans"] = [self.line + x if isinstance(x, str) else x for x in kw["plans"]]
        return self.rpc.call(op, **kw)


def run_query(q: str, rpc: Remote, args, out_dir: Path) -> dict:
    out_dir.mkdir(parents=True, exist_ok=True)
    t0 = time.time()
    sql = ldb.query_path(q).read_text()
    log: dict = {"q": q, "model": args.model, "k": args.k, "interface": "schedule", "rounds": [], "llm_calls": 0, "cost_usd": 0.0, "executed": 0}
    under = ""      # pg_engine.UNDER and the flags, when the start plan is PostgreSQL's plan under some planner flags
    if args.blind:
        log["blind"] = True   # no tuple counting anywhere: estimates and times only
    b = rpc.call("baseline", q=q, reps=args.reps, track=not args.blind, timeout=args.timeout)
    if not b.get("ok"):
        log["error"] = "baseline: " + str(b.get("msg") or b.get("error"))[:400]
        (out_dir / "log.json").write_text(json.dumps(log, indent=1))
        print(f"[q{q}] baseline failed: {log['error'][:160]}", flush=True)
        return log
    decl = (lambda ir: sv.declare_indexes(ir, args.catalog) if ir else ir) if args.catalog else (lambda ir: ir)
    opt_ir = sv.dedupe_columns(decl(b["ir"]))[0]
    given = None
    ref_ir = None      # the reference of the check: the start plan (opt_ir), or with --check-default the optimizer's default plan
    if getattr(args, "start_dir", None):   # the loop starts from another plan of the query than the optimizer's default
        f = args.start_dir / f"q{q}" / "best.mlir"
        if not f.exists():
            log["error"] = f"start: {f} does not exist"
            (out_dir / "log.json").write_text(json.dumps(log, indent=1))
            print(f"[q{q}] no start plan in {args.start_dir}", flush=True)
            return log
        ok0, printed = reprint(opt_ir)
        (out_dir / "default_dbq.mlir").write_text(printed if ok0 else opt_ir)   # the optimizer's default plan, for the record
        if getattr(args, "check_default", False):   # the check keeps the optimizer's default plan as its reference
            ref_ir = printed if ok0 else opt_ir
        text = f.read_text()
        if ENGINE == "postgres" and text.startswith("// postgres-under"):   # PostgreSQL's plan under some planner flags: it is
            line, _, text = text.partition("\n")                         # the reference of the check, and every plan sent
            under = line + "\n"                                          # to the worker or written down carries the line
            rpc = UnderRpc(rpc, under)
            log["under"] = line[len("// postgres-under"):].strip()
        opt_ir = sv.dedupe_columns(decl(text))[0]
    ok0, printed = reprint(opt_ir)
    opt_ir = printed if ok0 else opt_ir          # the form every candidate has: printed by the dialect
    if ref_ir is not None:   # the start plan itself has to pass the check against the default plan, or nothing is tuned from it
        log["check_against"] = "default"
        if GATE is not None:
            ok, why = GATE.check(ref_ir, opt_ir)
            if not ok:
                log["error"] = "start plan rejected by the gate against the default plan: " + why[:300]
                (out_dir / "log.json").write_text(json.dumps(log, indent=1))
                print(f"[q{q}] start plan rejected: {why[:160]}", flush=True)
                return log
        (out_dir / "reference_dbq.mlir").write_text(ref_ir)
    ref = ref_ir if ref_ir is not None else opt_ir
    if getattr(args, "start_dir", None):   # its time, and its counted rows, measured as the default plan's are
        given = rpc.call("run", q=q, ir=opt_ir, reps=args.reps, track=not args.blind, timeout=args.timeout)
        if not given.get("ok"):
            log["error"] = "start plan: " + str(given.get("msg") or given.get("error"))[:400]
            (out_dir / "log.json").write_text(json.dumps(log, indent=1))
            print(f"[q{q}] start plan failed: {log['error'][:160]}", flush=True)
            return log
        log["start_dir"] = str(args.start_dir)
        log["default_ms"] = b["exec_ms"]
        b = {**b, "exec_ms": given["total_ms"], "annotated": given.get("annotated") or ""}
    (out_dir / "optimizer_dbq.mlir").write_text(under + opt_ir)
    base_ms = b["exec_ms"]
    log["baseline_ms"] = base_ms
    if ENGINE != "lingodb":
        log["engine"] = ENGINE
        log["native_ms"] = b.get("native_ms")    # the engine's own execution, nothing imposed (baseline_ms: its arrangement, imposed)
    best = {"ms": base_ms, "ir": opt_ir, "annotated": b.get("annotated") or "", "round": 0}
    seen = {duck_key(opt_ir) if ENGINE != "lingodb" else decisions_key(opt_ir)}
    feedback: list[str] = []
    policy_ir = None

    def measure(rnd: dict, texts: list[tuple[str, str]], r) -> None:
        """Candidates (label, schedule text) of one round: applied to the current plan, checked, executed, timed."""
        nonlocal best
        plans, idx = [], []
        for i, (label, text) in enumerate(texts):
            c = {"i": i, "schedule": text.strip()[:1200], **({"policy": label} if label else {})}
            c.update(candidate(text, best["ir"], ref, seen))
            rnd["candidates"].append(c)
            if c["status"] == "to_run":
                ir = c.pop("ir")
                (out_dir / f"cand_{r}_{i}.mlir").write_text(under + ir)
                (out_dir / f"cand_{r}_{i}.sched").write_text(text.strip() + "\n")
                plans.append(ir)
                idx.append(i)
        if not plans:
            return
        sw = rpc.call("sweep", q=q, plans=plans, reps=args.reps, budget=3 * best["ms"], exec_timeout=max(30.0, 20 * base_ms / 1e3), timeout=args.timeout)
        res = sw.get("results") or [{"ok": False, "error": str(sw.get("error"))[:300]}] * len(plans)
        log["executed"] += len(plans)
        for i, x in zip(idx, res):
            c = rnd["candidates"][i]
            if x.get("ok"):
                c.update(status="ok", ms=x["ms"])
            else:
                err = str(x.get("error") or "")
                wrong = "row" in err and ("differ" in err or "mismatch" in err) and "timeout" not in err
                c.update(status="wrong_result" if wrong else "exec_error", error=err[:300])
        ok_c = [(rnd["candidates"][i]["ms"], i, ir) for i, ir in zip(idx, plans) if rnd["candidates"][i]["status"] == "ok"]
        if not ok_c:
            return
        ms, i, ir = min(ok_c)
        if ms < best["ms"] * ACCEPT:
            tp = rpc.call("time_pair", q=q, ir_a=best["ir"], ir_b=ir, reps=args.pair_reps, timeout=args.timeout)
            if tp.get("ok"):
                rnd["pair"] = {"i": i, "best_ms": tp["a_ms"], "cand_ms": tp["b_ms"]}
                if tp["b_ms"] < tp["a_ms"] * ACCEPT:
                    tr = {} if args.blind else rpc.call("run", q=q, ir=ir, reps=1, track=True, timeout=args.timeout)
                    best = {"ms": tp["b_ms"], "ir": ir, "annotated": tr.get("annotated") or "", "round": r}
                    rnd["accepted"] = i

    def note(rnd: dict, r, n_blocks: int) -> None:
        st = Counter(c["status"] for c in rnd["candidates"])
        lines = []
        for c in rnd["candidates"]:
            what = " | ".join(ln.strip() for ln in c["schedule"].splitlines() if ln.strip() and not ln.strip().startswith("#"))[:260]
            if c["status"] == "ok":
                lines.append(f"- `{what}`: correct, {c['ms']:.1f} ms" + (" -> accepted, it is the plan shown now" if rnd.get("accepted") == c["i"] else ""))
            elif c["status"] in ("duplicate", "empty"):
                lines.append(f"- `{what}`: wasted ({'gives the current plan or a plan tried before' if c['status'] == 'duplicate' else 'empty block'})")
            else:
                lines.append(f"- `{what}`: {c['status'].replace('_', ' ').replace('sched error', 'refused')}: {c.get('error', '')[:220]}")
        if not n_blocks:
            lines.append("- (no ```schedule block in the reply: nothing was measured)")
        who = "Rules, without you" if r == 0 else f"Round {r}"
        feedback.append(f"{who} (the plan then: {rnd.get('pair', {}).get('best_ms', best['ms']):.1f} ms). Candidates and what happened:\n" + "\n".join(lines))
        log["rounds"].append(rnd)
        print(f"[q{q} r{r}] {n_blocks} blocks: {dict(st)}" + (f" | accepted #{rnd['accepted']}: {best['ms']:.1f} ms" if "accepted" in rnd else f" | best stays {best['ms']:.1f} ms"), flush=True)

    # with the Lean gate on LingoDB, a query is tuned only when its lifted plan lowers back to the optimizer's module
    # character for character (dbir_loop.lowers_back): then the start plan every candidate is checked against is the
    # optimizer's own plan, and the lift is not trusted
    tune = True
    if GATE is not None and ENGINE == "lingodb" and not given:
        log["lowers_back"] = bool(b.get("lowers_back"))
        if not b.get("lowers_back"):
            log["not_tuned"] = "the lifted plan does not lower back to the optimizer's module: " + str(b.get("lowers_back_why", "not checked"))[:300]
            print(f"[q{q}] not tuned: {log['not_tuned'][:160]}", flush=True)
            tune = False

    # round 0: the default policies
    plan0 = Plan(opt_ir)
    if not tune:
        cands = []
    elif args.blind:   # the build side by the optimizer's estimates; no rank order (its selectivities are counted on the data)
        cands = policy.candidates(plan0, est_rows(plan0), None)
    else:
        cands = policy.candidates(plan0, rows_of(plan0, best["annotated"]), args.stats)
    if cands:
        rnd = {"round": 0, "source": "policy", "candidates": []}
        measure(rnd, cands, 0)
        note(rnd, 0, len(cands))
        if "accepted" in rnd:
            best["round"] = "policy"
            policy_ir = best["ir"]
    rng = random.Random(f"{args.seed}:{q}") if args.model == "random" else None
    for r in range(1, (args.rounds if tune else 0) + 1):
        plan = Plan(best["ir"])
        if rng is not None:   # the control: k random schedules a round in place of the model's
            rnd = {"round": r, "source": "random", "candidates": []}
            texts, probe, tried = [], set(seen), 0
            while len(texts) < args.k and tried < 80:   # a draw that is refused or gives a plan tried before is drawn again
                tried += 1
                t = random_block(plan, rng)
                if t is None or t in texts:
                    continue
                c = candidate(t, best["ir"], ref, set(probe))
                if c["status"] == "to_run":
                    texts.append(t)
                    probe.add(decisions_key(c["ir"]) if ENGINE == "lingodb" else duck_key(c["ir"]))
            rnd["drawn"] = tried
            measure(rnd, [("", t) for t in texts], r)
            note(rnd, r, len(texts))
            continue
        if ENGINE == "duckdb":
            text = pr.build_duck(sql, plan, k=args.k, feedback=feedback, times=(base_ms, best["ms"]))
        elif ENGINE == "postgres":
            text = pr.build_pg(sql, plan, k=args.k, feedback=feedback, times=(base_ms, best["ms"]))
        elif ENGINE == "datafusion":
            text = pr.build_df(sql, plan, k=args.k, feedback=feedback, times=(base_ms, best["ms"]))
        else:
            text = pr.build(sql, plan, {} if args.blind else rows_of(plan, best["annotated"]), k=args.k, feedback=feedback, times=(base_ms, best["ms"]))
        if args.blind:
            leak = [w for w in ("MEASURED", "rows_actual", "not counted") if w in text]
            assert not leak, f"--blind: the prompt shows measured rows ({leak})"
        (out_dir / f"prompt_{r}.md").write_text(text)
        t1 = time.time()
        reply, usage = wl.llm(text, args.model, args.effort)
        log["llm_calls"] += 1
        log["cost_usd"] += usage.get("total_cost_usd") or 0.0
        (out_dir / f"reply_{r}.md").write_text(reply)
        rnd = {"round": r, "llm_seconds": time.time() - t1, "usage": usage, "candidates": []}
        bl = pr.blocks(reply)[: args.k + 2]
        measure(rnd, [("", t) for t in bl], r)
        note(rnd, r, len(bl))
    (out_dir / "best.mlir").write_text(under + best["ir"])
    (out_dir / "schedule.txt").write_text(schedule_of(Plan(best["ir"]), complete=True))
    log["best_round"] = best["round"]
    if best["round"]:
        tp = rpc.call("time_pair", q=q, ir_a=opt_ir, ir_b=best["ir"], reps=args.final_reps, timeout=args.timeout)
        log["final"] = {"start_ms": tp["a_ms"], "best_ms": tp["b_ms"], "speedup": tp["a_ms"] / tp["b_ms"]} if tp.get("ok") else {"error": str(tp)[:300]}
        if policy_ir is not None and best["ir"] != policy_ir:   # what the model's rounds add to the plan the rules gave
            (out_dir / "policy.mlir").write_text(under + policy_ir)
            tp = rpc.call("time_pair", q=q, ir_a=policy_ir, ir_b=best["ir"], reps=args.final_reps, timeout=args.timeout)
            log["final_over_policy"] = {"policy_ms": tp["a_ms"], "best_ms": tp["b_ms"], "speedup": tp["a_ms"] / tp["b_ms"]} if tp.get("ok") else {"error": str(tp)[:300]}
    log["seconds"] = time.time() - t0
    (out_dir / "log.json").write_text(json.dumps(log, indent=1))
    f = log.get("final", {})
    print(f"[q{q}] {_ENGINE_NAME.get(ENGINE, 'LingoDB')} {base_ms:.1f} ms | " + (f"accepted plan of round {best['round']}: {f.get('start_ms', 0):.1f} -> {f.get('best_ms', 0):.1f} ms ({f.get('speedup', 0):.2f}x)" if best["round"] else "unchanged")
          + (f" | over the policy plan {log['final_over_policy'].get('speedup', 0):.2f}x" if "final_over_policy" in log else "")
          + f" | {log['executed']} executed, {log['seconds'] / 60:.1f} min, ${log['cost_usd']:.3f}", flush=True)
    return log


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", required=True)
    ap.add_argument("--queries", nargs="*")
    ap.add_argument("--model", default="haiku", help="the model that writes the schedules; `random`: no model, --k schedule blocks a round drawn "
                                                     "at random (random_block), the control for what the model's reading of the plan adds")
    ap.add_argument("--seed", type=int, default=1130, help="--model random: the seed of the draws (per query: SEED:Q)")
    ap.add_argument("--effort", default=None)
    ap.add_argument("--rounds", type=int, default=3, help="model rounds after the policy round (0: the policies only)")
    ap.add_argument("--k", type=int, default=4, help="schedule blocks per round")
    ap.add_argument("--reps", type=int, default=2)
    ap.add_argument("--pair-reps", type=int, default=3)
    ap.add_argument("--final-reps", type=int, default=5)
    ap.add_argument("--stats", type=Path, default=None, help="rank.json of proto/rank_order.py for this workload: selectivity and cost per restriction (the order policy)")
    ap.add_argument("--indexes", type=Path, default=None, help="a JSON file {workload: {table: {index: [key columns]}}}: the plans declare these indexes and the view offers them")
    ap.add_argument("--blind", action="store_true",
                    help="no measured row count anywhere: no tuple counting, the view shows the optimizer's estimates, the build-side policy "
                         "decides on estimates and the rank policy is off (--stats is ignored)")
    ap.add_argument("--engine", choices=("lingodb", "duckdb", "postgres", "datafusion"), default="lingodb",
                    help="duckdb: the worker is proto/duck/worker.py; a schedule decides the join tree, the build sides and the workers; needs --blind. "
                         "postgres: the worker is proto/pg/pg_worker.py; a schedule decides the join tree and the sides of every join; needs --blind. "
                         "datafusion: the worker is proto/df/df_worker.py; the join tree, the build sides and the workers; needs --blind")
    ap.add_argument("--start-dir", type=Path, default=None,
                    help="start every query from DIR/q<Q>/best.mlir in place of the optimizer's plan (LingoDB): that plan is the reference of the "
                         "check and of the final timing; the optimizer's own plan is kept as default_dbq.mlir")
    ap.add_argument("--check-default", action="store_true",
                    help="with --start-dir: every candidate, and the start plan itself, is checked against the optimizer's default plan, "
                         "not against the start plan (the start plan stays the plan the loop improves on and times against)")
    ap.add_argument("--gate", choices=("lean", "none"), default="lean", help="lean (default): every candidate has to pass the verifier, the "
                    "check proven sound in Lean (proto/lean_gate.py, proofs/.lake/build/bin/dbqcheck); its verdict is logged for every candidate. "
                    "none: an ablation, nothing is checked before execution")
    ap.add_argument("--tag", required=True)
    ap.add_argument("--resume", action="store_true")
    ap.add_argument("--timeout", type=float, default=3600)
    ap.add_argument("--local-rpc", type=Path, default=None)
    ap.add_argument("--rpc-dir", default=os.environ.get("JHUB_RPC_DIR", "dbq/rpc_ws"))
    args = ap.parse_args()
    args.catalog = json.loads(args.indexes.read_text())[args.workload] if args.indexes else None
    args.stats = policy.load_stats(args.stats) if args.stats else None
    global ENGINE, GATE
    ENGINE = args.engine
    if args.gate == "lean":
        from lean_gate import Gate
        GATE = Gate()
    if ENGINE != "lingodb" and not args.blind:
        print(f"--engine {ENGINE} needs --blind: nothing is counted on that engine", file=sys.stderr)
        return 2
    ldb.set_workload(args.workload)
    qs = args.queries or ldb.all_queries()
    rpc = Remote(local_dir=args.local_rpc) if args.local_rpc else Remote(rpc_dir=args.rpc_dir)
    ping = rpc.call("ping", timeout=600)
    print("worker:", ping, flush=True)
    if ping.get("workload") != args.workload:
        print(f"the worker serves {ping.get('workload')}, not {args.workload}", file=sys.stderr)
        return 2
    if ping.get("engine", "lingodb") != ENGINE:
        print(f"the worker runs {ping.get('engine', 'lingodb')}, not {ENGINE}", file=sys.stderr)
        return 2
    out = RUNS / f"ir2_{args.tag}"
    out.mkdir(parents=True, exist_ok=True)
    for q in qs:
        if args.resume and (out / f"q{q}" / "log.json").exists():
            continue
        try:
            run_query(q, rpc, args, out / f"q{q}")
        except Exception as e:  # noqa: BLE001  (one query must not end the run)
            if isinstance(e, RuntimeError) and re.search(r"\b(put|get) \S+ failed: 40[13]\b", str(e)):
                print(f"[q{q}] STOPPED: the hub refuses the request ({str(e)[:160]}); the run ends here", flush=True)
                wl.summary(out, qs)
                return 3
            print(f"[q{q}] FAILED: {type(e).__name__}: {str(e)[:300]}", flush=True)
            (out / f"q{q}").mkdir(parents=True, exist_ok=True)
            (out / f"q{q}" / "log.json").write_text(json.dumps({"q": q, "model": args.model, "k": args.k, "rounds": [], "llm_calls": 0, "cost_usd": 0.0, "executed": 0,
                                                                "error": f"{type(e).__name__}: {e}"[:400]}, indent=1))
        wl.summary(out, qs)
    print((out / "summary.md").read_text() if (out / "summary.md").exists() else "no summary")
    return 0


if __name__ == "__main__":
    sys.exit(main())
