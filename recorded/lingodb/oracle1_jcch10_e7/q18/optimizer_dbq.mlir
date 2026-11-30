module {
  dbq.table @customer {columns = {c_custkey = i32, c_name = !db.string}, indexes = {customer.pk = ["c_custkey"]}}
  dbq.table @lineitem {columns = {l_orderkey = i32, l_quantity = !db.decimal<12, 2>}, indexes = {lineitem.pk = ["l_orderkey", "l_linenumber"]}}
  dbq.table @orders {columns = {o_custkey = i32, o_orderdate = !db.date<day>, o_orderkey = i32, o_totalprice = !db.decimal<12, 2>}, indexes = {orders.pk = ["o_orderkey"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1.500000e+06 : f64, table_identifier = "customer", total_rows = 1.500000e+06 : f64} strategy = full columns: {c_custkey => @customer::@c_custkey({type = i32}), c_name => @customer::@c_name({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {rows = 1.500000e+07 : f64, table_identifier = "orders", total_rows = 1.500000e+07 : f64} strategy = full columns: {o_custkey => @orders::@o_custkey({type = i32}), o_orderdate => @orders::@o_orderdate({type = !db.date<day>}), o_orderkey => @orders::@o_orderkey({type = i32}), o_totalprice => @orders::@o_totalprice({type = !db.decimal<12, 2>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.scan  {rows = 6.000000e+07 : f64, table_identifier = "lineitem", total_rows = 6.000000e+07 : f64} strategy = full columns: {l_orderkey => @lineitem::@l_orderkey({type = i32}), l_quantity => @lineitem::@l_quantity({type = !db.decimal<12, 2>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.scan  {pushdown = ["l_quantity <= 100"], rows = 6.000000e+07 : f64, table_identifier = "lineitem", total_rows = 6.000000e+07 : f64} strategy = full columns: {l_orderkey => @lineitem_u_1::@l_orderkey({type = i32}), l_quantity => @lineitem_u_1::@l_quantity({type = !db.decimal<12, 2>})} datasource: "0000FEFF00000100000000000000FEFF00000A000000000000006C5F7175616E7469747900000100000000000000000001000200030200030001000000000000000300040064000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.aggregate %3 [@lineitem_u_1::@l_orderkey] computes : [@tmp_attr::@sum_0({type = !db.decimal<12, 2>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %10 = relalg.aggrfn sum @lineitem_u_1::@l_quantity %arg0 : !db.decimal<12, 2>
      tuples.return %10 : !db.decimal<12, 2>
    } strategy = hash attributes {rows = 6.000000e+07 : f64}
    %5 = dbq.filter %4 (%arg0: !tuples.tuple){
      %10 = db.constant(813 : i32) : !db.decimal<12, 2>
      %11 = tuples.getcol %arg0 @tmp_attr::@sum_0 : !db.decimal<12, 2>
      %12 = db.compare gt %11 : !db.decimal<12, 2>, %10 : !db.decimal<12, 2>
      tuples.return %12 : i1
    } attributes {evaluationCost = 3.000000e+00 : f64, rows = 1.500000e+07 : f64}
    %6 = dbq.join semi %1, %5  on [@orders::@o_orderkey] = [@lineitem_u_1::@l_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 1.500000e+07 : f64}
    %7 = dbq.join inner %0, %6  on [@customer::@c_custkey] = [@orders::@o_custkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.500000e+07 : f64}
    %8 = dbq.groupjoin %7, %2 behavior = inner [@orders::@o_orderkey] = [@lineitem::@l_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    } mapped : [] (){
      tuples.return
    } computes : [@tmp_attr_u_1::@sum_1({type = !db.decimal<12, 2>}),@aggr::@c_name({type = !db.string}),@aggr::@c_custkey({type = i32}),@aggr::@o_totalprice({type = !db.decimal<12, 2>}),@aggr::@o_orderdate({type = !db.date<day>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %10 = relalg.aggrfn sum @lineitem::@l_quantity %arg0 : !db.decimal<12, 2>
      %11 = relalg.aggrfn any @customer::@c_name %arg0 : !db.string
      %12 = relalg.aggrfn any @customer::@c_custkey %arg0 : i32
      %13 = relalg.aggrfn any @orders::@o_totalprice %arg0 : !db.decimal<12, 2>
      %14 = relalg.aggrfn any @orders::@o_orderdate %arg0 : !db.date<day>
      tuples.return %10, %11, %12, %13, %14 : !db.decimal<12, 2>, !db.string, i32, !db.decimal<12, 2>, !db.date<day>
    }
    %9 = dbq.topk 100 %8 [(@aggr::@o_totalprice,desc),(@aggr::@o_orderdate,asc)] strategy = heap
    dbq.result %9 [@aggr::@c_name,@aggr::@c_custkey,@orders::@o_orderkey,@aggr::@o_orderdate,@aggr::@o_totalprice,@tmp_attr_u_1::@sum_1] => ["c_name", "c_custkey", "o_orderkey", "o_orderdate", "o_totalprice", "sum"] : !subop.local_table<[c_name$0 : !db.string, c_custkey$0 : i32, o_orderkey$0 : i32, o_orderdate$0 : !db.date<day>, o_totalprice$0 : !db.decimal<12, 2>, sum_1$0 : !db.decimal<12, 2>], ["c_name", "c_custkey", "o_orderkey", "o_orderdate", "o_totalprice", "sum"]> {result_id = 0 : i32}
    return
  }
}

