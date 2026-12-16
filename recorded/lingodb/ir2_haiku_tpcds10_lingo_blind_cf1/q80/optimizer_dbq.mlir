module {
  dbq.table @catalog_page {columns = {cp_catalog_page_id = !db.char<16>, cp_catalog_page_sk = i32}}
  dbq.table @catalog_returns {columns = {cr_call_center_sk = !db.nullable<i32>, cr_catalog_page_sk = !db.nullable<i32>, cr_fee = !db.nullable<!db.decimal<7, 2>>, cr_item_sk = i32, cr_net_loss = !db.nullable<!db.decimal<7, 2>>, cr_order_number = i32, cr_reason_sk = !db.nullable<i32>, cr_refunded_addr_sk = !db.nullable<i32>, cr_refunded_cash = !db.nullable<!db.decimal<7, 2>>, cr_refunded_cdemo_sk = !db.nullable<i32>, cr_refunded_customer_sk = !db.nullable<i32>, cr_refunded_hdemo_sk = !db.nullable<i32>, cr_return_amount = !db.nullable<!db.decimal<7, 2>>, cr_return_amt_inc_tax = !db.nullable<!db.decimal<7, 2>>, cr_return_quantity = !db.nullable<i32>, cr_return_ship_cost = !db.nullable<!db.decimal<7, 2>>, cr_return_tax = !db.nullable<!db.decimal<7, 2>>, cr_returned_date_sk = !db.nullable<i32>, cr_returned_time_sk = !db.nullable<i32>, cr_returning_addr_sk = !db.nullable<i32>, cr_returning_cdemo_sk = !db.nullable<i32>, cr_returning_customer_sk = !db.nullable<i32>, cr_returning_hdemo_sk = !db.nullable<i32>, cr_reversed_charge = !db.nullable<!db.decimal<7, 2>>, cr_ship_mode_sk = !db.nullable<i32>, cr_store_credit = !db.nullable<!db.decimal<7, 2>>, cr_warehouse_sk = !db.nullable<i32>}}
  dbq.table @catalog_sales {columns = {cs_catalog_page_sk = i32, cs_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, cs_item_sk = i32, cs_net_profit = !db.nullable<!db.decimal<7, 2>>, cs_order_number = i32, cs_promo_sk = i32, cs_sold_date_sk = i32}}
  dbq.table @date_dim {columns = {d_date_sk = i32}}
  dbq.table @item {columns = {i_item_sk = i32}}
  dbq.table @promotion {columns = {p_promo_sk = i32}}
  dbq.table @store {columns = {s_store_id = !db.char<16>, s_store_sk = i32}}
  dbq.table @store_returns {columns = {sr_addr_sk = !db.nullable<i32>, sr_cdemo_sk = !db.nullable<i32>, sr_customer_sk = !db.nullable<i32>, sr_fee = !db.nullable<!db.decimal<7, 2>>, sr_hdemo_sk = !db.nullable<i32>, sr_item_sk = i32, sr_net_loss = !db.nullable<!db.decimal<7, 2>>, sr_reason_sk = !db.nullable<i32>, sr_refunded_cash = !db.nullable<!db.decimal<7, 2>>, sr_return_amt = !db.nullable<!db.decimal<7, 2>>, sr_return_amt_inc_tax = !db.nullable<!db.decimal<7, 2>>, sr_return_quantity = !db.nullable<i32>, sr_return_ship_cost = !db.nullable<!db.decimal<7, 2>>, sr_return_tax = !db.nullable<!db.decimal<7, 2>>, sr_return_time_sk = !db.nullable<i32>, sr_returned_date_sk = !db.nullable<i32>, sr_reversed_charge = !db.nullable<!db.decimal<7, 2>>, sr_store_credit = !db.nullable<!db.decimal<7, 2>>, sr_store_sk = !db.nullable<i32>, sr_ticket_number = i32}}
  dbq.table @store_sales {columns = {ss_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, ss_item_sk = i32, ss_net_profit = !db.nullable<!db.decimal<7, 2>>, ss_promo_sk = i32, ss_sold_date_sk = i32, ss_store_sk = i32, ss_ticket_number = i32}}
  dbq.table @web_returns {columns = {wr_account_credit = !db.nullable<!db.decimal<7, 2>>, wr_fee = !db.nullable<!db.decimal<7, 2>>, wr_item_sk = i32, wr_net_loss = !db.nullable<!db.decimal<7, 2>>, wr_order_number = i32, wr_reason_sk = !db.nullable<i32>, wr_refunded_addr_sk = !db.nullable<i32>, wr_refunded_cash = !db.nullable<!db.decimal<7, 2>>, wr_refunded_cdemo_sk = !db.nullable<i32>, wr_refunded_customer_sk = !db.nullable<i32>, wr_refunded_hdemo_sk = !db.nullable<i32>, wr_return_amt = !db.nullable<!db.decimal<7, 2>>, wr_return_amt_inc_tax = !db.nullable<!db.decimal<7, 2>>, wr_return_quantity = !db.nullable<i32>, wr_return_ship_cost = !db.nullable<!db.decimal<7, 2>>, wr_return_tax = !db.nullable<!db.decimal<7, 2>>, wr_returned_date_sk = !db.nullable<i32>, wr_returned_time_sk = !db.nullable<i32>, wr_returning_addr_sk = !db.nullable<i32>, wr_returning_cdemo_sk = !db.nullable<i32>, wr_returning_customer_sk = !db.nullable<i32>, wr_returning_hdemo_sk = !db.nullable<i32>, wr_reversed_charge = !db.nullable<!db.decimal<7, 2>>, wr_web_page_sk = !db.nullable<i32>}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, ws_item_sk = i32, ws_net_profit = !db.nullable<!db.decimal<7, 2>>, ws_order_number = i32, ws_promo_sk = i32, ws_sold_date_sk = i32, ws_web_site_sk = i32}}
  dbq.table @web_site {columns = {web_site_id = !db.char<16>, web_site_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["ws_sold_date_sk not null", "ws_web_site_sk not null", "ws_promo_sk not null", "ws_sold_date_sk not null", "ws_web_site_sk not null", "ws_promo_sk not null"], rows = 7190537.126953125 : f64, table_identifier = "web_sales", total_rows = 0x415B74DF80000000 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ws_item_sk => @web_sales::@ws_item_sk({type = i32}), ws_net_profit => @web_sales::@ws_net_profit({type = !db.nullable<!db.decimal<7, 2>>}), ws_order_number => @web_sales::@ws_order_number({type = i32}), ws_promo_sk => @web_sales::@ws_promo_sk__notnull({type = i32}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk__notnull({type = i32}), ws_web_site_sk => @web_sales::@ws_web_site_sk__notnull({type = i32})} datasource: "0000FEFF00000600000000000000FEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000077735F7765625F736974655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000077735F70726F6D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000077735F7765625F736974655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000077735F70726F6D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {rows = 7.192170e+05 : f64, table_identifier = "web_returns", total_rows = 7.192170e+05 : f64} strategy = full columns: {wr_account_credit => @web_returns::@wr_account_credit({type = !db.nullable<!db.decimal<7, 2>>}), wr_fee => @web_returns::@wr_fee({type = !db.nullable<!db.decimal<7, 2>>}), wr_item_sk => @web_returns::@wr_item_sk({type = i32}), wr_net_loss => @web_returns::@wr_net_loss({type = !db.nullable<!db.decimal<7, 2>>}), wr_order_number => @web_returns::@wr_order_number({type = i32}), wr_reason_sk => @web_returns::@wr_reason_sk({type = !db.nullable<i32>}), wr_refunded_addr_sk => @web_returns::@wr_refunded_addr_sk({type = !db.nullable<i32>}), wr_refunded_cash => @web_returns::@wr_refunded_cash({type = !db.nullable<!db.decimal<7, 2>>}), wr_refunded_cdemo_sk => @web_returns::@wr_refunded_cdemo_sk({type = !db.nullable<i32>}), wr_refunded_customer_sk => @web_returns::@wr_refunded_customer_sk({type = !db.nullable<i32>}), wr_refunded_hdemo_sk => @web_returns::@wr_refunded_hdemo_sk({type = !db.nullable<i32>}), wr_return_amt => @web_returns::@wr_return_amt({type = !db.nullable<!db.decimal<7, 2>>}), wr_return_amt_inc_tax => @web_returns::@wr_return_amt_inc_tax({type = !db.nullable<!db.decimal<7, 2>>}), wr_return_quantity => @web_returns::@wr_return_quantity({type = !db.nullable<i32>}), wr_return_ship_cost => @web_returns::@wr_return_ship_cost({type = !db.nullable<!db.decimal<7, 2>>}), wr_return_tax => @web_returns::@wr_return_tax({type = !db.nullable<!db.decimal<7, 2>>}), wr_returned_date_sk => @web_returns::@wr_returned_date_sk({type = !db.nullable<i32>}), wr_returned_time_sk => @web_returns::@wr_returned_time_sk({type = !db.nullable<i32>}), wr_returning_addr_sk => @web_returns::@wr_returning_addr_sk({type = !db.nullable<i32>}), wr_returning_cdemo_sk => @web_returns::@wr_returning_cdemo_sk({type = !db.nullable<i32>}), wr_returning_customer_sk => @web_returns::@wr_returning_customer_sk({type = !db.nullable<i32>}), wr_returning_hdemo_sk => @web_returns::@wr_returning_hdemo_sk({type = !db.nullable<i32>}), wr_reversed_charge => @web_returns::@wr_reversed_charge({type = !db.nullable<!db.decimal<7, 2>>}), wr_web_page_sk => @web_returns::@wr_web_page_sk({type = !db.nullable<i32>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.scan  {rows = 4.200000e+01 : f64, table_identifier = "web_site", total_rows = 4.200000e+01 : f64} strategy = full columns: {web_site_id => @web_site::@web_site_id({type = !db.char<16>}), web_site_sk => @web_site::@web_site_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.scan  {pushdown = ["i_current_price not null", "i_current_price > 50", "i_current_price not null", "i_current_price not null"], rows = 6773.4375 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_item_sk => @item_u_2::@i_item_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000F00000000000000695F63757272656E745F707269636500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F00000000000000695F63757272656E745F707269636500000100000000000000000001000200040200030001000000000000000300040032000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F00000000000000695F63757272656E745F707269636500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F00000000000000695F63757272656E745F707269636500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {pushdown = ["d_date not null", "d_date >= '2000-08-22'", "d_date <= '2000-09-21'", "d_date not null", "d_date not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_2::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000323030302D30382D32320400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020003020003000000000000000000030004000A00000000000000323030302D30392D32310400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.join inner %4, %0  on [@date_dim_u_2::@d_date_sk] = [@web_sales::@ws_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7022.0089130401611 : f64}
    %6 = dbq.join inner %3, %5  on [@item_u_2::@i_item_sk] = [@web_sales::@ws_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 466.3052793815732 : f64}
    %7 = dbq.scan  {pushdown = ["p_channel_tv not null", "p_channel_tv == 'N'", "p_channel_tv not null", "p_channel_tv not null"], rows = 4.920000e+02 : f64, table_identifier = "promotion", total_rows = 5.000000e+02 : f64} strategy = full columns: {p_promo_sk => @promotion_u_2::@p_promo_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000C00000000000000705F6368616E6E656C5F747600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000705F6368616E6E656C5F747600000100000000000000000001000200000200030000000000000000000300040001000000000000004E0400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000705F6368616E6E656C5F747600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000705F6368616E6E656C5F747600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %8 = dbq.join inner %6, %7  on [@web_sales::@ws_promo_sk__notnull] = [@promotion_u_2::@p_promo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 458.84439491146804 : f64}
    %9 = dbq.join inner %2, %8  on [@web_site::@web_site_sk] = [@web_sales::@ws_web_site_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 458.84439491146804 : f64}
    %10 = dbq.join outer %9, %1  on [@web_sales::@ws_item_sk,@web_sales::@ws_order_number] = [@web_returns::@wr_item_sk,@web_returns::@wr_order_number] (%arg0: !tuples.tuple){
      tuples.return
    }  mapping: {@oj2::@wr_return_amt({type = !db.nullable<!db.decimal<7, 2>>})=[@web_returns::@wr_return_amt], @oj2::@wr_net_loss({type = !db.nullable<!db.decimal<7, 2>>})=[@web_returns::@wr_net_loss]} strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 458.84439491146804 : f64}
    %11 = dbq.map %10 computes : [@aggMap_u_2::@tmp_attr_u_19({type = !db.decimal<7, 2>}),@aggMap_u_2::@tmp_attr_u_20({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %65 = db.constant(0 : i32) : !db.decimal<7, 2>
      %66 = tuples.getcol %arg0 @oj2::@wr_return_amt : !db.nullable<!db.decimal<7, 2>>
      %67 = db.isnull %66 : <!db.decimal<7, 2>>
      %68 = db.not %67 : i1
      %69 = scf.if %68 -> (!db.decimal<7, 2>) {
        %77 = db.nullable_get_val %66 : <!db.decimal<7, 2>>
        scf.yield %77 : !db.decimal<7, 2>
      } else {
        scf.yield %65 : !db.decimal<7, 2>
      }
      %70 = tuples.getcol %arg0 @web_sales::@ws_net_profit : !db.nullable<!db.decimal<7, 2>>
      %71 = tuples.getcol %arg0 @oj2::@wr_net_loss : !db.nullable<!db.decimal<7, 2>>
      %72 = db.isnull %71 : <!db.decimal<7, 2>>
      %73 = db.not %72 : i1
      %74 = scf.if %73 -> (!db.decimal<7, 2>) {
        %77 = db.nullable_get_val %71 : <!db.decimal<7, 2>>
        scf.yield %77 : !db.decimal<7, 2>
      } else {
        scf.yield %65 : !db.decimal<7, 2>
      }
      %75 = db.as_nullable %74 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      %76 = db.sub %70 : !db.nullable<!db.decimal<7, 2>>, %75 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %69, %76 : !db.decimal<7, 2>, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 458.84439491146804 : f64}
    %12 = dbq.aggregate %11 [@web_site::@web_site_id] computes : [@tmp_attr_u_18::@sum_10({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_16::@sum_12({type = !db.decimal<7, 2>}),@tmp_attr_u_14::@sum_14({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %65 = relalg.aggrfn sum @web_sales::@ws_ext_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      %66 = relalg.aggrfn sum @aggMap_u_2::@tmp_attr_u_19 %arg0 : !db.decimal<7, 2>
      %67 = relalg.aggrfn sum @aggMap_u_2::@tmp_attr_u_20 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %65, %66, %67 : !db.nullable<!db.decimal<7, 2>>, !db.decimal<7, 2>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 458.84439491146804 : f64}
    %13 = dbq.scan  {pushdown = ["cs_sold_date_sk not null", "cs_catalog_page_sk not null", "cs_promo_sk not null", "cs_sold_date_sk not null", "cs_catalog_page_sk not null", "cs_promo_sk not null"], rows = 14232496.22265625 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_catalog_page_sk => @catalog_sales::@cs_catalog_page_sk__notnull({type = i32}), cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), cs_item_sk => @catalog_sales::@cs_item_sk({type = i32}), cs_net_profit => @catalog_sales::@cs_net_profit({type = !db.nullable<!db.decimal<7, 2>>}), cs_order_number => @catalog_sales::@cs_order_number({type = i32}), cs_promo_sk => @catalog_sales::@cs_promo_sk__notnull({type = i32}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000600000000000000FEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000120000000000000063735F636174616C6F675F706167655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000063735F70726F6D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000120000000000000063735F636174616C6F675F706167655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000063735F70726F6D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %14 = dbq.scan  {rows = 0x4135F80500000000 : f64, table_identifier = "catalog_returns", total_rows = 0x4135F80500000000 : f64} strategy = full columns: {cr_call_center_sk => @catalog_returns::@cr_call_center_sk({type = !db.nullable<i32>}), cr_catalog_page_sk => @catalog_returns::@cr_catalog_page_sk({type = !db.nullable<i32>}), cr_fee => @catalog_returns::@cr_fee({type = !db.nullable<!db.decimal<7, 2>>}), cr_item_sk => @catalog_returns::@cr_item_sk({type = i32}), cr_net_loss => @catalog_returns::@cr_net_loss({type = !db.nullable<!db.decimal<7, 2>>}), cr_order_number => @catalog_returns::@cr_order_number({type = i32}), cr_reason_sk => @catalog_returns::@cr_reason_sk({type = !db.nullable<i32>}), cr_refunded_addr_sk => @catalog_returns::@cr_refunded_addr_sk({type = !db.nullable<i32>}), cr_refunded_cash => @catalog_returns::@cr_refunded_cash({type = !db.nullable<!db.decimal<7, 2>>}), cr_refunded_cdemo_sk => @catalog_returns::@cr_refunded_cdemo_sk({type = !db.nullable<i32>}), cr_refunded_customer_sk => @catalog_returns::@cr_refunded_customer_sk({type = !db.nullable<i32>}), cr_refunded_hdemo_sk => @catalog_returns::@cr_refunded_hdemo_sk({type = !db.nullable<i32>}), cr_return_amount => @catalog_returns::@cr_return_amount({type = !db.nullable<!db.decimal<7, 2>>}), cr_return_amt_inc_tax => @catalog_returns::@cr_return_amt_inc_tax({type = !db.nullable<!db.decimal<7, 2>>}), cr_return_quantity => @catalog_returns::@cr_return_quantity({type = !db.nullable<i32>}), cr_return_ship_cost => @catalog_returns::@cr_return_ship_cost({type = !db.nullable<!db.decimal<7, 2>>}), cr_return_tax => @catalog_returns::@cr_return_tax({type = !db.nullable<!db.decimal<7, 2>>}), cr_returned_date_sk => @catalog_returns::@cr_returned_date_sk({type = !db.nullable<i32>}), cr_returned_time_sk => @catalog_returns::@cr_returned_time_sk({type = !db.nullable<i32>}), cr_returning_addr_sk => @catalog_returns::@cr_returning_addr_sk({type = !db.nullable<i32>}), cr_returning_cdemo_sk => @catalog_returns::@cr_returning_cdemo_sk({type = !db.nullable<i32>}), cr_returning_customer_sk => @catalog_returns::@cr_returning_customer_sk({type = !db.nullable<i32>}), cr_returning_hdemo_sk => @catalog_returns::@cr_returning_hdemo_sk({type = !db.nullable<i32>}), cr_reversed_charge => @catalog_returns::@cr_reversed_charge({type = !db.nullable<!db.decimal<7, 2>>}), cr_ship_mode_sk => @catalog_returns::@cr_ship_mode_sk({type = !db.nullable<i32>}), cr_store_credit => @catalog_returns::@cr_store_credit({type = !db.nullable<!db.decimal<7, 2>>}), cr_warehouse_sk => @catalog_returns::@cr_warehouse_sk({type = !db.nullable<i32>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %15 = dbq.scan  {pushdown = ["p_channel_tv not null", "p_channel_tv == 'N'", "p_channel_tv not null", "p_channel_tv not null"], rows = 4.920000e+02 : f64, table_identifier = "promotion", total_rows = 5.000000e+02 : f64} strategy = full columns: {p_promo_sk => @promotion_u_1::@p_promo_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000C00000000000000705F6368616E6E656C5F747600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000705F6368616E6E656C5F747600000100000000000000000001000200000200030000000000000000000300040001000000000000004E0400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000705F6368616E6E656C5F747600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000705F6368616E6E656C5F747600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %16 = dbq.scan  {pushdown = ["i_current_price not null", "i_current_price > 50", "i_current_price not null", "i_current_price not null"], rows = 6773.4375 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_item_sk => @item_u_1::@i_item_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000F00000000000000695F63757272656E745F707269636500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F00000000000000695F63757272656E745F707269636500000100000000000000000001000200040200030001000000000000000300040032000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F00000000000000695F63757272656E745F707269636500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F00000000000000695F63757272656E745F707269636500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %17 = dbq.scan  {pushdown = ["d_date not null", "d_date >= '2000-08-22'", "d_date <= '2000-09-21'", "d_date not null", "d_date not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_1::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000323030302D30382D32320400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020003020003000000000000000000030004000A00000000000000323030302D30392D32310400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %18 = dbq.join inner %17, %13  on [@date_dim_u_1::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 13898.922092437744 : f64}
    %19 = dbq.join inner %16, %18  on [@item_u_1::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 922.97529520094394 : f64}
    %20 = dbq.join inner %15, %19  on [@promotion_u_1::@p_promo_sk] = [@catalog_sales::@cs_promo_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 908.20769047772887 : f64}
    %21 = dbq.scan  {rows = 1.200000e+04 : f64, table_identifier = "catalog_page", total_rows = 1.200000e+04 : f64} strategy = full columns: {cp_catalog_page_id => @catalog_page::@cp_catalog_page_id({type = !db.char<16>}), cp_catalog_page_sk => @catalog_page::@cp_catalog_page_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %22 = dbq.join inner %20, %21  on [@catalog_sales::@cs_catalog_page_sk__notnull] = [@catalog_page::@cp_catalog_page_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 908.20769047772876 : f64}
    %23 = dbq.join outer %22, %14  on [@catalog_sales::@cs_item_sk,@catalog_sales::@cs_order_number] = [@catalog_returns::@cr_item_sk,@catalog_returns::@cr_order_number] (%arg0: !tuples.tuple){
      tuples.return
    }  mapping: {@oj1::@cr_return_amount({type = !db.nullable<!db.decimal<7, 2>>})=[@catalog_returns::@cr_return_amount], @oj1::@cr_net_loss({type = !db.nullable<!db.decimal<7, 2>>})=[@catalog_returns::@cr_net_loss]} strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 908.20769047772876 : f64}
    %24 = dbq.map %23 computes : [@aggMap_u_1::@tmp_attr_u_12({type = !db.decimal<7, 2>}),@aggMap_u_1::@tmp_attr_u_13({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %65 = db.constant(0 : i32) : !db.decimal<7, 2>
      %66 = tuples.getcol %arg0 @oj1::@cr_return_amount : !db.nullable<!db.decimal<7, 2>>
      %67 = db.isnull %66 : <!db.decimal<7, 2>>
      %68 = db.not %67 : i1
      %69 = scf.if %68 -> (!db.decimal<7, 2>) {
        %77 = db.nullable_get_val %66 : <!db.decimal<7, 2>>
        scf.yield %77 : !db.decimal<7, 2>
      } else {
        scf.yield %65 : !db.decimal<7, 2>
      }
      %70 = tuples.getcol %arg0 @catalog_sales::@cs_net_profit : !db.nullable<!db.decimal<7, 2>>
      %71 = tuples.getcol %arg0 @oj1::@cr_net_loss : !db.nullable<!db.decimal<7, 2>>
      %72 = db.isnull %71 : <!db.decimal<7, 2>>
      %73 = db.not %72 : i1
      %74 = scf.if %73 -> (!db.decimal<7, 2>) {
        %77 = db.nullable_get_val %71 : <!db.decimal<7, 2>>
        scf.yield %77 : !db.decimal<7, 2>
      } else {
        scf.yield %65 : !db.decimal<7, 2>
      }
      %75 = db.as_nullable %74 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      %76 = db.sub %70 : !db.nullable<!db.decimal<7, 2>>, %75 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %69, %76 : !db.decimal<7, 2>, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 908.20769047772876 : f64}
    %25 = dbq.aggregate %24 [@catalog_page::@cp_catalog_page_id] computes : [@tmp_attr_u_11::@sum_5({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_9::@sum_7({type = !db.decimal<7, 2>}),@tmp_attr_u_7::@sum_9({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %65 = relalg.aggrfn sum @catalog_sales::@cs_ext_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      %66 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_12 %arg0 : !db.decimal<7, 2>
      %67 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_13 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %65, %66, %67 : !db.nullable<!db.decimal<7, 2>>, !db.decimal<7, 2>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 908.20769047772876 : f64}
    %26 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_store_sk not null", "ss_promo_sk not null", "ss_sold_date_sk not null", "ss_store_sk not null", "ss_promo_sk not null"], rows = 26804047.288085938 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_item_sk => @store_sales::@ss_item_sk({type = i32}), ss_net_profit => @store_sales::@ss_net_profit({type = !db.nullable<!db.decimal<7, 2>>}), ss_promo_sk => @store_sales::@ss_promo_sk__notnull({type = i32}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32}), ss_store_sk => @store_sales::@ss_store_sk__notnull({type = i32}), ss_ticket_number => @store_sales::@ss_ticket_number({type = i32})} datasource: "0000FEFF00000600000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F70726F6D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F70726F6D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %27 = dbq.scan  {rows = 0x4145F01400000000 : f64, table_identifier = "store_returns", total_rows = 0x4145F01400000000 : f64} strategy = full columns: {sr_addr_sk => @store_returns::@sr_addr_sk({type = !db.nullable<i32>}), sr_cdemo_sk => @store_returns::@sr_cdemo_sk({type = !db.nullable<i32>}), sr_customer_sk => @store_returns::@sr_customer_sk({type = !db.nullable<i32>}), sr_fee => @store_returns::@sr_fee({type = !db.nullable<!db.decimal<7, 2>>}), sr_hdemo_sk => @store_returns::@sr_hdemo_sk({type = !db.nullable<i32>}), sr_item_sk => @store_returns::@sr_item_sk({type = i32}), sr_net_loss => @store_returns::@sr_net_loss({type = !db.nullable<!db.decimal<7, 2>>}), sr_reason_sk => @store_returns::@sr_reason_sk({type = !db.nullable<i32>}), sr_refunded_cash => @store_returns::@sr_refunded_cash({type = !db.nullable<!db.decimal<7, 2>>}), sr_return_amt => @store_returns::@sr_return_amt({type = !db.nullable<!db.decimal<7, 2>>}), sr_return_amt_inc_tax => @store_returns::@sr_return_amt_inc_tax({type = !db.nullable<!db.decimal<7, 2>>}), sr_return_quantity => @store_returns::@sr_return_quantity({type = !db.nullable<i32>}), sr_return_ship_cost => @store_returns::@sr_return_ship_cost({type = !db.nullable<!db.decimal<7, 2>>}), sr_return_tax => @store_returns::@sr_return_tax({type = !db.nullable<!db.decimal<7, 2>>}), sr_return_time_sk => @store_returns::@sr_return_time_sk({type = !db.nullable<i32>}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk({type = !db.nullable<i32>}), sr_reversed_charge => @store_returns::@sr_reversed_charge({type = !db.nullable<!db.decimal<7, 2>>}), sr_store_credit => @store_returns::@sr_store_credit({type = !db.nullable<!db.decimal<7, 2>>}), sr_store_sk => @store_returns::@sr_store_sk({type = !db.nullable<i32>}), sr_ticket_number => @store_returns::@sr_ticket_number({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %28 = dbq.scan  {rows = 1.020000e+02 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_store_id => @store::@s_store_id({type = !db.char<16>}), s_store_sk => @store::@s_store_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %29 = dbq.scan  {pushdown = ["p_channel_tv not null", "p_channel_tv == 'N'", "p_channel_tv not null", "p_channel_tv not null"], rows = 4.920000e+02 : f64, table_identifier = "promotion", total_rows = 5.000000e+02 : f64} strategy = full columns: {p_promo_sk => @promotion::@p_promo_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000C00000000000000705F6368616E6E656C5F747600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000705F6368616E6E656C5F747600000100000000000000000001000200000200030000000000000000000300040001000000000000004E0400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000705F6368616E6E656C5F747600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000705F6368616E6E656C5F747600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %30 = dbq.scan  {pushdown = ["i_current_price not null", "i_current_price > 50", "i_current_price not null", "i_current_price not null"], rows = 6773.4375 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_item_sk => @item::@i_item_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000F00000000000000695F63757272656E745F707269636500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F00000000000000695F63757272656E745F707269636500000100000000000000000001000200040200030001000000000000000300040032000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F00000000000000695F63757272656E745F707269636500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F00000000000000695F63757272656E745F707269636500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %31 = dbq.scan  {pushdown = ["d_date not null", "d_date >= '2000-08-22'", "d_date <= '2000-09-21'", "d_date not null", "d_date not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000323030302D30382D32320400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020003020003000000000000000000030004000A00000000000000323030302D30392D32310400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %32 = dbq.join inner %31, %26  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 26175.827429771423 : f64}
    %33 = dbq.join inner %30, %32  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1738.2385402582586 : f64}
    %34 = dbq.join inner %29, %33  on [@promotion::@p_promo_sk] = [@store_sales::@ss_promo_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1710.4267236141266 : f64}
    %35 = dbq.join inner %28, %34  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1710.4267236141266 : f64}
    %36 = dbq.join outer %35, %27  on [@store_sales::@ss_item_sk,@store_sales::@ss_ticket_number] = [@store_returns::@sr_item_sk,@store_returns::@sr_ticket_number] (%arg0: !tuples.tuple){
      tuples.return
    }  mapping: {@oj0::@sr_return_amt({type = !db.nullable<!db.decimal<7, 2>>})=[@store_returns::@sr_return_amt], @oj0::@sr_net_loss({type = !db.nullable<!db.decimal<7, 2>>})=[@store_returns::@sr_net_loss]} strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 1710.4267236141266 : f64}
    %37 = dbq.map %36 computes : [@aggMap::@tmp_attr_u_5({type = !db.decimal<7, 2>}),@aggMap::@tmp_attr_u_6({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %65 = db.constant(0 : i32) : !db.decimal<7, 2>
      %66 = tuples.getcol %arg0 @oj0::@sr_return_amt : !db.nullable<!db.decimal<7, 2>>
      %67 = db.isnull %66 : <!db.decimal<7, 2>>
      %68 = db.not %67 : i1
      %69 = scf.if %68 -> (!db.decimal<7, 2>) {
        %77 = db.nullable_get_val %66 : <!db.decimal<7, 2>>
        scf.yield %77 : !db.decimal<7, 2>
      } else {
        scf.yield %65 : !db.decimal<7, 2>
      }
      %70 = tuples.getcol %arg0 @store_sales::@ss_net_profit : !db.nullable<!db.decimal<7, 2>>
      %71 = tuples.getcol %arg0 @oj0::@sr_net_loss : !db.nullable<!db.decimal<7, 2>>
      %72 = db.isnull %71 : <!db.decimal<7, 2>>
      %73 = db.not %72 : i1
      %74 = scf.if %73 -> (!db.decimal<7, 2>) {
        %77 = db.nullable_get_val %71 : <!db.decimal<7, 2>>
        scf.yield %77 : !db.decimal<7, 2>
      } else {
        scf.yield %65 : !db.decimal<7, 2>
      }
      %75 = db.as_nullable %74 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      %76 = db.sub %70 : !db.nullable<!db.decimal<7, 2>>, %75 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %69, %76 : !db.decimal<7, 2>, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 1710.4267236141266 : f64}
    %38 = dbq.aggregate %37 [@store::@s_store_id] computes : [@tmp_attr_u_4::@sum_0({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_2::@sum_2({type = !db.decimal<7, 2>}),@tmp_attr::@sum_4({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %65 = relalg.aggrfn sum @store_sales::@ss_ext_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      %66 = relalg.aggrfn sum @aggMap::@tmp_attr_u_5 %arg0 : !db.decimal<7, 2>
      %67 = relalg.aggrfn sum @aggMap::@tmp_attr_u_6 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %65, %66, %67 : !db.nullable<!db.decimal<7, 2>>, !db.decimal<7, 2>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 1710.4267236141266 : f64}
    %39 = dbq.rename %38 renamed : [@ssr_u_5::@s_store_id({type = !db.char<16>})=[@store::@s_store_id],@ssr_u_6::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_4::@sum_0],@ssr_u_7::@sum_2({type = !db.decimal<7, 2>})=[@tmp_attr_u_2::@sum_2],@ssr_u_8::@sum_4({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr::@sum_4]] attributes {rows = 1710.4267236141266 : f64}
    %40 = dbq.map %39 computes : [@map_u_15::@tmp_attr_u_21({type = !db.char<13>}),@map_u_15::@tmp_attr_u_22({type = !db.string})] (%arg0: !tuples.tuple){
      %65 = db.constant("store channel") : !db.char<13>
      %66 = db.constant("store") : !db.string
      %67 = tuples.getcol %arg0 @ssr_u_5::@s_store_id : !db.char<16>
      %68 = db.cast %67 : !db.char<16> -> !db.string
      %69 = db.runtime_call "Concatenate"(%66, %68) : (!db.string, !db.string) -> !db.string
      tuples.return %65, %69 : !db.char<13>, !db.string
    } attributes {rows = 1710.4267236141266 : f64}
    %41 = dbq.rename %25 renamed : [@csr_u_5::@cp_catalog_page_id({type = !db.char<16>})=[@catalog_page::@cp_catalog_page_id],@csr_u_6::@sum_5({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_11::@sum_5],@csr_u_7::@sum_7({type = !db.decimal<7, 2>})=[@tmp_attr_u_9::@sum_7],@csr_u_8::@sum_9({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_7::@sum_9]] attributes {rows = 908.20769047772876 : f64}
    %42 = dbq.map %41 computes : [@map_u_19::@tmp_attr_u_23({type = !db.char<15>}),@map_u_19::@tmp_attr_u_24({type = !db.string})] (%arg0: !tuples.tuple){
      %65 = db.constant("catalog channel") : !db.char<15>
      %66 = db.constant("catalog_page") : !db.string
      %67 = tuples.getcol %arg0 @csr_u_5::@cp_catalog_page_id : !db.char<16>
      %68 = db.cast %67 : !db.char<16> -> !db.string
      %69 = db.runtime_call "Concatenate"(%66, %68) : (!db.string, !db.string) -> !db.string
      tuples.return %65, %69 : !db.char<15>, !db.string
    } attributes {rows = 908.20769047772876 : f64}
    %43 = dbq.map %40 computes : [@setMap::@set_op0({type = !db.string})] (%arg0: !tuples.tuple){
      %65 = tuples.getcol %arg0 @map_u_15::@tmp_attr_u_21 : !db.char<13>
      %66 = db.cast %65 : !db.char<13> -> !db.string
      tuples.return %66 : !db.string
    } attributes {rows = 1710.4267236141266 : f64}
    %44 = dbq.map %42 computes : [@setMap_u_1::@set_op0({type = !db.string})] (%arg0: !tuples.tuple){
      %65 = tuples.getcol %arg0 @map_u_19::@tmp_attr_u_23 : !db.char<15>
      %66 = db.cast %65 : !db.char<15> -> !db.string
      tuples.return %66 : !db.string
    } attributes {rows = 908.20769047772876 : f64}
    %45 = dbq.fence %43, %44 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %65 = relalg.union all %arg0, %arg1  mapping: {@setop::@tmp_attr_u_21({type = !db.string})=[@setMap::@set_op0,@setMap_u_1::@set_op0], @setop::@tmp_attr_u_22({type = !db.string})=[@map_u_15::@tmp_attr_u_22,@map_u_19::@tmp_attr_u_24], @setop::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})=[@ssr_u_6::@sum_0,@csr_u_6::@sum_5], @setop::@sum_2({type = !db.decimal<7, 2>})=[@ssr_u_7::@sum_2,@csr_u_7::@sum_7], @setop::@sum_4({type = !db.nullable<!db.decimal<7, 2>>})=[@ssr_u_8::@sum_4,@csr_u_8::@sum_9]}
      tuples.return %65 : !tuples.tuplestream
    } attributes {rows = 2618.6344140918554 : f64}
    %46 = dbq.rename %12 renamed : [@wsr_u_5::@web_site_id({type = !db.char<16>})=[@web_site::@web_site_id],@wsr_u_6::@sum_10({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_18::@sum_10],@wsr_u_7::@sum_12({type = !db.decimal<7, 2>})=[@tmp_attr_u_16::@sum_12],@wsr_u_8::@sum_14({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_14::@sum_14]] attributes {rows = 458.84439491146804 : f64}
    %47 = dbq.map %46 computes : [@map_u_23::@tmp_attr_u_25({type = !db.char<11>}),@map_u_23::@tmp_attr_u_26({type = !db.string})] (%arg0: !tuples.tuple){
      %65 = db.constant("web channel") : !db.char<11>
      %66 = db.constant("web_site") : !db.string
      %67 = tuples.getcol %arg0 @wsr_u_5::@web_site_id : !db.char<16>
      %68 = db.cast %67 : !db.char<16> -> !db.string
      %69 = db.runtime_call "Concatenate"(%66, %68) : (!db.string, !db.string) -> !db.string
      tuples.return %65, %69 : !db.char<11>, !db.string
    } attributes {rows = 458.84439491146804 : f64}
    %48 = dbq.map %47 computes : [@setMap_u_3::@set_op0({type = !db.string})] (%arg0: !tuples.tuple){
      %65 = tuples.getcol %arg0 @map_u_23::@tmp_attr_u_25 : !db.char<11>
      %66 = db.cast %65 : !db.char<11> -> !db.string
      tuples.return %66 : !db.string
    } attributes {rows = 458.84439491146804 : f64}
    %49 = dbq.fence %45, %48 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %65 = relalg.union all %arg0, %arg1  mapping: {@setop_u_1::@tmp_attr_u_21({type = !db.string})=[@setop::@tmp_attr_u_21,@setMap_u_3::@set_op0], @setop_u_1::@tmp_attr_u_22({type = !db.string})=[@setop::@tmp_attr_u_22,@map_u_23::@tmp_attr_u_26], @setop_u_1::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})=[@setop::@sum_0,@wsr_u_6::@sum_10], @setop_u_1::@sum_2({type = !db.decimal<7, 2>})=[@setop::@sum_2,@wsr_u_7::@sum_12], @setop_u_1::@sum_4({type = !db.nullable<!db.decimal<7, 2>>})=[@setop::@sum_4,@wsr_u_8::@sum_14]}
      tuples.return %65 : !tuples.tuplestream
    } attributes {rows = 3077.4788090033235 : f64}
    %50 = dbq.aggregate %49 [@setop_u_1::@tmp_attr_u_21,@setop_u_1::@tmp_attr_u_22] computes : [@groupingSetAgg_0::@sum_21({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_0::@sum_22({type = !db.decimal<7, 2>}),@groupingSetAgg_0::@sum_23({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %65 = relalg.aggrfn sum @setop_u_1::@sum_0 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %66 = relalg.aggrfn sum @setop_u_1::@sum_2 %arg0 : !db.decimal<7, 2>
      %67 = relalg.aggrfn sum @setop_u_1::@sum_4 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %65, %66, %67 : !db.nullable<!db.decimal<7, 2>>, !db.decimal<7, 2>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 3077.4788090033235 : f64}
    %51:2 = dbq.tmp %50 [@groupingSetAgg_0::@sum_22,@setop_u_1::@tmp_attr_u_21,@groupingSetAgg_0::@sum_21,@setop_u_1::@tmp_attr_u_22,@groupingSetAgg_0::@sum_23] -> !tuples.tuplestream, !tuples.tuplestream
    %52 = dbq.map %51#1 computes : [@groupingSetMapToNull_0::@tmp_0({type = !db.nullable<!db.string>}),@groupingSetMapToNull_0::@tmp_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %65 = tuples.getcol %arg0 @setop_u_1::@tmp_attr_u_21 : !db.string
      %66 = db.as_nullable %65 : !db.string -> <!db.string>
      %67 = tuples.getcol %arg0 @setop_u_1::@tmp_attr_u_22 : !db.string
      %68 = db.as_nullable %67 : !db.string -> <!db.string>
      tuples.return %66, %68 : !db.nullable<!db.string>, !db.nullable<!db.string>
    } attributes {rows = 3077.4788090033235 : f64}
    %53 = dbq.map %52 computes : [@aggMap_u_6::@intval0({type = i64})] (%arg0: !tuples.tuple){
      %c0_i64 = arith.constant 0 : i64
      tuples.return %c0_i64 : i64
    } attributes {rows = 3077.4788090033235 : f64}
    %54 = dbq.aggregate %51#0 [@setop_u_1::@tmp_attr_u_21] computes : [@groupingSetAgg_1::@sum_21({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_1::@sum_22({type = !db.decimal<7, 2>}),@groupingSetAgg_1::@sum_23({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %65 = relalg.aggrfn sum @groupingSetAgg_0::@sum_21 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %66 = relalg.aggrfn sum @groupingSetAgg_0::@sum_22 %arg0 : !db.decimal<7, 2>
      %67 = relalg.aggrfn sum @groupingSetAgg_0::@sum_23 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %65, %66, %67 : !db.nullable<!db.decimal<7, 2>>, !db.decimal<7, 2>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 3077.4788090033235 : f64}
    %55:2 = dbq.tmp %54 [@groupingSetAgg_1::@sum_21,@groupingSetAgg_1::@sum_22,@setop_u_1::@tmp_attr_u_21,@groupingSetAgg_1::@sum_23] -> !tuples.tuplestream, !tuples.tuplestream
    %56 = dbq.map %55#1 computes : [@groupingSet_1::@tmp_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %65 = db.null : <!db.string>
      tuples.return %65 : !db.nullable<!db.string>
    } attributes {rows = 3077.4788090033235 : f64}
    %57 = dbq.map %56 computes : [@groupingSetMapToNull_1::@tmp_0({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %65 = tuples.getcol %arg0 @setop_u_1::@tmp_attr_u_21 : !db.string
      %66 = db.as_nullable %65 : !db.string -> <!db.string>
      tuples.return %66 : !db.nullable<!db.string>
    } attributes {rows = 3077.4788090033235 : f64}
    %58 = dbq.map %57 computes : [@aggMap_u_6::@intval2({type = i64})] (%arg0: !tuples.tuple){
      %c2_i64 = arith.constant 2 : i64
      tuples.return %c2_i64 : i64
    } attributes {rows = 3077.4788090033235 : f64}
    %59 = dbq.aggregate %55#0 [] computes : [@groupingSetAgg_2::@sum_21({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_2::@sum_22({type = !db.decimal<7, 2>}),@groupingSetAgg_2::@sum_23({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %65 = relalg.aggrfn sum @groupingSetAgg_1::@sum_21 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %66 = relalg.aggrfn sum @groupingSetAgg_1::@sum_22 %arg0 : !db.decimal<7, 2>
      %67 = relalg.aggrfn sum @groupingSetAgg_1::@sum_23 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %65, %66, %67 : !db.nullable<!db.decimal<7, 2>>, !db.decimal<7, 2>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %60 = dbq.map %59 computes : [@groupingSet_2::@tmp_0({type = !db.nullable<!db.string>}),@groupingSet_2::@tmp_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %65 = db.null : <!db.string>
      tuples.return %65, %65 : !db.nullable<!db.string>, !db.nullable<!db.string>
    } attributes {rows = 1.000000e+00 : f64}
    %61 = dbq.map %60 computes : [@aggMap_u_6::@intval3({type = i64})] (%arg0: !tuples.tuple){
      %c3_i64 = arith.constant 3 : i64
      tuples.return %c3_i64 : i64
    } attributes {rows = 1.000000e+00 : f64}
    %62 = dbq.fence %53, %58 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %65 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion1::@tmp_0({type = !db.nullable<!db.string>})=[@groupingSetMapToNull_0::@tmp_0,@groupingSetMapToNull_1::@tmp_0], @rollupUnion1::@tmp_1({type = !db.nullable<!db.string>})=[@groupingSetMapToNull_0::@tmp_1,@groupingSet_1::@tmp_1], @rollupUnion1::@sum_21({type = !db.nullable<!db.decimal<7, 2>>})=[@groupingSetAgg_0::@sum_21,@groupingSetAgg_1::@sum_21], @rollupUnion1::@sum_22({type = !db.decimal<7, 2>})=[@groupingSetAgg_0::@sum_22,@groupingSetAgg_1::@sum_22], @rollupUnion1::@sum_23({type = !db.nullable<!db.decimal<7, 2>>})=[@groupingSetAgg_0::@sum_23,@groupingSetAgg_1::@sum_23], @rollupUnion1::@intval0({type = i64})=[@aggMap_u_6::@intval0,@aggMap_u_6::@intval2]}
      tuples.return %65 : !tuples.tuplestream
    } attributes {rows = 6154.957618006647 : f64}
    %63 = dbq.fence %62, %61 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %65 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_12::@tmp_0({type = !db.nullable<!db.string>})=[@rollupUnion1::@tmp_0,@groupingSet_2::@tmp_0], @rollupUnion_u_12::@tmp_1({type = !db.nullable<!db.string>})=[@rollupUnion1::@tmp_1,@groupingSet_2::@tmp_1], @rollupUnion_u_12::@sum_21({type = !db.nullable<!db.decimal<7, 2>>})=[@rollupUnion1::@sum_21,@groupingSetAgg_2::@sum_21], @rollupUnion_u_12::@sum_22({type = !db.decimal<7, 2>})=[@rollupUnion1::@sum_22,@groupingSetAgg_2::@sum_22], @rollupUnion_u_12::@sum_23({type = !db.nullable<!db.decimal<7, 2>>})=[@rollupUnion1::@sum_23,@groupingSetAgg_2::@sum_23], @rollupUnion_u_12::@intval0({type = i64})=[@rollupUnion1::@intval0,@aggMap_u_6::@intval3]}
      tuples.return %65 : !tuples.tuplestream
    } attributes {rows = 6155.957618006647 : f64}
    %64 = dbq.topk 100 %63 [(@rollupUnion_u_12::@tmp_0,asc),(@rollupUnion_u_12::@tmp_1,asc)] strategy = heap
    dbq.result %64 [@rollupUnion_u_12::@tmp_0,@rollupUnion_u_12::@tmp_1,@rollupUnion_u_12::@sum_21,@rollupUnion_u_12::@sum_22,@rollupUnion_u_12::@sum_23] => ["channel", "id", "sales", "returns", "profit"] : !subop.local_table<[tmp_0$0 : !db.nullable<!db.string>, tmp_1$0 : !db.nullable<!db.string>, sum_21$0 : !db.nullable<!db.decimal<7, 2>>, sum_22$0 : !db.decimal<7, 2>, sum_23$0 : !db.nullable<!db.decimal<7, 2>>], ["channel", "id", "sales", "returns", "profit"]> {result_id = 0 : i32}
    return
  }
}

