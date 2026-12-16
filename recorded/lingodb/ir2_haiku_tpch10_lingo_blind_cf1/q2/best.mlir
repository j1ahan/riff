module {
  dbq.table @nation {columns = {n_name = !db.char<25>, n_nationkey = i32, n_regionkey = i32}}
  dbq.table @part {columns = {p_mfgr = !db.char<25>, p_partkey = i32, p_size = i32, p_type = !db.string}}
  dbq.table @partsupp {columns = {ps_partkey = i32, ps_suppkey = i32, ps_supplycost = !db.decimal<12, 2>}}
  dbq.table @region {columns = {r_name = !db.char<25>, r_regionkey = i32}}
  dbq.table @supplier {columns = {s_acctbal = !db.decimal<12, 2>, s_address = !db.string, s_comment = !db.string, s_name = !db.char<25>, s_nationkey = i32, s_phone = !db.char<15>, s_suppkey = i32}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["r_name == 'EUROPE'"], rows = 1.000000e+00 : f64, table_identifier = "region", total_rows = 5.000000e+00 : f64} strategy = full columns: {r_name => @region_u_1::@r_name({type = !db.char<25>}), r_regionkey => @region_u_1::@r_regionkey({type = i32})} datasource: "0000FEFF00000100000000000000FEFF00000600000000000000725F6E616D6500000100000000000000000001000200000200030000000000000000000300040006000000000000004555524F50450400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {rows = 2.500000e+01 : f64, table_identifier = "nation", total_rows = 2.500000e+01 : f64} strategy = full columns: {n_name => @nation::@n_name({type = !db.char<25>}), n_nationkey => @nation_u_1::@n_nationkey({type = i32}), n_regionkey => @nation_u_1::@n_regionkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.join inner %0, %1  on [@region_u_1::@r_regionkey] = [@nation_u_1::@n_regionkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5.000000e+00 : f64}
    %3:2 = dbq.tmp %2 [@region_u_1::@r_regionkey,@nation::@n_name,@region_u_1::@r_name,@nation_u_1::@n_nationkey,@nation_u_1::@n_regionkey] -> !tuples.tuplestream, !tuples.tuplestream
    %4 = dbq.rename %3#0 renamed : [@nation::@n_nationkey({type = i32})=[@nation_u_1::@n_nationkey],@nation::@n_regionkey({type = i32})=[@nation_u_1::@n_regionkey],@region::@r_name({type = !db.char<25>})=[@region_u_1::@r_name],@region::@r_regionkey({type = i32})=[@region_u_1::@r_regionkey]]
    %5 = dbq.scan  {rows = 1.000000e+05 : f64, table_identifier = "supplier", total_rows = 1.000000e+05 : f64, virtual} strategy = full columns: {s_acctbal => @supplier::@s_acctbal({type = !db.decimal<12, 2>}), s_address => @supplier::@s_address({type = !db.string}), s_comment => @supplier::@s_comment({type = !db.string}), s_name => @supplier::@s_name({type = !db.char<25>}), s_nationkey => @supplier::@s_nationkey({type = i32}), s_phone => @supplier::@s_phone({type = !db.char<15>}), s_suppkey => @supplier::@s_suppkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %6 = dbq.scan  {pushdown = ["p_size == 15"], rows = 41015.625 : f64, table_identifier = "part", total_rows = 2.000000e+06 : f64} strategy = full columns: {p_mfgr => @part::@p_mfgr({type = !db.char<25>}), p_partkey => @part::@p_partkey({type = i32}), p_size => @part::@p_size({type = i32}), p_type => @part::@p_type({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000600000000000000705F73697A650000010000000000000000000100020000020003000100000000000000030004000F000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.filter %6 (%arg0: !tuples.tuple){
      %21 = db.constant("%BRASS") : !db.string
      %22 = tuples.getcol %arg0 @part::@p_type : !db.string
      %23 = db.runtime_call "Like"(%22, %21) : (!db.string, !db.string) -> i1
      tuples.return %23 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 3.906250e+03 : f64, selectivity = 0.17578125 : f64}
    %8 = dbq.scan  {rows = 1.000000e+05 : f64, table_identifier = "supplier", total_rows = 1.000000e+05 : f64} strategy = full columns: {s_nationkey => @supplier_u_1::@s_nationkey({type = i32}), s_suppkey => @supplier_u_1::@s_suppkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %9 = dbq.join inner %3#1, %8  on [@nation_u_1::@n_nationkey] = [@supplier_u_1::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2.000000e+04 : f64}
    %10 = dbq.scan  {rows = 8.000000e+06 : f64, table_identifier = "partsupp", total_rows = 8.000000e+06 : f64} strategy = full columns: {ps_partkey => @partsupp_u_1::@ps_partkey({type = i32}), ps_suppkey => @partsupp_u_1::@ps_suppkey({type = i32}), ps_supplycost => @partsupp_u_1::@ps_supplycost({type = !db.decimal<12, 2>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %11 = dbq.join inner %9, %10  on [@supplier_u_1::@s_suppkey] = [@partsupp_u_1::@ps_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1600000.0000000002 : f64}
    %12 = dbq.groupjoin %7, %11 behavior = inner [@part::@p_partkey] = [@partsupp_u_1::@ps_partkey] (%arg0: !tuples.tuple){
      tuples.return
    } mapped : [] (){
      tuples.return
    } computes : [@tmp_attr::@min_0({type = !db.nullable<!db.decimal<12, 2>>}),@moved_aggr::@p_mfgr({type = !db.char<25>}),@moved_aggr_u_1::@p_partkey({type = i32})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %21 = relalg.aggrfn min @partsupp_u_1::@ps_supplycost %arg0 : !db.nullable<!db.decimal<12, 2>>
      %22 = relalg.aggrfn any @part::@p_mfgr %arg0 : !db.char<25>
      %23 = relalg.aggrfn any @part::@p_partkey %arg0 : i32
      tuples.return %21, %22, %23 : !db.nullable<!db.decimal<12, 2>>, !db.char<25>, i32
    }
    %13 = dbq.rename %12 renamed : [@part::@p_mfgr({type = !db.char<25>})=[@moved_aggr::@p_mfgr],@part::@p_partkey({type = i32})=[@moved_aggr_u_1::@p_partkey]]
    %14 = dbq.filter %13 (%arg0: !tuples.tuple){
      %21 = tuples.getcol %arg0 @tmp_attr::@min_0 : !db.nullable<!db.decimal<12, 2>>
      %22 = db.isnull %21 : <!db.decimal<12, 2>>
      %23 = db.not %22 : i1
      tuples.return %23 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1600000.0000000002 : f64}
    %15 = dbq.map %14 computes : [@tmp_attr::@min_0__notnullsel({type = !db.decimal<12, 2>})] (%arg0: !tuples.tuple){
      %21 = tuples.getcol %arg0 @tmp_attr::@min_0 : !db.nullable<!db.decimal<12, 2>>
      %22 = db.nullable_get_val %21 : <!db.decimal<12, 2>>
      tuples.return %22 : !db.decimal<12, 2>
    }
    %16 = dbq.scan  {rows = 8.000000e+06 : f64, table_identifier = "partsupp", total_rows = 8.000000e+06 : f64} strategy = full columns: {ps_partkey => @partsupp::@ps_partkey({type = i32}), ps_suppkey => @partsupp::@ps_suppkey({type = i32}), ps_supplycost => @partsupp::@ps_supplycost({type = !db.decimal<12, 2>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %17 = dbq.join inner %15, %16  on [@part::@p_partkey,@tmp_attr::@min_0__notnullsel] = [@partsupp::@ps_partkey,@partsupp::@ps_supplycost] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 1250.0000000000002 : f64}
    %18 = dbq.join inner %5, %17  on [@supplier::@s_suppkey] = [@partsupp::@ps_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "supplier.pk", nulls_equal = [0 : i8], rows = 1250.0000000000005 : f64, table = "supplier"}
    %19 = dbq.join inner %4, %18  on [@nation::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 250.00000000000009 : f64}
    %20 = dbq.topk 100 %19 [(@supplier::@s_acctbal,desc),(@nation::@n_name,asc),(@supplier::@s_name,asc),(@part::@p_partkey,asc)] strategy = heap
    dbq.result %20 [@supplier::@s_acctbal,@supplier::@s_name,@nation::@n_name,@part::@p_partkey,@part::@p_mfgr,@supplier::@s_address,@supplier::@s_phone,@supplier::@s_comment] => ["s_acctbal", "s_name", "n_name", "p_partkey", "p_mfgr", "s_address", "s_phone", "s_comment"] : !subop.local_table<[s_acctbal$0 : !db.decimal<12, 2>, s_name$0 : !db.char<25>, n_name$0 : !db.char<25>, p_partkey$0 : i32, p_mfgr$0 : !db.char<25>, s_address$0 : !db.string, s_phone$0 : !db.char<15>, s_comment$0 : !db.string], ["s_acctbal", "s_name", "n_name", "p_partkey", "p_mfgr", "s_address", "s_phone", "s_comment"]> {result_id = 0 : i32, workers = 16 : i64}
    return
  }
}

