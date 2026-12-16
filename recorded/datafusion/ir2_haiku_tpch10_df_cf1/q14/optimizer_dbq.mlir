module {
  dbq.table @lineitem {columns = {l_discount = DECIMAL, l_extendedprice = DECIMAL, l_partkey = INTEGER, l_shipdate = DATE}}
  dbq.table @part {columns = {p_partkey = INTEGER, p_type = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(l_shipdate >= Date32('1995-09-01')) AND (l_shipdate < Date32('1995-10-01'))"], rows = 11997211.0 : f64, table_identifier = "lineitem", total_rows = 59986052.0 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL}), l_partkey => @lineitem::@l_partkey({type = INTEGER}), l_shipdate => @lineitem::@l_shipdate({type = DATE})}
    %1 = dbq.scan  {rows = 2000000.0 : f64, table_identifier = "part", total_rows = 2000000.0 : f64} strategy = full columns: {p_partkey => @part::@p_partkey({type = INTEGER}), p_type => @part::@p_type({type = VARCHAR})}
    %2 = dbq.join inner %1, %0  on [@part::@p_partkey] = [@lineitem::@l_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 11997211.0 : f64}
    %3 = dbq.aggregate %2 [] computes : [@out::@promo_revenue({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection Float64(100) * CAST(sum(CASE WHEN part.p_type LIKE Utf8('PROMO%') THEN lineitem.l_extendedprice * Int64(1) - lineitem.l_discount ELSE Int64(0) END) AS Float64) / CAST(sum(lineitem.l_extendedprice * Int64(1) - lineitem.l_discount) AS Float64) AS promo_revenue : DOUBLE
      duck.aggregate sum(CASE WHEN @part::@p_type LIKE Utf8('PROMO%') THEN __common_expr_1 ELSE Decimal128(Some(0),36,4) END) AS sum(CASE WHEN part.p_type LIKE Utf8('PROMO%') THEN lineitem.l_extendedprice * Int64(1) - lineitem.l_discount ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(__common_expr_1) AS sum(lineitem.l_extendedprice * Int64(1) - lineitem.l_discount) : DECIMAL
      duck.projection @lineitem::@l_extendedprice * (Decimal128(Some(1),20,0) - @lineitem::@l_discount) AS __common_expr_1 : DECIMAL
      duck.projection @part::@p_type : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %3 [@out::@promo_revenue] => ["promo_revenue"] {result_id = 0 : i32, workers = 8}
    return
  }
}
