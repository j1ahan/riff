#!/usr/bin/env python3
"""The distinct plans among a DBPlanBench run's proposals that pass its test (same result as DataFusion's own plan on
the benchmark database) and that the verifier rejects; with --outcome / --verdict, those of another test
outcome and verdict (e.g. --outcome "result differs"). Every proposal's plan is rebuilt as
proto/dbpb/distinct.py rebuilds it (upstream patches + its own, applied to the query's base plan); proposals that give
the same plan are counted once, under the first of them.

For each such plan: the workload's query name, the first proposal (step, query index, sample), how many proposals give
the plan, the layer that rejects it (DataFusion's plan validation as an engine-specific restriction, the comparison of
the operators outside the join blocks, or the verification function), the reason the verdict file records, and the
patch operations (the proposal's own and its parent's).

    .local/envs/dbpb/bin/python proto/dbpb/rejected_list.py --run proto/runs/dbpb/secedgar_vm \
        --verdicts proto/runs/dbpb/secedgar_vm.offline.jsonl --setup proto/runs/dbpb/secedgar_vm.setup.json \
        --out proto/runs/dbpb/secedgar_vm.rejected.json
"""
from __future__ import annotations

import argparse
import collections
import copy
import hashlib
import json
import re
from pathlib import Path

import jsonpatch


def layer(verdict: str) -> str:
    v = verdict.split(":", 1)[1].strip() if ":" in verdict else verdict
    return {"engine rule": "engine restriction", "outside the blocks": "outside the blocks", "check": "verification function"}.get(v, v)


def kind(why: str) -> str:
    """A short class of the reason: the operators named in it, without their arguments."""
    ops = re.findall(r"`(\w+?)(?:Exec)?[:`(]", why or "")
    head = (why or "").split(":", 1)[0].strip()
    return head + (" [" + ", ".join(sorted(set(ops))) + "]" if ops else "")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--run", type=Path, required=True)
    ap.add_argument("--verdicts", type=Path, required=True)
    ap.add_argument("--setup", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--outcome", default="valid", help="the test outcome to list (prefix): valid | result differs | execution fails")
    ap.add_argument("--verdict", default="rejected", help="the verdict to list (prefix)")
    a = ap.parse_args()
    rows = [json.loads(x) for x in a.verdicts.read_text().splitlines() if x.strip()]
    names = json.loads(a.setup.read_text()).get("query_names") or []
    plans = []
    for step in sorted((a.run / "sampling").glob("step_*/evaluated_sampled_plans.json")):
        for qi, q in enumerate(json.loads(step.read_text())):
            for si, sp in enumerate(q["sampled_plans"]):
                up, own = sp.get("upstream_patches") or [], sp.get("sampled_patches") or []
                try:
                    st = jsonpatch.JsonPatch(up + own).apply(copy.deepcopy(q["plan"]["structure"]))
                    h = hashlib.sha1(json.dumps(st, sort_keys=True).encode()).hexdigest()[:16]
                except Exception:  # noqa: BLE001
                    h = None
                plans.append((step.parent.name, qi, si, h, up, own))
    if len(plans) != len(rows):
        raise SystemExit(f"{len(plans)} proposals rebuilt, {len(rows)} verdicts: not the same run")
    first: dict[tuple[int, str], dict] = {}
    count: collections.Counter = collections.Counter()
    for (st, qi, si, h, up, own), r in zip(plans, rows):
        assert (st, str(qi)) == (r["step"], str(r["q"])), (st, qi, r["step"], r["q"])
        if h is None or not r["outcome"].startswith(a.outcome) or not r["verdict"].startswith(a.verdict):
            continue
        k = (qi, h)
        count[k] += 1
        if k not in first:
            first[k] = {"query": names[qi] if qi < len(names) else str(qi), "step": st, "q": qi, "sample": si, "plan": h,
                        "empty_patch": not own, "outcome": r["outcome"], "layer": layer(r["verdict"]), "why": r.get("why") or r.get("outside") or "",
                        "sanity": r.get("sanity"), "kind": kind(r.get("why") or r.get("outside") or ""),
                        "patches_own": own, "patches_upstream": up}
    out = []
    for k, e in first.items():
        e["proposals"] = count[k]
        out.append(e)
    out.sort(key=lambda e: (e["layer"], e["kind"], e["query"]))
    a.out.write_text(json.dumps(out, indent=1))
    by_layer = collections.Counter(e["layer"] for e in out)
    by_kind = collections.Counter((e["layer"], e["kind"]) for e in out)
    print(f"{a.run.name}: {sum(count.values())} proposals, {len(out)} distinct plans with outcome '{a.outcome}' and verdict '{a.verdict}'; "
          f"by layer {dict(by_layer)}")
    for (lay, kd), n in by_kind.most_common():
        print(f"  {n:4d}  {lay:22s} {kd[:150]}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
