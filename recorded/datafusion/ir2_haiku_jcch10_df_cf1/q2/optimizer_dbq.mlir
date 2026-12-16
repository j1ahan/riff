module {
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER, n_regionkey = INTEGER}}
  dbq.table @part {columns = {p_mfgr = VARCHAR, p_partkey = INTEGER, p_size = INTEGER, p_type = VARCHAR}}
  dbq.table @partsupp {columns = {ps_partkey = INTEGER, ps_suppkey = INTEGER, ps_supplycost = DECIMAL}}
  dbq.table @region {columns = {r_name = VARCHAR, r_regionkey = INTEGER}}
  dbq.table @supplier {columns = {s_acctbal = DECIMAL, s_address = VARCHAR, s_comment = VARCHAR, s_name = VARCHAR, s_nationkey = INTEGER, s_phone = VARCHAR, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @nation::@n_name({type = VARCHAR}), n_nationkey => @nation::@n_nationkey({type = INTEGER}), n_regionkey => @nation::@n_regionkey({type = INTEGER})}
    %1 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_nationkey => @nation_2::@n_nationkey({type = INTEGER}), n_regionkey => @nation_2::@n_regionkey({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(p_size = Int32(1)) AND (p_type LIKE Utf8('% MINED GOLD'))"], rows = 400000.0 : f64, table_identifier = "part", total_rows = 2000000.0 : f64} strategy = full columns: {p_mfgr => @part::@p_mfgr({type = VARCHAR}), p_partkey => @part::@p_partkey({type = INTEGER}), p_size => @part::@p_size({type = INTEGER}), p_type => @part::@p_type({type = VARCHAR})}
    %3 = dbq.scan  {rows = 8000000.0 : f64, table_identifier = "partsupp", total_rows = 8000000.0 : f64} strategy = full columns: {ps_partkey => @partsupp::@ps_partkey({type = INTEGER}), ps_suppkey => @partsupp::@ps_suppkey({type = INTEGER}), ps_supplycost => @partsupp::@ps_supplycost({type = DECIMAL})}
    %4 = dbq.scan  {rows = 8000000.0 : f64, table_identifier = "partsupp", total_rows = 8000000.0 : f64} strategy = full columns: {ps_partkey => @partsupp_2::@ps_partkey({type = INTEGER}), ps_suppkey => @partsupp_2::@ps_suppkey({type = INTEGER}), ps_supplycost => @partsupp_2::@ps_supplycost({type = DECIMAL})}
    %5 = dbq.scan  {pushdown = ["r_name = Utf8('AMERICA')"], rows = 1.0 : f64, table_identifier = "region", total_rows = 5.0 : f64} strategy = full columns: {r_name => @region::@r_name({type = VARCHAR}), r_regionkey => @region::@r_regionkey({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["r_name = Utf8('AMERICA')"], rows = 1.0 : f64, table_identifier = "region", total_rows = 5.0 : f64} strategy = full columns: {r_name => @region_2::@r_name({type = VARCHAR}), r_regionkey => @region_2::@r_regionkey({type = INTEGER})}
    %7 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_acctbal => @supplier::@s_acctbal({type = DECIMAL}), s_address => @supplier::@s_address({type = VARCHAR}), s_comment => @supplier::@s_comment({type = VARCHAR}), s_name => @supplier::@s_name({type = VARCHAR}), s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_phone => @supplier::@s_phone({type = VARCHAR}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %8 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_nationkey => @supplier_2::@s_nationkey({type = INTEGER}), s_suppkey => @supplier_2::@s_suppkey({type = INTEGER})}
    %9 = dbq.join inner %8, %4  on [@supplier_2::@s_suppkey] = [@partsupp_2::@ps_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8000000.0 : f64}
    %10 = dbq.join inner %1, %9  on [@nation_2::@n_nationkey] = [@supplier_2::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8000000.0 : f64}
    %11 = dbq.join inner %6, %10  on [@region_2::@r_regionkey] = [@nation_2::@n_regionkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1600000.0 : f64}
    %12 = dbq.fence %11 computes : [@t9::@c0({type = DECIMAL}),@t9::@c1({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_1 : VARCHAR
      duck.projection min(partsupp.ps_supplycost) : DECIMAL
      duck.projection partsupp.ps_partkey : INTEGER
      duck.aggregate @partsupp_2::@ps_partkey : INTEGER
      duck.aggregate min(@partsupp_2::@ps_supplycost) : DECIMAL
      duck.projection @partsupp_2::@ps_partkey : INTEGER
      duck.projection @partsupp_2::@ps_supplycost : DECIMAL
      tuples.return
    } attributes {rows = 1600000.0 : f64}
    %13 = dbq.join inner %2, %3  on [@part::@p_partkey] = [@partsupp::@ps_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1600000.0 : f64}
    %14 = dbq.join inner %7, %13  on [@supplier::@s_suppkey] = [@partsupp::@ps_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1600000.0 : f64}
    %15 = dbq.join inner %0, %14  on [@nation::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1600000.0 : f64}
    %16 = dbq.join inner %5, %15  on [@region::@r_regionkey] = [@nation::@n_regionkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 320000.0 : f64}
    %17 = dbq.join inner %16, %12  on [@part::@p_partkey,@partsupp::@ps_supplycost] = [@t9::@c1,@t9::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8]}
    %18 = dbq.aggregate %17 [] computes : [@out::@s_acctbal({type = DECIMAL}),@out::@s_name({type = VARCHAR}),@out::@n_name({type = VARCHAR}),@out::@p_partkey({type = INTEGER}),@out::@p_mfgr({type = VARCHAR}),@out::@s_address({type = VARCHAR}),@out::@s_phone({type = VARCHAR}),@out::@s_comment({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: supplier.s_acctbal DESC NULLS FIRST, nation.n_name ASC NULLS LAST, supplier.s_name ASC NULLS LAST, part.p_partkey ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection @supplier::@s_acctbal : DECIMAL
      duck.projection @supplier::@s_name : VARCHAR
      duck.projection @nation::@n_name : VARCHAR
      duck.projection @part::@p_partkey : INTEGER
      duck.projection @part::@p_mfgr : VARCHAR
      duck.projection @supplier::@s_address : VARCHAR
      duck.projection @supplier::@s_phone : VARCHAR
      duck.projection @supplier::@s_comment : VARCHAR
      tuples.return
    }
    dbq.result %18 [@out::@s_acctbal,@out::@s_name,@out::@n_name,@out::@p_partkey,@out::@p_mfgr,@out::@s_address,@out::@s_phone,@out::@s_comment] => ["s_acctbal", "s_name", "n_name", "p_partkey", "p_mfgr", "s_address", "s_phone", "s_comment"] {result_id = 0 : i32, workers = 8}
    return
  }
}
