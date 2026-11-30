-- SEC-EDGAR SF3 (SEC Financial Statement Data Sets 2022q1-2024q4, the canonical tables of GenDB-V
-- benchmarks/sec-edgar: schema.sql + make_canonical.py) for LingoDB. Run from the directory holding the CSV files
-- written by scripts/secedgar_csv.py:  <lingodb-release>/sql <db-dir> < scripts/secedgar_init.sql
set persist=1;
create table sub (
    adsh text not null,
    cik integer not null,
    name text not null,
    sic integer,
    countryba text,
    stprba text,
    cityba text,
    countryinc text,
    form text not null,
    period integer,
    fy integer,
    fp text,
    filed integer not null,
    accepted text not null,
    prevrpt integer not null,
    nciks integer not null,
    afs text,
    wksi integer not null,
    fye text,
    instance text not null,
    primary key (adsh)
);
create table num (
    adsh text not null,
    tag text not null,
    version text not null,
    ddate integer not null,
    qtrs integer not null,
    uom text not null,
    coreg text,
    value decimal(28, 4) not null,
    footnote text
);
create table tag (
    tag text not null,
    version text not null,
    custom integer not null,
    abstract integer not null,
    datatype text,
    iord text not null,
    crdr text,
    tlabel text,
    doc text,
    primary key (tag, version)
);
create table pre (
    adsh text not null,
    report integer not null,
    line integer not null,
    stmt text,
    inpth integer not null,
    rfile text not null,
    tag text not null,
    version text not null,
    plabel text,
    negating integer not null,
    primary key (adsh, report, line)
);
copy sub from 'sub.csv' csv escape '"';
copy num from 'num.csv' csv escape '"';
copy tag from 'tag.csv' csv escape '"';
copy pre from 'pre.csv' csv escape '"';
