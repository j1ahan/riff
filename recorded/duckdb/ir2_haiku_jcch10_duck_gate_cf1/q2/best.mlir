module {
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER, n_regionkey = INTEGER}}
  dbq.table @part {columns = {p_mfgr = VARCHAR, p_partkey = INTEGER, p_size = INTEGER, p_type = VARCHAR}}
  dbq.table @partsupp {columns = {ps_partkey = INTEGER, ps_suppkey = INTEGER, ps_supplycost = DECIMAL(12,2)}}
  dbq.table @region {columns = {r_name = VARCHAR, r_regionkey = INTEGER}}
  dbq.table @supplier {columns = {s_acctbal = DECIMAL(12,2), s_address = VARCHAR, s_comment = VARCHAR, s_name = VARCHAR, s_nationkey = INTEGER, s_phone = VARCHAR, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(p_size = CAST(1 AS INTEGER)) AND (p_type LIKE '% MINED GOLD')"], rows = 44445.0 : f64, table_identifier = "part", total_rows = 2000000.0 : f64} strategy = full columns: {p_mfgr => @part::@p_mfgr({type = VARCHAR}), p_partkey => @part::@p_partkey({type = INTEGER}), p_size => @part::@p_size({type = INTEGER}), p_type => @part::@p_type({type = VARCHAR})}
    %1 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_acctbal => @supplier::@s_acctbal({type = DECIMAL(12,2)}), s_address => @supplier::@s_address({type = VARCHAR}), s_comment => @supplier::@s_comment({type = VARCHAR}), s_name => @supplier::@s_name({type = VARCHAR}), s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_phone => @supplier::@s_phone({type = VARCHAR}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %2 = dbq.scan  {rows = 8000000.0 : f64, table_identifier = "partsupp", total_rows = 8000000.0 : f64} strategy = full columns: {ps_partkey => @partsupp::@ps_partkey({type = INTEGER}), ps_suppkey => @partsupp::@ps_suppkey({type = INTEGER}), ps_supplycost => @partsupp::@ps_supplycost({type = DECIMAL(12,2)})}
    %3 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @nation::@n_name({type = VARCHAR}), n_nationkey => @nation::@n_nationkey({type = INTEGER}), n_regionkey => @nation::@n_regionkey({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["r_name = 'AMERICA'"], rows = 1.0 : f64, table_identifier = "region", total_rows = 5.0 : f64} strategy = full columns: {r_name => @region::@r_name({type = VARCHAR}), r_regionkey => @region::@r_regionkey({type = INTEGER})}
    %5 = dbq.scan  {table_identifier = "partsupp", total_rows = 8000000.0 : f64} strategy = full columns: {ps_partkey => @partsupp_2::@ps_partkey({type = INTEGER}), ps_suppkey => @partsupp_2::@ps_suppkey({type = INTEGER}), ps_supplycost => @partsupp_2::@ps_supplycost({type = DECIMAL(12,2)})}
    %6 = dbq.scan  {table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_nationkey => @supplier_2::@s_nationkey({type = INTEGER}), s_suppkey => @supplier_2::@s_suppkey({type = INTEGER})}
    %7 = dbq.scan  {table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_nationkey => @nation_2::@n_nationkey({type = INTEGER}), n_regionkey => @nation_2::@n_regionkey({type = INTEGER})}
    %8 = dbq.scan  {table_identifier = "region", total_rows = 5.0 : f64} strategy = full columns: {r_name => @region_2::@r_name({type = VARCHAR}), r_regionkey => @region_2::@r_regionkey({type = INTEGER})}
    %9 = dbq.join inner %4, %3  on [@region::@r_regionkey] = [@nation::@n_regionkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5.0 : f64}
    %10 = dbq.join inner %9, %1  on [@nation::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 19230.0 : f64}
    %11 = dbq.join inner %0, %2  on [@part::@p_partkey] = [@partsupp::@ps_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 123511.0 : f64}
    %12 = dbq.join inner %10, %11  on [@supplier::@s_suppkey] = [@partsupp::@ps_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 24647.0 : f64}
    %13 = dbq.fence %12 computes : [@t24::@c0({type = INTEGER}),@t24::@c1({type = INTEGER}),@t24::@c2({type = VARCHAR}),@t24::@c3({type = VARCHAR}),@t24::@c4({type = INTEGER}),@t24::@c5({type = INTEGER}),@t24::@c6({type = DECIMAL(12,2)}),@t24::@c7({type = VARCHAR}),@t24::@c8({type = VARCHAR}),@t24::@c9({type = VARCHAR}),@t24::@c10({type = VARCHAR}),@t24::@c11({type = INTEGER}),@t24::@c12({type = INTEGER}),@t24::@c13({type = DECIMAL(12,2)}),@t24::@c14({type = INTEGER}),@t24::@c15({type = INTEGER}),@t24::@c16({type = VARCHAR}),@t24::@c17({type = INTEGER}),@t24::@c18({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @part::@p_partkey : INTEGER
      duck.projection @part::@p_size : INTEGER
      duck.projection @part::@p_type : VARCHAR
      duck.projection @part::@p_mfgr : VARCHAR
      duck.projection @supplier::@s_suppkey : INTEGER
      duck.projection @supplier::@s_nationkey : INTEGER
      duck.projection @supplier::@s_acctbal : DECIMAL(12,2)
      duck.projection @supplier::@s_name : VARCHAR
      duck.projection @supplier::@s_address : VARCHAR
      duck.projection @supplier::@s_phone : VARCHAR
      duck.projection @supplier::@s_comment : VARCHAR
      duck.projection @partsupp::@ps_partkey : INTEGER
      duck.projection @partsupp::@ps_suppkey : INTEGER
      duck.projection @partsupp::@ps_supplycost : DECIMAL(12,2)
      duck.projection @nation::@n_nationkey : INTEGER
      duck.projection @nation::@n_regionkey : INTEGER
      duck.projection @nation::@n_name : VARCHAR
      duck.projection @region::@r_regionkey : INTEGER
      duck.projection @region::@r_name : VARCHAR
      tuples.return
    }
    %14 = dbq.fence %5, %6 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %15 = dbq.fence %14, %7 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %16 = dbq.fence %15, %8 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %17 = dbq.fence %16 computes : [@t15::@c0({type = DECIMAL(12,2)}),@t15::@c1({type = INTEGER}),@t16::@c0({type = INTEGER}),@t17::@c0({type = DECIMAL(12,2)}),@t21::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection min(ps_supplycost) : DECIMAL(12,2)
      duck.projection p_partkey : INTEGER
      duck.aggregate @partsupp_2::@ps_partkey : INTEGER
      duck.aggregate min(@partsupp_2::@ps_supplycost) : DECIMAL(12,2)
      duck.filter (@supplier_2::@s_suppkey = @partsupp_2::@ps_suppkey) : BOOLEAN
      duck.filter (@supplier_2::@s_nationkey = @nation_2::@n_nationkey) : BOOLEAN
      duck.filter (@nation_2::@n_regionkey = @region_2::@r_regionkey) : BOOLEAN
      duck.filter (@region_2::@r_name = CAST('AMERICA' AS VARCHAR)) : BOOLEAN
      duck.comparison_join semi (@partsupp_2::@ps_partkey = p_partkey) : BOOLEAN
      tuples.return
    }
    %18 = dbq.fence %17 computes : [@t30::@c0({type = INTEGER}),@t30::@c1({type = INTEGER}),@t30::@c2({type = VARCHAR}),@t30::@c3({type = VARCHAR}),@t30::@c4({type = INTEGER}),@t30::@c5({type = INTEGER}),@t30::@c6({type = DECIMAL(12,2)}),@t30::@c7({type = VARCHAR}),@t30::@c8({type = VARCHAR}),@t30::@c9({type = VARCHAR}),@t30::@c10({type = VARCHAR}),@t30::@c11({type = INTEGER}),@t30::@c12({type = INTEGER}),@t30::@c13({type = DECIMAL(12,2)}),@t30::@c14({type = INTEGER}),@t30::@c15({type = INTEGER}),@t30::@c16({type = VARCHAR}),@t30::@c17({type = INTEGER}),@t30::@c18({type = VARCHAR}),@t30::@c19({type = DECIMAL(12,2)}),@t26::@c0({type = INTEGER}),@t26::@c1({type = INTEGER}),@t26::@c2({type = VARCHAR}),@t26::@c3({type = VARCHAR}),@t26::@c4({type = INTEGER}),@t26::@c5({type = INTEGER}),@t26::@c6({type = DECIMAL(12,2)}),@t26::@c7({type = VARCHAR}),@t26::@c8({type = VARCHAR}),@t26::@c9({type = VARCHAR}),@t26::@c10({type = VARCHAR}),@t26::@c11({type = INTEGER}),@t26::@c12({type = INTEGER}),@t26::@c13({type = DECIMAL(12,2)}),@t26::@c14({type = INTEGER}),@t26::@c15({type = INTEGER}),@t26::@c16({type = VARCHAR}),@t26::@c17({type = INTEGER}),@t26::@c18({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection #[26.0] : INTEGER
      duck.projection #[26.1] : INTEGER
      duck.projection #[26.2] : VARCHAR
      duck.projection #[26.3] : VARCHAR
      duck.projection #[26.4] : INTEGER
      duck.projection #[26.5] : INTEGER
      duck.projection #[26.6] : DECIMAL(12,2)
      duck.projection #[26.7] : VARCHAR
      duck.projection #[26.8] : VARCHAR
      duck.projection #[26.9] : VARCHAR
      duck.projection #[26.10] : VARCHAR
      duck.projection #[26.11] : INTEGER
      duck.projection #[26.12] : INTEGER
      duck.projection #[26.13] : DECIMAL(12,2)
      duck.projection #[26.14] : INTEGER
      duck.projection #[26.15] : INTEGER
      duck.projection #[26.16] : VARCHAR
      duck.projection #[26.17] : INTEGER
      duck.projection #[26.18] : VARCHAR
      duck.projection @t15::@c0 : DECIMAL(12,2)
      duck.comparison_join inner (p_partkey IS NOT DISTINCT FROM @t15::@c1) : BOOLEAN
      tuples.return
    }
    %19 = dbq.fence %18 computes : [@t31::@c0({type = INTEGER}),@t31::@c1({type = INTEGER}),@t31::@c2({type = VARCHAR}),@t31::@c3({type = VARCHAR}),@t31::@c4({type = INTEGER}),@t31::@c5({type = INTEGER}),@t31::@c6({type = DECIMAL(12,2)}),@t31::@c7({type = VARCHAR}),@t31::@c8({type = VARCHAR}),@t31::@c9({type = VARCHAR}),@t31::@c10({type = VARCHAR}),@t31::@c11({type = INTEGER}),@t31::@c12({type = INTEGER}),@t31::@c13({type = DECIMAL(12,2)}),@t31::@c14({type = INTEGER}),@t31::@c15({type = INTEGER}),@t31::@c16({type = VARCHAR}),@t31::@c17({type = INTEGER}),@t31::@c18({type = VARCHAR}),@t31::@c19({type = DECIMAL(12,2)}),@t27::@c0({type = INTEGER}),@t29::@c0({type = INTEGER}),@t29::@c1({type = INTEGER}),@t29::@c2({type = VARCHAR}),@t29::@c3({type = VARCHAR}),@t29::@c4({type = INTEGER}),@t29::@c5({type = INTEGER}),@t29::@c6({type = DECIMAL(12,2)}),@t29::@c7({type = VARCHAR}),@t29::@c8({type = VARCHAR}),@t29::@c9({type = VARCHAR}),@t29::@c10({type = VARCHAR}),@t29::@c11({type = INTEGER}),@t29::@c12({type = INTEGER}),@t29::@c13({type = DECIMAL(12,2)}),@t29::@c14({type = INTEGER}),@t29::@c15({type = INTEGER}),@t29::@c16({type = VARCHAR}),@t29::@c17({type = INTEGER}),@t29::@c18({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t30::@c0 : INTEGER
      duck.projection @t30::@c1 : INTEGER
      duck.projection @t30::@c2 : VARCHAR
      duck.projection @t30::@c3 : VARCHAR
      duck.projection @t30::@c4 : INTEGER
      duck.projection @t30::@c5 : INTEGER
      duck.projection @t30::@c6 : DECIMAL(12,2)
      duck.projection @t30::@c7 : VARCHAR
      duck.projection @t30::@c8 : VARCHAR
      duck.projection @t30::@c9 : VARCHAR
      duck.projection @t30::@c10 : VARCHAR
      duck.projection @t30::@c11 : INTEGER
      duck.projection @t30::@c12 : INTEGER
      duck.projection @t30::@c13 : DECIMAL(12,2)
      duck.projection @t30::@c14 : INTEGER
      duck.projection @t30::@c15 : INTEGER
      duck.projection @t30::@c16 : VARCHAR
      duck.projection @t30::@c17 : INTEGER
      duck.projection @t30::@c18 : VARCHAR
      duck.projection @t30::@c19 : DECIMAL(12,2)
      duck.aggregate #[0.0] : INTEGER
      tuples.return
    }
    %20 = dbq.fence %13, %19 computes : [@out::@s_acctbal({type = DECIMAL(12,2)}),@out::@s_name({type = VARCHAR}),@out::@n_name({type = VARCHAR}),@out::@p_partkey({type = INTEGER}),@out::@p_mfgr({type = VARCHAR}),@out::@s_address({type = VARCHAR}),@out::@s_phone({type = VARCHAR}),@out::@s_comment({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t31::@c6 : DECIMAL(12,2)
      duck.projection @t31::@c7 : VARCHAR
      duck.projection @t31::@c16 : VARCHAR
      duck.projection @t31::@c0 : INTEGER
      duck.projection @t31::@c3 : VARCHAR
      duck.projection @t31::@c8 : VARCHAR
      duck.projection @t31::@c9 : VARCHAR
      duck.projection @t31::@c10 : VARCHAR
      duck.filter (@t31::@c13 = @t31::@c19) : BOOLEAN
      tuples.return
    }
    dbq.result %20 [@out::@s_acctbal,@out::@s_name,@out::@n_name,@out::@p_partkey,@out::@p_mfgr,@out::@s_address,@out::@s_phone,@out::@s_comment] => ["s_acctbal", "s_name", "n_name", "p_partkey", "p_mfgr", "s_address", "s_phone", "s_comment"] {result_id = 0 : i32, workers = 8}
    return
  }
}
