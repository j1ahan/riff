#!/usr/bin/env python3
"""The lifted plan texts of a workload beside those of an earlier audit, and the identity arrangement (planning only).

    python proto/duck/lift_compare.py WORKLOAD OLD_AUDIT_DIR [--threads N]

Per query: whether it lifts now, whether the text is the text OLD_AUDIT_DIR/q<name>/optimizer_dbq.mlir has (row
estimates and the thread count are compared too when the database and the thread count are the same; --loose leaves
them out), and whether DuckDB keeps its own arrangement when it is imposed. Nothing is executed.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import engine  # noqa: E402
import ldb  # noqa: E402


def loose(text: str) -> str:
    return re.sub(r"\bworkers = \d+", "workers = N", re.sub(r"\brows = [^,}]+", "rows = R", text))


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("workload")
    ap.add_argument("old", type=Path)
    ap.add_argument("--threads", type=int, default=12)
    ap.add_argument("--loose", action="store_true")
    ap.add_argument("--out", type=Path)
    a = ap.parse_args()
    ldb.set_workload(a.workload)
    eng = engine.Duck(threads=a.threads)
    n = {"queries": 0, "lifted": 0, "lifted_before": 0, "same_text": 0, "other_text": [], "new": [], "lost": [], "identity_kept": 0, "identity_lost": [],
         "outside_other": []}
    for q in ldb.all_queries():
        n["queries"] += 1
        old = a.old / f"q{q}" / "optimizer_dbq.mlir"
        before = old.read_text() if old.exists() else None
        n["lifted_before"] += before is not None
        try:
            ir = eng.lift(q)
        except engine.Refused as e:
            if before is not None:
                n["lost"].append(f"{q}: {e}"[:200])
            continue
        n["lifted"] += 1
        if before is None:
            n["new"].append(q)
        else:
            f = loose if a.loose else (lambda x: x)
            same = f(ir) == f(before)
            n["same_text"] += same
            if not same:
                n["other_text"].append(q)
        tree, _ = eng.lower(q, ir)
        d = eng.description(q)
        if tree:
            g = eng.describe(eng.sql_of(q), tree)
            if g.get("ok") and g.get("arrangement") == tree:
                n["identity_kept"] += 1
            else:
                n["identity_lost"].append(f"{q}: {g.get('error', g.get('arrangement'))}"[:200])
            if g.get("ok") and g.get("fixed") != d["fixed"]:
                n["outside_other"].append(q)
        else:
            n["identity_kept"] += 1   # no block: nothing is imposed
    print(json.dumps(n, indent=1))
    if a.out:
        a.out.write_text(json.dumps({"workload": a.workload, "duckdb": engine.VERSION, "threads": a.threads, "loose": a.loose, **n}, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main())
