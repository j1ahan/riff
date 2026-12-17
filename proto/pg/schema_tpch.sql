-- TPCH for PostgreSQL: the tables, column order and types of the DuckDB reference database of the workload
-- (generated from data/tpch_sf1_ref.duckdb; text for every string type, as DuckDB holds them). Primary keys: those of
-- the benchmark's specification; no other index (the specification defines none; LingoDB is given the same keys).

CREATE TABLE customer (
    c_custkey integer NOT NULL PRIMARY KEY,
    c_name text NOT NULL,
    c_address text NOT NULL,
    c_nationkey integer NOT NULL,
    c_phone text NOT NULL,
    c_acctbal numeric(12,2) NOT NULL,
    c_mktsegment text NOT NULL,
    c_comment text NOT NULL
);

CREATE TABLE lineitem (
    l_orderkey integer NOT NULL PRIMARY KEY,
    l_partkey integer NOT NULL,
    l_suppkey integer NOT NULL,
    l_linenumber integer NOT NULL PRIMARY KEY,
    l_quantity numeric(12,2) NOT NULL,
    l_extendedprice numeric(12,2) NOT NULL,
    l_discount numeric(12,2) NOT NULL,
    l_tax numeric(12,2) NOT NULL,
    l_returnflag text NOT NULL,
    l_linestatus text NOT NULL,
    l_shipdate date NOT NULL,
    l_commitdate date NOT NULL,
    l_receiptdate date NOT NULL,
    l_shipinstruct text NOT NULL,
    l_shipmode text NOT NULL,
    l_comment text NOT NULL
);

CREATE TABLE nation (
    n_nationkey integer NOT NULL PRIMARY KEY,
    n_name text NOT NULL,
    n_regionkey integer NOT NULL,
    n_comment text NOT NULL
);

CREATE TABLE orders (
    o_orderkey integer NOT NULL PRIMARY KEY,
    o_custkey integer NOT NULL,
    o_orderstatus text NOT NULL,
    o_totalprice numeric(12,2) NOT NULL,
    o_orderdate date NOT NULL,
    o_orderpriority text NOT NULL,
    o_clerk text NOT NULL,
    o_shippriority integer NOT NULL,
    o_comment text NOT NULL
);

CREATE TABLE part (
    p_partkey integer NOT NULL PRIMARY KEY,
    p_name text NOT NULL,
    p_mfgr text NOT NULL,
    p_brand text NOT NULL,
    p_type text NOT NULL,
    p_size integer NOT NULL,
    p_container text NOT NULL,
    p_retailprice numeric(12,2) NOT NULL,
    p_comment text NOT NULL
);

CREATE TABLE partsupp (
    ps_partkey integer NOT NULL PRIMARY KEY,
    ps_suppkey integer NOT NULL PRIMARY KEY,
    ps_availqty integer NOT NULL,
    ps_supplycost numeric(12,2) NOT NULL,
    ps_comment text NOT NULL
);

CREATE TABLE region (
    r_regionkey integer NOT NULL PRIMARY KEY,
    r_name text NOT NULL,
    r_comment text NOT NULL
);

CREATE TABLE supplier (
    s_suppkey integer NOT NULL PRIMARY KEY,
    s_name text NOT NULL,
    s_address text NOT NULL,
    s_nationkey integer NOT NULL,
    s_phone text NOT NULL,
    s_acctbal numeric(12,2) NOT NULL,
    s_comment text NOT NULL
);
