#!/usr/bin/env python3
"""DataFusion as an engine under the schedule layer.

DataFusion is a library, and nothing in it is changed. The program dbq/datafusion (dbq-df, Rust, links DataFusion
47.0.0: the release DBPlanBench patches, with that harness's session settings) reads DataFusion's plan of a query
into the description of proto/duck/engine.py and executes a query under an arrangement; this module is the rest of
the engine side, and lifting a description into the plan text, checking it and lowering a plan are that module's
code, inherited.

  lift      the optimized logical plan -> a `dbq.scan` per base table with the filters DataFusion puts on it, a
            `dbq.join inner` per join of a block (a maximal tree of inner joins on column equalities, read through
            projections that only select columns), and a fence for every connected piece of other operators.
            The arrangement of a block is read from the physical plan after DataFusion's `join_selection`: the left
            input of a hash join is its build side.
  lower     a plan in that form -> one tree per block over the numbers of its leaves, and the worker threads
            (`target_partitions`).
  run       dbq-df rebuilds the joins of every block in the tree asked for, lets DataFusion prune columns and plan
            physically with every rule of its optimizer but the choice of sides and modes for the rebuilt joins,
            and executes; planning is not timed. The rows are compared with the reference engine's.

What a schedule decides on this engine: the join tree of every block, the build side of every join in it, the worker
threads. What it does not: the mode of a hash join (one hash table collected from the build side, or one per
partition: DataFusion's threshold on the build side's estimated size decides it, as in its own plans), the order of
a scan's filters, the key list of a join (every key equality of the query is applied at the join where its two
columns meet, as DataFusion does; a join the query connects only through a third table gets the derived key).

    python proto/df/df_engine.py lift 1a | view 1a | describe 1a
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
for p in (HERE.parent, HERE.parent / "ir2", HERE.parent / "duck", HERE):
    sys.path.insert(0, str(p))

import ldb  # noqa: E402
import reference  # noqa: E402
from engine import Duck, Refused  # noqa: E402  (proto/duck/engine.py: the description's reader)
from plan import Plan, T  # noqa: E402

VERSION = "47.0.0"
BIN = Path(os.environ.get("DBQ_DF_BIN", ROOT / ".local" / "build-df" / "release" / "dbq-df"))
NATIVE = "// datafusion-native\n"     # in place of a plan text: DataFusion's own plan, nothing imposed
SUCCINCT = "// datafusion-succinct\n"   # followed by a physical plan in DBPlanBench's format, executed as it is (6.6)
# in place of a plan text: DataFusion's own planner under some of its configuration options (a baseline that steers
# the optimizer, proto/steersets.py), e.g. "// datafusion-hints datafusion.optimizer.prefer_hash_join=false"
HINTS = "// datafusion-hints "


def hints_of(text: str | None) -> dict | None:
    """The configuration options a hint text sets, or None if the text is not one (items `key=value`, `;`-separated)."""
    s = (text or "").lstrip()
    if not s.startswith(HINTS.strip()):
        return None
    body = s[len(HINTS.strip()):].splitlines()[0].strip()
    out = {}
    for item in (x.strip() for x in body.split(";") if x.strip()):
        k, eq, v = item.partition("=")
        if not eq or not re.fullmatch(r"datafusion\.[a-z_.]+", k.strip()):
            raise Refused(f"a hint text sets options of DataFusion as key=value; got `{item[:80]}`")
        out[k.strip()] = v.strip()
    return out


def hint_text(settings: dict) -> str:
    return HINTS + ";".join(f"{k}={v}" for k, v in sorted(settings.items())) + "\n"
# the Parquet files of a workload, one per table, written from its DuckDB reference database (proto/df/setup.py)
DATA = {"jobc": "job"}


def data_dir(workload: str) -> Path:
    return Path(os.environ.get("DBQ_DF_DATA", ROOT / "data")) / f"{DATA.get(workload, workload)}-parquet"


class Df(Duck):
    def __init__(self, data: Path | None = None, threads: int = 12, sets: tuple[str, ...] = (), memory_gb: float | None = None):
        self.threads = threads
        self.data = Path(data or data_dir(ldb.WORKLOAD))
        cmd = [str(BIN), "--data", str(self.data), "--threads", str(threads)]
        if memory_gb:
            cmd += ["--memory-gb", str(memory_gb)]
        for s in sets:
            cmd += ["--set", s]
        self._cmd = cmd
        self.restarts = 0
        self._start()
        self._tables = self.ask(op="tables")["tables"]
        self._desc: dict[str, dict] = {}
        self._names: dict[str, list[dict[str, int]]] = {}
        self._tmp = tempfile.mkdtemp(prefix="dbq_df_")

    @staticmethod
    def sql_of(q: str) -> str:
        """The text DuckDB is given, with a space between a comparison and a minus sign: DataFusion's parser (the
        PostgreSQL dialect, as DBPlanBench sets it) reads `<=-1` as one operator `<=-`."""
        text = Duck.sql_of(q)
        parts = re.split(r"('(?:[^']|'')*')", text)
        return "".join(p if i % 2 else re.sub(r"(<=|>=|<>|!=|=|<|>)-", r"\1 -", p) for i, p in enumerate(parts))

    def ask(self, **r) -> dict:
        self.proc.stdin.write(json.dumps(r) + "\n")
        self.proc.stdin.flush()
        line = self.proc.stdout.readline()
        if not line:
            raise RuntimeError(f"dbq-df ended (exit {self.proc.poll()})")
        return json.loads(line)

    def _start(self) -> None:
        self.proc = subprocess.Popen(self._cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
        hello = json.loads(self.proc.stdout.readline() or "{}")
        if not hello.get("ready"):
            raise RuntimeError(f"dbq-df did not start: {hello}")
        self.version = hello["datafusion"]
        if self.version != VERSION:
            raise RuntimeError(f"this engine side is written against DataFusion {VERSION}; dbq-df links {self.version}")

    def restart(self) -> None:
        """A new dbq-df. The time limit of a run only stops waiting for the query; its tasks may go on computing in the
        process (a JOB-Complex arrangement was seen to go on at ten cores for 1 h 45 min after its limit) and
        would slow every later measurement. So the process of a run that ran out of time or memory is killed."""
        self._kill()
        self.restarts += 1
        self._start()

    def _kill(self) -> None:
        if self.proc.poll() is None:
            self.proc.kill()
            self.proc.wait()

    def close(self) -> None:
        if self.proc.poll() is None:
            self.proc.stdin.close()
            try:
                self.proc.wait(timeout=30)
            except subprocess.TimeoutExpired:      # still computing a run that ran out of time
                self._kill()

    def description(self, q: str) -> dict:
        """The description of DataFusion's own plan of query `q` (cached)."""
        if q not in self._desc:
            d = self.ask(op="describe", sql=self.sql_of(q), threads=self.threads)
            if not d.get("ok"):
                raise Refused(d.get("error", "no description"))
            if not d.get("same_as_own_pipeline"):
                raise Refused("the rules run one by one do not give the plan of DataFusion's own pipeline")
            self._desc[q] = self.prepare(d)
        return self._desc[q]

    def prepare(self, d: dict) -> dict:
        """A description as dbq-df writes it, made into the one the lift reads (also for an arrangement read from a plan
        another tool wrote, proto/dbpb/verdict.py)."""
        for arr in d["arrangements"]:      # the mode DataFusion chose is not written into the plan text
            def bare(t: dict) -> None:
                if "leaf" not in t:
                    t.pop("info", None)
                    bare(t["left"])
                    bare(t["right"])
            bare(arr["tree"])
        for blk in d["blocks"]:
            blk["owner"] = {}
        self._owners(d["plan"], d)
        for b in range(len(d["blocks"])):
            self._one_column_per_leaf(d, b)
        return d

    # -- lower
    def trees(self, q: str, ir: str) -> tuple[list, int]:
        """(one tree per block for dbq-df: a leaf number or {l: probe side, r: build side}, the worker threads)."""
        text, workers = self.lower(q, ir)      # refuses what this engine does not take

        def parse(s: str):
            toks = s.replace("(", " ( ").replace(")", " ) ").split()
            pos = [0]

            def go():
                tok = toks[pos[0]]
                pos[0] += 1
                if tok != "(":
                    return int(tok)
                a = go()
                b = go()
                pos[0] += 1
                return {"l": a, "r": b}
            return go()
        return [parse(t) for t in text.split(";") if t], workers

    # -- run
    def reference_rows(self, q: str) -> list[tuple]:
        """The rows of the reference engine (DuckDB over the database the Parquet files were written from)."""
        return reference.duck_rows(ldb.query_path(q).read_text())[1]

    def signature(self, q: str, settings) -> str:
        """DataFusion's physical plan of query q under the configuration options `settings` (a dict), as text: two hint
        texts with one signature give one plan. Planning only."""
        r = self.ask(op="explain", sql=self.sql_of(q), threads=self.threads, settings=dict(settings))
        if not r.get("ok"):
            raise Refused(str(r.get("error"))[:300])
        return r["physical"]

    def run(self, q: str, ir: str | None, reps: int = 1, check_rows: list[tuple] | None = None, timeout: float | None = None) -> dict:
        """Execute query `q` under the plan `ir`, or under DataFusion's own plan if `ir` is None or the text NATIVE; a text
        SUCCINCT + a plan in DBPlanBench's format is executed as that plan (DBPlanBench's plans in a timing session)."""
        import pyarrow as pa
        sql = self.sql_of(q)
        if ir is not None and ir.lstrip().startswith(NATIVE.strip()):
            ir = None
        try:
            settings = hints_of(ir)
        except Refused as e:
            return {"ok": False, "error": f"not a plan this engine runs: {e}"[:600]}
        out = os.path.join(self._tmp, "rows.arrow")
        if settings is not None:                   # DataFusion's own planner under those options
            ir, threads = None, self.threads
            r = self.ask(op="run", sql=sql, threads=threads, trees=None, reps=reps, timeout=timeout, out=out, settings=settings)
        elif ir is not None and ir.lstrip().startswith(SUCCINCT.strip()):
            plan, threads = ir.lstrip()[len(SUCCINCT.strip()):].strip(), self.threads
            r = self.ask(op="run_plan", plan=plan, threads=threads, reps=reps, timeout=timeout, out=out)
            ir = None                              # no arrangement of dbq's to report
        else:
            try:
                trees, threads = (None, self.threads) if ir is None else self.trees(q, ir)
            except Refused as e:
                return {"ok": False, "error": f"not a plan this engine runs: {e}"[:600]}
            r = self.ask(op="run", sql=sql, threads=threads, trees=trees, reps=reps, timeout=timeout, out=out)
        if not r.get("ok"):
            err = str(r.get("error"))
            if err.startswith("timeout") or "Resources exhausted" in err:
                self.restart()                     # and the own plan once, untimed: the new process as warm as the old one
                if not self.ask(op="run", sql=sql, threads=self.threads, reps=1, timeout=600.0).get("ok"):
                    self.restart()
            return {"ok": False, "error": err[:600], "arrangement": None if ir is None else self.lower(q, ir)[0]}
        with pa.ipc.open_file(out) as f:
            table = f.read_all()
        cols = [c.to_pylist() for c in table.columns]
        rows = list(zip(*cols)) if cols else []
        res = {"ok": True, "times": r["times"], "rows": rows, "arrangement": None if ir is None else self.lower(q, ir)[0], "threads": threads,
               "plan_ms": r.get("plan_ms"), "physical": r.get("physical")}
        if check_rows is not None:
            # rows that are equal on every ORDER BY key may come in any order: compared as sets, as on LingoDB
            ok, msg = reference.compare([list(x) for x in rows], check_rows, reference.has_order_by(sql), printed=False,
                                        order_keys=reference.order_keys(sql, [str(n) for n in table.column_names]))
            res.update(ok=ok, msg=msg)
        return res


def main(argv: list[str]) -> int:
    if len(argv) < 2 or argv[0] not in ("lift", "view", "describe", "physical"):
        print(__doc__)
        return 2
    ldb.set_workload(os.environ.get("DBIR_WORKLOAD", "job"))
    eng = Df(threads=int(os.environ.get("DBQ_DF_THREADS", "4")), memory_gb=float(os.environ.get("DBQ_DF_MEMORY_GB", "8")))
    for q in argv[1:]:
        if argv[0] == "describe":
            print(json.dumps(eng.description(q), indent=1))
        elif argv[0] == "physical":
            print(eng.description(q)["physical"])
        elif argv[0] == "lift":
            print(eng.lift(q))
        else:
            from view import view
            print(view(Plan(eng.lift(q))))
    eng.close()
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
