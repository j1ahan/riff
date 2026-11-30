module {
  dbq.table @catalog_sales {columns = {cs_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, cs_item_sk = i32, cs_sold_date_sk = i32}, indexes = {catalog_sales.pk = ["cs_item_sk", "cs_order_number"]}}
  dbq.table @date_dim {columns = {d_date = !db.nullable<!db.date<day>>, d_date_sk = i32, d_week_seq = i32}, indexes = {date_dim.pk = ["d_date_sk"]}}
  dbq.table @item {columns = {i_item_id = !db.char<16>, i_item_sk = i32}, indexes = {item.pk = ["i_item_sk"]}}
  dbq.table @store_sales {columns = {ss_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, ss_item_sk = i32, ss_sold_date_sk = i32}, indexes = {store_sales.pk = ["ss_item_sk", "ss_ticket_number"]}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, ws_item_sk = i32, ws_sold_date_sk = i32}, indexes = {web_sales.pk = ["ws_item_sk", "ws_order_number"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["ws_sold_date_sk not null", "ws_sold_date_sk not null"], rows = 7190537.126953125 : f64, table_identifier = "web_sales", total_rows = 0x415B74DF80000000 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ws_item_sk => @web_sales::@ws_item_sk({type = i32}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_item_id => @item_u_2::@i_item_id({type = !db.char<16>}), i_item_sk => @item_u_2::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.scan  {rows = 7.304900e+04 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date => @date_dim_u_6::@d_date({type = !db.nullable<!db.date<day>>}), d_date_sk => @date_dim_u_6::@d_date_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.join inner %1, %0  on [@item_u_2::@i_item_sk] = [@web_sales::@ws_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0x415B732080000000 : f64}
    %4 = dbq.scan  {pushdown = ["d_week_seq not null", "d_week_seq not null", "d_date not null", "d_date not null"], rows = 7.304900e+04 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date => @date_dim_u_7::@d_date__notnull({type = !db.date<day>}), d_week_seq => @date_dim_u_7::@d_week_seq__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.scan  {pushdown = ["d_date not null", "d_date == '1998-06-23'", "d_date not null", "d_date not null", "d_week_seq not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_week_seq => @date_dim_u_8::@d_week_seq__notnull({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020000020003000000000000000000030004000A00000000000000313939382D30362D32330400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.join inner %5, %4  on [@date_dim_u_8::@d_week_seq__notnull] = [@date_dim_u_7::@d_week_seq__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7304.9000000000005 : f64}
    %7 = dbq.join semi %2, %6  on [@date_dim_u_6::@d_date] = [@date_dim_u_7::@d_date__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 7.304900e+04 : f64}
    %8 = dbq.join inner %7, %3  on [@date_dim_u_6::@d_date_sk] = [@web_sales::@ws_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0x415B732080000000 : f64}
    %9 = dbq.aggregate %8 [@item_u_2::@i_item_id] computes : [@tmp_attr_u_2::@sum_2({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %34 = relalg.aggrfn sum @web_sales::@ws_ext_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %34 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 0x415B732080000000 : f64}
    %10 = dbq.scan  {pushdown = ["cs_sold_date_sk not null", "cs_sold_date_sk not null"], rows = 14288751.1484375 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), cs_item_sk => @catalog_sales::@cs_item_sk({type = i32}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %11 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_item_id => @item_u_1::@i_item_id({type = !db.char<16>}), i_item_sk => @item_u_1::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %12 = dbq.scan  {rows = 7.304900e+04 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date => @date_dim_u_3::@d_date({type = !db.nullable<!db.date<day>>}), d_date_sk => @date_dim_u_3::@d_date_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %13 = dbq.join inner %11, %10  on [@item_u_1::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0x416B54B900000000 : f64}
    %14 = dbq.scan  {pushdown = ["d_week_seq not null", "d_week_seq not null", "d_date not null", "d_date not null"], rows = 7.304900e+04 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date => @date_dim_u_4::@d_date__notnull({type = !db.date<day>}), d_week_seq => @date_dim_u_4::@d_week_seq__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %15 = dbq.scan  {pushdown = ["d_date not null", "d_date == '1998-06-23'", "d_date not null", "d_date not null", "d_week_seq not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_week_seq => @date_dim_u_5::@d_week_seq__notnull({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020000020003000000000000000000030004000A00000000000000313939382D30362D32330400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %16 = dbq.join inner %15, %14  on [@date_dim_u_5::@d_week_seq__notnull] = [@date_dim_u_4::@d_week_seq__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 521109.02353515627 : f64}
    %17 = dbq.join semi %12, %16  on [@date_dim_u_3::@d_date] = [@date_dim_u_4::@d_date__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7.304900e+04 : f64}
    %18:2 = dbq.tmp %17 [@date_dim_u_3::@d_date_sk,@date_dim_u_3::@d_date] -> !tuples.tuplestream, !tuples.tuplestream
    %19 = dbq.join inner %18#1, %13  on [@date_dim_u_3::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0x416B54B900000000 : f64}
    %20 = dbq.aggregate %19 [@item_u_1::@i_item_id] computes : [@tmp_attr_u_1::@sum_1({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %34 = relalg.aggrfn sum @catalog_sales::@cs_ext_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %34 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 0x416B54B900000000 : f64}
    %21 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_sold_date_sk not null"], rows = 27619700.353515625 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_item_sk => @store_sales::@ss_item_sk({type = i32}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %22 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_item_id => @item::@i_item_id({type = !db.char<16>}), i_item_sk => @item::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %23 = dbq.join inner %22, %21  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0x417A3B0AE0000000 : f64}
    %24 = dbq.rename %18#0 renamed : [@date_dim::@d_date({type = !db.nullable<!db.date<day>>})=[@date_dim_u_3::@d_date],@date_dim::@d_date_sk({type = i32})=[@date_dim_u_3::@d_date_sk]]
    %25 = dbq.join inner %24, %23  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0x417A3B0AE0000000 : f64}
    %26 = dbq.aggregate %25 [@item::@i_item_id] computes : [@tmp_attr::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %34 = relalg.aggrfn sum @store_sales::@ss_ext_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %34 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 0x417A3B0AE0000000 : f64}
    %27 = dbq.rename %26 renamed : [@ss_items_u_3::@i_item_id({type = !db.char<16>})=[@item::@i_item_id],@ss_items_u_4::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr::@sum_0]] attributes {rows = 0x417A3B0AE0000000 : f64}
    %28 = dbq.rename %20 renamed : [@cs_items_u_3::@i_item_id({type = !db.char<16>})=[@item_u_1::@i_item_id],@cs_items_u_4::@sum_1({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_1::@sum_1]] attributes {rows = 0x416B54B900000000 : f64}
    %29 = dbq.rename %9 renamed : [@ws_items_u_3::@i_item_id({type = !db.char<16>})=[@item_u_2::@i_item_id],@ws_items_u_4::@sum_2({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_2::@sum_2]] attributes {rows = 0x415B732080000000 : f64}
    %30 = dbq.join inner %29, %28  on [@ws_items_u_3::@i_item_id] = [@cs_items_u_3::@i_item_id] (%arg0: !tuples.tuple){
      %34 = db.constant("1.1") : !db.decimal<2, 1>
      %35 = db.constant("0.9") : !db.decimal<2, 1>
      %36 = tuples.getcol %arg0 @cs_items_u_4::@sum_1 : !db.nullable<!db.decimal<7, 2>>
      %37 = db.cast %36 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<!db.decimal<9, 3>>
      %38 = tuples.getcol %arg0 @ws_items_u_4::@sum_2 : !db.nullable<!db.decimal<7, 2>>
      %39 = db.mul %35 : !db.decimal<2, 1>, %38 : !db.nullable<!db.decimal<7, 2>>
      %40 = db.mul %34 : !db.decimal<2, 1>, %38 : !db.nullable<!db.decimal<7, 2>>
      %41 = db.between %37 : !db.nullable<!db.decimal<9, 3>> between %39 : !db.nullable<!db.decimal<9, 3>>, %40 : !db.nullable<!db.decimal<9, 3>>, lowerInclusive : true, upperInclusive : true
      %42 = tuples.getcol %arg0 @ws_items_u_4::@sum_2 : !db.nullable<!db.decimal<7, 2>>
      %43 = db.cast %42 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<!db.decimal<9, 3>>
      %44 = tuples.getcol %arg0 @cs_items_u_4::@sum_1 : !db.nullable<!db.decimal<7, 2>>
      %45 = db.mul %35 : !db.decimal<2, 1>, %44 : !db.nullable<!db.decimal<7, 2>>
      %46 = db.mul %34 : !db.decimal<2, 1>, %44 : !db.nullable<!db.decimal<7, 2>>
      %47 = db.between %43 : !db.nullable<!db.decimal<9, 3>> between %45 : !db.nullable<!db.decimal<9, 3>>, %46 : !db.nullable<!db.decimal<9, 3>>, lowerInclusive : true, upperInclusive : true
      %48 = db.and %47, %41 : !db.nullable<i1>, !db.nullable<i1>
      tuples.return %48 : !db.nullable<i1>
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 10311037534606.4 : f64}
    %31 = dbq.join inner %27, %30  on [@ss_items_u_3::@i_item_id] = [@cs_items_u_3::@i_item_id] (%arg0: !tuples.tuple){
      %34 = db.constant("1.1") : !db.decimal<2, 1>
      %35 = db.constant("0.9") : !db.decimal<2, 1>
      %36 = tuples.getcol %arg0 @cs_items_u_4::@sum_1 : !db.nullable<!db.decimal<7, 2>>
      %37 = db.cast %36 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<!db.decimal<9, 3>>
      %38 = tuples.getcol %arg0 @ss_items_u_4::@sum_0 : !db.nullable<!db.decimal<7, 2>>
      %39 = db.mul %35 : !db.decimal<2, 1>, %38 : !db.nullable<!db.decimal<7, 2>>
      %40 = db.mul %34 : !db.decimal<2, 1>, %38 : !db.nullable<!db.decimal<7, 2>>
      %41 = db.between %37 : !db.nullable<!db.decimal<9, 3>> between %39 : !db.nullable<!db.decimal<9, 3>>, %40 : !db.nullable<!db.decimal<9, 3>>, lowerInclusive : true, upperInclusive : true
      %42 = tuples.getcol %arg0 @ss_items_u_4::@sum_0 : !db.nullable<!db.decimal<7, 2>>
      %43 = db.cast %42 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<!db.decimal<9, 3>>
      %44 = tuples.getcol %arg0 @ws_items_u_4::@sum_2 : !db.nullable<!db.decimal<7, 2>>
      %45 = db.mul %35 : !db.decimal<2, 1>, %44 : !db.nullable<!db.decimal<7, 2>>
      %46 = db.mul %34 : !db.decimal<2, 1>, %44 : !db.nullable<!db.decimal<7, 2>>
      %47 = db.between %43 : !db.nullable<!db.decimal<9, 3>> between %45 : !db.nullable<!db.decimal<9, 3>>, %46 : !db.nullable<!db.decimal<9, 3>>, lowerInclusive : true, upperInclusive : true
      %48 = tuples.getcol %arg0 @ss_items_u_4::@sum_0 : !db.nullable<!db.decimal<7, 2>>
      %49 = db.cast %48 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<!db.decimal<9, 3>>
      %50 = tuples.getcol %arg0 @cs_items_u_4::@sum_1 : !db.nullable<!db.decimal<7, 2>>
      %51 = db.mul %35 : !db.decimal<2, 1>, %50 : !db.nullable<!db.decimal<7, 2>>
      %52 = db.mul %34 : !db.decimal<2, 1>, %50 : !db.nullable<!db.decimal<7, 2>>
      %53 = db.between %49 : !db.nullable<!db.decimal<9, 3>> between %51 : !db.nullable<!db.decimal<9, 3>>, %52 : !db.nullable<!db.decimal<9, 3>>, lowerInclusive : true, upperInclusive : true
      %54 = tuples.getcol %arg0 @ws_items_u_4::@sum_2 : !db.nullable<!db.decimal<7, 2>>
      %55 = db.cast %54 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<!db.decimal<9, 3>>
      %56 = tuples.getcol %arg0 @ss_items_u_4::@sum_0 : !db.nullable<!db.decimal<7, 2>>
      %57 = db.mul %35 : !db.decimal<2, 1>, %56 : !db.nullable<!db.decimal<7, 2>>
      %58 = db.mul %34 : !db.decimal<2, 1>, %56 : !db.nullable<!db.decimal<7, 2>>
      %59 = db.between %55 : !db.nullable<!db.decimal<9, 3>> between %57 : !db.nullable<!db.decimal<9, 3>>, %58 : !db.nullable<!db.decimal<9, 3>>, lowerInclusive : true, upperInclusive : true
      %60 = db.and %59, %53, %47, %41 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %60 : !db.nullable<i1>
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2.8360316953636762E+19 : f64}
    %32 = dbq.map %31 computes : [@map_u_39::@tmp_attr_u_3({type = !db.nullable<!db.decimal<38, 6>>}),@map_u_39::@tmp_attr_u_4({type = !db.nullable<!db.decimal<38, 6>>}),@map_u_39::@tmp_attr_u_5({type = !db.nullable<!db.decimal<38, 6>>}),@map_u_39::@tmp_attr_u_6({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %34 = db.constant(100 : i32) : !db.decimal<19, 0>
      %35 = db.constant(3 : i32) : !db.decimal<19, 0>
      %36 = tuples.getcol %arg0 @ss_items_u_4::@sum_0 : !db.nullable<!db.decimal<7, 2>>
      %37 = tuples.getcol %arg0 @cs_items_u_4::@sum_1 : !db.nullable<!db.decimal<7, 2>>
      %38 = db.add %36 : !db.nullable<!db.decimal<7, 2>>, %37 : !db.nullable<!db.decimal<7, 2>>
      %39 = tuples.getcol %arg0 @ws_items_u_4::@sum_2 : !db.nullable<!db.decimal<7, 2>>
      %40 = db.add %38 : !db.nullable<!db.decimal<7, 2>>, %39 : !db.nullable<!db.decimal<7, 2>>
      %41 = db.div %40 : !db.nullable<!db.decimal<7, 2>>, %35 : !db.decimal<19, 0>
      %42 = db.div %36 : !db.nullable<!db.decimal<7, 2>>, %41 : !db.nullable<!db.decimal<26, 21>>
      %43 = db.mul %42 : !db.nullable<!db.decimal<38, 12>>, %34 : !db.decimal<19, 0>
      %44 = db.div %37 : !db.nullable<!db.decimal<7, 2>>, %41 : !db.nullable<!db.decimal<26, 21>>
      %45 = db.mul %44 : !db.nullable<!db.decimal<38, 12>>, %34 : !db.decimal<19, 0>
      %46 = db.div %39 : !db.nullable<!db.decimal<7, 2>>, %41 : !db.nullable<!db.decimal<26, 21>>
      %47 = db.mul %46 : !db.nullable<!db.decimal<38, 12>>, %34 : !db.decimal<19, 0>
      tuples.return %43, %45, %47, %41 : !db.nullable<!db.decimal<38, 6>>, !db.nullable<!db.decimal<38, 6>>, !db.nullable<!db.decimal<38, 6>>, !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 2.8360316953636762E+19 : f64}
    %33 = dbq.topk 100 %32 [(@ws_items_u_3::@i_item_id,asc),(@ss_items_u_4::@sum_0,asc)] strategy = heap
    dbq.result %33 [@ss_items_u_3::@i_item_id,@ss_items_u_4::@sum_0,@map_u_39::@tmp_attr_u_3,@cs_items_u_4::@sum_1,@map_u_39::@tmp_attr_u_4,@ws_items_u_4::@sum_2,@map_u_39::@tmp_attr_u_5,@map_u_39::@tmp_attr_u_6] => ["item_id", "ss_item_rev", "ss_dev", "cs_item_rev", "cs_dev", "ws_item_rev", "ws_dev", "average"] : !subop.local_table<[i_item_id$0 : !db.char<16>, sum_0$0 : !db.nullable<!db.decimal<7, 2>>, tmp_attr_u_3$0 : !db.nullable<!db.decimal<38, 6>>, sum_1$0 : !db.nullable<!db.decimal<7, 2>>, tmp_attr_u_4$0 : !db.nullable<!db.decimal<38, 6>>, sum_2$0 : !db.nullable<!db.decimal<7, 2>>, tmp_attr_u_5$0 : !db.nullable<!db.decimal<38, 6>>, tmp_attr_u_6$0 : !db.nullable<!db.decimal<26, 21>>], ["item_id", "ss_item_rev", "ss_dev", "cs_item_rev", "cs_dev", "ws_item_rev", "ws_dev", "average"]> {result_id = 0 : i32}
    return
  }
}

