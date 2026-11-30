module {
  dbq.table @lineitem {columns = {l_partkey = i32, l_quantity = !db.decimal<12, 2>, l_shipdate = !db.date<day>, l_suppkey = i32}, indexes = {lineitem.pk = ["l_orderkey", "l_linenumber"]}}
  dbq.table @nation {columns = {n_name = !db.char<25>, n_nationkey = i32}, indexes = {nation.pk = ["n_nationkey"]}}
  dbq.table @part {columns = {p_name = !db.string, p_partkey = i32}, indexes = {part.pk = ["p_partkey"]}}
  dbq.table @partsupp {columns = {ps_availqty = i32, ps_partkey = i32, ps_suppkey = i32}, indexes = {partsupp.pk = ["ps_partkey", "ps_suppkey"]}}
  dbq.table @supplier {columns = {s_address = !db.string, s_name = !db.char<25>, s_nationkey = i32, s_suppkey = i32}, indexes = {supplier.pk = ["s_suppkey"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1.000000e+05 : f64, table_identifier = "supplier", total_rows = 1.000000e+05 : f64} strategy = full columns: {s_address => @supplier::@s_address({type = !db.string}), s_name => @supplier::@s_name({type = !db.char<25>}), s_nationkey => @supplier::@s_nationkey({type = i32}), s_suppkey => @supplier::@s_suppkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["n_name == 'UNITED STATES'"], rows = 1.000000e+00 : f64, table_identifier = "nation", total_rows = 2.500000e+01 : f64} strategy = full columns: {n_name => @nation::@n_name({type = !db.char<25>}), n_nationkey => @nation::@n_nationkey({type = i32})} datasource: "0000FEFF00000100000000000000FEFF000006000000000000006E5F6E616D650000010000000000000000000100020000020003000000000000000000030004000D00000000000000554E49544544205354415445530400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {rows = 8.000000e+06 : f64, table_identifier = "partsupp", total_rows = 8.000000e+06 : f64} strategy = full columns: {ps_availqty => @partsupp::@ps_availqty({type = i32}), ps_partkey => @partsupp::@ps_partkey({type = i32}), ps_suppkey => @partsupp::@ps_suppkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.scan  {rows = 2.000000e+06 : f64, table_identifier = "part", total_rows = 2.000000e+06 : f64} strategy = full columns: {p_name => @part::@p_name({type = !db.string}), p_partkey => @part::@p_partkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %4 = dbq.filter %3 (%arg0: !tuples.tuple){
      %17 = db.constant("shiny mined go%") : !db.string
      %18 = tuples.getcol %arg0 @part::@p_name : !db.string
      %19 = db.runtime_call "Like"(%18, %17) : (!db.string, !db.string) -> i1
      tuples.return %19 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 2.000000e+01 : f64, selectivity = 9.765625E-4 : f64}
    %5 = dbq.scan  {pushdown = ["l_shipdate >= '1993-01-01'", "l_shipdate < '1994-01-01'"], rows = 0x41616F3220000000 : f64, table_identifier = "lineitem", total_rows = 6.000000e+07 : f64} strategy = full columns: {l_partkey => @lineitem::@l_partkey({type = i32}), l_quantity => @lineitem::@l_quantity({type = !db.decimal<12, 2>}), l_shipdate => @lineitem::@l_shipdate({type = !db.date<day>}), l_suppkey => @lineitem::@l_suppkey({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000A000000000000006C5F73686970646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000313939332D30312D30310400050000000000000000000500060000000000000000000600FFFFFEFF00000A000000000000006C5F73686970646174650000010000000000000000000100020002020003000000000000000000030004000A00000000000000313939342D30312D30310400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.join semi %2, %4  on [@partsupp::@ps_partkey] = [@part::@p_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 8.000000e+01 : f64}
    %7 = dbq.join inner %6, %5  on [@partsupp::@ps_partkey,@partsupp::@ps_suppkey] = [@lineitem::@l_partkey,@lineitem::@l_suppkey] (%arg0: !tuples.tuple){
      %true = arith.constant true
      tuples.return %true : i1
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 1828125.0000000005 : f64}
    %8 = dbq.aggregate %7 [@lineitem::@l_suppkey,@lineitem::@l_partkey] computes : [@tmp_attr::@sum_0({type = !db.nullable<!db.decimal<12, 2>>}),@moved_aggr::@ps_suppkey({type = i32}),@moved_aggr_u_1::@ps_availqty({type = i32}),@moved_aggr_u_2::@ps_partkey({type = i32})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %17 = relalg.aggrfn sum @lineitem::@l_quantity %arg0 : !db.nullable<!db.decimal<12, 2>>
      %18 = relalg.aggrfn any @partsupp::@ps_suppkey %arg0 : i32
      %19 = relalg.aggrfn any @partsupp::@ps_availqty %arg0 : i32
      %20 = relalg.aggrfn any @partsupp::@ps_partkey %arg0 : i32
      tuples.return %17, %18, %19, %20 : !db.nullable<!db.decimal<12, 2>>, i32, i32, i32
    } strategy = hash attributes {rows = 0x41616F3220000000 : f64}
    %9 = dbq.rename %8 renamed : [@partsupp::@ps_suppkey({type = i32})=[@moved_aggr::@ps_suppkey],@partsupp::@ps_availqty({type = i32})=[@moved_aggr_u_1::@ps_availqty],@partsupp::@ps_partkey({type = i32})=[@moved_aggr_u_2::@ps_partkey]]
    %10 = dbq.join inner %1, %0  on [@nation::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4.000000e+03 : f64}
    %11 = dbq.map %9 computes : [@map_u_7::@tmp_attr_u_1({type = !db.nullable<!db.decimal<14, 3>>})] (%arg0: !tuples.tuple){
      %17 = db.constant("0.5") : !db.decimal<2, 1>
      %18 = tuples.getcol %arg0 @tmp_attr::@sum_0 : !db.nullable<!db.decimal<12, 2>>
      %19 = db.mul %17 : !db.decimal<2, 1>, %18 : !db.nullable<!db.decimal<12, 2>>
      tuples.return %19 : !db.nullable<!db.decimal<14, 3>>
    } attributes {rows = 0x41616F3220000000 : f64}
    %12 = dbq.filter %11 (%arg0: !tuples.tuple){
      %17 = tuples.getcol %arg0 @map_u_7::@tmp_attr_u_1 : !db.nullable<!db.decimal<14, 3>>
      %18 = db.isnull %17 : <!db.decimal<14, 3>>
      %19 = db.not %18 : i1
      tuples.return %19 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 0x41616F3220000000 : f64}
    %13 = dbq.map %12 computes : [@map_u_7::@tmp_attr_u_1__notnullsel({type = !db.decimal<14, 3>})] (%arg0: !tuples.tuple){
      %17 = tuples.getcol %arg0 @map_u_7::@tmp_attr_u_1 : !db.nullable<!db.decimal<14, 3>>
      %18 = db.nullable_get_val %17 : <!db.decimal<14, 3>>
      tuples.return %18 : !db.decimal<14, 3>
    }
    %14 = dbq.filter %13 (%arg0: !tuples.tuple){
      %17 = tuples.getcol %arg0 @partsupp::@ps_availqty : i32
      %18 = db.cast %17 : i32 -> !db.decimal<14, 3>
      %19 = tuples.getcol %arg0 @map_u_7::@tmp_attr_u_1__notnullsel : !db.decimal<14, 3>
      %20 = db.compare gt %18 : !db.decimal<14, 3>, %19 : !db.decimal<14, 3>
      tuples.return %20 : i1
    }
    %15 = dbq.join semi %10, %14  on [@supplier::@s_suppkey] = [@partsupp::@ps_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4.000000e+03 : f64}
    %16 = dbq.sort %15 [(@supplier::@s_name,asc)] {rows = 4.000000e+03 : f64}
    dbq.result %16 [@supplier::@s_name,@supplier::@s_address] => ["s_name", "s_address"] : !subop.local_table<[s_name$0 : !db.char<25>, s_address$0 : !db.string], ["s_name", "s_address"]> {result_id = 0 : i32}
    return
  }
}

