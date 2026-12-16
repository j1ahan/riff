module {
  dbq.table @part {columns = {p_brand = VARCHAR, p_partkey = INTEGER, p_size = INTEGER, p_type = VARCHAR}}
  dbq.table @partsupp {columns = {ps_partkey = INTEGER, ps_suppkey = INTEGER}}
  dbq.table @supplier {columns = {s_comment = VARCHAR, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(p_brand <> 'Brand#45') AND (p_type NOT LIKE 'MEDIUM POLISHED%') AND (p_size = ANY ('{49,14,23,45,19,3,36,9}'))"], rows = 292489.0 : f64, table_identifier = "part", total_rows = 1999988.0 : f64, pg_access = "seq", pg_indexes = "part_pkey on (p_partkey)"} strategy = full columns: {p_brand => @part::@p_brand({type = VARCHAR}), p_partkey => @part::@p_partkey({type = INTEGER}), p_size => @part::@p_size({type = INTEGER}), p_type => @part::@p_type({type = VARCHAR})}
    %1 = dbq.scan  {rows = 7999301.0 : f64, table_identifier = "partsupp", total_rows = 7999301.0 : f64, pg_access = "index_only", pg_index = "partsupp_pkey", pg_indexes = "partsupp_pkey on (ps_partkey ps_suppkey)"} strategy = full columns: {ps_partkey => @partsupp::@ps_partkey({type = INTEGER}), ps_suppkey => @partsupp::@ps_suppkey({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["s_comment LIKE '%Customer%Complaints%'"], rows = 10.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64, pg_access = "seq", pg_indexes = "supplier_pkey on (s_suppkey)"} strategy = full columns: {s_comment => @supplier::@s_comment({type = VARCHAR}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %3 = dbq.join inner %1, %0  on [@partsupp::@ps_partkey] = [@part::@p_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1169861.0 : f64, pg_method = "nested_loop"}
    %4 = dbq.fence %3, %2 computes : [@out::@p_brand({type = VARCHAR}),@out::@p_type({type = VARCHAR}),@out::@p_size({type = INTEGER}),@out::@supplier_cnt({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @part::@p_brand : VARCHAR
      duck.aggregate @part::@p_type : VARCHAR
      duck.aggregate @part::@p_size : INTEGER
      duck.aggregate count(DISTINCT @partsupp::@ps_suppkey) : BIGINT
      duck.join anti @partsupp::@ps_suppkey = @supplier::@s_suppkey : BOOLEAN
      tuples.return
    } attributes {pg_method = "hash", pg_build = "right"}
    dbq.result %4 [@out::@p_brand,@out::@p_type,@out::@p_size,@out::@supplier_cnt] => ["p_brand", "p_type", "p_size", "supplier_cnt"] {result_id = 0 : i32, workers = 2}
    return
  }
}
