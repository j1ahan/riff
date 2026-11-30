module {
  dbq.table @lineitem {columns = {l_commitdate = !db.date<day>, l_orderkey = i32, l_receiptdate = !db.date<day>, l_suppkey = i32}, indexes = {lineitem.pk = ["l_orderkey", "l_linenumber"]}}
  dbq.table @nation {columns = {n_name = !db.char<25>, n_nationkey = i32}, indexes = {nation.pk = ["n_nationkey"]}}
  dbq.table @orders {columns = {o_orderkey = i32, o_orderstatus = !db.char<1>}, indexes = {orders.pk = ["o_orderkey"]}}
  dbq.table @supplier {columns = {s_name = !db.char<25>, s_nationkey = i32, s_suppkey = i32}, indexes = {supplier.pk = ["s_suppkey"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1.000000e+05 : f64, table_identifier = "supplier", total_rows = 1.000000e+05 : f64} strategy = full columns: {s_name => @supplier::@s_name({type = !db.char<25>}), s_nationkey => @supplier::@s_nationkey({type = i32}), s_suppkey => @supplier::@s_suppkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {rows = 0x418C9A8420000000 : f64, table_identifier = "lineitem", total_rows = 0x418C9A8420000000 : f64} strategy = full columns: {l_commitdate => @l1::@l_commitdate({type = !db.date<day>}), l_orderkey => @l1::@l_orderkey({type = i32}), l_receiptdate => @l1::@l_receiptdate({type = !db.date<day>}), l_suppkey => @l1::@l_suppkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.filter %1 (%arg0: !tuples.tuple){
      %15 = tuples.getcol %arg0 @l1::@l_receiptdate : !db.date<day>
      %16 = tuples.getcol %arg0 @l1::@l_commitdate : !db.date<day>
      %17 = db.compare gt %15 : !db.date<day>, %16 : !db.date<day>
      tuples.return %17 : i1
    } attributes {evaluationCost = 3.000000e+00 : f64, rows = 0x4182160C20000000 : f64, selectivity = 0.63671875 : f64}
    %3 = dbq.scan  {pushdown = ["o_orderstatus == 'F'"], rows = 7075195.3125 : f64, table_identifier = "orders", total_rows = 1.500000e+07 : f64} strategy = full columns: {o_orderkey => @orders::@o_orderkey({type = i32}), o_orderstatus => @orders::@o_orderstatus({type = !db.char<1>})} datasource: "0000FEFF00000100000000000000FEFF00000D000000000000006F5F6F726465727374617475730000010000000000000000000100020000020003000000000000000000030004000100000000000000460400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {pushdown = ["n_name == 'SAUDI ARABIA'"], rows = 1.000000e+00 : f64, table_identifier = "nation", total_rows = 2.500000e+01 : f64} strategy = full columns: {n_name => @nation::@n_name({type = !db.char<25>}), n_nationkey => @nation::@n_nationkey({type = i32})} datasource: "0000FEFF00000100000000000000FEFF000006000000000000006E5F6E616D650000010000000000000000000100020000020003000000000000000000030004000C000000000000005341554449204152414249410400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.join inner %4, %0  on [@nation::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4.000000e+03 : f64}
    %6 = dbq.join inner %5, %2  on [@supplier::@s_suppkey] = [@l1::@l_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1517173.9200000002 : f64}
    %7 = dbq.join inner %6, %3  on [@l1::@l_orderkey] = [@orders::@o_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 739286.88941875205 : f64}
    %8 = dbq.scan  {rows = 0x418C9A8420000000 : f64, table_identifier = "lineitem", total_rows = 0x418C9A8420000000 : f64} strategy = full columns: {l_orderkey => @l2::@l_orderkey({type = i32}), l_suppkey => @l2::@l_suppkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %9 = dbq.scan  {rows = 0x418C9A8420000000 : f64, table_identifier = "lineitem", total_rows = 0x418C9A8420000000 : f64} strategy = full columns: {l_commitdate => @l3::@l_commitdate({type = !db.date<day>}), l_orderkey => @l3::@l_orderkey({type = i32}), l_receiptdate => @l3::@l_receiptdate({type = !db.date<day>}), l_suppkey => @l3::@l_suppkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %10 = dbq.filter %9 (%arg0: !tuples.tuple){
      %15 = tuples.getcol %arg0 @l3::@l_receiptdate : !db.date<day>
      %16 = tuples.getcol %arg0 @l3::@l_commitdate : !db.date<day>
      %17 = db.compare gt %15 : !db.date<day>, %16 : !db.date<day>
      tuples.return %17 : i1
    } attributes {evaluationCost = 3.000000e+00 : f64, rows = 38194244.046875 : f64, selectivity = 0.63671875 : f64}
    %11 = dbq.join anti %7, %10  on [@l1::@l_orderkey] = [@l3::@l_orderkey] (%arg0: !tuples.tuple){
      %15 = tuples.getcol %arg0 @l3::@l_suppkey : i32
      %16 = tuples.getcol %arg0 @l1::@l_suppkey : i32
      %17 = db.compare neq %15 : i32, %16 : i32
      tuples.return %17 : i1
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0.000000e+00 : f64}
    %12 = dbq.join semi %11, %8  on [@l1::@l_orderkey] = [@l2::@l_orderkey] (%arg0: !tuples.tuple){
      %15 = tuples.getcol %arg0 @l2::@l_suppkey : i32
      %16 = tuples.getcol %arg0 @l1::@l_suppkey : i32
      %17 = db.compare neq %15 : i32, %16 : i32
      tuples.return %17 : i1
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0.000000e+00 : f64}
    %13 = dbq.aggregate %12 [@supplier::@s_name] computes : [@tmp_attr::@count_0({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %15 = relalg.count %arg0
      tuples.return %15 : i64
    } strategy = hash attributes {rows = 0.000000e+00 : f64}
    %14 = dbq.topk 100 %13 [(@tmp_attr::@count_0,desc),(@supplier::@s_name,asc)] strategy = heap
    dbq.result %14 [@supplier::@s_name,@tmp_attr::@count_0] => ["s_name", "numwait"] : !subop.local_table<[s_name$0 : !db.char<25>, count_0$0 : i64], ["s_name", "numwait"]> {result_id = 0 : i32}
    return
  }
}

