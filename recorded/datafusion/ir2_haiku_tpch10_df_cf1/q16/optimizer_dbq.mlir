module {
  dbq.table @part {columns = {p_brand = VARCHAR, p_partkey = INTEGER, p_size = INTEGER, p_type = VARCHAR}}
  dbq.table @partsupp {columns = {ps_partkey = INTEGER, ps_suppkey = INTEGER}}
  dbq.table @supplier {columns = {s_comment = VARCHAR, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["s_comment LIKE Utf8('%Customer%Complaints%')"], table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_comment => @__correlated_sq_1::@s_comment({type = VARCHAR}), s_suppkey => @__correlated_sq_1::@s_suppkey({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(p_brand != Utf8('Brand#45')) AND (p_type NOT LIKE Utf8('MEDIUM POLISHED%')) AND (p_size IN ([Int32(49), Int32(14), Int32(23), Int32(45), Int32(19), Int32(3), Int32(36), Int32(9)]))"], rows = 400000.0 : f64, table_identifier = "part", total_rows = 2000000.0 : f64} strategy = full columns: {p_brand => @part::@p_brand({type = VARCHAR}), p_partkey => @part::@p_partkey({type = INTEGER}), p_size => @part::@p_size({type = INTEGER}), p_type => @part::@p_type({type = VARCHAR})}
    %2 = dbq.scan  {rows = 8000000.0 : f64, table_identifier = "partsupp", total_rows = 8000000.0 : f64} strategy = full columns: {ps_partkey => @partsupp::@ps_partkey({type = INTEGER}), ps_suppkey => @partsupp::@ps_suppkey({type = INTEGER})}
    %3 = dbq.join inner %1, %2  on [@part::@p_partkey] = [@partsupp::@ps_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1600000.0 : f64}
    %4 = dbq.fence %3 computes : [@t3::@c0({type = INTEGER}),@t3::@c1({type = VARCHAR}),@t3::@c2({type = VARCHAR}),@t3::@c3({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @partsupp::@ps_suppkey : INTEGER
      duck.projection @part::@p_brand : VARCHAR
      duck.projection @part::@p_type : VARCHAR
      duck.projection @part::@p_size : INTEGER
      tuples.return
    }
    %5 = dbq.fence %4, %0 computes : [@out::@p_brand({type = VARCHAR}),@out::@p_type({type = VARCHAR}),@out::@p_size({type = INTEGER}),@out::@supplier_cnt({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: supplier_cnt DESC NULLS FIRST, part.p_brand ASC NULLS LAST, part.p_type ASC NULLS LAST, part.p_size ASC NULLS LAST : VARCHAR
      duck.projection part.p_brand : VARCHAR
      duck.projection part.p_type : VARCHAR
      duck.projection part.p_size : INTEGER
      duck.projection count(alias1) AS supplier_cnt : BIGINT
      duck.aggregate part.p_brand : VARCHAR
      duck.aggregate part.p_type : VARCHAR
      duck.aggregate part.p_size : INTEGER
      duck.aggregate count(alias1) : BIGINT
      duck.aggregate @t3::@c1 : VARCHAR
      duck.aggregate @t3::@c2 : VARCHAR
      duck.aggregate @t3::@c3 : INTEGER
      duck.aggregate @t3::@c0 AS alias1 : INTEGER
      duck.join leftanti LeftAnti Join: partsupp.ps_suppkey = __correlated_sq_1.s_suppkey : VARCHAR
      tuples.return
    }
    dbq.result %5 [@out::@p_brand,@out::@p_type,@out::@p_size,@out::@supplier_cnt] => ["p_brand", "p_type", "p_size", "supplier_cnt"] {result_id = 0 : i32, workers = 8}
    return
  }
}
