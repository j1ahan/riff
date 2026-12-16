module {
  dbq.table @lineitem {columns = {l_discount = DECIMAL, l_extendedprice = DECIMAL, l_quantity = DECIMAL, l_shipdate = DATE}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(l_shipdate >= Date32('1994-01-01')) AND (l_shipdate < Date32('1995-01-01')) AND (l_discount >= Decimal128(Some(2),12,2)) AND (l_discount <= Decimal128(Some(4),12,2)) AND (l_quantity < Decimal128(Some(10000),12,2))"], table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL}), l_quantity => @lineitem::@l_quantity({type = DECIMAL}), l_shipdate => @lineitem::@l_shipdate({type = DATE})}
    %1 = dbq.aggregate %0 [] computes : [@out::@revenue({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection sum(lineitem.l_extendedprice * lineitem.l_discount) AS revenue : DECIMAL
      duck.aggregate sum(@lineitem::@l_extendedprice * @lineitem::@l_discount) : DECIMAL
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %1 [@out::@revenue] => ["revenue"] {result_id = 0 : i32, workers = 8}
    return
  }
}
