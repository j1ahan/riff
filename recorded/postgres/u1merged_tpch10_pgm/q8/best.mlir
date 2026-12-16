module {
  dbq.table @customer {columns = {c_custkey = INTEGER, c_nationkey = INTEGER}}
  dbq.table @lineitem {columns = {l_discount = DECIMAL, l_extendedprice = DECIMAL, l_orderkey = INTEGER, l_partkey = INTEGER, l_suppkey = INTEGER}}
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER, n_regionkey = INTEGER}}
  dbq.table @orders {columns = {o_custkey = INTEGER, o_orderdate = DATE, o_orderkey = INTEGER}}
  dbq.table @part {columns = {p_partkey = INTEGER, p_type = VARCHAR}}
  dbq.table @region {columns = {r_name = VARCHAR, r_regionkey = INTEGER}}
  dbq.table @supplier {columns = {s_nationkey = INTEGER, s_suppkey = INTEGER}}
  func.func @main() {
    %3 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64, pg_access = "seq", pg_indexes = "nation_pkey on (n_nationkey)"} strategy = full columns: {n_name => @n2::@n_name({type = VARCHAR}), n_nationkey => @n2::@n_nationkey({type = INTEGER})}
    %7 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64, pg_access = "index", pg_index = "supplier_pkey", pg_indexes = "supplier_pkey on (s_suppkey)"} strategy = full columns: {s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["r_name = 'AMERICA'"], rows = 1.0 : f64, table_identifier = "region", total_rows = 5.0 : f64, pg_access = "seq", pg_indexes = "region_pkey on (r_regionkey)"} strategy = full columns: {r_name => @region::@r_name({type = VARCHAR}), r_regionkey => @region::@r_regionkey({type = INTEGER})}
    %2 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64, pg_access = "seq", pg_indexes = "nation_pkey on (n_nationkey)"} strategy = full columns: {n_nationkey => @n1::@n_nationkey({type = INTEGER}), n_regionkey => @n1::@n_regionkey({type = INTEGER})}
    %8 = dbq.join inner %6, %2  on [@region::@r_regionkey] = [@n1::@n_regionkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5.0 : f64, pg_method = "hash"}
    %0 = dbq.scan  {rows = 1499998.0 : f64, table_identifier = "customer", total_rows = 1499998.0 : f64, pg_access = "index", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_custkey)"} strategy = full columns: {c_custkey => @customer::@c_custkey({type = INTEGER}), c_nationkey => @customer::@c_nationkey({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["(o_orderdate >= '1995-01-01') AND (o_orderdate <= '1996-12-31')"], rows = 4577747.0 : f64, table_identifier = "orders", total_rows = 14999379.0 : f64, pg_access = "index", pg_index = "orders_pkey", pg_indexes = "orders_pkey on (o_orderkey)"} strategy = full columns: {o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["p_type = 'ECONOMY ANODIZED STEEL'"], rows = 13292.0 : f64, table_identifier = "part", total_rows = 1999988.0 : f64, pg_access = "seq", pg_indexes = "part_pkey on (p_partkey)"} strategy = full columns: {p_partkey => @part::@p_partkey({type = INTEGER}), p_type => @part::@p_type({type = VARCHAR})}
    %1 = dbq.scan  {rows = 59981232.0 : f64, table_identifier = "lineitem", total_rows = 59981232.0 : f64, pg_access = "seq", pg_indexes = "lineitem_pkey on (l_orderkey l_linenumber)"} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_partkey => @lineitem::@l_partkey({type = INTEGER}), l_suppkey => @lineitem::@l_suppkey({type = INTEGER})}
    %9 = dbq.join inner %5, %1  on [@part::@p_partkey] = [@lineitem::@l_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 398638.0 : f64, pg_method = "hash"}
    %10 = dbq.join inner %4, %9  on [@orders::@o_orderkey] = [@lineitem::@l_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 121663.0 : f64, pg_method = "nested_loop"}
    %11 = dbq.join inner %0, %10  on [@customer::@c_custkey] = [@orders::@o_custkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8], rows = 121663.0 : f64, pg_method = "nested_loop"}
    %12 = dbq.join inner %8, %11  on [@n1::@n_nationkey] = [@customer::@c_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 24333.0 : f64, pg_method = "hash"}
    %13 = dbq.join inner %7, %12  on [@supplier::@s_suppkey] = [@lineitem::@l_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 24153.0 : f64, pg_method = "nested_loop"}
    %14 = dbq.join inner %3, %13  on [@n2::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 24153.0 : f64, pg_method = "hash"}
    %15 = dbq.aggregate %14 [] computes : [@out::@o_year({type = DECIMAL}),@out::@mkt_share({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate EXTRACT(year FROM @orders::@o_orderdate) : DECIMAL
      duck.aggregate sum(CASE WHEN (@n2::@n_name = 'BRAZIL') THEN (@lineitem::@l_extendedprice * ('1' - @lineitem::@l_discount)) ELSE '0' END) / sum((@lineitem::@l_extendedprice * ('1' - @lineitem::@l_discount))) : DECIMAL
      tuples.return
    }
    dbq.result %15 [@out::@o_year,@out::@mkt_share] => ["o_year", "mkt_share"] {result_id = 0 : i32, workers = 2}
    return
  }
}
