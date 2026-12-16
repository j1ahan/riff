#!/usr/bin/env python3
"""PostgreSQL 19 for the schedule layer: a private cluster under .local/pg, loaded from the DuckDB reference database.

    python proto/pg/setup.py init  [--profile small|ws|pod]   initdb (locale C), settings appended to postgresql.conf
    python proto/pg/setup.py start | stop | status
    python proto/pg/setup.py load  --workload job       tables exported from the DuckDB reference database of the
                                                        workload and copied in, primary keys, the benchmark's
                                                        foreign-key indexes, ANALYZE, and a comparison of every
                                                        column with DuckDB (row count, non-null count, sum or
                                                        total length)

Everything is under <repo>/.local: the binaries in .local/envs/pg19 (conda-forge's postgresql 19.0, no sudo), the
cluster in .local/pg/data, its unix socket in .local/pg/run. The server listens on no TCP address. The database is the
DuckDB reference database copied value by value, so that a result of PostgreSQL can be compared with DuckDB's: the
tables are written by DuckDB with every field quoted and NULL as \\N, and read with the same convention. The locale is
C, as DuckDB compares strings by their bytes (MIN and MAX of a string, ORDER BY).

Settings (pg_settings): what a database server of this size would be given, the same for PostgreSQL's own plans and for
imposed ones. Memory: shared_buffers, work_mem, effective_cache_size by profile. Planner: geqo off and the collapse
limits at 20, so that the planner searches the join order of every JOB query exhaustively and takes plan advice
deterministically (the documentation of pg_plan_advice: under GEQO advice works only probabilistically). Parallel
query, JIT and everything else are PostgreSQL's defaults.
"""
from __future__ import annotations

import argparse
import os
import re
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
HERE = Path(__file__).resolve().parent
PGBIN = Path(os.environ.get("DBQ_PG_BIN", ROOT / ".local" / "envs" / "pg19" / "bin"))
PGROOT = Path(os.environ.get("DBQ_PG_ROOT", ROOT / ".local" / "pg"))
DATA, RUN, EXPORT = PGROOT / "data", PGROOT / "run", PGROOT / "export"
PORT = int(os.environ.get("DBQ_PG_PORT", "54329"))
USER = "dbq"
PROFILES = {
    "small": {"shared_buffers": "2GB", "work_mem": "256MB", "maintenance_work_mem": "1GB", "effective_cache_size": "8GB"},     # a laptop with 16 GB
    "ws": {"shared_buffers": "4GB", "work_mem": "512MB", "maintenance_work_mem": "2GB", "effective_cache_size": "16GB"},
    "pod": {"shared_buffers": "16GB", "work_mem": "2GB", "maintenance_work_mem": "4GB", "effective_cache_size": "48GB"},
}
COMMON = {
    "listen_addresses": "''", "port": str(PORT), "unix_socket_directories": f"'{RUN}'", "max_connections": "20",
    "geqo": "off", "join_collapse_limit": "20", "from_collapse_limit": "20",
    "shared_preload_libraries": "'pg_plan_advice'",
    # loading: no replication, fewer checkpoints (durability of a benchmark database is not at stake)
    "wal_level": "minimal", "max_wal_senders": "0", "max_wal_size": "16GB", "synchronous_commit": "off",
}
SCHEMA = {"job": HERE / "schema_job.sql", "secedgar": HERE / "schema_secedgar.sql"}
INDEXES = {"job": HERE / "fkindexes_job.sql", "secedgar": HERE / "indexes_secedgar.sql"}
# TPC-H, JCC-H (TPC-H's schema, other data) and TPC-DS at the scale factors of the workloads of proto/ldb.py: the
# schema is the reference database's (schema_tpch.sql, schema_tpcds.sql, generated from it), the indexes are the
# primary keys alone
for _w, _s in (("tpch", "tpch"), ("tpch10", "tpch"), ("jcch", "tpch"), ("jcch10", "tpch"), ("tpcds", "tpcds"), ("tpcds10", "tpcds"),
               ("tpch3", "tpch"), ("jcch3", "tpch"), ("tpcds3", "tpcds"),     # scale factor 3: for a smaller machine
               ("jcch3q", "tpch"), ("tpcds3q", "tpcds")):    # scale factor 3 with the query texts of scale factor 10
    SCHEMA[_w], INDEXES[_w] = HERE / f"schema_{_s}.sql", HERE / "indexes_none.sql"


def env() -> dict:
    e = dict(os.environ)
    e.update(PGHOST=str(RUN), PGPORT=str(PORT), PGUSER=USER)
    return e


def sh(cmd: list[str], **kw) -> subprocess.CompletedProcess:
    return subprocess.run([str(c) for c in cmd], env=env(), text=True, **kw)


def psql(db: str, sql: str, check: bool = True) -> str:
    r = sh([PGBIN / "psql", "-X", "-q", "-A", "-t", "-v", "ON_ERROR_STOP=1", "-d", db, "-c", sql], capture_output=True)
    if check and r.returncode:
        raise RuntimeError(f"psql: {r.stderr.strip()[:600]}")
    return r.stdout.strip()


def conninfo(db: str) -> str:
    return f"host={RUN} port={PORT} user={USER} dbname={db}"


def init(profile: str) -> int:
    if (DATA / "PG_VERSION").exists():
        print(f"{DATA} exists: nothing done")
        return 0
    for d in (PGROOT, RUN, EXPORT):
        d.mkdir(parents=True, exist_ok=True)
    r = sh([PGBIN / "initdb", "-D", DATA, "--locale=C", "--encoding=UTF8", "--auth=trust", "-U", USER], capture_output=True)
    if r.returncode:
        print(r.stderr[-800:])
        return 1
    with open(DATA / "postgresql.conf", "a") as f:
        f.write(f"\n# dbq-ir, proto/pg/setup.py, profile {profile}\n")
        for k, v in {**COMMON, **PROFILES[profile]}.items():
            f.write(f"{k} = {v}\n")
    print(f"initialized {DATA} (profile {profile}, port {PORT}, socket {RUN})")
    return 0


def start() -> int:
    if sh([PGBIN / "pg_ctl", "-D", DATA, "status"], capture_output=True).returncode == 0:
        print("running")
        return 0
    r = sh([PGBIN / "pg_ctl", "-D", DATA, "-l", PGROOT / "server.log", "-w", "-t", "120", "start"], capture_output=True)
    print((r.stdout + r.stderr).strip().splitlines()[-1])
    return r.returncode


def stop() -> int:
    r = sh([PGBIN / "pg_ctl", "-D", DATA, "-m", "fast", "-w", "stop"], capture_output=True)
    print((r.stdout + r.stderr).strip().splitlines()[-1])
    return r.returncode


def tables_of(schema: str) -> dict[str, list[tuple[str, str]]]:
    """table -> [(column, type)] of a schema file of CREATE TABLE statements."""
    out = {}
    for m in re.finditer(r"CREATE TABLE (\w+) \((.*?)\);", schema, re.S):
        cols = []
        for line in m.group(2).splitlines():
            line = line.strip().rstrip(",")
            if line:
                name, typ = line.split(None, 1)
                cols.append((name, typ))
        out[m.group(1)] = cols
    return out


def load(workload: str) -> int:
    import duckdb
    sys.path.insert(0, str(ROOT / "proto"))
    import ldb
    ldb.set_workload(workload)
    db = workload
    if psql("postgres", f"select 1 from pg_database where datname = '{db}'"):
        print(f"database {db} exists: nothing loaded (drop it to load again)")
        return verify(workload)
    schema = SCHEMA[workload].read_text()
    tabs = tables_of(schema)
    ts = os.environ.get("DBQ_PG_TABLESPACE", "")      # NAME=DIR: the database in its own tablespace (a large database on a
    if ts:                                             # separate disk)
        name, _, where = ts.partition("=")
        if not psql("postgres", f"select 1 from pg_tablespace where spcname = '{name}'"):
            Path(where).mkdir(parents=True, exist_ok=True)
            psql("postgres", f"CREATE TABLESPACE {name} LOCATION '{where}'")
        sh([PGBIN / "createdb", "-D", name, db], check=True)
    else:
        sh([PGBIN / "createdb", db], check=True)
    psql(db, re.sub(r"\s+PRIMARY KEY", "", schema))          # the keys are added after the load
    con = duckdb.connect(str(ldb.REF_DB), read_only=True)
    con.execute("SET threads = 2")
    EXPORT.mkdir(parents=True, exist_ok=True)
    t0 = time.time()
    for t in tabs:
        f = EXPORT / f"{t}.csv"
        con.execute(f"COPY (SELECT * FROM {t}) TO '{f}' (FORMAT csv, HEADER false, DELIMITER ',', QUOTE '\"', ESCAPE '\"', NULLSTR '\\N', FORCE_QUOTE *)")
        psql(db, f"COPY {t} FROM '{f}' (FORMAT csv, HEADER false, DELIMITER ',', QUOTE '\"', ESCAPE '\"', NULL '\\N')")
        f.unlink()
        print(f"  {t}: {psql(db, f'select count(*) from {t}')} rows ({time.time() - t0:.0f} s)", flush=True)
    for t, cols in tabs.items():
        pk = [c for c, typ in cols if "PRIMARY KEY" in typ]
        if pk:
            psql(db, f"ALTER TABLE {t} ADD PRIMARY KEY ({', '.join(pk)})")
    print(f"  primary keys ({time.time() - t0:.0f} s)", flush=True)
    psql(db, INDEXES[workload].read_text())
    print(f"  indexes ({time.time() - t0:.0f} s)", flush=True)
    psql(db, "VACUUM (ANALYZE)")
    print(f"  analyzed ({time.time() - t0:.0f} s)", flush=True)
    return verify(workload)


def verify(workload: str) -> int:
    """Every column of every table against the DuckDB reference database: rows, non-null values, and the sum of an
    integer column or the total length in bytes of a string column."""
    import duckdb
    sys.path.insert(0, str(ROOT / "proto"))
    import ldb
    ldb.set_workload(workload)
    con = duckdb.connect(str(ldb.REF_DB), read_only=True)
    con.execute("SET threads = 2")
    bad = 0
    for t, cols in tables_of(SCHEMA[workload].read_text()).items():
        parts_pg, parts_dk = ["count(*)"], ["count(*)"]
        for c, typ in cols:
            if typ.startswith(("integer", "bigint", "smallint")):
                parts_pg += [f"count({c})", f"coalesce(sum({c}::bigint), 0)"]
                parts_dk += [f"count({c})", f"coalesce(sum({c}::bigint), 0)"]
            elif typ.startswith("numeric"):       # both print the sum with the scale of the column
                parts_pg += [f"count({c})", f"coalesce(sum({c}), 0)::numeric(38,4)"]
                parts_dk += [f"count({c})", f"coalesce(sum({c}), 0)::decimal(38,4)"]
            elif typ.startswith("date"):          # the days since 1970-01-01, summed
                parts_pg += [f"count({c})", f"coalesce(sum(({c} - date '1970-01-01')::bigint), 0)"]
                parts_dk += [f"count({c})", f"coalesce(sum(date_diff('day', date '1970-01-01', {c})::bigint), 0)"]
            elif typ.startswith(("double", "real", "boolean")):
                parts_pg += [f"count({c})"]
                parts_dk += [f"count({c})"]
            else:
                parts_pg += [f"count({c})", f"coalesce(sum(octet_length({c})), 0)"]
                parts_dk += [f"count({c})", f"coalesce(sum(strlen({c})), 0)"]
        a = psql(workload, f"select {', '.join(parts_pg)} from {t}").split("|")
        b = [str(v) for v in con.execute(f"select {', '.join(parts_dk)} from {t}").fetchone()]
        if a != b:
            bad += 1
            print(f"  {t}: DIFFERS\n    postgres {a}\n    duckdb   {b}")
    n_idx = psql(workload, "select count(*) from pg_indexes where schemaname = 'public'")
    print(f"{workload}: {len(tables_of(SCHEMA[workload].read_text()))} tables compared with DuckDB, {bad} differ; {n_idx} indexes; "
          f"{psql(workload, 'select pg_size_pretty(pg_database_size(current_database()))')}; {psql(workload, 'select version()')[:28]}")
    return 1 if bad else 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("cmd", choices=("init", "start", "stop", "status", "load", "verify"))
    ap.add_argument("--profile", choices=tuple(PROFILES), default="ws")
    ap.add_argument("--workload", default="job")
    a = ap.parse_args()
    if a.cmd == "init":
        return init(a.profile)
    if a.cmd == "start":
        return start()
    if a.cmd == "stop":
        return stop()
    if a.cmd == "status":
        r = sh([PGBIN / "pg_ctl", "-D", DATA, "status"], capture_output=True)
        print((r.stdout + r.stderr).strip().splitlines()[0])
        return r.returncode
    if a.cmd == "load":
        return load(a.workload)
    return verify(a.workload)


if __name__ == "__main__":
    sys.exit(main())
