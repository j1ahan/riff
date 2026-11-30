#!/usr/bin/env python3
"""TPC-DS setup for the dbq loop: data, the LingoDB database, the DuckDB reference, and the queries both agree on.

    tpcds_setup.py gen --sf 1           DuckDB's dsdgen (extension `tpcds`) -> data/tpcds-sf1-dat/<table>.dat
                                        ('|' separated, NULL as the empty field: what dsdgen itself writes)
    tpcds_setup.py load-lingodb --sf 1  data/tpcds-sf1-ldb: schema of lingo-db/resources/sql/tpcds/initialize.sql
                                        (primary keys included), one COPY per table, tables over 2 GB in parts
    tpcds_setup.py load-duckdb --sf 1   data/tpcds_sf1_ref.duckdb: the same schema, from the same files
    tpcds_setup.py check --sf 1         every query of lingo-db/resources/sql/tpcds in LingoDB and in DuckDB;
                                        proto/runs/tpcds_check_sf1.md; the queries on which the two agree are
                                        copied to proto/sql/tpcds/ (the workload `tpcds` / `tpcds10` of proto/ldb.py)
    tpcds_setup.py all --sf 1

Steps are idempotent. --data DIR: another data root (the pod: ~/data). The workload is tpcds (SF1) or tpcds<sf>.
"""
from __future__ import annotations

import argparse
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ldb  # noqa: E402

ROOT = ldb.ROOT
SRC_SQL = ROOT / "lingo-db" / "resources" / "sql" / "tpcds"
INIT_SQL = SRC_SQL / "initialize.sql"
OK_SQL = ROOT / "proto" / "sql" / "tpcds"
PART_BYTES = 2_000_000_000
PART_LINES = 20_000_000


def paths(sf: str, data: Path):
    return data / f"tpcds-sf{sf}-dat", data / f"tpcds-sf{sf}-ldb", data / f"tpcds_sf{sf}_ref.duckdb"


def schema() -> list[tuple[str, str]]:
    """[(table, create statement)] of LingoDB's initialize.sql, in its order."""
    out = []
    for s in (x.strip() for x in INIT_SQL.read_text().split(";")):
        m = re.match(r"create table\s+(\w+)", s, re.I)
        if m:
            out.append((m.group(1), s))
    return out


def columns(create: str) -> list[str]:
    body = create[create.index("(") + 1: create.rindex(")")]
    cols = []
    for line in body.splitlines():
        m = re.match(r"\s*(\w+)\s+\w+", line)
        if m and m.group(1).lower() not in ("primary", "foreign", "unique", "constraint"):
            cols.append(m.group(1).lower())
    return cols


def gen(sf: str, data: Path) -> None:
    import duckdb
    dat, _, _ = paths(sf, data)
    tables = schema()
    if all((dat / f"{t}.dat").exists() for t, _ in tables):
        print(f"{dat} present")
        return
    dat.mkdir(parents=True, exist_ok=True)
    tmp_db = data / "tmp" / f"tpcds_gen_sf{sf}.duckdb"
    tmp_db.parent.mkdir(parents=True, exist_ok=True)
    tmp_db.unlink(missing_ok=True)
    con = duckdb.connect(str(tmp_db))
    con.execute(f"SET temp_directory = '{tmp_db.parent}'")
    t0 = time.time()
    con.execute("INSTALL tpcds; LOAD tpcds")
    con.execute(f"CALL dsdgen(sf={sf})")
    print(f"dsdgen sf{sf}: {time.time() - t0:.0f} s", flush=True)
    for t, create in tables:
        want = columns(create)
        have = [r[0].lower() for r in con.execute(f"select column_name from information_schema.columns where table_name = '{t}' order by ordinal_position").fetchall()]
        spelled = lambda cs: [c.replace("precentage", "percentage") for c in cs]   # the specification's own typo, kept by LingoDB's schema  # noqa: E731
        if spelled(want) != spelled(have):
            sys.exit(f"{t}: the generator's columns differ from initialize.sql: {have} vs {want}")
        out = dat / f"{t}.dat"
        con.execute(f"COPY {t} TO '{out}.tmp' (FORMAT csv, DELIMITER '|', HEADER false, NULL '', QUOTE '')")
        Path(f"{out}.tmp").rename(out)
        n = con.execute(f"select count(*) from {t}").fetchone()[0]
        print(f"  {t}: {n} rows, {out.stat().st_size / 2**20:.0f} MiB", flush=True)
    con.close()
    tmp_db.unlink(missing_ok=True)
    print(f"generated in {time.time() - t0:.0f} s")


def _sql(db: Path, text: str, cwd: Path) -> None:
    p = subprocess.run([str(ldb.SQL_TOOL), str(db)], input=text, cwd=cwd, capture_output=True, text=True, env=ldb._base_env(parallelism=8))
    if p.returncode != 0 or "error" in p.stderr.lower()[:4000]:
        sys.exit(f"LingoDB load failed on:\n{text[:300]}\n{p.stderr[-3000:]}")


def load_lingodb(sf: str, data: Path) -> None:
    dat, db, _ = paths(sf, data)
    tables = schema()
    marker = db / ".loaded"
    if marker.exists():
        print(f"{db} present")
        return
    if db.exists():
        shutil.rmtree(db)
    db.mkdir(parents=True)
    t0 = time.time()
    _sql(db, "set persist=1;\n" + ";\n".join(c for _, c in tables) + ";\n", dat)
    for t, _ in tables:
        f = dat / f"{t}.dat"
        t1 = time.time()
        if f.stat().st_size > PART_BYTES:
            parts = data / "tmp" / f"tpcds_{t}_part_"
            for old in parts.parent.glob(parts.name + "*"):
                old.unlink()
            subprocess.run(["split", "-l", str(PART_LINES), str(f), str(parts)], check=True)
            for part in sorted(parts.parent.glob(parts.name + "*")):
                _sql(db, f"set persist=1;\ncopy {t} from '{part}' delimiter '|' null '';\n", dat)
                part.unlink()
        else:
            _sql(db, f"set persist=1;\ncopy {t} from '{t}.dat' delimiter '|' null '';\n", dat)
        print(f"  {t}: {time.time() - t1:.0f} s", flush=True)
    marker.write_text(time.strftime("%Y-%m-%d %H:%M:%S\n"))
    print(f"LingoDB database loaded in {time.time() - t0:.0f} s")


def load_duckdb(sf: str, data: Path) -> None:
    import duckdb
    dat, _, ref = paths(sf, data)
    if ref.exists():
        print(f"{ref} present")
        return
    tmp = ref.with_suffix(".duckdb.tmp")
    tmp.unlink(missing_ok=True)
    con = duckdb.connect(str(tmp))
    t0 = time.time()
    for t, create in schema():
        con.execute(create)
        con.execute(f"COPY {t} FROM '{dat / (t + '.dat')}' (FORMAT csv, DELIMITER '|', HEADER false, NULL '', QUOTE '')")
        print(f"  {t}: {con.execute(f'select count(*) from {t}').fetchone()[0]} rows", flush=True)
    con.close()
    tmp.rename(ref)
    print(f"DuckDB reference loaded in {time.time() - t0:.0f} s")


def check(sf: str, data: Path, parallelism: str, timeout: int) -> int:
    import reference
    dat, db, ref = paths(sf, data)
    ldb.DB_DIR, ldb.REF_DB, ldb.QUERY_SQL = db, ref, SRC_SQL
    ldb.DEFAULT_PARALLELISM = parallelism
    out = ROOT / "proto" / "runs" / f"tpcds_check_sf{sf}.md"
    lines = ["| Q | agrees with DuckDB | LingoDB ms | rows | note |", "|---|---|---|---|---|"]
    good = []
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
        except Exception as e:  # noqa: BLE001  (the query text is LingoDB's; DuckDB may not accept it)
            lines.append(f"| {q} | DuckDB: query refused | {res.exec_ms:.1f} | | {str(e).splitlines()[0][:110]} |")
            print(lines[-1], flush=True)
            continue
        ok, msg = reference.compare(res.rows, rows, reference.has_order_by(sql), order_keys=reference.order_keys(sql, cols))
        lines.append(f"| {q} | {'yes' if ok else '**no**'} | {res.exec_ms:.1f} | {len(rows)} | {'' if ok else msg[:110]} |")
        print(lines[-1], flush=True)
        if ok:
            good.append(q)
    lines += ["", f"- {len(good)}/{len(qs)} queries agree with DuckDB at SF{sf} ({parallelism} LingoDB workers)"]
    out.write_text("\n".join(lines) + "\n")
    listing = ROOT / "proto" / "runs" / f"tpcds_ok_sf{sf}.txt"
    listing.write_text(" ".join(good) + "\n")
    print(lines[-1], "->", out, listing)
    return len(qs) - len(good)


def publish(sfs: list[str]) -> None:
    """proto/sql/tpcds/: the queries that agree with DuckDB at every scale factor checked so far."""
    sets = []
    for sf in sfs:
        f = ROOT / "proto" / "runs" / f"tpcds_ok_sf{sf}.txt"
        if f.exists():
            sets.append(set(f.read_text().split()))
    if not sets:
        sys.exit("no check has been run")
    good = sorted(set.intersection(*sets), key=ldb.qkey)
    OK_SQL.mkdir(parents=True, exist_ok=True)
    for old in OK_SQL.glob("*.sql"):
        old.unlink()
    for q in good:
        shutil.copy(SRC_SQL / f"{q}.sql", OK_SQL / f"{q}.sql")
    print(f"{len(good)} queries in {OK_SQL}")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("step", choices=["gen", "load-lingodb", "load-duckdb", "check", "publish", "all"])
    ap.add_argument("--sf", default="1")
    ap.add_argument("--data", type=Path, default=ROOT / "data")
    ap.add_argument("--parallelism", default="16")
    ap.add_argument("--timeout", type=int, default=300)
    ap.add_argument("--publish-sfs", nargs="*", default=None, help="publish: the scale factors whose checks must all agree (default: this --sf)")
    a = ap.parse_args()
    if a.step in ("gen", "all"):
        gen(a.sf, a.data)
    if a.step in ("load-lingodb", "all"):
        load_lingodb(a.sf, a.data)
    if a.step in ("load-duckdb", "all"):
        load_duckdb(a.sf, a.data)
    if a.step in ("check", "all"):
        check(a.sf, a.data, a.parallelism, a.timeout)
    if a.step in ("publish", "all"):
        publish(a.publish_sfs or [a.sf])
    return 0


if __name__ == "__main__":
    sys.exit(main())
