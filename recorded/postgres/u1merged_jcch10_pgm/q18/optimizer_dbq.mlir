module {
  dbq.table @customer {columns = {c_custkey = INTEGER, c_name = VARCHAR}}
  dbq.table @lineitem {columns = {l_orderkey = INTEGER, l_quantity = DECIMAL}}
  dbq.table @orders {columns = {o_custkey = INTEGER, o_orderdate = DATE, o_orderkey = INTEGER, o_totalprice = DECIMAL}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1499931.0 : f64, table_identifier = "customer", total_rows = 1499931.0 : f64, pg_access = "index", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_custkey)"} strategy = full columns: {c_custkey => @customer::@c_custkey({type = INTEGER}), c_name => @customer::@c_name({type = VARCHAR})}
    %1 = dbq.scan  {rows = 59993836.0 : f64, table_identifier = "lineitem", total_rows = 59993836.0 : f64, pg_access = "index", pg_index = "lineitem_pkey", pg_indexes = "lineitem_pkey on (l_orderkey l_linenumber)"} strategy = full columns: {l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_quantity => @lineitem::@l_quantity({type = DECIMAL})}
    %2 = dbq.scan  {pushdown = ["l_quantity <= '100'"], rows = 59993836.0 : f64, table_identifier = "lineitem", total_rows = 59993836.0 : f64, pg_access = "seq", pg_indexes = "lineitem_pkey on (l_orderkey l_linenumber)"} strategy = full columns: {l_orderkey => @lineitem_1::@l_orderkey({type = INTEGER}), l_quantity => @lineitem_1::@l_quantity({type = DECIMAL})}
    %3 = dbq.scan  {rows = 15001499.0 : f64, table_identifier = "orders", total_rows = 15001499.0 : f64, pg_access = "index", pg_index = "orders_pkey", pg_indexes = "orders_pkey on (o_orderkey)"} strategy = full columns: {o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER}), o_totalprice => @orders::@o_totalprice({type = DECIMAL})}
    %4 = dbq.fence %2 computes : [@t4::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @lineitem_1::@l_orderkey : INTEGER
      duck.having sum@lineitem_1::@l_quantity > '813' : BOOLEAN
      tuples.return
    } attributes {rows = 27327.0 : f64}
    %5 = dbq.join inner %3, %4  on [@orders::@o_orderkey] = [@t4::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 27327.0 : f64, pg_method = "nested_loop"}
    %6 = dbq.join inner %0, %5  on [@customer::@c_custkey] = [@orders::@o_custkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 27327.0 : f64, pg_method = "nested_loop"}
    %7 = dbq.join inner %1, %6  on [@lineitem::@l_orderkey] = [@orders::@o_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 109286.0 : f64, pg_method = "nested_loop"}
    %8 = dbq.aggregate %7 [] computes : [@out::@c_name({type = VARCHAR}),@out::@c_custkey({type = INTEGER}),@out::@o_orderkey({type = INTEGER}),@out::@o_orderdate({type = DATE}),@out::@o_totalprice({type = DECIMAL}),@out::@sum({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @customer::@c_name : VARCHAR
      duck.aggregate @customer::@c_custkey : INTEGER
      duck.aggregate @orders::@o_orderkey : INTEGER
      duck.aggregate @orders::@o_orderdate : DATE
      duck.aggregate @orders::@o_totalprice : DECIMAL
      duck.aggregate sum@lineitem::@l_quantity : DECIMAL
      tuples.return
    }
    dbq.result %8 [@out::@c_name,@out::@c_custkey,@out::@o_orderkey,@out::@o_orderdate,@out::@o_totalprice,@out::@sum] => ["c_name", "c_custkey", "o_orderkey", "o_orderdate", "o_totalprice", "sum"] {result_id = 0 : i32, workers = 2}
    return
  }
}
