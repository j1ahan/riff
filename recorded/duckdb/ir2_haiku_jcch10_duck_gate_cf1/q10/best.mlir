module {
  dbq.table @customer {columns = {c_acctbal = DECIMAL(12,2), c_address = VARCHAR, c_comment = VARCHAR, c_custkey = INTEGER, c_name = VARCHAR, c_nationkey = INTEGER, c_phone = VARCHAR}}
  dbq.table @lineitem {columns = {l_discount = DECIMAL(12,2), l_extendedprice = DECIMAL(12,2), l_orderkey = INTEGER, l_returnflag = VARCHAR}}
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER}}
  dbq.table @orders {columns = {o_custkey = INTEGER, o_orderdate = DATE, o_orderkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1500000.0 : f64, table_identifier = "customer", total_rows = 1500000.0 : f64} strategy = full columns: {c_acctbal => @customer::@c_acctbal({type = DECIMAL(12,2)}), c_address => @customer::@c_address({type = VARCHAR}), c_comment => @customer::@c_comment({type = VARCHAR}), c_custkey => @customer::@c_custkey({type = INTEGER}), c_name => @customer::@c_name({type = VARCHAR}), c_nationkey => @customer::@c_nationkey({type = INTEGER}), c_phone => @customer::@c_phone({type = VARCHAR})}
    %1 = dbq.scan  {rows = 3000000.0 : f64, table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER})}
    %2 = dbq.scan  {rows = 20000000.0 : f64, table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL(12,2)}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL(12,2)}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_returnflag => @lineitem::@l_returnflag({type = VARCHAR})}
    %3 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @nation::@n_name({type = VARCHAR}), n_nationkey => @nation::@n_nationkey({type = INTEGER})}
    %4 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %5 = dbq.fence %4, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %6 = dbq.fence %5, %3 computes : [@out::@c_custkey({type = INTEGER}),@out::@c_name({type = VARCHAR}),@out::@revenue({type = DECIMAL(38,4)}),@out::@c_acctbal({type = DECIMAL(12,2)}),@out::@n_name({type = VARCHAR}),@out::@c_address({type = VARCHAR}),@out::@c_phone({type = VARCHAR}),@out::@c_comment({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection c_custkey : INTEGER
      duck.projection c_name : VARCHAR
      duck.projection revenue : DECIMAL(38,4)
      duck.projection c_acctbal : DECIMAL(12,2)
      duck.projection n_name : VARCHAR
      duck.projection c_address : VARCHAR
      duck.projection c_phone : VARCHAR
      duck.projection c_comment : VARCHAR
      duck.aggregate @customer::@c_custkey : INTEGER
      duck.aggregate @customer::@c_name : VARCHAR
      duck.aggregate @customer::@c_acctbal : DECIMAL(12,2)
      duck.aggregate @customer::@c_phone : VARCHAR
      duck.aggregate @nation::@n_name : VARCHAR
      duck.aggregate @customer::@c_address : VARCHAR
      duck.aggregate @customer::@c_comment : VARCHAR
      duck.aggregate sum((@lineitem::@l_extendedprice * (CAST(1 AS DECIMAL(13,2)) - @lineitem::@l_discount))) : DECIMAL(38,4)
      duck.filter (@customer::@c_custkey = @orders::@o_custkey) : BOOLEAN
      duck.filter (@lineitem::@l_orderkey = @orders::@o_orderkey) : BOOLEAN
      duck.filter (@orders::@o_orderdate >= CAST('1994-05-27' AS DATE)) : BOOLEAN
      duck.filter (@orders::@o_orderdate < CAST('1994-05-30' AS DATE)) : BOOLEAN
      duck.filter (@lineitem::@l_returnflag = CAST('R' AS VARCHAR)) : BOOLEAN
      duck.filter (@customer::@c_nationkey = @nation::@n_nationkey) : BOOLEAN
      tuples.return
    }
    dbq.result %6 [@out::@c_custkey,@out::@c_name,@out::@revenue,@out::@c_acctbal,@out::@n_name,@out::@c_address,@out::@c_phone,@out::@c_comment] => ["c_custkey", "c_name", "revenue", "c_acctbal", "n_name", "c_address", "c_phone", "c_comment"] {result_id = 0 : i32, workers = 8}
    return
  }
}
