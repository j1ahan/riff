module {
  dbq.table @customer {columns = {c_acctbal = !db.decimal<12, 2>, c_custkey = i32, c_phone = !db.char<15>}, indexes = {customer.pk = ["c_custkey"]}}
  dbq.table @orders {columns = {o_custkey = i32}, indexes = {orders.pk = ["o_orderkey"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1.500000e+06 : f64, table_identifier = "customer", total_rows = 1.500000e+06 : f64} strategy = full columns: {c_acctbal => @customer::@c_acctbal({type = !db.decimal<12, 2>}), c_custkey => @customer::@c_custkey({type = i32}), c_phone => @customer::@c_phone({type = !db.char<15>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["c_acctbal > '0.00'"], rows = 1368164.0625 : f64, table_identifier = "customer", total_rows = 1.500000e+06 : f64} strategy = full columns: {c_acctbal => @customer_u_1::@c_acctbal({type = !db.decimal<12, 2>}), c_phone => @customer_u_1::@c_phone({type = !db.char<15>})} datasource: "0000FEFF00000100000000000000FEFF00000900000000000000635F6163637462616C0000010000000000000000000100020004020003000000000000000000030004000400000000000000302E30300400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.filter %1 (%arg0: !tuples.tuple){
      %14 = db.constant("16") : !db.string
      %15 = db.constant("24") : !db.string
      %16 = db.constant("80") : !db.string
      %17 = db.constant("70") : !db.string
      %18 = db.constant("60") : !db.string
      %19 = db.constant("50") : !db.string
      %20 = db.constant("40") : !db.string
      %21 = db.constant(2 : i32) : i32
      %22 = db.constant(1 : i32) : i32
      %23 = tuples.getcol %arg0 @customer_u_1::@c_phone : !db.char<15>
      %24 = db.runtime_call "Substring"(%23, %22, %21) : (!db.char<15>, i32, i32) -> !db.char<15>
      %25 = db.cast %24 : !db.char<15> -> !db.string
      %26 = db.oneof %25 : !db.string ? %20, %19, %18, %17, %16, %15, %14 : !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string
      tuples.return %26 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.089490e+05 : f64}
    %3 = dbq.aggregate %2 [] computes : [@aggr_rw::@rw0({type = !db.nullable<!db.decimal<12, 2>>}),@aggr_rw::@rw1({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %14 = relalg.aggrfn sum @customer_u_1::@c_acctbal %arg0 : !db.nullable<!db.decimal<12, 2>>
      %15 = relalg.aggrfn count @customer_u_1::@c_acctbal %arg0 : i64
      tuples.return %14, %15 : !db.nullable<!db.decimal<12, 2>>, i64
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %4 = dbq.map %3 computes : [@tmp_attr_u_2::@avg_2({type = !db.nullable<!db.decimal<31, 21>>})] (%arg0: !tuples.tuple){
      %14 = tuples.getcol %arg0 @aggr_rw::@rw0 : !db.nullable<!db.decimal<12, 2>>
      %15 = tuples.getcol %arg0 @aggr_rw::@rw1 : i64
      %16 = db.cast %15 : i64 -> !db.decimal<19, 0>
      %17 = db.div %14 : !db.nullable<!db.decimal<12, 2>>, %16 : !db.decimal<19, 0>
      tuples.return %17 : !db.nullable<!db.decimal<31, 21>>
    } attributes {rows = 1.000000e+00 : f64}
    %5 = dbq.scan  {rows = 1.500000e+07 : f64, table_identifier = "orders", total_rows = 1.500000e+07 : f64} strategy = full columns: {o_custkey => @orders::@o_custkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %6 = dbq.filter %0 (%arg0: !tuples.tuple){
      %14 = db.constant("16") : !db.string
      %15 = db.constant("24") : !db.string
      %16 = db.constant("80") : !db.string
      %17 = db.constant("70") : !db.string
      %18 = db.constant("60") : !db.string
      %19 = db.constant("50") : !db.string
      %20 = db.constant("40") : !db.string
      %21 = db.constant(2 : i32) : i32
      %22 = db.constant(1 : i32) : i32
      %23 = tuples.getcol %arg0 @customer::@c_phone : !db.char<15>
      %24 = db.runtime_call "Substring"(%23, %22, %21) : (!db.char<15>, i32, i32) -> !db.char<15>
      %25 = db.cast %24 : !db.char<15> -> !db.string
      %26 = db.oneof %25 : !db.string ? %20, %19, %18, %17, %16, %15, %14 : !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string
      tuples.return %26 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.197970e+05 : f64}
    %7 = dbq.filter %4 (%arg0: !tuples.tuple){
      %14 = tuples.getcol %arg0 @tmp_attr_u_2::@avg_2 : !db.nullable<!db.decimal<31, 21>>
      %15 = db.isnull %14 : <!db.decimal<31, 21>>
      %16 = db.not %15 : i1
      tuples.return %16 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.000000e+00 : f64}
    %8 = dbq.map %7 computes : [@tmp_attr_u_2::@avg_2__notnullsel({type = !db.decimal<31, 21>})] (%arg0: !tuples.tuple){
      %14 = tuples.getcol %arg0 @tmp_attr_u_2::@avg_2 : !db.nullable<!db.decimal<31, 21>>
      %15 = db.nullable_get_val %14 : <!db.decimal<31, 21>>
      tuples.return %15 : !db.decimal<31, 21>
    }
    %9 = dbq.join anti %6, %5  on [@customer::@c_custkey] = [@orders::@o_custkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0.000000e+00 : f64}
    %10 = dbq.join inner %9, %8  (%arg0: !tuples.tuple){
      %14 = tuples.getcol %arg0 @customer::@c_acctbal : !db.decimal<12, 2>
      %15 = db.cast %14 : !db.decimal<12, 2> -> !db.decimal<31, 21>
      %16 = tuples.getcol %arg0 @tmp_attr_u_2::@avg_2__notnullsel : !db.decimal<31, 21>
      %17 = db.compare gt %15 : !db.decimal<31, 21>, %16 : !db.decimal<31, 21>
      tuples.return %17 : i1
    }  strategy = nested_loop build = left attributes {rows = 0.000000e+00 : f64}
    %11 = dbq.map %10 computes : [@tmp_attr_u_3::@cntrycode({type = !db.char<15>})] (%arg0: !tuples.tuple){
      %14 = db.constant(2 : i32) : i32
      %15 = db.constant(1 : i32) : i32
      %16 = tuples.getcol %arg0 @customer::@c_phone : !db.char<15>
      %17 = db.runtime_call "Substring"(%16, %15, %14) : (!db.char<15>, i32, i32) -> !db.char<15>
      tuples.return %17 : !db.char<15>
    } attributes {rows = 0.000000e+00 : f64}
    %12 = dbq.aggregate %11 [@tmp_attr_u_3::@cntrycode] computes : [@tmp_attr_u_5::@count_4({type = i64}),@tmp_attr_u_4::@sum_5({type = !db.decimal<12, 2>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %14 = relalg.count %arg0
      %15 = relalg.aggrfn sum @customer::@c_acctbal %arg0 : !db.decimal<12, 2>
      tuples.return %14, %15 : i64, !db.decimal<12, 2>
    } strategy = hash attributes {rows = 0.000000e+00 : f64}
    %13 = dbq.sort %12 [(@tmp_attr_u_3::@cntrycode,asc)] {rows = 0.000000e+00 : f64}
    dbq.result %13 [@tmp_attr_u_3::@cntrycode,@tmp_attr_u_5::@count_4,@tmp_attr_u_4::@sum_5] => ["cntrycode", "numcust", "totacctbal"] : !subop.local_table<[cntrycode$0 : !db.char<15>, count_4$0 : i64, sum_5$0 : !db.decimal<12, 2>], ["cntrycode", "numcust", "totacctbal"]> {result_id = 0 : i32}
    return
  }
}

