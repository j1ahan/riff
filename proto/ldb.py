"""Thin wrapper around the LingoDB CLI tools (run-sql / run-mlir).

Everything goes through subprocess so the prototype does not depend on the
Python bridge build.  Results are parsed from LingoDB's fixed-width table
printer; timings from its TimingPrinter.
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import tempfile
from dataclasses import dataclass, field
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LDB_BUILD = Path(os.environ["DBIR_LDB_BUILD"]) if os.environ.get("DBIR_LDB_BUILD") else ROOT / "lingo-db" / "build" / "lingodb-release"   # DBIR_LDB_BUILD: another build directory (development builds)
RUN_SQL = LDB_BUILD / "run-sql"
RUN_MLIR = LDB_BUILD / "run-mlir"
DBQ_RUN = LDB_BUILD / "dbq-run"      # executes dbq or relalg IR with the relalg optimizer disabled
DBQ_OPT = LDB_BUILD / "dbq-opt"      # mlir-db-opt + --relalg-to-dbq / --dbq-to-relalg
SQL_TOOL = LDB_BUILD / "sql"
# Workloads: selected by DBIR_WORKLOAD (default tpch) or set_workload(); all scripts read these globals.
_SQL_ROOT = ROOT / "lingo-db" / "resources" / "sql"
WORKLOADS = {
    "tpch": {"db": ROOT / "data" / "tpch-sf1-ldb", "sql": _SQL_ROOT / "tpch",
             "ref": ROOT / "data" / "tpch_sf1_ref.duckdb", "label": "TPC-H SF1"},
    "job": {"db": ROOT / "data" / "job-ldb", "sql": _SQL_ROOT / "job",
            "ref": ROOT / "data" / "job_ref.duckdb", "label": "JOB (IMDB)"},
    # JOB-Complex (Wehrstein et al., AIDB 2025): 30 queries on the same IMDB database as JOB, with joins on string and
    # non-key columns (proto/sql/job_complex/SOURCE.md)
    "jobc": {"db": ROOT / "data" / "job-ldb", "sql": ROOT / "proto" / "sql" / "job_complex",
             "ref": ROOT / "data" / "job_ref.duckdb", "label": "JOB-Complex (IMDB)"},
    "tpch25": {"db": ROOT / "data" / "tpch-sf25-ldb", "sql": _SQL_ROOT / "tpch",
               "ref": ROOT / "data" / "tpch_sf25_ref.duckdb", "label": "TPC-H SF25"},
    "tpch10": {"db": ROOT / "data" / "tpch-sf10-ldb", "sql": _SQL_ROOT / "tpch",
               "ref": ROOT / "data" / "tpch_sf10_ref.duckdb", "label": "TPC-H SF10"},
    # 4 bindings per TPC-H template (proto/tpch_bindings.py: <t>a = the default, <t>b.. = qgen seeds), SF10 database
    "tpch10b": {"db": ROOT / "data" / "tpch-sf10-ldb", "sql": ROOT / "proto" / "sql" / "tpch_bindings",
                "ref": ROOT / "data" / "tpch_sf10_ref.duckdb", "label": "TPC-H SF10, 4 bindings per template"},
    "secedgar": {"db": ROOT / "data" / "secedgar-ldb", "sql": ROOT / "proto" / "sql" / "secedgar",
                 "ref": ROOT / "data" / "secedgar_ref.duckdb", "label": "SEC-EDGAR SF3 (2022q1-2024q4)"},
    # TPC-DS (proto/tpcds_setup.py): data from DuckDB's dsdgen, LingoDB's schema and query texts; the queries are the
    # ones on which LingoDB and DuckDB agree (proto/sql/tpcds, 91 of LingoDB's 103 files at SF1)
    "tpcds": {"db": ROOT / "data" / "tpcds-sf1-ldb", "sql": ROOT / "proto" / "sql" / "tpcds",
              "ref": ROOT / "data" / "tpcds_sf1_ref.duckdb", "label": "TPC-DS SF1"},
    # the queries of TPC-DS at SF10, one list for every engine: proto/sql/tpcds_sf10 holds the queries
    # LingoDB answers like DuckDB at SF1 and SF10 and has a usable plan for (proto/tpcds_cover.py); before that
    # directory exists, the queries that agree at SF1
    "tpcds10": {"db": ROOT / "data" / "tpcds-sf10-ldb",
                "sql": ROOT / "proto" / "sql" / ("tpcds_sf10" if (ROOT / "proto" / "sql" / "tpcds_sf10").is_dir() else "tpcds"),
                "ref": ROOT / "data" / "tpcds_sf10_ref.duckdb", "label": "TPC-DS SF10"},
    # JCC-H (proto/jcch_setup.py): TPC-H's schema and templates on skewed, correlated data (`dbgen -k`), with the
    # skewed parameter bindings (`qgen -k`) in LingoDB's dialect
    "jcch": {"db": ROOT / "data" / "jcch-sf1-ldb", "sql": ROOT / "proto" / "sql" / "jcch_sf1",
             "ref": ROOT / "data" / "jcch_sf1_ref.duckdb", "label": "JCC-H SF1"},
    "jcch10": {"db": ROOT / "data" / "jcch-sf10-ldb", "sql": ROOT / "proto" / "sql" / "jcch_sf10",
               "ref": ROOT / "data" / "jcch_sf10_ref.duckdb", "label": "JCC-H SF10"},
    # Scale factor 3 of the three generated workloads, for a smaller machine (30 GB of memory: at SF10 the
    # database and the hash tables of a query do not fit beside each other). Same schema, templates and scripts.
    "tpch3": {"db": ROOT / "data" / "tpch-sf3-ldb", "sql": _SQL_ROOT / "tpch",
              "ref": ROOT / "data" / "tpch_sf3_ref.duckdb", "label": "TPC-H SF3"},
    "jcch3": {"db": ROOT / "data" / "jcch-sf3-ldb", "sql": ROOT / "proto" / "sql" / "jcch_sf3",
              "ref": ROOT / "data" / "jcch_sf3_ref.duckdb", "label": "JCC-H SF3"},
    "tpcds3": {"db": ROOT / "data" / "tpcds-sf3-ldb", "sql": ROOT / "proto" / "sql" / "tpcds",
               "ref": ROOT / "data" / "tpcds_sf3_ref.duckdb", "label": "TPC-DS SF3"},
    # the SF3 data with the query texts of the SF10 list (85 queries), for searches on scaled-down data
    # whose plans are then moved to tpcds10 (proto/dbpb/run.py --audit-workload)
    # the SF3 data of JCC-H with the query texts of the SF10 list (whose skewed bindings differ from SF3's), for tuning on
    # scaled-down data whose plans are then used at SF10 (the same query on a smaller database)
    "jcch3q": {"db": ROOT / "data" / "jcch-sf3-ldb", "sql": ROOT / "proto" / "sql" / "jcch_sf10",
               "ref": ROOT / "data" / "jcch_sf3_ref.duckdb", "label": "JCC-H SF3, the SF10 query texts"},
    "tpcds3q": {"db": ROOT / "data" / "tpcds-sf3-ldb", "sql": ROOT / "proto" / "sql" / "tpcds_sf10",
                "ref": ROOT / "data" / "tpcds_sf3_ref.duckdb", "label": "TPC-DS SF3, the SF10 query list"},
    # CEB-IMDb 3k (proto/ceb_setup.py): a fixed sample of 4 queries per template on JOB's IMDB database, a new
    # workload for the exploration of docs/experiment_plan.md section 8 (PostgreSQL, against and on top of Bao's hint sets)
    "ceb": {"db": ROOT / "data" / "job-ldb", "sql": ROOT / "proto" / "sql" / "ceb",
            "ref": ROOT / "data" / "job_ref.duckdb", "label": "CEB-IMDb (IMDB)"},
    # four small tables with NULL, repeated and partner-less join keys (scripts/nullkeys_setup.py): the data the
    # benchmarks lack, for the soundness checks of proto/fuzz_decisions.py and proto/mutants.py
    "nullkeys": {"db": ROOT / "data" / "nullkeys-ldb", "sql": ROOT / "proto" / "sql" / "nullkeys",
                 "ref": ROOT / "data" / "nullkeys_ref.duckdb", "label": "nullkeys (NULL / repeated join keys)"},
    # the same four tables under queries with a division whose divisor is zero on rows that another operator of the
    # query removes (r.g = 0 in a twentieth of r): the start plan returns, an arrangement that evaluates the division
    # on more rows dies of SIGFPE. For the audit of assumption A3 (proto/gate_audit.py; the gate pins such operators).
    "zerodiv": {"db": ROOT / "data" / "nullkeys-ldb", "sql": ROOT / "proto" / "sql" / "zerodiv",
                "ref": ROOT / "data" / "nullkeys_ref.duckdb", "label": "zerodiv (divisions guarded by another operator)"},
}
WORKLOAD = os.environ.get("DBIR_WORKLOAD", "tpch")
DB_DIR = WORKLOADS[WORKLOAD]["db"]
QUERY_SQL = WORKLOADS[WORKLOAD]["sql"]
REF_DB = WORKLOADS[WORKLOAD]["ref"]
TPCH_SQL = _SQL_ROOT / "tpch"


def set_workload(name: str) -> None:
    """Switch every path to another workload (also exported to child processes via DBIR_WORKLOAD)."""
    global WORKLOAD, DB_DIR, QUERY_SQL, REF_DB
    w = WORKLOADS[name]
    WORKLOAD, DB_DIR, QUERY_SQL, REF_DB = name, w["db"], w["sql"], w["ref"]
    os.environ["DBIR_WORKLOAD"] = name


def qkey(q) -> tuple:
    """Natural sort key for query ids: TPC-H '1'..'22', JOB '1a'..'33c'."""
    m = re.match(r"(\d+)([a-z]*)$", str(q))
    return (int(m.group(1)), m.group(2)) if m else (10**9, str(q))


def all_queries() -> list[str]:
    return sorted((p.stem for p in QUERY_SQL.glob("*.sql") if re.match(r"\d+[a-z]*$", p.stem)), key=qkey)

SNAPSHOT_STAGES = ["canonical", "qopt", "subop", "subop-opt", "hl-imperative", "ll-imperative"]


@dataclass
class RunResult:
    ok: bool
    rows: list[list[str]] = field(default_factory=list)
    columns: list[str] = field(default_factory=list)
    timing: dict[str, float] = field(default_factory=dict)
    stdout: str = ""
    stderr: str = ""
    returncode: int = 0
    # dbq-run --track: {"ops": [{"id", "op", "line", "col", "result"}], "counts": {"id": n}} (phase C)
    track: dict | None = None
    # dbq-run --annotate: the input dbq module re-printed with rows_actual on every tracked op
    annotated: str | None = None
    # Server runs: the JSON reply of dbq-run --serve (device_ms, handoff_ms, device statistics, timing)
    stats: dict | None = None

    @property
    def exec_ms(self) -> float | None:
        return self.timing.get("executionTime")

    @property
    def total_ms(self) -> float | None:
        return self.timing.get("total")


# Default worker count for every LingoDB run. "OFF" = LingoDB's single-threaded path. JOB needs >= 2:
# LingoDB fab813e drops hash-join matches with OFF or 1 worker on 31/113 JOB queries.
DEFAULT_PARALLELISM = os.environ.get("DBIR_PARALLELISM", "OFF")


def _base_env(parallelism: str | int | None = None, extra: dict | None = None) -> dict:
    env = dict(os.environ)
    env.pop("CMAKE_TOOLCHAIN_FILE", None)
    env["LINGODB_PARALLELISM"] = str(DEFAULT_PARALLELISM if parallelism is None else parallelism)
    env["LINGODB_EXECUTION_MODE"] = env.get("LINGODB_EXECUTION_MODE", "SPEED")
    if extra:
        env.update({k: str(v) for k, v in extra.items()})
    return env


def _parse_output(stdout: str) -> tuple[list[str], list[list[str]], dict[str, float]]:
    lines = stdout.splitlines()
    columns: list[str] = []
    rows: list[list[str]] = []
    timing: dict[str, float] = {}
    i = 0
    while i < len(lines):
        line = lines[i]
        if line.startswith("|") and not columns:
            columns = [c.strip() for c in line.strip().strip("|").split("|")]
            i += 2  # skip separator
            while i < len(lines) and lines[i].startswith("|"):
                rows.append([c.strip() for c in lines[i].strip().strip("|").split("|")])
                i += 1
            continue
        if line.strip().startswith("name") and "executionTime" in line:
            names = line.split()
            vals = lines[i + 1].split() if i + 1 < len(lines) else []
            # first token of vals is the query name; align from the right
            vals = vals[1:]
            names = names[1:]
            if len(vals) < len(names):
                # missing columns are printed as blanks; align from the right
                names = names[-len(vals):] if vals else []
            for n, v in zip(names, vals):
                try:
                    timing[n] = float(v)
                except ValueError:
                    pass
            i += 2
            continue
        i += 1
    return columns, rows, timing


def _run(cmd: list[str], env: dict, cwd: Path | None = None, timeout: int = 600) -> RunResult:
    p = subprocess.run(cmd, env=env, cwd=cwd, capture_output=True, text=True, timeout=timeout)
    columns, rows, timing = _parse_output(p.stdout)
    ok = p.returncode == 0 and "error" not in p.stderr.lower()[:2000] and bool(timing)
    return RunResult(ok=ok, rows=rows, columns=columns, timing=timing,
                     stdout=p.stdout, stderr=p.stderr, returncode=p.returncode)


def run_sql_file(sql_path: Path, snapshot_dir: Path | None = None, parallelism=None,
                 extra_env: dict | None = None) -> RunResult:
    extra = dict(extra_env or {})
    if snapshot_dir is not None:
        snapshot_dir.mkdir(parents=True, exist_ok=True)
        extra.update({
            "LINGODB_SNAPSHOT_PASSES": "true",
            "LINGODB_SNAPSHOT_LEVEL": "important",
            "LINGODB_SNAPSHOT_DIR": str(snapshot_dir),
        })
    return _run([str(RUN_SQL), str(sql_path), str(DB_DIR)], _base_env(parallelism, extra))


def run_sql(sql: str, **kw) -> RunResult:
    with tempfile.NamedTemporaryFile("w", suffix=".sql", delete=False) as f:
        f.write(sql)
        path = Path(f.name)
    try:
        return run_sql_file(path, **kw)
    finally:
        path.unlink(missing_ok=True)


def run_mlir_file(mlir_path: Path, skip_optimizer: bool = True, snapshot_dir: Path | None = None,
                  parallelism=None, extra_env: dict | None = None, track: bool = False,
                  annotate: bool = False, extra_args: list[str] | None = None) -> RunResult:
    """track=True (dbq-run only): count the tuples flowing out of every dbq op; the counts land in
    RunResult.track (see dbq-run --track). annotate=True additionally returns the dbq text with
    `rows_actual` on every op in RunResult.annotated. Counting adds a per-tuple increment, so do not
    use the timing of a tracked run."""
    extra = dict(extra_env or {})
    if snapshot_dir is not None:
        snapshot_dir.mkdir(parents=True, exist_ok=True)
        extra.update({
            "LINGODB_SNAPSHOT_PASSES": "true",
            "LINGODB_SNAPSHOT_LEVEL": "important",
            "LINGODB_SNAPSHOT_DIR": str(snapshot_dir),
        })
    # skip_optimizer=True -> dbq-run (no relalg optimizer; dbq modules are lowered first)
    # skip_optimizer=False -> stock run-mlir (relalg input only, full optimizer)
    tool = DBQ_RUN if skip_optimizer else RUN_MLIR
    if not track:
        return _run([str(tool), str(mlir_path), str(DB_DIR)] + list(extra_args or []), _base_env(parallelism, extra))
    assert skip_optimizer, "tuple tracking needs dbq-run"
    with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False) as f:
        track_path = Path(f.name)
    ann_path = track_path.with_suffix(".mlir")
    try:
        cmd = [str(tool), str(mlir_path), str(DB_DIR), "--track", str(track_path)] + list(extra_args or [])
        if annotate:
            cmd += ["--annotate", str(ann_path)]
        res = _run(cmd, _base_env(parallelism, extra))
        if res.ok and track_path.exists() and track_path.stat().st_size > 0:
            res.track = json.loads(track_path.read_text())
        if res.ok and annotate and ann_path.exists():
            res.annotated = ann_path.read_text()
        return res
    finally:
        track_path.unlink(missing_ok=True)
        ann_path.unlink(missing_ok=True)


def run_mlir(mlir: str, **kw) -> RunResult:
    with tempfile.NamedTemporaryFile("w", suffix=".mlir", delete=False) as f:
        f.write(mlir)
        path = Path(f.name)
    try:
        return run_mlir_file(path, **kw)
    finally:
        path.unlink(missing_ok=True)


def snapshot(stage: str, snapshot_dir: Path) -> str:
    return (snapshot_dir / f"important-snapshot-{stage}.mlir").read_text()


_LOC_RE = re.compile(r"\s*loc\((?:[^()]|\([^()]*\))*\)")


def strip_locations(mlir: str) -> str:
    """Remove loc(...) debug annotations that the snapshot pass adds."""
    out = []
    for line in mlir.splitlines():
        if line.startswith("#loc") or line.startswith("#di"):
            continue
        out.append(_LOC_RE.sub("", line))
    return "\n".join(out) + "\n"


def query_path(q) -> Path:
    return QUERY_SQL / f"{q}.sql"


def tpch_query_path(q) -> Path:  # old name, kept for callers
    return query_path(q)


class Server:
    """A resident `dbq-run --serve` process: the LingoDB session, the catalog and the native device engine
    (columns on the GPU, compiled kernels) stay warm between plans. One server per (workload, worker count).

        with ldb.Server(parallelism=8) as srv:
            res = srv.run(ir_text)                 # RunResult; res.stats = the server's JSON reply
            res.exec_ms                            # LingoDB's executionTime of the (remainder) plan
            res.stats["device_ms"], res.stats["handoff_ms"]

    `total_ms(res)` = device + hand-off + LingoDB execution, the number the device experiments report.
    """

    def __init__(self, parallelism=None, db_dir: Path | None = None, devcache: Path | None = None, vram_budget_mb: float | None = None,
                 extra_env: dict | None = None, log: Path | None = None, cpus: str | None = None):
        self.db_dir = Path(db_dir or DB_DIR)
        self.parallelism = DEFAULT_PARALLELISM if parallelism is None else parallelism
        self.devcache = Path(devcache) if devcache else self.db_dir.parent / "devcache" / self.db_dir.name
        self.vram_budget_mb = vram_budget_mb
        self.extra_env = dict(extra_env or {})
        self.log_path = log or (ROOT / ".local" / "logs" / f"serve_{self.db_dir.name}_{os.getpid()}.log")
        self.cpus = cpus
        self.proc = None
        self._buf = b""
        self._seq = 0
        self.restarts = 0

    # ---- process ----
    def start(self):
        self.log_path.parent.mkdir(parents=True, exist_ok=True)
        env = _base_env(self.parallelism, self.extra_env)
        env.setdefault("DBQ_KERNEL_CACHE", str(ROOT / ".local" / "cache" / "kernels"))
        cmd = [str(DBQ_RUN), "--serve", str(self.db_dir), "--devcache", str(self.devcache)]
        if self.vram_budget_mb:
            cmd += ["--vram-budget-mb", str(self.vram_budget_mb)]
        if self.cpus:
            cmd = ["taskset", "-c", self.cpus] + cmd
        self._log = open(self.log_path, "ab")
        self.proc = subprocess.Popen(cmd, env=env, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=self._log, bufsize=0)
        self._buf = b""
        text, reply = self._read_reply(120, marker=b"@@DBQ-READY ")
        if reply is None:
            raise RuntimeError(f"dbq-run --serve did not start: {text[-500:]} (log {self.log_path})")
        self.info = reply
        return self

    def close(self):
        if self.proc and self.proc.poll() is None:
            try:
                self.proc.stdin.write(b'{"op": "quit"}\n')
                self.proc.stdin.flush()
                self.proc.wait(timeout=20)
            except Exception:  # noqa: BLE001
                self.proc.kill()
        self.proc = None

    def __enter__(self):
        return self.start()

    def __exit__(self, *a):
        self.close()

    def _read_reply(self, timeout: float, marker: bytes = b"@@DBQ-END "):
        """-> (text before the marker line, parsed JSON of the marker line) or (text, None) on EOF / timeout."""
        import select
        import time as _time
        fd = self.proc.stdout.fileno()
        deadline = _time.time() + timeout
        while True:
            i = self._buf.find(marker)
            if i >= 0:
                j = self._buf.find(b"\n", i)
                if j >= 0:
                    text, line = self._buf[:i], self._buf[i + len(marker): j]
                    self._buf = self._buf[j + 1:]
                    return text.decode("utf-8", "replace"), json.loads(line)
            left = deadline - _time.time()
            if left <= 0:
                return self._buf.decode("utf-8", "replace"), None
            r, _, _ = select.select([fd], [], [], min(left, 5.0))
            if not r:
                if self.proc.poll() is not None:
                    return self._buf.decode("utf-8", "replace"), None
                continue
            chunk = os.read(fd, 1 << 16)
            if not chunk:
                return self._buf.decode("utf-8", "replace"), None
            self._buf += chunk

    # ---- requests ----
    def request(self, req: dict, timeout: float = 3600):
        if self.proc is None or self.proc.poll() is not None:
            if self.proc is not None:
                self.restarts += 1
            self.start()
        self._seq += 1
        req = {"id": self._seq, **req}
        try:
            self.proc.stdin.write((json.dumps(req) + "\n").encode())
            self.proc.stdin.flush()
        except BrokenPipeError:
            return "", None
        text, reply = self._read_reply(timeout)
        if reply is None:   # crashed or hung: the next request starts a fresh server
            if self.proc.poll() is None:
                self.proc.kill()
            self.proc.wait()
        return text, reply

    def run_file(self, path: Path, track: bool = False, annotate: bool = False, device_opts: dict | None = None,
                 result_arrow: Path | None = None, timeout: float = 3600, print_result: bool = True) -> RunResult:
        req = {"plan": str(path), "print": print_result}
        tmp = []
        if track:
            tp = Path(tempfile.mkstemp(suffix=".json")[1]); tmp.append(tp); req["track"] = str(tp)
            if annotate:
                ap = tp.with_suffix(".mlir"); tmp.append(ap); req["annotate"] = str(ap)
        if device_opts:
            req["device_opts"] = device_opts
        if result_arrow:
            req["result_arrow"] = str(result_arrow)
        try:
            text, reply = self.request(req, timeout)
            columns, rows, timing = _parse_output(text)
            if reply is None:
                tail = ""
                try:
                    tail = self.log_path.read_text(errors="replace")[-1500:]
                except OSError:
                    pass
                res = RunResult(ok=False, rows=rows, columns=columns, timing=timing, stdout=text, stderr="dbq-run --serve died or timed out\n" + tail, returncode=-1)
                res.stats = {"ok": False, "error": "server died or timed out"}
                return res
            if not timing and reply.get("timing"):   # a run that printed nothing (print = false)
                timing = dict(reply["timing"])
            res = RunResult(ok=bool(reply.get("ok")) and bool(timing), rows=rows, columns=columns, timing=timing, stdout=text,
                            stderr=reply.get("error", ""), returncode=0 if reply.get("ok") else 1)
            res.stats = reply
            if res.ok and track and tmp[0].exists() and tmp[0].stat().st_size > 0:
                res.track = json.loads(tmp[0].read_text())
            if res.ok and annotate and tmp[1].exists():
                res.annotated = tmp[1].read_text()
            return res
        finally:
            for t in tmp:
                t.unlink(missing_ok=True)

    def run(self, mlir: str, **kw) -> RunResult:
        with tempfile.NamedTemporaryFile("w", suffix=".mlir", delete=False) as f:
            f.write(mlir)
            path = Path(f.name)
        try:
            return self.run_file(path, **kw)
        finally:
            path.unlink(missing_ok=True)


_TABLE_INDEXES: dict[tuple[str, str], dict[str, list[str]]] = {}


def table_indexes(tables) -> dict[str, dict[str, list[str]]]:
    """The catalog's indexes of the named tables of the current workload's database: {table: {index: [key columns]}}
    (`dbq-run --indexes`). What the lift declares on dbq.table when it has the catalog; struct_verify.declare_indexes
    writes it onto plans that were lifted without."""
    db = str(DB_DIR)
    missing = sorted({t for t in tables if (db, t) not in _TABLE_INDEXES})
    if missing:
        p = subprocess.run([str(DBQ_RUN), "--indexes", db, *missing], capture_output=True, text=True, env=_base_env(parallelism=2), timeout=300)
        line = next((l for l in p.stdout.splitlines() if l.startswith("{")), None)
        if p.returncode != 0 or line is None:
            raise RuntimeError(f"dbq-run --indexes failed: {p.stderr[-400:]}")
        for t, idx in json.loads(line).items():
            _TABLE_INDEXES[(db, t)] = idx
    return {t: _TABLE_INDEXES.get((db, t), {}) for t in tables}


def total_ms(res: RunResult) -> float | None:
    """CPU-side inputs + device execution + hand-off + LingoDB execution of a server run (CPU-only plans: LingoDB execution)."""
    if res.exec_ms is None:
        return None
    st = getattr(res, "stats", None) or {}
    return res.exec_ms + float(st.get("device_ms") or 0.0) + float(st.get("handoff_ms") or 0.0) + float(st.get("input_ms") or 0.0)
