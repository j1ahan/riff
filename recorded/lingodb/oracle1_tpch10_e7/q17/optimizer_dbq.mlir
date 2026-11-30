module {
  dbq.table @lineitem {columns = {l_extendedprice = !db.decimal<12, 2>, l_partkey = i32, l_quantity = !db.decimal<12, 2>}, indexes = {lineitem.pk = ["l_orderkey", "l_linenumber"]}}
  dbq.table @part {columns = {p_brand = !db.char<10>, p_container = !db.char<10>, p_partkey = i32}, indexes = {part.pk = ["p_partkey"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 0x418C9A8420000000 : f64, table_identifier = "lineitem", total_rows = 0x418C9A8420000000 : f64} strategy = full columns: {l_extendedprice => @lineitem::@l_extendedprice({type = !db.decimal<12, 2>}), l_partkey => @lineitem::@l_partkey({type = i32}), l_quantity => @lineitem::@l_quantity({type = !db.decimal<12, 2>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["p_brand == 'Brand#23'", "p_container == 'MED BOX'"], rows = 3.906250e+03 : f64, table_identifier = "part", total_rows = 2.000000e+06 : f64} strategy = full columns: {p_brand => @part::@p_brand({type = !db.char<10>}), p_container => @part::@p_container({type = !db.char<10>}), p_partkey => @part::@p_partkey({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000700000000000000705F6272616E6400000100000000000000000001000200000200030000000000000000000300040008000000000000004272616E642332330400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000705F636F6E7461696E657200000100000000000000000001000200000200030000000000000000000300040007000000000000004D454420424F580400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {rows = 0x418C9A8420000000 : f64, table_identifier = "lineitem", total_rows = 0x418C9A8420000000 : f64} strategy = full columns: {l_partkey => @lineitem_u_1::@l_partkey({type = i32}), l_quantity => @lineitem_u_1::@l_quantity({type = !db.decimal<12, 2>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.groupjoin %1, %2 behavior = inner [@part::@p_partkey] = [@lineitem_u_1::@l_partkey] (%arg0: !tuples.tuple){
      tuples.return
    } mapped : [] (){
      tuples.return
    } computes : [@aggr_rw::@rw0({type = !db.nullable<!db.decimal<12, 2>>}),@aggr_rw::@rw1({type = i64}),@moved_aggr::@p_partkey({type = i32})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %12 = relalg.aggrfn sum @lineitem_u_1::@l_quantity %arg0 : !db.nullable<!db.decimal<12, 2>>
      %13 = relalg.aggrfn count @lineitem_u_1::@l_quantity %arg0 : i64
      %14 = relalg.aggrfn any @part::@p_partkey %arg0 : i32
      tuples.return %12, %13, %14 : !db.nullable<!db.decimal<12, 2>>, i64, i32
    }
    %4 = dbq.rename %3 renamed : [@part::@p_partkey({type = i32})=[@moved_aggr::@p_partkey]]
    %5 = dbq.map %4 computes : [@tmp_attr::@avg_0({type = !db.nullable<!db.decimal<31, 21>>})] (%arg0: !tuples.tuple){
      %12 = tuples.getcol %arg0 @aggr_rw::@rw0 : !db.nullable<!db.decimal<12, 2>>
      %13 = tuples.getcol %arg0 @aggr_rw::@rw1 : i64
      %14 = db.cast %13 : i64 -> !db.decimal<19, 0>
      %15 = db.div %12 : !db.nullable<!db.decimal<12, 2>>, %14 : !db.decimal<19, 0>
      tuples.return %15 : !db.nullable<!db.decimal<31, 21>>
    } attributes {rows = 0x418C9A8420000000 : f64}
    %6 = dbq.map %5 computes : [@map_u_3::@tmp_attr_u_1({type = !db.nullable<!db.decimal<33, 22>>})] (%arg0: !tuples.tuple){
      %12 = db.constant("0.2") : !db.decimal<2, 1>
      %13 = tuples.getcol %arg0 @tmp_attr::@avg_0 : !db.nullable<!db.decimal<31, 21>>
      %14 = db.mul %12 : !db.decimal<2, 1>, %13 : !db.nullable<!db.decimal<31, 21>>
      tuples.return %14 : !db.nullable<!db.decimal<33, 22>>
    } attributes {rows = 0x418C9A8420000000 : f64}
    %7 = dbq.filter %6 (%arg0: !tuples.tuple){
      %12 = tuples.getcol %arg0 @map_u_3::@tmp_attr_u_1 : !db.nullable<!db.decimal<33, 22>>
      %13 = db.isnull %12 : <!db.decimal<33, 22>>
      %14 = db.not %13 : i1
      tuples.return %14 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 0x418C9A8420000000 : f64}
    %8 = dbq.map %7 computes : [@map_u_3::@tmp_attr_u_1__notnullsel({type = !db.decimal<33, 22>})] (%arg0: !tuples.tuple){
      %12 = tuples.getcol %arg0 @map_u_3::@tmp_attr_u_1 : !db.nullable<!db.decimal<33, 22>>
      %13 = db.nullable_get_val %12 : <!db.decimal<33, 22>>
      tuples.return %13 : !db.decimal<33, 22>
    }
    %9 = dbq.join inner %8, %0  on [@part::@p_partkey] = [@lineitem::@l_partkey] (%arg0: !tuples.tuple){
      %12 = tuples.getcol %arg0 @lineitem::@l_quantity : !db.decimal<12, 2>
      %13 = db.cast %12 : !db.decimal<12, 2> -> !db.decimal<33, 22>
      %14 = tuples.getcol %arg0 @map_u_3::@tmp_attr_u_1__notnullsel : !db.decimal<33, 22>
      %15 = db.compare lt %13 : !db.decimal<33, 22>, %14 : !db.decimal<33, 22>
      tuples.return %15 : i1
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 878497.66468425386 : f64}
    %10 = dbq.aggregate %9 [] computes : [@tmp_attr_u_2::@sum_2({type = !db.nullable<!db.decimal<12, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %12 = relalg.aggrfn sum @lineitem::@l_extendedprice %arg0 : !db.nullable<!db.decimal<12, 2>>
      tuples.return %12 : !db.nullable<!db.decimal<12, 2>>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %11 = dbq.map %10 computes : [@map_u_7::@tmp_attr_u_3({type = !db.nullable<!db.decimal<17, 6>>})] (%arg0: !tuples.tuple){
      %12 = db.constant("7.0") : !db.decimal<2, 1>
      %13 = tuples.getcol %arg0 @tmp_attr_u_2::@sum_2 : !db.nullable<!db.decimal<12, 2>>
      %14 = db.div %13 : !db.nullable<!db.decimal<12, 2>>, %12 : !db.decimal<2, 1>
      tuples.return %14 : !db.nullable<!db.decimal<17, 6>>
    } attributes {rows = 1.000000e+00 : f64}
    dbq.result %11 [@map_u_7::@tmp_attr_u_3] => ["avg_yearly"] : !subop.local_table<[tmp_attr_u_3$0 : !db.nullable<!db.decimal<17, 6>>], ["avg_yearly"]> {result_id = 0 : i32}
    return
  }
}

