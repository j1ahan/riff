"""Execution worker on the GPU box for the placement loop (`proto/device/place_loop.py`): keeps the device
store warm and serves requests from `<rpc>/req/*.json` (see remote_rpc.py), writing `<rpc>/res/<id>.json`.

    DBIR_WORKLOAD=tpch25 python proto/device/exec_worker.py --backend cupy --rpc ~/buckets/dbq/rpc --parallelism 12
    python proto/device/exec_worker.py --workload tpch10 --backend native --rpc .local/rpc/x --parallelism 16
        (native: one resident `dbq-run --serve` runs CPU plans and device subtrees, see proto/device/native.py)

Requests:
  ping
  baseline {q, reps, track}          LingoDB's optimizer plan of the query (lifted to dbq), its exec time, correctness,
                                     table statistics, and with track the plan annotated with rows_actual
                                     (run {..., track} does the same for a correct CPU-only candidate)
  run {q, ir, reps}                  execute a dbq plan: CPU-only through dbq-run, or with device = "gpu" marks cut,
                                     device subtrees on the backend, remainder through dbq-run --extern; result checked
                                     against DuckDB; per device root: output rows, columns, ms
  time_pair {q, ir_a, ir_b, reps}    interleaved timing of two plans (medians)
  card_plans {q, cards}              LingoDB's optimizer plans the query once per table of cardinalities ({"a,b": rows});
                                     per table ok/ir (proto/device/card_plan.py); no plan is executed
  sweep {q, plans, reps, budget, exec_timeout}  many plans of one query in one request (oracle enumeration,
                                     random search): per plan ok/ms; a plan slower than `budget` ms on its
                                     first execution is not repeated, one slower than `exec_timeout` s is killed
A file `<rpc>/STOP` ends the worker.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import statistics
import subprocess
import threading
import sys
import time
import traceback
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import actuals  # noqa: E402
import dbir_loop  # noqa: E402
import ldb  # noqa: E402
import reference  # noqa: E402
from device.backends import make_backend  # noqa: E402
from device.exec import DeviceStore, Executor  # noqa: E402
from device.run import cut  # noqa: E402
from device.store import Store  # noqa: E402
from device.tpch_check import norm, same  # noqa: E402

import pyarrow.ipc as ipc  # noqa: E402

_orig_run = ldb._run


_TIMEOUT_OVERRIDE: list[float | None] = [None]   # a sweep caps every execution (random join orders can run for hours)


MEM_GB: list[float] = [20.0]   # --mem-gb: an execution whose anonymous memory passes this is killed and counts as failed


def _anon_gb(pid: int) -> float:
    try:
        for line in open(f"/proc/{pid}/status"):
            if line.startswith("RssAnon:"):
                return int(line.split()[1]) / 2**20
    except OSError:
        pass
    return 0.0


def _run_long(cmd, env, cwd=None, timeout=600):   # SF25 runs with tuple tracking exceed ldb's 10-minute default
    """ldb._run with the worker's time limit and a cap on the executing process's anonymous memory: a random join
    tree can build an intermediate of billions of rows, and without the cap the machine swaps until the kernel's
    OOM killer picks a victim of its own (seen with a random tree on JOB 6a: 11 s for a 22 ms query)."""
    timeout = _TIMEOUT_OVERRIDE[0] or max(timeout, 3600)
    p = subprocess.Popen(cmd, env=env, cwd=cwd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    killed, stop = [False], threading.Event()

    def watch():
        while not stop.wait(0.25):
            if _anon_gb(p.pid) > MEM_GB[0]:
                killed[0] = True
                p.kill()
                return
    threading.Thread(target=watch, daemon=True).start()
    try:
        out, err = p.communicate(timeout=timeout)
    except subprocess.TimeoutExpired:
        p.kill()
        p.communicate()
        raise
    finally:
        stop.set()
    if killed[0]:
        err = f"error: killed, anonymous memory above {MEM_GB[0]:.0f} GB\n" + (err or "")
    columns, rows, timing = ldb._parse_output(out)
    ok = p.returncode == 0 and "error" not in err.lower()[:2000] and bool(timing)
    return ldb.RunResult(ok=ok, rows=rows, columns=columns, timing=timing, stdout=out, stderr=err, returncode=p.returncode)


ldb._run = _run_long


class Worker:
    def __init__(self, rpc: Path, backend: str, parallelism: str, cpus: str | None = None, vram_budget_mb: float | None = None):
        self.rpc = rpc
        (rpc / "req").mkdir(parents=True, exist_ok=True)
        (rpc / "res").mkdir(parents=True, exist_ok=True)
        self.work = rpc / "work"
        self.work.mkdir(exist_ok=True)
        self.par = parallelism
        self.nat = None
        if backend == "native":
            # the resident dbq-run --serve: CPU plans and plans with device subtrees (libdbq_cuda in process, results
            # handed to LingoDB without a copy) run in the same warm process
            from device.native import Native
            self.nat = Native(parallelism, vram_budget_mb, cpus)
            self.nat.server.start()
            self.store, self.dstore = self.nat.store, None
        else:
            self.store = Store(ldb.DB_DIR)
            self.dstore = DeviceStore(self.store, make_backend(backend))
        self.refs: dict[str, tuple[list, bool]] = {}
        self.okeys: dict[str, list[int] | None] = {}

    def measure_native(self, q: str, ir: str, reps: int) -> dict:
        ref_rows, ordered = self.ref(q)
        gpu = 'device = "gpu"' in ir
        workers = dbir_loop.plan_workers(ir)
        if not gpu and workers and str(workers) != str(self.par):   # the plan's own `workers` decision: a process of its own
            times, last = [], None
            for _ in range(reps):
                last = ldb.run_mlir(ir, skip_optimizer=True, parallelism=workers)
                if not last.ok:
                    return {"ok": False, "error": (last.stderr or last.stdout)[-2500:], "kind": "cpu"}
                times.append(last.exec_ms)
            ok, msg = reference.compare(last.rows, ref_rows, ordered, order_keys=self.okeys.get(q))
            m = statistics.median(times)
            return {"ok": ok, "msg": msg, "kind": "cpu", "total_ms": m, "cpu_ms": m, "device_ms": 0.0, "roots": [], "notes": []}
        try:
            plans = self.nat.prepare(ir)
        except (RuntimeError, NotImplementedError) as e:
            return {"ok": False, "error": str(e)[-2500:], "kind": "cut"}
        tot, dev, cpu, hand, last = [], [], [], [], None
        for i in range(reps + (1 if gpu else 0)):   # the first device execution uploads columns and compiles kernels: not timed
            last = self.nat.server.run(ir)
            st = last.stats or {}
            if not last.ok:
                kind = "device" if str(st.get("error", "")).startswith("device") else ("hybrid" if gpu else "cpu")
                return {"ok": False, "error": (st.get("error") or last.stderr or "")[-2500:], "kind": kind, "unsupported": bool(st.get("unsupported"))}
            if gpu and i == 0:
                continue
            tot.append(ldb.total_ms(last)); dev.append(st.get("device_ms") or 0.0); cpu.append(last.exec_ms); hand.append(st.get("handoff_ms") or 0.0)
        st = last.stats or {}
        ok, msg = reference.compare(last.rows, ref_rows, ordered, order_keys=self.okeys.get(q))
        droots = (st.get("device") or {}).get("roots", [])
        final = bool(plans) and len(plans["roots"]) == 1 and "final" in plans["roots"][0]
        return {"ok": ok, "msg": msg, "kind": "cpu" if not gpu else ("whole" if final else "hybrid"), "total_ms": statistics.median(tot),
                "device_ms": statistics.median(dev), "cpu_ms": statistics.median(cpu), "handoff_ms": statistics.median(hand),
                "roots": [{"table": r["table"], "rows": r["rows"], "columns": r.get("columns", []), "ms": r["ms"]} for r in droots],
                "n_roots": len(droots), "notes": [n for r in droots for n in r.get("notes", [])][:20],
                "peak_mb": (st.get("device") or {}).get("device_peak_mb") if gpu else None,
                "upload_mb": ((st.get("device") or {}).get("upload_bytes") or 0) / 2**20, "stream_mb": ((st.get("device") or {}).get("stream_bytes") or 0) / 2**20}

    def ref(self, q: str):
        if q not in self.refs:
            sql = ldb.query_path(q).read_text()
            cols, rows = reference.duck_rows(sql)
            self.refs[q] = (rows, reference.has_order_by(sql))
            # the output columns the result is ordered by: rows that are equal on all of them may come in any order
            # (TPC-DS Q65, ORDER BY two columns with LIMIT 100: two of the hundred rows tie, and their order changes
            # from run to run; a comparison row by row called nine correct plans wrong)
            self.okeys[q] = reference.order_keys(sql, cols)
        return self.refs[q]

    # ---- one execution of a plan ----
    def measure(self, q: str, ir: str, reps: int, rid: str) -> dict:
        if re.search(r'\b(method|access|access_index) = "', ir):     # PostgreSQL's decisions: not taken by LingoDB
            return {"ok": False, "error": "not a plan this engine runs: a join method or a table access is no decision of LingoDB"}
        if self.nat is not None:
            return self.measure_native(q, ir, reps)
        ref_rows, ordered = self.ref(q)
        if 'device = "gpu"' not in ir:
            times, last = [], None
            par = dbir_loop.plan_workers(ir) or self.par   # the plan's own `workers` decision
            for _ in range(reps):
                last = ldb.run_mlir(ir, skip_optimizer=True, parallelism=par)
                if not last.ok:
                    return {"ok": False, "error": (last.stderr or last.stdout)[-2500:], "kind": "cpu"}
                times.append(last.exec_ms)
            ok, msg = reference.compare(last.rows, ref_rows, ordered, order_keys=self.okeys.get(q))
            m = statistics.median(times)
            return {"ok": ok, "msg": msg, "kind": "cpu", "total_ms": m, "cpu_ms": m, "device_ms": 0.0, "roots": [], "notes": []}
        tag = f"q{q}_{rid}"
        try:
            cut_ir, plans = cut(ir, self.work, tag)
        except RuntimeError as e:
            return {"ok": False, "error": str(e)[-2500:], "kind": "cut"}
        whole = len(plans["roots"]) == 1 and len(re.findall(r"^\s+%\d+ = dbq\.", cut_ir, re.M)) == 1
        dev_times, roots, tables, notes = [], [], [], []
        for i in range(reps + 1):   # the first execution warms up (kernel compilation, dictionary uploads) and is not timed
            ex = Executor(self.dstore, plans.get("tables"))
            tables, per = [], []
            try:
                for root in plans["roots"]:
                    t0 = time.perf_counter()
                    tables.append(ex.run(root))
                    per.append((time.perf_counter() - t0) * 1e3)
            except NotImplementedError as e:
                return {"ok": False, "error": f"device executor: {e}", "kind": "device"}
            if i == 0:
                continue
            dev_times.append(sum(per))
            notes = ex.notes
            roots = [{"table": r["table"], "rows": t.num_rows, "columns": [o["name"] for o in r["output"]], "ms": ms}
                     for r, t, ms in zip(plans["roots"], tables, per)]
        dev = statistics.median(dev_times)
        out = {"kind": "whole" if whole else "hybrid", "device_ms": dev, "roots": roots, "notes": notes[:20], "n_roots": len(roots)}
        if whole:
            m = re.search(r"dbq\.result %\d+ \[(.*?)\] => \[(.*?)\]", cut_ir)
            keys = [k.strip().lstrip("@").replace("::@", "::") for k in m.group(1).split(",")]
            colmap = {o["col"]: o["name"] for o in plans["roots"][0]["output"]}
            tbl = tables[0]
            got = [[norm(v) for v in row] for row in zip(*[tbl.column(colmap[k]).to_pylist() for k in keys])]
            ref = [[norm(v) for v in r] for r in ref_rows]
            if not ordered:
                got.sort(key=lambda r: [str(x) for x in r]); ref.sort(key=lambda r: [str(x) for x in r])
            ok = len(got) == len(ref) and all(same(x, y) for ra, rb in zip(got, ref) for x, y in zip(ra, rb))
            out.update(ok=ok, msg="" if ok else f"got {len(got)} rows {got[:2]} expected {len(ref)} rows {ref[:2]}"[:300],
                       cpu_ms=0.0, total_ms=dev)
            return out
        externs = []
        for root, t in zip(plans["roots"], tables):
            path = self.work / f"{tag}.{root['table']}.arrow"
            with ipc.new_file(str(path), t.schema) as w:
                w.write_table(t, max_chunksize=20000)
            externs += ["--extern", f"{root['table']}={path}"]
        times, last = [], None
        for _ in range(reps):
            last = ldb.run_mlir(cut_ir, skip_optimizer=True, parallelism=self.par, extra_args=externs)
            if not last.ok:
                return {**out, "ok": False, "error": "remainder: " + (last.stderr or last.stdout)[-2000:]}
            times.append(last.exec_ms)
        ok, msg = reference.compare(last.rows, ref_rows, ordered, order_keys=self.okeys.get(q))
        cpu = statistics.median(times)
        out.update(ok=ok, msg=msg, cpu_ms=cpu, total_ms=dev + cpu)
        return out

    # ---- requests ----
    def baseline(self, r: dict) -> dict:
        q = str(r["q"])
        snap = self.work / f"q{q}_snap"
        base = ldb.run_sql_file(ldb.query_path(q), snapshot_dir=snap, parallelism=self.par)
        if not base.ok:
            return {"ok": False, "error": base.stderr[-2000:]}
        qopt = ldb.strip_locations(ldb.snapshot("qopt", snap))
        opt_ir = dbir_loop.lift_to_dbq(qopt)
        res = self.measure(q, opt_ir, int(r.get("reps", 2)), r["id"])
        out = {"ir": opt_ir, "exec_ms": res.get("total_ms"), "ok": res.get("ok", False), "msg": res.get("msg", res.get("error", ""))}
        out["lowers_back"], out["lowers_back_why"] = dbir_loop.lowers_back(qopt, opt_ir)   # the lift need not be trusted
        _, rows = reference.duck_rows("select table_name, estimated_size from duckdb_tables() order by table_name")
        out["stats"] = "\n".join(f"- {t}: {n} rows" for t, n in rows)
        if r.get("track"):
            out.update(self.track(opt_ir))
        return out

    def track(self, ir: str) -> dict:
        """One tracked execution of a CPU plan: the plan annotated with rows_actual and the estimation-error table."""
        old = ldb.DEFAULT_PARALLELISM
        ldb.DEFAULT_PARALLELISM = dbir_loop.plan_workers(ir) or self.par
        try:
            ann, st, tres = actuals.annotate(ir)
            if tres.ok and st:
                return {"annotated": ann, "actuals_md": actuals.summary(st)}
            return {"track_error": (tres.stderr or "")[-500:]}
        except Exception as e:  # noqa: BLE001 - tracking is optional feedback
            return {"track_error": f"{type(e).__name__}: {e}"[:500]}
        finally:
            ldb.DEFAULT_PARALLELISM = old

    def handle(self, r: dict) -> dict:
        op = r["op"]
        if op == "ping":
            return {"ok": True, "workload": ldb.WORKLOAD, "backend": "native" if self.nat is not None else type(self.dstore.be).__name__}
        if op == "baseline":
            return self.baseline(r)
        if op == "run":
            res = self.measure(str(r["q"]), r["ir"], int(r.get("reps", 2)), r["id"])
            if r.get("track") and res.get("ok") and res.get("kind") == "cpu":
                res.update(self.track(r["ir"]))
            return res
        if op == "card_plans":   # the optimizer's plan of the query for each table of cardinalities (proto/ir2/card_loop.py); nothing is executed
            from device import card_plan
            return {"ok": True, "plans": [card_plan.plan(str(r["q"]), c, self.par) for c in r["cards"]]}
        if op == "sweep":
            q, reps, budget = str(r["q"]), int(r.get("reps", 2)), float(r.get("budget") or 0)
            _TIMEOUT_OVERRIDE[0] = float(r["exec_timeout"]) if r.get("exec_timeout") else None
            out = []
            for i, ir in enumerate(r["plans"]):
                times, last = [], None
                for k in range(reps):
                    try:
                        last = self.measure(q, ir, 1, r["id"] + f"s{i}_{k}")
                    except subprocess.TimeoutExpired:
                        last = {"ok": False, "error": f"timeout after {_TIMEOUT_OVERRIDE[0]} s"}
                    if not last.get("ok"):
                        break
                    times.append(last["total_ms"])
                    if budget and k == 0 and times[0] > budget:
                        break
                if last.get("ok"):
                    out.append({"ok": True, "ms": statistics.median(times), "reps": len(times)})
                else:
                    out.append({"ok": False, "error": (last.get("error") or last.get("msg") or "")[-600:]})
                print(f"  sweep {i + 1}/{len(r['plans'])}: {out[-1]}", flush=True)
            _TIMEOUT_OVERRIDE[0] = None
            return {"ok": True, "results": out}
        if op == "time_pair":
            q, reps = str(r["q"]), int(r.get("reps", 2))
            ta, tb, last_a, last_b = [], [], None, None
            for i in range(reps):
                last_a = self.measure(q, r["ir_a"], 1, r["id"] + f"a{i}")
                last_b = self.measure(q, r["ir_b"], 1, r["id"] + f"b{i}")
                if not last_a.get("ok") or not last_b.get("ok"):
                    return {"ok": False, "a": last_a, "b": last_b}
                ta.append(last_a["total_ms"]); tb.append(last_b["total_ms"])
            return {"ok": True, "a_ms": statistics.median(ta), "b_ms": statistics.median(tb), "a": last_a, "b": last_b}
        if op == "time_set":   # several plans of one query, interleaved: every round executes every plan once
            q, reps = str(r["q"]), int(r.get("reps", 5))
            _TIMEOUT_OVERRIDE[0] = float(r["exec_timeout"]) if r.get("exec_timeout") else None
            times, bad = [[] for _ in r["plans"]], [None] * len(r["plans"])
            for i in range(int(r.get("warmup", 0))):   # untimed executions of the first plan: the tables come into the page cache
                try:
                    self.measure(q, r["plans"][0], 1, r["id"] + f"w{i}")
                except subprocess.TimeoutExpired:
                    pass
            n = len(r["plans"])
            for i in range(reps):
                for j in [(i + k) % n for k in range(n)]:   # round i starts with plan i: no plan always runs first
                    ir = r["plans"][j]
                    if bad[j] is not None:   # failed, or returned another result, in an earlier round: not executed again
                        continue
                    try:
                        m = self.measure(q, ir, 1, r["id"] + f"p{j}_{i}")
                    except subprocess.TimeoutExpired:
                        m = {"ok": False, "error": f"timeout after {_TIMEOUT_OVERRIDE[0]} s"}
                    if m.get("ok"):
                        times[j].append(m["total_ms"])
                    else:   # `measure` reports a result that differs from DuckDB's with "msg" and no "error"
                        bad[j] = {"wrong": "error" not in m, "error": (m.get("error") or m.get("msg") or "failed")[-600:]}
            _TIMEOUT_OVERRIDE[0] = None
            return {"ok": True, "results": [{"ok": b is None, "ms": statistics.median(t) if t else None, "times": t, **(b or {})}
                                            for t, b in zip(times, bad)]}
        return {"ok": False, "error": f"unknown op {op}"}

    def serve(self):
        print(f"worker ready: {ldb.WORKLOAD}, {'native' if self.nat is not None else type(self.dstore.be).__name__}, rpc {self.rpc}", flush=True)
        while not (self.rpc / "STOP").exists():
            reqs = sorted((self.rpc / "req").glob("*.json"))
            if not reqs:
                time.sleep(0.5)
                continue
            f = reqs[0]
            claimed = f.with_suffix(".claimed")
            try:
                f.rename(claimed)   # atomic claim: a second worker on the same directory cannot take the same request
                r = json.loads(claimed.read_text())
            except (json.JSONDecodeError, OSError):
                time.sleep(1)
                continue
            t0 = time.time()
            try:
                out = self.handle(r)
            except Exception as e:  # noqa: BLE001
                out = {"ok": False, "error": f"{type(e).__name__}: {e}\n{traceback.format_exc()[-1500:]}"}
            out["seconds"] = time.time() - t0
            tmp = self.rpc / "res" / f"{r['id']}.{os.getpid()}.tmp"
            tmp.write_text(json.dumps(out))
            tmp.rename(self.rpc / "res" / f"{r['id']}.json")
            claimed.unlink(missing_ok=True)
            print(f"{time.strftime('%H:%M:%S')} {r['op']} q{r.get('q', '')} -> ok={out.get('ok')} {out.get('kind', '')} "
                  f"{out.get('total_ms', out.get('exec_ms', ''))} ms in {out['seconds']:.0f} s", flush=True)
        (self.rpc / "STOP").unlink(missing_ok=True)
        if self.nat is not None:
            self.nat.server.close()
        print("worker stopped", flush=True)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", default=ldb.WORKLOAD)
    ap.add_argument("--backend", default="cupy")
    ap.add_argument("--rpc", type=Path, required=True)
    ap.add_argument("--parallelism", default="12")
    ap.add_argument("--cpus", default=None, help="native backend: taskset CPU list of the server")
    ap.add_argument("--vram-budget-mb", type=float, default=None, help="native backend: VRAM budget of the device engine")
    ap.add_argument("--mem-gb", type=float, default=20.0, help="an execution whose anonymous memory passes this many GB is killed and counts as failed")
    args = ap.parse_args()
    ldb.set_workload(args.workload)
    MEM_GB[0] = args.mem_gb
    Worker(args.rpc, args.backend, args.parallelism, args.cpus, args.vram_budget_mb).serve()


if __name__ == "__main__":
    main()
