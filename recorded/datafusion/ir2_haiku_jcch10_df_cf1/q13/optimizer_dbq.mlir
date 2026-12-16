module {
  dbq.table @customer {columns = {c_custkey = INTEGER}}
  dbq.table @orders {columns = {o_comment = VARCHAR, o_custkey = INTEGER, o_orderkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {table_identifier = "customer", total_rows = 1500000.0 : f64} strategy = full columns: {c_custkey => @customer::@c_custkey({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["o_comment NOT LIKE Utf8('%express%packages%')"], table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_comment => @orders::@o_comment({type = VARCHAR}), o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderkey => @orders::@o_orderkey({type = INTEGER})}
    %2 = dbq.fence %0, %1 computes : [@out::@c_count({type = BIGINT}),@out::@custdist({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: custdist DESC NULLS FIRST, c_orders.c_count DESC NULLS FIRST : VARCHAR
      duck.projection c_orders.c_count : BIGINT
      duck.projection count(Int64(1)) AS count(*) AS custdist : BIGINT
      duck.aggregate c_orders.c_count : BIGINT
      duck.aggregate count(Int64(1)) : BIGINT
      duck.subqueryalias SubqueryAlias: c_orders : VARCHAR
      duck.projection count(orders.o_orderkey) AS c_count : BIGINT
      duck.aggregate @customer::@c_custkey : INTEGER
      duck.aggregate count(@orders::@o_orderkey) : BIGINT
      duck.projection @customer::@c_custkey : INTEGER
      duck.projection @orders::@o_orderkey : INTEGER
      duck.join left Left Join: customer.c_custkey = orders.o_custkey : VARCHAR
      tuples.return
    }
    dbq.result %2 [@out::@c_count,@out::@custdist] => ["c_count", "custdist"] {result_id = 0 : i32, workers = 8}
    return
  }
}
