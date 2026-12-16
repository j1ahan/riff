module {
  dbq.table @catalog_returns {columns = {cr_call_center_sk = !db.nullable<i32>, cr_catalog_page_sk = !db.nullable<i32>, cr_fee = !db.nullable<!db.decimal<7, 2>>, cr_item_sk = i32, cr_net_loss = !db.nullable<!db.decimal<7, 2>>, cr_order_number = i32, cr_reason_sk = !db.nullable<i32>, cr_refunded_addr_sk = !db.nullable<i32>, cr_refunded_cash = !db.nullable<!db.decimal<7, 2>>, cr_refunded_cdemo_sk = !db.nullable<i32>, cr_refunded_customer_sk = !db.nullable<i32>, cr_refunded_hdemo_sk = !db.nullable<i32>, cr_return_amount = !db.nullable<!db.decimal<7, 2>>, cr_return_amt_inc_tax = !db.nullable<!db.decimal<7, 2>>, cr_return_quantity = !db.nullable<i32>, cr_return_ship_cost = !db.nullable<!db.decimal<7, 2>>, cr_return_tax = !db.nullable<!db.decimal<7, 2>>, cr_returned_date_sk = !db.nullable<i32>, cr_returned_time_sk = !db.nullable<i32>, cr_returning_addr_sk = !db.nullable<i32>, cr_returning_cdemo_sk = !db.nullable<i32>, cr_returning_customer_sk = !db.nullable<i32>, cr_returning_hdemo_sk = !db.nullable<i32>, cr_reversed_charge = !db.nullable<!db.decimal<7, 2>>, cr_ship_mode_sk = !db.nullable<i32>, cr_store_credit = !db.nullable<!db.decimal<7, 2>>, cr_warehouse_sk = !db.nullable<i32>}}
  dbq.table @catalog_sales {columns = {cs_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, cs_item_sk = i32, cs_order_number = i32, cs_quantity = !db.nullable<i32>, cs_sold_date_sk = i32}}
  dbq.table @date_dim {columns = {d_date_sk = i32, d_year = i32}}
  dbq.table @item {columns = {i_brand_id = i32, i_category_id = i32, i_class_id = i32, i_item_sk = i32, i_manufact_id = i32}}
  dbq.table @store_returns {columns = {sr_addr_sk = !db.nullable<i32>, sr_cdemo_sk = !db.nullable<i32>, sr_customer_sk = !db.nullable<i32>, sr_fee = !db.nullable<!db.decimal<7, 2>>, sr_hdemo_sk = !db.nullable<i32>, sr_item_sk = i32, sr_net_loss = !db.nullable<!db.decimal<7, 2>>, sr_reason_sk = !db.nullable<i32>, sr_refunded_cash = !db.nullable<!db.decimal<7, 2>>, sr_return_amt = !db.nullable<!db.decimal<7, 2>>, sr_return_amt_inc_tax = !db.nullable<!db.decimal<7, 2>>, sr_return_quantity = !db.nullable<i32>, sr_return_ship_cost = !db.nullable<!db.decimal<7, 2>>, sr_return_tax = !db.nullable<!db.decimal<7, 2>>, sr_return_time_sk = !db.nullable<i32>, sr_returned_date_sk = !db.nullable<i32>, sr_reversed_charge = !db.nullable<!db.decimal<7, 2>>, sr_store_credit = !db.nullable<!db.decimal<7, 2>>, sr_store_sk = !db.nullable<i32>, sr_ticket_number = i32}}
  dbq.table @store_sales {columns = {ss_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, ss_item_sk = i32, ss_quantity = !db.nullable<i32>, ss_sold_date_sk = i32, ss_ticket_number = i32}}
  dbq.table @web_returns {columns = {wr_account_credit = !db.nullable<!db.decimal<7, 2>>, wr_fee = !db.nullable<!db.decimal<7, 2>>, wr_item_sk = i32, wr_net_loss = !db.nullable<!db.decimal<7, 2>>, wr_order_number = i32, wr_reason_sk = !db.nullable<i32>, wr_refunded_addr_sk = !db.nullable<i32>, wr_refunded_cash = !db.nullable<!db.decimal<7, 2>>, wr_refunded_cdemo_sk = !db.nullable<i32>, wr_refunded_customer_sk = !db.nullable<i32>, wr_refunded_hdemo_sk = !db.nullable<i32>, wr_return_amt = !db.nullable<!db.decimal<7, 2>>, wr_return_amt_inc_tax = !db.nullable<!db.decimal<7, 2>>, wr_return_quantity = !db.nullable<i32>, wr_return_ship_cost = !db.nullable<!db.decimal<7, 2>>, wr_return_tax = !db.nullable<!db.decimal<7, 2>>, wr_returned_date_sk = !db.nullable<i32>, wr_returned_time_sk = !db.nullable<i32>, wr_returning_addr_sk = !db.nullable<i32>, wr_returning_cdemo_sk = !db.nullable<i32>, wr_returning_customer_sk = !db.nullable<i32>, wr_returning_hdemo_sk = !db.nullable<i32>, wr_reversed_charge = !db.nullable<!db.decimal<7, 2>>, wr_web_page_sk = !db.nullable<i32>}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, ws_item_sk = i32, ws_order_number = i32, ws_quantity = !db.nullable<i32>, ws_sold_date_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["cs_sold_date_sk not null"], rows = 14330942.342773438 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), cs_item_sk => @catalog_sales::@cs_item_sk({type = i32}), cs_order_number => @catalog_sales::@cs_order_number({type = i32}), cs_quantity => @catalog_sales::@cs_quantity({type = !db.nullable<i32>}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000100000000000000FEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["i_category not null", "i_category == 'Home'", "i_brand_id not null", "i_manufact_id not null", "i_category_id not null", "i_class_id not null", "i_class_id not null", "i_category_id not null", "i_manufact_id not null"], rows = 9960.9375 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_brand_id => @item::@i_brand_id__notnull({type = i32}), i_category_id => @item::@i_category_id__notnull({type = i32}), i_class_id => @item::@i_class_id__notnull({type = i32}), i_item_sk => @item::@i_item_sk({type = i32}), i_manufact_id => @item::@i_manufact_id__notnull({type = i32})} datasource: "0000FEFF00000900000000000000FEFF00000A00000000000000695F63617465676F727900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F63617465676F72790000010000000000000000000100020000020003000000000000000000030004000400000000000000486F6D650400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F6272616E645F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F6D616E75666163745F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F63617465676F72795F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F636C6173735F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F636C6173735F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F63617465676F72795F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F6D616E75666163745F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.join inner %1, %0  on [@item::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1399506.0881614685 : f64}
    %3 = dbq.scan  {pushdown = ["d_year not null", "d_year not null"], rows = 7.304900e+04 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32}), d_year => @date_dim::@d_year__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.join inner %3, %2  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1399506.0881614685 : f64}
    %5 = dbq.scan  {rows = 0x4135F80500000000 : f64, table_identifier = "catalog_returns", total_rows = 0x4135F80500000000 : f64} strategy = full columns: {cr_call_center_sk => @catalog_returns::@cr_call_center_sk({type = !db.nullable<i32>}), cr_catalog_page_sk => @catalog_returns::@cr_catalog_page_sk({type = !db.nullable<i32>}), cr_fee => @catalog_returns::@cr_fee({type = !db.nullable<!db.decimal<7, 2>>}), cr_item_sk => @catalog_returns::@cr_item_sk({type = i32}), cr_net_loss => @catalog_returns::@cr_net_loss({type = !db.nullable<!db.decimal<7, 2>>}), cr_order_number => @catalog_returns::@cr_order_number({type = i32}), cr_reason_sk => @catalog_returns::@cr_reason_sk({type = !db.nullable<i32>}), cr_refunded_addr_sk => @catalog_returns::@cr_refunded_addr_sk({type = !db.nullable<i32>}), cr_refunded_cash => @catalog_returns::@cr_refunded_cash({type = !db.nullable<!db.decimal<7, 2>>}), cr_refunded_cdemo_sk => @catalog_returns::@cr_refunded_cdemo_sk({type = !db.nullable<i32>}), cr_refunded_customer_sk => @catalog_returns::@cr_refunded_customer_sk({type = !db.nullable<i32>}), cr_refunded_hdemo_sk => @catalog_returns::@cr_refunded_hdemo_sk({type = !db.nullable<i32>}), cr_return_amount => @catalog_returns::@cr_return_amount({type = !db.nullable<!db.decimal<7, 2>>}), cr_return_amt_inc_tax => @catalog_returns::@cr_return_amt_inc_tax({type = !db.nullable<!db.decimal<7, 2>>}), cr_return_quantity => @catalog_returns::@cr_return_quantity({type = !db.nullable<i32>}), cr_return_ship_cost => @catalog_returns::@cr_return_ship_cost({type = !db.nullable<!db.decimal<7, 2>>}), cr_return_tax => @catalog_returns::@cr_return_tax({type = !db.nullable<!db.decimal<7, 2>>}), cr_returned_date_sk => @catalog_returns::@cr_returned_date_sk({type = !db.nullable<i32>}), cr_returned_time_sk => @catalog_returns::@cr_returned_time_sk({type = !db.nullable<i32>}), cr_returning_addr_sk => @catalog_returns::@cr_returning_addr_sk({type = !db.nullable<i32>}), cr_returning_cdemo_sk => @catalog_returns::@cr_returning_cdemo_sk({type = !db.nullable<i32>}), cr_returning_customer_sk => @catalog_returns::@cr_returning_customer_sk({type = !db.nullable<i32>}), cr_returning_hdemo_sk => @catalog_returns::@cr_returning_hdemo_sk({type = !db.nullable<i32>}), cr_reversed_charge => @catalog_returns::@cr_reversed_charge({type = !db.nullable<!db.decimal<7, 2>>}), cr_ship_mode_sk => @catalog_returns::@cr_ship_mode_sk({type = !db.nullable<i32>}), cr_store_credit => @catalog_returns::@cr_store_credit({type = !db.nullable<!db.decimal<7, 2>>}), cr_warehouse_sk => @catalog_returns::@cr_warehouse_sk({type = !db.nullable<i32>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %6 = dbq.join outer %4, %5  on [@catalog_sales::@cs_order_number,@catalog_sales::@cs_item_sk] = [@catalog_returns::@cr_order_number,@catalog_returns::@cr_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  mapping: {@oj0::@cr_return_quantity({type = !db.nullable<i32>})=[@catalog_returns::@cr_return_quantity], @oj0::@cr_return_amount({type = !db.nullable<!db.decimal<7, 2>>})=[@catalog_returns::@cr_return_amount]} strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 1399506.0881614685 : f64}
    %7 = dbq.map %6 computes : [@map_u_3::@tmp_attr_u_1({type = !db.nullable<i32>}),@map_u_3::@tmp_attr_u_3({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %41 = db.constant("0.0") : !db.decimal<7, 2>
      %42 = db.constant(0 : i32) : i32
      %43 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
      %44 = tuples.getcol %arg0 @oj0::@cr_return_quantity : !db.nullable<i32>
      %45 = db.isnull %44 : <i32>
      %46 = db.not %45 : i1
      %47 = scf.if %46 -> (i32) {
        %57 = db.nullable_get_val %44 : <i32>
        scf.yield %57 : i32
      } else {
        scf.yield %42 : i32
      }
      %48 = db.as_nullable %47 : i32 -> <i32>
      %49 = db.sub %43 : !db.nullable<i32>, %48 : !db.nullable<i32>
      %50 = tuples.getcol %arg0 @catalog_sales::@cs_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
      %51 = tuples.getcol %arg0 @oj0::@cr_return_amount : !db.nullable<!db.decimal<7, 2>>
      %52 = db.isnull %51 : <!db.decimal<7, 2>>
      %53 = db.not %52 : i1
      %54 = scf.if %53 -> (!db.decimal<7, 2>) {
        %57 = db.nullable_get_val %51 : <!db.decimal<7, 2>>
        scf.yield %57 : !db.decimal<7, 2>
      } else {
        scf.yield %41 : !db.decimal<7, 2>
      }
      %55 = db.as_nullable %54 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      %56 = db.sub %50 : !db.nullable<!db.decimal<7, 2>>, %55 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %49, %56 : !db.nullable<i32>, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 1399506.0881614685 : f64}
    %8 = dbq.scan  {pushdown = ["ss_sold_date_sk not null"], rows = 27732204.224609375 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_item_sk => @store_sales::@ss_item_sk({type = i32}), ss_quantity => @store_sales::@ss_quantity({type = !db.nullable<i32>}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32}), ss_ticket_number => @store_sales::@ss_ticket_number({type = i32})} datasource: "0000FEFF00000100000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %9 = dbq.scan  {pushdown = ["i_category not null", "i_category == 'Home'", "i_brand_id not null", "i_manufact_id not null", "i_category_id not null", "i_class_id not null", "i_class_id not null", "i_category_id not null", "i_manufact_id not null"], rows = 9960.9375 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_brand_id => @item_u_1::@i_brand_id__notnull({type = i32}), i_category_id => @item_u_1::@i_category_id__notnull({type = i32}), i_class_id => @item_u_1::@i_class_id__notnull({type = i32}), i_item_sk => @item_u_1::@i_item_sk({type = i32}), i_manufact_id => @item_u_1::@i_manufact_id__notnull({type = i32})} datasource: "0000FEFF00000900000000000000FEFF00000A00000000000000695F63617465676F727900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F63617465676F72790000010000000000000000000100020000020003000000000000000000030004000400000000000000486F6D650400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F6272616E645F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F6D616E75666163745F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F63617465676F72795F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F636C6173735F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F636C6173735F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F63617465676F72795F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F6D616E75666163745F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %10 = dbq.join inner %9, %8  on [@item_u_1::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2708223.0688095093 : f64}
    %11 = dbq.scan  {pushdown = ["d_year not null", "d_year not null"], rows = 7.304900e+04 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_1::@d_date_sk({type = i32}), d_year => @date_dim_u_1::@d_year__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %12 = dbq.join inner %11, %10  on [@date_dim_u_1::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2708223.0688095093 : f64}
    %13 = dbq.scan  {rows = 0x4145F01400000000 : f64, table_identifier = "store_returns", total_rows = 0x4145F01400000000 : f64} strategy = full columns: {sr_addr_sk => @store_returns::@sr_addr_sk({type = !db.nullable<i32>}), sr_cdemo_sk => @store_returns::@sr_cdemo_sk({type = !db.nullable<i32>}), sr_customer_sk => @store_returns::@sr_customer_sk({type = !db.nullable<i32>}), sr_fee => @store_returns::@sr_fee({type = !db.nullable<!db.decimal<7, 2>>}), sr_hdemo_sk => @store_returns::@sr_hdemo_sk({type = !db.nullable<i32>}), sr_item_sk => @store_returns::@sr_item_sk({type = i32}), sr_net_loss => @store_returns::@sr_net_loss({type = !db.nullable<!db.decimal<7, 2>>}), sr_reason_sk => @store_returns::@sr_reason_sk({type = !db.nullable<i32>}), sr_refunded_cash => @store_returns::@sr_refunded_cash({type = !db.nullable<!db.decimal<7, 2>>}), sr_return_amt => @store_returns::@sr_return_amt({type = !db.nullable<!db.decimal<7, 2>>}), sr_return_amt_inc_tax => @store_returns::@sr_return_amt_inc_tax({type = !db.nullable<!db.decimal<7, 2>>}), sr_return_quantity => @store_returns::@sr_return_quantity({type = !db.nullable<i32>}), sr_return_ship_cost => @store_returns::@sr_return_ship_cost({type = !db.nullable<!db.decimal<7, 2>>}), sr_return_tax => @store_returns::@sr_return_tax({type = !db.nullable<!db.decimal<7, 2>>}), sr_return_time_sk => @store_returns::@sr_return_time_sk({type = !db.nullable<i32>}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk({type = !db.nullable<i32>}), sr_reversed_charge => @store_returns::@sr_reversed_charge({type = !db.nullable<!db.decimal<7, 2>>}), sr_store_credit => @store_returns::@sr_store_credit({type = !db.nullable<!db.decimal<7, 2>>}), sr_store_sk => @store_returns::@sr_store_sk({type = !db.nullable<i32>}), sr_ticket_number => @store_returns::@sr_ticket_number({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %14 = dbq.join outer %12, %13  on [@store_sales::@ss_ticket_number,@store_sales::@ss_item_sk] = [@store_returns::@sr_ticket_number,@store_returns::@sr_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  mapping: {@oj1::@sr_return_quantity({type = !db.nullable<i32>})=[@store_returns::@sr_return_quantity], @oj1::@sr_return_amt({type = !db.nullable<!db.decimal<7, 2>>})=[@store_returns::@sr_return_amt]} strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 2708223.0688095093 : f64}
    %15 = dbq.map %14 computes : [@map_u_7::@tmp_attr_u_5({type = !db.nullable<i32>}),@map_u_7::@tmp_attr_u_7({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %41 = db.constant("0.0") : !db.decimal<7, 2>
      %42 = db.constant(0 : i32) : i32
      %43 = tuples.getcol %arg0 @store_sales::@ss_quantity : !db.nullable<i32>
      %44 = tuples.getcol %arg0 @oj1::@sr_return_quantity : !db.nullable<i32>
      %45 = db.isnull %44 : <i32>
      %46 = db.not %45 : i1
      %47 = scf.if %46 -> (i32) {
        %57 = db.nullable_get_val %44 : <i32>
        scf.yield %57 : i32
      } else {
        scf.yield %42 : i32
      }
      %48 = db.as_nullable %47 : i32 -> <i32>
      %49 = db.sub %43 : !db.nullable<i32>, %48 : !db.nullable<i32>
      %50 = tuples.getcol %arg0 @store_sales::@ss_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
      %51 = tuples.getcol %arg0 @oj1::@sr_return_amt : !db.nullable<!db.decimal<7, 2>>
      %52 = db.isnull %51 : <!db.decimal<7, 2>>
      %53 = db.not %52 : i1
      %54 = scf.if %53 -> (!db.decimal<7, 2>) {
        %57 = db.nullable_get_val %51 : <!db.decimal<7, 2>>
        scf.yield %57 : !db.decimal<7, 2>
      } else {
        scf.yield %41 : !db.decimal<7, 2>
      }
      %55 = db.as_nullable %54 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      %56 = db.sub %50 : !db.nullable<!db.decimal<7, 2>>, %55 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %49, %56 : !db.nullable<i32>, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 2708223.0688095093 : f64}
    %16 = dbq.map %7 computes : [@item::@i_brand_id({type = !db.nullable<i32>}),@item::@i_manufact_id({type = !db.nullable<i32>}),@item::@i_class_id({type = !db.nullable<i32>}),@item::@i_category_id({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %41 = tuples.getcol %arg0 @item::@i_brand_id__notnull : i32
      %42 = db.as_nullable %41 : i32 -> <i32>
      %43 = tuples.getcol %arg0 @item::@i_manufact_id__notnull : i32
      %44 = db.as_nullable %43 : i32 -> <i32>
      %45 = tuples.getcol %arg0 @item::@i_class_id__notnull : i32
      %46 = db.as_nullable %45 : i32 -> <i32>
      %47 = tuples.getcol %arg0 @item::@i_category_id__notnull : i32
      %48 = db.as_nullable %47 : i32 -> <i32>
      tuples.return %42, %44, %46, %48 : !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>
    }
    %17 = dbq.map %16 computes : [@date_dim::@d_year({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %41 = tuples.getcol %arg0 @date_dim::@d_year__notnull : i32
      %42 = db.as_nullable %41 : i32 -> <i32>
      tuples.return %42 : !db.nullable<i32>
    }
    %18 = dbq.map %15 computes : [@item_u_1::@i_category_id({type = !db.nullable<i32>}),@item_u_1::@i_brand_id({type = !db.nullable<i32>}),@item_u_1::@i_class_id({type = !db.nullable<i32>}),@item_u_1::@i_manufact_id({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %41 = tuples.getcol %arg0 @item_u_1::@i_category_id__notnull : i32
      %42 = db.as_nullable %41 : i32 -> <i32>
      %43 = tuples.getcol %arg0 @item_u_1::@i_brand_id__notnull : i32
      %44 = db.as_nullable %43 : i32 -> <i32>
      %45 = tuples.getcol %arg0 @item_u_1::@i_class_id__notnull : i32
      %46 = db.as_nullable %45 : i32 -> <i32>
      %47 = tuples.getcol %arg0 @item_u_1::@i_manufact_id__notnull : i32
      %48 = db.as_nullable %47 : i32 -> <i32>
      tuples.return %42, %44, %46, %48 : !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>
    }
    %19 = dbq.map %18 computes : [@date_dim_u_1::@d_year({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %41 = tuples.getcol %arg0 @date_dim_u_1::@d_year__notnull : i32
      %42 = db.as_nullable %41 : i32 -> <i32>
      tuples.return %42 : !db.nullable<i32>
    }
    %20 = dbq.fence %17, %19 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %41 = relalg.union distinct %arg0, %arg1  mapping: {@setop::@d_year({type = !db.nullable<i32>})=[@date_dim::@d_year,@date_dim_u_1::@d_year], @setop::@i_brand_id({type = !db.nullable<i32>})=[@item::@i_brand_id,@item_u_1::@i_brand_id], @setop::@i_class_id({type = !db.nullable<i32>})=[@item::@i_class_id,@item_u_1::@i_class_id], @setop::@i_category_id({type = !db.nullable<i32>})=[@item::@i_category_id,@item_u_1::@i_category_id], @setop::@i_manufact_id({type = !db.nullable<i32>})=[@item::@i_manufact_id,@item_u_1::@i_manufact_id], @setop::@tmp_attr_u_1({type = !db.nullable<i32>})=[@map_u_3::@tmp_attr_u_1,@map_u_7::@tmp_attr_u_5], @setop::@tmp_attr_u_3({type = !db.nullable<!db.decimal<7, 2>>})=[@map_u_3::@tmp_attr_u_3,@map_u_7::@tmp_attr_u_7]}
      tuples.return %41 : !tuples.tuplestream
    } attributes {rows = 4107729.1569709778 : f64}
    %21 = dbq.scan  {pushdown = ["ws_sold_date_sk not null"], rows = 0x415B74DF80000000 : f64, table_identifier = "web_sales", total_rows = 0x415B74DF80000000 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ws_item_sk => @web_sales::@ws_item_sk({type = i32}), ws_order_number => @web_sales::@ws_order_number({type = i32}), ws_quantity => @web_sales::@ws_quantity({type = !db.nullable<i32>}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000100000000000000FEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %22 = dbq.scan  {pushdown = ["i_category not null", "i_category == 'Home'", "i_brand_id not null", "i_manufact_id not null", "i_category_id not null", "i_class_id not null", "i_class_id not null", "i_category_id not null", "i_manufact_id not null"], rows = 9960.9375 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_brand_id => @item_u_2::@i_brand_id__notnull({type = i32}), i_category_id => @item_u_2::@i_category_id__notnull({type = i32}), i_class_id => @item_u_2::@i_class_id__notnull({type = i32}), i_item_sk => @item_u_2::@i_item_sk({type = i32}), i_manufact_id => @item_u_2::@i_manufact_id__notnull({type = i32})} datasource: "0000FEFF00000900000000000000FEFF00000A00000000000000695F63617465676F727900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F63617465676F72790000010000000000000000000100020000020003000000000000000000030004000400000000000000486F6D650400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F6272616E645F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F6D616E75666163745F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F63617465676F72795F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F636C6173735F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F636C6173735F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F63617465676F72795F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F6D616E75666163745F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %23 = dbq.join inner %22, %21  on [@item_u_2::@i_item_sk] = [@web_sales::@ws_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 702887.3046875 : f64}
    %24 = dbq.scan  {pushdown = ["d_year not null", "d_year not null"], rows = 7.304900e+04 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_2::@d_date_sk({type = i32}), d_year => @date_dim_u_2::@d_year__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %25 = dbq.join inner %24, %23  on [@date_dim_u_2::@d_date_sk] = [@web_sales::@ws_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 702887.3046875 : f64}
    %26 = dbq.scan  {rows = 7.192170e+05 : f64, table_identifier = "web_returns", total_rows = 7.192170e+05 : f64} strategy = full columns: {wr_account_credit => @web_returns::@wr_account_credit({type = !db.nullable<!db.decimal<7, 2>>}), wr_fee => @web_returns::@wr_fee({type = !db.nullable<!db.decimal<7, 2>>}), wr_item_sk => @web_returns::@wr_item_sk({type = i32}), wr_net_loss => @web_returns::@wr_net_loss({type = !db.nullable<!db.decimal<7, 2>>}), wr_order_number => @web_returns::@wr_order_number({type = i32}), wr_reason_sk => @web_returns::@wr_reason_sk({type = !db.nullable<i32>}), wr_refunded_addr_sk => @web_returns::@wr_refunded_addr_sk({type = !db.nullable<i32>}), wr_refunded_cash => @web_returns::@wr_refunded_cash({type = !db.nullable<!db.decimal<7, 2>>}), wr_refunded_cdemo_sk => @web_returns::@wr_refunded_cdemo_sk({type = !db.nullable<i32>}), wr_refunded_customer_sk => @web_returns::@wr_refunded_customer_sk({type = !db.nullable<i32>}), wr_refunded_hdemo_sk => @web_returns::@wr_refunded_hdemo_sk({type = !db.nullable<i32>}), wr_return_amt => @web_returns::@wr_return_amt({type = !db.nullable<!db.decimal<7, 2>>}), wr_return_amt_inc_tax => @web_returns::@wr_return_amt_inc_tax({type = !db.nullable<!db.decimal<7, 2>>}), wr_return_quantity => @web_returns::@wr_return_quantity({type = !db.nullable<i32>}), wr_return_ship_cost => @web_returns::@wr_return_ship_cost({type = !db.nullable<!db.decimal<7, 2>>}), wr_return_tax => @web_returns::@wr_return_tax({type = !db.nullable<!db.decimal<7, 2>>}), wr_returned_date_sk => @web_returns::@wr_returned_date_sk({type = !db.nullable<i32>}), wr_returned_time_sk => @web_returns::@wr_returned_time_sk({type = !db.nullable<i32>}), wr_returning_addr_sk => @web_returns::@wr_returning_addr_sk({type = !db.nullable<i32>}), wr_returning_cdemo_sk => @web_returns::@wr_returning_cdemo_sk({type = !db.nullable<i32>}), wr_returning_customer_sk => @web_returns::@wr_returning_customer_sk({type = !db.nullable<i32>}), wr_returning_hdemo_sk => @web_returns::@wr_returning_hdemo_sk({type = !db.nullable<i32>}), wr_reversed_charge => @web_returns::@wr_reversed_charge({type = !db.nullable<!db.decimal<7, 2>>}), wr_web_page_sk => @web_returns::@wr_web_page_sk({type = !db.nullable<i32>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %27 = dbq.join outer %25, %26  on [@web_sales::@ws_order_number,@web_sales::@ws_item_sk] = [@web_returns::@wr_order_number,@web_returns::@wr_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  mapping: {@oj2::@wr_return_quantity({type = !db.nullable<i32>})=[@web_returns::@wr_return_quantity], @oj2::@wr_return_amt({type = !db.nullable<!db.decimal<7, 2>>})=[@web_returns::@wr_return_amt]} strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 702887.3046875 : f64}
    %28 = dbq.map %27 computes : [@map_u_11::@tmp_attr_u_9({type = !db.nullable<i32>}),@map_u_11::@tmp_attr_u_11({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %41 = db.constant("0.0") : !db.decimal<7, 2>
      %42 = db.constant(0 : i32) : i32
      %43 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
      %44 = tuples.getcol %arg0 @oj2::@wr_return_quantity : !db.nullable<i32>
      %45 = db.isnull %44 : <i32>
      %46 = db.not %45 : i1
      %47 = scf.if %46 -> (i32) {
        %57 = db.nullable_get_val %44 : <i32>
        scf.yield %57 : i32
      } else {
        scf.yield %42 : i32
      }
      %48 = db.as_nullable %47 : i32 -> <i32>
      %49 = db.sub %43 : !db.nullable<i32>, %48 : !db.nullable<i32>
      %50 = tuples.getcol %arg0 @web_sales::@ws_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
      %51 = tuples.getcol %arg0 @oj2::@wr_return_amt : !db.nullable<!db.decimal<7, 2>>
      %52 = db.isnull %51 : <!db.decimal<7, 2>>
      %53 = db.not %52 : i1
      %54 = scf.if %53 -> (!db.decimal<7, 2>) {
        %57 = db.nullable_get_val %51 : <!db.decimal<7, 2>>
        scf.yield %57 : !db.decimal<7, 2>
      } else {
        scf.yield %41 : !db.decimal<7, 2>
      }
      %55 = db.as_nullable %54 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      %56 = db.sub %50 : !db.nullable<!db.decimal<7, 2>>, %55 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %49, %56 : !db.nullable<i32>, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 702887.3046875 : f64}
    %29 = dbq.map %28 computes : [@item_u_2::@i_category_id({type = !db.nullable<i32>}),@item_u_2::@i_class_id({type = !db.nullable<i32>}),@item_u_2::@i_brand_id({type = !db.nullable<i32>}),@item_u_2::@i_manufact_id({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %41 = tuples.getcol %arg0 @item_u_2::@i_category_id__notnull : i32
      %42 = db.as_nullable %41 : i32 -> <i32>
      %43 = tuples.getcol %arg0 @item_u_2::@i_class_id__notnull : i32
      %44 = db.as_nullable %43 : i32 -> <i32>
      %45 = tuples.getcol %arg0 @item_u_2::@i_brand_id__notnull : i32
      %46 = db.as_nullable %45 : i32 -> <i32>
      %47 = tuples.getcol %arg0 @item_u_2::@i_manufact_id__notnull : i32
      %48 = db.as_nullable %47 : i32 -> <i32>
      tuples.return %42, %44, %46, %48 : !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>
    }
    %30 = dbq.map %29 computes : [@date_dim_u_2::@d_year({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %41 = tuples.getcol %arg0 @date_dim_u_2::@d_year__notnull : i32
      %42 = db.as_nullable %41 : i32 -> <i32>
      tuples.return %42 : !db.nullable<i32>
    }
    %31 = dbq.fence %20, %30 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %41 = relalg.union distinct %arg0, %arg1  mapping: {@setop_u_1::@d_year({type = !db.nullable<i32>})=[@setop::@d_year,@date_dim_u_2::@d_year], @setop_u_1::@i_brand_id({type = !db.nullable<i32>})=[@setop::@i_brand_id,@item_u_2::@i_brand_id], @setop_u_1::@i_class_id({type = !db.nullable<i32>})=[@setop::@i_class_id,@item_u_2::@i_class_id], @setop_u_1::@i_category_id({type = !db.nullable<i32>})=[@setop::@i_category_id,@item_u_2::@i_category_id], @setop_u_1::@i_manufact_id({type = !db.nullable<i32>})=[@setop::@i_manufact_id,@item_u_2::@i_manufact_id], @setop_u_1::@tmp_attr_u_1({type = !db.nullable<i32>})=[@setop::@tmp_attr_u_1,@map_u_11::@tmp_attr_u_9], @setop_u_1::@tmp_attr_u_3({type = !db.nullable<!db.decimal<7, 2>>})=[@setop::@tmp_attr_u_3,@map_u_11::@tmp_attr_u_11]}
      tuples.return %41 : !tuples.tuplestream
    } attributes {rows = 4810616.4616584778 : f64}
    %32 = dbq.aggregate %31 [@setop_u_1::@d_year,@setop_u_1::@i_brand_id,@setop_u_1::@i_class_id,@setop_u_1::@i_category_id,@setop_u_1::@i_manufact_id] computes : [@tmp_attr_u_13::@sum_12({type = !db.nullable<i32>}),@tmp_attr_u_12::@sum_13({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %41 = relalg.aggrfn sum @setop_u_1::@tmp_attr_u_1 %arg0 : !db.nullable<i32>
      %42 = relalg.aggrfn sum @setop_u_1::@tmp_attr_u_3 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %41, %42 : !db.nullable<i32>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 4810616.4616584778 : f64}
    %33:2 = dbq.tmp %32 [@setop_u_1::@i_category_id,@setop_u_1::@i_brand_id,@setop_u_1::@i_class_id,@setop_u_1::@i_manufact_id,@tmp_attr_u_12::@sum_13,@tmp_attr_u_13::@sum_12,@setop_u_1::@d_year] -> !tuples.tuplestream, !tuples.tuplestream
    %34 = dbq.filter %33#1 (%arg0: !tuples.tuple){
      %41 = db.constant(1999 : i32) : i32
      %42 = tuples.getcol %arg0 @setop_u_1::@d_year : !db.nullable<i32>
      %43 = db.compare eq %42 : !db.nullable<i32>, %41 : i32
      tuples.return %43 : !db.nullable<i1>
    } attributes {evaluationCost = 2.000000e+00 : f64, rows = 4810616.4616584778 : f64}
    %35 = dbq.rename %34 renamed : [@all_sales_u_7::@d_year({type = !db.nullable<i32>})=[@setop_u_1::@d_year],@all_sales_u_8::@i_brand_id({type = !db.nullable<i32>})=[@setop_u_1::@i_brand_id],@all_sales_u_9::@i_class_id({type = !db.nullable<i32>})=[@setop_u_1::@i_class_id],@all_sales_u_10::@i_category_id({type = !db.nullable<i32>})=[@setop_u_1::@i_category_id],@all_sales_u_11::@i_manufact_id({type = !db.nullable<i32>})=[@setop_u_1::@i_manufact_id],@all_sales_u_12::@sum_12({type = !db.nullable<i32>})=[@tmp_attr_u_13::@sum_12],@all_sales_u_13::@sum_13({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_12::@sum_13]] attributes {rows = 4810616.4616584778 : f64}
    %36 = dbq.filter %33#0 (%arg0: !tuples.tuple){
      %41 = db.constant(1998 : i32) : i32
      %42 = tuples.getcol %arg0 @setop_u_1::@d_year : !db.nullable<i32>
      %43 = db.compare eq %42 : !db.nullable<i32>, %41 : i32
      tuples.return %43 : !db.nullable<i1>
    } attributes {evaluationCost = 2.000000e+00 : f64, rows = 4810616.4616584778 : f64}
    %37 = dbq.rename %36 renamed : [@all_sales_u_14::@d_year({type = !db.nullable<i32>})=[@setop_u_1::@d_year],@all_sales_u_15::@i_brand_id({type = !db.nullable<i32>})=[@setop_u_1::@i_brand_id],@all_sales_u_16::@i_class_id({type = !db.nullable<i32>})=[@setop_u_1::@i_class_id],@all_sales_u_17::@i_category_id({type = !db.nullable<i32>})=[@setop_u_1::@i_category_id],@all_sales_u_18::@i_manufact_id({type = !db.nullable<i32>})=[@setop_u_1::@i_manufact_id],@all_sales_u_19::@sum_12({type = !db.nullable<i32>})=[@tmp_attr_u_13::@sum_12],@all_sales_u_20::@sum_13({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_12::@sum_13]] attributes {rows = 4810616.4616584778 : f64}
    %38 = dbq.join inner %35, %37  on [@all_sales_u_11::@i_manufact_id,@all_sales_u_10::@i_category_id,@all_sales_u_9::@i_class_id,@all_sales_u_8::@i_brand_id] = [@all_sales_u_18::@i_manufact_id,@all_sales_u_17::@i_category_id,@all_sales_u_16::@i_class_id,@all_sales_u_15::@i_brand_id] (%arg0: !tuples.tuple){
      %41 = db.constant("0.9") : !db.decimal<36, 19>
      %42 = tuples.getcol %arg0 @all_sales_u_12::@sum_12 : !db.nullable<i32>
      %43 = db.cast %42 : !db.nullable<i32> -> !db.nullable<!db.decimal<17, 2>>
      %44 = tuples.getcol %arg0 @all_sales_u_19::@sum_12 : !db.nullable<i32>
      %45 = db.cast %44 : !db.nullable<i32> -> !db.nullable<!db.decimal<17, 2>>
      %46 = db.div %43 : !db.nullable<!db.decimal<17, 2>>, %45 : !db.nullable<!db.decimal<17, 2>>
      %47 = db.compare lt %46 : !db.nullable<!db.decimal<36, 19>>, %41 : !db.decimal<36, 19>
      tuples.return %47 : !db.nullable<i1>
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8, 0 : i8], rows = 2314203074.1179538 : f64}
    %39 = dbq.map %38 computes : [@map_u_19::@tmp_attr_u_14({type = !db.nullable<i32>}),@map_u_19::@tmp_attr_u_15({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %41 = tuples.getcol %arg0 @all_sales_u_12::@sum_12 : !db.nullable<i32>
      %42 = tuples.getcol %arg0 @all_sales_u_19::@sum_12 : !db.nullable<i32>
      %43 = db.sub %41 : !db.nullable<i32>, %42 : !db.nullable<i32>
      %44 = tuples.getcol %arg0 @all_sales_u_13::@sum_13 : !db.nullable<!db.decimal<7, 2>>
      %45 = tuples.getcol %arg0 @all_sales_u_20::@sum_13 : !db.nullable<!db.decimal<7, 2>>
      %46 = db.sub %44 : !db.nullable<!db.decimal<7, 2>>, %45 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %43, %46 : !db.nullable<i32>, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 2314203074.1179538 : f64}
    %40 = dbq.topk 100 %39 [(@map_u_19::@tmp_attr_u_14,asc),(@map_u_19::@tmp_attr_u_15,asc)] strategy = heap
    dbq.result %40 [@all_sales_u_14::@d_year,@all_sales_u_7::@d_year,@all_sales_u_8::@i_brand_id,@all_sales_u_9::@i_class_id,@all_sales_u_10::@i_category_id,@all_sales_u_11::@i_manufact_id,@all_sales_u_19::@sum_12,@all_sales_u_12::@sum_12,@map_u_19::@tmp_attr_u_14,@map_u_19::@tmp_attr_u_15] => ["prev_year", "year", "i_brand_id", "i_class_id", "i_category_id", "i_manufact_id", "prev_yr_cnt", "curr_yr_cnt", "sales_cnt_diff", "sales_amt_diff"] : !subop.local_table<[d_year$0 : !db.nullable<i32>, d_year$1 : !db.nullable<i32>, i_brand_id$0 : !db.nullable<i32>, i_class_id$0 : !db.nullable<i32>, i_category_id$0 : !db.nullable<i32>, i_manufact_id$0 : !db.nullable<i32>, sum_12$0 : !db.nullable<i32>, sum_12$1 : !db.nullable<i32>, tmp_attr_u_14$0 : !db.nullable<i32>, tmp_attr_u_15$0 : !db.nullable<!db.decimal<7, 2>>], ["prev_year", "year", "i_brand_id", "i_class_id", "i_category_id", "i_manufact_id", "prev_yr_cnt", "curr_yr_cnt", "sales_cnt_diff", "sales_amt_diff"]> {result_id = 0 : i32}
    return
  }
}

