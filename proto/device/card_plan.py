"""A plan of LingoDB's optimizer for a query, made with given cardinalities (the route through the optimizer).

`dbq-run --sql Q DB --oracle-level 3 --oracle FILE --plan-out OUT` runs LingoDB's query-optimization pipeline with the
join-order pass of dbq/lib/Transforms/OracleJoinOrder.cpp: the rows of a relation (after its filters) and the rows of a
set of relations are taken from FILE where FILE has them, and from the optimizer's own estimates where it does not. The
enumerator, the cost model and every other pass are LingoDB's. The plan is written, lifted to dbq, when the optimizer
is done; dbq-run would then execute it, which is not wanted here (the loop executes and times a plan through the
worker, under its limits), so the process is ended as soon as the plan file is complete.

    plan(q, {"ct,mc": 28657, "mc": 28889}, parallelism) -> {"ok": True, "ir": ..., "stats": "oracle-stats: ..."}
"""
from __future__ import annotations

import json
import subprocess
import sys
import tempfile
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import ldb  # noqa: E402
import struct_verify  # noqa: E402

DBQ_RUN = ldb.DBQ_OPT.parent / "dbq-run"


def key(names) -> str:
    """The key of a set of relations in the file: its SQL aliases, sorted, joined by commas."""
    return ",".join(sorted(names))


def plan(q: str, cards: dict[str, float], parallelism=None, timeout: float = 120.0) -> dict:
    with tempfile.TemporaryDirectory(prefix="card_plan_") as tmp:
        t = Path(tmp)
        (t / "cards.json").write_text(json.dumps({"query": q, "card": {key(k.split(",")): float(v) for k, v in cards.items()}}))
        out = t / "plan.mlir"
        with open(t / "err", "w") as err:
            p = subprocess.Popen([str(DBQ_RUN), "--sql", str(ldb.query_path(q)), str(ldb.DB_DIR), "--oracle-level", "3", "--oracle", str(t / "cards.json"),
                                  "--plan-out", str(out)], stdout=subprocess.DEVNULL, stderr=err, env=ldb._base_env(parallelism))
            t0, size, calm = time.time(), -1, 0
            try:
                while p.poll() is None and time.time() - t0 < timeout:
                    s = out.stat().st_size if out.exists() else -1
                    # the file is written in one piece when the optimizer is done and closed at once: complete when it
                    # ends with the module's closing brace and has not grown between two looks
                    calm = calm + 1 if s > 0 and s == size else 0
                    size = s
                    if calm >= 2 and out.read_text().rstrip().endswith("}"):
                        break
                    time.sleep(0.02)
            finally:
                if p.poll() is None:
                    p.kill()
                p.wait()
        stderr = (t / "err").read_text()
        stats = next((ln for ln in stderr.splitlines() if ln.startswith("oracle-stats")), "")
        if not out.exists() or not out.read_text().rstrip().endswith("}"):
            return {"ok": False, "error": ("no plan within %d s" % timeout if time.time() - t0 >= timeout else f"dbq-run made no plan (rc {p.returncode})") + ": " + stderr[-500:]}
        ir, _ = struct_verify.dedupe_columns(out.read_text())   # the repair the lift applies to the optimizer's plan (dbir_loop.lift_to_dbq)
        return {"ok": True, "ir": ir, "stats": stats, "seconds": round(time.time() - t0, 2)}


def main(argv) -> int:
    """python proto/device/card_plan.py WORKLOAD Q ['{"a,b": 10}'] : print the plan (a test by hand)."""
    ldb.set_workload(argv[0])
    r = plan(argv[1], json.loads(argv[2]) if len(argv) > 2 else {}, ldb.DEFAULT_PARALLELISM)
    print(r.get("ir") or r, file=sys.stdout if r.get("ok") else sys.stderr)
    print({k: v for k, v in r.items() if k != "ir"}, file=sys.stderr)
    return 0 if r.get("ok") else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
