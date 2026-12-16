module {
  dbq.table @lineitem {columns = {l_extendedprice = DECIMAL, l_partkey = INTEGER, l_quantity = DECIMAL}}
  dbq.table @part {columns = {p_brand = VARCHAR, p_container = VARCHAR, p_partkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 59986052.0 : f64, table_identifier = "lineitem", total_rows = 59986052.0 : f64} strategy = full columns: {l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL}), l_partkey => @lineitem::@l_partkey({type = INTEGER}), l_quantity => @lineitem::@l_quantity({type = DECIMAL})}
    %1 = dbq.scan  {table_identifier = "lineitem", total_rows = 59986052.0 : f64} strategy = full columns: {l_partkey => @lineitem_2::@l_partkey({type = INTEGER}), l_quantity => @lineitem_2::@l_quantity({type = DECIMAL})}
    %2 = dbq.scan  {pushdown = ["(p_brand = Utf8('Brand#23')) AND (p_container = Utf8('MED BOX'))"], rows = 400000.0 : f64, table_identifier = "part", total_rows = 2000000.0 : f64} strategy = full columns: {p_brand => @part::@p_brand({type = VARCHAR}), p_container => @part::@p_container({type = VARCHAR}), p_partkey => @part::@p_partkey({type = INTEGER})}
    %3 = dbq.join inner %2, %0  on [@part::@p_partkey] = [@lineitem::@l_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 11997210.0 : f64}
    %4 = dbq.fence %3 computes : [@t3::@c0({type = DECIMAL}),@t3::@c1({type = DECIMAL}),@t3::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @lineitem::@l_quantity : DECIMAL
      duck.projection @lineitem::@l_extendedprice : DECIMAL
      duck.projection @part::@p_partkey : INTEGER
      tuples.return
    }
    %5 = dbq.fence %1 computes : [@t4::@c0({type = DECIMAL}),@t4::@c1({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_1 : VARCHAR
      duck.projection CAST(Float64(0.2) * CAST(avg(lineitem.l_quantity) AS Float64) AS Decimal128(30, 15)) : DECIMAL
      duck.projection lineitem.l_partkey : INTEGER
      duck.aggregate @lineitem_2::@l_partkey : INTEGER
      duck.aggregate avg(@lineitem_2::@l_quantity) : DECIMAL
      tuples.return
    }
    %6 = dbq.fence %4, %5 computes : [@out::@avg_yearly({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection CAST(sum(lineitem.l_extendedprice) AS Float64) / Float64(7) AS avg_yearly : DOUBLE
      duck.aggregate sum(@t3::@c1) : DECIMAL
      duck.projection @t3::@c1 : DECIMAL
      duck.join inner Inner Join: part.p_partkey = __scalar_sq_1.l_partkey Filter: CAST(lineitem.l_quantity AS Decimal128(30, 15)) < __scalar_sq_1.Float64(0.2) * avg(lineitem.l_quantity) : VARCHAR
      tuples.return
    }
    dbq.result %6 [@out::@avg_yearly] => ["avg_yearly"] {result_id = 0 : i32, workers = 8}
    return
  }
}
