#!/usr/bin/env python3
"""The distinct DBPlanBench plans that pass result comparison, differ from the reference plan, are rejected by the proven
check, and have no counterexample: one entry each (the 585 of Section 6.2, macro NPbRejNoCex of proto/dbpb_macros.py).

It runs proto/dbpb/dbpb_stats2.py's counting over all runs with two additions: it records, for every distinct plan, the verdicts
of the layers that judged it (LAYER), and the plans for which the counterexample search found a database (HCEX). The statistics
file of dbpb_stats2.py is not rewritten.

    .venv/bin/python proto/dbpb/rejected_nocex.py [--out proto/runs/dbpb_rejected/rejected585_1221.json]
"""
from __future__ import annotations

import argparse
import collections
import contextlib
import io
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
STATS = ROOT / "proto" / "dbpb" / "dbpb_stats2.py"


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--out", type=Path, default=ROOT / "proto" / "runs" / "dbpb_rejected" / "rejected585_1221.json")
    a = ap.parse_args()
    src = STATS.read_text()
    hooks = [('gplans[a].add((wl, name, hn))',
              '; LAYER.setdefault((wl, name, hn), []).append((r["verdict"], r.get("why"), r.get("outside"), run, step.parent.name, qi, si))'),
             ('c["pass, counterexample, verdict " + r["verdict"]] += 1', '; HCEX.add((wl, name, hn))')]
    for at, add in hooks:
        if src.count(at) != 1:
            raise SystemExit(f"{STATS.name} changed: {at!r} found {src.count(at)} times")
        src = src.replace(at, at + add)
    src = src.replace('open("proto/runs/dfcounter_dbpb/stats_1219.json", "w")', 'io.StringIO()')
    ns = {"LAYER": {}, "HCEX": set(), "io": io, "__name__": "dbpb_stats2"}
    with contextlib.redirect_stdout(io.StringIO()):
        exec(compile(src, str(STATS), "exec"), ns)  # noqa: S102  (the repository's own statistics script, with the two hooks)
    gp, layers, hcex = ns["gplans"], ns["LAYER"], ns["HCEX"]
    rej = [k for k in gp["rej"] - gp["acc"] if k not in hcex and any(v[0] == "rejected: check" for v in layers[k])]
    print("rejected by the check, no counterexample:", len(rej))
    kinds: collections.Counter = collections.Counter()
    out = []
    for k in rej:
        v = next(v for v in layers[k] if v[0] == "rejected: check")
        why = re.sub(r"[0-9]+", "N", str(v[1]))[:60]
        outside = re.sub(r"[0-9]+", "N", str(v[2]))[:70]
        kinds[(why, outside.split(":")[0] + ":" + outside.split(":")[1][:40] if ":" in outside else outside)] += 1
        out.append({"workload": k[0], "query": k[1], "run": v[3], "step": v[4], "q": v[5], "sample": v[6], "why": v[1],
                    "outside": str(v[2])[:400]})
    for k, n in kinds.most_common(25):
        print(n, k)
    a.out.parent.mkdir(parents=True, exist_ok=True)
    a.out.write_text(json.dumps(out, indent=0))
    print("written", a.out)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
