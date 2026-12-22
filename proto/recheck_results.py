#!/usr/bin/env python3
"""The results of a loop's plans checked again, completely and with typed values, against DuckDB's reference result.

The timing sessions compare every execution with DuckDB, but on LingoDB the comparison reads the engine's printed
table, which shows only the first and last 100 rows of a long result and wraps long strings. This executes, once per
query, the engine's own plan as read into the IR (optimizer_dbq.mlir) and the tuned plan (best.mlir) of a loop's run,
and compares their whole results with proto/reference.py on typed values (printed=False: no row window, no prefix of a
string, no string read as a number or as NULL). LingoDB returns its result as an Arrow file (the resident dbq-run
--serve, result_arrow); DuckDB, DataFusion and PostgreSQL run through their worker's `run` operation, whose comparison
is the same typed one. Untimed.

    python proto/recheck_results.py --engine lingodb --workload job --loop proto/runs/device/ir2_haiku_job_lingo_blind_cf1 \
        --out proto/runs/device/recheck_job_lingo.json
    python proto/recheck_results.py --engine duckdb --workload job --loop proto/runs/device/ir2_haiku_job_duck_gate_cf1 \
        --local-rpc <worker rpc dir> --out proto/runs/device/recheck_job_duck.json
"""
from __future__ import annotations

import argparse
import json
import sys
import tempfile
import time
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path[:0] = [str(ROOT / "proto"), str(ROOT / "proto" / "device")]
import ldb  # noqa: E402
import reference  # noqa: E402


def lingodb_rows(srv, ir: str, work: Path) -> tuple[list | None, str]:
    plan, out = work / "plan.mlir", work / "result.arrow"
    plan.write_text(ir)
    out.unlink(missing_ok=True)
    r = srv.run_file(plan, result_arrow=out, print_result=False)
    if not r.ok or not out.exists():
        return None, (r.stderr or str(r.stats or ""))[-400:]
    import pyarrow as pa
    with pa.ipc.open_file(str(out)) as f:
        t = f.read_all()
    cols = [c.to_pylist() for c in t.columns]
    # LingoDB writes a CHAR(n) column as fixed-size binary, the characters padded with zero bytes: read it as the text it holds
    fix = lambda v: v.decode("utf-8", "replace").rstrip("\x00") if isinstance(v, (bytes, bytearray)) else v  # noqa: E731
    return [[fix(v) for v in x] for x in zip(*cols)] if cols else [], ""


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--engine", choices=("lingodb", "duckdb", "datafusion", "postgres"), required=True)
    ap.add_argument("--workload", required=True)
    ap.add_argument("--loop", type=Path, required=True, help="a loop's run: q<Q>/optimizer_dbq.mlir and q<Q>/best.mlir")
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--local-rpc", type=Path, help="the worker's request directory (DuckDB, DataFusion, PostgreSQL)")
    ap.add_argument("--parallelism", default="8")
    ap.add_argument("--exec-timeout", type=float, default=1200)
    ap.add_argument("--queries", nargs="*")
    a = ap.parse_args()
    ldb.set_workload(a.workload)
    qs = a.queries or sorted((p.name[1:] for p in a.loop.glob("q*") if (p / "best.mlir").is_file()), key=ldb.qkey)
    rows, t0 = [], time.time()
    srv = rpc = None
    work = Path(tempfile.mkdtemp(prefix="recheck_"))
    if a.engine == "lingodb":
        srv = ldb.Server(parallelism=a.parallelism)
        srv.start()
    else:
        from remote_rpc import Remote
        rpc = Remote(local_dir=a.local_rpc)
    try:
        for q in qs:
            d = a.loop / f"q{q}"
            own, best = (d / "optimizer_dbq.mlir").read_text(), (d / "best.mlir").read_text()
            sql = ldb.query_path(q).read_text()
            for kind, ir in (("own", own), ("tuned", best)):
                if kind == "tuned" and best.strip() == own.strip():
                    rows.append({"q": q, "plan": kind, "status": "same as own"})
                    continue
                rec = {"q": q, "plan": kind}
                if srv is not None:
                    cols, ref = reference.duck_rows(sql)
                    got, err = lingodb_rows(srv, ir, work)
                    if got is None:
                        rec.update(status="failed", error=err)
                    else:
                        ok, msg = reference.compare(got, ref, reference.has_order_by(sql), printed=False,
                                                    order_keys=reference.order_keys(sql, cols))
                        rec.update(status="ok" if ok else "wrong", msg=msg)
                else:
                    r = rpc.call("run", q=q, ir=ir, reps=1, exec_timeout=a.exec_timeout, timeout=4 * a.exec_timeout)
                    if "ok" in r and "msg" in r:
                        rec.update(status="ok" if r["ok"] else "wrong", msg=str(r.get("msg", ""))[:300])
                    else:
                        rec.update(status="failed", error=str(r.get("error", r))[:400])
                rows.append(rec)
                print(f"q{q} {kind}: {rec['status']} {rec.get('msg', rec.get('error', ''))[:120]}", flush=True)
    finally:
        if srv is not None:
            srv.close()
    summary = {"engine": a.engine, "workload": a.workload, "loop": str(a.loop), "comparison": "typed, whole result",
               "by_status": dict(Counter(f"{r['plan']} {r['status']}" for r in rows)), "seconds": round(time.time() - t0)}
    a.out.parent.mkdir(parents=True, exist_ok=True)
    a.out.write_text(json.dumps({"summary": summary, "rows": rows}, indent=1))
    print(json.dumps(summary))
    return 0 if not any(r["status"] == "wrong" for r in rows) else 1


if __name__ == "__main__":
    raise SystemExit(main())
