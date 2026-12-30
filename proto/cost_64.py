#!/usr/bin/env python3
"""Section 6.4: what the tuning of the four engines cost.

    .venv/bin/python -B proto/cost_64.py [--write]

Default: a dry run that prints the values and the block. --write replaces (or appends) the block "section 6.4 tuning cost"
of paper/vldb/gen/numbers.tex.

Reads only the log.json of the tuning runs behind the sessions of Section 6.4 (Haiku, three rounds, four schedules a round):
  PostgreSQL   u1merged_<W>_pgm, with TPC-DS Q64 from ir2_haiku_tpcds10_pgm_q64_cf3 and Q14b, Q90 from ..._qfix_cf3
  DuckDB       ir2_haiku_<W>_duck_gate_cf1
  DataFusion   ir2_haiku_<W>_df_cf1
  LingoDB      ir2_haiku_<W>_lingo_blind_cf1
Per query the log holds `cost_usd` (the cost the model's command line reports for the calls of this query), `llm_calls`,
`seconds` (wall time of the whole run of the query: model calls, verification, executions) and per round `llm_seconds`.

Macros:
  NPortCostUsd          total reported cost of the model calls, all four engines, in dollars (two decimals)
  NPortCostCents        the same per tuned query, in cents (one decimal)
  NPortCostQueries      tuning runs counted (one per engine-query combination with a log)
  NPortTuneHours        total wall time of the tuning runs, hours
  NPortTuneMin          the same per query, minutes (one decimal)
  NPortTuneLlmPct       share of that wall time spent waiting for the model, percent
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "proto"))
from paper_paths import NUMS  # noqa: E402

D = ROOT / "proto" / "runs" / "device"
W = ["tpch10", "jcch10", "job", "jobc", "secedgar", "tpcds10"]
ENG = {"PostgreSQL": lambda w: [f"u1merged_{w}_pgm"] + ([f"ir2_haiku_{w}_pgm_q64_cf3", f"ir2_haiku_{w}_pgm_qfix_cf3"] if w == "tpcds10" else []),
       "DuckDB": lambda w: [f"ir2_haiku_{w}_duck_gate_cf1"],
       "DataFusion": lambda w: [f"ir2_haiku_{w}_df_cf1"],
       "LingoDB": lambda w: [f"ir2_haiku_{w}_lingo_blind_cf1"]}
BEGIN, END = "% >>> section 6.4 tuning cost (proto/cost_64.py)", "% <<< section 6.4 tuning cost"


def main() -> int:
    write = sys.argv[1:] == ["--write"]
    assert write or not sys.argv[1:]
    usd = seconds = llm = 0.0
    n = miss = 0
    for e, dirs in ENG.items():
        eu = es = 0.0
        en = 0
        for w in W:
            logs: dict[str, Path] = {}
            for d in dirs(w):                     # a later directory replaces the same query of an earlier one
                for f in (D / d).glob("q*/log.json"):
                    logs[f.parent.name] = f
            if not logs:
                raise SystemExit(f"no tuning logs for {e} {w}: {dirs(w)}")
            for f in logs.values():
                j = json.loads(f.read_text())
                if j.get("model") != "haiku" or j.get("cost_usd") is None:
                    raise SystemExit(f"{f}: not a Haiku run with a recorded cost")
                eu += j["cost_usd"]
                es += j.get("seconds") or 0.0          # absent where the run ended before the first round (a query not tuned)
                miss += "seconds" not in j
                llm += sum(r.get("llm_seconds") or 0.0 for r in j["rounds"])
                en += 1
        print(f"{e:10s} runs {en:4d}  ${eu:6.2f}  {es / 3600:5.1f} h")
        usd, seconds, n = usd + eu, seconds + es, n + en
    print(f"runs without a recorded wall time: {miss} of {n}")
    m = {"NPortCostUsd": f"{usd:.2f}", "NPortCostCents": f"{100 * usd / n:.1f}", "NPortCostQueries": f"{n:,}".replace(",", "{,}"),
         "NPortTuneHours": f"{seconds / 3600:.0f}", "NPortTuneMin": f"{seconds / n / 60:.1f}", "NPortTuneLlmPct": f"{100 * llm / seconds:.0f}"}
    block = "\n".join([BEGIN] + [f"\\newcommand{{\\{k}}}{{{v}\\xspace}}" for k, v in m.items()] + [END])
    print(block)
    if write:
        t = NUMS.read_text()
        if BEGIN in t:
            a, b = t.index(BEGIN), t.index(END) + len(END)
            t = t[:a] + block + t[b:]
        else:
            t = t.rstrip("\n") + "\n" + block + "\n"
        NUMS.write_text(t)
        print("written", NUMS)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
