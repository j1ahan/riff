module {
  dbq.table @lineitem {columns = {l_commitdate = DATE, l_orderkey = INTEGER, l_receiptdate = DATE, l_shipdate = DATE, l_shipmode = VARCHAR}}
  dbq.table @orders {columns = {o_orderkey = INTEGER, o_orderpriority = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(l_shipmode = Utf8('RAIL') OR l_shipmode = Utf8('REG AIR')) AND (l_receiptdate > l_commitdate) AND (l_shipdate < l_commitdate) AND (l_receiptdate >= Date32('1994-01-01')) AND (l_receiptdate < Date32('1995-01-01'))"], rows = 12000000.0 : f64, table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_commitdate => @lineitem::@l_commitdate({type = DATE}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_receiptdate => @lineitem::@l_receiptdate({type = DATE}), l_shipdate => @lineitem::@l_shipdate({type = DATE}), l_shipmode => @lineitem::@l_shipmode({type = VARCHAR})}
    %1 = dbq.scan  {rows = 15000000.0 : f64, table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_orderkey => @orders::@o_orderkey({type = INTEGER}), o_orderpriority => @orders::@o_orderpriority({type = VARCHAR})}
    %2 = dbq.join inner %0, %1  on [@lineitem::@l_orderkey] = [@orders::@o_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12000000.0 : f64}
    %3 = dbq.aggregate %2 [] computes : [@out::@l_shipmode({type = VARCHAR}),@out::@high_line_count({type = BIGINT}),@out::@low_line_count({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: lineitem.l_shipmode ASC NULLS LAST : VARCHAR
      duck.projection lineitem.l_shipmode : VARCHAR
      duck.projection sum(CASE WHEN orders.o_orderpriority = Utf8('1-URGENT') OR orders.o_orderpriority = Utf8('2-HIGH') THEN Int64(1) ELSE Int64(0) END) AS high_line_count : BIGINT
      duck.projection sum(CASE WHEN orders.o_orderpriority != Utf8('1-URGENT') AND orders.o_orderpriority != Utf8('2-HIGH') THEN Int64(1) ELSE Int64(0) END) AS low_line_count : BIGINT
      duck.aggregate @lineitem::@l_shipmode : VARCHAR
      duck.aggregate sum(CASE WHEN @orders::@o_orderpriority = Utf8('1-URGENT') OR @orders::@o_orderpriority = Utf8('2-HIGH') THEN Int64(1) ELSE Int64(0) END) : BIGINT
      duck.aggregate sum(CASE WHEN @orders::@o_orderpriority != Utf8('1-URGENT') AND @orders::@o_orderpriority != Utf8('2-HIGH') THEN Int64(1) ELSE Int64(0) END) : BIGINT
      duck.projection @orders::@o_orderpriority : VARCHAR
      duck.projection @lineitem::@l_shipmode : VARCHAR
      tuples.return
    }
    dbq.result %3 [@out::@l_shipmode,@out::@high_line_count,@out::@low_line_count] => ["l_shipmode", "high_line_count", "low_line_count"] {result_id = 0 : i32, workers = 8}
    return
  }
}
