module {
  dbq.table @lineitem {columns = {l_commitdate = !db.date<day>, l_orderkey = i32, l_receiptdate = !db.date<day>}, indexes = {lineitem.pk = ["l_orderkey", "l_linenumber"]}}
  dbq.table @orders {columns = {o_orderdate = !db.date<day>, o_orderkey = i32, o_orderpriority = !db.char<15>}, indexes = {orders.pk = ["o_orderkey"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["o_orderdate >= '1994-05-01'", "o_orderdate < '1994-08-01'"], rows = 1933593.75 : f64, table_identifier = "orders", total_rows = 1.500000e+07 : f64} strategy = full columns: {o_orderdate => @orders::@o_orderdate({type = !db.date<day>}), o_orderkey => @orders::@o_orderkey({type = i32}), o_orderpriority => @orders::@o_orderpriority({type = !db.char<15>})} datasource: "0000FEFF00000200000000000000FEFF00000B000000000000006F5F6F72646572646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000313939342D30352D30310400050000000000000000000500060000000000000000000600FFFFFEFF00000B000000000000006F5F6F72646572646174650000010000000000000000000100020002020003000000000000000000030004000A00000000000000313939342D30382D30310400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {rows = 6.000000e+07 : f64, table_identifier = "lineitem", total_rows = 6.000000e+07 : f64} strategy = full columns: {l_commitdate => @lineitem::@l_commitdate({type = !db.date<day>}), l_orderkey => @lineitem::@l_orderkey({type = i32}), l_receiptdate => @lineitem::@l_receiptdate({type = !db.date<day>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.filter %1 (%arg0: !tuples.tuple){
      %6 = tuples.getcol %arg0 @lineitem::@l_commitdate : !db.date<day>
      %7 = tuples.getcol %arg0 @lineitem::@l_receiptdate : !db.date<day>
      %8 = db.compare lt %6 : !db.date<day>, %7 : !db.date<day>
      tuples.return %8 : i1
    } attributes {evaluationCost = 3.000000e+00 : f64, rows = 0x4182171A90000000 : f64, selectivity = 0.6279296875 : f64}
    %3 = dbq.join semi %0, %2  on [@orders::@o_orderkey] = [@lineitem::@l_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0x413A074100000000 : f64}
    %4 = dbq.aggregate %3 [@orders::@o_orderpriority] computes : [@tmp_attr::@count_0({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %6 = relalg.count %arg0
      tuples.return %6 : i64
    } strategy = hash attributes {rows = 0x413A074100000000 : f64}
    %5 = dbq.sort %4 [(@orders::@o_orderpriority,asc)] {rows = 0x413A074100000000 : f64}
    dbq.result %5 [@orders::@o_orderpriority,@tmp_attr::@count_0] => ["o_orderpriority", "order_count"] : !subop.local_table<[o_orderpriority$0 : !db.char<15>, count_0$0 : i64], ["o_orderpriority", "order_count"]> {result_id = 0 : i32}
    return
  }
}

