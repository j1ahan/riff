module {
  dbq.table @customer {columns = {c_custkey = INTEGER, c_nationkey = INTEGER}}
  dbq.table @lineitem {columns = {l_discount = DECIMAL(12,2), l_extendedprice = DECIMAL(12,2), l_orderkey = INTEGER, l_suppkey = INTEGER}}
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER, n_regionkey = INTEGER}}
  dbq.table @orders {columns = {o_custkey = INTEGER, o_orderdate = DATE, o_orderkey = INTEGER}}
  dbq.table @region {columns = {r_name = VARCHAR, r_regionkey = INTEGER}}
  dbq.table @supplier {columns = {s_nationkey = INTEGER, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1500000.0 : f64, table_identifier = "customer", total_rows = 1500000.0 : f64} strategy = full columns: {c_custkey => @customer::@c_custkey({type = INTEGER}), c_nationkey => @customer::@c_nationkey({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(o_orderdate >= CAST('1994-01-01' AS DATE)) AND (o_orderdate < CAST('1995-01-01' AS DATE))"], rows = 3000000.0 : f64, table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER})}
    %2 = dbq.scan  {rows = 59986052.0 : f64, table_identifier = "lineitem", total_rows = 59986052.0 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL(12,2)}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL(12,2)}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_suppkey => @lineitem::@l_suppkey({type = INTEGER})}
    %3 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %4 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @nation::@n_name({type = VARCHAR}), n_nationkey => @nation::@n_nationkey({type = INTEGER}), n_regionkey => @nation::@n_regionkey({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["r_name = 'ASIA'"], rows = 1.0 : f64, table_identifier = "region", total_rows = 5.0 : f64} strategy = full columns: {r_name => @region::@r_name({type = VARCHAR}), r_regionkey => @region::@r_regionkey({type = INTEGER})}
    %6 = dbq.join inner %5, %4  on [@region::@r_regionkey] = [@nation::@n_regionkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5.0 : f64}
    %7 = dbq.join inner %6, %0  on [@nation::@n_nationkey] = [@customer::@c_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 288461.0 : f64}
    %8 = dbq.join inner %7, %1  on [@customer::@c_custkey] = [@orders::@o_custkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 581761.0 : f64}
    %9 = dbq.join inner %8, %2  on [@orders::@o_orderkey] = [@lineitem::@l_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1736151.0 : f64}
    %10 = dbq.join inner %3, %9  on [@supplier::@s_nationkey,@supplier::@s_suppkey] = [@customer::@c_nationkey,@lineitem::@l_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 1807926.0 : f64}
    %11 = dbq.aggregate %10 [] computes : [@out::@n_name({type = VARCHAR}),@out::@revenue({type = DECIMAL(38,4)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection n_name : VARCHAR
      duck.projection revenue : DECIMAL(38,4)
      duck.aggregate @nation::@n_name : VARCHAR
      duck.aggregate sum((@lineitem::@l_extendedprice * (CAST(1 AS DECIMAL(13,2)) - @lineitem::@l_discount))) : DECIMAL(38,4)
      tuples.return
    }
    dbq.result %11 [@out::@n_name,@out::@revenue] => ["n_name", "revenue"] {result_id = 0 : i32, workers = 8}
    return
  }
}
