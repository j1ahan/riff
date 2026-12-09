#!/usr/bin/env python3
"""Would a rule have found the restriction orders the loop found?

The order in which a scan evaluates the restrictions pushed into it is a decision of the IR, and the largest gains of
the loop on TPC-H come from it (Q12, Q19). LingoDB applies no rule to that order: its pushdown pass appends a
restriction to the scan when it reaches it, and the resulting order differs between two runs of the optimizer;
filters that stay above the scan it does order. The textbook rule for a conjunction
of independent predicates is rank ordering: evaluate in ascending (selectivity - 1) / cost. This script gives the rule
its best case and writes the plans it leads to, so that they can be timed beside the loop's:

  selectivity   exact, counted in the DuckDB reference database (`select count(*) from T where <restriction>`), not
                estimated
  cost          per row and per kind of comparison, as a probe measured them in this engine on one core:
                1.3 ns for an integer or a date, 2.4 ns for a decimal (128 bits), 6 ns
                for a string comparison; an IN list costs one comparison per value; `not null` as an integer

Per query of a loop's run (--run-dir, its q*/optimizer_dbq.mlir and q*/best.mlir) it writes
  <out>/rank/q<Q>/best.mlir         the optimizer's plan with every scan's restrictions in rank order
  <out>/looporder/q<Q>/best.mlir    the optimizer's plan with the restriction orders of the plan the loop accepted and
                                    nothing else of it (the same decision, chosen by the model with measurements)
(no file where the plan would be the optimizer's plan) and <out>/rank.json. Both are checked by the verifier. Time
them with retime_set.py: --arm rank=<out>/rank --arm looporder=<out>/looporder --arm loop=<run-dir>.

    python proto/rank_order.py --workload tpch10 --run-dir proto/runs/device/wide_haiku_tpch10_pod --out proto/runs/device/rank_tpch10_e9
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ldb  # noqa: E402
import patch as pt  # noqa: E402
import struct_verify as sv  # noqa: E402

COST = {"int": 1.3, "decimal": 2.4, "string": 6.0}   # ns per row and comparison (see the docstring)


def to_sql(item: str) -> str:
    """A printed restriction as a DuckDB predicate."""
    s = re.sub(r"\bnot null$", "is not null", item.strip())
    return s.replace("==", "=")


def kind_of(sql_type: str) -> str:
    t = sql_type.upper()
    return "string" if ("CHAR" in t or "TEXT" in t or "STRING" in t) else "decimal" if "DECIMAL" in t else "int"


def cost_of(item: str, types: dict[str, str]) -> float:
    col = re.match(r"[\w$]+", item.strip()).group(0)
    k = COST["int"] if item.strip().endswith("not null") else COST[kind_of(types.get(col, "INTEGER"))]
    m = re.search(r"\bin \((.*)\)$", item.strip())
    return k * (len(re.findall(r"'[^']*'|[-\d.]+", m.group(1))) if m else 1)


def positions(order: list[str], items: list[str]) -> list[int]:
    """1-based positions in `items` of the entries of `order`, a reordering of it (a restriction that occurs twice,
    as `note not null` does on JOB scans, takes its occurrences in turn)."""
    used, out = set(), []
    for x in order:
        k = next(i for i, c in enumerate(items) if c == x and i not in used)
        used.add(k)
        out.append(k + 1)
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", required=True, choices=list(ldb.WORKLOADS))
    ap.add_argument("--run-dir", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--queries", nargs="*")
    a = ap.parse_args()
    ldb.set_workload(a.workload)
    import duckdb
    con = duckdb.connect(str(ldb.REF_DB), read_only=True)
    types, totals, sels = {}, {}, {}

    def selectivity(table: str, item: str) -> float:
        if table not in totals:
            totals[table] = con.execute(f'select count(*) from "{table}"').fetchone()[0]
            types[table] = {r[0]: r[1] for r in con.execute(f'describe "{table}"').fetchall()}
        if (table, item) not in sels:
            n = con.execute(f'select count(*) from "{table}" where {to_sql(item)}').fetchone()[0]
            sels[(table, item)] = n / max(1, totals[table])
        return sels[(table, item)]

    recs, tot = [], {"queries": 0, "scans with two or more restrictions": 0, "rank order differs from the optimizer's": 0,
                     "queries with a rank plan": 0, "queries with a loop-order plan": 0, "loop order equals rank order (scans the loop reordered)": 0,
                     "scans the loop reordered": 0, "restrictions that could not be counted": 0}
    qs = a.queries or sorted(p.name[1:] for p in a.run_dir.glob("q*") if (p / "optimizer_dbq.mlir").exists())
    for q in qs:
        start = sv.dedupe_columns((a.run_dir / f"q{q}" / "optimizer_dbq.mlir").read_text())[0]
        best_f = a.run_dir / f"q{q}" / "best.mlir"
        best = best_f.read_text() if best_f.exists() else start
        tot["queries"] += 1
        best_orders = {}   # restrictions as a set -> the order the loop's plan has (a set that occurs twice is left alone)
        dup = set()
        for o in sv.parse(best):
            sp = sv.pushdown_span(o.text) if o.kind == "scan" else None
            if sp and len(sp[2]) >= 2:
                key = (re.search(r'table_identifier = "([^"]+)"', o.text).group(1), tuple(sorted(sp[2])))
                dup.add(key) if key in best_orders else best_orders.setdefault(key, list(sp[2]))
        rank_patch, loop_patch, scans = [], [], []
        for o in sv.parse(start):
            sp = sv.pushdown_span(o.text) if o.kind == "scan" else None
            if not sp or len(sp[2]) < 2:
                continue
            items = list(sp[2])
            table = re.search(r'table_identifier = "([^"]+)"', o.text).group(1)
            tot["scans with two or more restrictions"] += 1
            try:
                info = [(it, selectivity(table, it.strip().strip('"')), cost_of(it.strip().strip('"'), types[table])) for it in items]
            except Exception as e:   # a restriction DuckDB does not read: the scan keeps its order
                tot["restrictions that could not be counted"] += 1
                scans.append({"scan": o.results[0], "table": table, "error": f"{type(e).__name__}: {str(e)[:120]}"})
                continue
            order = sorted(range(len(items)), key=lambda i: ((info[i][1] - 1) / info[i][2], i))   # ascending rank; ties keep their place
            ranked = [items[i] for i in order]
            rec = {"scan": o.results[0], "table": table, "restrictions": [{"text": it.strip().strip('"'), "selectivity": round(s, 6), "cost": c} for it, s, c in info],
                   "optimizer": [i + 1 for i in range(len(items))], "rank": [i + 1 for i in order]}
            if ranked != items:
                tot["rank order differs from the optimizer's"] += 1
                rank_patch.append(f"pushdown {o.results[0]} [{', '.join(str(i + 1) for i in order)}]")
            key = (table, tuple(sorted(items)))
            lo = best_orders.get(key) if key not in dup else None
            if lo and lo != items:
                tot["scans the loop reordered"] += 1
                tot["loop order equals rank order (scans the loop reordered)"] += lo == ranked
                rec["loop"] = positions(lo, items)
                loop_patch.append(f"pushdown {o.results[0]} [{', '.join(map(str, rec['loop']))}]")
            scans.append(rec)
        for name, lines in (("rank", rank_patch), ("looporder", loop_patch)):
            if not lines:
                continue
            ir, _ = pt.apply(start, "\n".join(lines))
            import judge
            problems = judge.problems(start, ir)   # the verifier (Lean)
            assert not problems, (q, name, problems[:2])   # an order of restrictions is a decision: the verifier must accept it
            d = a.out / name / f"q{q}"
            d.mkdir(parents=True, exist_ok=True)
            (d / "best.mlir").write_text(ir)
            tot["queries with a rank plan" if name == "rank" else "queries with a loop-order plan"] += 1
        recs.append({"q": q, "scans": scans, "rank_patch": rank_patch, "loop_patch": loop_patch})
        print(f"q{q}: {len(scans)} scans with two or more restrictions; rank changes {len(rank_patch)}, the loop changed {len(loop_patch)}", flush=True)
    a.out.mkdir(parents=True, exist_ok=True)
    (a.out / "rank.json").write_text(json.dumps({"workload": a.workload, "cost_ns": COST, "total": tot, "queries": recs}, indent=1))
    print(json.dumps(tot, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main())
