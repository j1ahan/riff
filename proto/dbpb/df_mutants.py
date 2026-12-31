#!/usr/bin/env python3
"""Semantic mutants of DataFusion's own physical plans: what result comparison lets through, and what dbq's verifier does.

The DataFusion counterpart of proto/mutants.py (LingoDB). For every query of a workload, DataFusion's own plan is
serialized in DBPlanBench's succinct JSON (the format DBPlanBench's LLM edits), changed in one place per mutant, executed
on the workload's data, and compared with the unchanged plan's result by DBPlanBench's own comparison
(modal_controller.utils.compare_result_sets): `same`, `differs`, `fails`, or `timeout`. Every mutant is also judged by
dbq's verifier on DataFusion (proto/dbpb/verdict.py with dbq-df: the operators outside the inner-join blocks judged by
the Lean check), without executing it. The kinds are those of proto/mutants.py, one small semantic change, none a decision:

  cmp        one comparison flipped: Lt <-> LtEq, Gt <-> GtEq, Eq <-> NotEq (filters and join filters)
  const      one literal moved: integer + 1, date + 1 day, decimal + 1 unit
  logic      one And <-> Or
  aggfn      one aggregate function replaced: sum -> max, min <-> max
  joinkind   semi <-> anti (LEFTSEMI <-> LEFTANTI, RIGHTSEMI <-> RIGHTANTI)
  nullseq    a hash join made null-safe (nullEqualsNull)
  sortdir    one sort key asc <-> desc (with the same key of a SortPreservingMerge above it)
  limit      the fetch of a top-k + 1 (with the SortPreservingMerge above it), or of a limit
  dropfilter one filter without a projection removed (its consumer reads its input)

At most --per sites per kind and query, chosen with a fixed seed. Build dbq-df as in docs/RUN.md and build
the Lean verifier first. Run this script in DBPlanBench's Python environment with its DataFusion build.
Set DBPB_SRC to the directory containing modal_controller in the DBPlanBench checkout.

    python proto/dbpb/df_mutants.py \
        --workload tpch10 --out proto/runs/dfmut/tpch10 [--per 2 --cpu 8 --queries 1 3]

Writes <out>/mutants.jsonl (one row per mutant: q, kind, site, outcome, times, verdict, why), <out>/plans.jsonl.gz (the
mutant plans, for the counterexample search), <out>/summary.json. --resume skips mutants already in mutants.jsonl.
"""
from __future__ import annotations

import argparse
import base64
import copy
import gzip
import json
import multiprocessing as mp
import os
import random
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = Path(os.environ.get("DBPB_SRC", ROOT / ".local" / "ext" / "dbplanbench-build" / "src"))
DATA = {"jobc": "job"}


# ---------------------------------------------------------------- execution in a child process (killed on timeout)

def compare_result_sets(baseline_data: str, model_data: str, rounding: int = 6) -> bool:
    """DBPlanBench's comparison (modal_controller/utils.py), copied verbatim: its module imports boto3, which is not
    installed here. Order-independent: both results sorted, floats rounded to `rounding` decimals, NaN == NaN."""
    import pandas as pd
    from io import StringIO
    try:
        baseline_df = pd.read_json(StringIO(baseline_data))
        model_df = pd.read_json(StringIO(model_data))
        if sorted(baseline_df.columns.tolist()) != sorted(model_df.columns.tolist()):
            return False
        model_df = model_df[baseline_df.columns]
        if len(baseline_df) != len(model_df):
            return False
        try:
            baseline_sorted = baseline_df.sort_values(by=list(baseline_df.columns)).reset_index(drop=True)
            model_sorted = model_df.sort_values(by=list(model_df.columns)).reset_index(drop=True)
        except Exception:
            baseline_sorted = baseline_df.reset_index(drop=True)
            model_sorted = model_df.reset_index(drop=True)
        float_cols = baseline_sorted.select_dtypes(include=["floating"]).columns
        baseline_sorted[float_cols] = baseline_sorted[float_cols].round(rounding)
        model_sorted[float_cols] = model_sorted[float_cols].round(rounding)
        eq = baseline_sorted.eq(model_sorted)
        both_na = baseline_sorted.isna() & model_sorted.isna()
        diff_mask = ~(eq | both_na)
        return not diff_mask.to_numpy().any()
    except Exception:
        return False



def _worker(conn, folder: str, cpu: int) -> None:
    sys.path.insert(0, str(SRC))
    from modal_controller.db_base import DataFusionDB          # noqa: E402
    base: dict[str, str] = {}
    while True:
        msg = conn.recv()
        if msg is None:
            return
        op = msg["op"]
        try:
            db = DataFusionDB(data_folder=folder, cpu_limit=str(cpu), verbose=False)
            if op == "plan":
                conn.send({"plan": db.serialize_query_to_physical_plan(msg["sql"])})
                continue
            t0 = time.perf_counter()
            r = db.execute_serialized_physical_plan(msg["plan"])
            ms = (time.perf_counter() - t0) * 1000
            if r.is_exec_error or r.data is None:
                conn.send({"outcome": "fails", "ms": ms, "error": str(r.error_message)[:400]})
                continue
            data = r.data.to_pandas().to_json()
            if op == "base":
                base[msg["key"]] = data
                conn.send({"outcome": "base", "ms": ms, "rows": r.data.num_rows})
            else:
                same = compare_result_sets(base[msg["key"]], data)
                conn.send({"outcome": "same" if same else "differs", "ms": ms, "rows": r.data.num_rows})
        except Exception as e:  # noqa: BLE001
            conn.send({"outcome": "fails", "ms": 0.0, "error": f"{type(e).__name__}: {str(e)[:400]}"})


class Executor:
    def __init__(self, folder: str, cpu: int):
        self.folder, self.cpu, self.p = folder, cpu, None
        self.bases: dict[str, str] = {}

    def _start(self):
        self.conn, child = mp.Pipe()
        self.p = mp.Process(target=_worker, args=(child, self.folder, self.cpu), daemon=True)
        self.p.start()

    def call(self, msg: dict, timeout: float) -> dict:
        if self.p is None or not self.p.is_alive():
            self._start()
            for key, plan in self.bases.items():         # a fresh child knows no base result: run them again
                self.conn.send({"op": "base", "key": key, "plan": plan})
                self.conn.recv()
        self.conn.send(msg)
        if self.conn.poll(timeout):
            return self.conn.recv()
        self.p.kill(); self.p.join(); self.p = None
        return {"outcome": "timeout", "ms": timeout * 1000}

    def base(self, key: str, plan: str, timeout: float) -> dict:
        r = self.call({"op": "base", "key": key, "plan": plan}, timeout)
        if r.get("outcome") == "base":
            self.bases = {key: plan}                      # only the current query's base is kept
        return r

    def close(self):
        if self.p is not None and self.p.is_alive():
            self.conn.send(None); self.p.join(5)


# ---------------------------------------------------------------- mutation sites in the succinct JSON

CMP = {"Lt": "LtEq", "LtEq": "Lt", "Gt": "GtEq", "GtEq": "Gt", "Eq": "NotEq", "NotEq": "Eq"}
LOGIC = {"And": "Or", "Or": "And"}
AGG = {"sum": "max", "min": "max", "max": "min"}
JOINKIND = {"LEFTSEMI": "LEFTANTI", "LEFTANTI": "LEFTSEMI", "RIGHTSEMI": "RIGHTANTI", "RIGHTANTI": "RIGHTSEMI"}


def _walk(e, path):
    """Every dict inside expression e with its path (list of keys / indices)."""
    if isinstance(e, dict):
        yield path, e
        for k, v in e.items():
            yield from _walk(v, path + [k])
    elif isinstance(e, list):
        for i, v in enumerate(e):
            yield from _walk(v, path + [i])


def _get(obj, path):
    for k in path:
        obj = obj[k]
    return obj


def _bump_literal(lit: dict) -> bool:
    for k in ("int64Value", "int32Value", "int16Value", "int8Value", "uint64Value", "uint32Value"):
        if k in lit:
            lit[k] = str(int(lit[k]) + 1) if isinstance(lit[k], str) else lit[k] + 1
            return True
    if "date32Value" in lit:
        lit["date32Value"] = int(lit["date32Value"]) + 1
        return True
    if "decimal128Value" in lit and "value" in lit["decimal128Value"]:
        raw = base64.b64decode(lit["decimal128Value"]["value"])
        v = int.from_bytes(raw, "big", signed=True) + 1
        lit["decimal128Value"]["value"] = base64.b64encode(v.to_bytes(len(raw), "big", signed=True)).decode()
        return True
    return False


def _has_literal_to_bump(lit: dict) -> bool:
    return any(k in lit for k in ("int64Value", "int32Value", "int16Value", "int8Value", "uint64Value", "uint32Value",
                                  "date32Value")) or ("decimal128Value" in lit and "value" in lit["decimal128Value"])


def sites(plan: dict) -> list[tuple[str, tuple]]:
    """(kind, site) for every place where a mutant of each kind can be made; a site is a tuple of plain values."""
    s = plan["structure"]
    out: list[tuple[str, tuple]] = []
    parents: dict[str, list] = {}
    for nid, node in s.items():
        (t, body), = node.items()
        for f in ("input", "left", "right"):
            if f in body:
                parents.setdefault(str(body[f]), []).append((nid, f))
    for nid, node in s.items():
        (t, body), = node.items()
        exprs = []
        if t == "filter" and "expr" in body:
            exprs.append(("expr",))
        if t in ("hashJoin", "nestedLoopJoin", "sortMergeJoin") and isinstance(body.get("filter"), dict) and "expression" in body["filter"]:
            exprs.append(("filter", "expression"))
        for root in exprs:
            for path, d in _walk(_get(body, list(root)), list(root)):
                if "binaryExpr" in d:
                    op = d["binaryExpr"].get("op")
                    if op in CMP:
                        out.append(("cmp", (nid, t, tuple(path))))
                    if op in LOGIC:
                        out.append(("logic", (nid, t, tuple(path))))
                if "literal" in d and isinstance(d["literal"], dict) and _has_literal_to_bump(d["literal"]):
                    out.append(("const", (nid, t, tuple(path))))
        if t == "aggregate":
            for i, a in enumerate(body.get("aggrExpr", [])):
                fn = a.get("aggregateExpr", {}).get("userDefinedAggrFunction")
                if fn in AGG:
                    out.append(("aggfn", (nid, t, i)))
        if t == "hashJoin":
            if body.get("joinType") in JOINKIND:
                out.append(("joinkind", (nid, t)))
            if not body.get("nullEqualsNull"):
                out.append(("nullseq", (nid, t)))
        if t == "sort":
            for i, _ in enumerate(body.get("expr", [])):
                out.append(("sortdir", (nid, t, i)))
            if str(body.get("fetch", "-1")) not in ("-1", "", "None"):
                out.append(("limit", (nid, t)))
        if t in ("globalLimit", "localLimit") and str(body.get("fetch", "-1")) not in ("-1", "", "None"):
            out.append(("limit", (nid, t)))
        if t == "filter" and not body.get("projection") and nid in parents and len(parents[nid]) == 1:
            out.append(("dropfilter", (nid, t)))
    return out


def apply(plan: dict, kind: str, site: tuple) -> dict | None:
    p = copy.deepcopy(plan)
    s = p["structure"]
    nid, t = site[0], site[1]
    body = s[nid][t]
    above = [(k, n) for k, n in s.items() if str(next(iter(n.values())).get("input")) == nid]   # consumers through `input`
    if kind in ("cmp", "logic"):
        d = _get(body, list(site[2]))["binaryExpr"]
        d["op"] = (CMP if kind == "cmp" else LOGIC)[d["op"]]
    elif kind == "const":
        if not _bump_literal(_get(body, list(site[2]))["literal"]):
            return None
    elif kind == "aggfn":
        a = body["aggrExpr"][site[2]]["aggregateExpr"]
        a["userDefinedAggrFunction"] = AGG[a["userDefinedAggrFunction"]]
        # a partial/final pair: change the same aggregate of the aggregate that consumes this one, if it computes it too
        for k, n in above:
            (tt, b), = n.items()
            if tt == "aggregate" and len(b.get("aggrExpr", [])) == len(body["aggrExpr"]):
                b["aggrExpr"][site[2]]["aggregateExpr"]["userDefinedAggrFunction"] = a["userDefinedAggrFunction"]
    elif kind == "joinkind":
        body["joinType"] = JOINKIND[body["joinType"]]
    elif kind == "nullseq":
        body["nullEqualsNull"] = True
    elif kind == "sortdir":
        e = body["expr"][site[2]]["sort"]
        e["asc"] = not e.get("asc", False)
        for k, n in above:
            (tt, b), = n.items()
            if tt == "sortPreservingMerge" and len(b.get("expr", [])) > site[2]:
                b["expr"][site[2]]["sort"]["asc"] = e["asc"]
    elif kind == "limit":
        new = str(int(body["fetch"]) + 1)
        body["fetch"] = new
        for k, n in above:
            (tt, b), = n.items()
            if tt == "sortPreservingMerge" and str(b.get("fetch", "-1")) not in ("-1", ""):
                b["fetch"] = new
    elif kind == "dropfilter":
        child = body["input"]
        for k, n in s.items():
            (tt, b), = n.items()
            for f in ("input", "left", "right"):
                if str(b.get(f)) == nid:
                    b[f] = child
        del s[nid]
    return p


# ---------------------------------------------------------------- dbq's verdicts (a process in dbq's environment)

class Verdicts:
    def __init__(self, data: str, threads: int):
        verifier = Path(__file__).resolve().with_name("verdict.py")
        self.p = subprocess.Popen([str(ROOT / ".venv" / "bin" / "python"), str(verifier),
                                   "--data", data, "--threads", str(threads)], cwd=ROOT, text=True,
                                  stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=sys.stderr)
        line = self.p.stdout.readline()
        assert json.loads(line).get("ready"), line

    def ask(self, r: dict) -> dict:
        self.p.stdin.write(json.dumps(r) + "\n"); self.p.stdin.flush()
        return json.loads(self.p.stdout.readline())

    def close(self):
        self.p.stdin.close(); self.p.wait(30)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", required=True)
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--per", type=int, default=2, help="at most this many sites per kind and query")
    ap.add_argument("--cpu", type=int, default=8)
    ap.add_argument("--queries", nargs="*", default=None)
    ap.add_argument("--min-timeout", type=float, default=60.0)
    ap.add_argument("--factor", type=float, default=10.0, help="a mutant times out after max(min-timeout, factor x base time)")
    ap.add_argument("--resume", action="store_true")
    a = ap.parse_args()
    W = a.workload
    data = str(ROOT / "data" / f"{DATA.get(W, W)}-parquet")
    a.out.mkdir(parents=True, exist_ok=True)
    rows_f, plans_f = a.out / "mutants.jsonl", a.out / "plans.jsonl.gz"
    done = set()
    if a.resume and rows_f.exists():
        for l in open(rows_f):
            r = json.loads(l); done.add((r["q"], r["kind"], json.dumps(r["site"])))
    v = Verdicts(data, a.cpu)
    queries = v.ask({"op": "queries", "workload": W})["queries"]
    if a.queries:
        queries = [q for q in queries if q[0] in set(a.queries)]
    ex = Executor(data, a.cpu)
    t0 = time.time()
    with open(rows_f, "a") as rf, gzip.open(plans_f, "at") as pf:
        for q, sql in queries:
            r = ex.call({"op": "plan", "sql": sql}, 300)
            plan_s = r.get("plan")
            if not plan_s:
                rf.write(json.dumps({"q": q, "kind": None, "site": None, "outcome": "no plan"}) + "\n"); rf.flush()
                continue
            b = ex.base(q, plan_s, 1800)
            if b.get("outcome") != "base":
                rf.write(json.dumps({"q": q, "kind": None, "site": None, "outcome": f"base {b.get('outcome')}", "error": b.get("error")}) + "\n"); rf.flush()
                continue
            plan = json.loads(plan_s)
            own = v.ask({"op": "judge", "sql": sql, "plan": plan})
            rng = random.Random(f"{W}/{q}")
            by_kind: dict[str, list] = {}
            for kind, site in sites(plan):
                by_kind.setdefault(kind, []).append(site)
            chosen = [(k, s) for k, ss in sorted(by_kind.items()) for s in (rng.sample(ss, a.per) if len(ss) > a.per else ss)]
            timeout = max(a.min_timeout, a.factor * b["ms"] / 1000)
            for kind, site in chosen:
                key = (q, kind, json.dumps(list(site)))
                if key in done:
                    continue
                m = apply(plan, kind, site)
                if m is None:
                    continue
                ms = json.dumps(m)
                verdict = v.ask({"op": "judge", "sql": sql, "plan": m})
                res = ex.call({"op": "run", "key": q, "plan": ms}, timeout)
                row = {"q": q, "kind": kind, "site": list(site), "outcome": res.get("outcome"), "base_ms": round(b["ms"], 1),
                       "ms": round(res.get("ms", 0.0), 1), "rows": res.get("rows"), "base_rows": b.get("rows"),
                       "error": res.get("error"), "verdict": verdict.get("verdict"), "why": str(verdict.get("why", ""))[:300],
                       "own_verdict": own.get("verdict")}
                rf.write(json.dumps(row) + "\n"); rf.flush()
                pf.write(json.dumps({"q": q, "kind": kind, "site": list(site), "plan": m}) + "\n")
            print(f"{time.strftime('%H:%M:%S')} {W} q{q}: {len(chosen)} mutants ({time.time() - t0:.0f} s)", flush=True)
    ex.close(); v.close()
    import collections
    rows = [json.loads(l) for l in open(rows_f)]
    c = collections.Counter((r["outcome"], (r.get("verdict") or "").split(":")[0]) for r in rows if r.get("kind"))
    summ = {"workload": W, "mutants": sum(c.values()), "by_outcome_and_verdict": {f"{o} | {vv}": n for (o, vv), n in sorted(c.items())},
            "survive_and_accepted": sum(1 for r in rows if r.get("outcome") == "same" and r.get("verdict") == "accepted"),
            "seconds": round(time.time() - t0)}
    (a.out / "summary.json").write_text(json.dumps(summ, indent=1))
    print(json.dumps(summ), flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
