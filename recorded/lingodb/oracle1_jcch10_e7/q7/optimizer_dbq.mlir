module {
  dbq.table @customer {columns = {c_custkey = i32, c_nationkey = i32}, indexes = {customer.pk = ["c_custkey"]}}
  dbq.table @lineitem {columns = {l_discount = !db.decimal<12, 2>, l_extendedprice = !db.decimal<12, 2>, l_orderkey = i32, l_shipdate = !db.date<day>, l_suppkey = i32}, indexes = {lineitem.pk = ["l_orderkey", "l_linenumber"]}}
  dbq.table @nation {columns = {n_name = !db.char<25>, n_nationkey = i32}, indexes = {nation.pk = ["n_nationkey"]}}
  dbq.table @orders {columns = {o_custkey = i32, o_orderkey = i32}, indexes = {orders.pk = ["o_orderkey"]}}
  dbq.table @supplier {columns = {s_nationkey = i32, s_suppkey = i32}, indexes = {supplier.pk = ["s_suppkey"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1.000000e+05 : f64, table_identifier = "supplier", total_rows = 1.000000e+05 : f64} strategy = full columns: {s_nationkey => @supplier::@s_nationkey({type = i32}), s_suppkey => @supplier::@s_suppkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["l_shipdate >= '1993-01-01'", "l_shipdate <= '1994-12-31'"], rows = 19804687.5 : f64, table_identifier = "lineitem", total_rows = 6.000000e+07 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = !db.decimal<12, 2>}), l_extendedprice => @lineitem::@l_extendedprice({type = !db.decimal<12, 2>}), l_orderkey => @lineitem::@l_orderkey({type = i32}), l_shipdate => @lineitem::@l_shipdate({type = !db.date<day>}), l_suppkey => @lineitem::@l_suppkey({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000A000000000000006C5F73686970646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000313939332D30312D30310400050000000000000000000500060000000000000000000600FFFFFEFF00000A000000000000006C5F73686970646174650000010000000000000000000100020003020003000000000000000000030004000A00000000000000313939342D31322D33310400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {rows = 1.500000e+07 : f64, table_identifier = "orders", total_rows = 1.500000e+07 : f64} strategy = full columns: {o_custkey => @orders::@o_custkey({type = i32}), o_orderkey => @orders::@o_orderkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.scan  {rows = 2.500000e+01 : f64, table_identifier = "nation", total_rows = 2.500000e+01 : f64} strategy = full columns: {n_name => @n1::@n_name({type = !db.char<25>}), n_nationkey => @n1::@n_nationkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %4 = dbq.filter %3 (%arg0: !tuples.tuple){
      %16 = db.constant("MOROCCO") : !db.string
      %17 = db.constant("UNITED STATES") : !db.string
      %18 = tuples.getcol %arg0 @n1::@n_name : !db.char<25>
      %19 = db.cast %18 : !db.char<25> -> !db.string
      %20 = db.compare eq %19 : !db.string, %17 : !db.string
      %21 = db.compare eq %19 : !db.string, %16 : !db.string
      %22 = db.or %20, %21 : i1, i1
      tuples.return %22 : i1
    } attributes {evaluationCost = 2.400000e+01 : f64, rows = 2.000000e+00 : f64, selectivity = 8.000000e-02 : f64}
    %5 = dbq.join inner %4, %0  on [@n1::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8.000000e+03 : f64}
    %6 = dbq.scan  {rows = 2.500000e+01 : f64, table_identifier = "nation", total_rows = 2.500000e+01 : f64} strategy = full columns: {n_name => @n2::@n_name({type = !db.char<25>}), n_nationkey => @n2::@n_nationkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %7 = dbq.filter %6 (%arg0: !tuples.tuple){
      %16 = db.constant("UNITED STATES") : !db.string
      %17 = db.constant("MOROCCO") : !db.string
      %18 = tuples.getcol %arg0 @n2::@n_name : !db.char<25>
      %19 = db.cast %18 : !db.char<25> -> !db.string
      %20 = db.compare eq %19 : !db.string, %17 : !db.string
      %21 = db.compare eq %19 : !db.string, %16 : !db.string
      %22 = db.or %20, %21 : i1, i1
      tuples.return %22 : i1
    } attributes {evaluationCost = 2.400000e+01 : f64, rows = 2.000000e+00 : f64, selectivity = 8.000000e-02 : f64}
    %8 = dbq.scan  {rows = 1.500000e+06 : f64, table_identifier = "customer", total_rows = 1.500000e+06 : f64} strategy = full columns: {c_custkey => @customer::@c_custkey({type = i32}), c_nationkey => @customer::@c_nationkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %9 = dbq.join inner %7, %8  on [@n2::@n_nationkey] = [@customer::@c_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.200000e+05 : f64}
    %10 = dbq.join inner %9, %2  on [@customer::@c_custkey] = [@orders::@o_custkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.200000e+06 : f64}
    %11 = dbq.join inner %10, %1  on [@orders::@o_orderkey] = [@lineitem::@l_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0x41382CF700000000 : f64}
    %12 = dbq.join inner %5, %11  on [@supplier::@s_suppkey] = [@lineitem::@l_suppkey] (%arg0: !tuples.tuple){
      %16 = db.constant("UNITED STATES") : !db.string
      %17 = db.constant("MOROCCO") : !db.string
      %18 = tuples.getcol %arg0 @n1::@n_name : !db.char<25>
      %19 = db.cast %18 : !db.char<25> -> !db.string
      %20 = db.compare eq %19 : !db.string, %16 : !db.string
      %21 = tuples.getcol %arg0 @n2::@n_name : !db.char<25>
      %22 = db.cast %21 : !db.char<25> -> !db.string
      %23 = db.compare eq %22 : !db.string, %17 : !db.string
      %24 = db.and %20, %23 : i1, i1
      %25 = db.compare eq %19 : !db.string, %17 : !db.string
      %26 = db.compare eq %22 : !db.string, %16 : !db.string
      %27 = db.and %25, %26 : i1, i1
      %28 = db.or %24, %27 : i1, i1
      tuples.return %28 : i1
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 126750.00000000001 : f64}
    %13 = dbq.map %12 computes : [@tmp_attr::@l_year({type = i64}),@map_u_3::@tmp_attr_u_1({type = !db.decimal<33, 4>})] (%arg0: !tuples.tuple){
      %16 = db.constant(1 : i32) : !db.decimal<21, 2>
      %17 = db.constant("year") : !db.char<4>
      %18 = tuples.getcol %arg0 @lineitem::@l_shipdate : !db.date<day>
      %19 = db.runtime_call "ExtractFromDate"(%17, %18) : (!db.char<4>, !db.date<day>) -> i64
      %20 = tuples.getcol %arg0 @lineitem::@l_extendedprice : !db.decimal<12, 2>
      %21 = tuples.getcol %arg0 @lineitem::@l_discount : !db.decimal<12, 2>
      %22 = db.cast %21 : !db.decimal<12, 2> -> !db.decimal<21, 2>
      %23 = db.sub %16 : !db.decimal<21, 2>, %22 : !db.decimal<21, 2>
      %24 = db.mul %20 : !db.decimal<12, 2>, %23 : !db.decimal<21, 2>
      tuples.return %19, %24 : i64, !db.decimal<33, 4>
    } attributes {rows = 126750.00000000001 : f64}
    %14 = dbq.aggregate %13 [@n1::@n_name,@n2::@n_name,@tmp_attr::@l_year] computes : [@tmp_attr_u_2::@sum_2({type = !db.decimal<33, 4>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %16 = relalg.aggrfn sum @map_u_3::@tmp_attr_u_1 %arg0 : !db.decimal<33, 4>
      tuples.return %16 : !db.decimal<33, 4>
    } strategy = hash attributes {rows = 126750.00000000001 : f64}
    %15 = dbq.sort %14 [(@n1::@n_name,asc),(@n2::@n_name,asc),(@tmp_attr::@l_year,asc)] {rows = 126750.00000000001 : f64}
    dbq.result %15 [@n1::@n_name,@n2::@n_name,@tmp_attr::@l_year,@tmp_attr_u_2::@sum_2] => ["supp_nation", "cust_nation", "l_year", "revenue"] : !subop.local_table<[n_name$0 : !db.char<25>, n_name$1 : !db.char<25>, l_year$0 : i64, sum_2$0 : !db.decimal<33, 4>], ["supp_nation", "cust_nation", "l_year", "revenue"]> {result_id = 0 : i32}
    return
  }
}

