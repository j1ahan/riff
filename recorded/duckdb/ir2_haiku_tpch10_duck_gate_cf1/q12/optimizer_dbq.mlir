module {
  dbq.table @lineitem {columns = {l_commitdate = DATE, l_orderkey = INTEGER, l_receiptdate = DATE, l_shipdate = DATE, l_shipmode = VARCHAR}}
  dbq.table @orders {columns = {o_orderkey = INTEGER, o_orderpriority = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {rows = 15000000.0 : f64, table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_orderkey => @orders::@o_orderkey({type = INTEGER}), o_orderpriority => @orders::@o_orderpriority({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["(l_shipmode IN ('MAIL', 'SHIP')) AND (l_commitdate < l_receiptdate) AND (l_shipdate < l_commitdate) AND (l_receiptdate >= CAST('1994-01-01' AS DATE)) AND (CAST(l_receiptdate AS TIMESTAMP) < ('1994-01-01'::DATE + '1 year'::INTERVAL))"], rows = 2399442.0 : f64, table_identifier = "lineitem", total_rows = 59986052.0 : f64} strategy = full columns: {l_commitdate => @lineitem::@l_commitdate({type = DATE}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_receiptdate => @lineitem::@l_receiptdate({type = DATE}), l_shipdate => @lineitem::@l_shipdate({type = DATE}), l_shipmode => @lineitem::@l_shipmode({type = VARCHAR})}
    %2 = dbq.join inner %1, %0  on [@lineitem::@l_orderkey] = [@orders::@o_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1790582.0 : f64}
    %3 = dbq.aggregate %2 [] computes : [@out::@l_shipmode({type = VARCHAR}),@out::@high_line_count({type = HUGEINT}),@out::@low_line_count({type = HUGEINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection l_shipmode : VARCHAR
      duck.projection high_line_count : HUGEINT
      duck.projection low_line_count : HUGEINT
      duck.aggregate @lineitem::@l_shipmode : VARCHAR
      duck.aggregate sum(CASE  WHEN (((@orders::@o_orderpriority = CAST('1-URGENT' AS VARCHAR)) OR (@orders::@o_orderpriority = CAST('2-HIGH' AS VARCHAR)))) THEN (CAST(1 AS INTEGER)) ELSE CAST(0 AS INTEGER) END) : HUGEINT
      duck.aggregate sum(CASE  WHEN (((@orders::@o_orderpriority != CAST('1-URGENT' AS VARCHAR)) AND (@orders::@o_orderpriority != CAST('2-HIGH' AS VARCHAR)))) THEN (CAST(1 AS INTEGER)) ELSE CAST(0 AS INTEGER) END) : HUGEINT
      tuples.return
    }
    dbq.result %3 [@out::@l_shipmode,@out::@high_line_count,@out::@low_line_count] => ["l_shipmode", "high_line_count", "low_line_count"] {result_id = 0 : i32, workers = 8}
    return
  }
}
