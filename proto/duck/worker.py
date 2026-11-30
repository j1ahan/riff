#!/usr/bin/env python3
"""The execution worker for DuckDB: the requests of proto/device/exec_worker.py, answered by proto/duck/engine.py.

The tuning loop (proto/ir2/loop.py --engine duckdb) and the timing tool (proto/retime_set.py) talk to it through the
same file RPC as to the LingoDB worker, so both run unchanged against this engine.

  ping        {"workload", "backend": "duckdb 2.0.1", "engine": "duckdb"}
  baseline    lifts DuckDB's plan of the query and times it as a plan of the interface (the arrangement DuckDB chose,
              imposed); "native_ms" is DuckDB's own execution with nothing imposed. One untimed execution comes first
              (the tables come into the buffer pool).
  run, sweep, time_pair, time_set    as in exec_worker.py. A plan text that is engine.NATIVE stands for DuckDB's own
              plan. Every execution is compared with the rows of DuckDB's own plan.

Nothing is counted on the data: the loop runs with --blind on this engine (estimates and times).

    .local/envs/duck201/bin/python proto/duck/worker.py --workload job --rpc DIR --threads 12
"""
from __future__ import annotations

import argparse
import json
import os
import statistics
import sys
import time
import traceback
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import engine  # noqa: E402
import ldb  # noqa: E402


class Worker:
    def __init__(self, rpc: Path, threads: int, memory_limit: str | None):
        self.rpc = rpc
        (rpc / "req").mkdir(parents=True, exist_ok=True)
        (rpc / "res").mkdir(parents=True, exist_ok=True)
        self.eng = self.make_engine(threads, memory_limit)
        self.refs: dict[str, list[tuple]] = {}
        self.timeout: float | None = None

    # what another engine side under the same requests replaces (proto/pg/worker.py)
    name, label, native, refused = "duckdb", f"duckdb {engine.VERSION}", engine.NATIVE, engine.Refused

    def make_engine(self, threads: int, memory_limit: str | None):
        return engine.Duck(threads=threads, memory_limit=memory_limit)

    def ref(self, q: str) -> list[tuple]:
        if q not in self.refs:
            self.refs[q] = self.eng.reference_rows(q)
        return self.refs[q]

    def measure(self, q: str, ir: str, reps: int) -> dict:
        r = self.eng.run(q, ir, reps=reps, check_rows=self.ref(q), timeout=self.timeout)
        if "times" not in r:
            return {"ok": False, "error": r.get("error", "failed"), "kind": self.name}
        m = statistics.median(r["times"])
        return {"ok": r["ok"], "msg": r.get("msg", ""), "kind": self.name, "total_ms": m, "cpu_ms": m, "device_ms": 0.0, "roots": [], "notes": [],
                "arrangement": r.get("arrangement"), "threads": r.get("threads"), "planned_again": r.get("planned_again")}

    def baseline(self, r: dict) -> dict:
        q = str(r["q"])
        try:
            ir = self.eng.lift(q)
        except self.refused as e:
            return {"ok": False, "error": f"not lifted: {e}"}
        self.eng.run(q, None)                                   # untimed
        res = self.measure(q, ir, int(r.get("reps", 2)))
        nat = self.measure(q, self.native, int(r.get("reps", 2)))
        return {"ir": ir, "exec_ms": res.get("total_ms"), "native_ms": nat.get("total_ms"), "ok": res.get("ok", False),
                "msg": res.get("msg", res.get("error", "")),
                "stats": "\n".join(f"- {t}: {n} rows" for t, n in sorted(self.eng._tables.items()))}

    def handle(self, r: dict) -> dict:
        op = r["op"]
        if op == "ping":
            return {"ok": True, "workload": ldb.WORKLOAD, "backend": self.label, "engine": self.name, "threads": self.eng.threads}
        if op == "baseline":
            return self.baseline(r)
        if op == "run":
            return self.measure(str(r["q"]), r["ir"], int(r.get("reps", 2)))
        q = str(r.get("q"))
        self.timeout = float(r["exec_timeout"]) if r.get("exec_timeout") else None
        try:
            if op == "sweep":
                reps, budget, out = int(r.get("reps", 2)), float(r.get("budget") or 0), []
                for i, ir in enumerate(r["plans"]):
                    times, last = [], None
                    for k in range(reps):
                        last = self.measure(q, ir, 1)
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
                return {"ok": True, "results": out}
            if op == "time_pair":
                reps, ta, tb, a, b = int(r.get("reps", 2)), [], [], None, None
                for _ in range(reps):
                    a = self.measure(q, r["ir_a"], 1)
                    b = self.measure(q, r["ir_b"], 1)
                    if not a.get("ok") or not b.get("ok"):
                        return {"ok": False, "a": a, "b": b}
                    ta.append(a["total_ms"]); tb.append(b["total_ms"])
                return {"ok": True, "a_ms": statistics.median(ta), "b_ms": statistics.median(tb), "a": a, "b": b}
            if op == "time_set":   # several plans of one query, interleaved: every round executes every plan once
                reps, n = int(r.get("reps", 5)), len(r["plans"])
                times, bad = [[] for _ in r["plans"]], [None] * n
                for _ in range(int(r.get("warmup", 0))):
                    self.measure(q, r["plans"][0], 1)
                for i in range(reps):
                    for j in [(i + k) % n for k in range(n)]:   # round i starts with plan i: no plan always runs first
                        if bad[j] is not None:
                            continue
                        m = self.measure(q, r["plans"][j], 1)
                        if m.get("ok"):
                            times[j].append(m["total_ms"])
                        else:   # a result that differs from DuckDB's own is reported with "msg" and no "error"
                            bad[j] = {"wrong": "error" not in m, "error": (m.get("error") or m.get("msg") or "failed")[-600:]}
                return {"ok": True, "results": [{"ok": b is None, "ms": statistics.median(t) if t else None, "times": t, **(b or {})}
                                                for t, b in zip(times, bad)]}
        finally:
            self.timeout = None
        return {"ok": False, "error": f"unknown op {op}"}

    def serve(self) -> None:
        print(f"worker ready: {ldb.WORKLOAD}, {self.label}, {self.eng.threads} threads, rpc {self.rpc}", flush=True)
        while not (self.rpc / "STOP").exists():
            reqs = sorted((self.rpc / "req").glob("*.json"))
            if not reqs:
                time.sleep(0.2)
                continue
            f = reqs[0]
            claimed = f.with_suffix(".claimed")
            try:
                f.rename(claimed)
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
            tmp.write_text(json.dumps(out, default=str))
            tmp.rename(self.rpc / "res" / f"{r['id']}.json")
            claimed.unlink(missing_ok=True)
            print(f"{time.strftime('%H:%M:%S')} {r['op']} q{r.get('q', '')} -> ok={out.get('ok')} {out.get('total_ms', out.get('exec_ms', ''))} ms in {out['seconds']:.1f} s", flush=True)
        (self.rpc / "STOP").unlink(missing_ok=True)
        print("worker stopped", flush=True)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", default="job")
    ap.add_argument("--rpc", type=Path, required=True)
    ap.add_argument("--threads", type=int, default=12)
    ap.add_argument("--memory-limit", default=None)
    args = ap.parse_args()
    ldb.set_workload(args.workload)
    Worker(args.rpc, args.threads, args.memory_limit).serve()


if __name__ == "__main__":
    main()
