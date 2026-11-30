"""DuckDB pure execution time via its profiler, merged into proto/runs/duck_compare_<workload>.json.

DuckDB 2.0's json profile reports query.total_time plus the planner, optimizer and physical_planner phases;
execution = total_time - (planner + optimizer + physical_planner). Per query and thread count: medians of
--reps profiled runs (warm). Adds `duck_<t>_exec` and `duck_<t>_plan` columns and rewrites the markdown.

    DBIR_WORKLOAD=job python proto/duck_exec.py --workload job --threads 1 2 10 --reps 5
"""
from __future__ import annotations

import argparse
import json
import math
import statistics
import sys
import tempfile
from pathlib import Path

import duckdb

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ldb  # noqa: E402
import reference  # noqa: E402

RUNS = Path(__file__).resolve().parent / "runs"


def gm(xs):
    xs = [x for x in xs if x and x > 0]
    return math.exp(sum(math.log(x) for x in xs) / len(xs)) if xs else float("nan")


def profiled(con, sql, out, reps):
    con.execute(sql).fetchall()  # warm
    tot, plan = [], []
    for _ in range(reps):
        con.execute(sql).fetchall()
        j = json.loads(Path(out).read_text())
        t = j["query"]["total_time"] * 1e3
        p = (j["planner"]["total_time"] + j["optimizer"]["total_time"] + j["physical_planner"]["total_time"]) * 1e3
        tot.append(t)
        plan.append(p)
    return statistics.median(tot), statistics.median(plan)


def main(argv) -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", choices=list(ldb.WORKLOADS), default="job")
    ap.add_argument("--threads", nargs="*", type=int, default=[1, 2, 10])
    ap.add_argument("--reps", type=int, default=5)
    args = ap.parse_args(argv)
    ldb.set_workload(args.workload)
    wl = args.workload
    path = RUNS / f"duck_compare_{wl}.json"
    rows = json.loads(path.read_text())
    con = duckdb.connect(str(ldb.REF_DB), read_only=True)
    out = tempfile.NamedTemporaryFile(suffix=".json", delete=False).name
    con.execute("SET enable_profiling='json'")
    con.execute("SET profiling_mode='detailed'")
    con.execute(f"SET profiling_output='{out}'")
    for r in rows:
        sql = reference.for_duckdb(ldb.query_path(r["q"]).read_text())
        for t in args.threads:
            con.execute(f"SET threads TO {t}")
            total, plan = profiled(con, sql, out, args.reps)
            r[f"duck_{t}_exec"] = total - plan
            r[f"duck_{t}_plan"] = plan
            r[f"duck_{t}_prof_total"] = total
        print(f"{str(r['q']):>4}: " + " ".join(f"{t}t exec {r[f'duck_{t}_exec']:7.1f} (plan {r[f'duck_{t}_plan']:4.1f})" for t in args.threads), flush=True)
    path.write_text(json.dumps(rows, indent=1))
    # summary lines appended to the markdown
    md = RUNS / f"duck_compare_{wl}.md"
    lines = [f"\n## DuckDB pure execution (profiler: total_time - planner - optimizer - physical_planner; reps = {args.reps})\n"]
    for t in args.threads:
        lines.append(f"- DuckDB {t}t: sum exec {sum(r[f'duck_{t}_exec'] for r in rows):.0f} ms, sum planning {sum(r[f'duck_{t}_plan'] for r in rows):.0f} ms "
                     f"(wall sum {sum(r[f'duck_{t}'] for r in rows):.0f} ms)")
    pairs = [("duck_10_exec", "ldb_opt_10", "LingoDB opt 10w exec"), ("duck_10_exec", "ldb_llm_10", "LLM plan 10w exec"),
             ("duck_2_exec", "ldb_opt_2", "LingoDB opt 2w exec"), ("duck_2_exec", "ldb_llm_2", "LLM plan 2w exec"),
             ("duck_1_exec", "ldb_opt_OFF", "LingoDB opt 1 thread exec"), ("duck_1_exec", "ldb_llm_OFF", "LLM plan 1 thread exec"),
             ("duck_10_exec", "device_ms", "device (MLX)")]
    for a, b, name in pairs:
        pr = [(r[a], r[b]) for r in rows if a in r and b in r]
        if pr:
            lines.append(f"- DuckDB exec ({a.split('_')[1]}t) / {name}: geo-mean {gm([x / y for x, y in pr]):.2f}x; {name} faster on {sum(1 for x, y in pr if y < x)}/{len(pr)}")
    with md.open("a") as f:
        f.write("\n".join(lines) + "\n")
    print("appended:", md)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
