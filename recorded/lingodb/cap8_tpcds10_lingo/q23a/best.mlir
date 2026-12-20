module {
  dbq.table @catalog_sales {columns = {cs_bill_customer_sk = !db.nullable<i32>, cs_item_sk = i32, cs_list_price = !db.nullable<!db.decimal<7, 2>>, cs_quantity = !db.nullable<i32>, cs_sold_date_sk = i32}}
  dbq.table @customer {columns = {c_customer_sk = i32}}
  dbq.table @date_dim {columns = {d_date = !db.nullable<!db.date<day>>, d_date_sk = i32}}
  dbq.table @item {columns = {i_item_desc = !db.nullable<!db.string>, i_item_sk = i32}}
  dbq.table @store_sales {columns = {ss_customer_sk = i32, ss_item_sk = i32, ss_quantity = !db.nullable<i32>, ss_sales_price = !db.nullable<!db.decimal<7, 2>>, ss_sold_date_sk = i32}}
  dbq.table @web_sales {columns = {ws_bill_customer_sk = !db.nullable<i32>, ws_item_sk = i32, ws_list_price = !db.nullable<!db.decimal<7, 2>>, ws_quantity = !db.nullable<i32>, ws_sold_date_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["ss_customer_sk not null", "ss_customer_sk not null"], rows = 27563448.41796875 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_customer_sk => @store_sales_u_2::@ss_customer_sk__notnull({type = i32}), ss_quantity => @store_sales_u_2::@ss_quantity({type = !db.nullable<i32>}), ss_sales_price => @store_sales_u_2::@ss_sales_price({type = !db.nullable<!db.decimal<7, 2>>})} datasource: "0000FEFF00000200000000000000FEFF00000E0000000000000073735F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000073735F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {rows = 5.000000e+05 : f64, table_identifier = "customer", total_rows = 5.000000e+05 : f64} strategy = full columns: {c_customer_sk => @customer_u_1::@c_customer_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.groupjoin %1, %0 behavior = inner [@customer_u_1::@c_customer_sk] = [@store_sales_u_2::@ss_customer_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    } mapped : [@aggMap_u_3::@tmp_attr_u_6({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuple){
      %43 = tuples.getcol %arg0 @store_sales_u_2::@ss_quantity : !db.nullable<i32>
      %44 = tuples.getcol %arg0 @store_sales_u_2::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
      %45 = db.cast %43 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %46 = db.mul %45 : !db.nullable<!db.decimal<19, 0>>, %44 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %46 : !db.nullable<!db.decimal<26, 2>>
    } computes : [@tmp_attr_u_5::@sum_6({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %43 = relalg.aggrfn sum @aggMap_u_3::@tmp_attr_u_6 %arg0 : !db.nullable<!db.decimal<26, 2>>
      tuples.return %43 : !db.nullable<!db.decimal<26, 2>>
    }
    %3 = dbq.scan  {pushdown = ["ss_customer_sk not null", "ss_sold_date_sk not null", "ss_customer_sk not null", "ss_sold_date_sk not null"], rows = 27113432.93359375 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_customer_sk => @store_sales_u_1::@ss_customer_sk__notnull({type = i32}), ss_quantity => @store_sales_u_1::@ss_quantity({type = !db.nullable<i32>}), ss_sales_price => @store_sales_u_1::@ss_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_sold_date_sk => @store_sales_u_1::@ss_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000E0000000000000073735F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000073735F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {rows = 5.000000e+05 : f64, table_identifier = "customer", total_rows = 5.000000e+05 : f64} strategy = full columns: {c_customer_sk => @customer::@c_customer_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.scan  {pushdown = ["d_year not null", "d_year >= 1999", "d_year <= 2002", "d_year not null", "d_year not null"], rows = 1284.064453125 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_1::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000502000300010000000000000003000400CF070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000302000300010000000000000003000400D2070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.join inner %5, %3  on [@date_dim_u_1::@d_date_sk] = [@store_sales_u_1::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 476603.31328582764 : f64}
    %7 = dbq.join inner %6, %4  on [@store_sales_u_1::@ss_customer_sk__notnull] = [@customer::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 476603.31328582764 : f64}
    %8 = dbq.map %7 computes : [@aggMap_u_1::@tmp_attr_u_3({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuple){
      %43 = tuples.getcol %arg0 @store_sales_u_1::@ss_quantity : !db.nullable<i32>
      %44 = tuples.getcol %arg0 @store_sales_u_1::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
      %45 = db.cast %43 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %46 = db.mul %45 : !db.nullable<!db.decimal<19, 0>>, %44 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %46 : !db.nullable<!db.decimal<26, 2>>
    } attributes {rows = 476603.31328582764 : f64}
    %9 = dbq.aggregate %8 [@customer::@c_customer_sk] computes : [@tmp_attr_u_2::@sum_4({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %43 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_3 %arg0 : !db.nullable<!db.decimal<26, 2>>
      tuples.return %43 : !db.nullable<!db.decimal<26, 2>>
    } strategy = hash attributes {rows = 476603.31328582764 : f64}
    %10 = dbq.aggregate %9 [] computes : [@tmp_attr_u_4::@max_5({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %43 = relalg.aggrfn max @tmp_attr_u_2::@sum_4 %arg0 : !db.nullable<!db.decimal<26, 2>>
      tuples.return %43 : !db.nullable<!db.decimal<26, 2>>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %11 = dbq.rename %10 renamed : [@max_store_sales_u_2::@max_5({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_4::@max_5]] attributes {rows = 1.000000e+00 : f64}
    %12 = dbq.join single %2, %11  (%arg0: !tuples.tuple){
      tuples.return
    }  mapping: {@singlejoin::@sjattr({type = !db.nullable<!db.decimal<26, 2>>})=[@max_store_sales_u_2::@max_5]} strategy = nested_loop build = right attributes {constant}
    %13 = dbq.filter %12 (%arg0: !tuples.tuple){
      %43 = db.constant("100.0") : !db.decimal<4, 1>
      %44 = db.constant(95 : i32) : !db.decimal<19, 0>
      %45 = tuples.getcol %arg0 @tmp_attr_u_5::@sum_6 : !db.nullable<!db.decimal<26, 2>>
      %46 = db.div %44 : !db.decimal<19, 0>, %43 : !db.decimal<4, 1>
      %47 = tuples.getcol %arg0 @singlejoin::@sjattr : !db.nullable<!db.decimal<26, 2>>
      %48 = db.mul %46 : !db.decimal<26, 6>, %47 : !db.nullable<!db.decimal<26, 2>>
      %49 = db.cast %45 : !db.nullable<!db.decimal<26, 2>> -> !db.nullable<!db.decimal<38, 6>>
      %50 = db.compare gt %49 : !db.nullable<!db.decimal<38, 6>>, %48 : !db.nullable<!db.decimal<38, 6>>
      tuples.return %50 : !db.nullable<i1>
    } attributes {evaluationCost = 2.001000e+03 : f64, rows = 1.000000e+00 : f64}
    %14:2 = dbq.tmp %13 [@customer_u_1::@c_customer_sk,@tmp_attr_u_5::@sum_6] -> !tuples.tuplestream, !tuples.tuplestream
    %15 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_sold_date_sk not null"], rows = 27732204.224609375 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = i32}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %16 = dbq.scan  {pushdown = ["d_year not null", "d_year >= 1999", "d_year <= 2002", "d_year not null", "d_year not null"], rows = 1284.064453125 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = !db.nullable<!db.date<day>>}), d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000502000300010000000000000003000400CF070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000302000300010000000000000003000400D2070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %17 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_item_desc => @item::@i_item_desc({type = !db.nullable<!db.string>}), i_item_sk => @item::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %18 = dbq.join inner %16, %15  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 487480.15238571173 : f64}
    %19 = dbq.join inner %17, %18  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 487480.15238571179 : f64}
    %20 = dbq.map %19 computes : [@tmp_attr::@substr_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %43 = db.constant(30 : i32) : i32
      %44 = db.constant(1 : i32) : i32
      %45 = tuples.getcol %arg0 @item::@i_item_desc : !db.nullable<!db.string>
      %46 = db.runtime_call "Substring"(%45, %44, %43) : (!db.nullable<!db.string>, i32, i32) -> !db.nullable<!db.string>
      tuples.return %46 : !db.nullable<!db.string>
    } attributes {rows = 487480.15238571179 : f64}
    %21 = dbq.aggregate %20 [@tmp_attr::@substr_1,@item::@i_item_sk,@date_dim::@d_date] computes : [@tmp_attr_u_1::@count_1({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %43 = relalg.count %arg0
      tuples.return %43 : i64
    } strategy = hash attributes {rows = 487480.15238571179 : f64}
    %22 = dbq.filter %21 (%arg0: !tuples.tuple){
      %43 = db.constant(4 : i32) : i64
      %44 = tuples.getcol %arg0 @tmp_attr_u_1::@count_1 : i64
      %45 = db.compare gt %44 : i64, %43 : i64
      tuples.return %45 : i1
    } attributes {evaluationCost = 2.000000e+00 : f64, rows = 121870.03809642795 : f64}
    %23:2 = dbq.tmp %22 [@tmp_attr::@substr_1,@item::@i_item_sk,@tmp_attr_u_1::@count_1,@date_dim::@d_date] -> !tuples.tuplestream, !tuples.tuplestream
    %24 = dbq.scan  {pushdown = ["cs_sold_date_sk not null", "cs_sold_date_sk not null"], rows = 14330942.342773438 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = !db.nullable<i32>}), cs_item_sk => @catalog_sales::@cs_item_sk({type = i32}), cs_list_price => @catalog_sales::@cs_list_price({type = !db.nullable<!db.decimal<7, 2>>}), cs_quantity => @catalog_sales::@cs_quantity({type = !db.nullable<i32>}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %25 = dbq.scan  {pushdown = ["d_year not null", "d_year == 1999", "d_year not null", "d_moy not null", "d_moy == 7", "d_moy not null", "d_year not null", "d_moy not null"], rows = 142.673828125 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_2::@d_date_sk({type = i32})} datasource: "0000FEFF00000800000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400CF070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200000200030001000000000000000300040007000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %26 = dbq.rename %23#1 renamed : [@frequent_ss_items_u_5::@substr_1({type = !db.nullable<!db.string>})=[@tmp_attr::@substr_1],@frequent_ss_items_u_6::@i_item_sk({type = i32})=[@item::@i_item_sk],@frequent_ss_items_u_7::@d_date({type = !db.nullable<!db.date<day>>})=[@date_dim::@d_date],@frequent_ss_items_u_8::@count_1({type = i64})=[@tmp_attr_u_1::@count_1]] attributes {rows = 121870.03809642795 : f64}
    %27 = dbq.rename %14#1 renamed : [@best_ss_customer_u_3::@c_customer_sk({type = i32})=[@customer_u_1::@c_customer_sk],@best_ss_customer_u_4::@sum_6({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_5::@sum_6]] attributes {rows = 1.000000e+00 : f64}
    %28 = dbq.join inner %25, %24  on [@date_dim_u_2::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 27990.12176322937 : f64}
    %29 = dbq.join semi %28, %27  on [@catalog_sales::@cs_bill_customer_sk] = [@best_ss_customer_u_3::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 2799.0121763229372 : f64}
    %30 = dbq.join semi %29, %26  on [@catalog_sales::@cs_item_sk] = [@frequent_ss_items_u_6::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2799.0121763229372 : f64}
    %31 = dbq.map %30 computes : [@map_u_31::@tmp_attr_u_7({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuple){
      %43 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
      %44 = tuples.getcol %arg0 @catalog_sales::@cs_list_price : !db.nullable<!db.decimal<7, 2>>
      %45 = db.cast %43 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %46 = db.mul %45 : !db.nullable<!db.decimal<19, 0>>, %44 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %46 : !db.nullable<!db.decimal<26, 2>>
    } attributes {rows = 2799.0121763229372 : f64}
    %32 = dbq.scan  {pushdown = ["ws_sold_date_sk not null", "ws_sold_date_sk not null"], rows = 0x415B74DF80000000 : f64, table_identifier = "web_sales", total_rows = 0x415B74DF80000000 : f64} strategy = full columns: {ws_bill_customer_sk => @web_sales::@ws_bill_customer_sk({type = !db.nullable<i32>}), ws_item_sk => @web_sales::@ws_item_sk({type = i32}), ws_list_price => @web_sales::@ws_list_price({type = !db.nullable<!db.decimal<7, 2>>}), ws_quantity => @web_sales::@ws_quantity({type = !db.nullable<i32>}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %33 = dbq.scan  {pushdown = ["d_year not null", "d_year == 1999", "d_year not null", "d_moy not null", "d_moy == 7", "d_moy not null", "d_year not null", "d_moy not null"], rows = 142.673828125 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_3::@d_date_sk({type = i32})} datasource: "0000FEFF00000800000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400CF070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200000200030001000000000000000300040007000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %34 = dbq.rename %23#0 renamed : [@frequent_ss_items_u_10::@substr_1({type = !db.nullable<!db.string>})=[@tmp_attr::@substr_1],@frequent_ss_items_u_11::@i_item_sk({type = i32})=[@item::@i_item_sk],@frequent_ss_items_u_12::@d_date({type = !db.nullable<!db.date<day>>})=[@date_dim::@d_date],@frequent_ss_items_u_13::@count_1({type = i64})=[@tmp_attr_u_1::@count_1]] attributes {rows = 121870.03809642795 : f64}
    %35 = dbq.rename %14#0 renamed : [@best_ss_customer_u_6::@c_customer_sk({type = i32})=[@customer_u_1::@c_customer_sk],@best_ss_customer_u_7::@sum_6({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_5::@sum_6]] attributes {rows = 1.000000e+00 : f64}
    %36 = dbq.join inner %33, %32  on [@date_dim_u_3::@d_date_sk] = [@web_sales::@ws_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 14057.74609375 : f64}
    %37 = dbq.join semi %36, %35  on [@web_sales::@ws_bill_customer_sk] = [@best_ss_customer_u_6::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 1405.7746093750002 : f64}
    %38 = dbq.join semi %37, %34  on [@web_sales::@ws_item_sk] = [@frequent_ss_items_u_11::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1405.7746093750002 : f64}
    %39 = dbq.map %38 computes : [@map_u_43::@tmp_attr_u_8({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuple){
      %43 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
      %44 = tuples.getcol %arg0 @web_sales::@ws_list_price : !db.nullable<!db.decimal<7, 2>>
      %45 = db.cast %43 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %46 = db.mul %45 : !db.nullable<!db.decimal<19, 0>>, %44 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %46 : !db.nullable<!db.decimal<26, 2>>
    } attributes {rows = 1405.7746093750002 : f64}
    %40 = dbq.fence %31, %39 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %43 = relalg.union all %arg0, %arg1  mapping: {@setop::@tmp_attr_u_7({type = !db.nullable<!db.decimal<26, 2>>})=[@map_u_31::@tmp_attr_u_7,@map_u_43::@tmp_attr_u_8]}
      tuples.return %43 : !tuples.tuplestream
    } attributes {rows = 4204.7867856979374 : f64}
    %41 = dbq.aggregate %40 [] computes : [@tmp_attr_u_9::@sum_10({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %43 = relalg.aggrfn sum @setop::@tmp_attr_u_7 %arg0 : !db.nullable<!db.decimal<26, 2>>
      tuples.return %43 : !db.nullable<!db.decimal<26, 2>>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %42 = dbq.limit 100 %41 {rows = 1.000000e+00 : f64}
    dbq.result %42 [@tmp_attr_u_9::@sum_10] => ["sum"] : !subop.local_table<[sum_10$0 : !db.nullable<!db.decimal<26, 2>>], ["sum"]> {result_id = 0 : i32}
    return
  }
}

