module {
  dbq.table @customer {columns = {c_acctbal = DECIMAL, c_custkey = INTEGER, c_phone = VARCHAR}}
  dbq.table @orders {columns = {o_custkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(c_acctbal > (InitPlan expr_1).col1) AND (SUBSTRING(c_phone FROM 1 FOR 2) = ANY ('{13,31,23,29,30,18,17}'))"], table_identifier = "customer", total_rows = 1499998.0 : f64, pg_access = "seq", pg_indexes = "customer_pkey on (c_custkey)"} strategy = full columns: {c_acctbal => @customer::@c_acctbal({type = DECIMAL}), c_custkey => @customer::@c_custkey({type = INTEGER}), c_phone => @customer::@c_phone({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["(c_acctbal > 0.00) AND (SUBSTRING(c_phone FROM 1 FOR 2) = ANY ('{13,31,23,29,30,18,17}'))"], rows = 47695.0 : f64, table_identifier = "customer", total_rows = 1499998.0 : f64, pg_access = "seq", pg_indexes = "customer_pkey on (c_custkey)"} strategy = full columns: {c_acctbal => @customer_1::@c_acctbal({type = DECIMAL}), c_phone => @customer_1::@c_phone({type = VARCHAR})}
    %2 = dbq.scan  {rows = 14999379.0 : f64, table_identifier = "orders", total_rows = 14999379.0 : f64, pg_access = "seq", pg_indexes = "orders_pkey on (o_orderkey)"} strategy = full columns: {o_custkey => @orders::@o_custkey({type = INTEGER})}
    %3 = dbq.fence %0, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join anti @customer::@c_custkey = @orders::@o_custkey : BOOLEAN
      tuples.return
    } attributes {pg_method = "hash", pg_build = "left"}
    %4 = dbq.fence %1, %3 computes : [@out::@cntrycode({type = VARCHAR}),@out::@numcust({type = BIGINT}),@out::@totacctbal({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate SUBSTRING(@customer::@c_phone FROM 1 FOR 2) : VARCHAR
      duck.aggregate count(*) : BIGINT
      duck.aggregate sum@customer::@c_acctbal : DECIMAL
      tuples.return
    }
    dbq.result %4 [@out::@cntrycode,@out::@numcust,@out::@totacctbal] => ["cntrycode", "numcust", "totacctbal"] {result_id = 0 : i32, workers = 2}
    return
  }
}
