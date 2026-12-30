#!/usr/bin/env python3
"""What the verifier costs per candidate (4-3; the paragraph "Cost" of the evaluation): every candidate of the given
loop runs, checked again against its reference plan, stage by stage. Nothing is executed.

Inputs: <run>/q*/optimizer_dbq.mlir (the reference plan) and <run>/q*/cand_<round>_<i>.mlir (the candidates), and
<run>/q*/log.json for each candidate's execution time in the loop (`ms`) and its round's model call (`llm_seconds`).

Stages of one check, as proto/lean_gate.Gate runs it:
  encode     the candidate written as a term of the model (lean_gate.translate) and the facts the engine rules read
             (lean_gate.engine_facts); the reference plan's are written once per query (`encode_reference`)
  check      one JSON line to a running `dbqcheck -` and its answer: the proven function `check` and the engine rules
  total      encode + check
Warm: dbqcheck running, `--reps` calls of each pair. Two readings per pair: `total_ms`, the minimum of encode plus the
minimum of check (the first measurement, 12-14), and `total_median_ms`, the median over the repetitions of one complete
check (encode + check of the same repetition; 12-24, the one the paper reports). Cold: a new dbqcheck process for the first pair of every query, from its start to its
first answer. Every answer is compared with the verdict the loop recorded (`lean`); a difference is counted.

Writes <out>/pairs.jsonl and <out>/summary.json: per run and over all runs, the number of pairs and the median, 95th
and 99th percentile and maximum (ms) of encode, check and total; the cold start; the total as a share of the
candidate's execution time and of its round's model call (median, 99th percentile, maximum); the same by the number
of operators of the candidate (buckets).

    nice -n 10 .venv/bin/python proto/gate_latency.py --runs proto/runs/device/ir2_haiku_job_df_cf1 ... --out proto/runs/gate_latency_cf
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

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "proto"))
import lean_gate  # noqa: E402


def pct(xs: list[float], p: float) -> float | None:
    if not xs:
        return None
    s = sorted(xs)
    return s[min(len(s) - 1, max(0, round(p / 100 * (len(s) - 1))))]


def stats(xs: list[float]) -> dict:
    return {"n": len(xs), "median": pct(xs, 50), "p95": pct(xs, 95), "p99": pct(xs, 99), "max": max(xs) if xs else None}


class Check:
    def __init__(self):
        self.proc = subprocess.Popen([str(lean_gate.DBQCHECK), "-"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)

    def ask(self, line: str) -> str:
        self.proc.stdin.write(line + "\n")
        self.proc.stdin.flush()
        return self.proc.stdout.readline().strip()

    def close(self) -> None:
        self.proc.stdin.close()
        self.proc.wait()


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--runs", nargs="+", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--reps", type=int, default=3)
    a = ap.parse_args()
    a.out.mkdir(parents=True, exist_ok=True)
    rows, colds, mismatch = [], [], 0
    t_all = time.time()
    for run in a.runs:
        for qd in sorted(p for p in run.glob("q*") if p.is_dir() and "." not in p.name):
            ref_f, log_f = qd / "optimizer_dbq.mlir", qd / "log.json"
            cands = sorted(qd.glob("cand_*.mlir"))
            if not ref_f.exists() or not cands:
                continue
            ref = ref_f.read_text()
            log = json.loads(log_f.read_text()) if log_f.exists() else {}
            exec_ms, llm_s, recorded = {}, {}, {}
            for rd in log.get("rounds") or []:
                llm_s[rd.get("round")] = rd.get("llm_seconds")
                for c in rd.get("candidates") or []:
                    exec_ms[(rd.get("round"), c.get("i"))] = c.get("ms")
                    recorded[(rd.get("round"), c.get("i"))] = c.get("lean")
            t0 = time.perf_counter()
            try:
                S, SE = lean_gate.translate(ref), lean_gate.engine_facts(ref)
            except Exception as e:  # noqa: BLE001  a reference the encoder refuses: no pair of this query
                print(f"{run.name}/{qd.name}: reference not encoded: {e}", flush=True)
                continue
            enc_ref = (time.perf_counter() - t0) * 1e3
            chk, first = None, True
            for cf in cands:
                m = re.match(r"cand_(\d+)_(\d+)\.mlir", cf.name)
                key = (int(m.group(1)), int(m.group(2))) if m else None
                cand = cf.read_text()
                try:
                    n_ops = len(lean_gate.parse(cand)[0])
                except Exception:  # noqa: BLE001
                    n_ops = None
                enc, ck, ans = [], [], None
                for _ in range(a.reps):
                    t0 = time.perf_counter()
                    try:
                        C, CE = lean_gate.translate(cand), lean_gate.engine_facts(cand)
                        line = json.dumps({"S": S, "C": C, "SE": SE, "CE": CE}, separators=(",", ":"))
                    except Exception:  # noqa: BLE001  the encoder refuses it: rejected without a call of dbqcheck
                        enc.append((time.perf_counter() - t0) * 1e3)
                        ck.append(0.0)
                        ans = "untranslatable"
                        continue
                    t1 = time.perf_counter()
                    enc.append((t1 - t0) * 1e3)
                    if first:                     # cold: a new process for the first pair of the query
                        if chk is not None:
                            chk.close()
                        ts = time.perf_counter()
                        chk = Check()
                        ans = chk.ask(line)
                        colds.append({"run": run.name, "q": qd.name, "ms": (time.perf_counter() - ts) * 1e3})
                        first = False
                        t1 = time.perf_counter()
                    ans = chk.ask(line)
                    ck.append((time.perf_counter() - t1) * 1e3)
                verdict = "accept" if ans == "accept" else ("untranslatable" if ans == "untranslatable" else "reject")
                rec = recorded.get(key)
                if rec is not None and (rec == "accept") != (verdict == "accept"):
                    mismatch += 1
                e, c = min(enc), min(ck)
                whole = [x + y for x, y in zip(enc, ck)]          # one complete check per repetition: encode + check
                rows.append({"run": run.name, "q": qd.name, "cand": cf.name, "ops": n_ops, "encode_ms": e, "check_ms": c, "total_ms": e + c,
                             "total_reps_ms": whole, "total_median_ms": statistics.median(whole), "total_min_ms": min(whole),
                             "encode_reference_ms": enc_ref, "verdict": verdict, "recorded": rec,
                             "exec_ms": exec_ms.get(key), "llm_s": llm_s.get(key[0]) if key else None})
            if chk is not None:
                chk.close()
        print(f"{run.name}: {sum(1 for r in rows if r['run'] == run.name)} pairs", flush=True)
    (a.out / "pairs.jsonl").write_text("".join(json.dumps(r) + "\n" for r in rows))

    def block(rs: list[dict]) -> dict:
        tot = [r["total_ms"] for r in rs]
        share_exec = [r["total_ms"] / r["exec_ms"] for r in rs if r.get("exec_ms")]
        share_llm = [r["total_ms"] / (r["llm_s"] * 1e3) for r in rs if r.get("llm_s")]
        med = [r["total_median_ms"] for r in rs]
        share_med = [r["total_median_ms"] / r["exec_ms"] for r in rs if r.get("exec_ms")]
        return {"pairs": len(rs), "encode_ms": stats([r["encode_ms"] for r in rs]), "check_ms": stats([r["check_ms"] for r in rs]),
                "total_ms": stats(tot), "share_of_execution": stats(share_exec), "share_of_model_call": stats(share_llm),
                # per pair the median of the repetitions' complete checks (encode + check of the same repetition)
                "total_median_ms": stats(med), "total_min_ms": stats([r["total_min_ms"] for r in rs]),
                "share_of_execution_median": {**stats(share_med), "mean": (sum(share_med) / len(share_med)) if share_med else None},
                "max_ops": max((r["ops"] or 0) for r in rs) if rs else None}
    buckets = {}
    for lo, hi in ((0, 20), (20, 40), (40, 80), (80, 160), (160, 10**9)):
        rs = [r for r in rows if r["ops"] is not None and lo <= r["ops"] < hi]
        if rs:
            buckets[f"{lo}-{hi if hi < 10**9 else 'max'} operators"] = block(rs)
    summary = {"reps": a.reps, "seconds": round(time.time() - t_all, 1), "verdicts_differing_from_the_loops": mismatch,
               "all": block(rows), "cold_start_ms": stats([c["ms"] for c in colds]),
               "per_run": {run.name: block([r for r in rows if r["run"] == run.name]) for run in a.runs},
               "per_size": buckets}
    (a.out / "summary.json").write_text(json.dumps(summary, indent=1))
    print(json.dumps({k: summary[k] for k in ("verdicts_differing_from_the_loops", "all", "cold_start_ms")}, indent=1))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
