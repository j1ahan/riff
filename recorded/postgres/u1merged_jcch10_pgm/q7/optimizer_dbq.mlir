module {
  dbq.table @customer {columns = {c_custkey = INTEGER, c_nationkey = INTEGER}}
  dbq.table @lineitem {columns = {l_discount = DECIMAL, l_extendedprice = DECIMAL, l_orderkey = INTEGER, l_shipdate = DATE, l_suppkey = INTEGER}}
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER}}
  dbq.table @orders {columns = {o_custkey = INTEGER, o_orderkey = INTEGER}}
  dbq.table @supplier {columns = {s_nationkey = INTEGER, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1499931.0 : f64, table_identifier = "customer", total_rows = 1499931.0 : f64, pg_access = "index", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_custkey)"} strategy = full columns: {c_custkey => @customer::@c_custkey({type = INTEGER}), c_nationkey => @customer::@c_nationkey({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(l_shipdate >= '1993-01-01') AND (l_shipdate <= '1994-12-31')"], rows = 19920852.0 : f64, table_identifier = "lineitem", total_rows = 59993836.0 : f64, pg_access = "seq", pg_indexes = "lineitem_pkey on (l_orderkey l_linenumber)"} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_shipdate => @lineitem::@l_shipdate({type = DATE}), l_suppkey => @lineitem::@l_suppkey({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(n_name = 'UNITED STATES') OR (n_name = 'MOROCCO')"], rows = 2.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64, pg_access = "seq", pg_indexes = "nation_pkey on (n_nationkey)"} strategy = full columns: {n_name => @n1::@n_name({type = VARCHAR}), n_nationkey => @n1::@n_nationkey({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(n_name = 'MOROCCO') OR (n_name = 'UNITED STATES')"], rows = 2.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64, pg_access = "seq", pg_indexes = "nation_pkey on (n_nationkey)"} strategy = full columns: {n_name => @n2::@n_name({type = VARCHAR}), n_nationkey => @n2::@n_nationkey({type = INTEGER})}
    %4 = dbq.scan  {rows = 15001499.0 : f64, table_identifier = "orders", total_rows = 15001499.0 : f64, pg_access = "index", pg_index = "orders_pkey", pg_indexes = "orders_pkey on (o_orderkey)"} strategy = full columns: {o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderkey => @orders::@o_orderkey({type = INTEGER})}
    %5 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64, pg_access = "seq", pg_indexes = "supplier_pkey on (s_suppkey)"} strategy = full columns: {s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %6 = dbq.join inner %2, %5  on [@n1::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8000.0 : f64, pg_method = "hash"}
    %7 = dbq.join inner %6, %1  on [@supplier::@s_suppkey] = [@lineitem::@l_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1593668.0 : f64, pg_method = "hash"}
    %8 = dbq.join inner %4, %7  on [@orders::@o_orderkey] = [@lineitem::@l_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1593668.0 : f64, pg_method = "nested_loop_memoize"}
    %9 = dbq.join inner %0, %8  on [@customer::@c_custkey] = [@orders::@o_custkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1593668.0 : f64, pg_method = "nested_loop_memoize"}
    %10 = dbq.join inner %3, %9  on [@n2::@n_nationkey] = [@customer::@c_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 66322.0 : f64, pg_method = "hash"}
    %11 = dbq.aggregate %10 [] computes : [@out::@supp_nation({type = VARCHAR}),@out::@cust_nation({type = VARCHAR}),@out::@l_year({type = DECIMAL}),@out::@revenue({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @n1::@n_name : VARCHAR
      duck.aggregate @n2::@n_name : VARCHAR
      duck.aggregate EXTRACT(year FROM @lineitem::@l_shipdate) : DECIMAL
      duck.aggregate sum((@lineitem::@l_extendedprice * ('1' - @lineitem::@l_discount))) : DECIMAL
      duck.filter ((@n1::@n_name = 'UNITED STATES') AND (@n2::@n_name = 'MOROCCO')) OR ((@n1::@n_name = 'MOROCCO') AND (@n2::@n_name = 'UNITED STATES')) : BOOLEAN
      tuples.return
    }
    dbq.result %11 [@out::@supp_nation,@out::@cust_nation,@out::@l_year,@out::@revenue] => ["supp_nation", "cust_nation", "l_year", "revenue"] {result_id = 0 : i32, workers = 2}
    return
  }
}
