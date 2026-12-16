module {
  dbq.table @lineitem {columns = {l_commitdate = DATE, l_orderkey = INTEGER, l_receiptdate = DATE, l_shipdate = DATE, l_shipmode = VARCHAR}}
  dbq.table @orders {columns = {o_orderkey = INTEGER, o_orderpriority = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(l_shipmode = ANY ('{MAIL,SHIP}')) AND (l_commitdate < l_receiptdate) AND (l_shipdate < l_commitdate) AND (l_receiptdate >= '1994-01-01') AND (l_receiptdate < '1995-01-01 00:00:00' without time zone)"], rows = 281485.0 : f64, table_identifier = "lineitem", total_rows = 59981232.0 : f64, pg_access = "seq", pg_indexes = "lineitem_pkey on (l_orderkey l_linenumber)"} strategy = full columns: {l_commitdate => @lineitem::@l_commitdate({type = DATE}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_receiptdate => @lineitem::@l_receiptdate({type = DATE}), l_shipdate => @lineitem::@l_shipdate({type = DATE}), l_shipmode => @lineitem::@l_shipmode({type = VARCHAR})}
    %1 = dbq.scan  {access_index = "orders_pkey", access = "index", rows = 14999379.0 : f64, table_identifier = "orders", total_rows = 14999379.0 : f64, pg_access = "seq", pg_indexes = "orders_pkey on (o_orderkey)"} strategy = full columns: {o_orderkey => @orders::@o_orderkey({type = INTEGER}), o_orderpriority => @orders::@o_orderpriority({type = VARCHAR})}
    %4 = dbq.join inner %0, %1  on [@lineitem::@l_orderkey] = [@orders::@o_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "nested_loop", nulls_equal = [0 : i8]}
    %3 = dbq.aggregate %4 [] computes : [@out::@l_shipmode({type = VARCHAR}),@out::@high_line_count({type = BIGINT}),@out::@low_line_count({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @lineitem::@l_shipmode : VARCHAR
      duck.aggregate sum(CASE WHEN ((@orders::@o_orderpriority = '1-URGENT') OR (@orders::@o_orderpriority = '2-HIGH')) THEN 1 ELSE 0 END) : BIGINT
      duck.aggregate sum(CASE WHEN ((@orders::@o_orderpriority <> '1-URGENT') AND (@orders::@o_orderpriority <> '2-HIGH')) THEN 1 ELSE 0 END) : BIGINT
      tuples.return
    }
    dbq.result %3 [@out::@l_shipmode,@out::@high_line_count,@out::@low_line_count] => ["l_shipmode", "high_line_count", "low_line_count"] {result_id = 0 : i32, workers = 2}
    return
  }
}
