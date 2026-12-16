module {
  dbq.table @customer {columns = {c_custkey = INTEGER, c_mktsegment = VARCHAR}}
  dbq.table @lineitem {columns = {l_discount = DECIMAL, l_extendedprice = DECIMAL, l_orderkey = INTEGER, l_shipdate = DATE}}
  dbq.table @orders {columns = {o_custkey = INTEGER, o_orderdate = DATE, o_orderkey = INTEGER, o_shippriority = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["c_mktsegment = 'BUILDING'"], rows = 305900.0 : f64, table_identifier = "customer", total_rows = 1499998.0 : f64, pg_access = "index", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_custkey)"} strategy = full columns: {c_custkey => @customer::@c_custkey({type = INTEGER}), c_mktsegment => @customer::@c_mktsegment({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["l_shipdate > '1995-03-15'"], rows = 32289588.0 : f64, table_identifier = "lineitem", total_rows = 59981232.0 : f64, pg_access = "seq", pg_indexes = "lineitem_pkey on (l_orderkey l_linenumber)"} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_shipdate => @lineitem::@l_shipdate({type = DATE})}
    %2 = dbq.scan  {pushdown = ["o_orderdate < '1995-03-15'"], rows = 7283788.0 : f64, table_identifier = "orders", total_rows = 14999379.0 : f64, pg_access = "index", pg_index = "orders_pkey", pg_indexes = "orders_pkey on (o_orderkey)"} strategy = full columns: {o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER}), o_shippriority => @orders::@o_shippriority({type = INTEGER})}
    %3 = dbq.join inner %2, %1  on [@orders::@o_orderkey] = [@lineitem::@l_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 238048.0 : f64, pg_method = "nested_loop"}
    %4 = dbq.join inner %0, %3  on [@customer::@c_custkey] = [@orders::@o_custkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 48546.0 : f64, pg_method = "nested_loop"}
    %5 = dbq.aggregate %4 [] computes : [@out::@l_orderkey({type = INTEGER}),@out::@revenue({type = DECIMAL}),@out::@o_orderdate({type = DATE}),@out::@o_shippriority({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @lineitem::@l_orderkey : INTEGER
      duck.aggregate sum((@lineitem::@l_extendedprice * ('1' - @lineitem::@l_discount))) : DECIMAL
      duck.aggregate @orders::@o_orderdate : DATE
      duck.aggregate @orders::@o_shippriority : INTEGER
      tuples.return
    }
    dbq.result %5 [@out::@l_orderkey,@out::@revenue,@out::@o_orderdate,@out::@o_shippriority] => ["l_orderkey", "revenue", "o_orderdate", "o_shippriority"] {result_id = 0 : i32, workers = 2}
    return
  }
}
