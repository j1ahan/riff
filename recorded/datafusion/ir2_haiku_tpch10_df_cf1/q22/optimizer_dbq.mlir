module {
  dbq.table @customer {columns = {c_acctbal = DECIMAL, c_custkey = INTEGER, c_phone = VARCHAR}}
  dbq.table @orders {columns = {o_custkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_custkey => @__correlated_sq_1::@o_custkey({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(substr(c_phone, Int64(1), Int64(2)) IN ([Utf8View('13'), Utf8View('31'), Utf8View('23'), Utf8View('29'), Utf8View('30'), Utf8View('18'), Utf8View('17')])) AND (Boolean(true))"], table_identifier = "customer", total_rows = 1500000.0 : f64} strategy = full columns: {c_acctbal => @customer::@c_acctbal({type = DECIMAL}), c_custkey => @customer::@c_custkey({type = INTEGER}), c_phone => @customer::@c_phone({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["(c_acctbal > Decimal128(Some(0),12,2)) AND (substr(c_phone, Int64(1), Int64(2)) IN ([Utf8View('13'), Utf8View('31'), Utf8View('23'), Utf8View('29'), Utf8View('30'), Utf8View('18'), Utf8View('17')]))"], table_identifier = "customer", total_rows = 1500000.0 : f64} strategy = full columns: {c_acctbal => @customer_2::@c_acctbal({type = DECIMAL}), c_phone => @customer_2::@c_phone({type = VARCHAR})}
    %3 = dbq.fence %1, %0 computes : [@t3::@c0({type = VARCHAR}),@t3::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @customer::@c_phone : VARCHAR
      duck.projection @customer::@c_acctbal : DECIMAL
      duck.join leftanti LeftAnti Join: customer.c_custkey = __correlated_sq_1.o_custkey : VARCHAR
      tuples.return
    }
    %4 = dbq.fence %2 computes : [@t4::@c0({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_2 : VARCHAR
      duck.aggregate avg(@customer_2::@c_acctbal) : DECIMAL
      tuples.return
    }
    %5 = dbq.fence %3, %4 computes : [@out::@custsale_cntrycode({type = VARCHAR}),@out::@numcust({type = BIGINT}),@out::@totacctbal({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection CAST(custsale.cntrycode AS LargeUtf8) : VARCHAR
      duck.projection numcust : BIGINT
      duck.projection totacctbal : DECIMAL
      duck.sort Sort: custsale.cntrycode ASC NULLS LAST : VARCHAR
      duck.projection custsale.cntrycode : VARCHAR
      duck.projection count(Int64(1)) AS count(*) AS numcust : BIGINT
      duck.projection sum(custsale.c_acctbal) AS totacctbal : DECIMAL
      duck.aggregate custsale.cntrycode : VARCHAR
      duck.aggregate count(Int64(1)) : BIGINT
      duck.aggregate sum(@t3::@c1) : DECIMAL
      duck.subqueryalias SubqueryAlias: custsale : VARCHAR
      duck.projection substr(@t3::@c0, Int64(1), Int64(2)) AS cntrycode : VARCHAR
      duck.projection @t3::@c1 : DECIMAL
      duck.join inner Inner Join:  Filter: CAST(customer.c_acctbal AS Decimal128(16, 6)) > __scalar_sq_2.avg(customer.c_acctbal) : VARCHAR
      tuples.return
    }
    dbq.result %5 [@out::@custsale_cntrycode,@out::@numcust,@out::@totacctbal] => ["custsale_cntrycode", "numcust", "totacctbal"] {result_id = 0 : i32, workers = 8}
    return
  }
}
