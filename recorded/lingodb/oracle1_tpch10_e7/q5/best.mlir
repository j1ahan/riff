module {
  dbq.table @customer {columns = {c_custkey = i32, c_nationkey = i32}, indexes = {customer.pk = ["c_custkey"]}}
  dbq.table @lineitem {columns = {l_discount = !db.decimal<12, 2>, l_extendedprice = !db.decimal<12, 2>, l_orderkey = i32, l_suppkey = i32}, indexes = {lineitem.pk = ["l_orderkey", "l_linenumber"]}}
  dbq.table @nation {columns = {n_name = !db.char<25>, n_nationkey = i32, n_regionkey = i32}, indexes = {nation.pk = ["n_nationkey"]}}
  dbq.table @orders {columns = {o_custkey = i32, o_orderdate = !db.date<day>, o_orderkey = i32}, indexes = {orders.pk = ["o_orderkey"]}}
  dbq.table @region {columns = {r_name = !db.char<25>, r_regionkey = i32}, indexes = {region.pk = ["r_regionkey"]}}
  dbq.table @supplier {columns = {s_nationkey = i32, s_suppkey = i32}, indexes = {supplier.pk = ["s_suppkey"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1.500000e+06 : f64, table_identifier = "customer", total_rows = 1.500000e+06 : f64} strategy = full columns: {c_custkey => @customer::@c_custkey({type = i32}), c_nationkey => @customer::@c_nationkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["o_orderdate >= '1994-01-01'", "o_orderdate < '1995-01-01'"], rows = 2094726.5625 : f64, table_identifier = "orders", total_rows = 1.500000e+07 : f64} strategy = full columns: {o_custkey => @orders::@o_custkey({type = i32}), o_orderdate => @orders::@o_orderdate({type = !db.date<day>}), o_orderkey => @orders::@o_orderkey({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000B000000000000006F5F6F72646572646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000313939342D30312D30310400050000000000000000000500060000000000000000000600FFFFFEFF00000B000000000000006F5F6F72646572646174650000010000000000000000000100020002020003000000000000000000030004000A00000000000000313939352D30312D30310400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {rows = 0x418C9A8420000000 : f64, table_identifier = "lineitem", total_rows = 0x418C9A8420000000 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = !db.decimal<12, 2>}), l_extendedprice => @lineitem::@l_extendedprice({type = !db.decimal<12, 2>}), l_orderkey => @lineitem::@l_orderkey({type = i32}), l_suppkey => @lineitem::@l_suppkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.scan  {pushdown = ["r_name == 'ASIA'"], rows = 1.000000e+00 : f64, table_identifier = "region", total_rows = 5.000000e+00 : f64} strategy = full columns: {r_name => @region::@r_name({type = !db.char<25>}), r_regionkey => @region::@r_regionkey({type = i32})} datasource: "0000FEFF00000100000000000000FEFF00000600000000000000725F6E616D650000010000000000000000000100020000020003000000000000000000030004000400000000000000415349410400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {rows = 2.500000e+01 : f64, table_identifier = "nation", total_rows = 2.500000e+01 : f64} strategy = full columns: {n_name => @nation::@n_name({type = !db.char<25>}), n_nationkey => @nation::@n_nationkey({type = i32}), n_regionkey => @nation::@n_regionkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.join inner %3, %4  on [@region::@r_regionkey] = [@nation::@n_regionkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5.000000e+00 : f64}
    %6 = dbq.join inner %5, %0  on [@nation::@n_nationkey] = [@customer::@c_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3.000000e+05 : f64}
    %7 = dbq.join inner %6, %1  on [@customer::@c_custkey] = [@orders::@o_custkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 455183.80000000005 : f64}
    %8 = dbq.scan  {rows = 1.000000e+05 : f64, table_identifier = "supplier", total_rows = 1.000000e+05 : f64} strategy = full columns: {s_nationkey => @supplier::@s_nationkey({type = i32}), s_suppkey => @supplier::@s_suppkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %9 = dbq.join inner %7, %2  on [@orders::@o_orderkey] = [@lineitem::@l_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1820311.9397571734 : f64}
    %10 = dbq.join inner %8, %9  on [@supplier::@s_suppkey,@supplier::@s_nationkey] = [@lineitem::@l_suppkey,@customer::@c_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 182031.19397571738 : f64}
    %11 = dbq.map %10 computes : [@aggMap::@tmp_attr_u_1({type = !db.decimal<33, 4>})] (%arg0: !tuples.tuple){
      %14 = db.constant(1 : i32) : !db.decimal<21, 2>
      %15 = tuples.getcol %arg0 @lineitem::@l_extendedprice : !db.decimal<12, 2>
      %16 = tuples.getcol %arg0 @lineitem::@l_discount : !db.decimal<12, 2>
      %17 = db.cast %16 : !db.decimal<12, 2> -> !db.decimal<21, 2>
      %18 = db.sub %14 : !db.decimal<21, 2>, %17 : !db.decimal<21, 2>
      %19 = db.mul %15 : !db.decimal<12, 2>, %18 : !db.decimal<21, 2>
      tuples.return %19 : !db.decimal<33, 4>
    } attributes {rows = 182031.19397571738 : f64}
    %12 = dbq.aggregate %11 [@nation::@n_name] computes : [@tmp_attr::@sum_0({type = !db.decimal<33, 4>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %14 = relalg.aggrfn sum @aggMap::@tmp_attr_u_1 %arg0 : !db.decimal<33, 4>
      tuples.return %14 : !db.decimal<33, 4>
    } strategy = hash attributes {rows = 182031.19397571738 : f64}
    %13 = dbq.sort %12 [(@tmp_attr::@sum_0,desc)] {rows = 182031.19397571738 : f64}
    dbq.result %13 [@nation::@n_name,@tmp_attr::@sum_0] => ["n_name", "revenue"] : !subop.local_table<[n_name$0 : !db.char<25>, sum_0$0 : !db.decimal<33, 4>], ["n_name", "revenue"]> {result_id = 0 : i32}
    return
  }
}

