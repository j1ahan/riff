module {
  dbq.table @catalog_sales {columns = {cs_item_sk = i32, cs_list_price = !db.nullable<!db.decimal<7, 2>>, cs_quantity = !db.nullable<i32>, cs_sold_date_sk = i32}}
  dbq.table @date_dim {columns = {d_date_sk = i32, d_week_seq = i32}}
  dbq.table @item {columns = {i_brand_id = i32, i_category_id = i32, i_class_id = i32, i_item_sk = i32}}
  dbq.table @store_sales {columns = {ss_item_sk = i32, ss_list_price = !db.nullable<!db.decimal<7, 2>>, ss_quantity = !db.nullable<i32>, ss_sold_date_sk = i32}}
  dbq.table @web_sales {columns = {ws_item_sk = i32, ws_list_price = !db.nullable<!db.decimal<7, 2>>, ws_quantity = !db.nullable<i32>, ws_sold_date_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["d_year not null", "d_year >= 1998", "d_year <= 2000", "d_year not null", "d_year not null"], rows = 998.716796875 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000502000300010000000000000003000400CE070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000302000300010000000000000003000400D0070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_sold_date_sk not null"], rows = 27732204.224609375 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = i32}), ss_list_price => @store_sales_u_1::@ss_list_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_quantity => @store_sales_u_1::@ss_quantity({type = !db.nullable<i32>}), ss_sold_date_sk => @store_sales_u_1::@ss_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.join inner %0, %1  on [@date_dim::@d_date_sk] = [@store_sales_u_1::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 379151.2296333313 : f64}
    %3:2 = dbq.tmp %2 [@store_sales_u_1::@ss_quantity,@store_sales::@ss_item_sk,@store_sales_u_1::@ss_sold_date_sk__notnull,@date_dim::@d_date_sk,@store_sales_u_1::@ss_list_price] -> !tuples.tuplestream, !tuples.tuplestream
    %4 = dbq.scan  {pushdown = ["d_year not null", "d_year >= 1998", "d_year <= 2000", "d_year not null", "d_year not null"], rows = 998.716796875 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_1::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000502000300010000000000000003000400CE070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000302000300010000000000000003000400D0070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.scan  {pushdown = ["cs_sold_date_sk not null", "cs_sold_date_sk not null"], rows = 14330942.342773438 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_item_sk => @catalog_sales::@cs_item_sk({type = i32}), cs_list_price => @catalog_sales_u_1::@cs_list_price({type = !db.nullable<!db.decimal<7, 2>>}), cs_quantity => @catalog_sales_u_1::@cs_quantity({type = !db.nullable<i32>}), cs_sold_date_sk => @catalog_sales_u_1::@cs_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.join inner %4, %5  on [@date_dim_u_1::@d_date_sk] = [@catalog_sales_u_1::@cs_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 195930.85234260559 : f64}
    %7:2 = dbq.tmp %6 [@catalog_sales_u_1::@cs_sold_date_sk__notnull,@date_dim_u_1::@d_date_sk,@catalog_sales_u_1::@cs_list_price,@catalog_sales_u_1::@cs_quantity,@catalog_sales::@cs_item_sk] -> !tuples.tuplestream, !tuples.tuplestream
    %8 = dbq.fence %3#1, %7#1 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %69 = relalg.union all %arg0, %arg1  mapping: {@setop_u_2::@ss_quantity({type = !db.nullable<i32>})=[@store_sales_u_1::@ss_quantity,@catalog_sales_u_1::@cs_quantity], @setop_u_2::@ss_list_price({type = !db.nullable<!db.decimal<7, 2>>})=[@store_sales_u_1::@ss_list_price,@catalog_sales_u_1::@cs_list_price]}
      tuples.return %69 : !tuples.tuplestream
    } attributes {rows = 575082.08197593689 : f64}
    %9 = dbq.scan  {pushdown = ["d_year not null", "d_year >= 1998", "d_year <= 2000", "d_year not null", "d_year not null"], rows = 998.716796875 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_2::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000502000300010000000000000003000400CE070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000302000300010000000000000003000400D0070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %10 = dbq.scan  {pushdown = ["ws_sold_date_sk not null", "ws_sold_date_sk not null"], rows = 0x415B74DF80000000 : f64, table_identifier = "web_sales", total_rows = 0x415B74DF80000000 : f64} strategy = full columns: {ws_item_sk => @web_sales::@ws_item_sk({type = i32}), ws_list_price => @web_sales_u_1::@ws_list_price({type = !db.nullable<!db.decimal<7, 2>>}), ws_quantity => @web_sales_u_1::@ws_quantity({type = !db.nullable<i32>}), ws_sold_date_sk => @web_sales_u_1::@ws_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %11 = dbq.join inner %9, %10  on [@date_dim_u_2::@d_date_sk] = [@web_sales_u_1::@ws_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 98404.22265625 : f64}
    %12:2 = dbq.tmp %11 [@web_sales_u_1::@ws_list_price,@date_dim_u_2::@d_date_sk,@web_sales::@ws_item_sk,@web_sales_u_1::@ws_sold_date_sk__notnull,@web_sales_u_1::@ws_quantity] -> !tuples.tuplestream, !tuples.tuplestream
    %13 = dbq.fence %8, %12#1 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %69 = relalg.union all %arg0, %arg1  mapping: {@setop_u_3::@ss_quantity({type = !db.nullable<i32>})=[@setop_u_2::@ss_quantity,@web_sales_u_1::@ws_quantity], @setop_u_3::@ss_list_price({type = !db.nullable<!db.decimal<7, 2>>})=[@setop_u_2::@ss_list_price,@web_sales_u_1::@ws_list_price]}
      tuples.return %69 : !tuples.tuplestream
    } attributes {rows = 673486.30463218689 : f64}
    %14 = dbq.map %13 computes : [@aggMap_u_7::@tmp_attr_u_1({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuple){
      %69 = tuples.getcol %arg0 @setop_u_3::@ss_quantity : !db.nullable<i32>
      %70 = tuples.getcol %arg0 @setop_u_3::@ss_list_price : !db.nullable<!db.decimal<7, 2>>
      %71 = db.cast %69 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %72 = db.mul %71 : !db.nullable<!db.decimal<19, 0>>, %70 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %72 : !db.nullable<!db.decimal<26, 2>>
    } attributes {rows = 673486.30463218689 : f64}
    %15 = dbq.aggregate %14 [] computes : [@aggr_rw::@rw0({type = !db.nullable<!db.decimal<26, 2>>}),@aggr_rw::@rw1({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %69 = relalg.aggrfn sum @aggMap_u_7::@tmp_attr_u_1 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %70 = relalg.aggrfn count @aggMap_u_7::@tmp_attr_u_1 %arg0 : i64
      tuples.return %69, %70 : !db.nullable<!db.decimal<26, 2>>, i64
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %16 = dbq.map %15 computes : [@tmp_attr::@avg_0({type = !db.nullable<!db.decimal<38, 14>>})] (%arg0: !tuples.tuple){
      %69 = tuples.getcol %arg0 @aggr_rw::@rw1 : i64
      %70 = tuples.getcol %arg0 @aggr_rw::@rw0 : !db.nullable<!db.decimal<26, 2>>
      %71 = db.cast %69 : i64 -> !db.decimal<19, 0>
      %72 = db.div %70 : !db.nullable<!db.decimal<26, 2>>, %71 : !db.decimal<19, 0>
      tuples.return %72 : !db.nullable<!db.decimal<38, 14>>
    } attributes {rows = 1.000000e+00 : f64}
    %17 = dbq.filter %16 (%arg0: !tuples.tuple){
      %69 = tuples.getcol %arg0 @tmp_attr::@avg_0 : !db.nullable<!db.decimal<38, 14>>
      %70 = db.isnull %69 : <!db.decimal<38, 14>>
      %71 = db.not %70 : i1
      tuples.return %71 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.000000e+00 : f64}
    %18 = dbq.map %17 computes : [@tmp_attr::@avg_0__notnullsel({type = !db.decimal<38, 14>})] (%arg0: !tuples.tuple){
      %69 = tuples.getcol %arg0 @tmp_attr::@avg_0 : !db.nullable<!db.decimal<38, 14>>
      %70 = db.nullable_get_val %69 : <!db.decimal<38, 14>>
      tuples.return %70 : !db.decimal<38, 14>
    }
    %19:2 = dbq.tmp %18 [@tmp_attr::@avg_0__notnullsel] -> !tuples.tuplestream, !tuples.tuplestream
    %20 = dbq.rename %19#1 renamed : [@avg_sales_u_2::@avg_0__notnull({type = !db.decimal<38, 14>})=[@tmp_attr::@avg_0__notnullsel]] attributes {rows = 1.000000e+00 : f64}
    %21 = dbq.scan  {pushdown = ["d_year not null", "d_year == 1999", "d_year not null", "d_moy not null", "d_moy == 12", "d_moy not null", "d_dom not null", "d_dom == 20", "d_dom not null", "d_year not null", "d_moy not null", "d_dom not null", "d_week_seq not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_week_seq => @date_dim_u_4::@d_week_seq__notnull({type = i32})} datasource: "0000FEFF00000D00000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400CF070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F790000010000000000000000000100020000020003000100000000000000030004000C000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F646F6D00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F646F6D00000100000000000000000001000200000200030001000000000000000300040014000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F646F6D00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F646F6D00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %22 = dbq.scan  {pushdown = ["d_week_seq not null", "d_week_seq not null"], rows = 7.304900e+04 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_3::@d_date_sk({type = i32}), d_week_seq => @date_dim_u_3::@d_week_seq__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %23 = dbq.join inner %21, %22  on [@date_dim_u_4::@d_week_seq__notnull] = [@date_dim_u_3::@d_week_seq__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 521109.02353515627 : f64}
    %24 = dbq.scan  {pushdown = ["i_brand_id not null", "i_class_id not null", "i_category_id not null", "i_brand_id not null", "i_class_id not null", "i_category_id not null"], rows = 101601.5625 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_brand_id => @item_u_1::@i_brand_id__notnull({type = i32}), i_category_id => @item_u_1::@i_category_id__notnull({type = i32}), i_class_id => @item_u_1::@i_class_id__notnull({type = i32}), i_item_sk => @item_u_1::@i_item_sk({type = i32})} datasource: "0000FEFF00000600000000000000FEFF00000A00000000000000695F6272616E645F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F636C6173735F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F63617465676F72795F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F6272616E645F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F636C6173735F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F63617465676F72795F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %25 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_sold_date_sk not null"], rows = 27732204.224609375 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_item_sk => @store_sales_u_2::@ss_item_sk({type = i32}), ss_list_price => @store_sales_u_2::@ss_list_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_quantity => @store_sales_u_2::@ss_quantity({type = !db.nullable<i32>}), ss_sold_date_sk => @store_sales_u_2::@ss_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %26 = dbq.join inner %24, %25  on [@item_u_1::@i_item_sk] = [@store_sales_u_2::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 27623875.301856998 : f64}
    %27 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_brand_id => @iss::@i_brand_id({type = !db.nullable<i32>}), i_category_id => @iss::@i_category_id({type = !db.nullable<i32>}), i_class_id => @iss::@i_class_id({type = !db.nullable<i32>}), i_item_sk => @iss::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %28 = dbq.rename %3#0 renamed : [@d1::@d_date_sk({type = i32})=[@date_dim::@d_date_sk],@store_sales::@ss_sold_date_sk__notnull({type = i32})=[@store_sales_u_1::@ss_sold_date_sk__notnull]]
    %29 = dbq.join inner %27, %28  on [@iss::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 379151.2296333313 : f64}
    %30 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_brand_id => @ics::@i_brand_id({type = !db.nullable<i32>}), i_category_id => @ics::@i_category_id({type = !db.nullable<i32>}), i_class_id => @ics::@i_class_id({type = !db.nullable<i32>}), i_item_sk => @ics::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %31 = dbq.rename %7#0 renamed : [@catalog_sales::@cs_sold_date_sk__notnull({type = i32})=[@catalog_sales_u_1::@cs_sold_date_sk__notnull],@d2::@d_date_sk({type = i32})=[@date_dim_u_1::@d_date_sk]]
    %32 = dbq.join inner %30, %31  on [@ics::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 195930.85234260559 : f64}
    %33 = dbq.fence %29, %32 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %69 = relalg.intersect distinct %arg0, %arg1  mapping: {@setop::@i_brand_id({type = !db.nullable<i32>})=[@iss::@i_brand_id,@ics::@i_brand_id], @setop::@i_class_id({type = !db.nullable<i32>})=[@iss::@i_class_id,@ics::@i_class_id], @setop::@i_category_id({type = !db.nullable<i32>})=[@iss::@i_category_id,@ics::@i_category_id]}
      tuples.return %69 : !tuples.tuplestream
    }
    %34 = dbq.rename %12#0 renamed : [@d3::@d_date_sk({type = i32})=[@date_dim_u_2::@d_date_sk],@web_sales::@ws_sold_date_sk__notnull({type = i32})=[@web_sales_u_1::@ws_sold_date_sk__notnull]]
    %35 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_brand_id => @iws::@i_brand_id({type = !db.nullable<i32>}), i_category_id => @iws::@i_category_id({type = !db.nullable<i32>}), i_class_id => @iws::@i_class_id({type = !db.nullable<i32>}), i_item_sk => @iws::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %36 = dbq.join inner %34, %35  on [@web_sales::@ws_item_sk] = [@iws::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 98404.22265625 : f64}
    %37 = dbq.fence %33, %36 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %69 = relalg.intersect distinct %arg0, %arg1  mapping: {@setop_u_1::@i_brand_id({type = !db.nullable<i32>})=[@setop::@i_brand_id,@iws::@i_brand_id], @setop_u_1::@i_class_id({type = !db.nullable<i32>})=[@setop::@i_class_id,@iws::@i_class_id], @setop_u_1::@i_category_id({type = !db.nullable<i32>})=[@setop::@i_category_id,@iws::@i_category_id]}
      tuples.return %69 : !tuples.tuplestream
    }
    %38 = dbq.filter %37 (%arg0: !tuples.tuple){
      %69 = tuples.getcol %arg0 @setop_u_1::@i_brand_id : !db.nullable<i32>
      %70 = db.isnull %69 : <i32>
      %71 = db.not %70 : i1
      tuples.return %71 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.000000e+00 : f64}
    %39 = dbq.map %38 computes : [@setop_u_1::@i_brand_id__notnullsel({type = i32})] (%arg0: !tuples.tuple){
      %69 = tuples.getcol %arg0 @setop_u_1::@i_brand_id : !db.nullable<i32>
      %70 = db.nullable_get_val %69 : <i32>
      tuples.return %70 : i32
    }
    %40 = dbq.filter %39 (%arg0: !tuples.tuple){
      %69 = tuples.getcol %arg0 @setop_u_1::@i_class_id : !db.nullable<i32>
      %70 = db.isnull %69 : <i32>
      %71 = db.not %70 : i1
      tuples.return %71 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.000000e+00 : f64}
    %41 = dbq.map %40 computes : [@setop_u_1::@i_class_id__notnullsel({type = i32})] (%arg0: !tuples.tuple){
      %69 = tuples.getcol %arg0 @setop_u_1::@i_class_id : !db.nullable<i32>
      %70 = db.nullable_get_val %69 : <i32>
      tuples.return %70 : i32
    }
    %42 = dbq.filter %41 (%arg0: !tuples.tuple){
      %69 = tuples.getcol %arg0 @setop_u_1::@i_category_id : !db.nullable<i32>
      %70 = db.isnull %69 : <i32>
      %71 = db.not %70 : i1
      tuples.return %71 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.000000e+00 : f64}
    %43 = dbq.filter %42 (%arg0: !tuples.tuple){
      %69 = db.constant(true) : i1
      tuples.return %69 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.000000e+00 : f64}
    %44 = dbq.map %43 computes : [@setop_u_1::@i_category_id__notnullsel({type = i32})] (%arg0: !tuples.tuple){
      %69 = tuples.getcol %arg0 @setop_u_1::@i_category_id : !db.nullable<i32>
      %70 = db.nullable_get_val %69 : <i32>
      tuples.return %70 : i32
    }
    %45 = dbq.scan  {pushdown = ["i_brand_id not null", "i_class_id not null", "i_category_id not null", "i_brand_id not null", "i_class_id not null", "i_category_id not null"], rows = 101601.5625 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_brand_id => @item::@i_brand_id__notnull({type = i32}), i_category_id => @item::@i_category_id__notnull({type = i32}), i_class_id => @item::@i_class_id__notnull({type = i32}), i_item_sk => @item::@i_item_sk({type = i32})} datasource: "0000FEFF00000600000000000000FEFF00000A00000000000000695F6272616E645F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F636C6173735F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F63617465676F72795F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F6272616E645F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F636C6173735F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F63617465676F72795F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %46 = dbq.join inner %44, %45  on [@setop_u_1::@i_class_id__notnullsel,@setop_u_1::@i_brand_id__notnullsel,@setop_u_1::@i_category_id__notnullsel] = [@item::@i_class_id__notnull,@item::@i_brand_id__notnull,@item::@i_category_id__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 101.60156250000003 : f64}
    %47 = dbq.rename %46 renamed : [@cross_items_u_2::@i_item_sk({type = i32})=[@item::@i_item_sk]] attributes {rows = 101.60156250000003 : f64}
    %48 = dbq.join semi %26, %47  on [@store_sales_u_2::@ss_item_sk] = [@cross_items_u_2::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 27623875.301856998 : f64}
    %49:2 = dbq.tmp %48 [@store_sales_u_2::@ss_quantity,@item_u_1::@i_category_id__notnull,@item_u_1::@i_brand_id__notnull,@store_sales_u_2::@ss_sold_date_sk__notnull,@store_sales_u_2::@ss_item_sk,@store_sales_u_2::@ss_list_price,@item_u_1::@i_class_id__notnull,@item_u_1::@i_item_sk] -> !tuples.tuplestream, !tuples.tuplestream
    %50 = dbq.join inner %23, %49#1  on [@date_dim_u_3::@d_date_sk] = [@store_sales_u_2::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 197060201.84817889 : f64}
    %51 = dbq.map %50 computes : [@aggMap_u_10::@tmp_attr_u_4({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuple){
      %69 = tuples.getcol %arg0 @store_sales_u_2::@ss_quantity : !db.nullable<i32>
      %70 = tuples.getcol %arg0 @store_sales_u_2::@ss_list_price : !db.nullable<!db.decimal<7, 2>>
      %71 = db.cast %69 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %72 = db.mul %71 : !db.nullable<!db.decimal<19, 0>>, %70 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %72 : !db.nullable<!db.decimal<26, 2>>
    } attributes {rows = 197060201.84817889 : f64}
    %52 = dbq.aggregate %51 [@item_u_1::@i_brand_id__notnull,@item_u_1::@i_class_id__notnull,@item_u_1::@i_category_id__notnull] computes : [@tmp_attr_u_3::@sum_1({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_2::@count_4({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %69 = relalg.aggrfn sum @aggMap_u_10::@tmp_attr_u_4 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %70 = relalg.count %arg0
      tuples.return %69, %70 : !db.nullable<!db.decimal<26, 2>>, i64
    } strategy = hash attributes {rows = 197060201.84817889 : f64}
    %53 = dbq.join inner %20, %52  (%arg0: !tuples.tuple){
      %69 = tuples.getcol %arg0 @tmp_attr_u_3::@sum_1 : !db.nullable<!db.decimal<26, 2>>
      %70 = db.cast %69 : !db.nullable<!db.decimal<26, 2>> -> !db.nullable<!db.decimal<38, 14>>
      %71 = tuples.getcol %arg0 @avg_sales_u_2::@avg_0__notnull : !db.decimal<38, 14>
      %72 = db.compare gt %70 : !db.nullable<!db.decimal<38, 14>>, %71 : !db.decimal<38, 14>
      tuples.return %72 : !db.nullable<i1>
    }  strategy = nested_loop build = left attributes {rows = 49265050.462044723 : f64}
    %54 = dbq.map %53 computes : [@map_u_47::@tmp_attr_u_5({type = !db.char<5>})] (%arg0: !tuples.tuple){
      %69 = db.constant("store") : !db.char<5>
      tuples.return %69 : !db.char<5>
    } attributes {rows = 49265050.462044723 : f64}
    %55 = dbq.rename %19#0 renamed : [@avg_sales_u_4::@avg_0__notnull({type = !db.decimal<38, 14>})=[@tmp_attr::@avg_0__notnullsel]] attributes {rows = 1.000000e+00 : f64}
    %56 = dbq.scan  {pushdown = ["d_year not null", "d_year == 1998", "d_year not null", "d_moy not null", "d_moy == 12", "d_moy not null", "d_dom not null", "d_dom == 20", "d_dom not null", "d_year not null", "d_moy not null", "d_dom not null", "d_week_seq not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_week_seq => @date_dim_u_6::@d_week_seq__notnull({type = i32})} datasource: "0000FEFF00000D00000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400CE070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F790000010000000000000000000100020000020003000100000000000000030004000C000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F646F6D00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F646F6D00000100000000000000000001000200000200030001000000000000000300040014000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F646F6D00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F646F6D00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %57 = dbq.scan  {pushdown = ["d_week_seq not null", "d_week_seq not null"], rows = 7.304900e+04 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_5::@d_date_sk({type = i32}), d_week_seq => @date_dim_u_5::@d_week_seq__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %58 = dbq.join inner %56, %57  on [@date_dim_u_6::@d_week_seq__notnull] = [@date_dim_u_5::@d_week_seq__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 521109.02353515627 : f64}
    %59 = dbq.rename %49#0 renamed : [@item_u_2::@i_brand_id__notnull({type = i32})=[@item_u_1::@i_brand_id__notnull],@item_u_2::@i_category_id__notnull({type = i32})=[@item_u_1::@i_category_id__notnull],@item_u_2::@i_class_id__notnull({type = i32})=[@item_u_1::@i_class_id__notnull],@item_u_2::@i_item_sk({type = i32})=[@item_u_1::@i_item_sk],@store_sales_u_3::@ss_item_sk({type = i32})=[@store_sales_u_2::@ss_item_sk],@store_sales_u_3::@ss_list_price({type = !db.nullable<!db.decimal<7, 2>>})=[@store_sales_u_2::@ss_list_price],@store_sales_u_3::@ss_quantity({type = !db.nullable<i32>})=[@store_sales_u_2::@ss_quantity],@store_sales_u_3::@ss_sold_date_sk__notnull({type = i32})=[@store_sales_u_2::@ss_sold_date_sk__notnull]]
    %60 = dbq.join inner %58, %59  on [@date_dim_u_5::@d_date_sk] = [@store_sales_u_3::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 197060201.84817889 : f64}
    %61 = dbq.map %60 computes : [@aggMap_u_14::@tmp_attr_u_8({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuple){
      %69 = tuples.getcol %arg0 @store_sales_u_3::@ss_quantity : !db.nullable<i32>
      %70 = tuples.getcol %arg0 @store_sales_u_3::@ss_list_price : !db.nullable<!db.decimal<7, 2>>
      %71 = db.cast %69 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %72 = db.mul %71 : !db.nullable<!db.decimal<19, 0>>, %70 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %72 : !db.nullable<!db.decimal<26, 2>>
    } attributes {rows = 197060201.84817889 : f64}
    %62 = dbq.aggregate %61 [@item_u_2::@i_brand_id__notnull,@item_u_2::@i_class_id__notnull,@item_u_2::@i_category_id__notnull] computes : [@tmp_attr_u_7::@sum_5({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_6::@count_8({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %69 = relalg.aggrfn sum @aggMap_u_14::@tmp_attr_u_8 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %70 = relalg.count %arg0
      tuples.return %69, %70 : !db.nullable<!db.decimal<26, 2>>, i64
    } strategy = hash attributes {rows = 197060201.84817889 : f64}
    %63 = dbq.join inner %55, %62  (%arg0: !tuples.tuple){
      %69 = tuples.getcol %arg0 @tmp_attr_u_7::@sum_5 : !db.nullable<!db.decimal<26, 2>>
      %70 = db.cast %69 : !db.nullable<!db.decimal<26, 2>> -> !db.nullable<!db.decimal<38, 14>>
      %71 = tuples.getcol %arg0 @avg_sales_u_4::@avg_0__notnull : !db.decimal<38, 14>
      %72 = db.compare gt %70 : !db.nullable<!db.decimal<38, 14>>, %71 : !db.decimal<38, 14>
      tuples.return %72 : !db.nullable<i1>
    }  strategy = nested_loop build = left attributes {rows = 49265050.462044723 : f64}
    %64 = dbq.map %63 computes : [@map_u_63::@tmp_attr_u_9({type = !db.char<5>})] (%arg0: !tuples.tuple){
      %69 = db.constant("store") : !db.char<5>
      tuples.return %69 : !db.char<5>
    } attributes {rows = 49265050.462044723 : f64}
    %65 = dbq.join inner %54, %64  on [@item_u_1::@i_class_id__notnull,@item_u_1::@i_brand_id__notnull,@item_u_1::@i_category_id__notnull] = [@item_u_2::@i_class_id__notnull,@item_u_2::@i_brand_id__notnull,@item_u_2::@i_category_id__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 2427045197027.8135 : f64}
    %66 = dbq.topk 100 %65 [(@map_u_47::@tmp_attr_u_5,asc),(@item_u_1::@i_brand_id__notnull,asc),(@item_u_1::@i_class_id__notnull,asc),(@item_u_1::@i_category_id__notnull,asc)] strategy = heap
    %67 = dbq.map %66 computes : [@item_u_1::@i_class_id({type = !db.nullable<i32>}),@item_u_1::@i_brand_id({type = !db.nullable<i32>}),@item_u_1::@i_category_id({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %69 = tuples.getcol %arg0 @item_u_1::@i_class_id__notnull : i32
      %70 = db.as_nullable %69 : i32 -> <i32>
      %71 = tuples.getcol %arg0 @item_u_1::@i_brand_id__notnull : i32
      %72 = db.as_nullable %71 : i32 -> <i32>
      %73 = tuples.getcol %arg0 @item_u_1::@i_category_id__notnull : i32
      %74 = db.as_nullable %73 : i32 -> <i32>
      tuples.return %70, %72, %74 : !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>
    }
    %68 = dbq.map %67 computes : [@item_u_2::@i_category_id({type = !db.nullable<i32>}),@item_u_2::@i_brand_id({type = !db.nullable<i32>}),@item_u_2::@i_class_id({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %69 = tuples.getcol %arg0 @item_u_2::@i_category_id__notnull : i32
      %70 = db.as_nullable %69 : i32 -> <i32>
      %71 = tuples.getcol %arg0 @item_u_2::@i_brand_id__notnull : i32
      %72 = db.as_nullable %71 : i32 -> <i32>
      %73 = tuples.getcol %arg0 @item_u_2::@i_class_id__notnull : i32
      %74 = db.as_nullable %73 : i32 -> <i32>
      tuples.return %70, %72, %74 : !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>
    }
    dbq.result %68 [@map_u_47::@tmp_attr_u_5,@item_u_1::@i_brand_id,@item_u_1::@i_class_id,@item_u_1::@i_category_id,@tmp_attr_u_3::@sum_1,@tmp_attr_u_2::@count_4,@map_u_63::@tmp_attr_u_9,@item_u_2::@i_brand_id,@item_u_2::@i_class_id,@item_u_2::@i_category_id,@tmp_attr_u_7::@sum_5,@tmp_attr_u_6::@count_8] => ["channel", "i_brand_id", "i_class_id", "i_category_id", "sales", "number_sales", "channel", "i_brand_id", "i_class_id", "i_category_id", "sales", "number_sales"] : !subop.local_table<[tmp_attr_u_5$0 : !db.char<5>, i_brand_id$0 : !db.nullable<i32>, i_class_id$0 : !db.nullable<i32>, i_category_id$0 : !db.nullable<i32>, sum_1$0 : !db.nullable<!db.decimal<26, 2>>, count_4$0 : i64, tmp_attr_u_9$0 : !db.char<5>, i_brand_id$1 : !db.nullable<i32>, i_class_id$1 : !db.nullable<i32>, i_category_id$1 : !db.nullable<i32>, sum_5$0 : !db.nullable<!db.decimal<26, 2>>, count_8$0 : i64], ["channel", "i_brand_id", "i_class_id", "i_category_id", "sales", "number_sales", "channel", "i_brand_id", "i_class_id", "i_category_id", "sales", "number_sales"]> {result_id = 0 : i32}
    return
  }
}

