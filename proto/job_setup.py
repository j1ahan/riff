"""JOB (Join Order Benchmark, IMDB) setup for the dbq loop.

Mirrors what LingoDB's CI does (tools/generate/job.sh + `sql <db> < resources/sql/job/initialize.sql`)
and builds the DuckDB reference database from the same CSV files. Steps, each idempotent:

    job_setup.py download        fetch imdb.tzst (TUM mirror, ~1.2 GB, md5-checked), extract to data/job-csv,
                                 apply LingoDB's backslash fix to the CSVs
    job_setup.py load-lingodb    data/job-ldb      (runs initialize.sql with cwd = data/job-csv)
    job_setup.py load-duckdb     data/job_ref.duckdb (same schema, COPY ... ESCAPE '\\')
    job_setup.py check           run every JOB query in LingoDB and DuckDB, compare results, write
                                 proto/runs/job_check.md (all 113 are single-row MIN(...) aggregates)
    job_setup.py all             the four in order

After `check`, `roundtrip.py --workload job` is the dbq-level acceptance (relalg -> dbq -> relalg -> run),
and the loop is `run_all.py --workload job ...` / `dbir_loop.py --workload job --query 1a`.
"""
from __future__ import annotations

import hashlib
import re
import subprocess
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ldb  # noqa: E402

ROOT = ldb.ROOT
CSV_DIR = ROOT / "data" / "job-csv"
ARCHIVE_URL = "https://db.in.tum.de/~fent/dbgen/job/imdb.tzst"
ARCHIVE_MD5 = "6ec7a92fbd8a61c2d6d26e3aa78e6f84"
INIT_SQL = ldb.WORKLOADS["job"]["sql"] / "initialize.sql"
DB_DIR = ldb.WORKLOADS["job"]["db"]
REF_DB = ldb.WORKLOADS["job"]["ref"]
TABLES = ["aka_name", "aka_title", "cast_info", "char_name", "comp_cast_type", "company_name", "company_type",
          "complete_cast", "info_type", "keyword", "kind_type", "link_type", "movie_companies", "movie_info",
          "movie_info_idx", "movie_keyword", "movie_link", "name", "person_info", "role_type", "title"]


def _md5(p: Path) -> str:
    h = hashlib.md5()
    with p.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def download() -> None:
    CSV_DIR.mkdir(parents=True, exist_ok=True)
    arc = CSV_DIR / "imdb.tzst"
    if not arc.exists() or _md5(arc) != ARCHIVE_MD5:
        print(f"downloading {ARCHIVE_URL} -> {arc}")
        subprocess.run(["curl", "-L", "-o", str(arc), ARCHIVE_URL], check=True)
        got = _md5(arc)
        if got != ARCHIVE_MD5:
            sys.exit(f"md5 mismatch: {got} != {ARCHIVE_MD5}")
    if all((CSV_DIR / f"{t}.csv").exists() for t in TABLES):
        print("csv files present")
        return
    print("extracting")
    subprocess.run(["tar", "-xf", str(arc)], cwd=CSV_DIR, check=True)  # bsdtar handles zstd on macOS 13+
    # LingoDB's job.sh: escape a backslash that precedes neither a quote nor a backslash
    sed_inplace = ["sed", "-i", ""] if sys.platform == "darwin" else ["sed", "-i"]
    for t in TABLES:
        subprocess.run([*sed_inplace, r"s/\\\([^\"\\]\)/\\\\\1/g", f"{t}.csv"], cwd=CSV_DIR, check=True)
    missing = [t for t in TABLES if not (CSV_DIR / f"{t}.csv").exists()]
    if missing:
        sys.exit(f"missing after extract: {missing}")


def load_lingodb() -> None:
    if (DB_DIR / "db.lingodb").exists() and (DB_DIR / "title.arrow").exists():
        print(f"{DB_DIR} present")
        return
    DB_DIR.mkdir(parents=True, exist_ok=True)
    print(f"loading LingoDB {DB_DIR} (cwd {CSV_DIR})")
    t0 = time.time()
    with INIT_SQL.open() as f:
        p = subprocess.run([str(ldb.SQL_TOOL), str(DB_DIR)], stdin=f, cwd=CSV_DIR, capture_output=True, text=True,
                           env=ldb._base_env())
    if p.returncode != 0 or "error" in p.stderr.lower()[:4000]:
        sys.exit(f"LingoDB load failed:\n{p.stderr[-3000:]}")
    print(f"loaded in {time.time() - t0:.0f}s")


def _schema_statements() -> list[str]:
    body = INIT_SQL.read_text()
    stmts = [s.strip() for s in body.split(";") if s.strip()]
    return [s for s in stmts if s.lower().startswith("create table")]


def load_duckdb() -> None:
    import duckdb
    if REF_DB.exists():
        print(f"{REF_DB} present")
        return
    tmp = REF_DB.with_suffix(".duckdb.tmp")
    if tmp.exists():
        tmp.unlink()
    con = duckdb.connect(str(tmp))
    t0 = time.time()
    for s in _schema_statements():
        con.execute(s)
    for t in TABLES:
        csv = CSV_DIR / f"{t}.csv"
        con.execute(f"COPY {t} FROM '{csv}' (FORMAT csv, DELIMITER ',', QUOTE '\"', ESCAPE '\\', HEADER false, NULL '')")
        n = con.execute(f"SELECT count(*) FROM {t}").fetchone()[0]
        print(f"  {t}: {n} rows")
    con.close()
    tmp.rename(REF_DB)
    print(f"loaded in {time.time() - t0:.0f}s")


def check() -> int:
    import reference
    ldb.set_workload("job")
    out = ROOT / "proto" / "runs" / "job_check.md"
    lines = ["| Q | correct | LingoDB ms | DuckDB rows | note |", "|---|---|---|---|---|"]
    bad = 0
    for q in ldb.all_queries():
        sql = ldb.query_path(q).read_text()
        res = ldb.run_sql_file(ldb.query_path(q))
        if not res.ok:
            bad += 1
            note = (res.stderr or res.stdout).strip().splitlines()[-1][:120] if (res.stderr or res.stdout).strip() else "no output"
            lines.append(f"| {q} | run failed | | | {note} |")
            print(lines[-1], flush=True)
            continue
        _, ref = reference.duck_rows(sql)
        ok, msg = reference.compare(res.rows, ref, reference.has_order_by(sql))
        bad += 0 if ok else 1
        lines.append(f"| {q} | {'yes' if ok else '**no**'} | {res.exec_ms:.1f} | {len(ref)} | {'' if ok else msg[:120]} |")
        print(lines[-1], flush=True)
    lines.append("")
    lines.append(f"- {len(ldb.all_queries()) - bad}/{len(ldb.all_queries())} queries agree with DuckDB")
    out.write_text("\n".join(lines) + "\n")
    print(f"written: {out}")
    return bad


def main(argv: list[str]) -> int:
    steps = {"download": download, "load-lingodb": load_lingodb, "load-duckdb": load_duckdb, "check": check}
    if not argv or any(a not in steps and a != "all" for a in argv):
        print(__doc__)
        return 2
    for a in (list(steps) if argv == ["all"] else argv):
        r = steps[a]()
        if a == "check" and r:
            return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
