module {
  dbq.table @lineitem {columns = {l_discount = DECIMAL, l_extendedprice = DECIMAL, l_partkey = INTEGER, l_quantity = DECIMAL, l_shipinstruct = VARCHAR, l_shipmode = VARCHAR}}
  dbq.table @part {columns = {p_brand = VARCHAR, p_container = VARCHAR, p_partkey = INTEGER, p_size = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(l_quantity >= Decimal128(Some(100),12,2) AND l_quantity <= Decimal128(Some(1100),12,2) OR l_quantity >= Decimal128(Some(1000),12,2) AND l_quantity <= Decimal128(Some(2000),12,2) OR l_quantity >= Decimal128(Some(2000),12,2) AND l_quantity <= Decimal128(Some(3000),12,2)) AND (l_shipmode = Utf8('AIR') OR l_shipmode = Utf8('AIR REG')) AND (l_shipinstruct = Utf8('DELIVER IN PERSON'))"], rows = 11997211.0 : f64, table_identifier = "lineitem", total_rows = 59986052.0 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL}), l_partkey => @lineitem::@l_partkey({type = INTEGER}), l_quantity => @lineitem::@l_quantity({type = DECIMAL}), l_shipinstruct => @lineitem::@l_shipinstruct({type = VARCHAR}), l_shipmode => @lineitem::@l_shipmode({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["(p_brand = Utf8('Brand#12') AND p_container IN ([Utf8('SM CASE'), Utf8('SM BOX'), Utf8('SM PACK'), Utf8('SM PKG')]) AND p_size <= Int32(5) OR p_brand = Utf8('Brand#23') AND p_container IN ([Utf8('MED BAG'), Utf8('MED BOX'), Utf8('MED PKG'), Utf8('MED PACK')]) AND p_size <= Int32(10) OR p_brand = Utf8('Brand#34') AND p_container IN ([Utf8('LG CASE'), Utf8('LG BOX'), Utf8('LG PACK'), Utf8('LG PKG')]) AND p_size <= Int32(15)) AND (p_size >= Int32(1))"], rows = 400000.0 : f64, table_identifier = "part", total_rows = 2000000.0 : f64} strategy = full columns: {p_brand => @part::@p_brand({type = VARCHAR}), p_container => @part::@p_container({type = VARCHAR}), p_partkey => @part::@p_partkey({type = INTEGER}), p_size => @part::@p_size({type = INTEGER})}
    %2 = dbq.join inner %1, %0  on [@part::@p_partkey] = [@lineitem::@l_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2399442.0 : f64}
    %3 = dbq.aggregate %2 [] computes : [@out::@revenue({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection sum(lineitem.l_extendedprice * Int64(1) - lineitem.l_discount) AS revenue : DECIMAL
      duck.aggregate sum(@lineitem::@l_extendedprice * (Decimal128(Some(1),20,0) - @lineitem::@l_discount)) AS sum(lineitem.l_extendedprice * Int64(1) - lineitem.l_discount) : DECIMAL
      duck.projection @lineitem::@l_extendedprice : DECIMAL
      duck.projection @lineitem::@l_discount : DECIMAL
      duck.filter @part::@p_brand = Utf8('Brand#12') AND @part::@p_container IN ([Utf8('SM CASE'), Utf8('SM BOX'), Utf8('SM PACK'), Utf8('SM PKG')]) AND @lineitem::@l_quantity >= Decimal128(Some(100),12,2) AND @lineitem::@l_quantity <= Decimal128(Some(1100),12,2) AND @part::@p_size <= Int32(5) OR @part::@p_brand = Utf8('Brand#23') AND @part::@p_container IN ([Utf8('MED BAG'), Utf8('MED BOX'), Utf8('MED PKG'), Utf8('MED PACK')]) AND @lineitem::@l_quantity >= Decimal128(Some(1000),12,2) AND @lineitem::@l_quantity <= Decimal128(Some(2000),12,2) AND @part::@p_size <= Int32(10) OR @part::@p_brand = Utf8('Brand#34') AND @part::@p_container IN ([Utf8('LG CASE'), Utf8('LG BOX'), Utf8('LG PACK'), Utf8('LG PKG')]) AND @lineitem::@l_quantity >= Decimal128(Some(2000),12,2) AND @lineitem::@l_quantity <= Decimal128(Some(3000),12,2) AND @part::@p_size <= Int32(15) : BOOLEAN
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %3 [@out::@revenue] => ["revenue"] {result_id = 0 : i32, workers = 8}
    return
  }
}
