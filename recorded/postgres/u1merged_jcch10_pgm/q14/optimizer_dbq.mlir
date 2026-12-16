module {
  dbq.table @lineitem {columns = {l_discount = DECIMAL, l_extendedprice = DECIMAL, l_partkey = INTEGER, l_shipdate = DATE}}
  dbq.table @part {columns = {p_partkey = INTEGER, p_type = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(l_shipdate >= '1993-08-01') AND (l_shipdate < '1993-09-01')"], rows = 2098372.0 : f64, table_identifier = "lineitem", total_rows = 59993836.0 : f64, pg_access = "seq", pg_indexes = "lineitem_pkey on (l_orderkey l_linenumber)"} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL}), l_partkey => @lineitem::@l_partkey({type = INTEGER}), l_shipdate => @lineitem::@l_shipdate({type = DATE})}
    %1 = dbq.scan  {rows = 1999972.0 : f64, table_identifier = "part", total_rows = 1999972.0 : f64, pg_access = "index", pg_index = "part_pkey", pg_indexes = "part_pkey on (p_partkey)"} strategy = full columns: {p_partkey => @part::@p_partkey({type = INTEGER}), p_type => @part::@p_type({type = VARCHAR})}
    %2 = dbq.join inner %1, %0  on [@part::@p_partkey] = [@lineitem::@l_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2098372.0 : f64, pg_method = "nested_loop_memoize"}
    %3 = dbq.aggregate %2 [] computes : [@out::@promo_revenue({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate (100.00 * sum(CASE WHEN (@part::@p_type LIKE 'PROMO%') THEN (@lineitem::@l_extendedprice * ('1' - @lineitem::@l_discount)) ELSE '0' END)) / sum((@lineitem::@l_extendedprice * ('1' - @lineitem::@l_discount))) : DECIMAL
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %3 [@out::@promo_revenue] => ["promo_revenue"] {result_id = 0 : i32, workers = 2}
    return
  }
}
