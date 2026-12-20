#!/usr/bin/env python3
"""A physical plan that DBPlanBench proposes, judged by dbq's verifier before it is executed.

DBPlanBench (Erol et al., github.com/BauplanLabs/DBPLANBENCH) has a model edit DataFusion's physical plan with JSON
patches and keeps an edit when the edited plan returns the result of the original one on the data at hand. Here the
edited plan is judged instead, without executing it, against DataFusion's own plan of the query (the reference):

  1. it is read back as DBPlanBench reads it (dbq-df `judge_plan`, a port of its reader); a plan it cannot read is
     `unreadable`, as DBPlanBench's own executor would refuse it;
  2. DataFusion's rule `SanityCheckPlan` holds: every operator receives the distribution and order of rows it
     requires (an engine rule, as LingoDB's are);
  3. outside the blocks of inner joins, every operator is the reference plan's, up to nodes that only distribute or
     batch rows and the mode of a hash join (`outside`: the first difference);
  4. inside every block, the join tree, the build sides and the keys of the joins, read with each key column traced
     to the input of the block it comes from, are written into the reference plan's description; that description
     and the reference's are lifted into DBQ's IR and the Lean check decides (`judge.problems`).

Verdicts: accepted | rejected: engine rule | rejected: outside the blocks | rejected: check | unreadable |
not judged (the reference plan itself cannot be read this way, e.g. a block join with a residual condition).

    from verdict import Verdicts
    v = Verdicts(data=Path("data/dbpb/tpch_sf3/data_tpch"), threads=4)
    r = v.judge(sql, plan)          # plan: DBPlanBench's dict (structure, full_table_info, ...)

As a process for DBPlanBench's driver (proto/dbpb/run.py --verifier), which runs in DBPlanBench's own environment:
one JSON object per line on stdin, one answer per line on stdout.
    .venv/bin/python proto/dbpb/verdict.py --data data/tpch10-parquet --threads 8
    {"op": "judge", "sql": S, "plan": P}        -> the verdict
    {"op": "queries", "workload": W}            -> {"queries": [[q, the text dbq gives DataFusion], ...]}
"""
from __future__ import annotations

import copy
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "proto"))
sys.path.insert(0, str(ROOT / "proto" / "df"))

import judge                     # noqa: E402  the verifier (Lean)
from df_engine import Df         # noqa: E402

def tree_text(t: dict) -> str:
    return str(t["leaf"]) if "leaf" in t else f"({tree_text(t['left'])} {tree_text(t['right'])})"


class Verdicts:
    def __init__(self, data: Path, threads: int):
        self.df = Df(data=data, threads=threads)
        self.threads = threads
        self._n = 0
        self._ref: dict[str, str] = {}

    def close(self) -> None:
        self.df.close()

    def own(self, sql: str) -> dict:
        """DataFusion's own plan of `sql` in DBPlanBench's format."""
        a = self.df.ask(op="succinct", sql=sql, threads=self.threads)
        if not a.get("ok"):
            raise RuntimeError(a.get("error"))
        return a["plan"]

    def _outside(self, a: dict) -> dict:
        """The candidate's operators outside the blocks are not the reference's (`outside`: the first difference). Both
        plans, rendered whole by dbq-df (every scan a leaf, every other operator a fence named by its text and its
        inputs), are lifted into the IR and the check decides; its reason is the verdict's. The rendering of the
        reference must pass the check against itself. Should the check accept the candidate's rendering, or should a
        rendering not lift, the verdict stays `rejected: outside the blocks` and says why (counted in the replays)."""
        ph = a.get("rendered")
        if not ph:
            return {"verdict": "rejected: outside the blocks", "why": a["outside"], "rendering": "none"}
        try:
            def used(node: dict, out: set) -> set:
                if "scan" in node:
                    out.add(node["scan"])
                for ch in node.get("children", []):
                    used(ch, out)
                return out
            irs = []
            for side in ("ref", "cand"):
                self._n += 1
                key = f"__whole_{side}_{self._n}"
                mine = used(ph[side], set())          # the scans of this plan (the leaves are numbered over both)
                leaves = [copy.deepcopy(lf) for lf in ph["leaves"] if lf["index"] in mine]
                d = {"leaves": leaves, "scans": {str(lf["index"]): None for lf in leaves},
                     "blocks": [], "arrangements": [], "plan": copy.deepcopy(ph[side])}
                self.df._desc[key] = self.df.prepare(d)
                try:
                    irs.append(self.df.lift(key, check=False))
                finally:
                    self.df._desc.pop(key, None)
            itself = judge.problems(irs[0], irs[0])
            if itself:
                return {"verdict": "rejected: outside the blocks", "why": a["outside"],
                        "rendering": "the reference's does not pass the check against itself: " + itself[0][:200]}
            problems = judge.problems(irs[0], irs[1])
        except Exception as e:  # noqa: BLE001
            return {"verdict": "rejected: outside the blocks", "why": a["outside"], "rendering": f"not lifted: {type(e).__name__}: {str(e)[:200]}"}
        if problems:
            return {"verdict": "rejected: check", "why": "outside the blocks: " + problems[0][:300], "outside": a["outside"], "rendering": "rejected"}
        return {"verdict": "rejected: outside the blocks", "why": a["outside"], "rendering": "the check accepts the candidate's rendering"}

    def judge(self, sql: str, plan: dict, want_ir: bool = False) -> dict:
        """The verdict on `plan`; with want_ir, an accepted plan also comes with its IR (`ir`: the reference's description with
        the candidate's arrangement of every block, lifted) and the reference's arrangement (`own_arrangement`), so that a
        tuner of dbq can start from it (proto/dbpb/start_from_run.py)."""
        a = self.df.ask(op="judge_plan", sql=sql, threads=self.threads, plan=json.dumps(plan))
        out = {k: a.get(k) for k in ("read", "roots", "sanity", "identical", "reference", "outside")}
        if not a.get("ok"):
            return dict(out, verdict="error", why=a.get("error"))
        if not a["read"]:
            return dict(out, verdict="unreadable", why=a.get("error"))
        if a["reference"]:
            return dict(out, verdict="not judged", why=a["reference"])
        if a["sanity"]:
            return dict(out, verdict="rejected: engine rule", why=a["sanity"])
        if a["outside"]:
            return dict(out, **self._outside(a))
        self._n += 1
        key_r, key_c = f"__ref_{self._n}", f"__cand_{self._n}"
        cand = copy.deepcopy(a["description"])
        for b, tree in enumerate(a["arrangements"]):
            cand["arrangements"][b]["tree"] = tree
            cand["arrangements"][b]["arrangement"] = tree_text(tree)
        cand["arrangement"] = ";".join(x["arrangement"] for x in cand["arrangements"])
        try:
            if sql not in self._ref:
                self.df._desc[key_r] = self.df.prepare(copy.deepcopy(a["description"]))
                self._ref[sql] = self.df.lift(key_r)
            self.df._desc[key_c] = self.df.prepare(cand)
            cand_ir = self.df.lift(key_c, check=False)
        except Exception as e:  # noqa: BLE001  a candidate the lift cannot write is not accepted
            return dict(out, verdict="rejected: check", why=f"the candidate cannot be written in the IR: {str(e)[:300]}")
        finally:
            self.df._desc.pop(key_c, None)
        problems = judge.problems(self._ref[sql], cand_ir)
        out["arrangement"] = cand["arrangement"]
        if problems:
            return dict(out, verdict="rejected: check", why=problems[0][:300])
        if want_ir:
            out.update(ir=cand_ir, own_arrangement=a["description"].get("arrangement"))
        return dict(out, verdict="accepted", why="")


def serve() -> int:
    import argparse
    ap = argparse.ArgumentParser()
    ap.add_argument("--data", type=Path, required=True)
    ap.add_argument("--threads", type=int, required=True)
    a = ap.parse_args()
    v = Verdicts(data=a.data, threads=a.threads)
    print(json.dumps({"ready": True}), flush=True)
    for line in sys.stdin:
        if not line.strip():
            continue
        try:
            r = json.loads(line)
            if r["op"] == "queries":
                import ldb
                ldb.set_workload(r["workload"])
                out = {"queries": [[str(q), Df.sql_of(str(q))] for q in ldb.all_queries()]}
            else:
                out = v.judge(r["sql"], r["plan"])
        except Exception as e:  # noqa: BLE001  the driver records it; a candidate that cannot be judged is not executed
            out = {"verdict": "error", "why": f"{type(e).__name__}: {str(e)[:500]}"}
        print(json.dumps(out), flush=True)
    v.close()
    return 0


if __name__ == "__main__":
    raise SystemExit(serve())
