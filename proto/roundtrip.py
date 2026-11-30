#!/usr/bin/env python3
"""Phase A acceptance: dbq round trip over a workload (TPC-H by default, --workload job for JOB).

For each query q:
  qopt  = LingoDB optimizer output (relalg, from proto/runs/ir_all/q{q}.qopt.mlir)
  dbq   = dbq-opt --relalg-to-dbq qopt
  back  = dbq-opt --dbq-to-relalg dbq
  (1) structural: canonical print of qopt == back
  (2) lowered:    the subop module dbq-run compiles from dbq is byte-identical to the one it compiles from
                  qopt (the round trip changes nothing LingoDB executes)
  (3) execution:  dbq-run on dbq gives DuckDB's result
  (4) timing:     interleaved medians, dbq vs qopt
"""
from __future__ import annotations

import json
import re
import statistics
import subprocess
import sys
from pathlib import Path

import ldb
import reference

ROOT = Path(__file__).resolve().parent.parent
OPT = ldb.DBQ_OPT
IR = ROOT / "proto" / "runs" / "ir_all"      # qopt snapshots (TPC-H); other workloads: ir_<workload>
OUT = ROOT / "proto" / "runs" / "dbq"         # other workloads: dbq_<workload>


def qopt_ir(q, dest: Path, par: dict | None = None) -> str:
    """The optimizer's relalg (qopt snapshot) for query q; produced from SQL if not cached in dest. `par`: the
    worker threads of that run. Without it ldb runs LingoDB's tool with LINGODB_PARALLELISM=OFF, and on an EPYC 9224
    that crashed (signal 11) on eight queries of the five workloads; with 12 workers they run."""
    if dest.exists():
        return ""
    import tempfile
    with tempfile.TemporaryDirectory() as td:
        res = ldb.run_sql_file(ldb.query_path(q), snapshot_dir=Path(td), **(par or {}))
        if not res.ok:
            return res.stderr[-800:] or "run-sql failed"
        dest.write_text(ldb.strip_locations(ldb.snapshot("qopt", Path(td))))
    return ""


def _split_top(s: str) -> list[str]:
    """Split on commas outside <>, (), [], {}."""
    parts, depth, cur = [], 0, []
    for k, ch in enumerate(s):
        if ch in "<([{":
            depth += 1
        elif ch in ">)]}" and not (ch == ">" and k and s[k - 1] in "=-"):   # `=>` and `->` are not brackets
            depth -= 1
        if ch == "," and depth == 0:
            parts.append("".join(cur)); cur = []
        else:
            cur.append(ch)
    parts.append("".join(cur))
    return parts


def norm_subop(text: str) -> str:
    """LingoDB numbers the members of its materialize buffers / heaps in pointer order, which varies from run to run
    (the same qopt module lowers to a different member order every time): rename the members and sort every
    bracketed list or mapping that mentions them, so two lowerings differ only if something else differs."""
    text = re.sub(r"member\$\d+", "member$_", text)
    out, i = [], 0
    while i < len(text):
        ch = text[i]
        if ch in "[{":
            depth, j = 0, i
            while j < len(text):
                if text[j] in "[{(<":
                    depth += 1
                elif text[j] in "]})>" and not (text[j] == ">" and text[j - 1] in "=-"):
                    depth -= 1
                    if depth == 0:
                        break
                j += 1
            inner = text[i + 1:j]
            if "member$_" in inner:
                parts = sorted(p.strip() for p in _split_top(norm_subop(inner)))
                out.append(ch + ", ".join(parts) + text[j])
                i = j + 1
                continue
        out.append(ch)
        i += 1
    return "".join(out)


def opt(args: list[str], inp: Path, out: Path) -> str:
    p = subprocess.run([str(OPT), *args, str(inp), "-o", str(out)], capture_output=True, text=True,
                       env=ldb._base_env())
    return p.stderr if p.returncode != 0 else ""


def main() -> int:
    global IR, OUT
    import argparse
    ap = argparse.ArgumentParser()
    ap.add_argument("queries", nargs="*")
    ap.add_argument("--workload", choices=list(ldb.WORKLOADS), default=ldb.WORKLOAD)
    ap.add_argument("--reps", type=int, default=3)
    ap.add_argument("--parallelism", default=None, help="LingoDB worker threads (default: ldb's)")
    ap.add_argument("--tag", default=None, help="output to proto/runs/dbq_<workload>_<tag> (qopt snapshots to ir_<workload>_<tag>)")
    args = ap.parse_args()
    ldb.set_workload(args.workload)
    if args.workload != "tpch":
        IR, OUT = IR.with_name(f"ir_{args.workload}"), OUT.with_name(f"dbq_{args.workload}")
    if args.tag:
        IR, OUT = IR.with_name(f"{IR.name}_{args.tag}"), OUT.with_name(f"{OUT.name}_{args.tag}")
    PAR = {"parallelism": args.parallelism} if args.parallelism else {}
    IR.mkdir(parents=True, exist_ok=True)
    OUT.mkdir(parents=True, exist_ok=True)
    queries = args.queries or ldb.all_queries()
    reps = args.reps
    rows = []
    for q in queries:
        qopt = IR / f"q{q}.qopt.mlir"
        err = qopt_ir(q, qopt, PAR)
        if err:
            rows.append({"q": q, "status": "optimizer_error", "error": err})
            print(f"Q{q:>3} OPTIMIZER ERROR: {err.strip().splitlines()[-1][:160]}")
            continue
        dbq = OUT / f"q{q}.dbq.mlir"
        back = OUT / f"q{q}.back.mlir"
        orig = OUT / f"q{q}.orig.mlir"
        rec = {"q": q}
        err = opt(["--relalg-to-dbq"], qopt, dbq)
        if not err:
            err = opt(["--dbq-to-relalg"], dbq, back)
            if err and "would depend on a join's build side" in err:
                # LingoDB's optimizer lists one column in two scans (TPC-H Q8) and the dialect refuses that; the loops
                # keep the column in the scan that owns it (struct_verify.dedupe_columns). The lowered module then
                # differs from the optimizer's in that definition, and the record says so.
                import struct_verify
                fixed, notes = struct_verify.dedupe_columns(dbq.read_text())
                dbq.write_text(fixed)
                rec["repaired"] = notes[:4]
                err = opt(["--dbq-to-relalg"], dbq, back)
        err = err or opt([], qopt, orig)
        if err:
            rec.update(status="convert_error", error=err[-800:])
            rows.append(rec)
            print(f"Q{q:>3} CONVERT ERROR: {err.strip().splitlines()[-1][:160]}")
            continue
        rec["structural_identical"] = orig.read_text() == back.read_text()
        dbq_txt = dbq.read_text()
        rec["dbq_lines"] = len(dbq_txt.splitlines())
        qopt_txt = qopt.read_text()   # sizes of the two texts of the same plan (the datasource strings are the same bytes in both)
        rec.update(relalg_lines=len(qopt_txt.splitlines()), relalg_chars=len(qopt_txt), dbq_chars=len(dbq_txt),
                   relalg_ops=len(re.findall(r"^\s*%\d+ = relalg\.(?!aggrfn|count)", qopt_txt, re.M)),
                   dbq_ops=len(re.findall(r"^\s*%\d+ = dbq\.", dbq_txt, re.M)))
        rec["relalg_ops_left"] = sum(1 for l in dbq_txt.splitlines() if "= relalg." in l and "aggrfn" not in l and "relalg.count" not in l)
        sql = ldb.query_path(q).read_text()
        cols, ref = reference.duck_rows(sql)
        okeys = reference.order_keys(sql, cols)   # ties in the ORDER BY keys are compared as sets, as the loops do
        ta, tb = [], []
        res_dbq = res_opt = None
        import tempfile
        with tempfile.TemporaryDirectory() as ta_dir, tempfile.TemporaryDirectory() as tb_dir:
            for i in range(reps):
                snap_a, snap_b = (Path(ta_dir), Path(tb_dir)) if i == 0 else (None, None)
                first, second = (("opt", "dbq") if i % 2 == 0 else ("dbq", "opt"))   # the order alternates from round to round
                res = {}
                for which in (first, second):
                    res[which] = ldb.run_mlir_file(qopt if which == "opt" else dbq, skip_optimizer=True, snapshot_dir=snap_a if which == "opt" else snap_b, **PAR)
                res_opt, res_dbq = res["opt"], res["dbq"]   # dbq-run lowers dbq and skips the optimizer
                if i == 0 and res_opt.ok and res_dbq.ok:
                    sa, sb = (ldb.strip_locations(ldb.snapshot("subop", d)) for d in (Path(ta_dir), Path(tb_dir)))
                    rec["lowered_identical"] = sa == sb or norm_subop(sa) == norm_subop(sb)
                    rec["lowered_identical_raw"] = sa == sb
                if not res_opt.ok or not res_dbq.ok:
                    break
                ta.append(res_opt.exec_ms)
                tb.append(res_dbq.exec_ms)
        if not res_dbq.ok:
            rec.update(status="dbq_exec_error", error=(res_dbq.stderr or res_dbq.stdout)[-800:])
            rows.append(rec)
            print(f"Q{q:>3} struct={rec['structural_identical']} DBQ EXEC ERROR: {rec['error'].strip().splitlines()[-1][:140]}")
            continue
        ok, msg = reference.compare(res_dbq.rows, ref, reference.has_order_by(sql), order_keys=okeys)
        ma, mb = statistics.median(ta), statistics.median(tb)
        ok_q, msg_q = reference.compare(res_opt.rows, ref, reference.has_order_by(sql), order_keys=okeys)   # LingoDB's own plan, not lifted, against the reference
        rec.update(status="ok", correct=ok, msg=msg, qopt_correct=ok_q, qopt_ms=ma, dbq_ms=mb, ratio=mb / ma if ma else None, qopt_times=ta, dbq_times=tb)
        rows.append(rec)
        print(f"Q{q:>3} struct={'Y' if rec['structural_identical'] else 'N'} lowered={'Y' if rec.get('lowered_identical') else 'N'} correct={'Y' if ok else 'N'} "
              f"qopt={ma:7.1f}ms dbq={mb:7.1f}ms ratio={mb/ma:5.2f} lines={rec['dbq_lines']} leftover_relalg={rec['relalg_ops_left']}")
    (OUT / "roundtrip.json").write_text(json.dumps(rows, indent=2))
    n = len(rows)
    print(f"\n{sum(1 for r in rows if r.get('structural_identical'))}/{n} structurally identical, "
          f"{sum(1 for r in rows if r.get('lowered_identical'))}/{n} lowered subop identical, "
          f"{sum(1 for r in rows if r.get('correct'))}/{n} correct, "
          f"{sum(1 for r in rows if r.get('ratio') and abs(r['ratio']-1) <= 0.05)}/{n} within 5% runtime")
    return 0


if __name__ == "__main__":
    sys.exit(main())
