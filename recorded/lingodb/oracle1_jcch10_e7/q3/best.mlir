module {
  dbq.table @customer {columns = {c_custkey = i32, c_mktsegment = !db.char<10>}, indexes = {customer.pk = ["c_custkey"]}}
  dbq.table @lineitem {columns = {l_discount = !db.decimal<12, 2>, l_extendedprice = !db.decimal<12, 2>, l_orderkey = i32, l_shipdate = !db.date<day>}, indexes = {lineitem.pk = ["l_orderkey", "l_linenumber"]}}
  dbq.table @orders {columns = {o_custkey = i32, o_orderdate = !db.date<day>, o_orderkey = i32, o_shippriority = i32}, indexes = {orders.pk = ["o_orderkey"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["c_mktsegment == 'MACHINERY'"], rows = 332519.53125 : f64, table_identifier = "customer", total_rows = 1.500000e+06 : f64} strategy = full columns: {c_custkey => @customer::@c_custkey({type = i32}), c_mktsegment => @customer::@c_mktsegment({type = !db.char<10>})} datasource: "0000FEFF00000100000000000000FEFF00000C00000000000000635F6D6B747365676D656E7400000100000000000000000001000200000200030000000000000000000300040009000000000000004D414348494E4552590400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["o_orderdate < '1993-05-29'"], rows = 3603515.625 : f64, table_identifier = "orders", total_rows = 1.500000e+07 : f64} strategy = full columns: {o_custkey => @orders::@o_custkey({type = i32}), o_orderdate => @orders::@o_orderdate({type = !db.date<day>}), o_orderkey => @orders::@o_orderkey({type = i32}), o_shippriority => @orders::@o_shippriority({type = i32})} datasource: "0000FEFF00000100000000000000FEFF00000B000000000000006F5F6F72646572646174650000010000000000000000000100020002020003000000000000000000030004000A00000000000000313939332D30352D32390400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["l_shipdate > '1993-05-29'"], rows = 0x41877825F0000000 : f64, table_identifier = "lineitem", total_rows = 6.000000e+07 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = !db.decimal<12, 2>}), l_extendedprice => @lineitem::@l_extendedprice({type = !db.decimal<12, 2>}), l_orderkey => @lineitem::@l_orderkey({type = i32}), l_shipdate => @lineitem::@l_shipdate({type = !db.date<day>})} datasource: "0000FEFF00000100000000000000FEFF00000A000000000000006C5F73686970646174650000010000000000000000000100020004020003000000000000000000030004000A00000000000000313939332D30352D32390400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.join inner %0, %1  on [@customer::@c_custkey] = [@orders::@o_custkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 756048.96062400006 : f64}
    %4 = dbq.groupjoin %3, %2 behavior = inner [@orders::@o_orderkey] = [@lineitem::@l_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    } mapped : [@aggMap::@tmp_attr_u_1({type = !db.decimal<33, 4>})] (%arg0: !tuples.tuple){
      %6 = db.constant(1 : i32) : !db.decimal<21, 2>
      %7 = tuples.getcol %arg0 @lineitem::@l_extendedprice : !db.decimal<12, 2>
      %8 = tuples.getcol %arg0 @lineitem::@l_discount : !db.decimal<12, 2>
      %9 = db.cast %8 : !db.decimal<12, 2> -> !db.decimal<21, 2>
      %10 = db.sub %6 : !db.decimal<21, 2>, %9 : !db.decimal<21, 2>
      %11 = db.mul %7 : !db.decimal<12, 2>, %10 : !db.decimal<21, 2>
      tuples.return %11 : !db.decimal<33, 4>
    } computes : [@tmp_attr::@sum_0({type = !db.decimal<33, 4>}),@aggr::@o_shippriority({type = i32}),@aggr::@o_orderdate({type = !db.date<day>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %6 = relalg.aggrfn sum @aggMap::@tmp_attr_u_1 %arg0 : !db.decimal<33, 4>
      %7 = relalg.aggrfn any @orders::@o_shippriority %arg0 : i32
      %8 = relalg.aggrfn any @orders::@o_orderdate %arg0 : !db.date<day>
      tuples.return %6, %7, %8 : !db.decimal<33, 4>, i32, !db.date<day>
    }
    %5 = dbq.topk 10 %4 [(@tmp_attr::@sum_0,desc),(@aggr::@o_orderdate,asc)] strategy = heap
    dbq.result %5 [@lineitem::@l_orderkey,@tmp_attr::@sum_0,@aggr::@o_orderdate,@aggr::@o_shippriority] => ["l_orderkey", "revenue", "o_orderdate", "o_shippriority"] : !subop.local_table<[l_orderkey$0 : i32, sum_0$0 : !db.decimal<33, 4>, o_orderdate$0 : !db.date<day>, o_shippriority$0 : i32], ["l_orderkey", "revenue", "o_orderdate", "o_shippriority"]> {result_id = 0 : i32}
    return
  }
}

