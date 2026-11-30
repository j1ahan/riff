module {
  dbq.table @customer {columns = {c_acctbal = !db.decimal<12, 2>, c_address = !db.string, c_comment = !db.string, c_custkey = i32, c_name = !db.string, c_nationkey = i32, c_phone = !db.char<15>}, indexes = {customer.pk = ["c_custkey"]}}
  dbq.table @lineitem {columns = {l_discount = !db.decimal<12, 2>, l_extendedprice = !db.decimal<12, 2>, l_orderkey = i32, l_returnflag = !db.char<1>}, indexes = {lineitem.pk = ["l_orderkey", "l_linenumber"]}}
  dbq.table @nation {columns = {n_name = !db.char<25>, n_nationkey = i32}, indexes = {nation.pk = ["n_nationkey"]}}
  dbq.table @orders {columns = {o_custkey = i32, o_orderdate = !db.date<day>, o_orderkey = i32}, indexes = {orders.pk = ["o_orderkey"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1.500000e+06 : f64, table_identifier = "customer", total_rows = 1.500000e+06 : f64} strategy = full columns: {c_acctbal => @customer::@c_acctbal({type = !db.decimal<12, 2>}), c_address => @customer::@c_address({type = !db.string}), c_comment => @customer::@c_comment({type = !db.string}), c_custkey => @customer::@c_custkey({type = i32}), c_name => @customer::@c_name({type = !db.string}), c_nationkey => @customer::@c_nationkey({type = i32}), c_phone => @customer::@c_phone({type = !db.char<15>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["o_orderdate >= '1993-10-01'", "o_orderdate < '1994-01-01'"], rows = 688476.5625 : f64, table_identifier = "orders", total_rows = 1.500000e+07 : f64} strategy = full columns: {o_custkey => @orders::@o_custkey({type = i32}), o_orderdate => @orders::@o_orderdate({type = !db.date<day>}), o_orderkey => @orders::@o_orderkey({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000B000000000000006F5F6F72646572646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000313939332D31302D30310400050000000000000000000500060000000000000000000600FFFFFEFF00000B000000000000006F5F6F72646572646174650000010000000000000000000100020002020003000000000000000000030004000A00000000000000313939342D30312D30310400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["l_returnflag == 'R'"], rows = 13942070.6796875 : f64, table_identifier = "lineitem", total_rows = 0x418C9A8420000000 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = !db.decimal<12, 2>}), l_extendedprice => @lineitem::@l_extendedprice({type = !db.decimal<12, 2>}), l_orderkey => @lineitem::@l_orderkey({type = i32}), l_returnflag => @lineitem::@l_returnflag({type = !db.char<1>})} datasource: "0000FEFF00000100000000000000FEFF00000C000000000000006C5F72657475726E666C61670000010000000000000000000100020000020003000000000000000000030004000100000000000000520400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.join inner %1, %2  on [@orders::@o_orderkey] = [@lineitem::@l_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 639919.25971221924 : f64}
    %4 = dbq.join inner %3, %0  on [@orders::@o_custkey] = [@customer::@c_custkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 639919.25971221924 : f64}
    %5 = dbq.scan  {rows = 2.500000e+01 : f64, table_identifier = "nation", total_rows = 2.500000e+01 : f64} strategy = full columns: {n_name => @nation::@n_name({type = !db.char<25>}), n_nationkey => @nation::@n_nationkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %6 = dbq.join inner %5, %4  on [@nation::@n_nationkey] = [@customer::@c_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 639919.25971221924 : f64}
    %7 = dbq.map %6 computes : [@aggMap::@tmp_attr_u_1({type = !db.decimal<33, 4>})] (%arg0: !tuples.tuple){
      %10 = db.constant(1 : i32) : !db.decimal<21, 2>
      %11 = tuples.getcol %arg0 @lineitem::@l_extendedprice : !db.decimal<12, 2>
      %12 = tuples.getcol %arg0 @lineitem::@l_discount : !db.decimal<12, 2>
      %13 = db.cast %12 : !db.decimal<12, 2> -> !db.decimal<21, 2>
      %14 = db.sub %10 : !db.decimal<21, 2>, %13 : !db.decimal<21, 2>
      %15 = db.mul %11 : !db.decimal<12, 2>, %14 : !db.decimal<21, 2>
      tuples.return %15 : !db.decimal<33, 4>
    } attributes {rows = 639919.25971221924 : f64}
    %8 = dbq.aggregate %7 [@customer::@c_custkey] computes : [@tmp_attr::@sum_0({type = !db.decimal<33, 4>}),@aggr::@c_comment({type = !db.string}),@aggr::@c_name({type = !db.string}),@aggr::@c_acctbal({type = !db.decimal<12, 2>}),@aggr::@c_phone({type = !db.char<15>}),@aggr::@n_name({type = !db.char<25>}),@aggr::@c_address({type = !db.string})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %10 = relalg.aggrfn sum @aggMap::@tmp_attr_u_1 %arg0 : !db.decimal<33, 4>
      %11 = relalg.aggrfn any @customer::@c_comment %arg0 : !db.string
      %12 = relalg.aggrfn any @customer::@c_name %arg0 : !db.string
      %13 = relalg.aggrfn any @customer::@c_acctbal %arg0 : !db.decimal<12, 2>
      %14 = relalg.aggrfn any @customer::@c_phone %arg0 : !db.char<15>
      %15 = relalg.aggrfn any @nation::@n_name %arg0 : !db.char<25>
      %16 = relalg.aggrfn any @customer::@c_address %arg0 : !db.string
      tuples.return %10, %11, %12, %13, %14, %15, %16 : !db.decimal<33, 4>, !db.string, !db.string, !db.decimal<12, 2>, !db.char<15>, !db.char<25>, !db.string
    } strategy = hash attributes {rows = 639919.25971221924 : f64}
    %9 = dbq.topk 20 %8 [(@tmp_attr::@sum_0,desc)] strategy = heap
    dbq.result %9 [@customer::@c_custkey,@aggr::@c_name,@tmp_attr::@sum_0,@aggr::@c_acctbal,@aggr::@n_name,@aggr::@c_address,@aggr::@c_phone,@aggr::@c_comment] => ["c_custkey", "c_name", "revenue", "c_acctbal", "n_name", "c_address", "c_phone", "c_comment"] : !subop.local_table<[c_custkey$0 : i32, c_name$0 : !db.string, sum_0$0 : !db.decimal<33, 4>, c_acctbal$0 : !db.decimal<12, 2>, n_name$0 : !db.char<25>, c_address$0 : !db.string, c_phone$0 : !db.char<15>, c_comment$0 : !db.string], ["c_custkey", "c_name", "revenue", "c_acctbal", "n_name", "c_address", "c_phone", "c_comment"]> {result_id = 0 : i32}
    return
  }
}

