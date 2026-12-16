module {
  dbq.table @customer {columns = {c_custkey = INTEGER, c_nationkey = INTEGER}}
  dbq.table @lineitem {columns = {l_discount = DECIMAL, l_extendedprice = DECIMAL, l_orderkey = INTEGER, l_suppkey = INTEGER}}
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER, n_regionkey = INTEGER}}
  dbq.table @orders {columns = {o_custkey = INTEGER, o_orderdate = DATE, o_orderkey = INTEGER}}
  dbq.table @region {columns = {r_name = VARCHAR, r_regionkey = INTEGER}}
  dbq.table @supplier {columns = {s_nationkey = INTEGER, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1499931.0 : f64, table_identifier = "customer", total_rows = 1499931.0 : f64, pg_access = "seq", pg_indexes = "customer_pkey on (c_custkey)"} strategy = full columns: {c_custkey => @customer::@c_custkey({type = INTEGER}), c_nationkey => @customer::@c_nationkey({type = INTEGER})}
    %1 = dbq.scan  {rows = 59993836.0 : f64, table_identifier = "lineitem", total_rows = 59993836.0 : f64, pg_access = "seq", pg_indexes = "lineitem_pkey on (l_orderkey l_linenumber)"} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_suppkey => @lineitem::@l_suppkey({type = INTEGER})}
    %2 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64, pg_access = "seq", pg_indexes = "nation_pkey on (n_nationkey)"} strategy = full columns: {n_name => @nation::@n_name({type = VARCHAR}), n_nationkey => @nation::@n_nationkey({type = INTEGER}), n_regionkey => @nation::@n_regionkey({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(o_orderdate >= '1994-01-01') AND (o_orderdate < '1995-01-01')"], rows = 2273365.0 : f64, table_identifier = "orders", total_rows = 15001499.0 : f64, pg_access = "index", pg_index = "orders_pkey", pg_indexes = "orders_pkey on (o_orderkey)"} strategy = full columns: {o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["r_name = 'ASIA'"], rows = 1.0 : f64, table_identifier = "region", total_rows = 5.0 : f64, pg_access = "seq", pg_indexes = "region_pkey on (r_regionkey)"} strategy = full columns: {r_name => @region::@r_name({type = VARCHAR}), r_regionkey => @region::@r_regionkey({type = INTEGER})}
    %5 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64, pg_access = "seq", pg_indexes = "supplier_pkey on (s_suppkey)"} strategy = full columns: {s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %6 = dbq.join inner %4, %2  on [@region::@r_regionkey] = [@nation::@n_regionkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5.0 : f64, pg_method = "hash"}
    %7 = dbq.join inner %6, %5  on [@nation::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 20000.0 : f64, pg_method = "hash"}
    %8 = dbq.join inner %7, %1  on [@supplier::@s_suppkey] = [@lineitem::@l_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 11998767.0 : f64, pg_method = "hash"}
    %9 = dbq.join inner %3, %8  on [@orders::@o_orderkey] = [@lineitem::@l_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1818323.0 : f64, pg_method = "nested_loop_memoize"}
    %10 = dbq.join inner %0, %9  on [@customer::@c_custkey,@customer::@c_nationkey] = [@orders::@o_custkey,@nation::@n_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 294841.0 : f64, pg_method = "hash"}
    %11 = dbq.aggregate %10 [] computes : [@out::@n_name({type = VARCHAR}),@out::@revenue({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @nation::@n_name : VARCHAR
      duck.aggregate sum((@lineitem::@l_extendedprice * ('1' - @lineitem::@l_discount))) : DECIMAL
      tuples.return
    }
    dbq.result %11 [@out::@n_name,@out::@revenue] => ["n_name", "revenue"] {result_id = 0 : i32, workers = 2}
    return
  }
}
