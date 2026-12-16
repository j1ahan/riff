module {
  dbq.table @lineitem {columns = {l_commitdate = DATE, l_orderkey = INTEGER, l_receiptdate = DATE}}
  dbq.table @orders {columns = {o_orderdate = DATE, o_orderkey = INTEGER, o_orderpriority = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["l_receiptdate > l_commitdate"], table_identifier = "lineitem", total_rows = 59986052.0 : f64} strategy = full columns: {l_commitdate => @__correlated_sq_1::@l_commitdate({type = DATE}), l_orderkey => @__correlated_sq_1::@l_orderkey({type = INTEGER}), l_receiptdate => @__correlated_sq_1::@l_receiptdate({type = DATE})}
    %1 = dbq.scan  {pushdown = ["(o_orderdate >= Date32('1993-07-01')) AND (o_orderdate < Date32('1993-10-01'))"], table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER}), o_orderpriority => @orders::@o_orderpriority({type = VARCHAR})}
    %2 = dbq.fence %1, %0 computes : [@out::@o_orderpriority({type = VARCHAR}),@out::@order_count({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: orders.o_orderpriority ASC NULLS LAST : VARCHAR
      duck.projection orders.o_orderpriority : VARCHAR
      duck.projection count(Int64(1)) AS count(*) AS order_count : BIGINT
      duck.aggregate @orders::@o_orderpriority : VARCHAR
      duck.aggregate count(Int64(1)) : BIGINT
      duck.projection @orders::@o_orderpriority : VARCHAR
      duck.join leftsemi LeftSemi Join: orders.o_orderkey = __correlated_sq_1.l_orderkey : VARCHAR
      tuples.return
    }
    dbq.result %2 [@out::@o_orderpriority,@out::@order_count] => ["o_orderpriority", "order_count"] {result_id = 0 : i32, workers = 8}
    return
  }
}
