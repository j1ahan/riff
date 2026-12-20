#!/usr/bin/env python3
"""The execution worker for PostgreSQL: the requests of proto/duck/worker.py (which are those of
proto/device/exec_worker.py), answered by proto/pg/pg_engine.py. The tuning loop (proto/ir2/loop.py --engine postgres)
and the timing tool (proto/retime_set.py) talk to it through the same file RPC.

  baseline    lifts PostgreSQL's plan of the query and times it as a plan of the interface (its own join order, given
              back as advice); "native_ms" is its own execution with no advice.
  A plan text that is pg_engine.NATIVE stands for PostgreSQL's own plan. Every execution is compared with the rows of
  the reference engine (DuckDB over the database this one was copied from).

Nothing is counted on the data: the loop runs with --blind on this engine (estimates and times).

    python proto/pg/pg_worker.py --workload job --rpc DIR [--serial]
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
for p in (HERE.parent, HERE.parent / "duck", HERE):
    sys.path.insert(0, str(p))
import importlib.util  # noqa: E402

import ldb  # noqa: E402
import pg_engine as E  # noqa: E402

_spec = importlib.util.spec_from_file_location("duck_worker", HERE.parent / "duck" / "worker.py")
duck_worker = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(duck_worker)   # proto/duck/worker.py: the requests and the serving loop


class Worker(duck_worker.Worker):
    name, native, refused = "postgres", E.NATIVE, E.Refused
    parallel = True

    def make_engine(self, threads, memory_limit):
        eng = E.Pg(parallel=self.parallel)
        self.label = f"postgresql {eng.version}" + ("" if self.parallel else ", no parallel workers")
        return eng

    def baseline(self, r: dict) -> dict:
        """PostgreSQL's own plan of the query: planned with no flag off, whatever the request before it was planned under
        (a plan text that begins with pg_engine.UNDER sets planner flags for the session)."""
        self.eng.use(())
        return super().baseline(r)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", default="job")
    ap.add_argument("--rpc", type=Path, required=True)
    ap.add_argument("--serial", action="store_true", help="no parallel workers (max_parallel_workers_per_gather = 0)")
    args = ap.parse_args()
    ldb.set_workload(args.workload)
    Worker.parallel = not args.serial
    Worker(args.rpc, 0, None).serve()


if __name__ == "__main__":
    main()
