module {
  dbq.table @lineitem {columns = {l_discount = DECIMAL, l_extendedprice = DECIMAL, l_partkey = INTEGER, l_quantity = DECIMAL, l_shipinstruct = VARCHAR, l_shipmode = VARCHAR}}
  dbq.table @part {columns = {p_brand = VARCHAR, p_container = VARCHAR, p_partkey = INTEGER, p_size = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(l_shipmode = ANY ('{AIR,'AIR REG'}')) AND (l_shipinstruct = 'DELIVER IN PERSON') AND (((l_quantity >= '1') AND (l_quantity <= '11')) OR ((l_quantity >= '13') AND (l_quantity <= '23')) OR ((l_quantity >= '41') AND (l_quantity <= '51')))"], rows = 1805158.0 : f64, table_identifier = "lineitem", total_rows = 59993836.0 : f64, pg_access = "seq", pg_indexes = "lineitem_pkey on (l_orderkey l_linenumber)"} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL}), l_partkey => @lineitem::@l_partkey({type = INTEGER}), l_quantity => @lineitem::@l_quantity({type = DECIMAL}), l_shipinstruct => @lineitem::@l_shipinstruct({type = VARCHAR}), l_shipmode => @lineitem::@l_shipmode({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["(p_size >= 1) AND (((p_brand = 'Brand#00') AND (p_container = ANY ('{'SM CASE','SM BOX','SM PACK','SM PKG'}')) AND (p_size <= 5)) OR ((p_brand = 'Brand#00') AND (p_container = ANY ('{'MED BAG','MED BOX','MED PKG','MED PACK'}')) AND (p_size <= 10)) OR ((p_brand = 'Brand#55') AND (p_container = ANY ('{'LG CASE','LG BOX','LG PACK','LG PKG'}')) AND (p_size <= 15)))"], rows = 2421.0 : f64, table_identifier = "part", total_rows = 1999972.0 : f64, pg_access = "seq", pg_indexes = "part_pkey on (p_partkey)"} strategy = full columns: {p_brand => @part::@p_brand({type = VARCHAR}), p_container => @part::@p_container({type = VARCHAR}), p_partkey => @part::@p_partkey({type = INTEGER}), p_size => @part::@p_size({type = INTEGER})}
    %2 = dbq.join inner %1, %0  on [@part::@p_partkey] = [@lineitem::@l_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1811.0 : f64, pg_method = "hash"}
    %3 = dbq.aggregate %2 [] computes : [@out::@revenue({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate sum((@lineitem::@l_extendedprice * ('1' - @lineitem::@l_discount))) : DECIMAL
      duck.filter ((@part::@p_brand = 'Brand#00') AND (@part::@p_container = ANY ('{'SM CASE','SM BOX','SM PACK','SM PKG'}')) AND (@lineitem::@l_quantity >= '1') AND (@lineitem::@l_quantity <= '11') AND (@part::@p_size <= 5)) OR ((@part::@p_brand = 'Brand#00') AND (@part::@p_container = ANY ('{'MED BAG','MED BOX','MED PKG','MED PACK'}')) AND (@lineitem::@l_quantity >= '13') AND (@lineitem::@l_quantity <= '23') AND (@part::@p_size <= 10)) OR ((@part::@p_brand = 'Brand#55') AND (@part::@p_container = ANY ('{'LG CASE','LG BOX','LG PACK','LG PKG'}')) AND (@lineitem::@l_quantity >= '41') AND (@lineitem::@l_quantity <= '51') AND (@part::@p_size <= 15)) : BOOLEAN
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %3 [@out::@revenue] => ["revenue"] {result_id = 0 : i32, workers = 2}
    return
  }
}
