#!/usr/bin/env python3
"""JCC-H for the dbq loop: TPC-H's schema and 22 queries on data with join-crossing correlations and skew
(Boncz, Anatiotis, Klaebe: "JCC-H: Adding Join Crossing Correlations with Skew to TPC-H", TPCTC 2017).

The generator is the fork github.com/hyrise/jcch-dbgen (TPC-H dbgen 2.x with -DJCCH_SKEW; `dbgen -k` writes the
skewed data, `qgen -k` the skewed parameter bindings of the same 22 templates), expected in
.local/third_party/jcch-dbgen.

    jcch_setup.py build                 make DATABASE=ORACLE there (the query trailer tpch_bindings.rewrite expects)
    jcch_setup.py gen --sf 10           dbgen -k -> data/jcch-sf10-tbl/<table>.tbl
    jcch_setup.py load-lingodb --sf 10  data/jcch-sf10-ldb (schema of lingo-db/resources/sql/tpch/initialize.sql)
    jcch_setup.py load-duckdb --sf 10   data/jcch_sf10_ref.duckdb (the same schema, the same files)
    jcch_setup.py queries --sf 10       qgen -k for every template, brought to LingoDB's dialect by
                                        tpch_bindings.rewrite -> proto/sql/jcch_sf10/<t>.sql
    jcch_setup.py check --sf 10         every query in LingoDB and in DuckDB; proto/runs/jcch_check_sf10.md
    jcch_setup.py all --sf 10           gen, the two loads, queries, check (not build)

--data DIR: another data root (the pod: ~/data). Workloads of proto/ldb.py: jcch (SF1), jcch10.
"""
from __future__ import annotations

import argparse
import os
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ldb  # noqa: E402
import tpch_bindings  # noqa: E402

ROOT = ldb.ROOT
GEN = ROOT / ".local" / "third_party" / "jcch-dbgen"
INIT_SQL = ROOT / "lingo-db" / "resources" / "sql" / "tpch" / "initialize.sql"
TABLES = ["part", "region", "nation", "supplier", "partsupp", "customer", "orders", "lineitem"]
PART_BYTES = 2_000_000_000
PART_LINES = 20_000_000


def paths(sf: str, data: Path):
    return data / f"jcch-sf{sf}-tbl", data / f"jcch-sf{sf}-ldb", data / f"jcch_sf{sf}_ref.duckdb"


def sql_dir(sf: str) -> Path:
    return ROOT / "proto" / "sql" / f"jcch_sf{sf}"


def creates() -> list[str]:
    return [s.strip() for s in INIT_SQL.read_text().split(";") if s.strip().lower().startswith("create table")]


def build() -> None:
    p = subprocess.run(["make", "DATABASE=ORACLE"], cwd=GEN, capture_output=True, text=True)
    if p.returncode != 0 or not (GEN / "dbgen").exists() or not (GEN / "qgen").exists():
        sys.exit(f"make failed:\n{(p.stdout + p.stderr)[-2000:]}")
    print("built:", GEN / "dbgen", GEN / "qgen")


def gen(sf: str, data: Path) -> None:
    tbl, _, _ = paths(sf, data)
    if all((tbl / f"{t}.tbl").exists() for t in TABLES):
        print(f"{tbl} present")
        return
    tbl.mkdir(parents=True, exist_ok=True)
    t0 = time.time()
    p = subprocess.run([str(GEN / "dbgen"), "-k", "-f", "-s", sf], cwd=tbl, capture_output=True, text=True,
                       env={**os.environ, "DSS_CONFIG": str(GEN), "DSS_PATH": str(tbl)})
    if p.returncode != 0:
        sys.exit(f"dbgen -k failed:\n{(p.stdout + p.stderr)[-2000:]}")
    for t in TABLES:
        f = tbl / f"{t}.tbl"
        subprocess.run(["sed", "-i", "s/|$//", str(f)], check=True)   # dbgen ends every line with the separator
        print(f"  {t}: {f.stat().st_size / 2**20:.0f} MiB", flush=True)
    print(f"dbgen -k sf{sf}: {time.time() - t0:.0f} s")


def _sql(db: Path, text: str, cwd: Path) -> None:
    p = subprocess.run([str(ldb.SQL_TOOL), str(db)], input=text, cwd=cwd, capture_output=True, text=True, env=ldb._base_env(parallelism=8))
    if p.returncode != 0 or "error" in p.stderr.lower()[:4000]:
        sys.exit(f"LingoDB load failed on:\n{text[:300]}\n{p.stderr[-3000:]}")


def load_lingodb(sf: str, data: Path) -> None:
    tbl, db, _ = paths(sf, data)
    marker = db / ".loaded"
    if marker.exists():
        print(f"{db} present")
        return
    if db.exists():
        shutil.rmtree(db)
    db.mkdir(parents=True)
    (data / "tmp").mkdir(parents=True, exist_ok=True)
    t0 = time.time()
    _sql(db, "set persist=1;\n" + ";\n".join(creates()) + ";\n", tbl)
    for t in TABLES:
        f = tbl / f"{t}.tbl"
        t1 = time.time()
        if f.stat().st_size > PART_BYTES:
            parts = data / "tmp" / f"jcch_{t}_part_"
            for old in parts.parent.glob(parts.name + "*"):
                old.unlink()
            subprocess.run(["split", "-l", str(PART_LINES), str(f), str(parts)], check=True)
            for part in sorted(parts.parent.glob(parts.name + "*")):
                _sql(db, f"set persist=1;\ncopy {t} from '{part}' delimiter '|';\n", tbl)
                part.unlink()
        else:
            _sql(db, f"set persist=1;\ncopy {t} from '{t}.tbl' delimiter '|';\n", tbl)
        print(f"  {t}: {time.time() - t1:.0f} s", flush=True)
    marker.write_text(time.strftime("%Y-%m-%d %H:%M:%S\n"))
    print(f"LingoDB database loaded in {time.time() - t0:.0f} s")


def load_duckdb(sf: str, data: Path) -> None:
    import duckdb
    tbl, _, ref = paths(sf, data)
    if ref.exists():
        print(f"{ref} present")
        return
    tmp = ref.with_suffix(".duckdb.tmp")
    tmp.unlink(missing_ok=True)
    con = duckdb.connect(str(tmp))
    t0 = time.time()
    for s in creates():
        con.execute(s)
    for t in TABLES:
        # the skewed data has empty strings (a supplier without a comment): an empty field is a string, never NULL
        con.execute(f"COPY {t} FROM '{tbl / (t + '.tbl')}' (FORMAT csv, DELIMITER '|', HEADER false, QUOTE '', NULLSTR '\\N')")
        print(f"  {t}: {con.execute(f'select count(*) from {t}').fetchone()[0]} rows", flush=True)
    con.close()
    tmp.rename(ref)
    print(f"DuckDB reference loaded in {time.time() - t0:.0f} s")


def queries(sf: str) -> None:
    out = sql_dir(sf)
    out.mkdir(parents=True, exist_ok=True)
    for t in range(1, 23):
        p = subprocess.run([str(GEN / "qgen"), "-k", "-s", sf, str(t)], cwd=GEN, env={**os.environ, "DSS_QUERY": "queries"}, capture_output=True, text=True)
        if p.returncode != 0 or "select" not in p.stdout:
            sys.exit(f"qgen -k {t}: {p.stderr[-300:]}")
        (out / f"{t}.sql").write_text(tpch_bindings.rewrite(t, p.stdout))
    print(f"22 queries with the skewed bindings in {out}")


def check(sf: str, data: Path, parallelism: str, timeout: int) -> int:
    import reference
    _, db, ref = paths(sf, data)
    ldb.DB_DIR, ldb.REF_DB, ldb.QUERY_SQL = db, ref, sql_dir(sf)
    ldb.DEFAULT_PARALLELISM = parallelism
    lines = ["| Q | agrees with DuckDB | LingoDB ms | rows | note |", "|---|---|---|---|---|"]
    good = 0
    qs = ldb.all_queries()
    for q in qs:
        sql = ldb.query_path(q).read_text()
        try:
            res = ldb._run([str(ldb.RUN_SQL), str(ldb.query_path(q)), str(ldb.DB_DIR)], ldb._base_env(), timeout=timeout)
        except subprocess.TimeoutExpired:
            lines.append(f"| {q} | LingoDB: no answer in {timeout} s | | | |")
            print(lines[-1], flush=True)
            continue
        if not res.ok:
            text = (res.stderr or res.stdout).strip()
            lines.append(f"| {q} | LingoDB: run failed | | | {text.splitlines()[-1][:110] if text else 'no output'} |")
            print(lines[-1], flush=True)
            continue
        try:
            cols, rows = reference.duck_rows(sql)
        except Exception as e:  # noqa: BLE001
            lines.append(f"| {q} | DuckDB: query refused | {res.exec_ms:.1f} | | {str(e).splitlines()[0][:110]} |")
            print(lines[-1], flush=True)
            continue
        ok, msg = reference.compare(res.rows, rows, reference.has_order_by(sql), order_keys=reference.order_keys(sql, cols))
        good += ok
        lines.append(f"| {q} | {'yes' if ok else '**no**'} | {res.exec_ms:.1f} | {len(rows)} | {'' if ok else msg[:110]} |")
        print(lines[-1], flush=True)
    lines += ["", f"- {good}/{len(qs)} queries agree with DuckDB at SF{sf} ({parallelism} LingoDB workers)"]
    out = ROOT / "proto" / "runs" / f"jcch_check_sf{sf}.md"
    out.write_text("\n".join(lines) + "\n")
    print(lines[-1], "->", out)
    return len(qs) - good


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("step", choices=["build", "gen", "load-lingodb", "load-duckdb", "queries", "check", "all"])
    ap.add_argument("--sf", default="1")
    ap.add_argument("--data", type=Path, default=ROOT / "data")
    ap.add_argument("--parallelism", default="16")
    ap.add_argument("--timeout", type=int, default=600)
    a = ap.parse_args()
    if a.step == "build":
        build()
    if a.step in ("gen", "all"):
        gen(a.sf, a.data)
    if a.step in ("load-lingodb", "all"):
        load_lingodb(a.sf, a.data)
    if a.step in ("load-duckdb", "all"):
        load_duckdb(a.sf, a.data)
    if a.step in ("queries", "all"):
        queries(a.sf)
    if a.step in ("check", "all"):
        check(a.sf, a.data, a.parallelism, a.timeout)
    return 0


if __name__ == "__main__":
    sys.exit(main())
