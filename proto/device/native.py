"""Native device path: plans with `device = "gpu"` executed by `dbq-run --serve` (libdbq_cuda in process, results
handed to LingoDB as zero-copy Arrow tables), checked against DuckDB.

    python proto/device/native.py --workload tpch --parallelism 16 [--queries 6 1 5] [--reps 5] [--mark all|rule]
                                  [--plans <dir with q<q>/optimizer_dbq.mlir or q<q>.optimizer_dbq.mlir>] [--tag name]

Per query: LingoDB's optimizer plan (lifted to dbq) is marked (`mark_all`: the bottom-up closure of supported
operators; `rule`: with the 1M-row hand-off rule), the columns its device subtrees read are packed once
(pack.py), and the marked plan runs in the resident server: device subtrees on the GPU, the remainder in LingoDB.
The result is compared with DuckDB; the CPU plan runs in the same server, interleaved (A B A B ...).
Reported: device ms (execution + result download), hand-off ms (Arrow wrap + catalog registration), LingoDB ms
(executionTime of the remainder), their sum, and LingoDB alone. Output: proto/runs/device/native_<tag>/{check.json,check.md}.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import statistics
import subprocess
import sys
import tempfile
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import ldb  # noqa: E402
import reference  # noqa: E402
from device import mark, pack  # noqa: E402
from device.store import Store  # noqa: E402

RUNS = Path(__file__).resolve().parent.parent / "runs"


class CutServerGone(Exception):
    pass


class CutServer:
    """`dbq-opt --serve-cut`: the device cut of many plans without a process per plan (planners size hundreds of
    placements of one query). A cut that fails raises RuntimeError like the one-shot call."""

    def __init__(self):
        self.proc = None
        self.broken = False
        self.dir = Path(tempfile.mkdtemp(prefix="dbq_cut_"))
        self.n = 0

    def cut(self, ir: str) -> dict:
        if self.proc is None or self.proc.poll() is not None:
            self.proc = subprocess.Popen([str(ldb.DBQ_OPT), "--serve-cut"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)
        self.n += 1
        f = self.dir / f"c{self.n % 16}.mlir"
        f.write_text(ir)
        try:
            self.proc.stdin.write(str(f) + "\n")
            self.proc.stdin.flush()
        except BrokenPipeError:
            self.proc = None
            raise CutServerGone()
        line = self.proc.stdout.readline()
        if not line:
            self.proc = None
            raise CutServerGone()
        r = json.loads(line)
        if not r.get("ok"):
            raise RuntimeError("dbq-device-cut failed: " + str(r.get("error", "")).split("error:")[-1].strip()[:300])
        return r["plans"]

    def close(self):
        if self.proc is not None and self.proc.poll() is None:
            self.proc.stdin.close()
            self.proc.wait(timeout=20)
        self.proc = None


CUTS = CutServer() if os.environ.get("DBQ_CUT_SERVER", "1") != "0" else None


class Native:
    """The resident server plus the packing of the columns a marked plan needs."""

    def __init__(self, parallelism, vram_budget_mb: float | None = None, cpus: str | None = None, extra_env: dict | None = None):
        self.store = Store(ldb.DB_DIR)
        self.server = ldb.Server(parallelism=parallelism, vram_budget_mb=vram_budget_mb, cpus=cpus, extra_env=extra_env)
        self._packed: set[str] = set()
        self._plans: dict[str, dict] = {}

    def __enter__(self):
        self.server.start()
        return self

    def __exit__(self, *a):
        self.server.close()

    def device_plans(self, ir: str) -> dict:
        """The device plans (JSON) dbq-device-cut makes of a marked plan; {} for a CPU-only plan."""
        if 'device = "gpu"' not in ir:
            return {}
        h = hashlib.sha1(ir.encode()).hexdigest()
        if h not in self._plans and CUTS is not None and not CUTS.broken:
            try:
                self._plans[h] = CUTS.cut(ir)
            except CutServerGone:   # a dbq-opt without --serve-cut: the one-shot call below
                CUTS.broken = True
        if h not in self._plans:
            with tempfile.TemporaryDirectory() as d:
                src, out = Path(d) / "p.mlir", Path(d) / "p.json"
                src.write_text(ir)
                p = subprocess.run([str(ldb.DBQ_OPT), f"--dbq-device-cut=plan-out={out}", str(src), "-o", "/dev/null"], capture_output=True, text=True)
                if p.returncode != 0:
                    raise RuntimeError("dbq-device-cut failed: " + p.stderr.strip().split("error:")[-1].strip()[:300])
                self._plans[h] = json.loads(out.read_text())
        return self._plans[h]

    def prepare(self, ir: str) -> dict:
        plans = self.device_plans(ir)
        h = hashlib.sha1(ir.encode()).hexdigest()
        if plans and h not in self._packed:
            pack.ensure_plan(self.store, plans)
            self._packed.add(h)
        return plans

    def run(self, ir: str, **kw) -> ldb.RunResult:
        self.prepare(ir)
        return self.server.run(ir, **kw)


def load_plan(q: str, workload: str, plans: Path | None, indexes: bool = False) -> str:
    """A recorded optimizer plan, with the repair of struct_verify rule 6 (plans recorded before the rule existed).
    `indexes`: with the catalog's indexes declared on its dbq.table operators, as the lift writes them today
    (struct_verify rule 9 checks a new index join against them); the workload must be the current one (ldb)."""
    import struct_verify

    def done(ir: str) -> str:
        ir = struct_verify.dedupe_columns(ir)[0]
        if indexes:
            import ldb
            ir = struct_verify.declare_indexes(ir, ldb.table_indexes(struct_verify.plan_tables(ir)))
        return ir
    if plans:
        for p in (plans / f"q{q}" / "optimizer_dbq.mlir", plans / f"q{q}.optimizer_dbq.mlir"):
            if p.exists():
                return done(p.read_text())
        raise FileNotFoundError(f"no plan of q{q} under {plans}")
    ds = sorted(RUNS.glob(f"q{q}_opus_act_*")) or sorted(RUNS.glob(f"q{q}_{workload}_opus_act_*"))
    if not ds:
        raise FileNotFoundError(f"no opus_act run directory of q{q}")
    return done((ds[-1] / "optimizer_dbq.mlir").read_text())


def arrow_rows(path: Path) -> list[list]:
    """All rows of a result written by dbq-run (`result_arrow`): LingoDB char(1) values (4 zero-padded bytes) as text."""
    import pyarrow.ipc as ipc
    t = ipc.open_file(path).read_all()
    cols = []
    for c in t.columns:
        v = c.to_pylist()
        if v and any(isinstance(x, (bytes, bytearray)) for x in v):
            v = [None if x is None else bytes(x).rstrip(b"\0").decode("utf-8") for x in v]
        cols.append(v)
    return [list(r) for r in zip(*cols)] if cols else []


def gm(xs):
    xs = [x for x in xs if x and x > 0]
    return statistics.geometric_mean(xs) if xs else float("nan")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", default=ldb.WORKLOAD, choices=list(ldb.WORKLOADS))
    ap.add_argument("--parallelism", default="16")
    ap.add_argument("--queries", nargs="*", default=None)
    ap.add_argument("--plans", type=Path, default=None)
    ap.add_argument("--plans-workload", default=None, help="workload name the run directories of the plans carry (default: the workload)")
    ap.add_argument("--reps", type=int, default=5)
    ap.add_argument("--mark", default="all", choices=["all", "rule"])
    ap.add_argument("--scale", type=float, default=1.0, help="factor on the plans' row estimates for the hand-off rule")
    ap.add_argument("--tag", default=None)
    ap.add_argument("--vram-budget-mb", type=float, default=None)
    ap.add_argument("--cpus", default=None, help="taskset CPU list for the server")
    ap.add_argument("--no-cpu", action="store_true", help="skip the LingoDB-alone runs")
    ap.add_argument("--device-opts", default=None, help='JSON options of the device engine, e.g. \'{"fuse": true}\'')
    ap.add_argument("--duck-threads", type=int, default=0, help="also time DuckDB with this many threads (profiler execution time, median of --reps warm runs)")
    ap.add_argument("--full", action="store_true", help="compare every row of the result with DuckDB (the result as an Arrow file), not the printed window")
    args = ap.parse_args()
    ldb.set_workload(args.workload)
    tag = args.tag or f"{args.workload}_{args.mark}"
    work = RUNS / "device" / f"native_{tag}"
    work.mkdir(parents=True, exist_ok=True)
    rows = []
    dopts = json.loads(args.device_opts) if args.device_opts else None
    duck = None
    if args.duck_threads:
        import duckdb
        import duck_exec
        duck = duckdb.connect(str(ldb.REF_DB), read_only=True)
        duck_out = tempfile.NamedTemporaryFile(suffix=".json", delete=False).name
        duck.execute("SET enable_profiling='json'")
        duck.execute("SET profiling_mode='detailed'")
        duck.execute(f"SET profiling_output='{duck_out}'")
        duck.execute(f"SET threads TO {args.duck_threads}")
    with Native(args.parallelism, args.vram_budget_mb, args.cpus) as nat:
        for q in args.queries or ldb.all_queries():
            rec = {"q": q}
            t_q = time.time()
            try:
                ir = load_plan(q, args.plans_workload or args.workload, args.plans)
                marked = mark.mark_all(ir, 1e6 if args.mark == "rule" else None, args.scale, native=True)
                plans = nat.prepare(marked)
            except (RuntimeError, FileNotFoundError, NotImplementedError) as e:
                rec.update(status="cut", reason=str(e)[:300]); rows.append(rec)
                print(f"Q{q:>3}: {rec['status']}: {rec['reason'][:160]}", flush=True)
                continue
            n_ops = len(re.findall(r"^    %\d+(?::\d+)? = dbq\.", ir, re.M))
            rec.update(roots=len(plans.get("roots", [])), gpu_ops=marked.count('device = "gpu"'), ops=n_ops)
            rec["kind"] = "cpu" if not plans else ("whole" if rec["gpu_ops"] == n_ops else "hybrid")
            sql = ldb.query_path(q).read_text()
            _, ref = reference.duck_rows(sql)
            ordered = reference.has_order_by(sql)
            first = nat.server.run(marked, device_opts=dopts)     # cold: column upload, kernel compilation
            if not first.ok:
                st = first.stats or {}
                rec.update(status="unsupported" if st.get("unsupported") else "error", reason=(st.get("error") or first.stderr or "")[:400])
                rows.append(rec)
                print(f"Q{q:>3}: {rec['status']}: {rec['reason'][:200]}", flush=True)
                continue
            dev0 = (first.stats or {}).get("device") or {}
            rec["cold"] = {"device_ms": first.stats.get("device_ms"), "jit_compiled": (dev0.get("jit") or {}).get("compiled"),
                           "jit_ms": (dev0.get("jit") or {}).get("compile_ms"), "upload_ms": dev0.get("upload_ms"), "upload_mb": (dev0.get("upload_bytes") or 0) / 1e6}
            dev, hand, cpu, tot, base = [], [], [], [], []
            ok_all, msg, last = True, "", first
            if args.full:
                fp = work / f"q{q}.result.arrow"
                r = nat.server.run(marked, result_arrow=fp, print_result=False, device_opts=dopts)
                if not r.stats or not r.stats.get("ok"):
                    ok_all, msg = False, "full-result run failed: " + str((r.stats or {}).get("error"))[:200]
                else:
                    ok_all, msg = reference.compare(arrow_rows(fp), ref, ordered, printed=False)
                    rec["full_rows"] = r.stats.get("result_rows")
                fp.unlink(missing_ok=True)
                if not ok_all:
                    rec.update(status="wrong", msg=msg); rows.append(rec)
                    print(f"Q{q:>3}: WRONG (all rows): {msg[:200]}", flush=True)
                    continue
            for _ in range(args.reps):
                r = nat.server.run(marked, device_opts=dopts)
                if not r.ok:
                    ok_all, msg = False, "run failed: " + (r.stderr or "")[:200]; break
                ok, m = reference.compare(r.rows, ref, ordered)
                ok_all &= ok
                msg = m
                last = r
                dev.append(r.stats["device_ms"]); hand.append(r.stats["handoff_ms"]); cpu.append(r.exec_ms); tot.append(ldb.total_ms(r))
                if not args.no_cpu:
                    b = nat.server.run(ir)
                    if b.ok:
                        base.append(b.exec_ms)
            if not tot:
                rec.update(status="error", reason=msg); rows.append(rec)
                print(f"Q{q:>3}: error: {msg}", flush=True)
                continue
            if duck is not None:
                total, plan = duck_exec.profiled(duck, reference.for_duckdb(sql), duck_out, args.reps)
                rec["duck_ms"], rec["duck_plan_ms"] = total - plan, plan
            st = last.stats or {}
            droots = (st.get("device") or {}).get("roots", [])
            rec.update(status="ok" if ok_all else "wrong", msg=msg, device_ms=statistics.median(dev), handoff_ms=statistics.median(hand),
                       cpu_ms=statistics.median(cpu), total_ms=statistics.median(tot), lingodb_ms=statistics.median(base) if base else None,
                       handoff_rows=st.get("handoff_rows"), d2h_ms=sum(r.get("d2h_ms", 0) for r in droots), d2h_bytes=sum(r.get("d2h_bytes", 0) for r in droots),
                       notes=[n for r in droots for n in r.get("notes", [])][:12], peak_mb=(st.get("device") or {}).get("device_peak_mb"),
                       seconds=time.time() - t_q)
            rows.append(rec)
            sp = f"{rec['lingodb_ms'] / rec['total_ms']:.2f}x" if rec["lingodb_ms"] else ""
            dk = f" | DuckDB {rec['duck_ms']:8.2f} ms {rec['duck_ms'] / rec['total_ms']:.2f}x" if rec.get("duck_ms") else ""
            print(f"Q{q:>3}: {rec['kind']:6s} {rec['status']:5s} device {rec['device_ms']:8.2f} + hand-off {rec['handoff_ms']:6.2f} ({rec['handoff_rows']} rows) + LingoDB {rec['cpu_ms']:8.2f} "
                  f"= {rec['total_ms']:8.2f} ms | LingoDB alone {rec['lingodb_ms'] or float('nan'):8.2f} ms {sp}{dk} | {'' if ok_all else msg[:120]}", flush=True)
            (work / "check.json").write_text(json.dumps(rows, indent=1))
    (work / "check.json").write_text(json.dumps(rows, indent=1))
    ok = [r for r in rows if r.get("status") == "ok"]
    dcol = f" DuckDB {args.duck_threads}t ms | DuckDB / total |" if args.duck_threads else ""
    L = [f"# Native device path ({ldb.WORKLOADS[args.workload]['label']}, mark = {args.mark}, LingoDB workers = {args.parallelism}, {args.reps} interleaved reps, medians)", "",
         "| Q | placement | device ms | hand-off ms | hand-off rows | LingoDB remainder ms | total ms | LingoDB alone ms | LingoDB / total |" + dcol + " result |",
         "|---|---|---|---|---|---|---|---|---|---|" + ("---|---|" if args.duck_threads else "")]
    for r in rows:
        if r.get("status") not in ("ok", "wrong"):
            L.append(f"| {r['q']} | | | | | | | | | {r.get('status')}: {r.get('reason', '')[:100]} |")
            continue
        sp = f"{r['lingodb_ms'] / r['total_ms']:.2f}x" if r.get("lingodb_ms") else ""
        base = "" if r.get("lingodb_ms") is None else f"{r['lingodb_ms']:.1f}"
        dk = (f" {r['duck_ms']:.1f} | {r['duck_ms'] / r['total_ms']:.2f}x |" if r.get("duck_ms") else " | |") if args.duck_threads else ""
        L.append(f"| {r['q']} | {r['kind']} ({r['roots']} roots) | {r['device_ms']:.2f} | {r['handoff_ms']:.2f} | {r['handoff_rows']} | {r['cpu_ms']:.2f} | "
                 f"{r['total_ms']:.2f} | {base} | {sp} |{dk} {r['status']} |")
    L.append("")
    L.append(f"- correct: {len(ok)}/{len(rows)}; wrong: {[r['q'] for r in rows if r.get('status') == 'wrong']}; "
             f"not executed: {[(r['q'], r.get('status')) for r in rows if r.get('status') not in ('ok', 'wrong')]}")
    both = [r for r in ok if r.get("lingodb_ms")]
    for kind in ("whole", "hybrid"):
        k = [r for r in both if r["kind"] == kind]
        if k:
            L.append(f"- {kind} ({len(k)}): geo-mean LingoDB / total {gm([r['lingodb_ms'] / r['total_ms'] for r in k]):.2f}x, faster on "
                     f"{sum(1 for r in k if r['lingodb_ms'] > r['total_ms'])}/{len(k)}; sums {sum(r['total_ms'] for r in k):.0f} ms vs {sum(r['lingodb_ms'] for r in k):.0f} ms")
    if both:
        L.append(f"- all {len(both)}: geo-mean {gm([r['lingodb_ms'] / r['total_ms'] for r in both]):.2f}x, sums {sum(r['total_ms'] for r in both):.0f} ms vs {sum(r['lingodb_ms'] for r in both):.0f} ms")
    dk = [r for r in ok if r.get("duck_ms")]
    if dk:
        L.append(f"- DuckDB {args.duck_threads} threads ({len(dk)}): geo-mean DuckDB / total {gm([r['duck_ms'] / r['total_ms'] for r in dk]):.2f}x, faster than DuckDB on "
                 f"{sum(1 for r in dk if r['duck_ms'] > r['total_ms'])}/{len(dk)}; sums {sum(r['total_ms'] for r in dk):.0f} ms vs {sum(r['duck_ms'] for r in dk):.0f} ms"
                 + (f"; LingoDB / DuckDB geo-mean {gm([r['duck_ms'] / r['lingodb_ms'] for r in dk if r.get('lingodb_ms')]):.2f}x" if any(r.get('lingodb_ms') for r in dk) else ""))
    (work / "check.md").write_text("\n".join(L) + "\n")
    print("\n".join(L[-6:]))
    print("written:", work / "check.md")
    return 0 if len(ok) == len([r for r in rows if r.get("status") in ("ok", "wrong")]) else 2


if __name__ == "__main__":
    sys.exit(main())
