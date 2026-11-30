module {
  dbq.table @lineitem {columns = {l_discount = !db.decimal<12, 2>, l_extendedprice = !db.decimal<12, 2>, l_orderkey = i32, l_partkey = i32, l_quantity = !db.decimal<12, 2>, l_suppkey = i32}, indexes = {lineitem.pk = ["l_orderkey", "l_linenumber"]}}
  dbq.table @nation {columns = {n_name = !db.char<25>, n_nationkey = i32}, indexes = {nation.pk = ["n_nationkey"]}}
  dbq.table @orders {columns = {o_orderdate = !db.date<day>, o_orderkey = i32}, indexes = {orders.pk = ["o_orderkey"]}}
  dbq.table @part {columns = {p_name = !db.string, p_partkey = i32}, indexes = {part.pk = ["p_partkey"]}}
  dbq.table @partsupp {columns = {ps_partkey = i32, ps_suppkey = i32, ps_supplycost = !db.decimal<12, 2>}, indexes = {partsupp.pk = ["ps_partkey", "ps_suppkey"]}}
  dbq.table @supplier {columns = {s_nationkey = i32, s_suppkey = i32}, indexes = {supplier.pk = ["s_suppkey"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 2.000000e+06 : f64, table_identifier = "part", total_rows = 2.000000e+06 : f64} strategy = full columns: {p_name => @part::@p_name({type = !db.string}), p_partkey => @part::@p_partkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {rows = 1.000000e+05 : f64, table_identifier = "supplier", total_rows = 1.000000e+05 : f64} strategy = full columns: {s_nationkey => @supplier::@s_nationkey({type = i32}), s_suppkey => @supplier::@s_suppkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.filter %0 (%arg0: !tuples.tuple){
      %15 = db.constant("%green%") : !db.string
      %16 = tuples.getcol %arg0 @part::@p_name : !db.string
      %17 = db.runtime_call "Like"(%16, %15) : (!db.string, !db.string) -> i1
      tuples.return %17 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 99609.375 : f64, selectivity = 0.0498046875 : f64}
    %3 = dbq.scan  {rows = 0x418C9A8420000000 : f64, table_identifier = "lineitem", total_rows = 0x418C9A8420000000 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = !db.decimal<12, 2>}), l_extendedprice => @lineitem::@l_extendedprice({type = !db.decimal<12, 2>}), l_orderkey => @lineitem::@l_orderkey({type = i32}), l_partkey => @lineitem::@l_partkey({type = i32}), l_quantity => @lineitem::@l_quantity({type = !db.decimal<12, 2>}), l_suppkey => @lineitem::@l_suppkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %4 = dbq.scan  {rows = 8.000000e+06 : f64, table_identifier = "partsupp", total_rows = 8.000000e+06 : f64} strategy = full columns: {ps_partkey => @partsupp::@ps_partkey({type = i32}), ps_suppkey => @partsupp::@ps_suppkey({type = i32}), ps_supplycost => @partsupp::@ps_supplycost({type = !db.decimal<12, 2>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.join inner %2, %3  on [@part::@p_partkey] = [@lineitem::@l_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2987586.57421875 : f64}
    %6 = dbq.scan  {rows = 1.500000e+07 : f64, table_identifier = "orders", total_rows = 1.500000e+07 : f64} strategy = full columns: {o_orderdate => @orders::@o_orderdate({type = !db.date<day>}), o_orderkey => @orders::@o_orderkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %7 = dbq.join inner %5, %6  on [@lineitem::@l_orderkey] = [@orders::@o_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2987586.57421875 : f64}
    %8 = dbq.scan  {rows = 2.500000e+01 : f64, table_identifier = "nation", total_rows = 2.500000e+01 : f64} strategy = full columns: {n_name => @nation::@n_name({type = !db.char<25>}), n_nationkey => @nation::@n_nationkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %9 = dbq.join inner %8, %1  on [@nation::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.000000e+05 : f64}
    %10 = dbq.join inner %9, %4  on [@supplier::@s_suppkey] = [@partsupp::@ps_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8000000.0000000009 : f64}
    %11 = dbq.join inner %7, %10  on [@lineitem::@l_suppkey,@lineitem::@l_partkey] = [@supplier::@s_suppkey,@partsupp::@ps_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 23900692.593750007 : f64}
    %12 = dbq.map %11 computes : [@tmp_attr::@o_year({type = i64}),@map_u_3::@tmp_attr_u_1({type = !db.decimal<33, 4>})] (%arg0: !tuples.tuple){
      %15 = db.constant(1 : i32) : !db.decimal<21, 2>
      %16 = db.constant("year") : !db.char<4>
      %17 = tuples.getcol %arg0 @orders::@o_orderdate : !db.date<day>
      %18 = db.runtime_call "ExtractFromDate"(%16, %17) : (!db.char<4>, !db.date<day>) -> i64
      %19 = tuples.getcol %arg0 @lineitem::@l_extendedprice : !db.decimal<12, 2>
      %20 = tuples.getcol %arg0 @lineitem::@l_discount : !db.decimal<12, 2>
      %21 = db.cast %20 : !db.decimal<12, 2> -> !db.decimal<21, 2>
      %22 = db.sub %15 : !db.decimal<21, 2>, %21 : !db.decimal<21, 2>
      %23 = db.mul %19 : !db.decimal<12, 2>, %22 : !db.decimal<21, 2>
      %24 = tuples.getcol %arg0 @partsupp::@ps_supplycost : !db.decimal<12, 2>
      %25 = tuples.getcol %arg0 @lineitem::@l_quantity : !db.decimal<12, 2>
      %26 = db.mul %24 : !db.decimal<12, 2>, %25 : !db.decimal<12, 2>
      %27 = db.cast %26 : !db.decimal<24, 4> -> !db.decimal<33, 4>
      %28 = db.sub %23 : !db.decimal<33, 4>, %27 : !db.decimal<33, 4>
      tuples.return %18, %28 : i64, !db.decimal<33, 4>
    } attributes {rows = 23900692.593750007 : f64}
    %13 = dbq.aggregate %12 [@nation::@n_name,@tmp_attr::@o_year] computes : [@tmp_attr_u_2::@sum_2({type = !db.decimal<33, 4>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %15 = relalg.aggrfn sum @map_u_3::@tmp_attr_u_1 %arg0 : !db.decimal<33, 4>
      tuples.return %15 : !db.decimal<33, 4>
    } strategy = hash attributes {rows = 23900692.593750007 : f64}
    %14 = dbq.sort %13 [(@nation::@n_name,asc),(@tmp_attr::@o_year,desc)] {rows = 23900692.593750007 : f64}
    dbq.result %14 [@nation::@n_name,@tmp_attr::@o_year,@tmp_attr_u_2::@sum_2] => ["nation", "o_year", "sum_profit"] : !subop.local_table<[n_name$0 : !db.char<25>, o_year$0 : i64, sum_2$0 : !db.decimal<33, 4>], ["nation", "o_year", "sum_profit"]> {result_id = 0 : i32}
    return
  }
}

