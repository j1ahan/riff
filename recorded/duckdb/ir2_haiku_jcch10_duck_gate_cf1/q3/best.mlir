module {
  dbq.table @customer {columns = {c_custkey = INTEGER, c_mktsegment = VARCHAR}}
  dbq.table @lineitem {columns = {l_discount = DECIMAL(12,2), l_extendedprice = DECIMAL(12,2), l_orderkey = INTEGER, l_shipdate = DATE}}
  dbq.table @orders {columns = {o_custkey = INTEGER, o_orderdate = DATE, o_orderkey = INTEGER, o_shippriority = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 375000.0 : f64, table_identifier = "customer", total_rows = 1500000.0 : f64} strategy = full columns: {c_custkey => @customer::@c_custkey({type = INTEGER}), c_mktsegment => @customer::@c_mktsegment({type = VARCHAR})}
    %1 = dbq.scan  {rows = 3000000.0 : f64, table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER}), o_shippriority => @orders::@o_shippriority({type = INTEGER})}
    %2 = dbq.scan  {rows = 12000000.0 : f64, table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL(12,2)}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL(12,2)}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_shipdate => @lineitem::@l_shipdate({type = DATE})}
    %3 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %4 = dbq.fence %3, %2 computes : [@out::@l_orderkey({type = INTEGER}),@out::@revenue({type = DECIMAL(38,4)}),@out::@o_orderdate({type = DATE}),@out::@o_shippriority({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection l_orderkey : INTEGER
      duck.projection revenue : DECIMAL(38,4)
      duck.projection o_orderdate : DATE
      duck.projection o_shippriority : INTEGER
      duck.aggregate @lineitem::@l_orderkey : INTEGER
      duck.aggregate @orders::@o_orderdate : DATE
      duck.aggregate @orders::@o_shippriority : INTEGER
      duck.aggregate sum((@lineitem::@l_extendedprice * (CAST(1 AS DECIMAL(13,2)) - @lineitem::@l_discount))) : DECIMAL(38,4)
      duck.filter (@customer::@c_mktsegment = CAST('MACHINERY' AS VARCHAR)) : BOOLEAN
      duck.filter (@customer::@c_custkey = @orders::@o_custkey) : BOOLEAN
      duck.filter (@lineitem::@l_orderkey = @orders::@o_orderkey) : BOOLEAN
      duck.filter (@orders::@o_orderdate < CAST('1993-05-29' AS DATE)) : BOOLEAN
      duck.filter (@lineitem::@l_shipdate > CAST('1993-05-29' AS DATE)) : BOOLEAN
      tuples.return
    }
    dbq.result %4 [@out::@l_orderkey,@out::@revenue,@out::@o_orderdate,@out::@o_shippriority] => ["l_orderkey", "revenue", "o_orderdate", "o_shippriority"] {result_id = 0 : i32, workers = 8}
    return
  }
}
