module {
  dbq.table @lineitem {columns = {l_discount = DECIMAL(12,2), l_extendedprice = DECIMAL(12,2), l_partkey = INTEGER, l_shipdate = DATE}}
  dbq.table @part {columns = {p_partkey = INTEGER, p_type = VARCHAR}}
  func.func @main() {
    %1 = dbq.scan  {rows = 2000000.0 : f64, table_identifier = "part", total_rows = 2000000.0 : f64} strategy = full columns: {p_partkey => @part::@p_partkey({type = INTEGER}), p_type => @part::@p_type({type = VARCHAR})}
    %0 = dbq.scan  {pushdown = ["(l_shipdate >= CAST('1995-09-01' AS DATE)) AND (l_shipdate < CAST('1995-10-01' AS DATE))"], rows = 11997210.0 : f64, table_identifier = "lineitem", total_rows = 59986052.0 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL(12,2)}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL(12,2)}), l_partkey => @lineitem::@l_partkey({type = INTEGER}), l_shipdate => @lineitem::@l_shipdate({type = DATE})}
    %2 = dbq.join inner %1, %0  on [@part::@p_partkey] = [@lineitem::@l_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 12084447.0 : f64}
    %3 = dbq.aggregate %2 [] computes : [@out::@promo_revenue({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection (CAST((CAST(100.00 AS DECIMAL(38,2)) * sum(CASE  WHEN ((p_type ~~ CAST('PROMO%' AS VARCHAR))) THEN ((l_extendedprice * (CAST(1 AS DECIMAL(13,2)) - l_discount))) ELSE CAST(0 AS DECIMAL(18,4)) END)) AS DOUBLE) / CAST(sum((l_extendedprice * (CAST(1 AS DECIMAL(13,2)) - l_discount))) AS DOUBLE)) : DOUBLE
      duck.aggregate sum(CASE  WHEN ((@part::@p_type ~~ CAST('PROMO%' AS VARCHAR))) THEN ((@lineitem::@l_extendedprice * (CAST(1 AS DECIMAL(13,2)) - @lineitem::@l_discount))) ELSE CAST(0 AS DECIMAL(18,4)) END) : DECIMAL(38,4)
      duck.aggregate sum((@lineitem::@l_extendedprice * (CAST(1 AS DECIMAL(13,2)) - @lineitem::@l_discount))) : DECIMAL(38,4)
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %3 [@out::@promo_revenue] => ["promo_revenue"] {result_id = 0 : i32, workers = 8}
    return
  }
}
