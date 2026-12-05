#!/usr/bin/env python3
"""The execution worker for DataFusion: the requests of proto/duck/worker.py (which are those of
proto/device/exec_worker.py), answered by proto/df/df_engine.py. The tuning loop (proto/ir2/loop.py --engine
datafusion) and the timing tool (proto/retime_set.py) talk to it through the same file RPC.

  baseline    lifts DataFusion's plan of the query and times it as a plan of the interface (its own arrangement,
              given back); "native_ms" is its own execution with nothing imposed.
  A plan text that is df_engine.NATIVE stands for DataFusion's own plan. Every execution is compared with the rows
  of the reference engine (DuckDB over the database the Parquet files were written from).

Nothing is counted on the data: the loop runs with --blind on this engine (estimates and times).

    python proto/df/df_worker.py --workload job --rpc DIR --threads 12 [--memory-gb 40]
"""
from __future__ import annotations

import argparse
import importlib.util
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
for p in (HERE.parent, HERE.parent / "duck", HERE):
    sys.path.insert(0, str(p))

import df_engine as E  # noqa: E402
import ldb  # noqa: E402

_spec = importlib.util.spec_from_file_location("duck_worker", HERE.parent / "duck" / "worker.py")
duck_worker = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(duck_worker)   # proto/duck/worker.py: the requests and the serving loop


class Worker(duck_worker.Worker):
    name, native, refused = "datafusion", E.NATIVE, E.Refused
    sets: tuple[str, ...] = ()

    def make_engine(self, threads, memory_limit):
        eng = E.Df(threads=threads, memory_gb=float(memory_limit) if memory_limit else None, sets=self.sets)
        self.label = f"datafusion {eng.version}"
        return eng


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workload", default="job")
    ap.add_argument("--rpc", type=Path, required=True)
    ap.add_argument("--threads", type=int, default=12)
    ap.add_argument("--memory-gb", default=None)
    ap.add_argument("--set", action="append", default=[], help="a DataFusion setting key=value, besides those of DBPlanBench's session")
    args = ap.parse_args()
    ldb.set_workload(args.workload)
    Worker.sets = tuple(args.set)
    Worker(args.rpc, args.threads, args.memory_gb).serve()


if __name__ == "__main__":
    main()
