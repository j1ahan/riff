#!/usr/bin/env python3
"""DuckDB's own physical plan beside the plan it builds when its own arrangement is imposed (planning only).

An arrangement is imposed in one of two ways (dbq/duckdb/dbq_duck.cpp). The default one disables DuckDB's join
ordering; the joins and scans of the tree then carry no estimate of its estimator, and the passes that read estimates
decide differently (the one that compresses the payload of a join, the one that pushes a partial aggregation below a
join). The other one (`dbq_estimates`) leaves the join ordering on and keeps it from re-ordering with a projection
above every inner join. This script counts, per workload and for both ways (`est_...`: the second), on how many lifted
queries with a block the two physical plans have the same operators, the same but for projections, the same join
operators, and on how many every join of the imposed tree has an estimate.

    python proto/duck/identity_plans.py OUT.json job jobc secedgar
"""
from __future__ import annotations

import json
import re
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import engine  # noqa: E402
import ldb  # noqa: E402


def operators(text: str) -> tuple[Counter, int]:
    names = Counter(re.findall(r"╭─ ([A-Za-z ]+?) ─", text))
    conditions = sum(len(x.split(",")) for x in re.findall(r"Conditions: ([^│]*)", text))
    return names, conditions


def main(argv: list[str]) -> int:
    out: dict = {"duckdb": engine.VERSION}
    for w in argv[1:]:
        ldb.set_workload(w)
        eng = engine.Duck(threads=12)
        c = eng.con
        c.execute("SET explain_output = 'physical_only'")
        n = Counter()

        def estimated(t: dict) -> bool:
            return t["rows"] is not None and ("leaf" in t or (estimated(t["left"]) and estimated(t["right"])))
        for q in ldb.all_queries():
            try:
                ir = eng.lift(q)
            except engine.Refused:
                continue
            sql = eng.sql_of(q)
            tree, _ = eng.lower(q, ir)
            n.update(lifted=1, with_block=bool(tree))
            if not tree:
                continue
            own = c.execute("EXPLAIN " + sql).fetchall()[0][1]
            a, ca = operators(own)
            joins = lambda x: {k: v for k, v in x.items() if "Join" in k or "Product" in k}  # noqa: E731
            rest = lambda x: {k: v for k, v in x.items() if k != "Projection"}  # noqa: E731
            for est, pre in ((False, ""), (True, "est_")):
                try:
                    c.execute(f"SET disabled_optimizers = '{engine.KEEP_EST if est else engine.KEEP}'")
                    c.execute(f"SET dbq_estimates = {'true' if est else 'false'}")
                    c.execute(f"SET dbq_tree = '{tree}'")
                    imposed = c.execute("EXPLAIN " + sql).fetchall()[0][1]
                finally:
                    c.execute("SET dbq_tree = ''")
                    c.execute("SET dbq_estimates = false")
                    c.execute("SET disabled_optimizers = ''")
                b, cb = operators(imposed)
                d = eng.describe(sql, tree, estimates=est)
                n.update({pre + "same_operators": a == b, pre + "more_projections": b["Projection"] > a["Projection"],
                          pre + "same_join_operators": joins(a) == joins(b), pre + "same_join_conditions": ca == cb,
                          pre + "same_but_projections": rest(a) == rest(b),
                          pre + "every_join_estimated": bool(d.get("ok")) and all(estimated(x["tree"]) for x in d["arrangements"])})
        out[w] = dict(n)
        print(w, dict(n), flush=True)
        c.close()
    Path(argv[0]).write_text(json.dumps(out, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
