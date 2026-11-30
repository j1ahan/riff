module {
  dbq.table @nation {columns = {n_name = !db.char<25>, n_nationkey = i32}, indexes = {nation.pk = ["n_nationkey"]}}
  dbq.table @partsupp {columns = {ps_availqty = i32, ps_partkey = i32, ps_suppkey = i32, ps_supplycost = !db.decimal<12, 2>}, indexes = {partsupp.pk = ["ps_partkey", "ps_suppkey"]}}
  dbq.table @supplier {columns = {s_nationkey = i32, s_suppkey = i32}, indexes = {supplier.pk = ["s_suppkey"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 8.000000e+06 : f64, table_identifier = "partsupp", total_rows = 8.000000e+06 : f64} strategy = full columns: {ps_availqty => @partsupp::@ps_availqty({type = i32}), ps_partkey => @partsupp::@ps_partkey({type = i32}), ps_suppkey => @partsupp::@ps_suppkey({type = i32}), ps_supplycost => @partsupp::@ps_supplycost({type = !db.decimal<12, 2>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {rows = 1.000000e+05 : f64, table_identifier = "supplier", total_rows = 1.000000e+05 : f64} strategy = full columns: {s_nationkey => @supplier::@s_nationkey({type = i32}), s_suppkey => @supplier::@s_suppkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.scan  {pushdown = ["n_name == 'GERMANY'"], rows = 1.000000e+00 : f64, table_identifier = "nation", total_rows = 2.500000e+01 : f64} strategy = full columns: {n_name => @nation::@n_name({type = !db.char<25>}), n_nationkey => @nation::@n_nationkey({type = i32})} datasource: "0000FEFF00000100000000000000FEFF000006000000000000006E5F6E616D6500000100000000000000000001000200000200030000000000000000000300040007000000000000004745524D414E590400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.join inner %2, %1  on [@nation::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4.000000e+03 : f64}
    %4 = dbq.join inner %3, %0  on [@supplier::@s_suppkey] = [@partsupp::@ps_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3.200000e+05 : f64}
    %5 = dbq.map %4 computes : [@aggMap::@tmp_attr_u_1({type = !db.decimal<31, 2>})] (%arg0: !tuples.tuple){
      %15 = tuples.getcol %arg0 @partsupp::@ps_supplycost : !db.decimal<12, 2>
      %16 = tuples.getcol %arg0 @partsupp::@ps_availqty : i32
      %17 = db.cast %16 : i32 -> !db.decimal<19, 0>
      %18 = db.mul %15 : !db.decimal<12, 2>, %17 : !db.decimal<19, 0>
      tuples.return %18 : !db.decimal<31, 2>
    } attributes {rows = 3.200000e+05 : f64}
    %6:2 = dbq.tmp %5 [@supplier::@s_suppkey,@supplier::@s_nationkey,@partsupp::@ps_suppkey,@nation::@n_nationkey,@partsupp::@ps_availqty,@partsupp::@ps_supplycost,@aggMap::@tmp_attr_u_1,@partsupp::@ps_partkey,@nation::@n_name] -> !tuples.tuplestream, !tuples.tuplestream
    %7 = dbq.aggregate %6#1 [@partsupp::@ps_partkey] computes : [@tmp_attr::@sum_0({type = !db.decimal<31, 2>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %15 = relalg.aggrfn sum @aggMap::@tmp_attr_u_1 %arg0 : !db.decimal<31, 2>
      tuples.return %15 : !db.decimal<31, 2>
    } strategy = hash attributes {rows = 3.200000e+05 : f64}
    %8 = dbq.rename %6#0 renamed : [@nation_u_1::@n_name({type = !db.char<25>})=[@nation::@n_name],@nation_u_1::@n_nationkey({type = i32})=[@nation::@n_nationkey],@partsupp_u_1::@ps_availqty({type = i32})=[@partsupp::@ps_availqty],@partsupp_u_1::@ps_suppkey({type = i32})=[@partsupp::@ps_suppkey],@partsupp_u_1::@ps_supplycost({type = !db.decimal<12, 2>})=[@partsupp::@ps_supplycost],@supplier_u_1::@s_nationkey({type = i32})=[@supplier::@s_nationkey],@supplier_u_1::@s_suppkey({type = i32})=[@supplier::@s_suppkey],@aggMap_u_1::@tmp_attr_u_3({type = !db.decimal<31, 2>})=[@aggMap::@tmp_attr_u_1]]
    %9 = dbq.aggregate %8 [] computes : [@tmp_attr_u_2::@sum_1({type = !db.nullable<!db.decimal<31, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %15 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_3 %arg0 : !db.nullable<!db.decimal<31, 2>>
      tuples.return %15 : !db.nullable<!db.decimal<31, 2>>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %10 = dbq.map %9 computes : [@map_u_6::@tmp_attr_u_4({type = !db.nullable<!db.decimal<38, 8>>})] (%arg0: !tuples.tuple){
      %15 = db.constant("0.0000100000") : !db.decimal<11, 10>
      %16 = tuples.getcol %arg0 @tmp_attr_u_2::@sum_1 : !db.nullable<!db.decimal<31, 2>>
      %17 = db.mul %16 : !db.nullable<!db.decimal<31, 2>>, %15 : !db.decimal<11, 10>
      tuples.return %17 : !db.nullable<!db.decimal<38, 8>>
    } attributes {rows = 1.000000e+00 : f64}
    %11 = dbq.filter %10 (%arg0: !tuples.tuple){
      %15 = tuples.getcol %arg0 @map_u_6::@tmp_attr_u_4 : !db.nullable<!db.decimal<38, 8>>
      %16 = db.isnull %15 : <!db.decimal<38, 8>>
      %17 = db.not %16 : i1
      tuples.return %17 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.000000e+00 : f64}
    %12 = dbq.map %11 computes : [@map_u_6::@tmp_attr_u_4__notnullsel({type = !db.decimal<38, 8>})] (%arg0: !tuples.tuple){
      %15 = tuples.getcol %arg0 @map_u_6::@tmp_attr_u_4 : !db.nullable<!db.decimal<38, 8>>
      %16 = db.nullable_get_val %15 : <!db.decimal<38, 8>>
      tuples.return %16 : !db.decimal<38, 8>
    }
    %13 = dbq.join inner %12, %7  (%arg0: !tuples.tuple){
      %15 = tuples.getcol %arg0 @tmp_attr::@sum_0 : !db.decimal<31, 2>
      %16 = db.cast %15 : !db.decimal<31, 2> -> !db.decimal<38, 8>
      %17 = tuples.getcol %arg0 @map_u_6::@tmp_attr_u_4__notnullsel : !db.decimal<38, 8>
      %18 = db.compare gt %16 : !db.decimal<38, 8>, %17 : !db.decimal<38, 8>
      tuples.return %18 : i1
    }  strategy = nested_loop build = left attributes {rows = 8.000000e+04 : f64}
    %14 = dbq.sort %13 [(@tmp_attr::@sum_0,desc)] {rows = 8.000000e+04 : f64}
    dbq.result %14 [@partsupp::@ps_partkey,@tmp_attr::@sum_0] => ["ps_partkey", "value"] : !subop.local_table<[ps_partkey$0 : i32, sum_0$0 : !db.decimal<31, 2>], ["ps_partkey", "value"]> {result_id = 0 : i32}
    return
  }
}

