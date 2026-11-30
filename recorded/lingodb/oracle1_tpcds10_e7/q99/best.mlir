module {
  dbq.table @call_center {columns = {cc_call_center_sk = i32, cc_name = !db.nullable<!db.string>}, indexes = {call_center.pk = ["cc_call_center_sk"]}}
  dbq.table @catalog_sales {columns = {cs_call_center_sk = i32, cs_ship_date_sk = i32, cs_ship_mode_sk = i32, cs_sold_date_sk = !db.nullable<i32>, cs_warehouse_sk = i32}, indexes = {catalog_sales.pk = ["cs_item_sk", "cs_order_number"]}}
  dbq.table @date_dim {columns = {d_date_sk = i32}, indexes = {date_dim.pk = ["d_date_sk"]}}
  dbq.table @ship_mode {columns = {sm_ship_mode_sk = i32, sm_type = !db.nullable<!db.char<30>>}, indexes = {ship_mode.pk = ["sm_ship_mode_sk"]}}
  dbq.table @warehouse {columns = {w_warehouse_name = !db.nullable<!db.string>, w_warehouse_sk = i32}, indexes = {warehouse.pk = ["w_warehouse_sk"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["cs_ship_date_sk not null", "cs_warehouse_sk not null", "cs_ship_mode_sk not null", "cs_call_center_sk not null", "cs_ship_date_sk not null", "cs_warehouse_sk not null", "cs_ship_mode_sk not null", "cs_call_center_sk not null"], rows = 14246559.954101563 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_call_center_sk => @catalog_sales::@cs_call_center_sk__notnull({type = i32}), cs_ship_date_sk => @catalog_sales::@cs_ship_date_sk__notnull({type = i32}), cs_ship_mode_sk => @catalog_sales::@cs_ship_mode_sk__notnull({type = i32}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = !db.nullable<i32>}), cs_warehouse_sk => @catalog_sales::@cs_warehouse_sk__notnull({type = i32})} datasource: "0000FEFF00000800000000000000FEFF00000F0000000000000063735F736869705F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F77617265686F7573655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736869705F6D6F64655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000110000000000000063735F63616C6C5F63656E7465725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736869705F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F77617265686F7573655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736869705F6D6F64655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000110000000000000063735F63616C6C5F63656E7465725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {rows = 1.000000e+01 : f64, table_identifier = "warehouse", total_rows = 1.000000e+01 : f64} strategy = full columns: {w_warehouse_name => @warehouse::@w_warehouse_name({type = !db.nullable<!db.string>}), w_warehouse_sk => @warehouse::@w_warehouse_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.scan  {rows = 2.000000e+01 : f64, table_identifier = "ship_mode", total_rows = 2.000000e+01 : f64} strategy = full columns: {sm_ship_mode_sk => @ship_mode::@sm_ship_mode_sk({type = i32}), sm_type => @ship_mode::@sm_type({type = !db.nullable<!db.char<30>>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.scan  {pushdown = ["d_month_seq not null", "d_month_seq >= 1179", "d_month_seq <= 1190", "d_month_seq not null", "d_month_seq not null"], rows = 428.021484375 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F7365710000010000000000000000000100020005020003000100000000000000030004009B040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000302000300010000000000000003000400A6040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.join inner %3, %0  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_ship_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 71284.721351421642 : f64}
    %5 = dbq.join inner %1, %4  on [@warehouse::@w_warehouse_sk] = [@catalog_sales::@cs_warehouse_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 71284.721351421656 : f64}
    %6 = dbq.scan  {rows = 2.400000e+01 : f64, table_identifier = "call_center", total_rows = 2.400000e+01 : f64} strategy = full columns: {cc_call_center_sk => @call_center::@cc_call_center_sk({type = i32}), cc_name => @call_center::@cc_name({type = !db.nullable<!db.string>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %7 = dbq.join inner %2, %5  on [@ship_mode::@sm_ship_mode_sk] = [@catalog_sales::@cs_ship_mode_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 71284.721351421656 : f64}
    %8 = dbq.join inner %6, %7  on [@call_center::@cc_call_center_sk] = [@catalog_sales::@cs_call_center_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 71284.721351421642 : f64}
    %9 = dbq.map %8 computes : [@tmp_attr::@substr_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %13 = db.constant(20 : i32) : i32
      %14 = db.constant(1 : i32) : i32
      %15 = tuples.getcol %arg0 @warehouse::@w_warehouse_name : !db.nullable<!db.string>
      %16 = db.runtime_call "Substring"(%15, %14, %13) : (!db.nullable<!db.string>, i32, i32) -> !db.nullable<!db.string>
      tuples.return %16 : !db.nullable<!db.string>
    } attributes {rows = 71284.721351421642 : f64}
    %10 = dbq.map %9 computes : [@aggMap::@tmp_attr_u_6({type = i32}),@aggMap::@tmp_attr_u_7({type = i32}),@aggMap::@tmp_attr_u_8({type = i32}),@aggMap::@tmp_attr_u_9({type = i32}),@aggMap::@tmp_attr_u_10({type = i32})] (%arg0: !tuples.tuple){
      %13 = db.constant(120 : i32) : i32
      %14 = db.constant(90 : i32) : i32
      %15 = db.constant(60 : i32) : i32
      %16 = db.constant(30 : i32) : i32
      %17 = tuples.getcol %arg0 @catalog_sales::@cs_ship_date_sk__notnull : i32
      %18 = db.as_nullable %17 : i32 -> <i32>
      %19 = tuples.getcol %arg0 @catalog_sales::@cs_sold_date_sk : !db.nullable<i32>
      %20 = db.sub %18 : !db.nullable<i32>, %19 : !db.nullable<i32>
      %21 = db.compare lte %20 : !db.nullable<i32>, %16 : i32
      %22 = db.derive_truth %21 : !db.nullable<i1>
      %23 = arith.extui %22 : i1 to i32
      %24 = db.between %20 : !db.nullable<i32> between %16 : i32, %15 : i32, lowerInclusive : false, upperInclusive : true
      %25 = db.derive_truth %24 : !db.nullable<i1>
      %26 = arith.extui %25 : i1 to i32
      %27 = db.between %20 : !db.nullable<i32> between %15 : i32, %14 : i32, lowerInclusive : false, upperInclusive : true
      %28 = db.derive_truth %27 : !db.nullable<i1>
      %29 = arith.extui %28 : i1 to i32
      %30 = db.between %20 : !db.nullable<i32> between %14 : i32, %13 : i32, lowerInclusive : false, upperInclusive : true
      %31 = db.derive_truth %30 : !db.nullable<i1>
      %32 = arith.extui %31 : i1 to i32
      %33 = db.compare gt %20 : !db.nullable<i32>, %13 : i32
      %34 = db.derive_truth %33 : !db.nullable<i1>
      %35 = arith.extui %34 : i1 to i32
      tuples.return %23, %26, %29, %32, %35 : i32, i32, i32, i32, i32
    } attributes {rows = 71284.721351421642 : f64}
    %11 = dbq.aggregate %10 [@tmp_attr::@substr_1,@ship_mode::@sm_type,@call_center::@cc_name] computes : [@tmp_attr_u_5::@sum_2({type = i32}),@tmp_attr_u_4::@sum_3({type = i32}),@tmp_attr_u_3::@sum_4({type = i32}),@tmp_attr_u_1::@sum_5({type = i32}),@tmp_attr_u_2::@sum_6({type = i32})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %13 = relalg.aggrfn sum @aggMap::@tmp_attr_u_6 %arg0 : i32
      %14 = relalg.aggrfn sum @aggMap::@tmp_attr_u_7 %arg0 : i32
      %15 = relalg.aggrfn sum @aggMap::@tmp_attr_u_8 %arg0 : i32
      %16 = relalg.aggrfn sum @aggMap::@tmp_attr_u_9 %arg0 : i32
      %17 = relalg.aggrfn sum @aggMap::@tmp_attr_u_10 %arg0 : i32
      tuples.return %13, %14, %15, %16, %17 : i32, i32, i32, i32, i32
    } strategy = hash attributes {rows = 71284.721351421642 : f64}
    %12 = dbq.topk 100 %11 [(@tmp_attr::@substr_1,asc),(@ship_mode::@sm_type,asc),(@call_center::@cc_name,asc)] strategy = heap
    dbq.result %12 [@tmp_attr::@substr_1,@ship_mode::@sm_type,@call_center::@cc_name,@tmp_attr_u_5::@sum_2,@tmp_attr_u_4::@sum_3,@tmp_attr_u_3::@sum_4,@tmp_attr_u_1::@sum_5,@tmp_attr_u_2::@sum_6] => ["substr", "sm_type", "cc_name", "30 days", "31-60 days", "61-90 days", "91-120 days", ">120 days"] : !subop.local_table<[substr_1$0 : !db.nullable<!db.string>, sm_type$0 : !db.nullable<!db.char<30>>, cc_name$0 : !db.nullable<!db.string>, sum_2$0 : i32, sum_3$0 : i32, sum_4$0 : i32, sum_5$0 : i32, sum_6$0 : i32], ["substr", "sm_type", "cc_name", "30 days", "31-60 days", "61-90 days", "91-120 days", ">120 days"]> {result_id = 0 : i32}
    return
  }
}

