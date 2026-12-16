module {
  dbq.table @lineitem {columns = {l_discount = DECIMAL(12,2), l_extendedprice = DECIMAL(12,2), l_quantity = DECIMAL(12,2), l_shipdate = DATE}}
  func.func @main() {
    %0 = dbq.scan  {rows = 12000000.0 : f64, table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL(12,2)}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL(12,2)}), l_quantity => @lineitem::@l_quantity({type = DECIMAL(12,2)}), l_shipdate => @lineitem::@l_shipdate({type = DATE})}
    %1 = dbq.aggregate %0 [] computes : [@out::@revenue({type = DECIMAL(38,4)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection revenue : DECIMAL(38,4)
      duck.aggregate sum((@lineitem::@l_extendedprice * @lineitem::@l_discount)) : DECIMAL(38,4)
      duck.filter (@lineitem::@l_shipdate >= CAST('1994-01-01' AS DATE)) : BOOLEAN
      duck.filter (@lineitem::@l_shipdate < CAST('1995-01-01' AS DATE)) : BOOLEAN
      duck.filter (@lineitem::@l_discount >= CAST((0.03 - 0.01) AS DECIMAL(12,2))) : BOOLEAN
      duck.filter (@lineitem::@l_quantity < CAST(100 AS DECIMAL(12,2))) : BOOLEAN
      duck.filter (@lineitem::@l_discount <= CAST((0.03 + 0.01) AS DECIMAL(12,2))) : BOOLEAN
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %1 [@out::@revenue] => ["revenue"] {result_id = 0 : i32, workers = 8}
    return
  }
}
