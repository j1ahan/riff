#!/usr/bin/env python3
"""dbquery_ir prototype: LLM edits LingoDB's optimized relational-algebra IR
(the "qopt" snapshot = relalg + decision attributes), the compiler lowers it,
results are differentially tested against DuckDB, and runtime is measured.

Loop per query:
  1. run baseline SQL through LingoDB with snapshots -> baseline qopt IR + time
  2. ask the LLM for an edited qopt IR (whole module), given SQL, schema stats,
     the IR, and a description of the decision knobs
  3. run the edited IR with LINGODB_SKIP_OPTIMIZER=1 (verifier + lowering + exec)
  4. check result vs DuckDB; keep the best correct variant; feed errors back
"""
from __future__ import annotations

import argparse
import json
import os
import re
import statistics
import subprocess
import sys
import time
from pathlib import Path

import ldb
import reference
import struct_verify
import actuals
import rule_agent

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "proto" / "runs"
KNOBS_DOCS = {"relalg": ROOT / "proto" / "knobs.md", "dbq": ROOT / "proto" / "knobs_dbq.md"}
KNOBS_DOC = KNOBS_DOCS["dbq"]
KNOBS_PATCH = Path(__file__).resolve().parent / "knobs_patch.md"
MLIR_DB_OPT = ldb.DBQ_OPT


def reprint_dbq(ir: str) -> tuple[bool, str]:
    """Parse and re-print dbq text with dbq-opt (no passes): a canonical form that removes the LLM's
    formatting liberties (`!db.decimal<19,0>` vs `<19, 0>`, extra spaces) before structural comparison."""
    p = subprocess.run([str(MLIR_DB_OPT)], input=ir, capture_output=True, text=True, env=ldb._base_env())
    return (True, p.stdout) if p.returncode == 0 else (False, p.stderr[-2500:])


def lift_to_dbq(relalg_ir: str) -> str:
    """relalg (qopt) -> dbq via mlir-db-opt --relalg-to-dbq."""
    p = subprocess.run([str(MLIR_DB_OPT), "--relalg-to-dbq"], input=relalg_ir, capture_output=True, text=True,
                       env=ldb._base_env())
    if p.returncode != 0:
        raise RuntimeError("relalg-to-dbq failed: " + p.stderr[-800:])
    import struct_verify   # a column LingoDB's optimizer lists in two scans (TPC-H Q8) is kept in the scan that owns it
    return struct_verify.dedupe_columns(p.stdout)[0]


def lowers_back(relalg_ir: str, dbq_ir: str) -> tuple[bool, str]:
    """Whether a lifted plan lowers back to the optimizer's module, character for character: `dbq-opt --dbq-to-relalg`
    of the lifted plan against the canonical print (`dbq-opt` with no pass) of the optimizer's relational algebra. When
    it does, the start plan a tuner is checked against is the optimizer's plan, and the lift is not trusted."""
    a = subprocess.run([str(MLIR_DB_OPT)], input=relalg_ir, capture_output=True, text=True, env=ldb._base_env())
    b = subprocess.run([str(MLIR_DB_OPT), "--dbq-to-relalg"], input=dbq_ir, capture_output=True, text=True, env=ldb._base_env())
    if a.returncode or b.returncode:
        return False, "does not print: " + (a.stderr or b.stderr)[-200:]
    if a.stdout == b.stdout:
        return True, ""
    la, lb = a.stdout.splitlines(), b.stdout.splitlines()
    i = next((k for k, (x, y) in enumerate(zip(la, lb)) if x != y), min(len(la), len(lb)))
    return False, f"differs from line {i + 1} on: {(la[i] if i < len(la) else '')[:100]!r} / {(lb[i] if i < len(lb) else '')[:100]!r}"


LAST_USAGE: dict = {}


def _openrouter_key() -> str:
    key = os.environ.get("OPENROUTER_API_KEY") or os.environ.get("OPEN_ROUTER_KEY")
    if key:
        return key
    for cfg in (Path.home() / ".config" / "fish" / "config.fish", Path.home() / ".config" / "fish" / "secrets.fish"):
        if cfg.exists():  # or in a fish configuration file
            m = re.search(r'(?:OPENROUTER_API_KEY|OPEN_ROUTER_KEY)[ =]+"?([^"\s]+)"?', cfg.read_text())
            if m:
                return m.group(1)
    raise RuntimeError("OPENROUTER_API_KEY / OPEN_ROUTER_KEY not set (env or ~/.config/fish/{config,secrets}.fish)")


def llm_openrouter(prompt: str, model: str, timeout: int = 900, provider: list[str] | None = None) -> str:
    """Pure-generation call through OpenRouter's OpenAI-compatible chat endpoint (no tools).
    `provider` pins the serving providers in order (no fallback): OpenRouter routes to a dozen hosts
    with different quantizations, and one unpinned run returned replies with dropped characters
    (`tuples.retun`, `@ s_nationkey`) in 23 of 66 candidates."""
    import urllib.request
    payload = {"model": model, "messages": [{"role": "user", "content": prompt}],
               "temperature": 0.2, "max_tokens": 40000}
    if provider:
        payload["provider"] = {"order": provider, "allow_fallbacks": False}
    body = json.dumps(payload).encode()
    req = urllib.request.Request("https://openrouter.ai/api/v1/chat/completions", data=body, headers={
        "Authorization": f"Bearer {_openrouter_key()}", "Content-Type": "application/json"})   # no identifying headers
    last_err = None
    for _ in range(3):
        try:
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                d = json.loads(resp.read())
            if "error" in d:
                raise RuntimeError(str(d["error"])[:300])
            LAST_USAGE.clear()
            LAST_USAGE.update(d.get("usage", {}))
            LAST_USAGE["provider"] = d.get("provider")
            LAST_USAGE["finish_reason"] = (d["choices"][0].get("finish_reason") if d.get("choices") else None)
            return d["choices"][0]["message"]["content"] or ""
        except Exception as e:  # noqa: BLE001 - retry transient failures
            last_err = e
            time.sleep(10)
    raise RuntimeError(f"openrouter failed: {last_err}")


_NEUTRAL_CWD: list[str] = []


def neutral_cwd() -> str:
    """An empty directory outside the repository for `claude -p`. Started inside the repository, the CLI puts the
    working directory, the git status and the last five commit messages into the model's context, whatever
    --tools says, and the commit messages of this repository state results ("on TPC-H the restriction order is the
    main lever (Q12, Q19)")."""
    if not _NEUTRAL_CWD:
        import tempfile
        d = Path(tempfile.gettempdir()) / "dbq_llm_cwd"   # one fixed name: the CLI keeps a project entry per directory
        d.mkdir(exist_ok=True)
        if any(d.iterdir()):
            raise RuntimeError(f"{d} is not empty: the LLM would see its files")
        _NEUTRAL_CWD.append(str(d))
    return _NEUTRAL_CWD[0]


def llm(prompt: str, model: str, timeout: int = 600, no_tools: bool = False, backend: str = "claude",
        provider: list[str] | None = None) -> str:
    """Call the LLM: local claude CLI (default) or OpenRouter."""
    if backend == "openrouter":
        return llm_openrouter(prompt, model, provider=provider)
    cmd = ["claude", "-p", "--model", model, "--output-format", "json"] + (["--tools", ""] if no_tools else [])
    for attempt in range(3):  # a hung or failed `claude -p` is retried instead of failing the query
        try:
            p = subprocess.run(cmd, input=prompt, capture_output=True, text=True, timeout=timeout, cwd=neutral_cwd())
        except subprocess.TimeoutExpired:
            print(f"  claude -p timed out after {timeout}s (attempt {attempt + 1}/3)", file=sys.stderr)
            continue
        if p.returncode == 0:
            # json output: the reply text plus the call's token usage and cost (recorded in LAST_USAGE for the logs)
            try:
                d = json.loads(p.stdout)
                u = d.get("usage") or {}
                LAST_USAGE.clear()
                LAST_USAGE.update({"input_tokens": u.get("input_tokens"), "output_tokens": u.get("output_tokens"),
                                   "cache_read_input_tokens": u.get("cache_read_input_tokens"),
                                   "cache_creation_input_tokens": u.get("cache_creation_input_tokens"),
                                   "total_cost_usd": d.get("total_cost_usd"), "duration_api_ms": d.get("duration_api_ms"),
                                   "model": model})
                return d.get("result") or ""
            except (json.JSONDecodeError, AttributeError):
                return p.stdout
        print(f"  claude -p failed (attempt {attempt + 1}/3): {p.stderr[:300]}", file=sys.stderr)
        time.sleep(30)
    raise RuntimeError("claude -p failed 3 times (timeout or non-zero exit)")


_PATCH_BLOCK = re.compile(r"```patch[ \t]*\n(.*?)```", re.S)


def extract_patch(text: str) -> str | None:
    """The last ```patch block of a reply (proto/patch.py syntax), None if there is none."""
    m = _PATCH_BLOCK.findall(text)
    return m[-1] if m else None


def candidate_from_reply(reply: str, base_ir: str) -> tuple[str | None, str, str]:
    """-> (ir, form, note). form is "patch" (a ```patch block applied to base_ir; note = the applied directives),
    "mlir" (a ```mlir block) or "none". A patch that does not apply gives (None, "patch", <error for the LLM>)."""
    import patch as patchmod
    p = extract_patch(reply)
    if p is not None:
        try:
            ir, log = patchmod.apply(base_ir, p)
            return ir, "patch", "; ".join(log)
        except patchmod.PatchError as e:
            return None, "patch", str(e)
    ir = extract_mlir(reply)
    return ir, ("mlir" if ir is not None else "none"), ""


_WORKERS = re.compile(r"dbq\.result\b[^\n]*\bworkers = (\d+)")


def plan_workers(ir: str) -> str | None:
    """The `workers` decision on dbq.result (LingoDB worker threads for this plan), None if the plan has none."""
    m = _WORKERS.search(ir)
    return m.group(1) if m else None


def extract_mlir(text: str) -> str | None:
    m = re.findall(r"```(?:mlir)?\n(.*?)```", text, re.S)
    if m:
        best = max(m, key=len)
        # nested fences (a ```mlir block inside a longer fenced block) leave stray fence lines behind
        return "\n".join(l for l in best.splitlines() if not re.match(r"^\s*`{3,}\w*\s*$", l))
    if "module" in text and "func.func" in text:  # unterminated fence: strip fence lines and use the rest
        return "\n".join(l for l in text.splitlines() if not re.match(r"^\s*`{3,}\w*\s*$", l))
    return None


def median_exec(run_fn, n: int) -> tuple[ldb.RunResult, float | None]:
    times = []
    last = None
    for _ in range(n):
        last = run_fn()
        if not last.ok or last.exec_ms is None:
            return last, None
        times.append(last.exec_ms)
    return last, statistics.median(times)


def interleaved_timing(ir_a: str, ir_b: str, n: int, parallelism) -> tuple[float, float]:
    """Alternate A/B executions to cancel drift; return medians (ms)."""
    ta, tb = [], []
    pa, pb = plan_workers(ir_a) or parallelism, plan_workers(ir_b) or parallelism   # the plan's own `workers` decision
    for _ in range(n):
        ta.append(ldb.run_mlir(ir_a, skip_optimizer=True, parallelism=pa).exec_ms)
        tb.append(ldb.run_mlir(ir_b, skip_optimizer=True, parallelism=pb).exec_ms)
    return statistics.median(ta), statistics.median(tb)


_DS_RE = re.compile(r'(table_identifier = "(\w+)"[^\n]*?datasource: )"([0-9A-Fa-f]+)"')


def hide_datasources(ir: str) -> tuple[str, dict[str, str]]:
    """Replace opaque datasource hex strings by placeholders the LLM cannot corrupt."""
    table: dict[str, str] = {}
    seen: dict[str, int] = {}

    def sub(m):
        # one placeholder per scan occurrence: the same table may be scanned several times with
        # different pushed-down restrictions (TPC-H Q22 scans customer twice with different hex)
        n = seen[m.group(2)] = seen.get(m.group(2), 0) + 1
        key = f"<DATASOURCE:{m.group(2)}#{n}>"
        table[key] = m.group(3)
        return f'{m.group(1)}"{key}"'

    return _DS_RE.sub(sub, ir), table


def restore_datasources(ir: str, table: dict[str, str]) -> str:
    for key, hexs in table.items():
        ir = ir.replace(f'"{key}"', f'"{hexs}"')
    return ir


def canon(ir: str) -> str:
    return "\n".join(l.strip() for l in ir.strip().splitlines() if l.strip())


_ACT_ATTR = r"(\[[^\]]*\]|-?\d+ : i64)"


def strip_actuals(ir: str) -> str:
    """Remove the read-only rows_actual attributes the LLM copied from the annotated start plan."""
    ir = re.sub(rf",\s*rows_actual = {_ACT_ATTR}", "", ir)
    ir = re.sub(rf"rows_actual = {_ACT_ATTR},\s*", "", ir)
    ir = re.sub(rf"\s*attributes \{{rows_actual = {_ACT_ATTR}\}}", "", ir)
    ir = re.sub(rf"\{{rows_actual = {_ACT_ATTR}\}}\s*", "", ir)
    return ir


def build_prompt(sql: str, ir: str, stats: str, feedback: list[str], knobs_doc: Path = KNOBS_DOC,
                 actuals_md: str = "", patch_doc: str = "") -> str:
    """patch_doc: the decision-patch syntax (proto/knobs_patch.md); when given, the LLM answers with a ```patch block
    (proto/patch.py applies it to the shown plan) and a full ```mlir module stays the fallback."""
    knobs = knobs_doc.read_text() if knobs_doc.exists() else ""
    answer_rule = ("- Answer with one ```patch block (see below), or with exactly one complete MLIR module in a ```mlir block "
                   "when a patch cannot express the change. Nothing else is parsed." if patch_doc else
                   "- Output exactly one MLIR module in a ```mlir fenced block. Nothing else is parsed.")
    fb = "\n\n".join(feedback[-3:])
    measured = ""
    if actuals_md:
        measured = f"""
## Measured cardinalities (this exact plan was executed once with tuple counting)
Every operator in the IR below carries `rows_actual` (measured output rows) next to the optimizer's
`rows` estimate. Decide build sides and join order from `rows_actual`, not from `rows`.
`rows_actual` is read-only: copy it or drop it, never change it.

{actuals_md}
"""
    return f"""You are optimizing the physical execution of one analytical SQL query inside LingoDB,
an MLIR-based compiling query engine. You are given LingoDB's *already optimized*
IR. The compiler will NOT re-run its optimizer on your output: it will verify your IR,
lower it to sub-operators and machine code, and execute it. Your edits are therefore
physical decisions, not hints.

## Decision knobs you may change
{knobs}

{patch_doc}
## Hard rules
{answer_rule}
- `datasource: "<DATASOURCE:table>"` placeholders are opaque; copy them verbatim.
- Preserve query semantics exactly (same result rows, up to row order unless ORDER BY).
- Do not invent operations, attributes, or column names that do not exist in the input.
- Keep SSA well-formed: every %value defined before use, each defined once.
- If you believe the baseline is already optimal, return it unchanged.

## SQL
```sql
{sql}
```

## Table statistics
{stats}
{measured}
## Baseline qopt IR
```mlir
{ir}
```
{('## Feedback from previous attempts' + chr(10) + fb) if fb else ''}
"""


def table_stats() -> str:
    cols, rows = reference.duck_rows(
        "select table_name, estimated_size from duckdb_tables() order by table_name")
    return "\n".join(f"- {t}: {n} rows" for t, n in rows)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--query", required=True, help="query id: TPC-H 1..22, JOB 1a..33c")
    ap.add_argument("--workload", choices=list(ldb.WORKLOADS), default=ldb.WORKLOAD)
    ap.add_argument("--rounds", type=int, default=3)
    ap.add_argument("--reps", type=int, default=3, help="timing repetitions (median)")
    ap.add_argument("--model", default="claude-opus-5-5")
    ap.add_argument("--backend", choices=["claude", "openrouter", "rule"], default="claude",
                    help="rule: proto/rule_agent.py (hash the smaller measured input; needs --actuals)")
    ap.add_argument("--no-tools", action="store_true", help="run claude -p with --tools \"\" (pure generation; default keeps the CLI's default tool set, which can read the repo but not execute)")
    ap.add_argument("--no-patch", action="store_true", help="the LLM answers with a full module only (no decision-patch syntax, proto/patch.py, in the prompt)")
    ap.add_argument("--parallelism", default=None, help="LingoDB workers; default: DBIR_PARALLELISM env or OFF")
    ap.add_argument("--dry-run", action="store_true", help="baseline + IR dump only, no LLM")
    ap.add_argument("--start-ir", type=Path, default=None,
                    help="start the LLM from this (e.g. degraded) qopt IR instead of LingoDB's optimizer output")
    ap.add_argument("--provider", type=lambda v: [x for x in v.split(",") if x], default=None,
                    help="openrouter only: comma-separated provider order, no fallback (e.g. Baidu,StreamLake)")
    ap.add_argument("--tag", default="")
    ap.add_argument("--replay-from", type=Path, default=None,
                    help="debug: instead of calling the LLM, reuse reply_<r>.md from this earlier run directory")
    ap.add_argument("--ir", choices=["relalg", "dbq"], default="dbq", help="IR level the LLM edits")
    ap.add_argument("--actuals", action="store_true",
                    help="phase C: run the start plan (and every correct candidate) with tuple tracking and show "
                         "rows_actual + an estimation-error table to the LLM")
    args = ap.parse_args()
    ldb.set_workload(args.workload)
    knobs_doc = KNOBS_DOCS[args.ir]

    q = args.query
    sql = ldb.query_path(q).read_text()
    run_dir = OUT / f"q{q}{('_' + args.tag) if args.tag else ''}_{time.strftime('%Y%m%d-%H%M%S')}"
    run_dir.mkdir(parents=True, exist_ok=True)
    log = {"query": q, "model": args.model, "attempts": [], "start_ir": str(args.start_ir) if args.start_ir else None}

    # 1. baseline
    snap = run_dir / "baseline_snapshots"
    base = ldb.run_sql_file(ldb.query_path(q), snapshot_dir=snap, parallelism=args.parallelism)
    if not base.ok:
        print("baseline failed:\n", base.stderr[-3000:])
        return 1
    opt_ir = ldb.strip_locations(ldb.snapshot("qopt", snap))
    (run_dir / "optimizer_qopt.mlir").write_text(opt_ir)
    if args.ir == "dbq":
        opt_ir = lift_to_dbq(opt_ir)
        (run_dir / "optimizer_dbq.mlir").write_text(opt_ir)
    base_ir = args.start_ir.read_text() if args.start_ir else opt_ir
    (run_dir / "baseline_qopt.mlir").write_text(base_ir)
    if args.start_ir:
        base = ldb.run_mlir(base_ir, skip_optimizer=True, parallelism=args.parallelism)
        if not base.ok:
            print("start IR failed:\n", base.stderr[-3000:])
            return 1
    _, base_med = median_exec(
        lambda: ldb.run_mlir(base_ir, skip_optimizer=True, parallelism=args.parallelism), args.reps)
    ref_cols, ref_rows = reference.duck_rows(sql)
    ok, msg = reference.compare(base.rows, ref_rows, reference.has_order_by(sql))
    print(f"[baseline] exec={base_med:.2f}ms correct={ok} ({msg})")
    log["baseline"] = {"exec_ms": base_med, "correct": ok, "msg": msg, "timing": base.timing}

    # sanity: re-running the baseline IR through run-mlir must reproduce it
    rerun = ldb.run_mlir(base_ir, skip_optimizer=True, parallelism=args.parallelism)
    ok2, msg2 = reference.compare(rerun.rows, ref_rows, reference.has_order_by(sql)) if rerun.ok else (False, rerun.stderr[-1500:])
    print(f"[baseline via run-mlir] ok={rerun.ok} correct={ok2} exec={rerun.exec_ms} ({msg2})")
    log["baseline_rerun"] = {"ok": rerun.ok, "correct": ok2, "exec_ms": rerun.exec_ms, "msg": msg2}
    if args.dry_run:
        (run_dir / "log.json").write_text(json.dumps(log, indent=2))
        return 0

    # 2-4. LLM loop
    stats = table_stats()
    feedback: list[str] = []
    best = {"exec_ms": base_med, "ir": base_ir, "attempt": 0}
    annotated: dict[str, tuple[str, str]] = {}  # canon(ir) -> (ir with rows_actual, summary markdown)
    if args.actuals and args.ir == "dbq":
        ann, st, tres = actuals.annotate(base_ir)
        if tres.ok and st:
            annotated[canon(base_ir)] = (ann, actuals.summary(st))
            (run_dir / "baseline_actuals.mlir").write_text(ann)
            (run_dir / "actuals_0.md").write_text(actuals.summary(st))
            log["baseline"]["actuals"] = [{"op": s.result, "kind": s.kind, "est": s.est, "actual": s.actual} for s in st]
            print(f"[actuals] start plan tracked: {len(st)} ops, max q-error "
                  f"{max((s.qerror or 0) for s in st):.0f}x")
        else:
            print("[actuals] tracking the start plan failed:", tres.stderr[-500:])
    for r in range(1, args.rounds + 1):
        src = base_ir if r == 1 else best["ir"]
        shown_src, act_md = annotated.get(canon(src), (src, ""))
        shown_ir, ds_table = hide_datasources(shown_src)
        prompt = build_prompt(sql, shown_ir, stats, feedback, knobs_doc, actuals_md=act_md,
                              patch_doc="" if (args.no_patch or args.backend == "rule") else KNOBS_PATCH.read_text())
        (run_dir / f"prompt_{r}.md").write_text(prompt)
        t0 = time.time()
        if args.replay_from:
            reply = (args.replay_from / f"reply_{r}.md").read_text()
        else:
            reply = (rule_agent.reply(shown_ir) if args.backend == "rule" else
                     llm(prompt, args.model, no_tools=args.no_tools, backend=args.backend, provider=args.provider))
        llm_s = time.time() - t0
        (run_dir / f"reply_{r}.md").write_text(reply)
        ir, form, note = candidate_from_reply(reply, shown_src)
        attempt = {"round": r, "llm_seconds": llm_s, "usage": dict(LAST_USAGE), "form": form}
        if ir is None:
            attempt.update(status="patch_error" if form == "patch" else "unchanged", error=note)
            if form == "patch":
                (run_dir / f"patch_{r}.txt").write_text(extract_patch(reply) or "")
            feedback.append(f"Attempt {r}: your patch does not apply: {note}" if form == "patch" else
                            f"Attempt {r}: no patch or module in your reply, the current best plan stays.")
            log["attempts"].append(attempt)
            print(f"[round {r}] {'patch error: ' + note[:120] if form == 'patch' else 'kept (no block)'}")
            continue
        if form == "patch":
            attempt["patch"] = note
            (run_dir / f"patch_{r}.txt").write_text(extract_patch(reply) or "")
        ir = restore_datasources(ir, ds_table)
        if args.actuals:
            ir = strip_actuals(ir)
        (run_dir / f"candidate_{r}.mlir").write_text(ir)
        if canon(ir) == canon(best["ir"]):
            attempt.update(status="unchanged")
            feedback.append(f"Attempt {r}: you returned the current best IR unchanged.")
            log["attempts"].append(attempt)
            print(f"[round {r}] unchanged (identical to current best)")
            continue
        ok_parse, ir_or_err = reprint_dbq(ir)
        if not ok_parse:
            attempt.update(status="compile_or_run_error", error=ir_or_err)
            feedback.append(f"Attempt {r}: your IR does not parse:\n```\n{ir_or_err}\n```")
            log["attempts"].append(attempt)
            print(f"[round {r}] parse error")
            continue
        ir = ir_or_err
        (run_dir / f"candidate_{r}.mlir").write_text(ir)
        if canon(ir) == canon(best["ir"]):
            attempt.update(status="unchanged")
            feedback.append(f"Attempt {r}: you returned the current best IR unchanged.")
            log["attempts"].append(attempt)
            print(f"[round {r}] unchanged (identical to current best after re-printing)")
            continue
        problems = struct_verify.verify(base_ir, ir)
        if problems:
            attempt.update(status="semantic_change", problems=problems)
            feedback.append(f"Attempt {r}: rejected by the structural verifier before execution. Only decisions "
                            f"(strategy / build, top-k strategy) and the join-tree shape may change; "
                            f"semantic operators must stay as they are:\n- " + "\n- ".join(problems))
            log["attempts"].append(attempt)
            print(f"[round {r}] SEMANTIC CHANGE rejected: {problems[0][:160]}")
            continue
        # in --actuals mode this run also counts tuples (its timing is not used; interleaved_timing is)
        res = ldb.run_mlir(ir, skip_optimizer=True, parallelism=plan_workers(ir) or args.parallelism,
                           track=bool(args.actuals), annotate=bool(args.actuals))
        if not res.ok:
            err = (res.stderr or res.stdout)[-2500:]
            attempt.update(status="compile_or_run_error", error=err)
            feedback.append(f"Attempt {r}: the compiler rejected or failed on your IR:\n```\n{err}\n```")
            log["attempts"].append(attempt)
            print(f"[round {r}] compile/run error")
            continue
        ok, msg = reference.compare(res.rows, ref_rows, reference.has_order_by(sql))
        if not ok:
            attempt.update(status="wrong_result", msg=msg)
            feedback.append(f"Attempt {r}: IR compiled and ran, but results differ from reference: {msg}")
            log["attempts"].append(attempt)
            print(f"[round {r}] WRONG RESULT: {msg}")
            continue
        cand_md = ""
        if args.actuals and res.annotated:
            st = actuals.stats_from_ir(res.annotated)
            annotated[canon(ir)] = (res.annotated, actuals.summary(st))
            (run_dir / f"candidate_{r}_actuals.mlir").write_text(res.annotated)
            cand_md = actuals.summary(st, joins_only=True)
            attempt["actuals"] = [{"op": s.result, "kind": s.kind, "est": s.est, "actual": s.actual} for s in st]
        best_med, med = interleaved_timing(best["ir"], ir, args.reps, args.parallelism)
        speedup = best_med / med if med else None
        attempt.update(status="ok", exec_ms=med, best_exec_ms_interleaved=best_med,
                       speedup_vs_best=speedup, msg=msg)
        log["attempts"].append(attempt)
        print(f"[round {r}] OK exec={med:.2f}ms vs current best {best_med:.2f}ms -> {speedup:.2f}x")
        measured_note = f"\nMeasured rows of this plan:\n{cand_md}" if cand_md else ""
        if med < best_med * 0.97:  # >3% to count as an improvement
            best = {"exec_ms": med, "ir": ir, "attempt": r}
            feedback.append(f"Attempt {r}: correct, {med:.2f} ms ({speedup:.2f}x vs baseline). This is now the new best; try to improve further or return it unchanged.{measured_note}")
        else:
            feedback.append(f"Attempt {r}: correct but {med:.2f} ms, not faster than best {best['exec_ms']:.2f} ms.{measured_note}")

    # final interleaved comparison: start IR vs best vs LingoDB optimizer output
    if best["attempt"] == 0:  # best is the start IR itself: do not time identical IR twice
        fb_base, fb_opt = interleaved_timing(base_ir, opt_ir, args.reps, args.parallelism)
        fb_best = fb_base
    else:
        fb_base, fb_best = interleaved_timing(base_ir, best["ir"], args.reps, args.parallelism)
        _, fb_opt = interleaved_timing(base_ir, opt_ir, args.reps, args.parallelism)
    log["best"] = {"exec_ms": fb_best, "attempt": best["attempt"], "start_exec_ms": fb_base,
                   "optimizer_exec_ms": fb_opt,
                   "speedup_vs_start": fb_base / fb_best if fb_best else None,
                   "speedup_vs_optimizer": fb_opt / fb_best if fb_best else None}
    (run_dir / "best.mlir").write_text(best["ir"])
    (run_dir / "log.json").write_text(json.dumps(log, indent=2))
    b = log["best"]
    print(f"best: attempt {b['attempt']} exec={b['exec_ms']:.2f}ms | start {b['start_exec_ms']:.2f}ms "
          f"({b['speedup_vs_start']:.2f}x) | LingoDB optimizer {b['optimizer_exec_ms']:.2f}ms "
          f"({b['speedup_vs_optimizer']:.2f}x) -> {run_dir}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
