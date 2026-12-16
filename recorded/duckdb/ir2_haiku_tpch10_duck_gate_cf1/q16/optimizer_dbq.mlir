module {
  dbq.table @part {columns = {p_brand = VARCHAR, p_partkey = INTEGER, p_size = INTEGER, p_type = VARCHAR}}
  dbq.table @partsupp {columns = {ps_partkey = INTEGER, ps_suppkey = INTEGER}}
  dbq.table @supplier {columns = {s_comment = VARCHAR, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 8000000.0 : f64, table_identifier = "partsupp", total_rows = 8000000.0 : f64} strategy = full columns: {ps_partkey => @partsupp::@ps_partkey({type = INTEGER}), ps_suppkey => @partsupp::@ps_suppkey({type = INTEGER})}
    %1 = dbq.scan  {rows = 400000.0 : f64, table_identifier = "part", total_rows = 2000000.0 : f64} strategy = full columns: {p_brand => @part::@p_brand({type = VARCHAR}), p_partkey => @part::@p_partkey({type = INTEGER}), p_size => @part::@p_size({type = INTEGER}), p_type => @part::@p_type({type = VARCHAR})}
    %2 = dbq.scan  {rows = 20000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_comment => @supplier::@s_comment({type = VARCHAR}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %3 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %4 = dbq.fence %2 computes : [@t9::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @supplier::@s_suppkey : INTEGER
      duck.filter (@supplier::@s_comment ~~ CAST('％Customer％Complaints%' AS VARCHAR)) : BOOLEAN
      tuples.return
    }
    %5 = dbq.fence %3, %4 computes : [@out::@p_brand({type = VARCHAR}),@out::@p_type({type = VARCHAR}),@out::@p_size({type = INTEGER}),@out::@supplier_cnt({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection p_brand : VARCHAR
      duck.projection p_type : VARCHAR
      duck.projection p_size : INTEGER
      duck.projection supplier_cnt : BIGINT
      duck.aggregate @part::@p_brand : VARCHAR
      duck.aggregate @part::@p_type : VARCHAR
      duck.aggregate @part::@p_size : INTEGER
      duck.aggregate count(DISTINCT @partsupp::@ps_suppkey) : BIGINT
      duck.filter (@part::@p_partkey = @partsupp::@ps_partkey) : BOOLEAN
      duck.filter (@part::@p_brand != CAST('Brand#45' AS VARCHAR)) : BOOLEAN
      duck.filter (@part::@p_type !~~ CAST('MEDIUM POLISHED%' AS VARCHAR)) : BOOLEAN
      duck.filter (@part::@p_size IN (CAST(49 AS INTEGER), CAST(14 AS INTEGER), CAST(23 AS INTEGER), CAST(45 AS INTEGER), CAST(19 AS INTEGER), CAST(3 AS INTEGER), CAST(36 AS INTEGER), CAST(9 AS INTEGER))) : BOOLEAN
      duck.filter (NOT SUBQUERY) : BOOLEAN
      duck.comparison_join mark (@partsupp::@ps_suppkey = @t9::@c0) : BOOLEAN
      tuples.return
    }
    dbq.result %5 [@out::@p_brand,@out::@p_type,@out::@p_size,@out::@supplier_cnt] => ["p_brand", "p_type", "p_size", "supplier_cnt"] {result_id = 0 : i32, workers = 8}
    return
  }
}
