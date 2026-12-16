module {
  dbq.table @lineitem {columns = {l_discount = DECIMAL, l_extendedprice = DECIMAL, l_orderkey = INTEGER, l_partkey = INTEGER, l_quantity = DECIMAL, l_suppkey = INTEGER}}
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER}}
  dbq.table @orders {columns = {o_orderdate = DATE, o_orderkey = INTEGER}}
  dbq.table @part {columns = {p_name = VARCHAR, p_partkey = INTEGER}}
  dbq.table @partsupp {columns = {ps_partkey = INTEGER, ps_suppkey = INTEGER, ps_supplycost = DECIMAL}}
  dbq.table @supplier {columns = {s_nationkey = INTEGER, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 59993836.0 : f64, table_identifier = "lineitem", total_rows = 59993836.0 : f64, pg_access = "seq", pg_indexes = "lineitem_pkey on (l_orderkey l_linenumber)"} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_partkey => @lineitem::@l_partkey({type = INTEGER}), l_quantity => @lineitem::@l_quantity({type = DECIMAL}), l_suppkey => @lineitem::@l_suppkey({type = INTEGER})}
    %1 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64, pg_access = "seq", pg_indexes = "nation_pkey on (n_nationkey)"} strategy = full columns: {n_name => @nation::@n_name({type = VARCHAR}), n_nationkey => @nation::@n_nationkey({type = INTEGER})}
    %2 = dbq.scan  {rows = 15001499.0 : f64, table_identifier = "orders", total_rows = 15001499.0 : f64, pg_access = "index", pg_index = "orders_pkey", pg_indexes = "orders_pkey on (o_orderkey)"} strategy = full columns: {o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["p_name LIKE '%ny mined gold%'"], rows = 200.0 : f64, table_identifier = "part", total_rows = 1999972.0 : f64, pg_access = "seq", pg_indexes = "part_pkey on (p_partkey)"} strategy = full columns: {p_name => @part::@p_name({type = VARCHAR}), p_partkey => @part::@p_partkey({type = INTEGER})}
    %4 = dbq.scan  {rows = 7999067.0 : f64, table_identifier = "partsupp", total_rows = 7999067.0 : f64, pg_access = "index", pg_index = "partsupp_pkey", pg_indexes = "partsupp_pkey on (ps_partkey ps_suppkey)"} strategy = full columns: {ps_partkey => @partsupp::@ps_partkey({type = INTEGER}), ps_suppkey => @partsupp::@ps_suppkey({type = INTEGER}), ps_supplycost => @partsupp::@ps_supplycost({type = DECIMAL})}
    %5 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64, pg_access = "index", pg_index = "supplier_pkey", pg_indexes = "supplier_pkey on (s_suppkey)"} strategy = full columns: {s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %6 = dbq.join inner %3, %0  on [@part::@p_partkey] = [@lineitem::@l_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5999.0 : f64, pg_method = "hash"}
    %7 = dbq.join inner %5, %6  on [@supplier::@s_suppkey] = [@lineitem::@l_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5999.0 : f64, pg_method = "nested_loop"}
    %8 = dbq.join inner %4, %7  on [@partsupp::@ps_partkey,@partsupp::@ps_suppkey] = [@lineitem::@l_partkey,@lineitem::@l_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 2568.0 : f64, pg_method = "nested_loop"}
    %9 = dbq.join inner %2, %8  on [@orders::@o_orderkey] = [@lineitem::@l_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2568.0 : f64, pg_method = "nested_loop"}
    %10 = dbq.join inner %1, %9  on [@nation::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2568.0 : f64, pg_method = "hash"}
    %11 = dbq.aggregate %10 [] computes : [@out::@nation({type = VARCHAR}),@out::@o_year({type = DECIMAL}),@out::@sum_profit({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @nation::@n_name : VARCHAR
      duck.aggregate EXTRACT(year FROM @orders::@o_orderdate) : DECIMAL
      duck.aggregate sum(((@lineitem::@l_extendedprice * ('1' - @lineitem::@l_discount)) - (@partsupp::@ps_supplycost * @lineitem::@l_quantity))) : DECIMAL
      tuples.return
    }
    dbq.result %11 [@out::@nation,@out::@o_year,@out::@sum_profit] => ["nation", "o_year", "sum_profit"] {result_id = 0 : i32, workers = 2}
    return
  }
}
