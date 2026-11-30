module {
  dbq.table @lineitem {columns = {l_commitdate = !db.date<day>, l_orderkey = i32, l_receiptdate = !db.date<day>, l_shipdate = !db.date<day>, l_shipmode = !db.char<10>}, indexes = {lineitem.pk = ["l_orderkey", "l_linenumber"]}}
  dbq.table @orders {columns = {o_orderkey = i32, o_orderpriority = !db.char<15>}, indexes = {orders.pk = ["o_orderkey"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1.500000e+07 : f64, table_identifier = "orders", total_rows = 1.500000e+07 : f64} strategy = full columns: {o_orderkey => @orders::@o_orderkey({type = i32}), o_orderpriority => @orders::@o_orderpriority({type = !db.char<15>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["l_receiptdate >= '1994-01-01'", "l_receiptdate < '1995-01-01'", "l_shipmode in ('RAIL', 'REG AIR')"], rows = 7441406.25 : f64, table_identifier = "lineitem", total_rows = 6.000000e+07 : f64} strategy = full columns: {l_commitdate => @lineitem::@l_commitdate({type = !db.date<day>}), l_orderkey => @lineitem::@l_orderkey({type = i32}), l_receiptdate => @lineitem::@l_receiptdate({type = !db.date<day>}), l_shipdate => @lineitem::@l_shipdate({type = !db.date<day>}), l_shipmode => @lineitem::@l_shipmode({type = !db.char<10>})} datasource: "0000FEFF00000300000000000000FEFF00000D000000000000006C5F72656365697074646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000313939342D30312D30310400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006C5F72656365697074646174650000010000000000000000000100020002020003000000000000000000030004000A00000000000000313939352D30312D30310400050000000000000000000500060000000000000000000600FFFFFEFF00000A000000000000006C5F736869706D6F6465000001000000000000000000010002000702000300010000000000000003000400000000000000000004000500000000000000000005000600020000000000000004000000000000005241494C0700000000000000524547204149520600FFFF0000FFFF0000"
    %2 = dbq.filter %1 (%arg0: !tuples.tuple){
      %8 = tuples.getcol %arg0 @lineitem::@l_shipdate : !db.date<day>
      %9 = tuples.getcol %arg0 @lineitem::@l_commitdate : !db.date<day>
      %10 = db.compare lt %8 : !db.date<day>, %9 : !db.date<day>
      tuples.return %10 : i1
    } attributes {evaluationCost = 3.000000e+00 : f64, rows = 7.880950e+05 : f64, selectivity = 0.49609375 : f64}
    %3 = dbq.filter %2 (%arg0: !tuples.tuple){
      %8 = tuples.getcol %arg0 @lineitem::@l_commitdate : !db.date<day>
      %9 = tuples.getcol %arg0 @lineitem::@l_receiptdate : !db.date<day>
      %10 = db.compare lt %8 : !db.date<day>, %9 : !db.date<day>
      tuples.return %10 : i1
    } attributes {evaluationCost = 3.000000e+00 : f64, rows = 7.880950e+05 : f64, selectivity = 0.6279296875 : f64}
    %4 = dbq.join inner %3, %0  on [@lineitem::@l_orderkey] = [@orders::@o_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7.880950e+05 : f64}
    %5 = dbq.map %4 computes : [@aggMap::@tmp_attr_u_2({type = i32}),@aggMap::@tmp_attr_u_3({type = i32})] (%arg0: !tuples.tuple){
      %8 = db.constant("2-HIGH") : !db.string
      %9 = db.constant("1-URGENT") : !db.string
      %10 = tuples.getcol %arg0 @orders::@o_orderpriority : !db.char<15>
      %11 = db.cast %10 : !db.char<15> -> !db.string
      %12 = db.compare eq %11 : !db.string, %9 : !db.string
      %13 = db.compare eq %11 : !db.string, %8 : !db.string
      %14 = db.or %12, %13 : i1, i1
      %15 = db.derive_truth %14 : i1
      %16 = arith.extui %15 : i1 to i32
      %17 = db.compare neq %11 : !db.string, %9 : !db.string
      %18 = db.compare neq %11 : !db.string, %8 : !db.string
      %19 = db.and %17, %18 : i1, i1
      %20 = db.derive_truth %19 : i1
      %21 = arith.extui %20 : i1 to i32
      tuples.return %16, %21 : i32, i32
    } attributes {rows = 7.880950e+05 : f64}
    %6 = dbq.aggregate %5 [@lineitem::@l_shipmode] computes : [@tmp_attr_u_1::@sum_0({type = i32}),@tmp_attr::@sum_1({type = i32})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %8 = relalg.aggrfn sum @aggMap::@tmp_attr_u_2 %arg0 : i32
      %9 = relalg.aggrfn sum @aggMap::@tmp_attr_u_3 %arg0 : i32
      tuples.return %8, %9 : i32, i32
    } strategy = hash attributes {rows = 7.880950e+05 : f64}
    %7 = dbq.sort %6 [(@lineitem::@l_shipmode,asc)] {rows = 7.880950e+05 : f64}
    dbq.result %7 [@lineitem::@l_shipmode,@tmp_attr_u_1::@sum_0,@tmp_attr::@sum_1] => ["l_shipmode", "high_line_count", "low_line_count"] : !subop.local_table<[l_shipmode$0 : !db.char<10>, sum_0$0 : i32, sum_1$0 : i32], ["l_shipmode", "high_line_count", "low_line_count"]> {result_id = 0 : i32}
    return
  }
}

