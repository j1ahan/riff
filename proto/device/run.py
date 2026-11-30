"""Hybrid execution driver: dbq plan -> device subtrees on a backend -> LingoDB for the rest.

    python proto/device/run.py --workload job --query 6f --plan <best.mlir> --mark tables cast_info movie_keyword title keyword --backend mlx

Steps: (1) mark operators `device = "gpu"` (proto/device/mark.py), (2) dbq-opt --dbq-device-cut writes the
device plans (JSON) and the CPU remainder, (3) the executor runs every device plan and writes Arrow IPC
files, (4) dbq-run executes the remainder with `--extern <table>=<file>`, (5) the result is checked against
DuckDB and the timings are reported next to the unmodified plan run by LingoDB alone.
Timing: device = executor wall time per plan (data resident, warm run), cpu = LingoDB's executionTime of the
remainder (JIT compile excluded, as everywhere in this project), hybrid = device + cpu.
"""
from __future__ import annotations

import argparse
import json
import re
import statistics
import subprocess
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import ldb  # noqa: E402
import reference  # noqa: E402
from device import mark  # noqa: E402
from device.backends import make_backend  # noqa: E402
from device.exec import DeviceStore, Executor  # noqa: E402
from device.store import Store  # noqa: E402

import pyarrow as pa  # noqa: E402
import pyarrow.ipc as ipc  # noqa: E402

DBQ_OPT = ldb.DBQ_OPT
SCRATCH = Path(__file__).resolve().parent.parent / "runs" / "device"


def cut(ir: str, work: Path, tag: str) -> tuple[str, dict]:
    marked = work / f"{tag}.marked.mlir"
    marked.write_text(ir)
    plan_json = work / f"{tag}.device.json"
    cut_mlir = work / f"{tag}.cut.mlir"
    p = subprocess.run([str(DBQ_OPT), f"--dbq-device-cut=plan-out={plan_json}", str(marked), "-o", str(cut_mlir)], capture_output=True, text=True)
    if p.returncode != 0:
        raise RuntimeError(f"dbq-device-cut failed:\n{p.stderr[-2000:]}")
    return cut_mlir.read_text(), json.loads(plan_json.read_text())


def hybrid_once(dstore: DeviceStore, plans: dict, cut_ir: str, work: Path, tag: str, parallelism):
    """-> (device ms per root, executor notes, dbq-run RunResult)"""
    externs, dev_ms, notes = [], [], []
    for root in plans["roots"]:
        ex = Executor(dstore, plans.get("tables"))
        t0 = time.perf_counter()
        table = ex.run(root)
        dev_ms.append((time.perf_counter() - t0) * 1e3)
        notes += ex.notes
        path = work / f"{tag}.{root['table']}.arrow"
        with ipc.new_file(str(path), table.schema) as w:
            w.write_table(table, max_chunksize=20000)   # LingoDB-sized batches (its loader writes 20000-row batches; batches without a validity buffer must stay below 2^20 rows)
        externs += ["--extern", f"{root['table']}={path}"]
    res = ldb.run_mlir(cut_ir, skip_optimizer=True, parallelism=parallelism, extra_args=externs)
    return dev_ms, notes, res


def main(argv) -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", choices=list(ldb.WORKLOADS), default="job")
    ap.add_argument("--query", required=True)
    ap.add_argument("--plan", help="dbq plan file (default: the latest job_opus_act best.mlir of the query)")
    ap.add_argument("--mark", nargs="+", default=["all"], help="all | tables <t>... | roots <%N>...")
    ap.add_argument("--backend", default="cupy", choices=["mlx", "numpy", "cupy"])
    ap.add_argument("--reps", type=int, default=5)
    ap.add_argument("--parallelism", default=None)
    ap.add_argument("--cpu-parallelism", default="10", help="LingoDB workers for the all-CPU reference runs")
    args = ap.parse_args(argv)
    ldb.set_workload(args.workload)
    par = args.parallelism or ldb.DEFAULT_PARALLELISM
    q = args.query
    if args.plan:
        plan_path = Path(args.plan)
    else:
        ds = sorted((Path(__file__).resolve().parent.parent / "runs").glob(f"q{q}_{args.workload}_opus_act_*"))
        plan_path = ds[-1] / "best.mlir"
    ir = plan_path.read_text()
    tag = re.sub(r"[^A-Za-z0-9_]+", "_", f"q{q}_{'_'.join(args.mark)}")[:80]
    work = SCRATCH / tag
    work.mkdir(parents=True, exist_ok=True)
    if args.mark[0] == "all":
        marked = mark.mark_all(ir)
    elif args.mark[0] == "tables":
        marked = mark.mark_tables(ir, set(args.mark[1:]))
    else:
        marked = mark.mark_subtrees(ir, args.mark[1:])
    n_gpu = marked.count('device = "gpu"')
    cut_ir, plans = cut(marked, work, tag)
    sql = ldb.query_path(q).read_text()
    ref_cols, ref_rows = reference.duck_rows(sql)
    store = Store(ldb.DB_DIR)
    backend = make_backend(args.backend)
    dstore = DeviceStore(store, backend)

    # warm-up (kernel compilation, column cache, device upload) then timed reps
    hybrid_once(dstore, plans, cut_ir, work, tag, par)
    print(f"  data: {store.load_s:.1f} s column load/encode, {dstore.upload_s:.2f} s device upload (one-time)")
    dev, cpu, ok_all = [], [], True
    notes = []
    for _ in range(args.reps):
        dev_ms, notes, res = hybrid_once(dstore, plans, cut_ir, work, tag, par)
        if not res.ok:
            print(res.stderr[-1500:])
            raise RuntimeError("dbq-run failed on the CPU remainder")
        ok, msg = reference.compare(res.rows, ref_rows, reference.has_order_by(sql))
        ok_all &= ok
        if not ok:
            print("MISMATCH:", msg[:300])
        dev.append(sum(dev_ms))
        cpu.append(res.exec_ms)
    # references: the unmodified plan on LingoDB alone, at the experiment's and at full parallelism
    def ref_time(parallelism):
        ts = [ldb.run_mlir(ir, skip_optimizer=True, parallelism=parallelism).exec_ms for _ in range(args.reps)]
        return statistics.median(ts)
    base_par, base_cpu = ref_time(par), ref_time(args.cpu_parallelism)
    d, c = statistics.median(dev), statistics.median(cpu)
    print(f"q{q} mark={' '.join(args.mark)} ({n_gpu} ops on {args.backend}), {len(plans['roots'])} device subtree(s): "
          f"{[ (r['table'], [o['name'] for o in r['output']]) for r in plans['roots']]}")
    print(f"  device {d:.1f} ms + cpu remainder {c:.1f} ms = hybrid {d + c:.1f} ms | LingoDB alone: {base_par:.1f} ms ({par} workers), "
          f"{base_cpu:.1f} ms ({args.cpu_parallelism} workers) | speedup {base_par / (d + c):.2f}x / {base_cpu / (d + c):.2f}x | results {'equal' if ok_all else 'DIFFER'}")
    for n in notes:
        print("  note:", n)
    (work / "result.json").write_text(json.dumps({"q": q, "mark": args.mark, "backend": args.backend, "device_ms": dev, "cpu_ms": cpu,
                                                  "lingodb_ms": {str(par): base_par, str(args.cpu_parallelism): base_cpu}, "correct": ok_all, "notes": notes}, indent=1))
    return 0 if ok_all else 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
