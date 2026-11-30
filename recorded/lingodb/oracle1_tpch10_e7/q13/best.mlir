module {
  dbq.table @customer {columns = {c_custkey = i32}, indexes = {customer.pk = ["c_custkey"]}}
  dbq.table @orders {columns = {o_clerk = !db.char<15>, o_comment = !db.string, o_custkey = i32, o_orderdate = !db.date<day>, o_orderkey = i32, o_orderpriority = !db.char<15>, o_orderstatus = !db.char<1>, o_shippriority = i32, o_totalprice = !db.decimal<12, 2>}, indexes = {orders.pk = ["o_orderkey"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1.500000e+06 : f64, table_identifier = "customer", total_rows = 1.500000e+06 : f64} strategy = full columns: {c_custkey => @customer::@c_custkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {rows = 1.500000e+07 : f64, table_identifier = "orders", total_rows = 1.500000e+07 : f64} strategy = full columns: {o_clerk => @orders::@o_clerk({type = !db.char<15>}), o_comment => @orders::@o_comment({type = !db.string}), o_custkey => @orders::@o_custkey({type = i32}), o_orderdate => @orders::@o_orderdate({type = !db.date<day>}), o_orderkey => @orders::@o_orderkey({type = i32}), o_orderpriority => @orders::@o_orderpriority({type = !db.char<15>}), o_orderstatus => @orders::@o_orderstatus({type = !db.char<1>}), o_shippriority => @orders::@o_shippriority({type = i32}), o_totalprice => @orders::@o_totalprice({type = !db.decimal<12, 2>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.filter %1 (%arg0: !tuples.tuple){
      %7 = db.constant("%special%requests%") : !db.string
      %8 = tuples.getcol %arg0 @orders::@o_comment : !db.string
      %9 = db.runtime_call "Like"(%8, %7) : (!db.string, !db.string) -> i1
      %10 = db.not %9 : i1
      tuples.return %10 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 0x416C4CE9E0000000 : f64, selectivity = 0.9931640625 : f64}
    %3 = dbq.map %2 computes : [@oj0::@o_orderkey({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %7 = tuples.getcol %arg0 @orders::@o_orderkey : i64
      %8 = db.as_nullable %7 : i64 -> <i32>
      tuples.return %8 : !db.nullable<i32>
    }
    %4 = dbq.groupjoin %0, %3 behavior = outer [@customer::@c_custkey] = [@orders::@o_custkey] (%arg0: !tuples.tuple){
      %7 = db.constant("%special%requests%") : !db.string
      %8 = tuples.getcol %arg0 @orders::@o_comment : !db.string
      %9 = db.runtime_call "Like"(%8, %7) : (!db.string, !db.string) -> i1
      tuples.return
    } mapped : [] (){
      tuples.return
    } computes : [@tmp_attr::@count_0({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %7 = relalg.aggrfn count @oj0::@o_orderkey %arg0 : i64
      tuples.return %7 : i64
    }
    %5 = dbq.aggregate %4 [@tmp_attr::@count_0] computes : [@tmp_attr_u_1::@count_1({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %7 = relalg.count %arg0
      tuples.return %7 : i64
    } strategy = hash attributes {rows = 1.500000e+06 : f64}
    %6 = dbq.sort %5 [(@tmp_attr_u_1::@count_1,desc),(@tmp_attr::@count_0,desc)] {rows = 1.500000e+06 : f64}
    dbq.result %6 [@tmp_attr::@count_0,@tmp_attr_u_1::@count_1] => ["c_count", "custdist"] : !subop.local_table<[count_0$0 : i64, count_1$0 : i64], ["c_count", "custdist"]> {result_id = 0 : i32}
    return
  }
}

