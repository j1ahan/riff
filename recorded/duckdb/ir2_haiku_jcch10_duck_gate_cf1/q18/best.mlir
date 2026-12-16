module {
  dbq.table @customer {columns = {c_custkey = INTEGER, c_name = VARCHAR}}
  dbq.table @lineitem {columns = {l_orderkey = INTEGER, l_quantity = DECIMAL(12,2)}}
  dbq.table @orders {columns = {o_custkey = INTEGER, o_orderdate = DATE, o_orderkey = INTEGER, o_totalprice = DECIMAL(12,2)}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1500000.0 : f64, table_identifier = "customer", total_rows = 1500000.0 : f64} strategy = full columns: {c_custkey => @customer::@c_custkey({type = INTEGER}), c_name => @customer::@c_name({type = VARCHAR})}
    %1 = dbq.scan  {rows = 15000000.0 : f64, table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER}), o_totalprice => @orders::@o_totalprice({type = DECIMAL(12,2)})}
    %2 = dbq.scan  {rows = 60000000.0 : f64, table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_quantity => @lineitem::@l_quantity({type = DECIMAL(12,2)})}
    %3 = dbq.scan  {table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_orderkey => @lineitem_2::@l_orderkey({type = INTEGER}), l_quantity => @lineitem_2::@l_quantity({type = DECIMAL(12,2)})}
    %4 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %5 = dbq.fence %4, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %6 = dbq.fence %3 computes : [@t10::@c0({type = INTEGER}),@t11::@c0({type = INTEGER}),@t12::@c0({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection l_orderkey : INTEGER
      duck.filter (sum(l_quantity) > CAST(813 AS DECIMAL(38,2))) : BOOLEAN
      duck.aggregate @lineitem_2::@l_orderkey : INTEGER
      duck.aggregate sum(@lineitem_2::@l_quantity) : DECIMAL(38,2)
      duck.filter (@lineitem_2::@l_quantity <= CAST(100 AS DECIMAL(12,2))) : BOOLEAN
      tuples.return
    }
    %7 = dbq.fence %5, %6 computes : [@out::@c_name({type = VARCHAR}),@out::@c_custkey({type = INTEGER}),@out::@o_orderkey({type = INTEGER}),@out::@o_orderdate({type = DATE}),@out::@o_totalprice({type = DECIMAL(12,2)}),@out::@sum_l_quantity_({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection c_name : VARCHAR
      duck.projection c_custkey : INTEGER
      duck.projection o_orderkey : INTEGER
      duck.projection o_orderdate : DATE
      duck.projection o_totalprice : DECIMAL(12,2)
      duck.projection sum(l_quantity) : DECIMAL(38,2)
      duck.aggregate @customer::@c_name : VARCHAR
      duck.aggregate @customer::@c_custkey : INTEGER
      duck.aggregate @orders::@o_orderkey : INTEGER
      duck.aggregate @orders::@o_orderdate : DATE
      duck.aggregate @orders::@o_totalprice : DECIMAL(12,2)
      duck.aggregate sum(@lineitem::@l_quantity) : DECIMAL(38,2)
      duck.filter SUBQUERY : BOOLEAN
      duck.filter (@customer::@c_custkey = @orders::@o_custkey) : BOOLEAN
      duck.filter (@orders::@o_orderkey = @lineitem::@l_orderkey) : BOOLEAN
      duck.comparison_join mark (@orders::@o_orderkey = @t10::@c0) : BOOLEAN
      tuples.return
    }
    dbq.result %7 [@out::@c_name,@out::@c_custkey,@out::@o_orderkey,@out::@o_orderdate,@out::@o_totalprice,@out::@sum_l_quantity_] => ["c_name", "c_custkey", "o_orderkey", "o_orderdate", "o_totalprice", "sum_l_quantity_"] {result_id = 0 : i32, workers = 8}
    return
  }
}
