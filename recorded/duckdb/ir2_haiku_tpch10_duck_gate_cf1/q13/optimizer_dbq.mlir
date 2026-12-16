module {
  dbq.table @customer {columns = {c_custkey = INTEGER}}
  dbq.table @orders {columns = {o_comment = VARCHAR, o_custkey = INTEGER, o_orderkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1500000.0 : f64, table_identifier = "customer", total_rows = 1500000.0 : f64} strategy = full columns: {c_custkey => @customer::@c_custkey({type = INTEGER})}
    %1 = dbq.scan  {rows = 12000000.0 : f64, table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_comment => @orders::@o_comment({type = VARCHAR}), o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderkey => @orders::@o_orderkey({type = INTEGER})}
    %2 = dbq.fence %0, %1 computes : [@out::@c_count({type = BIGINT}),@out::@custdist({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection c_count : BIGINT
      duck.projection custdist : BIGINT
      duck.aggregate c_count : BIGINT
      duck.aggregate count_star() : BIGINT
      duck.projection c_custkey : INTEGER
      duck.projection c_count : BIGINT
      duck.aggregate @customer::@c_custkey : INTEGER
      duck.aggregate count(@orders::@o_orderkey) : BIGINT
      duck.comparison_join left (@customer::@c_custkey = @orders::@o_custkey) : BOOLEAN
      duck.filter (@orders::@o_comment !~~ CAST('％special％requests%' AS VARCHAR)) : BOOLEAN
      tuples.return
    }
    dbq.result %2 [@out::@c_count,@out::@custdist] => ["c_count", "custdist"] {result_id = 0 : i32, workers = 8}
    return
  }
}
