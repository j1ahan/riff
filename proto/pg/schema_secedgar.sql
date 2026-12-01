-- SEC-EDGAR (SEC Financial Statement Data Sets 2022q1-2024q4) for PostgreSQL: the tables, column types and NOT NULL
-- constraints of scripts/secedgar_init.sql, which is the schema LingoDB is given. Primary keys: the one of `sub`
-- here, the two composite ones in indexes_secedgar.sql. `num` has none.
CREATE TABLE sub (
    adsh text NOT NULL PRIMARY KEY,
    cik integer NOT NULL,
    name text NOT NULL,
    sic integer,
    countryba text,
    stprba text,
    cityba text,
    countryinc text,
    form text NOT NULL,
    period integer,
    fy integer,
    fp text,
    filed integer NOT NULL,
    accepted text NOT NULL,
    prevrpt integer NOT NULL,
    nciks integer NOT NULL,
    afs text,
    wksi integer NOT NULL,
    fye text,
    instance text NOT NULL
);
CREATE TABLE num (
    adsh text NOT NULL,
    tag text NOT NULL,
    version text NOT NULL,
    ddate integer NOT NULL,
    qtrs integer NOT NULL,
    uom text NOT NULL,
    coreg text,
    value numeric(28,4) NOT NULL,
    footnote text
);
CREATE TABLE tag (
    tag text NOT NULL,
    version text NOT NULL,
    custom integer NOT NULL,
    abstract integer NOT NULL,
    datatype text,
    iord text NOT NULL,
    crdr text,
    tlabel text,
    doc text
);
CREATE TABLE pre (
    adsh text NOT NULL,
    report integer NOT NULL,
    line integer NOT NULL,
    stmt text,
    inpth integer NOT NULL,
    rfile text NOT NULL,
    tag text NOT NULL,
    version text NOT NULL,
    plabel text,
    negating integer NOT NULL
);
