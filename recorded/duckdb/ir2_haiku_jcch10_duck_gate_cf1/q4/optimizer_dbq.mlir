module {
  dbq.table @lineitem {columns = {l_comment = VARCHAR, l_commitdate = DATE, l_discount = DECIMAL(12,2), l_extendedprice = DECIMAL(12,2), l_linenumber = INTEGER, l_linestatus = VARCHAR, l_orderkey = INTEGER, l_partkey = INTEGER, l_quantity = DECIMAL(12,2), l_receiptdate = DATE, l_returnflag = VARCHAR, l_shipdate = DATE, l_shipinstruct = VARCHAR, l_shipmode = VARCHAR, l_suppkey = INTEGER, l_tax = DECIMAL(12,2)}}
  dbq.table @orders {columns = {o_orderdate = DATE, o_orderkey = INTEGER, o_orderpriority = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {rows = 3000000.0 : f64, table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER}), o_orderpriority => @orders::@o_orderpriority({type = VARCHAR})}
    %1 = dbq.scan  {rows = 60000000.0 : f64, table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_comment => @lineitem::@l_comment({type = VARCHAR}), l_commitdate => @lineitem::@l_commitdate({type = DATE}), l_discount => @lineitem::@l_discount({type = DECIMAL(12,2)}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL(12,2)}), l_linenumber => @lineitem::@l_linenumber({type = INTEGER}), l_linestatus => @lineitem::@l_linestatus({type = VARCHAR}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_partkey => @lineitem::@l_partkey({type = INTEGER}), l_quantity => @lineitem::@l_quantity({type = DECIMAL(12,2)}), l_receiptdate => @lineitem::@l_receiptdate({type = DATE}), l_returnflag => @lineitem::@l_returnflag({type = VARCHAR}), l_shipdate => @lineitem::@l_shipdate({type = DATE}), l_shipinstruct => @lineitem::@l_shipinstruct({type = VARCHAR}), l_shipmode => @lineitem::@l_shipmode({type = VARCHAR}), l_suppkey => @lineitem::@l_suppkey({type = INTEGER}), l_tax => @lineitem::@l_tax({type = DECIMAL(12,2)})}
    %2 = dbq.fence %0, %1 computes : [@out::@o_orderpriority({type = VARCHAR}),@out::@order_count({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection o_orderpriority : VARCHAR
      duck.projection order_count : BIGINT
      duck.aggregate @orders::@o_orderpriority : VARCHAR
      duck.aggregate count_star() : BIGINT
      duck.filter SUBQUERY : BOOLEAN
      duck.comparison_join mark (@orders::@o_orderkey IS NOT DISTINCT FROM o_orderkey) : BOOLEAN
      duck.filter (@orders::@o_orderdate >= CAST('1994-05-01' AS DATE)) : BOOLEAN
      duck.filter (@orders::@o_orderdate < CAST('1994-08-01' AS DATE)) : BOOLEAN
      duck.projection @lineitem::@l_orderkey : INTEGER
      duck.projection @lineitem::@l_partkey : INTEGER
      duck.projection @lineitem::@l_suppkey : INTEGER
      duck.projection @lineitem::@l_linenumber : INTEGER
      duck.projection @lineitem::@l_quantity : DECIMAL(12,2)
      duck.projection @lineitem::@l_extendedprice : DECIMAL(12,2)
      duck.projection @lineitem::@l_discount : DECIMAL(12,2)
      duck.projection @lineitem::@l_tax : DECIMAL(12,2)
      duck.projection @lineitem::@l_returnflag : VARCHAR
      duck.projection @lineitem::@l_linestatus : VARCHAR
      duck.projection @lineitem::@l_shipdate : DATE
      duck.projection @lineitem::@l_commitdate : DATE
      duck.projection @lineitem::@l_receiptdate : DATE
      duck.projection @lineitem::@l_shipinstruct : VARCHAR
      duck.projection @lineitem::@l_shipmode : VARCHAR
      duck.projection @lineitem::@l_comment : VARCHAR
      duck.projection @lineitem::@l_orderkey : INTEGER
      duck.filter (@lineitem::@l_orderkey IS NOT NULL) : BOOLEAN
      duck.filter (@lineitem::@l_commitdate < @lineitem::@l_receiptdate) : BOOLEAN
      tuples.return
    }
    dbq.result %2 [@out::@o_orderpriority,@out::@order_count] => ["o_orderpriority", "order_count"] {result_id = 0 : i32, workers = 8}
    return
  }
}
