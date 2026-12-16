module {
  dbq.table @lineitem {columns = {l_commitdate = DATE, l_orderkey = INTEGER, l_receiptdate = DATE}}
  dbq.table @orders {columns = {o_orderdate = DATE, o_orderkey = INTEGER, o_orderpriority = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["l_commitdate < l_receiptdate"], rows = 19997945.0 : f64, table_identifier = "lineitem", total_rows = 59993836.0 : f64, pg_access = "index", pg_index = "lineitem_pkey", pg_indexes = "lineitem_pkey on (l_orderkey l_linenumber)"} strategy = full columns: {l_commitdate => @lineitem::@l_commitdate({type = DATE}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_receiptdate => @lineitem::@l_receiptdate({type = DATE})}
    %1 = dbq.scan  {pushdown = ["(o_orderdate >= '1994-05-01') AND (o_orderdate < '1994-08-01')"], rows = 1672723.0 : f64, table_identifier = "orders", total_rows = 15001499.0 : f64, pg_access = "seq", pg_indexes = "orders_pkey on (o_orderkey)"} strategy = full columns: {o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER}), o_orderpriority => @orders::@o_orderpriority({type = VARCHAR})}
    %2 = dbq.fence %1, %0 computes : [@out::@o_orderpriority({type = VARCHAR}),@out::@order_count({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @orders::@o_orderpriority : VARCHAR
      duck.aggregate count(*) : BIGINT
      duck.join semi @orders::@o_orderkey = @lineitem::@l_orderkey : BOOLEAN
      tuples.return
    } attributes {pg_method = "nested_loop", pg_build = "right"}
    dbq.result %2 [@out::@o_orderpriority,@out::@order_count] => ["o_orderpriority", "order_count"] {result_id = 0 : i32, workers = 2}
    return
  }
}
