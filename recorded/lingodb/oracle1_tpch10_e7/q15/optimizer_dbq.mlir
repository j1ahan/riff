module {
  dbq.table @lineitem {columns = {l_discount = !db.decimal<12, 2>, l_extendedprice = !db.decimal<12, 2>, l_shipdate = !db.date<day>, l_suppkey = i32}, indexes = {lineitem.pk = ["l_orderkey", "l_linenumber"]}}
  dbq.table @supplier {columns = {s_address = !db.string, s_name = !db.char<25>, s_phone = !db.char<15>, s_suppkey = i32}, indexes = {supplier.pk = ["s_suppkey"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["l_shipdate >= '1996-01-01'", "l_shipdate < '1996-04-01'"], rows = 2460365.4140625 : f64, table_identifier = "lineitem", total_rows = 0x418C9A8420000000 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = !db.decimal<12, 2>}), l_extendedprice => @lineitem::@l_extendedprice({type = !db.decimal<12, 2>}), l_shipdate => @lineitem::@l_shipdate({type = !db.date<day>}), l_suppkey => @lineitem::@l_suppkey({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000A000000000000006C5F73686970646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000313939362D30312D30310400050000000000000000000500060000000000000000000600FFFFFEFF00000A000000000000006C5F73686970646174650000010000000000000000000100020002020003000000000000000000030004000A00000000000000313939362D30342D30310400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.map %0 computes : [@aggMap::@tmp_attr_u_1({type = !db.decimal<33, 4>})] (%arg0: !tuples.tuple){
      %13 = db.constant(1 : i32) : !db.decimal<21, 2>
      %14 = tuples.getcol %arg0 @lineitem::@l_extendedprice : !db.decimal<12, 2>
      %15 = tuples.getcol %arg0 @lineitem::@l_discount : !db.decimal<12, 2>
      %16 = db.cast %15 : !db.decimal<12, 2> -> !db.decimal<21, 2>
      %17 = db.sub %13 : !db.decimal<21, 2>, %16 : !db.decimal<21, 2>
      %18 = db.mul %14 : !db.decimal<12, 2>, %17 : !db.decimal<21, 2>
      tuples.return %18 : !db.decimal<33, 4>
    } attributes {rows = 2460365.4140625 : f64}
    %2 = dbq.aggregate %1 [@lineitem::@l_suppkey] computes : [@tmp_attr::@sum_0({type = !db.decimal<33, 4>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %13 = relalg.aggrfn sum @aggMap::@tmp_attr_u_1 %arg0 : !db.decimal<33, 4>
      tuples.return %13 : !db.decimal<33, 4>
    } strategy = hash attributes {rows = 2460365.4140625 : f64}
    %3:2 = dbq.tmp %2 [@lineitem::@l_suppkey,@tmp_attr::@sum_0] -> !tuples.tuplestream, !tuples.tuplestream
    %4 = dbq.scan  {rows = 1.000000e+05 : f64, table_identifier = "supplier", total_rows = 1.000000e+05 : f64} strategy = full columns: {s_address => @supplier::@s_address({type = !db.string}), s_name => @supplier::@s_name({type = !db.char<25>}), s_phone => @supplier::@s_phone({type = !db.char<15>}), s_suppkey => @supplier::@s_suppkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.rename %3#1 renamed : [@revenue_u_3::@l_suppkey({type = i32})=[@lineitem::@l_suppkey],@revenue_u_4::@sum_0({type = !db.decimal<33, 4>})=[@tmp_attr::@sum_0]] attributes {rows = 2460365.4140625 : f64}
    %6 = dbq.rename %3#0 renamed : [@revenue_u_6::@l_suppkey({type = i32})=[@lineitem::@l_suppkey],@revenue_u_7::@sum_0({type = !db.decimal<33, 4>})=[@tmp_attr::@sum_0]] attributes {rows = 2460365.4140625 : f64}
    %7 = dbq.aggregate %6 [] computes : [@tmp_attr_u_2::@max_1({type = !db.nullable<!db.decimal<33, 4>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %13 = relalg.aggrfn max @revenue_u_7::@sum_0 %arg0 : !db.nullable<!db.decimal<33, 4>>
      tuples.return %13 : !db.nullable<!db.decimal<33, 4>>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %8 = dbq.filter %7 (%arg0: !tuples.tuple){
      %13 = tuples.getcol %arg0 @tmp_attr_u_2::@max_1 : !db.nullable<!db.decimal<33, 4>>
      %14 = db.isnull %13 : <!db.decimal<33, 4>>
      %15 = db.not %14 : i1
      tuples.return %15 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.000000e+00 : f64}
    %9 = dbq.map %8 computes : [@tmp_attr_u_2::@max_1__notnullsel({type = !db.decimal<33, 4>})] (%arg0: !tuples.tuple){
      %13 = tuples.getcol %arg0 @tmp_attr_u_2::@max_1 : !db.nullable<!db.decimal<33, 4>>
      %14 = db.nullable_get_val %13 : <!db.decimal<33, 4>>
      tuples.return %14 : !db.decimal<33, 4>
    }
    %10 = dbq.join inner %9, %5  on [@tmp_attr_u_2::@max_1__notnullsel] = [@revenue_u_4::@sum_0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 246036.54140625001 : f64}
    %11 = dbq.join inner %4, %10  on [@supplier::@s_suppkey] = [@revenue_u_3::@l_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 246036.54140625001 : f64}
    %12 = dbq.sort %11 [(@supplier::@s_suppkey,asc)] {rows = 246036.54140625001 : f64}
    dbq.result %12 [@supplier::@s_suppkey,@supplier::@s_name,@supplier::@s_address,@supplier::@s_phone,@revenue_u_4::@sum_0] => ["s_suppkey", "s_name", "s_address", "s_phone", "total_revenue"] : !subop.local_table<[s_suppkey$0 : i32, s_name$0 : !db.char<25>, s_address$0 : !db.string, s_phone$0 : !db.char<15>, sum_0$0 : !db.decimal<33, 4>], ["s_suppkey", "s_name", "s_address", "s_phone", "total_revenue"]> {result_id = 0 : i32}
    return
  }
}

