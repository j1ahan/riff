module {
  dbq.table @customer {columns = {c_custkey = i32, c_nationkey = i32}}
  dbq.table @lineitem {columns = {l_discount = !db.decimal<12, 2>, l_extendedprice = !db.decimal<12, 2>, l_orderkey = i32, l_partkey = i32, l_suppkey = i32}}
  dbq.table @nation {columns = {n_name = !db.char<25>, n_nationkey = i32, n_regionkey = i32}}
  dbq.table @orders {columns = {o_custkey = i32, o_orderdate = !db.date<day>, o_orderkey = i32}}
  dbq.table @part {columns = {p_partkey = i32, p_type = !db.string}}
  dbq.table @region {columns = {r_name = !db.char<25>, r_regionkey = i32}}
  dbq.table @supplier {columns = {s_nationkey = i32, s_suppkey = i32}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["p_type == 'ECONOMY ANODIZED STEEL'"], rows = 1.562500e+04 : f64, table_identifier = "part", total_rows = 2.000000e+06 : f64} strategy = full columns: {p_partkey => @part::@p_partkey({type = i32}), p_type => @part::@p_type({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000600000000000000705F74797065000001000000000000000000010002000002000300000000000000000003000400160000000000000045434F4E4F4D5920414E4F44495A454420535445454C0400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {rows = 1.000000e+05 : f64, table_identifier = "supplier", total_rows = 1.000000e+05 : f64} strategy = full columns: {s_nationkey => @supplier::@s_nationkey({type = i32}), s_suppkey => @supplier::@s_suppkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.scan  {rows = 0x418C9A8420000000 : f64, table_identifier = "lineitem", total_rows = 0x418C9A8420000000 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = !db.decimal<12, 2>}), l_extendedprice => @lineitem::@l_extendedprice({type = !db.decimal<12, 2>}), l_orderkey => @lineitem::@l_orderkey({type = i32}), l_partkey => @lineitem::@l_partkey({type = i32}), l_suppkey => @lineitem::@l_suppkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.scan  {pushdown = ["o_orderdate >= '1995-01-01'", "o_orderdate <= '1996-12-31'"], rows = 4409179.6875 : f64, table_identifier = "orders", total_rows = 1.500000e+07 : f64} strategy = full columns: {o_custkey => @orders::@o_custkey({type = i32}), o_orderdate => @orders::@o_orderdate({type = !db.date<day>}), o_orderkey => @orders::@o_orderkey({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000B000000000000006F5F6F72646572646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000313939352D30312D30310400050000000000000000000500060000000000000000000600FFFFFEFF00000B000000000000006F5F6F72646572646174650000010000000000000000000100020003020003000000000000000000030004000A00000000000000313939362D31322D33310400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.join inner %0, %2  on [@part::@p_partkey] = [@lineitem::@l_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 468641.03125 : f64}
    %5 = dbq.scan  {pushdown = ["r_name == 'AMERICA'"], rows = 1.000000e+00 : f64, table_identifier = "region", total_rows = 5.000000e+00 : f64} strategy = full columns: {r_name => @region::@r_name({type = !db.char<25>}), r_regionkey => @region::@r_regionkey({type = i32})} datasource: "0000FEFF00000100000000000000FEFF00000600000000000000725F6E616D650000010000000000000000000100020000020003000000000000000000030004000700000000000000414D45524943410400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.scan  {rows = 2.500000e+01 : f64, table_identifier = "nation", total_rows = 2.500000e+01 : f64} strategy = full columns: {n_nationkey => @n1::@n_nationkey({type = i32}), n_regionkey => @n1::@n_regionkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %7 = dbq.join inner %5, %6  on [@region::@r_regionkey] = [@n1::@n_regionkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5.000000e+00 : f64}
    %8 = dbq.join inner %4, %3  on [@lineitem::@l_orderkey] = [@orders::@o_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 137754.83438110352 : f64}
    %9 = dbq.scan  {rows = 1.500000e+06 : f64, table_identifier = "customer", total_rows = 1.500000e+06 : f64} strategy = full columns: {c_custkey => @customer::@c_custkey({type = i32}), c_nationkey => @customer::@c_nationkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %10 = dbq.join inner %8, %9  on [@orders::@o_custkey] = [@customer::@c_custkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 137754.83438110352 : f64}
    %11 = dbq.join inner %7, %10  on [@n1::@n_nationkey] = [@customer::@c_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 27550.966876220704 : f64}
    %12 = dbq.join inner %11, %1  on [@lineitem::@l_suppkey] = [@supplier::@s_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 27550.966876220704 : f64}
    %13 = dbq.scan  {rows = 2.500000e+01 : f64, table_identifier = "nation", total_rows = 2.500000e+01 : f64} strategy = full columns: {n_name => @n2::@n_name({type = !db.char<25>}), n_nationkey => @n2::@n_nationkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %14 = dbq.join inner %13, %12  on [@n2::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 27550.966876220704 : f64}
    %15 = dbq.map %14 computes : [@tmp_attr::@o_year({type = i64}),@map_u_3::@tmp_attr_u_1({type = !db.decimal<33, 4>})] (%arg0: !tuples.tuple){
      %20 = db.constant(1 : i32) : !db.decimal<21, 2>
      %21 = db.constant("year") : !db.char<4>
      %22 = tuples.getcol %arg0 @orders::@o_orderdate : !db.date<day>
      %23 = db.runtime_call "ExtractFromDate"(%21, %22) : (!db.char<4>, !db.date<day>) -> i64
      %24 = tuples.getcol %arg0 @lineitem::@l_extendedprice : !db.decimal<12, 2>
      %25 = tuples.getcol %arg0 @lineitem::@l_discount : !db.decimal<12, 2>
      %26 = db.cast %25 : !db.decimal<12, 2> -> !db.decimal<21, 2>
      %27 = db.sub %20 : !db.decimal<21, 2>, %26 : !db.decimal<21, 2>
      %28 = db.mul %24 : !db.decimal<12, 2>, %27 : !db.decimal<21, 2>
      tuples.return %23, %28 : i64, !db.decimal<33, 4>
    } attributes {rows = 27550.966876220704 : f64}
    %16 = dbq.map %15 computes : [@aggMap_u_1::@tmp_attr_u_4({type = !db.decimal<33, 4>})] (%arg0: !tuples.tuple){
      %20 = db.constant(0 : i32) : !db.decimal<33, 4>
      %21 = db.constant("BRAZIL") : !db.string
      %22 = tuples.getcol %arg0 @n2::@n_name : !db.char<25>
      %23 = db.cast %22 : !db.char<25> -> !db.string
      %24 = db.compare eq %23 : !db.string, %21 : !db.string
      %25 = db.derive_truth %24 : i1
      %26 = scf.if %25 -> (!db.decimal<33, 4>) {
        %27 = tuples.getcol %arg0 @map_u_3::@tmp_attr_u_1 : !db.decimal<33, 4>
        scf.yield %27 : !db.decimal<33, 4>
      } else {
        scf.yield %20 : !db.decimal<33, 4>
      }
      tuples.return %26 : !db.decimal<33, 4>
    } attributes {rows = 27550.966876220704 : f64}
    %17 = dbq.aggregate %16 [@tmp_attr::@o_year] computes : [@tmp_attr_u_3::@sum_2({type = !db.decimal<33, 4>}),@tmp_attr_u_2::@sum_3({type = !db.decimal<33, 4>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %20 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_4 %arg0 : !db.decimal<33, 4>
      %21 = relalg.aggrfn sum @map_u_3::@tmp_attr_u_1 %arg0 : !db.decimal<33, 4>
      tuples.return %20, %21 : !db.decimal<33, 4>, !db.decimal<33, 4>
    } strategy = hash attributes {rows = 27550.966876220704 : f64}
    %18 = dbq.map %17 computes : [@map_u_7::@tmp_attr_u_5({type = !db.decimal<38, 6>})] (%arg0: !tuples.tuple){
      %20 = tuples.getcol %arg0 @tmp_attr_u_3::@sum_2 : !db.decimal<33, 4>
      %21 = tuples.getcol %arg0 @tmp_attr_u_2::@sum_3 : !db.decimal<33, 4>
      %22 = db.div %20 : !db.decimal<33, 4>, %21 : !db.decimal<33, 4>
      tuples.return %22 : !db.decimal<38, 6>
    } attributes {rows = 27550.966876220704 : f64}
    %19 = dbq.sort %18 [(@tmp_attr::@o_year,asc)] {rows = 27550.966876220704 : f64}
    dbq.result %19 [@tmp_attr::@o_year,@map_u_7::@tmp_attr_u_5] => ["o_year", "mkt_share"] : !subop.local_table<[o_year$0 : i64, tmp_attr_u_5$0 : !db.decimal<38, 6>], ["o_year", "mkt_share"]> {result_id = 0 : i32}
    return
  }
}

