module {
  dbq.table @lineitem {columns = {l_discount = DECIMAL, l_quantity = DECIMAL, l_shipdate = DATE}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(l_shipdate >= '1994-01-01') AND (l_shipdate < '1995-01-01') AND (l_discount >= 0.05) AND (l_discount <= 0.07) AND (l_quantity < '24')"], rows = 1143845.0 : f64, table_identifier = "lineitem", total_rows = 59981232.0 : f64, pg_access = "seq", pg_indexes = "lineitem_pkey on (l_orderkey l_linenumber)"} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL}), l_quantity => @lineitem::@l_quantity({type = DECIMAL}), l_shipdate => @lineitem::@l_shipdate({type = DATE})}
    %1 = dbq.aggregate %0 [] computes : [@out::@revenue({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate sum((l_extendedprice * l_discount)) : DECIMAL
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %1 [@out::@revenue] => ["revenue"] {result_id = 0 : i32, workers = 2}
    return
  }
}
