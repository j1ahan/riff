"""The timing sessions of the main table, read once for proto/main_results.py and the figure and number scripts.

A session (proto/runs/device/<name>) has retime_set.json (per query and arm the median of five interleaved executions;
meta.arms.loop names the loop whose plans the arm `loop` times) and fallback.json (the acceptance test after tuning:
{"own": [queries whose own plan stays]}).

PostgreSQL's pass was run again for the queries whose text or decisions changed with the adapter's fixes
of 12-11 (outer, semi and anti joins decided outside blocks; result columns named), listed per workload in
proto/runs/pg/rerun_<W>_cf2.json ("again"): such a query takes its row and its fallback decision from the session
xp_<W>_pgm_cf2 (its loop ir2_haiku_<W>_pgm_cf2), every other query keeps xp_<W>_pgm_cf1. A query of "again" without a
row in cf2 (its own plan refused there) is untuned, as any query without a row.
"""
from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEV = ROOT / "proto" / "runs" / "device"
RERUN = {"xp_{w}_pgm_cf1": ("xp_{w}_pgm_cf2", "proto/runs/pg/rerun_{w}_cf2.json")}


def _one(name: str) -> dict | None:
    d = DEV / name
    if not (d / "retime_set.json").exists():
        return None
    rs = json.loads((d / "retime_set.json").read_text())
    fb = json.loads((d / "fallback.json").read_text()) if (d / "fallback.json").exists() else None
    loop = rs.get("meta", {}).get("arms", {}).get("loop")
    return {"name": name, "rows": rs["rows"], "meta": rs.get("meta", {}), "own": set(fb["own"]) if fb else set(),
            "fallback": fb is not None, "loop": ROOT / loop if loop else None}


def load(w: str, pattern: str) -> dict | None:
    """The session `pattern` (e.g. "xp_{w}_pgm_cf1") of workload w, with a rerun spliced in per query where one exists:
    {"rows": rows in retime_set.json's format, "own": queries whose own plan the fallback test kept, "fallback": bool,
     "wrong": wrong results over the sessions used, "loop_of": {query: the loop directory its row comes from},
     "sessions": names used, "loops": loop directories used}."""
    base = _one(pattern.format(w=w))
    if base is None:
        return None
    rows = {str(r["q"]): r for r in base["rows"]}
    loop_of = {q: base["loop"] for q in rows}
    own = set(base["own"])
    out = {"fallback": base["fallback"], "wrong": base["meta"].get("wrong_results", 0), "sessions": [base["name"]],
           "loops": [base["loop"]] if base["loop"] else []}
    if pattern in RERUN:
        sess2, listf = (x.format(w=w) for x in RERUN[pattern])
        again = [str(q) for q in json.loads((ROOT / listf).read_text())["again"]] if (ROOT / listf).exists() else []
        second = _one(sess2) if again else None
        if second is not None:
            rows2 = {str(r["q"]): r for r in second["rows"]}
            for q in again:
                rows.pop(q, None)
                loop_of.pop(q, None)
                own.discard(q)
                if q in rows2:
                    rows[q], loop_of[q] = rows2[q], second["loop"]
                    if q in second["own"]:
                        own.add(q)
            out["wrong"] += second["meta"].get("wrong_results", 0)
            out["sessions"].append(second["name"])
            if second["loop"]:
                out["loops"].append(second["loop"])
    # A unified session started from a list that lacked some queries is completed by a session of its own over them,
    # <name>b (PostgreSQL TPC-DS: Q2, Q14a, Q14b, Q33, Q58 are only in native_tpcds10_cf2): its rows are added
    # for the queries the first one has no row for.
    # <name>c (PostgreSQL TPC-DS: Q64, which the adapter refused until a later fix; its loop is
    # ir2_haiku_tpcds10_pgm_q64_cf3) is added the same way.
    for suffix in ("b", "c"):
        extra = _one(pattern.format(w=w) + suffix) if pattern.startswith("xu_") else None
        if extra is None:
            continue
        for r in extra["rows"]:
            q = str(r["q"])
            if q not in rows:
                rows[q], loop_of[q] = r, extra["loop"]
                if q in extra["own"]:
                    own.add(q)
        out["wrong"] += extra["meta"].get("wrong_results", 0)
        out["sessions"].append(extra["name"])
        if extra["loop"] and extra["loop"] not in out["loops"]:
            out["loops"].append(extra["loop"])
    # <name>d (PostgreSQL TPC-DS: Q14b and Q90, tuned again after the adapter learned to tell the scans of
    # two subqueries over the same tables apart; loop ir2_haiku_tpcds10_pgm_qfix_cf3): its rows replace the old ones.
    again = _one(pattern.format(w=w) + "d") if pattern.startswith("xu_") else None
    if again is not None:
        for r in again["rows"]:
            q = str(r["q"])
            rows[q], loop_of[q] = r, again["loop"]
            own.discard(q)
            if q in again["own"]:
                own.add(q)
        out["wrong"] += again["meta"].get("wrong_results", 0)
        out["sessions"].append(again["name"])
        if again["loop"] and again["loop"] not in out["loops"]:
            out["loops"].append(again["loop"])
    out.update({"rows": list(rows.values()), "own": own, "loop_of": loop_of})
    return out


def not_tuned(s: dict, q: str) -> bool:
    """The loop did not tune query q (LingoDB: its lifted plan does not lower back): it marks so in its log."""
    lp = s["loop_of"].get(str(q))
    lg = lp / f"q{q}" / "log.json" if lp else None
    return bool(lg and lg.exists() and "not_tuned" in json.loads(lg.read_text()))
