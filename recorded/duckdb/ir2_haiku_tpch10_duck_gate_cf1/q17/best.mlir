module {
  dbq.table @lineitem {columns = {l_extendedprice = DECIMAL(12,2), l_partkey = INTEGER, l_quantity = DECIMAL(12,2)}}
  dbq.table @part {columns = {p_brand = VARCHAR, p_container = VARCHAR, p_partkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 59986052.0 : f64, table_identifier = "lineitem", total_rows = 59986052.0 : f64} strategy = full columns: {l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL(12,2)}), l_partkey => @lineitem::@l_partkey({type = INTEGER}), l_quantity => @lineitem::@l_quantity({type = DECIMAL(12,2)})}
    %1 = dbq.scan  {pushdown = ["(p_brand = 'Brand#23') AND (p_container = 'MED BOX')"], rows = 54055.0 : f64, table_identifier = "part", total_rows = 2000000.0 : f64} strategy = full columns: {p_brand => @part::@p_brand({type = VARCHAR}), p_container => @part::@p_container({type = VARCHAR}), p_partkey => @part::@p_partkey({type = INTEGER})}
    %2 = dbq.scan  {rows = 59986052.0 : f64, table_identifier = "lineitem", total_rows = 59986052.0 : f64} strategy = full columns: {l_partkey => @lineitem_2::@l_partkey({type = INTEGER}), l_quantity => @lineitem_2::@l_quantity({type = DECIMAL(12,2)})}
    %3 = dbq.join inner %1, %0  on [@part::@p_partkey] = [@lineitem::@l_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1633062.0 : f64}
    %4 = dbq.fence %3, %2 computes : [@out::@avg_yearly({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection (CAST(sum(l_extendedprice) AS DOUBLE) / CAST(7.0 AS DOUBLE)) : DOUBLE
      duck.aggregate sum(l_extendedprice) : DECIMAL(38,2)
      duck.filter (CAST(l_quantity AS DOUBLE) < SUBQUERY) : BOOLEAN
      duck.projection @lineitem::@l_partkey : INTEGER
      duck.projection @lineitem::@l_quantity : DECIMAL(12,2)
      duck.projection @lineitem::@l_extendedprice : DECIMAL(12,2)
      duck.projection @part::@p_partkey : INTEGER
      duck.projection @part::@p_brand : VARCHAR
      duck.projection @part::@p_container : VARCHAR
      duck.projection #[24.0] : INTEGER
      duck.projection #[24.1] : DECIMAL(12,2)
      duck.projection #[24.2] : DECIMAL(12,2)
      duck.projection #[24.3] : INTEGER
      duck.projection #[24.4] : VARCHAR
      duck.projection #[24.5] : VARCHAR
      duck.projection #[24.6] : DOUBLE
      duck.aggregate #[1.0] : INTEGER
      duck.projection #[20.0] : INTEGER
      duck.projection #[20.1] : DECIMAL(12,2)
      duck.projection #[20.2] : DECIMAL(12,2)
      duck.projection #[20.3] : INTEGER
      duck.projection #[20.4] : VARCHAR
      duck.projection #[20.5] : VARCHAR
      duck.projection #[9.0] : DOUBLE
      duck.comparison_join inner (p_partkey IS NOT DISTINCT FROM p_partkey) : BOOLEAN
      duck.projection (CAST(0.2 AS DOUBLE) * avg(l_quantity)) : DOUBLE
      duck.projection p_partkey : INTEGER
      duck.aggregate @lineitem_2::@l_partkey : INTEGER
      duck.aggregate avg(@lineitem_2::@l_quantity) : DOUBLE
      duck.comparison_join semi (@lineitem_2::@l_partkey = p_partkey) : BOOLEAN
      tuples.return
    }
    dbq.result %4 [@out::@avg_yearly] => ["avg_yearly"] {result_id = 0 : i32, workers = 8}
    return
  }
}
