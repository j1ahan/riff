module {
  dbq.table @date_dim {columns = {d_date_sk = i32}}
  dbq.table @item {columns = {i_category = !db.nullable<!db.char<50>>, i_class = !db.nullable<!db.char<50>>, i_item_sk = i32}}
  dbq.table @web_sales {columns = {ws_item_sk = i32, ws_net_paid = !db.nullable<!db.decimal<7, 2>>, ws_sold_date_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["d_month_seq not null", "d_month_seq >= 1191", "d_month_seq <= 1202", "d_month_seq not null", "d_month_seq not null"], rows = 285.34765625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @d1::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000502000300010000000000000003000400A7040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000302000300010000000000000003000400B2040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["ws_sold_date_sk not null", "ws_sold_date_sk not null"], rows = 0x415B74DF80000000 : f64, table_identifier = "web_sales", total_rows = 0x415B74DF80000000 : f64} strategy = full columns: {ws_item_sk => @web_sales::@ws_item_sk({type = i32}), ws_net_paid => @web_sales::@ws_net_paid({type = !db.nullable<!db.decimal<7, 2>>}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.join inner %0, %1  on [@d1::@d_date_sk] = [@web_sales::@ws_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28115.4921875 : f64}
    %3 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_category => @item::@i_category({type = !db.nullable<!db.char<50>>}), i_class => @item::@i_class({type = !db.nullable<!db.char<50>>}), i_item_sk => @item::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %4 = dbq.join inner %2, %3  on [@web_sales::@ws_item_sk] = [@item::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 28115.4921875 : f64}
    %5 = dbq.aggregate %4 [@item::@i_category,@item::@i_class] computes : [@groupingSetAgg_0::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %26 = relalg.aggrfn sum @web_sales::@ws_net_paid %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %26 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 28115.4921875 : f64}
    %6:2 = dbq.tmp %5 [@item::@i_class,@groupingSetAgg_0::@sum_0,@item::@i_category] -> !tuples.tuplestream, !tuples.tuplestream
    %7 = dbq.map %6#1 computes : [@groupingSetMapToNull_0::@tmp_0({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_0::@tmp_1({type = !db.nullable<!db.char<50>>})] (%arg0: !tuples.tuple){
      %26 = tuples.getcol %arg0 @item::@i_category : !db.nullable<!db.char<50>>
      %27 = tuples.getcol %arg0 @item::@i_class : !db.nullable<!db.char<50>>
      tuples.return %26, %27 : !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>
    } attributes {rows = 28115.4921875 : f64}
    %8 = dbq.map %7 computes : [@aggMap::@intval0({type = i64})] (%arg0: !tuples.tuple){
      %c0_i64 = arith.constant 0 : i64
      tuples.return %c0_i64 : i64
    } attributes {rows = 28115.4921875 : f64}
    %9 = dbq.aggregate %6#0 [@item::@i_category] computes : [@groupingSetAgg_1::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %26 = relalg.aggrfn sum @groupingSetAgg_0::@sum_0 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %26 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 28115.4921875 : f64}
    %10:2 = dbq.tmp %9 [@groupingSetAgg_1::@sum_0,@item::@i_category] -> !tuples.tuplestream, !tuples.tuplestream
    %11 = dbq.map %10#1 computes : [@groupingSet_1::@tmp_1({type = !db.nullable<!db.char<50>>})] (%arg0: !tuples.tuple){
      %26 = db.null : <!db.char<50>>
      tuples.return %26 : !db.nullable<!db.char<50>>
    } attributes {rows = 28115.4921875 : f64}
    %12 = dbq.map %11 computes : [@groupingSetMapToNull_1::@tmp_0({type = !db.nullable<!db.char<50>>})] (%arg0: !tuples.tuple){
      %26 = tuples.getcol %arg0 @item::@i_category : !db.nullable<!db.char<50>>
      tuples.return %26 : !db.nullable<!db.char<50>>
    } attributes {rows = 28115.4921875 : f64}
    %13 = dbq.map %12 computes : [@aggMap::@intval2({type = i64})] (%arg0: !tuples.tuple){
      %c2_i64 = arith.constant 2 : i64
      tuples.return %c2_i64 : i64
    } attributes {rows = 28115.4921875 : f64}
    %14 = dbq.fence %8, %13 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %26 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion1::@tmp_0({type = !db.nullable<!db.char<50>>})=[@groupingSetMapToNull_0::@tmp_0,@groupingSetMapToNull_1::@tmp_0], @rollupUnion1::@tmp_1({type = !db.nullable<!db.char<50>>})=[@groupingSetMapToNull_0::@tmp_1,@groupingSet_1::@tmp_1], @rollupUnion1::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})=[@groupingSetAgg_0::@sum_0,@groupingSetAgg_1::@sum_0], @rollupUnion1::@intval0({type = i64})=[@aggMap::@intval0,@aggMap::@intval2]}
      tuples.return %26 : !tuples.tuplestream
    } attributes {rows = 56230.984375 : f64}
    %15 = dbq.aggregate %10#0 [] computes : [@groupingSetAgg_2::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %26 = relalg.aggrfn sum @groupingSetAgg_1::@sum_0 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %26 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %16 = dbq.map %15 computes : [@groupingSet_2::@tmp_0({type = !db.nullable<!db.char<50>>}),@groupingSet_2::@tmp_1({type = !db.nullable<!db.char<50>>})] (%arg0: !tuples.tuple){
      %26 = db.null : <!db.char<50>>
      tuples.return %26, %26 : !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>
    } attributes {rows = 1.000000e+00 : f64}
    %17 = dbq.map %16 computes : [@aggMap::@intval3({type = i64})] (%arg0: !tuples.tuple){
      %c3_i64 = arith.constant 3 : i64
      tuples.return %c3_i64 : i64
    } attributes {rows = 1.000000e+00 : f64}
    %18 = dbq.fence %14, %17 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %26 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_12::@tmp_0({type = !db.nullable<!db.char<50>>})=[@rollupUnion1::@tmp_0,@groupingSet_2::@tmp_0], @rollupUnion_u_12::@tmp_1({type = !db.nullable<!db.char<50>>})=[@rollupUnion1::@tmp_1,@groupingSet_2::@tmp_1], @rollupUnion_u_12::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})=[@rollupUnion1::@sum_0,@groupingSetAgg_2::@sum_0], @rollupUnion_u_12::@intval0({type = i64})=[@rollupUnion1::@intval0,@aggMap::@intval3]}
      tuples.return %26 : !tuples.tuplestream
    } attributes {rows = 56231.984375 : f64}
    %19 = dbq.map %18 computes : [@tmp_attr_u_1::@grouping_3({type = i64})] (%arg0: !tuples.tuple){
      %c1_i64 = arith.constant 1 : i64
      %26 = tuples.getcol %arg0 @rollupUnion_u_12::@intval0 : i64
      %27 = arith.shrui %26, %c1_i64 : i64
      %28 = arith.andi %27, %c1_i64 : i64
      tuples.return %28 : i64
    } attributes {rows = 56231.984375 : f64}
    %20 = dbq.map %19 computes : [@tmp_attr_u_2::@grouping_2({type = i64})] (%arg0: !tuples.tuple){
      %c1_i64 = arith.constant 1 : i64
      %26 = tuples.getcol %arg0 @rollupUnion_u_12::@intval0 : i64
      %27 = arith.andi %26, %c1_i64 : i64
      tuples.return %27 : i64
    } attributes {rows = 56231.984375 : f64}
    %21 = dbq.map %20 computes : [@map_u_2::@tmp_attr_u_3({type = i64}),@map_u_2::@tmp_attr_u_4({type = !db.nullable<!db.char<50>>})] (%arg0: !tuples.tuple){
      %26 = db.constant(0 : i32) : i64
      %27 = tuples.getcol %arg0 @tmp_attr_u_2::@grouping_2 : i64
      %28 = tuples.getcol %arg0 @tmp_attr_u_1::@grouping_3 : i64
      %29 = db.add %27 : i64, %28 : i64
      %30 = db.compare eq %28 : i64, %26 : i64
      %31 = db.derive_truth %30 : i1
      %32 = scf.if %31 -> (!db.nullable<!db.char<50>>) {
        %33 = tuples.getcol %arg0 @rollupUnion_u_12::@tmp_0 : !db.nullable<!db.char<50>>
        scf.yield %33 : !db.nullable<!db.char<50>>
      } else {
        %33 = db.null : <!db.char<50>>
        scf.yield %33 : !db.nullable<!db.char<50>>
      }
      tuples.return %29, %32 : i64, !db.nullable<!db.char<50>>
    } attributes {rows = 56231.984375 : f64}
    %22 = dbq.fence %21 (%arg0: !tuples.tuplestream){
      %26 = relalg.window %arg0 partitionBy : [@map_u_2::@tmp_attr_u_3,@map_u_2::@tmp_attr_u_4] orderBy : [(@rollupUnion_u_12::@sum_0,desc)] rows_between : -9223372036854775808 and 0 computes : [@tmp_attr_u_6::@rank({type = i64})] (%arg1: !tuples.tuplestream,%arg2: !tuples.tuple){
        %27 = relalg.rank %arg1
        tuples.return %27 : i64
      }
      tuples.return %26 : !tuples.tuplestream
    } attributes {rows = 56231.984375 : f64}
    %23 = dbq.map %22 computes : [@map_u_3::@tmp_attr_u_5({type = i64})] (%arg0: !tuples.tuple){
      %26 = tuples.getcol %arg0 @tmp_attr_u_2::@grouping_2 : i64
      %27 = tuples.getcol %arg0 @tmp_attr_u_1::@grouping_3 : i64
      %28 = db.add %26 : i64, %27 : i64
      tuples.return %28 : i64
    } attributes {rows = 56231.984375 : f64}
    %24 = dbq.map %23 computes : [@map_u_4::@tmp_attr_u_7({type = !db.nullable<!db.char<50>>})] (%arg0: !tuples.tuple){
      %26 = db.constant(0 : i32) : i64
      %27 = tuples.getcol %arg0 @map_u_3::@tmp_attr_u_5 : i64
      %28 = db.compare eq %27 : i64, %26 : i64
      %29 = db.derive_truth %28 : i1
      %30 = scf.if %29 -> (!db.nullable<!db.char<50>>) {
        %31 = tuples.getcol %arg0 @rollupUnion_u_12::@tmp_0 : !db.nullable<!db.char<50>>
        scf.yield %31 : !db.nullable<!db.char<50>>
      } else {
        %31 = db.null : <!db.char<50>>
        scf.yield %31 : !db.nullable<!db.char<50>>
      }
      tuples.return %30 : !db.nullable<!db.char<50>>
    } attributes {rows = 56231.984375 : f64}
    %25 = dbq.topk 100 %24 [(@map_u_3::@tmp_attr_u_5,desc),(@map_u_4::@tmp_attr_u_7,asc),(@tmp_attr_u_6::@rank,asc)] strategy = heap
    dbq.result %25 [@rollupUnion_u_12::@sum_0,@rollupUnion_u_12::@tmp_0,@rollupUnion_u_12::@tmp_1,@map_u_3::@tmp_attr_u_5,@tmp_attr_u_6::@rank] => ["total_sum", "i_category", "i_class", "lochierarchy", "rank_within_parent"] : !subop.local_table<[sum_0$0 : !db.nullable<!db.decimal<7, 2>>, tmp_0$0 : !db.nullable<!db.char<50>>, tmp_1$0 : !db.nullable<!db.char<50>>, tmp_attr_u_5$0 : i64, rank$0 : i64], ["total_sum", "i_category", "i_class", "lochierarchy", "rank_within_parent"]> {result_id = 0 : i32}
    return
  }
}

