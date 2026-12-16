module {
  dbq.table @customer {columns = {c_custkey = INTEGER}}
  dbq.table @orders {columns = {o_comment = VARCHAR, o_custkey = INTEGER, o_orderkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1499998.0 : f64, table_identifier = "customer", total_rows = 1499998.0 : f64, pg_access = "index_only", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_custkey)"} strategy = full columns: {c_custkey => @customer::@c_custkey({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["o_comment NOT LIKE '%special%requests%'"], rows = 14847870.0 : f64, table_identifier = "orders", total_rows = 14999379.0 : f64, pg_access = "seq", pg_indexes = "orders_pkey on (o_orderkey)"} strategy = full columns: {o_comment => @orders::@o_comment({type = VARCHAR}), o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderkey => @orders::@o_orderkey({type = INTEGER})}
    %2 = dbq.fence %0, %1 computes : [@out::@c_count({type = BIGINT}),@out::@custdist({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate count@orders::@o_orderkey : BIGINT
      duck.aggregate count(*) : BIGINT
      duck.join left @customer::@c_custkey = @orders::@o_custkey : BOOLEAN
      tuples.return
    } attributes {pg_method = "hash", pg_build = "left"}
    dbq.result %2 [@out::@c_count,@out::@custdist] => ["c_count", "custdist"] {result_id = 0 : i32, workers = 2}
    return
  }
}
