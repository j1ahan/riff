module {
  dbq.table @customer {columns = {c_acctbal = DECIMAL(12,2), c_custkey = INTEGER, c_phone = VARCHAR}}
  dbq.table @orders {columns = {o_clerk = VARCHAR, o_comment = VARCHAR, o_custkey = INTEGER, o_orderdate = DATE, o_orderkey = INTEGER, o_orderpriority = VARCHAR, o_orderstatus = VARCHAR, o_shippriority = INTEGER, o_totalprice = DECIMAL(12,2)}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1500000.0 : f64, table_identifier = "customer", total_rows = 1500000.0 : f64} strategy = full columns: {c_acctbal => @customer::@c_acctbal({type = DECIMAL(12,2)}), c_custkey => @customer::@c_custkey({type = INTEGER}), c_phone => @customer::@c_phone({type = VARCHAR})}
    %1 = dbq.scan  {rows = 300000.0 : f64, table_identifier = "customer", total_rows = 1500000.0 : f64} strategy = full columns: {c_acctbal => @customer_2::@c_acctbal({type = DECIMAL(12,2)}), c_phone => @customer_2::@c_phone({type = VARCHAR})}
    %2 = dbq.scan  {rows = 15000000.0 : f64, table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_clerk => @orders::@o_clerk({type = VARCHAR}), o_comment => @orders::@o_comment({type = VARCHAR}), o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER}), o_orderpriority => @orders::@o_orderpriority({type = VARCHAR}), o_orderstatus => @orders::@o_orderstatus({type = VARCHAR}), o_shippriority => @orders::@o_shippriority({type = INTEGER}), o_totalprice => @orders::@o_totalprice({type = DECIMAL(12,2)})}
    %3 = dbq.fence %0, %1 computes : [@t30::@c0({type = VARCHAR}),@t30::@c1({type = DECIMAL(12,2)}),@t30::@c2({type = INTEGER}),@t30::@c3({type = DOUBLE}),@t8::@c0({type = DOUBLE}),@t10::@c0({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @customer::@c_phone : VARCHAR
      duck.projection @customer::@c_acctbal : DECIMAL(12,2)
      duck.projection @customer::@c_custkey : INTEGER
      duck.projection #[8.0] : DOUBLE
      duck.filter ('substring'(@customer::@c_phone, CAST(1 AS BIGINT), CAST(2 AS BIGINT)) IN (CAST('13' AS VARCHAR), CAST('31' AS VARCHAR), CAST('23' AS VARCHAR), CAST('29' AS VARCHAR), CAST('30' AS VARCHAR), CAST('18' AS VARCHAR), CAST('17' AS VARCHAR))) : BOOLEAN
      duck.filter (CAST(@customer::@c_acctbal AS DOUBLE) > SUBQUERY) : BOOLEAN
      duck.projection avg(c_acctbal) : DOUBLE
      duck.aggregate avg(@customer_2::@c_acctbal) : DOUBLE
      duck.filter (@customer_2::@c_acctbal > CAST(0.00 AS DECIMAL(12,2))) : BOOLEAN
      duck.filter ('substring'(@customer_2::@c_phone, CAST(1 AS BIGINT), CAST(2 AS BIGINT)) IN (CAST('13' AS VARCHAR), CAST('31' AS VARCHAR), CAST('23' AS VARCHAR), CAST('29' AS VARCHAR), CAST('30' AS VARCHAR), CAST('18' AS VARCHAR), CAST('17' AS VARCHAR))) : BOOLEAN
      tuples.return
    }
    %4 = dbq.fence %2 computes : [@t37::@c0({type = VARCHAR}),@t37::@c1({type = DECIMAL(12,2)}),@t37::@c2({type = INTEGER}),@t37::@c3({type = DOUBLE}),@t37::@c4({type = BOOLEAN}),@t33::@c0({type = INTEGER}),@t35::@c0({type = VARCHAR}),@t35::@c1({type = DECIMAL(12,2)}),@t35::@c2({type = INTEGER}),@t35::@c3({type = DOUBLE}),@t36::@c0({type = VARCHAR}),@t36::@c1({type = DECIMAL(12,2)}),@t36::@c2({type = INTEGER}),@t36::@c3({type = DOUBLE}),@t36::@c4({type = BOOLEAN}),@t21::@c0({type = BOOLEAN}),@t32::@c0({type = VARCHAR}),@t32::@c1({type = DECIMAL(12,2)}),@t32::@c2({type = INTEGER}),@t32::@c3({type = DOUBLE}),@t15::@c0({type = INTEGER}),@t15::@c1({type = INTEGER}),@t15::@c2({type = VARCHAR}),@t15::@c3({type = DECIMAL(12,2)}),@t15::@c4({type = DATE}),@t15::@c5({type = VARCHAR}),@t15::@c6({type = VARCHAR}),@t15::@c7({type = INTEGER}),@t15::@c8({type = VARCHAR}),@t15::@c9({type = INTEGER}),@t28::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection #[36.0] : VARCHAR
      duck.projection #[36.1] : DECIMAL(12,2)
      duck.projection #[36.2] : INTEGER
      duck.projection #[36.3] : DOUBLE
      duck.projection #[36.4] : BOOLEAN
      duck.aggregate #[0.2] : INTEGER
      duck.projection #[32.0] : VARCHAR
      duck.projection #[32.1] : DECIMAL(12,2)
      duck.projection #[32.2] : INTEGER
      duck.projection #[32.3] : DOUBLE
      duck.projection #[21.0] : BOOLEAN
      duck.comparison_join mark (c_custkey IS NOT DISTINCT FROM c_custkey) : BOOLEAN
      duck.projection @orders::@o_orderkey : INTEGER
      duck.projection @orders::@o_custkey : INTEGER
      duck.projection @orders::@o_orderstatus : VARCHAR
      duck.projection @orders::@o_totalprice : DECIMAL(12,2)
      duck.projection @orders::@o_orderdate : DATE
      duck.projection @orders::@o_orderpriority : VARCHAR
      duck.projection @orders::@o_clerk : VARCHAR
      duck.projection @orders::@o_shippriority : INTEGER
      duck.projection @orders::@o_comment : VARCHAR
      duck.projection @orders::@o_custkey : INTEGER
      duck.comparison_join semi (@orders::@o_custkey = c_custkey) : BOOLEAN
      tuples.return
    }
    %5 = dbq.fence %3, %4 computes : [@out::@cntrycode({type = VARCHAR}),@out::@numcust({type = BIGINT}),@out::@totacctbal({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection cntrycode : VARCHAR
      duck.projection numcust : BIGINT
      duck.projection totacctbal : DECIMAL(38,2)
      duck.aggregate cntrycode : VARCHAR
      duck.aggregate count_star() : BIGINT
      duck.aggregate sum(c_acctbal) : DECIMAL(38,2)
      duck.projection 'substring'(@t37::@c0, CAST(1 AS BIGINT), CAST(2 AS BIGINT)) : VARCHAR
      duck.projection @t37::@c1 : DECIMAL(12,2)
      duck.filter (NOT @t37::@c4) : BOOLEAN
      tuples.return
    }
    dbq.result %5 [@out::@cntrycode,@out::@numcust,@out::@totacctbal] => ["cntrycode", "numcust", "totacctbal"] {result_id = 0 : i32, workers = 8}
    return
  }
}
