module {
  dbq.table @catalog_page {columns = {cp_catalog_page_id = !db.char<16>, cp_catalog_page_sk = i32}}
  dbq.table @catalog_returns {columns = {cr_catalog_page_sk = i32, cr_net_loss = !db.nullable<!db.decimal<7, 2>>, cr_return_amount = !db.nullable<!db.decimal<7, 2>>, cr_returned_date_sk = i32}}
  dbq.table @catalog_sales {columns = {cs_catalog_page_sk = i32, cs_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, cs_net_profit = !db.nullable<!db.decimal<7, 2>>, cs_sold_date_sk = i32}}
  dbq.table @date_dim {columns = {d_date_sk = i32}}
  dbq.table @store {columns = {s_store_id = !db.char<16>, s_store_sk = i32}}
  dbq.table @store_returns {columns = {sr_net_loss = !db.nullable<!db.decimal<7, 2>>, sr_return_amt = !db.nullable<!db.decimal<7, 2>>, sr_returned_date_sk = i32, sr_store_sk = i32}}
  dbq.table @store_sales {columns = {ss_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, ss_net_profit = !db.nullable<!db.decimal<7, 2>>, ss_sold_date_sk = i32, ss_store_sk = i32}}
  dbq.table @web_returns {columns = {wr_item_sk = i32, wr_net_loss = !db.nullable<!db.decimal<7, 2>>, wr_order_number = i32, wr_return_amt = !db.nullable<!db.decimal<7, 2>>, wr_returned_date_sk = i32}}
  dbq.table @web_sales {columns = {ws_bill_addr_sk = !db.nullable<i32>, ws_bill_cdemo_sk = !db.nullable<i32>, ws_bill_customer_sk = !db.nullable<i32>, ws_bill_hdemo_sk = !db.nullable<i32>, ws_coupon_amt = !db.nullable<!db.decimal<7, 2>>, ws_ext_discount_amt = !db.nullable<!db.decimal<7, 2>>, ws_ext_list_price = !db.nullable<!db.decimal<7, 2>>, ws_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, ws_ext_ship_cost = !db.nullable<!db.decimal<7, 2>>, ws_ext_tax = !db.nullable<!db.decimal<7, 2>>, ws_ext_wholesale_cost = !db.nullable<!db.decimal<7, 2>>, ws_item_sk = i32, ws_list_price = !db.nullable<!db.decimal<7, 2>>, ws_net_paid = !db.nullable<!db.decimal<7, 2>>, ws_net_paid_inc_ship = !db.nullable<!db.decimal<7, 2>>, ws_net_paid_inc_ship_tax = !db.nullable<!db.decimal<7, 2>>, ws_net_paid_inc_tax = !db.nullable<!db.decimal<7, 2>>, ws_net_profit = !db.nullable<!db.decimal<7, 2>>, ws_order_number = i32, ws_promo_sk = !db.nullable<i32>, ws_quantity = !db.nullable<i32>, ws_sales_price = !db.nullable<!db.decimal<7, 2>>, ws_ship_addr_sk = !db.nullable<i32>, ws_ship_cdemo_sk = !db.nullable<i32>, ws_ship_customer_sk = !db.nullable<i32>, ws_ship_date_sk = !db.nullable<i32>, ws_ship_hdemo_sk = !db.nullable<i32>, ws_ship_mode_sk = !db.nullable<i32>, ws_sold_date_sk = i32, ws_sold_time_sk = !db.nullable<i32>, ws_warehouse_sk = !db.nullable<i32>, ws_web_page_sk = !db.nullable<i32>, ws_web_site_sk = i32, ws_wholesale_cost = !db.nullable<!db.decimal<7, 2>>}}
  dbq.table @web_site {columns = {web_site_id = !db.char<16>, web_site_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1.020000e+02 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_store_id => @store::@s_store_id({type = !db.char<16>}), s_store_sk => @store::@s_store_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["d_date not null", "d_date >= '2000-08-19'", "d_date <= '2000-09-02'", "d_date not null", "d_date not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000323030302D30382D31390400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020003020003000000000000000000030004000A00000000000000323030302D30392D30320400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_store_sk not null", "ss_sold_date_sk not null", "ss_store_sk not null"], rows = 27254062.772460938 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_net_profit => @store_sales::@ss_net_profit({type = !db.nullable<!db.decimal<7, 2>>}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32}), ss_store_sk => @store_sales::@ss_store_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.map %2 computes : [@map_u_3::@tmp_attr({type = !db.decimal<7, 2>}),@map_u_3::@tmp_attr_u_1({type = !db.decimal<7, 2>})] (%arg0: !tuples.tuple){
      %72 = db.constant(0 : i32) : !db.decimal<7, 2>
      tuples.return %72, %72 : !db.decimal<7, 2>, !db.decimal<7, 2>
    } attributes {rows = 27254062.772460938 : f64}
    %4 = dbq.map %3 computes : [@setMap_u_4::@set_op4({type = !db.nullable<!db.decimal<7, 2>>}),@setMap_u_4::@set_op5({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %72 = tuples.getcol %arg0 @map_u_3::@tmp_attr : !db.decimal<7, 2>
      %73 = db.as_nullable %72 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      %74 = tuples.getcol %arg0 @map_u_3::@tmp_attr_u_1 : !db.decimal<7, 2>
      %75 = db.as_nullable %74 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      tuples.return %73, %75 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 27254062.772460938 : f64}
    %5 = dbq.map %4 computes : [@store_sales::@ss_sold_date_sk({type = !db.nullable<i32>}),@store_sales::@ss_store_sk({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %72 = tuples.getcol %arg0 @store_sales::@ss_sold_date_sk__notnull : i32
      %73 = db.as_nullable %72 : i32 -> <i32>
      %74 = tuples.getcol %arg0 @store_sales::@ss_store_sk__notnull : i32
      %75 = db.as_nullable %74 : i32 -> <i32>
      tuples.return %73, %75 : !db.nullable<i32>, !db.nullable<i32>
    }
    %6 = dbq.scan  {pushdown = ["sr_returned_date_sk not null", "sr_store_sk not null", "sr_returned_date_sk not null", "sr_store_sk not null"], rows = 2684485.34375 : f64, table_identifier = "store_returns", total_rows = 0x4145F01400000000 : f64} strategy = full columns: {sr_net_loss => @store_returns::@sr_net_loss({type = !db.nullable<!db.decimal<7, 2>>}), sr_return_amt => @store_returns::@sr_return_amt({type = !db.nullable<!db.decimal<7, 2>>}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk__notnull({type = i32}), sr_store_sk => @store_returns::@sr_store_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF0000130000000000000073725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073725F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000073725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073725F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.map %6 computes : [@map_u_7::@tmp_attr_u_2({type = !db.decimal<7, 2>}),@map_u_7::@tmp_attr_u_3({type = !db.decimal<7, 2>})] (%arg0: !tuples.tuple){
      %72 = db.constant(0 : i32) : !db.decimal<7, 2>
      tuples.return %72, %72 : !db.decimal<7, 2>, !db.decimal<7, 2>
    } attributes {rows = 2684485.34375 : f64}
    %8 = dbq.map %7 computes : [@setMap_u_5::@set_op2({type = !db.nullable<!db.decimal<7, 2>>}),@setMap_u_5::@set_op3({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %72 = tuples.getcol %arg0 @map_u_7::@tmp_attr_u_2 : !db.decimal<7, 2>
      %73 = db.as_nullable %72 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      %74 = tuples.getcol %arg0 @map_u_7::@tmp_attr_u_3 : !db.decimal<7, 2>
      %75 = db.as_nullable %74 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      tuples.return %73, %75 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 2684485.34375 : f64}
    %9 = dbq.map %8 computes : [@store_returns::@sr_returned_date_sk({type = !db.nullable<i32>}),@store_returns::@sr_store_sk({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %72 = tuples.getcol %arg0 @store_returns::@sr_returned_date_sk__notnull : i32
      %73 = db.as_nullable %72 : i32 -> <i32>
      %74 = tuples.getcol %arg0 @store_returns::@sr_store_sk__notnull : i32
      %75 = db.as_nullable %74 : i32 -> <i32>
      tuples.return %73, %75 : !db.nullable<i32>, !db.nullable<i32>
    }
    %10 = dbq.fence %5, %9 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %72 = relalg.union all %arg0, %arg1  mapping: {@setop::@ss_store_sk({type = !db.nullable<i32>})=[@store_sales::@ss_store_sk,@store_returns::@sr_store_sk], @setop::@ss_sold_date_sk({type = !db.nullable<i32>})=[@store_sales::@ss_sold_date_sk,@store_returns::@sr_returned_date_sk], @setop::@ss_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>})=[@store_sales::@ss_ext_sales_price,@setMap_u_5::@set_op2], @setop::@ss_net_profit({type = !db.nullable<!db.decimal<7, 2>>})=[@store_sales::@ss_net_profit,@setMap_u_5::@set_op3], @setop::@tmp_attr({type = !db.nullable<!db.decimal<7, 2>>})=[@setMap_u_4::@set_op4,@store_returns::@sr_return_amt], @setop::@tmp_attr_u_1({type = !db.nullable<!db.decimal<7, 2>>})=[@setMap_u_4::@set_op5,@store_returns::@sr_net_loss]}
      tuples.return %72 : !tuples.tuplestream
    } attributes {rows = 29938548.116210938 : f64}
    %11 = dbq.join inner %1, %10  on [@date_dim::@d_date_sk] = [@setop::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 29236.863394737244 : f64}
    %12 = dbq.join inner %0, %11  on [@store::@s_store_sk] = [@setop::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 29236.863394737244 : f64}
    %13 = dbq.aggregate %12 [@store::@s_store_id] computes : [@tmp_attr_u_7::@sum_4({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_6::@sum_5({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_5::@sum_6({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_4::@sum_7({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %72 = relalg.aggrfn sum @setop::@ss_ext_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      %73 = relalg.aggrfn sum @setop::@ss_net_profit %arg0 : !db.nullable<!db.decimal<7, 2>>
      %74 = relalg.aggrfn sum @setop::@tmp_attr %arg0 : !db.nullable<!db.decimal<7, 2>>
      %75 = relalg.aggrfn sum @setop::@tmp_attr_u_1 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %72, %73, %74, %75 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 29236.863394737244 : f64}
    %14 = dbq.rename %13 renamed : [@ssr_u_6::@s_store_id({type = !db.char<16>})=[@store::@s_store_id],@ssr_u_7::@sum_4({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_7::@sum_4],@ssr_u_8::@sum_5({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_6::@sum_5],@ssr_u_9::@sum_6({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_5::@sum_6],@ssr_u_10::@sum_7({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_4::@sum_7]] attributes {rows = 29236.863394737244 : f64}
    %15 = dbq.map %14 computes : [@map_u_39::@tmp_attr_u_24({type = !db.char<13>}),@map_u_39::@tmp_attr_u_25({type = !db.string}),@map_u_39::@tmp_attr_u_26({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %72 = db.constant("store channel") : !db.char<13>
      %73 = db.constant("store") : !db.string
      %74 = tuples.getcol %arg0 @ssr_u_6::@s_store_id : !db.char<16>
      %75 = db.cast %74 : !db.char<16> -> !db.string
      %76 = db.runtime_call "Concatenate"(%73, %75) : (!db.string, !db.string) -> !db.string
      %77 = tuples.getcol %arg0 @ssr_u_8::@sum_5 : !db.nullable<!db.decimal<7, 2>>
      %78 = tuples.getcol %arg0 @ssr_u_10::@sum_7 : !db.nullable<!db.decimal<7, 2>>
      %79 = db.sub %77 : !db.nullable<!db.decimal<7, 2>>, %78 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %72, %76, %79 : !db.char<13>, !db.string, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 29236.863394737244 : f64}
    %16 = dbq.map %15 computes : [@setMap_u_6::@set_op0({type = !db.string})] (%arg0: !tuples.tuple){
      %72 = tuples.getcol %arg0 @map_u_39::@tmp_attr_u_24 : !db.char<13>
      %73 = db.cast %72 : !db.char<13> -> !db.string
      tuples.return %73 : !db.string
    } attributes {rows = 29236.863394737244 : f64}
    %17 = dbq.scan  {rows = 1.200000e+04 : f64, table_identifier = "catalog_page", total_rows = 1.200000e+04 : f64} strategy = full columns: {cp_catalog_page_id => @catalog_page::@cp_catalog_page_id({type = !db.char<16>}), cp_catalog_page_sk => @catalog_page::@cp_catalog_page_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %18 = dbq.scan  {pushdown = ["d_date not null", "d_date >= '2000-08-19'", "d_date <= '2000-09-02'", "d_date not null", "d_date not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_1::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000323030302D30382D31390400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020003020003000000000000000000030004000A00000000000000323030302D30392D30320400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %19 = dbq.scan  {pushdown = ["cs_sold_date_sk not null", "cs_catalog_page_sk not null", "cs_sold_date_sk not null", "cs_catalog_page_sk not null"], rows = 14260623.685546875 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_catalog_page_sk => @catalog_sales::@cs_catalog_page_sk__notnull({type = i32}), cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), cs_net_profit => @catalog_sales::@cs_net_profit({type = !db.nullable<!db.decimal<7, 2>>}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000120000000000000063735F636174616C6F675F706167655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000120000000000000063735F636174616C6F675F706167655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %20 = dbq.map %19 computes : [@map_u_15::@tmp_attr_u_8({type = !db.decimal<7, 2>}),@map_u_15::@tmp_attr_u_9({type = !db.decimal<7, 2>})] (%arg0: !tuples.tuple){
      %72 = db.constant(0 : i32) : !db.decimal<7, 2>
      tuples.return %72, %72 : !db.decimal<7, 2>, !db.decimal<7, 2>
    } attributes {rows = 14260623.685546875 : f64}
    %21 = dbq.map %20 computes : [@setMap_u_2::@set_op4({type = !db.nullable<!db.decimal<7, 2>>}),@setMap_u_2::@set_op5({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %72 = tuples.getcol %arg0 @map_u_15::@tmp_attr_u_8 : !db.decimal<7, 2>
      %73 = db.as_nullable %72 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      %74 = tuples.getcol %arg0 @map_u_15::@tmp_attr_u_9 : !db.decimal<7, 2>
      %75 = db.as_nullable %74 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      tuples.return %73, %75 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 14260623.685546875 : f64}
    %22 = dbq.map %21 computes : [@catalog_sales::@cs_catalog_page_sk({type = !db.nullable<i32>}),@catalog_sales::@cs_sold_date_sk({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %72 = tuples.getcol %arg0 @catalog_sales::@cs_catalog_page_sk__notnull : i32
      %73 = db.as_nullable %72 : i32 -> <i32>
      %74 = tuples.getcol %arg0 @catalog_sales::@cs_sold_date_sk__notnull : i32
      %75 = db.as_nullable %74 : i32 -> <i32>
      tuples.return %73, %75 : !db.nullable<i32>, !db.nullable<i32>
    }
    %23 = dbq.scan  {pushdown = ["cr_returned_date_sk not null", "cr_catalog_page_sk not null", "cr_returned_date_sk not null", "cr_catalog_page_sk not null"], rows = 1408816.892578125 : f64, table_identifier = "catalog_returns", total_rows = 0x4135F80500000000 : f64} strategy = full columns: {cr_catalog_page_sk => @catalog_returns::@cr_catalog_page_sk__notnull({type = i32}), cr_net_loss => @catalog_returns::@cr_net_loss({type = !db.nullable<!db.decimal<7, 2>>}), cr_return_amount => @catalog_returns::@cr_return_amount({type = !db.nullable<!db.decimal<7, 2>>}), cr_returned_date_sk => @catalog_returns::@cr_returned_date_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF0000130000000000000063725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000120000000000000063725F636174616C6F675F706167655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000063725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000120000000000000063725F636174616C6F675F706167655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %24 = dbq.map %23 computes : [@map_u_19::@tmp_attr_u_10({type = !db.decimal<7, 2>}),@map_u_19::@tmp_attr_u_11({type = !db.decimal<7, 2>})] (%arg0: !tuples.tuple){
      %72 = db.constant(0 : i32) : !db.decimal<7, 2>
      tuples.return %72, %72 : !db.decimal<7, 2>, !db.decimal<7, 2>
    } attributes {rows = 1408816.892578125 : f64}
    %25 = dbq.map %24 computes : [@setMap_u_3::@set_op2({type = !db.nullable<!db.decimal<7, 2>>}),@setMap_u_3::@set_op3({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %72 = tuples.getcol %arg0 @map_u_19::@tmp_attr_u_10 : !db.decimal<7, 2>
      %73 = db.as_nullable %72 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      %74 = tuples.getcol %arg0 @map_u_19::@tmp_attr_u_11 : !db.decimal<7, 2>
      %75 = db.as_nullable %74 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      tuples.return %73, %75 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 1408816.892578125 : f64}
    %26 = dbq.map %25 computes : [@catalog_returns::@cr_returned_date_sk({type = !db.nullable<i32>}),@catalog_returns::@cr_catalog_page_sk({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %72 = tuples.getcol %arg0 @catalog_returns::@cr_returned_date_sk__notnull : i32
      %73 = db.as_nullable %72 : i32 -> <i32>
      %74 = tuples.getcol %arg0 @catalog_returns::@cr_catalog_page_sk__notnull : i32
      %75 = db.as_nullable %74 : i32 -> <i32>
      tuples.return %73, %75 : !db.nullable<i32>, !db.nullable<i32>
    }
    %27 = dbq.fence %22, %26 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %72 = relalg.union all %arg0, %arg1  mapping: {@setop_u_1::@cs_catalog_page_sk({type = !db.nullable<i32>})=[@catalog_sales::@cs_catalog_page_sk,@catalog_returns::@cr_catalog_page_sk], @setop_u_1::@cs_sold_date_sk({type = !db.nullable<i32>})=[@catalog_sales::@cs_sold_date_sk,@catalog_returns::@cr_returned_date_sk], @setop_u_1::@cs_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>})=[@catalog_sales::@cs_ext_sales_price,@setMap_u_3::@set_op2], @setop_u_1::@cs_net_profit({type = !db.nullable<!db.decimal<7, 2>>})=[@catalog_sales::@cs_net_profit,@setMap_u_3::@set_op3], @setop_u_1::@tmp_attr_u_8({type = !db.nullable<!db.decimal<7, 2>>})=[@setMap_u_2::@set_op4,@catalog_returns::@cr_return_amount], @setop_u_1::@tmp_attr_u_9({type = !db.nullable<!db.decimal<7, 2>>})=[@setMap_u_2::@set_op5,@catalog_returns::@cr_net_loss]}
      tuples.return %72 : !tuples.tuplestream
    } attributes {rows = 15669440.578125 : f64}
    %28 = dbq.join inner %18, %27  on [@date_dim_u_1::@d_date_sk] = [@setop_u_1::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 15302.188064575195 : f64}
    %29 = dbq.join inner %17, %28  on [@catalog_page::@cp_catalog_page_sk] = [@setop_u_1::@cs_catalog_page_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 15302.188064575195 : f64}
    %30 = dbq.aggregate %29 [@catalog_page::@cp_catalog_page_id] computes : [@tmp_attr_u_15::@sum_12({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_14::@sum_13({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_13::@sum_14({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_12::@sum_15({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %72 = relalg.aggrfn sum @setop_u_1::@cs_ext_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      %73 = relalg.aggrfn sum @setop_u_1::@cs_net_profit %arg0 : !db.nullable<!db.decimal<7, 2>>
      %74 = relalg.aggrfn sum @setop_u_1::@tmp_attr_u_8 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %75 = relalg.aggrfn sum @setop_u_1::@tmp_attr_u_9 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %72, %73, %74, %75 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 15302.188064575195 : f64}
    %31 = dbq.rename %30 renamed : [@csr_u_6::@cp_catalog_page_id({type = !db.char<16>})=[@catalog_page::@cp_catalog_page_id],@csr_u_7::@sum_12({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_15::@sum_12],@csr_u_8::@sum_13({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_14::@sum_13],@csr_u_9::@sum_14({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_13::@sum_14],@csr_u_10::@sum_15({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_12::@sum_15]] attributes {rows = 15302.188064575195 : f64}
    %32 = dbq.map %31 computes : [@map_u_43::@tmp_attr_u_27({type = !db.char<15>}),@map_u_43::@tmp_attr_u_28({type = !db.string}),@map_u_43::@tmp_attr_u_29({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %72 = db.constant("catalog channel") : !db.char<15>
      %73 = db.constant("catalog_page") : !db.string
      %74 = tuples.getcol %arg0 @csr_u_6::@cp_catalog_page_id : !db.char<16>
      %75 = db.cast %74 : !db.char<16> -> !db.string
      %76 = db.runtime_call "Concatenate"(%73, %75) : (!db.string, !db.string) -> !db.string
      %77 = tuples.getcol %arg0 @csr_u_8::@sum_13 : !db.nullable<!db.decimal<7, 2>>
      %78 = tuples.getcol %arg0 @csr_u_10::@sum_15 : !db.nullable<!db.decimal<7, 2>>
      %79 = db.sub %77 : !db.nullable<!db.decimal<7, 2>>, %78 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %72, %76, %79 : !db.char<15>, !db.string, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 15302.188064575195 : f64}
    %33 = dbq.map %32 computes : [@setMap_u_7::@set_op0({type = !db.string})] (%arg0: !tuples.tuple){
      %72 = tuples.getcol %arg0 @map_u_43::@tmp_attr_u_27 : !db.char<15>
      %73 = db.cast %72 : !db.char<15> -> !db.string
      tuples.return %73 : !db.string
    } attributes {rows = 15302.188064575195 : f64}
    %34 = dbq.fence %16, %33 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %72 = relalg.union all %arg0, %arg1  mapping: {@setop_u_3::@tmp_attr_u_24({type = !db.string})=[@setMap_u_6::@set_op0,@setMap_u_7::@set_op0], @setop_u_3::@tmp_attr_u_25({type = !db.string})=[@map_u_39::@tmp_attr_u_25,@map_u_43::@tmp_attr_u_28], @setop_u_3::@sum_4({type = !db.nullable<!db.decimal<7, 2>>})=[@ssr_u_7::@sum_4,@csr_u_7::@sum_12], @setop_u_3::@sum_6({type = !db.nullable<!db.decimal<7, 2>>})=[@ssr_u_9::@sum_6,@csr_u_9::@sum_14], @setop_u_3::@tmp_attr_u_26({type = !db.nullable<!db.decimal<7, 2>>})=[@map_u_39::@tmp_attr_u_26,@map_u_43::@tmp_attr_u_29]}
      tuples.return %72 : !tuples.tuplestream
    } attributes {rows = 44539.051459312439 : f64}
    %35 = dbq.scan  {rows = 4.200000e+01 : f64, table_identifier = "web_site", total_rows = 4.200000e+01 : f64} strategy = full columns: {web_site_id => @web_site::@web_site_id({type = !db.char<16>}), web_site_sk => @web_site::@web_site_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %36 = dbq.scan  {pushdown = ["d_date not null", "d_date >= '2000-08-19'", "d_date <= '2000-09-02'", "d_date not null", "d_date not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_2::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000323030302D30382D31390400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020003020003000000000000000000030004000A00000000000000323030302D30392D30320400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %37 = dbq.scan  {pushdown = ["ws_sold_date_sk not null", "ws_web_site_sk not null", "ws_sold_date_sk not null", "ws_web_site_sk not null"], rows = 0x415B74DF80000000 : f64, table_identifier = "web_sales", total_rows = 0x415B74DF80000000 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ws_net_profit => @web_sales::@ws_net_profit({type = !db.nullable<!db.decimal<7, 2>>}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk__notnull({type = i32}), ws_web_site_sk => @web_sales::@ws_web_site_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000077735F7765625F736974655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000077735F7765625F736974655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %38 = dbq.map %37 computes : [@map_u_27::@tmp_attr_u_16({type = !db.decimal<7, 2>}),@map_u_27::@tmp_attr_u_17({type = !db.decimal<7, 2>})] (%arg0: !tuples.tuple){
      %72 = db.constant(0 : i32) : !db.decimal<7, 2>
      tuples.return %72, %72 : !db.decimal<7, 2>, !db.decimal<7, 2>
    } attributes {rows = 0x415B74DF80000000 : f64}
    %39 = dbq.map %38 computes : [@setMap::@set_op4({type = !db.nullable<!db.decimal<7, 2>>}),@setMap::@set_op5({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %72 = tuples.getcol %arg0 @map_u_27::@tmp_attr_u_16 : !db.decimal<7, 2>
      %73 = db.as_nullable %72 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      %74 = tuples.getcol %arg0 @map_u_27::@tmp_attr_u_17 : !db.decimal<7, 2>
      %75 = db.as_nullable %74 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      tuples.return %73, %75 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 0x415B74DF80000000 : f64}
    %40 = dbq.map %39 computes : [@web_sales::@ws_sold_date_sk({type = !db.nullable<i32>}),@web_sales::@ws_web_site_sk({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %72 = tuples.getcol %arg0 @web_sales::@ws_sold_date_sk__notnull : i32
      %73 = db.as_nullable %72 : i32 -> <i32>
      %74 = tuples.getcol %arg0 @web_sales::@ws_web_site_sk__notnull : i32
      %75 = db.as_nullable %74 : i32 -> <i32>
      tuples.return %73, %75 : !db.nullable<i32>, !db.nullable<i32>
    }
    %41 = dbq.scan  {pushdown = ["wr_returned_date_sk not null", "wr_returned_date_sk not null"], rows = 684801.3427734375 : f64, table_identifier = "web_returns", total_rows = 7.192170e+05 : f64} strategy = full columns: {wr_item_sk => @web_returns::@wr_item_sk({type = i32}), wr_net_loss => @web_returns::@wr_net_loss({type = !db.nullable<!db.decimal<7, 2>>}), wr_order_number => @web_returns::@wr_order_number({type = i32}), wr_return_amt => @web_returns::@wr_return_amt({type = !db.nullable<!db.decimal<7, 2>>}), wr_returned_date_sk => @web_returns::@wr_returned_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF0000130000000000000077725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000077725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %42 = dbq.scan  {pushdown = ["ws_web_site_sk not null"], rows = 0x415B74DF80000000 : f64, table_identifier = "web_sales", total_rows = 0x415B74DF80000000 : f64} strategy = full columns: {ws_bill_addr_sk => @web_sales_u_1::@ws_bill_addr_sk({type = !db.nullable<i32>}), ws_bill_cdemo_sk => @web_sales_u_1::@ws_bill_cdemo_sk({type = !db.nullable<i32>}), ws_bill_customer_sk => @web_sales_u_1::@ws_bill_customer_sk({type = !db.nullable<i32>}), ws_bill_hdemo_sk => @web_sales_u_1::@ws_bill_hdemo_sk({type = !db.nullable<i32>}), ws_coupon_amt => @web_sales_u_1::@ws_coupon_amt({type = !db.nullable<!db.decimal<7, 2>>}), ws_ext_discount_amt => @web_sales_u_1::@ws_ext_discount_amt({type = !db.nullable<!db.decimal<7, 2>>}), ws_ext_list_price => @web_sales_u_1::@ws_ext_list_price({type = !db.nullable<!db.decimal<7, 2>>}), ws_ext_sales_price => @web_sales_u_1::@ws_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ws_ext_ship_cost => @web_sales_u_1::@ws_ext_ship_cost({type = !db.nullable<!db.decimal<7, 2>>}), ws_ext_tax => @web_sales_u_1::@ws_ext_tax({type = !db.nullable<!db.decimal<7, 2>>}), ws_ext_wholesale_cost => @web_sales_u_1::@ws_ext_wholesale_cost({type = !db.nullable<!db.decimal<7, 2>>}), ws_item_sk => @web_sales_u_1::@ws_item_sk({type = i32}), ws_list_price => @web_sales_u_1::@ws_list_price({type = !db.nullable<!db.decimal<7, 2>>}), ws_net_paid => @web_sales_u_1::@ws_net_paid({type = !db.nullable<!db.decimal<7, 2>>}), ws_net_paid_inc_ship => @web_sales_u_1::@ws_net_paid_inc_ship({type = !db.nullable<!db.decimal<7, 2>>}), ws_net_paid_inc_ship_tax => @web_sales_u_1::@ws_net_paid_inc_ship_tax({type = !db.nullable<!db.decimal<7, 2>>}), ws_net_paid_inc_tax => @web_sales_u_1::@ws_net_paid_inc_tax({type = !db.nullable<!db.decimal<7, 2>>}), ws_net_profit => @web_sales_u_1::@ws_net_profit({type = !db.nullable<!db.decimal<7, 2>>}), ws_order_number => @web_sales_u_1::@ws_order_number({type = i32}), ws_promo_sk => @web_sales_u_1::@ws_promo_sk({type = !db.nullable<i32>}), ws_quantity => @web_sales_u_1::@ws_quantity({type = !db.nullable<i32>}), ws_sales_price => @web_sales_u_1::@ws_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ws_ship_addr_sk => @web_sales_u_1::@ws_ship_addr_sk({type = !db.nullable<i32>}), ws_ship_cdemo_sk => @web_sales_u_1::@ws_ship_cdemo_sk({type = !db.nullable<i32>}), ws_ship_customer_sk => @web_sales_u_1::@ws_ship_customer_sk({type = !db.nullable<i32>}), ws_ship_date_sk => @web_sales_u_1::@ws_ship_date_sk({type = !db.nullable<i32>}), ws_ship_hdemo_sk => @web_sales_u_1::@ws_ship_hdemo_sk({type = !db.nullable<i32>}), ws_ship_mode_sk => @web_sales_u_1::@ws_ship_mode_sk({type = !db.nullable<i32>}), ws_sold_date_sk => @web_sales_u_1::@ws_sold_date_sk({type = !db.nullable<i32>}), ws_sold_time_sk => @web_sales_u_1::@ws_sold_time_sk({type = !db.nullable<i32>}), ws_warehouse_sk => @web_sales_u_1::@ws_warehouse_sk({type = !db.nullable<i32>}), ws_web_page_sk => @web_sales_u_1::@ws_web_page_sk({type = !db.nullable<i32>}), ws_web_site_sk => @web_sales_u_1::@ws_web_site_sk__notnull({type = i32}), ws_wholesale_cost => @web_sales_u_1::@ws_wholesale_cost({type = !db.nullable<!db.decimal<7, 2>>})} datasource: "0000FEFF00000100000000000000FEFF00000E0000000000000077735F7765625F736974655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %43 = dbq.join inner %41, %42  on [@web_returns::@wr_order_number,@web_returns::@wr_item_sk] = [@web_sales_u_1::@ws_order_number,@web_sales_u_1::@ws_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 49289028615.004402 : f64}
    %44 = dbq.map %43 computes : [@oj0::@ws_web_site_sk__notnull({type = i32})] (%arg0: !tuples.tuple){
      %72 = tuples.getcol %arg0 @web_sales_u_1::@ws_web_site_sk__notnull : i32
      tuples.return %72 : i32
    } attributes {rows = 49289028615.004402 : f64}
    %45 = dbq.map %44 computes : [@map_u_31::@tmp_attr_u_18({type = !db.decimal<7, 2>}),@map_u_31::@tmp_attr_u_19({type = !db.decimal<7, 2>})] (%arg0: !tuples.tuple){
      %72 = db.constant(0 : i32) : !db.decimal<7, 2>
      tuples.return %72, %72 : !db.decimal<7, 2>, !db.decimal<7, 2>
    } attributes {rows = 49289028615.004402 : f64}
    %46 = dbq.map %45 computes : [@setMap_u_1::@set_op2({type = !db.nullable<!db.decimal<7, 2>>}),@setMap_u_1::@set_op3({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %72 = tuples.getcol %arg0 @map_u_31::@tmp_attr_u_18 : !db.decimal<7, 2>
      %73 = db.as_nullable %72 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      %74 = tuples.getcol %arg0 @map_u_31::@tmp_attr_u_19 : !db.decimal<7, 2>
      %75 = db.as_nullable %74 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      tuples.return %73, %75 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 49289028615.004402 : f64}
    %47 = dbq.map %46 computes : [@web_returns::@wr_returned_date_sk({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %72 = tuples.getcol %arg0 @web_returns::@wr_returned_date_sk__notnull : i32
      %73 = db.as_nullable %72 : i32 -> <i32>
      tuples.return %73 : !db.nullable<i32>
    }
    %48 = dbq.map %47 computes : [@oj0::@ws_web_site_sk({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %72 = tuples.getcol %arg0 @oj0::@ws_web_site_sk__notnull : i32
      %73 = db.as_nullable %72 : i32 -> <i32>
      tuples.return %73 : !db.nullable<i32>
    }
    %49 = dbq.fence %40, %48 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %72 = relalg.union all %arg0, %arg1  mapping: {@setop_u_2::@ws_web_site_sk({type = !db.nullable<i32>})=[@web_sales::@ws_web_site_sk,@oj0::@ws_web_site_sk], @setop_u_2::@ws_sold_date_sk({type = !db.nullable<i32>})=[@web_sales::@ws_sold_date_sk,@web_returns::@wr_returned_date_sk], @setop_u_2::@ws_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>})=[@web_sales::@ws_ext_sales_price,@setMap_u_1::@set_op2], @setop_u_2::@ws_net_profit({type = !db.nullable<!db.decimal<7, 2>>})=[@web_sales::@ws_net_profit,@setMap_u_1::@set_op3], @setop_u_2::@tmp_attr_u_16({type = !db.nullable<!db.decimal<7, 2>>})=[@setMap::@set_op4,@web_returns::@wr_return_amt], @setop_u_2::@tmp_attr_u_17({type = !db.nullable<!db.decimal<7, 2>>})=[@setMap::@set_op5,@web_returns::@wr_net_loss]}
      tuples.return %72 : !tuples.tuplestream
    } attributes {rows = 49296226181.004402 : f64}
    %50 = dbq.join inner %36, %49  on [@date_dim_u_2::@d_date_sk] = [@setop_u_2::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 48140845.879887111 : f64}
    %51 = dbq.join inner %35, %50  on [@web_site::@web_site_sk] = [@setop_u_2::@ws_web_site_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 48140845.879887104 : f64}
    %52 = dbq.aggregate %51 [@web_site::@web_site_id] computes : [@tmp_attr_u_23::@sum_20({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_22::@sum_21({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_21::@sum_22({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_20::@sum_23({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %72 = relalg.aggrfn sum @setop_u_2::@ws_ext_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      %73 = relalg.aggrfn sum @setop_u_2::@ws_net_profit %arg0 : !db.nullable<!db.decimal<7, 2>>
      %74 = relalg.aggrfn sum @setop_u_2::@tmp_attr_u_16 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %75 = relalg.aggrfn sum @setop_u_2::@tmp_attr_u_17 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %72, %73, %74, %75 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 48140845.879887104 : f64}
    %53 = dbq.rename %52 renamed : [@wsr_u_6::@web_site_id({type = !db.char<16>})=[@web_site::@web_site_id],@wsr_u_7::@sum_20({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_23::@sum_20],@wsr_u_8::@sum_21({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_22::@sum_21],@wsr_u_9::@sum_22({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_21::@sum_22],@wsr_u_10::@sum_23({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_20::@sum_23]] attributes {rows = 48140845.879887104 : f64}
    %54 = dbq.map %53 computes : [@map_u_47::@tmp_attr_u_30({type = !db.char<11>}),@map_u_47::@tmp_attr_u_31({type = !db.string}),@map_u_47::@tmp_attr_u_32({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %72 = db.constant("web channel") : !db.char<11>
      %73 = db.constant("web_site") : !db.string
      %74 = tuples.getcol %arg0 @wsr_u_6::@web_site_id : !db.char<16>
      %75 = db.cast %74 : !db.char<16> -> !db.string
      %76 = db.runtime_call "Concatenate"(%73, %75) : (!db.string, !db.string) -> !db.string
      %77 = tuples.getcol %arg0 @wsr_u_8::@sum_21 : !db.nullable<!db.decimal<7, 2>>
      %78 = tuples.getcol %arg0 @wsr_u_10::@sum_23 : !db.nullable<!db.decimal<7, 2>>
      %79 = db.sub %77 : !db.nullable<!db.decimal<7, 2>>, %78 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %72, %76, %79 : !db.char<11>, !db.string, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 48140845.879887104 : f64}
    %55 = dbq.map %54 computes : [@setMap_u_9::@set_op0({type = !db.string})] (%arg0: !tuples.tuple){
      %72 = tuples.getcol %arg0 @map_u_47::@tmp_attr_u_30 : !db.char<11>
      %73 = db.cast %72 : !db.char<11> -> !db.string
      tuples.return %73 : !db.string
    } attributes {rows = 48140845.879887104 : f64}
    %56 = dbq.fence %34, %55 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %72 = relalg.union all %arg0, %arg1  mapping: {@setop_u_4::@tmp_attr_u_24({type = !db.string})=[@setop_u_3::@tmp_attr_u_24,@setMap_u_9::@set_op0], @setop_u_4::@tmp_attr_u_25({type = !db.string})=[@setop_u_3::@tmp_attr_u_25,@map_u_47::@tmp_attr_u_31], @setop_u_4::@sum_4({type = !db.nullable<!db.decimal<7, 2>>})=[@setop_u_3::@sum_4,@wsr_u_7::@sum_20], @setop_u_4::@sum_6({type = !db.nullable<!db.decimal<7, 2>>})=[@setop_u_3::@sum_6,@wsr_u_9::@sum_22], @setop_u_4::@tmp_attr_u_26({type = !db.nullable<!db.decimal<7, 2>>})=[@setop_u_3::@tmp_attr_u_26,@map_u_47::@tmp_attr_u_32]}
      tuples.return %72 : !tuples.tuplestream
    } attributes {rows = 48185384.931346416 : f64}
    %57 = dbq.aggregate %56 [@setop_u_4::@tmp_attr_u_24,@setop_u_4::@tmp_attr_u_25] computes : [@groupingSetAgg_0::@sum_33({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_0::@sum_34({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_0::@sum_35({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %72 = relalg.aggrfn sum @setop_u_4::@sum_4 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %73 = relalg.aggrfn sum @setop_u_4::@sum_6 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %74 = relalg.aggrfn sum @setop_u_4::@tmp_attr_u_26 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %72, %73, %74 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 48185384.931346416 : f64}
    %58:2 = dbq.tmp %57 [@setop_u_4::@tmp_attr_u_25,@groupingSetAgg_0::@sum_34,@groupingSetAgg_0::@sum_33,@groupingSetAgg_0::@sum_35,@setop_u_4::@tmp_attr_u_24] -> !tuples.tuplestream, !tuples.tuplestream
    %59 = dbq.map %58#1 computes : [@groupingSetMapToNull_0::@tmp_0({type = !db.nullable<!db.string>}),@groupingSetMapToNull_0::@tmp_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %72 = tuples.getcol %arg0 @setop_u_4::@tmp_attr_u_24 : !db.string
      %73 = db.as_nullable %72 : !db.string -> <!db.string>
      %74 = tuples.getcol %arg0 @setop_u_4::@tmp_attr_u_25 : !db.string
      %75 = db.as_nullable %74 : !db.string -> <!db.string>
      tuples.return %73, %75 : !db.nullable<!db.string>, !db.nullable<!db.string>
    } attributes {rows = 48185384.931346416 : f64}
    %60 = dbq.map %59 computes : [@aggMap_u_12::@intval0({type = i64})] (%arg0: !tuples.tuple){
      %c0_i64 = arith.constant 0 : i64
      tuples.return %c0_i64 : i64
    } attributes {rows = 48185384.931346416 : f64}
    %61 = dbq.aggregate %58#0 [@setop_u_4::@tmp_attr_u_24] computes : [@groupingSetAgg_1::@sum_33({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_1::@sum_34({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_1::@sum_35({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %72 = relalg.aggrfn sum @groupingSetAgg_0::@sum_33 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %73 = relalg.aggrfn sum @groupingSetAgg_0::@sum_34 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %74 = relalg.aggrfn sum @groupingSetAgg_0::@sum_35 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %72, %73, %74 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 48185384.931346416 : f64}
    %62:2 = dbq.tmp %61 [@groupingSetAgg_1::@sum_33,@groupingSetAgg_1::@sum_35,@setop_u_4::@tmp_attr_u_24,@groupingSetAgg_1::@sum_34] -> !tuples.tuplestream, !tuples.tuplestream
    %63 = dbq.map %62#1 computes : [@groupingSet_1::@tmp_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %72 = db.null : <!db.string>
      tuples.return %72 : !db.nullable<!db.string>
    } attributes {rows = 48185384.931346416 : f64}
    %64 = dbq.map %63 computes : [@groupingSetMapToNull_1::@tmp_0({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %72 = tuples.getcol %arg0 @setop_u_4::@tmp_attr_u_24 : !db.string
      %73 = db.as_nullable %72 : !db.string -> <!db.string>
      tuples.return %73 : !db.nullable<!db.string>
    } attributes {rows = 48185384.931346416 : f64}
    %65 = dbq.map %64 computes : [@aggMap_u_12::@intval2({type = i64})] (%arg0: !tuples.tuple){
      %c2_i64 = arith.constant 2 : i64
      tuples.return %c2_i64 : i64
    } attributes {rows = 48185384.931346416 : f64}
    %66 = dbq.fence %60, %65 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %72 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion1::@tmp_0({type = !db.nullable<!db.string>})=[@groupingSetMapToNull_0::@tmp_0,@groupingSetMapToNull_1::@tmp_0], @rollupUnion1::@tmp_1({type = !db.nullable<!db.string>})=[@groupingSetMapToNull_0::@tmp_1,@groupingSet_1::@tmp_1], @rollupUnion1::@sum_33({type = !db.nullable<!db.decimal<7, 2>>})=[@groupingSetAgg_0::@sum_33,@groupingSetAgg_1::@sum_33], @rollupUnion1::@sum_34({type = !db.nullable<!db.decimal<7, 2>>})=[@groupingSetAgg_0::@sum_34,@groupingSetAgg_1::@sum_34], @rollupUnion1::@sum_35({type = !db.nullable<!db.decimal<7, 2>>})=[@groupingSetAgg_0::@sum_35,@groupingSetAgg_1::@sum_35], @rollupUnion1::@intval0({type = i64})=[@aggMap_u_12::@intval0,@aggMap_u_12::@intval2]}
      tuples.return %72 : !tuples.tuplestream
    } attributes {rows = 96370769.862692833 : f64}
    %67 = dbq.aggregate %62#0 [] computes : [@groupingSetAgg_2::@sum_33({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_2::@sum_34({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_2::@sum_35({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %72 = relalg.aggrfn sum @groupingSetAgg_1::@sum_33 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %73 = relalg.aggrfn sum @groupingSetAgg_1::@sum_34 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %74 = relalg.aggrfn sum @groupingSetAgg_1::@sum_35 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %72, %73, %74 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %68 = dbq.map %67 computes : [@groupingSet_2::@tmp_0({type = !db.nullable<!db.string>}),@groupingSet_2::@tmp_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %72 = db.null : <!db.string>
      tuples.return %72, %72 : !db.nullable<!db.string>, !db.nullable<!db.string>
    } attributes {rows = 1.000000e+00 : f64}
    %69 = dbq.map %68 computes : [@aggMap_u_12::@intval3({type = i64})] (%arg0: !tuples.tuple){
      %c3_i64 = arith.constant 3 : i64
      tuples.return %c3_i64 : i64
    } attributes {rows = 1.000000e+00 : f64}
    %70 = dbq.fence %66, %69 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %72 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_12::@tmp_0({type = !db.nullable<!db.string>})=[@rollupUnion1::@tmp_0,@groupingSet_2::@tmp_0], @rollupUnion_u_12::@tmp_1({type = !db.nullable<!db.string>})=[@rollupUnion1::@tmp_1,@groupingSet_2::@tmp_1], @rollupUnion_u_12::@sum_33({type = !db.nullable<!db.decimal<7, 2>>})=[@rollupUnion1::@sum_33,@groupingSetAgg_2::@sum_33], @rollupUnion_u_12::@sum_34({type = !db.nullable<!db.decimal<7, 2>>})=[@rollupUnion1::@sum_34,@groupingSetAgg_2::@sum_34], @rollupUnion_u_12::@sum_35({type = !db.nullable<!db.decimal<7, 2>>})=[@rollupUnion1::@sum_35,@groupingSetAgg_2::@sum_35], @rollupUnion_u_12::@intval0({type = i64})=[@rollupUnion1::@intval0,@aggMap_u_12::@intval3]}
      tuples.return %72 : !tuples.tuplestream
    } attributes {rows = 96370770.862692833 : f64}
    %71 = dbq.topk 100 %70 [(@rollupUnion_u_12::@tmp_0,asc),(@rollupUnion_u_12::@tmp_1,asc)] strategy = heap
    dbq.result %71 [@rollupUnion_u_12::@tmp_0,@rollupUnion_u_12::@tmp_1,@rollupUnion_u_12::@sum_33,@rollupUnion_u_12::@sum_34,@rollupUnion_u_12::@sum_35] => ["channel", "id", "sales", "returns", "profit"] : !subop.local_table<[tmp_0$0 : !db.nullable<!db.string>, tmp_1$0 : !db.nullable<!db.string>, sum_33$0 : !db.nullable<!db.decimal<7, 2>>, sum_34$0 : !db.nullable<!db.decimal<7, 2>>, sum_35$0 : !db.nullable<!db.decimal<7, 2>>], ["channel", "id", "sales", "returns", "profit"]> {result_id = 0 : i32, workers = 12 : i64}
    return
  }
}

