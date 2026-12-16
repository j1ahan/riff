module {
  dbq.table @customer {columns = {c_acctbal = DECIMAL, c_address = VARCHAR, c_comment = VARCHAR, c_custkey = INTEGER, c_name = VARCHAR, c_nationkey = INTEGER, c_phone = VARCHAR}}
  dbq.table @lineitem {columns = {l_discount = DECIMAL, l_extendedprice = DECIMAL, l_orderkey = INTEGER, l_returnflag = VARCHAR}}
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER}}
  dbq.table @orders {columns = {o_custkey = INTEGER, o_orderdate = DATE, o_orderkey = INTEGER}}
  func.func @main() {
    %2 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64, pg_access = "seq", pg_indexes = "nation_pkey on (n_nationkey)"} strategy = full columns: {n_name => @nation::@n_name({type = VARCHAR}), n_nationkey => @nation::@n_nationkey({type = INTEGER})}
    %0 = dbq.scan  {rows = 1499998.0 : f64, table_identifier = "customer", total_rows = 1499998.0 : f64, pg_access = "index", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_custkey)"} strategy = full columns: {c_acctbal => @customer::@c_acctbal({type = DECIMAL}), c_address => @customer::@c_address({type = VARCHAR}), c_comment => @customer::@c_comment({type = VARCHAR}), c_custkey => @customer::@c_custkey({type = INTEGER}), c_name => @customer::@c_name({type = VARCHAR}), c_nationkey => @customer::@c_nationkey({type = INTEGER}), c_phone => @customer::@c_phone({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["(o_orderdate >= '1993-10-01') AND (o_orderdate < '1994-01-01')"], rows = 564177.0 : f64, table_identifier = "orders", total_rows = 14999379.0 : f64, pg_access = "index", pg_index = "orders_pkey", pg_indexes = "orders_pkey on (o_orderkey)"} strategy = full columns: {o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER})}
    %1 = dbq.scan  {access_index = "lineitem_pkey", access = "index", pushdown = ["l_returnflag = 'R'"], rows = 14915333.0 : f64, table_identifier = "lineitem", total_rows = 59981232.0 : f64, pg_access = "seq", pg_indexes = "lineitem_pkey on (l_orderkey l_linenumber)"} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_returnflag => @lineitem::@l_returnflag({type = VARCHAR})}
    %4 = dbq.join inner %3, %1  on [@orders::@o_orderkey] = [@lineitem::@l_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "nested_loop", nulls_equal = [0 : i8], rows = 18438.0 : f64, pg_method = "nested_loop"}
    %5 = dbq.join inner %0, %4  on [@customer::@c_custkey] = [@orders::@o_custkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 18438.0 : f64, pg_method = "nested_loop"}
    %6 = dbq.join inner %2, %5  on [@nation::@n_nationkey] = [@customer::@c_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 18438.0 : f64, pg_method = "nested_loop_materialize"}
    %7 = dbq.aggregate %6 [] computes : [@out::@c_custkey({type = INTEGER}),@out::@c_name({type = VARCHAR}),@out::@revenue({type = DECIMAL}),@out::@c_acctbal({type = DECIMAL}),@out::@n_name({type = VARCHAR}),@out::@c_address({type = VARCHAR}),@out::@c_phone({type = VARCHAR}),@out::@c_comment({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @customer::@c_custkey : INTEGER
      duck.aggregate @customer::@c_name : VARCHAR
      duck.aggregate sum((@lineitem::@l_extendedprice * ('1' - @lineitem::@l_discount))) : DECIMAL
      duck.aggregate @customer::@c_acctbal : DECIMAL
      duck.aggregate @nation::@n_name : VARCHAR
      duck.aggregate @customer::@c_address : VARCHAR
      duck.aggregate @customer::@c_phone : VARCHAR
      duck.aggregate @customer::@c_comment : VARCHAR
      tuples.return
    }
    dbq.result %7 [@out::@c_custkey,@out::@c_name,@out::@revenue,@out::@c_acctbal,@out::@n_name,@out::@c_address,@out::@c_phone,@out::@c_comment] => ["c_custkey", "c_name", "revenue", "c_acctbal", "n_name", "c_address", "c_phone", "c_comment"] {result_id = 0 : i32, workers = 2}
    return
  }
}
