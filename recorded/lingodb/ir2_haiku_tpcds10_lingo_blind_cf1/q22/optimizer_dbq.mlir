module {
  dbq.table @date_dim {columns = {d_date_sk = i32}}
  dbq.table @inventory {columns = {inv_date_sk = i32, inv_item_sk = i32, inv_quantity_on_hand = !db.nullable<i32>}}
  dbq.table @item {columns = {i_brand = !db.nullable<!db.char<50>>, i_category = !db.nullable<!db.char<50>>, i_class = !db.nullable<!db.char<50>>, i_item_sk = i32, i_product_name = !db.nullable<!db.char<50>>}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1.331100e+08 : f64, table_identifier = "inventory", total_rows = 1.331100e+08 : f64} strategy = full columns: {inv_date_sk => @inventory::@inv_date_sk({type = i32}), inv_item_sk => @inventory::@inv_item_sk({type = i32}), inv_quantity_on_hand => @inventory::@inv_quantity_on_hand({type = !db.nullable<i32>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["d_month_seq not null", "d_month_seq >= 1219", "d_month_seq <= 1230", "d_month_seq not null", "d_month_seq not null"], rows = 356.6845703125 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000502000300010000000000000003000400C3040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000302000300010000000000000003000400CE040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_brand => @item::@i_brand({type = !db.nullable<!db.char<50>>}), i_category => @item::@i_category({type = !db.nullable<!db.char<50>>}), i_class => @item::@i_class({type = !db.nullable<!db.char<50>>}), i_item_sk => @item::@i_item_sk({type = i32}), i_product_name => @item::@i_product_name({type = !db.nullable<!db.char<50>>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.join inner %1, %0  on [@date_dim::@d_date_sk] = [@inventory::@inv_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 649951.171875 : f64}
    %4 = dbq.join inner %2, %3  on [@item::@i_item_sk] = [@inventory::@inv_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 649951.171875 : f64}
    %5 = dbq.map %4 computes : [@aggMap::@tmp_attr_u_1({type = !db.nullable<i64>})] (%arg0: !tuples.tuple){
      %38 = tuples.getcol %arg0 @inventory::@inv_quantity_on_hand : !db.nullable<i32>
      %39 = db.cast %38 : !db.nullable<i32> -> !db.nullable<i64>
      tuples.return %39 : !db.nullable<i64>
    } attributes {rows = 649951.171875 : f64}
    %6 = dbq.aggregate %5 [@item::@i_product_name,@item::@i_brand,@item::@i_class,@item::@i_category] computes : [@groupingSetAgg_0::@avg_0_sum({type = !db.nullable<i64>}),@groupingSetAgg_0::@avg_0_count({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %38 = relalg.aggrfn sum @aggMap::@tmp_attr_u_1 %arg0 : !db.nullable<i64>
      %39 = relalg.aggrfn count @aggMap::@tmp_attr_u_1 %arg0 : i64
      tuples.return %38, %39 : !db.nullable<i64>, i64
    } strategy = hash attributes {rows = 649951.171875 : f64}
    %7:2 = dbq.tmp %6 [@groupingSetAgg_0::@avg_0_count,@groupingSetAgg_0::@avg_0_sum,@item::@i_category,@item::@i_brand,@item::@i_class,@item::@i_product_name] -> !tuples.tuplestream, !tuples.tuplestream
    %8 = dbq.map %7#1 computes : [@groupingSetAgg_0::@avg_0({type = !db.nullable<!db.decimal<38, 19>>})] (%arg0: !tuples.tuple){
      %38 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_0_sum : !db.nullable<i64>
      %39 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_0_count : i64
      %40 = db.cast %38 : !db.nullable<i64> -> !db.nullable<!db.decimal<19, 0>>
      %41 = db.cast %39 : i64 -> !db.decimal<19, 0>
      %42 = db.div %40 : !db.nullable<!db.decimal<19, 0>>, %41 : !db.decimal<19, 0>
      tuples.return %42 : !db.nullable<!db.decimal<38, 19>>
    } attributes {rows = 649951.171875 : f64}
    %9 = dbq.map %8 computes : [@groupingSetMapToNull_0::@tmp_0({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_0::@tmp_1({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_0::@tmp_2({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_0::@tmp_3({type = !db.nullable<!db.char<50>>})] (%arg0: !tuples.tuple){
      %38 = tuples.getcol %arg0 @item::@i_product_name : !db.nullable<!db.char<50>>
      %39 = tuples.getcol %arg0 @item::@i_brand : !db.nullable<!db.char<50>>
      %40 = tuples.getcol %arg0 @item::@i_class : !db.nullable<!db.char<50>>
      %41 = tuples.getcol %arg0 @item::@i_category : !db.nullable<!db.char<50>>
      tuples.return %38, %39, %40, %41 : !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>
    } attributes {rows = 649951.171875 : f64}
    %10 = dbq.map %9 computes : [@aggMap::@intval0({type = i64})] (%arg0: !tuples.tuple){
      %c0_i64 = arith.constant 0 : i64
      tuples.return %c0_i64 : i64
    } attributes {rows = 649951.171875 : f64}
    %11 = dbq.aggregate %7#0 [@item::@i_product_name,@item::@i_brand,@item::@i_class] computes : [@groupingSetAgg_1::@avg_0_sum({type = !db.nullable<i64>}),@groupingSetAgg_1::@avg_0_count({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %38 = relalg.aggrfn sum @groupingSetAgg_0::@avg_0_sum %arg0 : !db.nullable<i64>
      %39 = relalg.aggrfn sum @groupingSetAgg_0::@avg_0_count %arg0 : i64
      tuples.return %38, %39 : !db.nullable<i64>, i64
    } strategy = hash attributes {rows = 649951.171875 : f64}
    %12:2 = dbq.tmp %11 [@groupingSetAgg_1::@avg_0_sum,@item::@i_brand,@groupingSetAgg_1::@avg_0_count,@item::@i_class,@item::@i_product_name] -> !tuples.tuplestream, !tuples.tuplestream
    %13 = dbq.map %12#1 computes : [@groupingSetAgg_1::@avg_0({type = !db.nullable<!db.decimal<38, 19>>})] (%arg0: !tuples.tuple){
      %38 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_0_sum : !db.nullable<i64>
      %39 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_0_count : i64
      %40 = db.cast %38 : !db.nullable<i64> -> !db.nullable<!db.decimal<19, 0>>
      %41 = db.cast %39 : i64 -> !db.decimal<19, 0>
      %42 = db.div %40 : !db.nullable<!db.decimal<19, 0>>, %41 : !db.decimal<19, 0>
      tuples.return %42 : !db.nullable<!db.decimal<38, 19>>
    } attributes {rows = 649951.171875 : f64}
    %14 = dbq.map %13 computes : [@groupingSet_1::@tmp_3({type = !db.nullable<!db.char<50>>})] (%arg0: !tuples.tuple){
      %38 = db.null : <!db.char<50>>
      tuples.return %38 : !db.nullable<!db.char<50>>
    } attributes {rows = 649951.171875 : f64}
    %15 = dbq.map %14 computes : [@groupingSetMapToNull_1::@tmp_0({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_1::@tmp_1({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_1::@tmp_2({type = !db.nullable<!db.char<50>>})] (%arg0: !tuples.tuple){
      %38 = tuples.getcol %arg0 @item::@i_product_name : !db.nullable<!db.char<50>>
      %39 = tuples.getcol %arg0 @item::@i_brand : !db.nullable<!db.char<50>>
      %40 = tuples.getcol %arg0 @item::@i_class : !db.nullable<!db.char<50>>
      tuples.return %38, %39, %40 : !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>
    } attributes {rows = 649951.171875 : f64}
    %16 = dbq.map %15 computes : [@aggMap::@intval8({type = i64})] (%arg0: !tuples.tuple){
      %c8_i64 = arith.constant 8 : i64
      tuples.return %c8_i64 : i64
    } attributes {rows = 649951.171875 : f64}
    %17 = dbq.aggregate %12#0 [@item::@i_product_name,@item::@i_brand] computes : [@groupingSetAgg_2::@avg_0_sum({type = !db.nullable<i64>}),@groupingSetAgg_2::@avg_0_count({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %38 = relalg.aggrfn sum @groupingSetAgg_1::@avg_0_sum %arg0 : !db.nullable<i64>
      %39 = relalg.aggrfn sum @groupingSetAgg_1::@avg_0_count %arg0 : i64
      tuples.return %38, %39 : !db.nullable<i64>, i64
    } strategy = hash attributes {rows = 649951.171875 : f64}
    %18:2 = dbq.tmp %17 [@item::@i_brand,@groupingSetAgg_2::@avg_0_sum,@groupingSetAgg_2::@avg_0_count,@item::@i_product_name] -> !tuples.tuplestream, !tuples.tuplestream
    %19 = dbq.map %18#1 computes : [@groupingSetAgg_2::@avg_0({type = !db.nullable<!db.decimal<38, 19>>})] (%arg0: !tuples.tuple){
      %38 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_0_sum : !db.nullable<i64>
      %39 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_0_count : i64
      %40 = db.cast %38 : !db.nullable<i64> -> !db.nullable<!db.decimal<19, 0>>
      %41 = db.cast %39 : i64 -> !db.decimal<19, 0>
      %42 = db.div %40 : !db.nullable<!db.decimal<19, 0>>, %41 : !db.decimal<19, 0>
      tuples.return %42 : !db.nullable<!db.decimal<38, 19>>
    } attributes {rows = 649951.171875 : f64}
    %20 = dbq.map %19 computes : [@groupingSet_2::@tmp_2({type = !db.nullable<!db.char<50>>}),@groupingSet_2::@tmp_3({type = !db.nullable<!db.char<50>>})] (%arg0: !tuples.tuple){
      %38 = db.null : <!db.char<50>>
      tuples.return %38, %38 : !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>
    } attributes {rows = 649951.171875 : f64}
    %21 = dbq.map %20 computes : [@groupingSetMapToNull_2::@tmp_0({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_2::@tmp_1({type = !db.nullable<!db.char<50>>})] (%arg0: !tuples.tuple){
      %38 = tuples.getcol %arg0 @item::@i_product_name : !db.nullable<!db.char<50>>
      %39 = tuples.getcol %arg0 @item::@i_brand : !db.nullable<!db.char<50>>
      tuples.return %38, %39 : !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>
    } attributes {rows = 649951.171875 : f64}
    %22 = dbq.map %21 computes : [@aggMap::@intval12({type = i64})] (%arg0: !tuples.tuple){
      %c12_i64 = arith.constant 12 : i64
      tuples.return %c12_i64 : i64
    } attributes {rows = 649951.171875 : f64}
    %23 = dbq.aggregate %18#0 [@item::@i_product_name] computes : [@groupingSetAgg_3::@avg_0_sum({type = !db.nullable<i64>}),@groupingSetAgg_3::@avg_0_count({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %38 = relalg.aggrfn sum @groupingSetAgg_2::@avg_0_sum %arg0 : !db.nullable<i64>
      %39 = relalg.aggrfn sum @groupingSetAgg_2::@avg_0_count %arg0 : i64
      tuples.return %38, %39 : !db.nullable<i64>, i64
    } strategy = hash attributes {rows = 649951.171875 : f64}
    %24:2 = dbq.tmp %23 [@groupingSetAgg_3::@avg_0_sum,@groupingSetAgg_3::@avg_0_count,@item::@i_product_name] -> !tuples.tuplestream, !tuples.tuplestream
    %25 = dbq.map %24#1 computes : [@groupingSetAgg_3::@avg_0({type = !db.nullable<!db.decimal<38, 19>>})] (%arg0: !tuples.tuple){
      %38 = tuples.getcol %arg0 @groupingSetAgg_3::@avg_0_sum : !db.nullable<i64>
      %39 = tuples.getcol %arg0 @groupingSetAgg_3::@avg_0_count : i64
      %40 = db.cast %38 : !db.nullable<i64> -> !db.nullable<!db.decimal<19, 0>>
      %41 = db.cast %39 : i64 -> !db.decimal<19, 0>
      %42 = db.div %40 : !db.nullable<!db.decimal<19, 0>>, %41 : !db.decimal<19, 0>
      tuples.return %42 : !db.nullable<!db.decimal<38, 19>>
    } attributes {rows = 649951.171875 : f64}
    %26 = dbq.map %25 computes : [@groupingSet_3::@tmp_1({type = !db.nullable<!db.char<50>>}),@groupingSet_3::@tmp_2({type = !db.nullable<!db.char<50>>}),@groupingSet_3::@tmp_3({type = !db.nullable<!db.char<50>>})] (%arg0: !tuples.tuple){
      %38 = db.null : <!db.char<50>>
      tuples.return %38, %38, %38 : !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>
    } attributes {rows = 649951.171875 : f64}
    %27 = dbq.map %26 computes : [@groupingSetMapToNull_3::@tmp_0({type = !db.nullable<!db.char<50>>})] (%arg0: !tuples.tuple){
      %38 = tuples.getcol %arg0 @item::@i_product_name : !db.nullable<!db.char<50>>
      tuples.return %38 : !db.nullable<!db.char<50>>
    } attributes {rows = 649951.171875 : f64}
    %28 = dbq.map %27 computes : [@aggMap::@intval14({type = i64})] (%arg0: !tuples.tuple){
      %c14_i64 = arith.constant 14 : i64
      tuples.return %c14_i64 : i64
    } attributes {rows = 649951.171875 : f64}
    %29 = dbq.aggregate %24#0 [] computes : [@groupingSetAgg_4::@avg_0_sum({type = !db.nullable<i64>}),@groupingSetAgg_4::@avg_0_count({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %38 = relalg.aggrfn sum @groupingSetAgg_3::@avg_0_sum %arg0 : !db.nullable<i64>
      %39 = relalg.aggrfn sum @groupingSetAgg_3::@avg_0_count %arg0 : i64
      tuples.return %38, %39 : !db.nullable<i64>, i64
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %30 = dbq.map %29 computes : [@groupingSetAgg_4::@avg_0({type = !db.nullable<!db.decimal<38, 19>>})] (%arg0: !tuples.tuple){
      %38 = tuples.getcol %arg0 @groupingSetAgg_4::@avg_0_sum : !db.nullable<i64>
      %39 = tuples.getcol %arg0 @groupingSetAgg_4::@avg_0_count : i64
      %40 = db.cast %38 : !db.nullable<i64> -> !db.nullable<!db.decimal<19, 0>>
      %41 = db.cast %39 : i64 -> !db.decimal<19, 0>
      %42 = db.div %40 : !db.nullable<!db.decimal<19, 0>>, %41 : !db.decimal<19, 0>
      tuples.return %42 : !db.nullable<!db.decimal<38, 19>>
    } attributes {rows = 1.000000e+00 : f64}
    %31 = dbq.map %30 computes : [@groupingSet_4::@tmp_0({type = !db.nullable<!db.char<50>>}),@groupingSet_4::@tmp_1({type = !db.nullable<!db.char<50>>}),@groupingSet_4::@tmp_2({type = !db.nullable<!db.char<50>>}),@groupingSet_4::@tmp_3({type = !db.nullable<!db.char<50>>})] (%arg0: !tuples.tuple){
      %38 = db.null : <!db.char<50>>
      tuples.return %38, %38, %38, %38 : !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>
    } attributes {rows = 1.000000e+00 : f64}
    %32 = dbq.map %31 computes : [@aggMap::@intval15({type = i64})] (%arg0: !tuples.tuple){
      %c15_i64 = arith.constant 15 : i64
      tuples.return %c15_i64 : i64
    } attributes {rows = 1.000000e+00 : f64}
    %33 = dbq.fence %10, %16 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %38 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion1::@tmp_0({type = !db.nullable<!db.char<50>>})=[@groupingSetMapToNull_0::@tmp_0,@groupingSetMapToNull_1::@tmp_0], @rollupUnion1::@tmp_1({type = !db.nullable<!db.char<50>>})=[@groupingSetMapToNull_0::@tmp_1,@groupingSetMapToNull_1::@tmp_1], @rollupUnion1::@tmp_2({type = !db.nullable<!db.char<50>>})=[@groupingSetMapToNull_0::@tmp_2,@groupingSetMapToNull_1::@tmp_2], @rollupUnion1::@tmp_3({type = !db.nullable<!db.char<50>>})=[@groupingSetMapToNull_0::@tmp_3,@groupingSet_1::@tmp_3], @rollupUnion1::@avg_0_sum({type = !db.nullable<i64>})=[@groupingSetAgg_0::@avg_0_sum,@groupingSetAgg_1::@avg_0_sum], @rollupUnion1::@avg_0_count({type = i64})=[@groupingSetAgg_0::@avg_0_count,@groupingSetAgg_1::@avg_0_count], @rollupUnion1::@avg_0({type = !db.nullable<!db.decimal<38, 19>>})=[@groupingSetAgg_0::@avg_0,@groupingSetAgg_1::@avg_0], @rollupUnion1::@intval0({type = i64})=[@aggMap::@intval0,@aggMap::@intval8]}
      tuples.return %38 : !tuples.tuplestream
    } attributes {rows = 1299902.34375 : f64}
    %34 = dbq.fence %33, %22 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %38 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_12::@tmp_0({type = !db.nullable<!db.char<50>>})=[@rollupUnion1::@tmp_0,@groupingSetMapToNull_2::@tmp_0], @rollupUnion_u_12::@tmp_1({type = !db.nullable<!db.char<50>>})=[@rollupUnion1::@tmp_1,@groupingSetMapToNull_2::@tmp_1], @rollupUnion_u_12::@tmp_2({type = !db.nullable<!db.char<50>>})=[@rollupUnion1::@tmp_2,@groupingSet_2::@tmp_2], @rollupUnion_u_12::@tmp_3({type = !db.nullable<!db.char<50>>})=[@rollupUnion1::@tmp_3,@groupingSet_2::@tmp_3], @rollupUnion_u_12::@avg_0_sum({type = !db.nullable<i64>})=[@rollupUnion1::@avg_0_sum,@groupingSetAgg_2::@avg_0_sum], @rollupUnion_u_12::@avg_0_count({type = i64})=[@rollupUnion1::@avg_0_count,@groupingSetAgg_2::@avg_0_count], @rollupUnion_u_12::@avg_0({type = !db.nullable<!db.decimal<38, 19>>})=[@rollupUnion1::@avg_0,@groupingSetAgg_2::@avg_0], @rollupUnion_u_12::@intval0({type = i64})=[@rollupUnion1::@intval0,@aggMap::@intval12]}
      tuples.return %38 : !tuples.tuplestream
    } attributes {rows = 1949853.515625 : f64}
    %35 = dbq.fence %34, %28 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %38 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_23::@tmp_0({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_12::@tmp_0,@groupingSetMapToNull_3::@tmp_0], @rollupUnion_u_23::@tmp_1({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_12::@tmp_1,@groupingSet_3::@tmp_1], @rollupUnion_u_23::@tmp_2({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_12::@tmp_2,@groupingSet_3::@tmp_2], @rollupUnion_u_23::@tmp_3({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_12::@tmp_3,@groupingSet_3::@tmp_3], @rollupUnion_u_23::@avg_0_sum({type = !db.nullable<i64>})=[@rollupUnion_u_12::@avg_0_sum,@groupingSetAgg_3::@avg_0_sum], @rollupUnion_u_23::@avg_0_count({type = i64})=[@rollupUnion_u_12::@avg_0_count,@groupingSetAgg_3::@avg_0_count], @rollupUnion_u_23::@avg_0({type = !db.nullable<!db.decimal<38, 19>>})=[@rollupUnion_u_12::@avg_0,@groupingSetAgg_3::@avg_0], @rollupUnion_u_23::@intval0({type = i64})=[@rollupUnion_u_12::@intval0,@aggMap::@intval14]}
      tuples.return %38 : !tuples.tuplestream
    } attributes {rows = 2599804.6875 : f64}
    %36 = dbq.fence %35, %32 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %38 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_34::@tmp_0({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_23::@tmp_0,@groupingSet_4::@tmp_0], @rollupUnion_u_34::@tmp_1({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_23::@tmp_1,@groupingSet_4::@tmp_1], @rollupUnion_u_34::@tmp_2({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_23::@tmp_2,@groupingSet_4::@tmp_2], @rollupUnion_u_34::@tmp_3({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_23::@tmp_3,@groupingSet_4::@tmp_3], @rollupUnion_u_34::@avg_0_sum({type = !db.nullable<i64>})=[@rollupUnion_u_23::@avg_0_sum,@groupingSetAgg_4::@avg_0_sum], @rollupUnion_u_34::@avg_0_count({type = i64})=[@rollupUnion_u_23::@avg_0_count,@groupingSetAgg_4::@avg_0_count], @rollupUnion_u_34::@avg_0({type = !db.nullable<!db.decimal<38, 19>>})=[@rollupUnion_u_23::@avg_0,@groupingSetAgg_4::@avg_0], @rollupUnion_u_34::@intval0({type = i64})=[@rollupUnion_u_23::@intval0,@aggMap::@intval15]}
      tuples.return %38 : !tuples.tuplestream
    } attributes {rows = 2599805.6875 : f64}
    %37 = dbq.topk 100 %36 [(@rollupUnion_u_34::@avg_0,asc),(@rollupUnion_u_34::@tmp_0,asc),(@rollupUnion_u_34::@tmp_1,asc),(@rollupUnion_u_34::@tmp_2,asc),(@rollupUnion_u_34::@tmp_3,asc)] strategy = heap
    dbq.result %37 [@rollupUnion_u_34::@tmp_0,@rollupUnion_u_34::@tmp_1,@rollupUnion_u_34::@tmp_2,@rollupUnion_u_34::@tmp_3,@rollupUnion_u_34::@avg_0] => ["i_product_name", "i_brand", "i_class", "i_category", "qoh"] : !subop.local_table<[tmp_0$0 : !db.nullable<!db.char<50>>, tmp_1$0 : !db.nullable<!db.char<50>>, tmp_2$0 : !db.nullable<!db.char<50>>, tmp_3$0 : !db.nullable<!db.char<50>>, avg_0$0 : !db.nullable<!db.decimal<38, 19>>], ["i_product_name", "i_brand", "i_class", "i_category", "qoh"]> {result_id = 0 : i32}
    return
  }
}

