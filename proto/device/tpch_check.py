"""Device executor on TPC-H plans: cut LingoDB's optimizer plan (every supported operator on the device), run
the device roots, and check a plan that is entirely on the device against DuckDB (hybrid plans are run and
timed but their remainder is not executed here).

    python proto/device/tpch_check.py --workload tpch --backend numpy --queries 6 1 5 [--reps 3]
"""
from __future__ import annotations

import argparse
import re
import statistics
import sys
import time
from decimal import Decimal
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import ldb  # noqa: E402
import reference  # noqa: E402
from device import mark  # noqa: E402
from device.backends import make_backend  # noqa: E402
from device.exec import DeviceStore, Executor  # noqa: E402
from device.run import cut, hybrid_once  # noqa: E402
from device.store import Store  # noqa: E402

RUNS = Path(__file__).resolve().parent.parent / "runs"


def norm(v):
    if isinstance(v, (bytes, bytearray)):   # packed char(n) hand-off format
        return bytes(v).rstrip(b"\0").decode("utf-8")
    if isinstance(v, Decimal):
        return float(v)
    if hasattr(v, "isoformat"):
        return v.isoformat()
    return v


def same(a, b):
    if isinstance(a, float) or isinstance(b, float):
        if a is None or b is None:
            return a is b
        return abs(a - b) <= 1e-6 * max(1.0, abs(a), abs(b))
    return a == b


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", default="tpch")
    ap.add_argument("--backend", default="numpy")
    ap.add_argument("--queries", nargs="*", default=None)
    ap.add_argument("--plans", type=Path, default=None, help="dir with q<q>.optimizer_dbq.mlir (default: the opus_act run dirs)")
    ap.add_argument("--reps", type=int, default=3)
    ap.add_argument("--work", type=Path, default=RUNS / "device" / "tpch_check")
    ap.add_argument("--parallelism", default=None, help="LingoDB workers for the CPU remainder of hybrid plans")
    ap.add_argument("--max-handoff-rows", type=float, default=None, help="placement rule: device roots with a larger estimated output stay on the CPU")
    ap.add_argument("--scale", type=float, default=1.0, help="factor applied to the plan's row estimates (plans lifted at a smaller scale factor)")
    args = ap.parse_args()
    ldb.set_workload(args.workload)
    args.work.mkdir(parents=True, exist_ok=True)
    store = Store(ldb.DB_DIR)
    dstore = DeviceStore(store, make_backend(args.backend))
    for q in args.queries or ldb.all_queries():
        if args.plans:
            ir = (args.plans / f"q{q}.optimizer_dbq.mlir").read_text()
        else:
            ds = sorted(RUNS.glob(f"q{q}_opus_act_*")) or sorted(RUNS.glob(f"q{q}_{args.workload}_opus_act_*"))
            ir = (ds[-1] / "optimizer_dbq.mlir").read_text()
        try:
            cut_ir, plans = cut(mark.mark_all(ir, args.max_handoff_rows, args.scale), args.work, f"q{q}")
        except RuntimeError as e:
            print(f"Q{q}: cut failed: {str(e).split('error:')[-1].strip()[:150]}"); continue
        whole = len(plans["roots"]) == 1 and len(re.findall(r"^\s+%\d+ = dbq\.", cut_ir, re.M)) == 1
        try:
            ex = Executor(dstore, plans.get("tables"))
            tables = [ex.run(r) for r in plans["roots"]]
            ts = []
            for _ in range(args.reps):
                t0 = time.perf_counter()
                ex = Executor(dstore, plans.get("tables"))
                tables = [ex.run(r) for r in plans["roots"]]
                ts.append((time.perf_counter() - t0) * 1e3)
        except NotImplementedError as e:
            print(f"Q{q}: unsupported: {e}"); continue
        status = "hybrid (remainder not run)"
        if not whole:
            # hand the device results to LingoDB for the remainder (dbq-run --extern) and check against DuckDB
            sql = ldb.query_path(q).read_text()
            _, ref = reference.duck_rows(sql)
            try:
                dev_ms, notes_h, res = hybrid_once(dstore, plans, cut_ir, args.work, f"q{q}", args.parallelism or ldb.DEFAULT_PARALLELISM)
                if not res.ok:
                    status = "hybrid: remainder failed: " + res.stderr[-160:].replace("\n", " ")
                else:
                    ok, msg = reference.compare(res.rows, ref, reference.has_order_by(sql))
                    status = f"hybrid {'ok' if ok else 'WRONG: ' + msg[:120]} (device {sum(dev_ms):.1f} ms + LingoDB remainder {res.exec_ms:.1f} ms)"
            except Exception as e:  # noqa: BLE001
                status = f"hybrid: {type(e).__name__}: {str(e)[:140]}"
        if whole:
            m = re.search(r"dbq\.result %\d+ \[(.*?)\] => \[(.*?)\]", cut_ir)
            keys = [k.strip().lstrip("@").replace("::@", "::") for k in m.group(1).split(",")]
            tbl = tables[0]
            colmap = {o["col"]: o["name"] for o in plans["roots"][0]["output"]}
            got = [[norm(v) for v in row] for row in zip(*[tbl.column(colmap[k]).to_pylist() for k in keys])]
            sql = ldb.query_path(q).read_text()
            _, ref = reference.duck_rows(sql)
            ref = [[norm(v) for v in r] for r in ref]
            ordered = reference.has_order_by(sql)
            if not ordered:
                got.sort(key=lambda r: [str(x) for x in r]); ref.sort(key=lambda r: [str(x) for x in r])
            ok = len(got) == len(ref) and all(same(x, y) for ra, rb in zip(got, ref) for x, y in zip(ra, rb))
            status = "ok" if ok else f"WRONG: got {len(got)} rows {got[:2]} expected {len(ref)} rows {ref[:2]}"
        notes = "; ".join(n for n in ex.notes if "CPU" in n or "float64" in n or "composite" in n)[:140]
        print(f"Q{q:>2}: device {statistics.median(ts):8.1f} ms | roots {len(plans['roots'])} | {status} | {notes}", flush=True)


if __name__ == "__main__":
    main()
