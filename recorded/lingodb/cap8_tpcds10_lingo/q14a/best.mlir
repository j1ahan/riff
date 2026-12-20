module {
  dbq.table @catalog_sales {columns = {cs_item_sk = i32, cs_list_price = !db.nullable<!db.decimal<7, 2>>, cs_quantity = !db.nullable<i32>, cs_sold_date_sk = i32}}
  dbq.table @date_dim {columns = {d_date_sk = i32}}
  dbq.table @item {columns = {i_brand_id = i32, i_category_id = i32, i_class_id = i32, i_item_sk = i32}}
  dbq.table @store_sales {columns = {ss_item_sk = i32, ss_list_price = !db.nullable<!db.decimal<7, 2>>, ss_quantity = !db.nullable<i32>, ss_sold_date_sk = i32}}
  dbq.table @web_sales {columns = {ws_item_sk = i32, ws_list_price = !db.nullable<!db.decimal<7, 2>>, ws_quantity = !db.nullable<i32>, ws_sold_date_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["d_year not null", "d_year >= 1998", "d_year <= 2000", "d_year not null", "d_year not null"], rows = 998.716796875 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000502000300010000000000000003000400CE070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000302000300010000000000000003000400D0070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_sold_date_sk not null"], rows = 27732204.224609375 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = i32}), ss_list_price => @store_sales_u_1::@ss_list_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_quantity => @store_sales_u_1::@ss_quantity({type = !db.nullable<i32>}), ss_sold_date_sk => @store_sales_u_1::@ss_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.join inner %0, %1  on [@date_dim::@d_date_sk] = [@store_sales_u_1::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 379151.2296333313 : f64}
    %3:2 = dbq.tmp %2 [@date_dim::@d_date_sk,@store_sales_u_1::@ss_list_price,@store_sales_u_1::@ss_sold_date_sk__notnull,@store_sales_u_1::@ss_quantity,@store_sales::@ss_item_sk] -> !tuples.tuplestream, !tuples.tuplestream
    %4 = dbq.scan  {pushdown = ["d_year not null", "d_year >= 1998", "d_year <= 2000", "d_year not null", "d_year not null"], rows = 998.716796875 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_1::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000502000300010000000000000003000400CE070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000302000300010000000000000003000400D0070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.scan  {pushdown = ["cs_sold_date_sk not null", "cs_sold_date_sk not null"], rows = 14330942.342773438 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_item_sk => @catalog_sales::@cs_item_sk({type = i32}), cs_list_price => @catalog_sales_u_1::@cs_list_price({type = !db.nullable<!db.decimal<7, 2>>}), cs_quantity => @catalog_sales_u_1::@cs_quantity({type = !db.nullable<i32>}), cs_sold_date_sk => @catalog_sales_u_1::@cs_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.join inner %4, %5  on [@date_dim_u_1::@d_date_sk] = [@catalog_sales_u_1::@cs_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 195930.85234260559 : f64}
    %7:2 = dbq.tmp %6 [@catalog_sales_u_1::@cs_quantity,@catalog_sales_u_1::@cs_list_price,@catalog_sales::@cs_item_sk,@date_dim_u_1::@d_date_sk,@catalog_sales_u_1::@cs_sold_date_sk__notnull] -> !tuples.tuplestream, !tuples.tuplestream
    %8 = dbq.fence %3#1, %7#1 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %110 = relalg.union all %arg0, %arg1  mapping: {@setop_u_2::@ss_quantity({type = !db.nullable<i32>})=[@store_sales_u_1::@ss_quantity,@catalog_sales_u_1::@cs_quantity], @setop_u_2::@ss_list_price({type = !db.nullable<!db.decimal<7, 2>>})=[@store_sales_u_1::@ss_list_price,@catalog_sales_u_1::@cs_list_price]}
      tuples.return %110 : !tuples.tuplestream
    } attributes {rows = 575082.08197593689 : f64}
    %9 = dbq.scan  {pushdown = ["d_year not null", "d_year >= 1998", "d_year <= 2000", "d_year not null", "d_year not null"], rows = 998.716796875 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_2::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000502000300010000000000000003000400CE070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000302000300010000000000000003000400D0070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %10 = dbq.scan  {pushdown = ["ws_sold_date_sk not null", "ws_sold_date_sk not null"], rows = 0x415B74DF80000000 : f64, table_identifier = "web_sales", total_rows = 0x415B74DF80000000 : f64} strategy = full columns: {ws_item_sk => @web_sales::@ws_item_sk({type = i32}), ws_list_price => @web_sales_u_1::@ws_list_price({type = !db.nullable<!db.decimal<7, 2>>}), ws_quantity => @web_sales_u_1::@ws_quantity({type = !db.nullable<i32>}), ws_sold_date_sk => @web_sales_u_1::@ws_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %11 = dbq.join inner %9, %10  on [@date_dim_u_2::@d_date_sk] = [@web_sales_u_1::@ws_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 98404.22265625 : f64}
    %12:2 = dbq.tmp %11 [@web_sales_u_1::@ws_list_price,@web_sales_u_1::@ws_quantity,@web_sales::@ws_item_sk,@date_dim_u_2::@d_date_sk,@web_sales_u_1::@ws_sold_date_sk__notnull] -> !tuples.tuplestream, !tuples.tuplestream
    %13 = dbq.fence %8, %12#1 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %110 = relalg.union all %arg0, %arg1  mapping: {@setop_u_3::@ss_quantity({type = !db.nullable<i32>})=[@setop_u_2::@ss_quantity,@web_sales_u_1::@ws_quantity], @setop_u_3::@ss_list_price({type = !db.nullable<!db.decimal<7, 2>>})=[@setop_u_2::@ss_list_price,@web_sales_u_1::@ws_list_price]}
      tuples.return %110 : !tuples.tuplestream
    } attributes {rows = 673486.30463218689 : f64}
    %14 = dbq.map %13 computes : [@aggMap_u_7::@tmp_attr_u_1({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @setop_u_3::@ss_quantity : !db.nullable<i32>
      %111 = tuples.getcol %arg0 @setop_u_3::@ss_list_price : !db.nullable<!db.decimal<7, 2>>
      %112 = db.cast %110 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %113 = db.mul %112 : !db.nullable<!db.decimal<19, 0>>, %111 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %113 : !db.nullable<!db.decimal<26, 2>>
    } attributes {rows = 673486.30463218689 : f64}
    %15 = dbq.aggregate %14 [] computes : [@aggr_rw::@rw0({type = !db.nullable<!db.decimal<26, 2>>}),@aggr_rw::@rw1({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %110 = relalg.aggrfn sum @aggMap_u_7::@tmp_attr_u_1 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %111 = relalg.aggrfn count @aggMap_u_7::@tmp_attr_u_1 %arg0 : i64
      tuples.return %110, %111 : !db.nullable<!db.decimal<26, 2>>, i64
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %16 = dbq.map %15 computes : [@tmp_attr::@avg_0({type = !db.nullable<!db.decimal<38, 14>>})] (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @aggr_rw::@rw0 : !db.nullable<!db.decimal<26, 2>>
      %111 = tuples.getcol %arg0 @aggr_rw::@rw1 : i64
      %112 = db.cast %111 : i64 -> !db.decimal<19, 0>
      %113 = db.div %110 : !db.nullable<!db.decimal<26, 2>>, %112 : !db.decimal<19, 0>
      tuples.return %113 : !db.nullable<!db.decimal<38, 14>>
    } attributes {rows = 1.000000e+00 : f64}
    %17 = dbq.filter %16 (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @tmp_attr::@avg_0 : !db.nullable<!db.decimal<38, 14>>
      %111 = db.isnull %110 : <!db.decimal<38, 14>>
      %112 = db.not %111 : i1
      tuples.return %112 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.000000e+00 : f64}
    %18 = dbq.map %17 computes : [@tmp_attr::@avg_0__notnullsel({type = !db.decimal<38, 14>})] (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @tmp_attr::@avg_0 : !db.nullable<!db.decimal<38, 14>>
      %111 = db.nullable_get_val %110 : <!db.decimal<38, 14>>
      tuples.return %111 : !db.decimal<38, 14>
    }
    %19:3 = dbq.tmp %18 [@tmp_attr::@avg_0__notnullsel] -> !tuples.tuplestream, !tuples.tuplestream, !tuples.tuplestream
    %20 = dbq.rename %19#2 renamed : [@avg_sales_u_2::@avg_0__notnull({type = !db.decimal<38, 14>})=[@tmp_attr::@avg_0__notnullsel]] attributes {rows = 1.000000e+00 : f64}
    %21 = dbq.scan  {pushdown = ["d_year not null", "d_year == 2000", "d_year not null", "d_moy not null", "d_moy == 11", "d_moy not null", "d_year not null", "d_moy not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_3::@d_date_sk({type = i32})} datasource: "0000FEFF00000800000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400D0070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F790000010000000000000000000100020000020003000100000000000000030004000B000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %22 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_sold_date_sk not null"], rows = 27732204.224609375 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_item_sk => @store_sales_u_2::@ss_item_sk({type = i32}), ss_list_price => @store_sales_u_2::@ss_list_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_quantity => @store_sales_u_2::@ss_quantity({type = !db.nullable<i32>}), ss_sold_date_sk => @store_sales_u_2::@ss_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %23 = dbq.join inner %21, %22  on [@date_dim_u_3::@d_date_sk] = [@store_sales_u_2::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 27082.230688095093 : f64}
    %24 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_brand_id => @item_u_1::@i_brand_id({type = !db.nullable<i32>}), i_category_id => @item_u_1::@i_category_id({type = !db.nullable<i32>}), i_class_id => @item_u_1::@i_class_id({type = !db.nullable<i32>}), i_item_sk => @item_u_1::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %25 = dbq.join inner %23, %24  on [@store_sales_u_2::@ss_item_sk] = [@item_u_1::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 27082.230688095093 : f64}
    %26 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_brand_id => @iss::@i_brand_id({type = !db.nullable<i32>}), i_category_id => @iss::@i_category_id({type = !db.nullable<i32>}), i_class_id => @iss::@i_class_id({type = !db.nullable<i32>}), i_item_sk => @iss::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %27 = dbq.rename %3#0 renamed : [@d1::@d_date_sk({type = i32})=[@date_dim::@d_date_sk],@store_sales::@ss_sold_date_sk__notnull({type = i32})=[@store_sales_u_1::@ss_sold_date_sk__notnull]]
    %28 = dbq.join inner %26, %27  on [@iss::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 379151.2296333313 : f64}
    %29 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_brand_id => @ics::@i_brand_id({type = !db.nullable<i32>}), i_category_id => @ics::@i_category_id({type = !db.nullable<i32>}), i_class_id => @ics::@i_class_id({type = !db.nullable<i32>}), i_item_sk => @ics::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %30 = dbq.rename %7#0 renamed : [@catalog_sales::@cs_sold_date_sk__notnull({type = i32})=[@catalog_sales_u_1::@cs_sold_date_sk__notnull],@d2::@d_date_sk({type = i32})=[@date_dim_u_1::@d_date_sk]]
    %31 = dbq.join inner %29, %30  on [@ics::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 195930.85234260559 : f64}
    %32 = dbq.fence %28, %31 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %110 = relalg.intersect distinct %arg0, %arg1  mapping: {@setop::@i_brand_id({type = !db.nullable<i32>})=[@iss::@i_brand_id,@ics::@i_brand_id], @setop::@i_class_id({type = !db.nullable<i32>})=[@iss::@i_class_id,@ics::@i_class_id], @setop::@i_category_id({type = !db.nullable<i32>})=[@iss::@i_category_id,@ics::@i_category_id]}
      tuples.return %110 : !tuples.tuplestream
    }
    %33 = dbq.rename %12#0 renamed : [@d3::@d_date_sk({type = i32})=[@date_dim_u_2::@d_date_sk],@web_sales::@ws_sold_date_sk__notnull({type = i32})=[@web_sales_u_1::@ws_sold_date_sk__notnull]]
    %34 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_brand_id => @iws::@i_brand_id({type = !db.nullable<i32>}), i_category_id => @iws::@i_category_id({type = !db.nullable<i32>}), i_class_id => @iws::@i_class_id({type = !db.nullable<i32>}), i_item_sk => @iws::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %35 = dbq.join inner %33, %34  on [@web_sales::@ws_item_sk] = [@iws::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 98404.22265625 : f64}
    %36 = dbq.fence %32, %35 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %110 = relalg.intersect distinct %arg0, %arg1  mapping: {@setop_u_1::@i_brand_id({type = !db.nullable<i32>})=[@setop::@i_brand_id,@iws::@i_brand_id], @setop_u_1::@i_class_id({type = !db.nullable<i32>})=[@setop::@i_class_id,@iws::@i_class_id], @setop_u_1::@i_category_id({type = !db.nullable<i32>})=[@setop::@i_category_id,@iws::@i_category_id]}
      tuples.return %110 : !tuples.tuplestream
    }
    %37 = dbq.filter %36 (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @setop_u_1::@i_brand_id : !db.nullable<i32>
      %111 = db.isnull %110 : <i32>
      %112 = db.not %111 : i1
      tuples.return %112 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.000000e+00 : f64}
    %38 = dbq.map %37 computes : [@setop_u_1::@i_brand_id__notnullsel({type = i32})] (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @setop_u_1::@i_brand_id : !db.nullable<i32>
      %111 = db.nullable_get_val %110 : <i32>
      tuples.return %111 : i32
    }
    %39 = dbq.filter %38 (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @setop_u_1::@i_class_id : !db.nullable<i32>
      %111 = db.isnull %110 : <i32>
      %112 = db.not %111 : i1
      tuples.return %112 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.000000e+00 : f64}
    %40 = dbq.map %39 computes : [@setop_u_1::@i_class_id__notnullsel({type = i32})] (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @setop_u_1::@i_class_id : !db.nullable<i32>
      %111 = db.nullable_get_val %110 : <i32>
      tuples.return %111 : i32
    }
    %41 = dbq.filter %40 (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @setop_u_1::@i_category_id : !db.nullable<i32>
      %111 = db.isnull %110 : <i32>
      %112 = db.not %111 : i1
      tuples.return %112 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.000000e+00 : f64}
    %42 = dbq.filter %41 (%arg0: !tuples.tuple){
      %110 = db.constant(true) : i1
      tuples.return %110 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.000000e+00 : f64}
    %43 = dbq.map %42 computes : [@setop_u_1::@i_category_id__notnullsel({type = i32})] (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @setop_u_1::@i_category_id : !db.nullable<i32>
      %111 = db.nullable_get_val %110 : <i32>
      tuples.return %111 : i32
    }
    %44 = dbq.scan  {pushdown = ["i_brand_id not null", "i_class_id not null", "i_category_id not null", "i_brand_id not null", "i_class_id not null", "i_category_id not null"], rows = 101601.5625 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_brand_id => @item::@i_brand_id__notnull({type = i32}), i_category_id => @item::@i_category_id__notnull({type = i32}), i_class_id => @item::@i_class_id__notnull({type = i32}), i_item_sk => @item::@i_item_sk({type = i32})} datasource: "0000FEFF00000600000000000000FEFF00000A00000000000000695F6272616E645F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F636C6173735F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F63617465676F72795F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F6272616E645F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F636C6173735F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F63617465676F72795F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %45 = dbq.join inner %43, %44  on [@setop_u_1::@i_class_id__notnullsel,@setop_u_1::@i_brand_id__notnullsel,@setop_u_1::@i_category_id__notnullsel] = [@item::@i_class_id__notnull,@item::@i_brand_id__notnull,@item::@i_category_id__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 101.60156250000003 : f64}
    %46:3 = dbq.tmp %45 [@item::@i_item_sk] -> !tuples.tuplestream, !tuples.tuplestream, !tuples.tuplestream
    %47 = dbq.rename %46#0 renamed : [@cross_items_u_2::@i_item_sk({type = i32})=[@item::@i_item_sk]] attributes {rows = 101.60156250000003 : f64}
    %48 = dbq.join semi %25, %47  on [@store_sales_u_2::@ss_item_sk] = [@cross_items_u_2::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 27082.230688095093 : f64}
    %49 = dbq.map %48 computes : [@aggMap_u_9::@tmp_attr_u_4({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @store_sales_u_2::@ss_quantity : !db.nullable<i32>
      %111 = tuples.getcol %arg0 @store_sales_u_2::@ss_list_price : !db.nullable<!db.decimal<7, 2>>
      %112 = db.cast %110 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %113 = db.mul %112 : !db.nullable<!db.decimal<19, 0>>, %111 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %113 : !db.nullable<!db.decimal<26, 2>>
    } attributes {rows = 27082.230688095093 : f64}
    %50 = dbq.aggregate %49 [@item_u_1::@i_brand_id,@item_u_1::@i_class_id,@item_u_1::@i_category_id] computes : [@tmp_attr_u_3::@sum_1({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_2::@count_4({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %110 = relalg.aggrfn sum @aggMap_u_9::@tmp_attr_u_4 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %111 = relalg.count %arg0
      tuples.return %110, %111 : !db.nullable<!db.decimal<26, 2>>, i64
    } strategy = hash attributes {rows = 27082.230688095093 : f64}
    %51 = dbq.join inner %20, %50  (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @tmp_attr_u_3::@sum_1 : !db.nullable<!db.decimal<26, 2>>
      %111 = db.cast %110 : !db.nullable<!db.decimal<26, 2>> -> !db.nullable<!db.decimal<38, 14>>
      %112 = tuples.getcol %arg0 @avg_sales_u_2::@avg_0__notnull : !db.decimal<38, 14>
      %113 = db.compare gt %111 : !db.nullable<!db.decimal<38, 14>>, %112 : !db.decimal<38, 14>
      tuples.return %113 : !db.nullable<i1>
    }  strategy = nested_loop build = left attributes {rows = 6770.5576720237732 : f64}
    %52 = dbq.map %51 computes : [@map_u_43::@tmp_attr_u_5({type = !db.char<5>})] (%arg0: !tuples.tuple){
      %110 = db.constant("store") : !db.char<5>
      tuples.return %110 : !db.char<5>
    } attributes {rows = 6770.5576720237732 : f64}
    %53 = dbq.map %52 computes : [@setMap_u_8::@set_op0({type = !db.string})] (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @map_u_43::@tmp_attr_u_5 : !db.char<5>
      %111 = db.cast %110 : !db.char<5> -> !db.string
      tuples.return %111 : !db.string
    } attributes {rows = 6770.5576720237732 : f64}
    %54 = dbq.rename %19#1 renamed : [@avg_sales_u_4::@avg_0__notnull({type = !db.decimal<38, 14>})=[@tmp_attr::@avg_0__notnullsel]] attributes {rows = 1.000000e+00 : f64}
    %55 = dbq.scan  {pushdown = ["d_year not null", "d_year == 2000", "d_year not null", "d_moy not null", "d_moy == 11", "d_moy not null", "d_year not null", "d_moy not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_4::@d_date_sk({type = i32})} datasource: "0000FEFF00000800000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400D0070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F790000010000000000000000000100020000020003000100000000000000030004000B000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %56 = dbq.scan  {pushdown = ["cs_sold_date_sk not null", "cs_sold_date_sk not null"], rows = 14330942.342773438 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_item_sk => @catalog_sales_u_2::@cs_item_sk({type = i32}), cs_list_price => @catalog_sales_u_2::@cs_list_price({type = !db.nullable<!db.decimal<7, 2>>}), cs_quantity => @catalog_sales_u_2::@cs_quantity({type = !db.nullable<i32>}), cs_sold_date_sk => @catalog_sales_u_2::@cs_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %57 = dbq.join inner %55, %56  on [@date_dim_u_4::@d_date_sk] = [@catalog_sales_u_2::@cs_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 13995.060881614685 : f64}
    %58 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_brand_id => @item_u_2::@i_brand_id({type = !db.nullable<i32>}), i_category_id => @item_u_2::@i_category_id({type = !db.nullable<i32>}), i_class_id => @item_u_2::@i_class_id({type = !db.nullable<i32>}), i_item_sk => @item_u_2::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %59 = dbq.join inner %57, %58  on [@catalog_sales_u_2::@cs_item_sk] = [@item_u_2::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 13995.060881614685 : f64}
    %60 = dbq.rename %46#1 renamed : [@cross_items_u_4::@i_item_sk({type = i32})=[@item::@i_item_sk]] attributes {rows = 101.60156250000003 : f64}
    %61 = dbq.join semi %59, %60  on [@catalog_sales_u_2::@cs_item_sk] = [@cross_items_u_4::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 13995.060881614685 : f64}
    %62 = dbq.map %61 computes : [@aggMap_u_12::@tmp_attr_u_8({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @catalog_sales_u_2::@cs_quantity : !db.nullable<i32>
      %111 = tuples.getcol %arg0 @catalog_sales_u_2::@cs_list_price : !db.nullable<!db.decimal<7, 2>>
      %112 = db.cast %110 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %113 = db.mul %112 : !db.nullable<!db.decimal<19, 0>>, %111 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %113 : !db.nullable<!db.decimal<26, 2>>
    } attributes {rows = 13995.060881614685 : f64}
    %63 = dbq.aggregate %62 [@item_u_2::@i_brand_id,@item_u_2::@i_class_id,@item_u_2::@i_category_id] computes : [@tmp_attr_u_7::@sum_5({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_6::@count_8({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %110 = relalg.aggrfn sum @aggMap_u_12::@tmp_attr_u_8 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %111 = relalg.count %arg0
      tuples.return %110, %111 : !db.nullable<!db.decimal<26, 2>>, i64
    } strategy = hash attributes {rows = 13995.060881614685 : f64}
    %64 = dbq.join inner %54, %63  (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @tmp_attr_u_7::@sum_5 : !db.nullable<!db.decimal<26, 2>>
      %111 = db.cast %110 : !db.nullable<!db.decimal<26, 2>> -> !db.nullable<!db.decimal<38, 14>>
      %112 = tuples.getcol %arg0 @avg_sales_u_4::@avg_0__notnull : !db.decimal<38, 14>
      %113 = db.compare gt %111 : !db.nullable<!db.decimal<38, 14>>, %112 : !db.decimal<38, 14>
      tuples.return %113 : !db.nullable<i1>
    }  strategy = nested_loop build = left attributes {rows = 3498.7652204036713 : f64}
    %65 = dbq.map %64 computes : [@map_u_55::@tmp_attr_u_9({type = !db.char<7>})] (%arg0: !tuples.tuple){
      %110 = db.constant("catalog") : !db.char<7>
      tuples.return %110 : !db.char<7>
    } attributes {rows = 3498.7652204036713 : f64}
    %66 = dbq.map %65 computes : [@setMap_u_9::@set_op0({type = !db.string})] (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @map_u_55::@tmp_attr_u_9 : !db.char<7>
      %111 = db.cast %110 : !db.char<7> -> !db.string
      tuples.return %111 : !db.string
    } attributes {rows = 3498.7652204036713 : f64}
    %67 = dbq.fence %53, %66 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %110 = relalg.union all %arg0, %arg1  mapping: {@setop_u_4::@tmp_attr_u_5({type = !db.string})=[@setMap_u_8::@set_op0,@setMap_u_9::@set_op0], @setop_u_4::@i_brand_id({type = !db.nullable<i32>})=[@item_u_1::@i_brand_id,@item_u_2::@i_brand_id], @setop_u_4::@i_class_id({type = !db.nullable<i32>})=[@item_u_1::@i_class_id,@item_u_2::@i_class_id], @setop_u_4::@i_category_id({type = !db.nullable<i32>})=[@item_u_1::@i_category_id,@item_u_2::@i_category_id], @setop_u_4::@sum_1({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_3::@sum_1,@tmp_attr_u_7::@sum_5], @setop_u_4::@count_4({type = i64})=[@tmp_attr_u_2::@count_4,@tmp_attr_u_6::@count_8]}
      tuples.return %110 : !tuples.tuplestream
    } attributes {rows = 10269.322892427444 : f64}
    %68 = dbq.rename %19#0 renamed : [@avg_sales_u_6::@avg_0__notnull({type = !db.decimal<38, 14>})=[@tmp_attr::@avg_0__notnullsel]] attributes {rows = 1.000000e+00 : f64}
    %69 = dbq.scan  {pushdown = ["d_year not null", "d_year == 2000", "d_year not null", "d_moy not null", "d_moy == 11", "d_moy not null", "d_year not null", "d_moy not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_5::@d_date_sk({type = i32})} datasource: "0000FEFF00000800000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400D0070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F790000010000000000000000000100020000020003000100000000000000030004000B000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %70 = dbq.scan  {pushdown = ["ws_sold_date_sk not null", "ws_sold_date_sk not null"], rows = 0x415B74DF80000000 : f64, table_identifier = "web_sales", total_rows = 0x415B74DF80000000 : f64} strategy = full columns: {ws_item_sk => @web_sales_u_2::@ws_item_sk({type = i32}), ws_list_price => @web_sales_u_2::@ws_list_price({type = !db.nullable<!db.decimal<7, 2>>}), ws_quantity => @web_sales_u_2::@ws_quantity({type = !db.nullable<i32>}), ws_sold_date_sk => @web_sales_u_2::@ws_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %71 = dbq.join inner %69, %70  on [@date_dim_u_5::@d_date_sk] = [@web_sales_u_2::@ws_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7028.873046875 : f64}
    %72 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_brand_id => @item_u_3::@i_brand_id({type = !db.nullable<i32>}), i_category_id => @item_u_3::@i_category_id({type = !db.nullable<i32>}), i_class_id => @item_u_3::@i_class_id({type = !db.nullable<i32>}), i_item_sk => @item_u_3::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %73 = dbq.join inner %71, %72  on [@web_sales_u_2::@ws_item_sk] = [@item_u_3::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7028.873046875 : f64}
    %74 = dbq.rename %46#2 renamed : [@cross_items_u_6::@i_item_sk({type = i32})=[@item::@i_item_sk]] attributes {rows = 101.60156250000003 : f64}
    %75 = dbq.join semi %73, %74  on [@web_sales_u_2::@ws_item_sk] = [@cross_items_u_6::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 7028.873046875 : f64}
    %76 = dbq.map %75 computes : [@aggMap_u_15::@tmp_attr_u_12({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @web_sales_u_2::@ws_quantity : !db.nullable<i32>
      %111 = tuples.getcol %arg0 @web_sales_u_2::@ws_list_price : !db.nullable<!db.decimal<7, 2>>
      %112 = db.cast %110 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %113 = db.mul %112 : !db.nullable<!db.decimal<19, 0>>, %111 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %113 : !db.nullable<!db.decimal<26, 2>>
    } attributes {rows = 7028.873046875 : f64}
    %77 = dbq.aggregate %76 [@item_u_3::@i_brand_id,@item_u_3::@i_class_id,@item_u_3::@i_category_id] computes : [@tmp_attr_u_11::@sum_9({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_10::@count_12({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %110 = relalg.aggrfn sum @aggMap_u_15::@tmp_attr_u_12 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %111 = relalg.count %arg0
      tuples.return %110, %111 : !db.nullable<!db.decimal<26, 2>>, i64
    } strategy = hash attributes {rows = 7028.873046875 : f64}
    %78 = dbq.join inner %68, %77  (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @tmp_attr_u_11::@sum_9 : !db.nullable<!db.decimal<26, 2>>
      %111 = db.cast %110 : !db.nullable<!db.decimal<26, 2>> -> !db.nullable<!db.decimal<38, 14>>
      %112 = tuples.getcol %arg0 @avg_sales_u_6::@avg_0__notnull : !db.decimal<38, 14>
      %113 = db.compare gt %111 : !db.nullable<!db.decimal<38, 14>>, %112 : !db.decimal<38, 14>
      tuples.return %113 : !db.nullable<i1>
    }  strategy = nested_loop build = left attributes {rows = 1757.21826171875 : f64}
    %79 = dbq.map %78 computes : [@map_u_67::@tmp_attr_u_13({type = !db.char<3>})] (%arg0: !tuples.tuple){
      %110 = db.constant("web") : !db.char<3>
      tuples.return %110 : !db.char<3>
    } attributes {rows = 1757.21826171875 : f64}
    %80 = dbq.map %79 computes : [@setMap_u_11::@set_op0({type = !db.string})] (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @map_u_67::@tmp_attr_u_13 : !db.char<3>
      %111 = db.cast %110 : !db.char<3> -> !db.string
      tuples.return %111 : !db.string
    } attributes {rows = 1757.21826171875 : f64}
    %81 = dbq.fence %67, %80 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %110 = relalg.union all %arg0, %arg1  mapping: {@setop_u_5::@tmp_attr_u_5({type = !db.string})=[@setop_u_4::@tmp_attr_u_5,@setMap_u_11::@set_op0], @setop_u_5::@i_brand_id({type = !db.nullable<i32>})=[@setop_u_4::@i_brand_id,@item_u_3::@i_brand_id], @setop_u_5::@i_class_id({type = !db.nullable<i32>})=[@setop_u_4::@i_class_id,@item_u_3::@i_class_id], @setop_u_5::@i_category_id({type = !db.nullable<i32>})=[@setop_u_4::@i_category_id,@item_u_3::@i_category_id], @setop_u_5::@sum_1({type = !db.nullable<!db.decimal<26, 2>>})=[@setop_u_4::@sum_1,@tmp_attr_u_11::@sum_9], @setop_u_5::@count_4({type = i64})=[@setop_u_4::@count_4,@tmp_attr_u_10::@count_12]}
      tuples.return %110 : !tuples.tuplestream
    } attributes {rows = 12026.541154146194 : f64}
    %82 = dbq.aggregate %81 [@setop_u_5::@tmp_attr_u_5,@setop_u_5::@i_brand_id,@setop_u_5::@i_class_id,@setop_u_5::@i_category_id] computes : [@groupingSetAgg_0::@sum_13({type = !db.nullable<!db.decimal<26, 2>>}),@groupingSetAgg_0::@sum_14({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %110 = relalg.aggrfn sum @setop_u_5::@sum_1 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %111 = relalg.aggrfn sum @setop_u_5::@count_4 %arg0 : i64
      tuples.return %110, %111 : !db.nullable<!db.decimal<26, 2>>, i64
    } strategy = hash attributes {rows = 12026.541154146194 : f64}
    %83:2 = dbq.tmp %82 [@groupingSetAgg_0::@sum_13,@setop_u_5::@i_category_id,@setop_u_5::@i_brand_id,@groupingSetAgg_0::@sum_14,@setop_u_5::@i_class_id,@setop_u_5::@tmp_attr_u_5] -> !tuples.tuplestream, !tuples.tuplestream
    %84 = dbq.map %83#1 computes : [@groupingSetMapToNull_0::@tmp_0({type = !db.nullable<!db.string>}),@groupingSetMapToNull_0::@tmp_1({type = !db.nullable<i32>}),@groupingSetMapToNull_0::@tmp_2({type = !db.nullable<i32>}),@groupingSetMapToNull_0::@tmp_3({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @setop_u_5::@tmp_attr_u_5 : !db.string
      %111 = db.as_nullable %110 : !db.string -> <!db.string>
      %112 = tuples.getcol %arg0 @setop_u_5::@i_brand_id : !db.nullable<i32>
      %113 = tuples.getcol %arg0 @setop_u_5::@i_class_id : !db.nullable<i32>
      %114 = tuples.getcol %arg0 @setop_u_5::@i_category_id : !db.nullable<i32>
      tuples.return %111, %112, %113, %114 : !db.nullable<!db.string>, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>
    } attributes {rows = 12026.541154146194 : f64}
    %85 = dbq.map %84 computes : [@aggMap_u_17::@intval0({type = i64})] (%arg0: !tuples.tuple){
      %c0_i64 = arith.constant 0 : i64
      tuples.return %c0_i64 : i64
    } attributes {rows = 12026.541154146194 : f64}
    %86 = dbq.aggregate %83#0 [@setop_u_5::@tmp_attr_u_5,@setop_u_5::@i_brand_id,@setop_u_5::@i_class_id] computes : [@groupingSetAgg_1::@sum_13({type = !db.nullable<!db.decimal<26, 2>>}),@groupingSetAgg_1::@sum_14({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %110 = relalg.aggrfn sum @groupingSetAgg_0::@sum_13 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %111 = relalg.aggrfn sum @groupingSetAgg_0::@sum_14 %arg0 : i64
      tuples.return %110, %111 : !db.nullable<!db.decimal<26, 2>>, i64
    } strategy = hash attributes {rows = 12026.541154146194 : f64}
    %87:2 = dbq.tmp %86 [@groupingSetAgg_1::@sum_14,@groupingSetAgg_1::@sum_13,@setop_u_5::@i_brand_id,@setop_u_5::@i_class_id,@setop_u_5::@tmp_attr_u_5] -> !tuples.tuplestream, !tuples.tuplestream
    %88 = dbq.map %87#1 computes : [@groupingSet_1::@tmp_3({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %110 = db.null : <i32>
      tuples.return %110 : !db.nullable<i32>
    } attributes {rows = 12026.541154146194 : f64}
    %89 = dbq.map %88 computes : [@groupingSetMapToNull_1::@tmp_0({type = !db.nullable<!db.string>}),@groupingSetMapToNull_1::@tmp_1({type = !db.nullable<i32>}),@groupingSetMapToNull_1::@tmp_2({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @setop_u_5::@tmp_attr_u_5 : !db.string
      %111 = db.as_nullable %110 : !db.string -> <!db.string>
      %112 = tuples.getcol %arg0 @setop_u_5::@i_brand_id : !db.nullable<i32>
      %113 = tuples.getcol %arg0 @setop_u_5::@i_class_id : !db.nullable<i32>
      tuples.return %111, %112, %113 : !db.nullable<!db.string>, !db.nullable<i32>, !db.nullable<i32>
    } attributes {rows = 12026.541154146194 : f64}
    %90 = dbq.map %89 computes : [@aggMap_u_17::@intval8({type = i64})] (%arg0: !tuples.tuple){
      %c8_i64 = arith.constant 8 : i64
      tuples.return %c8_i64 : i64
    } attributes {rows = 12026.541154146194 : f64}
    %91 = dbq.fence %85, %90 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %110 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion1::@tmp_0({type = !db.nullable<!db.string>})=[@groupingSetMapToNull_0::@tmp_0,@groupingSetMapToNull_1::@tmp_0], @rollupUnion1::@tmp_1({type = !db.nullable<i32>})=[@groupingSetMapToNull_0::@tmp_1,@groupingSetMapToNull_1::@tmp_1], @rollupUnion1::@tmp_2({type = !db.nullable<i32>})=[@groupingSetMapToNull_0::@tmp_2,@groupingSetMapToNull_1::@tmp_2], @rollupUnion1::@tmp_3({type = !db.nullable<i32>})=[@groupingSetMapToNull_0::@tmp_3,@groupingSet_1::@tmp_3], @rollupUnion1::@sum_13({type = !db.nullable<!db.decimal<26, 2>>})=[@groupingSetAgg_0::@sum_13,@groupingSetAgg_1::@sum_13], @rollupUnion1::@sum_14({type = i64})=[@groupingSetAgg_0::@sum_14,@groupingSetAgg_1::@sum_14], @rollupUnion1::@intval0({type = i64})=[@aggMap_u_17::@intval0,@aggMap_u_17::@intval8]}
      tuples.return %110 : !tuples.tuplestream
    } attributes {rows = 24053.082308292389 : f64}
    %92 = dbq.aggregate %87#0 [@setop_u_5::@tmp_attr_u_5,@setop_u_5::@i_brand_id] computes : [@groupingSetAgg_2::@sum_13({type = !db.nullable<!db.decimal<26, 2>>}),@groupingSetAgg_2::@sum_14({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %110 = relalg.aggrfn sum @groupingSetAgg_1::@sum_13 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %111 = relalg.aggrfn sum @groupingSetAgg_1::@sum_14 %arg0 : i64
      tuples.return %110, %111 : !db.nullable<!db.decimal<26, 2>>, i64
    } strategy = hash attributes {rows = 12026.541154146194 : f64}
    %93:2 = dbq.tmp %92 [@groupingSetAgg_2::@sum_13,@setop_u_5::@i_brand_id,@groupingSetAgg_2::@sum_14,@setop_u_5::@tmp_attr_u_5] -> !tuples.tuplestream, !tuples.tuplestream
    %94 = dbq.map %93#1 computes : [@groupingSet_2::@tmp_2({type = !db.nullable<i32>}),@groupingSet_2::@tmp_3({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %110 = db.null : <i32>
      tuples.return %110, %110 : !db.nullable<i32>, !db.nullable<i32>
    } attributes {rows = 12026.541154146194 : f64}
    %95 = dbq.map %94 computes : [@groupingSetMapToNull_2::@tmp_0({type = !db.nullable<!db.string>}),@groupingSetMapToNull_2::@tmp_1({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @setop_u_5::@tmp_attr_u_5 : !db.string
      %111 = db.as_nullable %110 : !db.string -> <!db.string>
      %112 = tuples.getcol %arg0 @setop_u_5::@i_brand_id : !db.nullable<i32>
      tuples.return %111, %112 : !db.nullable<!db.string>, !db.nullable<i32>
    } attributes {rows = 12026.541154146194 : f64}
    %96 = dbq.map %95 computes : [@aggMap_u_17::@intval12({type = i64})] (%arg0: !tuples.tuple){
      %c12_i64 = arith.constant 12 : i64
      tuples.return %c12_i64 : i64
    } attributes {rows = 12026.541154146194 : f64}
    %97 = dbq.fence %91, %96 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %110 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_12::@tmp_0({type = !db.nullable<!db.string>})=[@rollupUnion1::@tmp_0,@groupingSetMapToNull_2::@tmp_0], @rollupUnion_u_12::@tmp_1({type = !db.nullable<i32>})=[@rollupUnion1::@tmp_1,@groupingSetMapToNull_2::@tmp_1], @rollupUnion_u_12::@tmp_2({type = !db.nullable<i32>})=[@rollupUnion1::@tmp_2,@groupingSet_2::@tmp_2], @rollupUnion_u_12::@tmp_3({type = !db.nullable<i32>})=[@rollupUnion1::@tmp_3,@groupingSet_2::@tmp_3], @rollupUnion_u_12::@sum_13({type = !db.nullable<!db.decimal<26, 2>>})=[@rollupUnion1::@sum_13,@groupingSetAgg_2::@sum_13], @rollupUnion_u_12::@sum_14({type = i64})=[@rollupUnion1::@sum_14,@groupingSetAgg_2::@sum_14], @rollupUnion_u_12::@intval0({type = i64})=[@rollupUnion1::@intval0,@aggMap_u_17::@intval12]}
      tuples.return %110 : !tuples.tuplestream
    } attributes {rows = 36079.623462438583 : f64}
    %98 = dbq.aggregate %93#0 [@setop_u_5::@tmp_attr_u_5] computes : [@groupingSetAgg_3::@sum_13({type = !db.nullable<!db.decimal<26, 2>>}),@groupingSetAgg_3::@sum_14({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %110 = relalg.aggrfn sum @groupingSetAgg_2::@sum_13 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %111 = relalg.aggrfn sum @groupingSetAgg_2::@sum_14 %arg0 : i64
      tuples.return %110, %111 : !db.nullable<!db.decimal<26, 2>>, i64
    } strategy = hash attributes {rows = 12026.541154146194 : f64}
    %99:2 = dbq.tmp %98 [@groupingSetAgg_3::@sum_13,@groupingSetAgg_3::@sum_14,@setop_u_5::@tmp_attr_u_5] -> !tuples.tuplestream, !tuples.tuplestream
    %100 = dbq.map %99#1 computes : [@groupingSet_3::@tmp_1({type = !db.nullable<i32>}),@groupingSet_3::@tmp_2({type = !db.nullable<i32>}),@groupingSet_3::@tmp_3({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %110 = db.null : <i32>
      tuples.return %110, %110, %110 : !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>
    } attributes {rows = 12026.541154146194 : f64}
    %101 = dbq.map %100 computes : [@groupingSetMapToNull_3::@tmp_0({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @setop_u_5::@tmp_attr_u_5 : !db.string
      %111 = db.as_nullable %110 : !db.string -> <!db.string>
      tuples.return %111 : !db.nullable<!db.string>
    } attributes {rows = 12026.541154146194 : f64}
    %102 = dbq.map %101 computes : [@aggMap_u_17::@intval14({type = i64})] (%arg0: !tuples.tuple){
      %c14_i64 = arith.constant 14 : i64
      tuples.return %c14_i64 : i64
    } attributes {rows = 12026.541154146194 : f64}
    %103 = dbq.fence %97, %102 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %110 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_23::@tmp_0({type = !db.nullable<!db.string>})=[@rollupUnion_u_12::@tmp_0,@groupingSetMapToNull_3::@tmp_0], @rollupUnion_u_23::@tmp_1({type = !db.nullable<i32>})=[@rollupUnion_u_12::@tmp_1,@groupingSet_3::@tmp_1], @rollupUnion_u_23::@tmp_2({type = !db.nullable<i32>})=[@rollupUnion_u_12::@tmp_2,@groupingSet_3::@tmp_2], @rollupUnion_u_23::@tmp_3({type = !db.nullable<i32>})=[@rollupUnion_u_12::@tmp_3,@groupingSet_3::@tmp_3], @rollupUnion_u_23::@sum_13({type = !db.nullable<!db.decimal<26, 2>>})=[@rollupUnion_u_12::@sum_13,@groupingSetAgg_3::@sum_13], @rollupUnion_u_23::@sum_14({type = i64})=[@rollupUnion_u_12::@sum_14,@groupingSetAgg_3::@sum_14], @rollupUnion_u_23::@intval0({type = i64})=[@rollupUnion_u_12::@intval0,@aggMap_u_17::@intval14]}
      tuples.return %110 : !tuples.tuplestream
    } attributes {rows = 48106.164616584778 : f64}
    %104 = dbq.aggregate %99#0 [] computes : [@groupingSetAgg_4::@sum_13({type = !db.nullable<!db.decimal<26, 2>>}),@groupingSetAgg_4::@sum_14({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %110 = relalg.aggrfn sum @groupingSetAgg_3::@sum_13 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %111 = relalg.aggrfn sum @groupingSetAgg_3::@sum_14 %arg0 : i64
      tuples.return %110, %111 : !db.nullable<!db.decimal<26, 2>>, i64
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %105 = dbq.map %104 computes : [@groupingSet_4::@tmp_0({type = !db.nullable<!db.string>}),@groupingSet_4::@tmp_1({type = !db.nullable<i32>}),@groupingSet_4::@tmp_2({type = !db.nullable<i32>}),@groupingSet_4::@tmp_3({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %110 = db.null : <!db.string>
      %111 = db.null : <i32>
      tuples.return %110, %111, %111, %111 : !db.nullable<!db.string>, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>
    } attributes {rows = 1.000000e+00 : f64}
    %106 = dbq.map %105 computes : [@aggMap_u_17::@intval15({type = i64})] (%arg0: !tuples.tuple){
      %c15_i64 = arith.constant 15 : i64
      tuples.return %c15_i64 : i64
    } attributes {rows = 1.000000e+00 : f64}
    %107 = dbq.fence %103, %106 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %110 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_34::@tmp_0({type = !db.nullable<!db.string>})=[@rollupUnion_u_23::@tmp_0,@groupingSet_4::@tmp_0], @rollupUnion_u_34::@tmp_1({type = !db.nullable<i32>})=[@rollupUnion_u_23::@tmp_1,@groupingSet_4::@tmp_1], @rollupUnion_u_34::@tmp_2({type = !db.nullable<i32>})=[@rollupUnion_u_23::@tmp_2,@groupingSet_4::@tmp_2], @rollupUnion_u_34::@tmp_3({type = !db.nullable<i32>})=[@rollupUnion_u_23::@tmp_3,@groupingSet_4::@tmp_3], @rollupUnion_u_34::@sum_13({type = !db.nullable<!db.decimal<26, 2>>})=[@rollupUnion_u_23::@sum_13,@groupingSetAgg_4::@sum_13], @rollupUnion_u_34::@sum_14({type = i64})=[@rollupUnion_u_23::@sum_14,@groupingSetAgg_4::@sum_14], @rollupUnion_u_34::@intval0({type = i64})=[@rollupUnion_u_23::@intval0,@aggMap_u_17::@intval15]}
      tuples.return %110 : !tuples.tuplestream
    } attributes {rows = 48107.164616584778 : f64}
    %108 = dbq.map %107 computes : [@map_u_71::@tmp_attr_u_16({type = i32})] (%arg0: !tuples.tuple){
      %110 = tuples.getcol %arg0 @rollupUnion_u_34::@sum_14 : i64
      %111 = db.cast %110 : i64 -> i32
      tuples.return %111 : i32
    } attributes {rows = 48107.164616584778 : f64}
    %109 = dbq.topk 100 %108 [(@rollupUnion_u_34::@tmp_0,asc),(@rollupUnion_u_34::@tmp_1,asc),(@rollupUnion_u_34::@tmp_2,asc),(@rollupUnion_u_34::@tmp_3,asc)] strategy = heap
    dbq.result %109 [@rollupUnion_u_34::@tmp_0,@rollupUnion_u_34::@tmp_1,@rollupUnion_u_34::@tmp_2,@rollupUnion_u_34::@tmp_3,@rollupUnion_u_34::@sum_13,@map_u_71::@tmp_attr_u_16] => ["channel", "i_brand_id", "i_class_id", "i_category_id", "sum", ""] : !subop.local_table<[tmp_0$0 : !db.nullable<!db.string>, tmp_1$0 : !db.nullable<i32>, tmp_2$0 : !db.nullable<i32>, tmp_3$0 : !db.nullable<i32>, sum_13$0 : !db.nullable<!db.decimal<26, 2>>, tmp_attr_u_16$0 : i32], ["channel", "i_brand_id", "i_class_id", "i_category_id", "sum", ""]> {result_id = 0 : i32}
    return
  }
}

