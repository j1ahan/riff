module {
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER, n_regionkey = INTEGER}}
  dbq.table @part {columns = {p_mfgr = VARCHAR, p_partkey = INTEGER, p_size = INTEGER, p_type = VARCHAR}}
  dbq.table @partsupp {columns = {ps_partkey = INTEGER, ps_suppkey = INTEGER, ps_supplycost = DECIMAL}}
  dbq.table @region {columns = {r_name = VARCHAR, r_regionkey = INTEGER}}
  dbq.table @supplier {columns = {s_acctbal = DECIMAL, s_address = VARCHAR, s_comment = VARCHAR, s_name = VARCHAR, s_nationkey = INTEGER, s_phone = VARCHAR, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64, pg_access = "seq", pg_indexes = "nation_pkey on (n_nationkey)"} strategy = full columns: {n_name => @nation::@n_name({type = VARCHAR}), n_nationkey => @nation::@n_nationkey({type = INTEGER}), n_regionkey => @nation::@n_regionkey({type = INTEGER})}
    %1 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64, pg_access = "index", pg_index = "nation_pkey", pg_indexes = "nation_pkey on (n_nationkey)"} strategy = full columns: {n_nationkey => @nation_1::@n_nationkey({type = INTEGER}), n_regionkey => @nation_1::@n_regionkey({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(p_type LIKE '%BRASS') AND (p_size = 15)"], rows = 8134.0 : f64, table_identifier = "part", total_rows = 1999988.0 : f64, pg_access = "index", pg_index = "part_pkey", pg_indexes = "part_pkey on (p_partkey)"} strategy = full columns: {p_mfgr => @part::@p_mfgr({type = VARCHAR}), p_partkey => @part::@p_partkey({type = INTEGER}), p_size => @part::@p_size({type = INTEGER}), p_type => @part::@p_type({type = VARCHAR})}
    %3 = dbq.scan  {rows = 7999301.0 : f64, table_identifier = "partsupp", total_rows = 7999301.0 : f64, pg_access = "seq", pg_indexes = "partsupp_pkey on (ps_partkey ps_suppkey)"} strategy = full columns: {ps_partkey => @partsupp::@ps_partkey({type = INTEGER}), ps_suppkey => @partsupp::@ps_suppkey({type = INTEGER}), ps_supplycost => @partsupp::@ps_supplycost({type = DECIMAL})}
    %4 = dbq.scan  {rows = 7999301.0 : f64, table_identifier = "partsupp", total_rows = 7999301.0 : f64, pg_access = "index", pg_index = "partsupp_pkey", pg_indexes = "partsupp_pkey on (ps_partkey ps_suppkey)"} strategy = full columns: {ps_partkey => @partsupp_1::@ps_partkey({type = INTEGER}), ps_suppkey => @partsupp_1::@ps_suppkey({type = INTEGER}), ps_supplycost => @partsupp_1::@ps_supplycost({type = DECIMAL})}
    %5 = dbq.scan  {pushdown = ["r_name = 'EUROPE'"], rows = 1.0 : f64, table_identifier = "region", total_rows = 5.0 : f64, pg_access = "seq", pg_indexes = "region_pkey on (r_regionkey)"} strategy = full columns: {r_name => @region::@r_name({type = VARCHAR}), r_regionkey => @region::@r_regionkey({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["r_name = 'EUROPE'"], rows = 1.0 : f64, table_identifier = "region", total_rows = 5.0 : f64, pg_access = "seq", pg_indexes = "region_pkey on (r_regionkey)"} strategy = full columns: {r_name => @region_1::@r_name({type = VARCHAR}), r_regionkey => @region_1::@r_regionkey({type = INTEGER})}
    %7 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64, pg_access = "seq", pg_indexes = "supplier_pkey on (s_suppkey)"} strategy = full columns: {s_acctbal => @supplier::@s_acctbal({type = DECIMAL}), s_address => @supplier::@s_address({type = VARCHAR}), s_comment => @supplier::@s_comment({type = VARCHAR}), s_name => @supplier::@s_name({type = VARCHAR}), s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_phone => @supplier::@s_phone({type = VARCHAR}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %8 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64, pg_access = "index", pg_index = "supplier_pkey", pg_indexes = "supplier_pkey on (s_suppkey)"} strategy = full columns: {s_nationkey => @supplier_1::@s_nationkey({type = INTEGER}), s_suppkey => @supplier_1::@s_suppkey({type = INTEGER})}
    %9 = dbq.join inner %5, %0  on [@region::@r_regionkey] = [@nation::@n_regionkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5.0 : f64, pg_method = "hash"}
    %10 = dbq.join inner %9, %7  on [@nation::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 20000.0 : f64, pg_method = "hash"}
    %11 = dbq.join inner %10, %3  on [@supplier::@s_suppkey] = [@partsupp::@ps_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1588392.0 : f64, pg_method = "hash"}
    %12 = dbq.fence %2, %11 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %13 = dbq.join inner %8, %4  on [@supplier_1::@s_suppkey] = [@partsupp_1::@ps_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 18.0 : f64, pg_method = "nested_loop"}
    %14 = dbq.join inner %1, %13  on [@nation_1::@n_nationkey] = [@supplier_1::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 18.0 : f64, pg_method = "nested_loop"}
    %15 = dbq.join inner %14, %6  on [@nation_1::@n_regionkey] = [@region_1::@r_regionkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4.0 : f64, pg_method = "nested_loop"}
    %16 = dbq.fence %12, %15 computes : [@out::@s_acctbal({type = DECIMAL}),@out::@s_name({type = VARCHAR}),@out::@n_name({type = VARCHAR}),@out::@p_partkey({type = INTEGER}),@out::@p_mfgr({type = VARCHAR}),@out::@s_address({type = VARCHAR}),@out::@s_phone({type = VARCHAR}),@out::@s_comment({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @supplier::@s_acctbal : DECIMAL
      duck.projection @supplier::@s_name : VARCHAR
      duck.projection @nation::@n_name : VARCHAR
      duck.projection @part::@p_partkey : INTEGER
      duck.projection @part::@p_mfgr : VARCHAR
      duck.projection @supplier::@s_address : VARCHAR
      duck.projection @supplier::@s_phone : VARCHAR
      duck.projection @supplier::@s_comment : VARCHAR
      duck.join inner @part::@p_partkey = @partsupp::@ps_partkey : BOOLEAN
      duck.join inner @partsupp::@ps_supplycost = (SubPlan expr_1) : BOOLEAN
      duck.filter @partsupp_1::@ps_partkey = @part::@p_partkey : BOOLEAN
      tuples.return
    }
    dbq.result %16 [@out::@s_acctbal,@out::@s_name,@out::@n_name,@out::@p_partkey,@out::@p_mfgr,@out::@s_address,@out::@s_phone,@out::@s_comment] => ["s_acctbal", "s_name", "n_name", "p_partkey", "p_mfgr", "s_address", "s_phone", "s_comment"] {result_id = 0 : i32, workers = 2}
    return
  }
}
