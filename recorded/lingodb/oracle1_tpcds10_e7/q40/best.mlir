module {
  dbq.table @catalog_returns {columns = {cr_call_center_sk = !db.nullable<i32>, cr_catalog_page_sk = !db.nullable<i32>, cr_fee = !db.nullable<!db.decimal<7, 2>>, cr_item_sk = i32, cr_net_loss = !db.nullable<!db.decimal<7, 2>>, cr_order_number = i32, cr_reason_sk = !db.nullable<i32>, cr_refunded_addr_sk = !db.nullable<i32>, cr_refunded_cash = !db.nullable<!db.decimal<7, 2>>, cr_refunded_cdemo_sk = !db.nullable<i32>, cr_refunded_customer_sk = !db.nullable<i32>, cr_refunded_hdemo_sk = !db.nullable<i32>, cr_return_amount = !db.nullable<!db.decimal<7, 2>>, cr_return_amt_inc_tax = !db.nullable<!db.decimal<7, 2>>, cr_return_quantity = !db.nullable<i32>, cr_return_ship_cost = !db.nullable<!db.decimal<7, 2>>, cr_return_tax = !db.nullable<!db.decimal<7, 2>>, cr_returned_date_sk = !db.nullable<i32>, cr_returned_time_sk = !db.nullable<i32>, cr_returning_addr_sk = !db.nullable<i32>, cr_returning_cdemo_sk = !db.nullable<i32>, cr_returning_customer_sk = !db.nullable<i32>, cr_returning_hdemo_sk = !db.nullable<i32>, cr_reversed_charge = !db.nullable<!db.decimal<7, 2>>, cr_ship_mode_sk = !db.nullable<i32>, cr_store_credit = !db.nullable<!db.decimal<7, 2>>, cr_warehouse_sk = !db.nullable<i32>}, indexes = {catalog_returns.pk = ["cr_item_sk", "cr_order_number"]}}
  dbq.table @catalog_sales {columns = {cs_item_sk = i32, cs_order_number = i32, cs_sales_price = !db.nullable<!db.decimal<7, 2>>, cs_sold_date_sk = i32, cs_warehouse_sk = i32}, indexes = {catalog_sales.pk = ["cs_item_sk", "cs_order_number"]}}
  dbq.table @date_dim {columns = {d_date = !db.date<day>, d_date_sk = i32}, indexes = {date_dim.pk = ["d_date_sk"]}}
  dbq.table @item {columns = {i_item_id = !db.char<16>, i_item_sk = i32}, indexes = {item.pk = ["i_item_sk"]}}
  dbq.table @warehouse {columns = {w_state = !db.nullable<!db.char<2>>, w_warehouse_sk = i32}, indexes = {warehouse.pk = ["w_warehouse_sk"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["cs_warehouse_sk not null", "cs_sold_date_sk not null", "cs_warehouse_sk not null", "cs_sold_date_sk not null"], rows = 14260623.685546875 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_item_sk => @catalog_sales::@cs_item_sk({type = i32}), cs_order_number => @catalog_sales::@cs_order_number({type = i32}), cs_sales_price => @catalog_sales::@cs_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk__notnull({type = i32}), cs_warehouse_sk => @catalog_sales::@cs_warehouse_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000063735F77617265686F7573655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F77617265686F7573655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {rows = 0x4135F80500000000 : f64, table_identifier = "catalog_returns", total_rows = 0x4135F80500000000 : f64} strategy = full columns: {cr_call_center_sk => @catalog_returns::@cr_call_center_sk({type = !db.nullable<i32>}), cr_catalog_page_sk => @catalog_returns::@cr_catalog_page_sk({type = !db.nullable<i32>}), cr_fee => @catalog_returns::@cr_fee({type = !db.nullable<!db.decimal<7, 2>>}), cr_item_sk => @catalog_returns::@cr_item_sk({type = i32}), cr_net_loss => @catalog_returns::@cr_net_loss({type = !db.nullable<!db.decimal<7, 2>>}), cr_order_number => @catalog_returns::@cr_order_number({type = i32}), cr_reason_sk => @catalog_returns::@cr_reason_sk({type = !db.nullable<i32>}), cr_refunded_addr_sk => @catalog_returns::@cr_refunded_addr_sk({type = !db.nullable<i32>}), cr_refunded_cash => @catalog_returns::@cr_refunded_cash({type = !db.nullable<!db.decimal<7, 2>>}), cr_refunded_cdemo_sk => @catalog_returns::@cr_refunded_cdemo_sk({type = !db.nullable<i32>}), cr_refunded_customer_sk => @catalog_returns::@cr_refunded_customer_sk({type = !db.nullable<i32>}), cr_refunded_hdemo_sk => @catalog_returns::@cr_refunded_hdemo_sk({type = !db.nullable<i32>}), cr_return_amount => @catalog_returns::@cr_return_amount({type = !db.nullable<!db.decimal<7, 2>>}), cr_return_amt_inc_tax => @catalog_returns::@cr_return_amt_inc_tax({type = !db.nullable<!db.decimal<7, 2>>}), cr_return_quantity => @catalog_returns::@cr_return_quantity({type = !db.nullable<i32>}), cr_return_ship_cost => @catalog_returns::@cr_return_ship_cost({type = !db.nullable<!db.decimal<7, 2>>}), cr_return_tax => @catalog_returns::@cr_return_tax({type = !db.nullable<!db.decimal<7, 2>>}), cr_returned_date_sk => @catalog_returns::@cr_returned_date_sk({type = !db.nullable<i32>}), cr_returned_time_sk => @catalog_returns::@cr_returned_time_sk({type = !db.nullable<i32>}), cr_returning_addr_sk => @catalog_returns::@cr_returning_addr_sk({type = !db.nullable<i32>}), cr_returning_cdemo_sk => @catalog_returns::@cr_returning_cdemo_sk({type = !db.nullable<i32>}), cr_returning_customer_sk => @catalog_returns::@cr_returning_customer_sk({type = !db.nullable<i32>}), cr_returning_hdemo_sk => @catalog_returns::@cr_returning_hdemo_sk({type = !db.nullable<i32>}), cr_reversed_charge => @catalog_returns::@cr_reversed_charge({type = !db.nullable<!db.decimal<7, 2>>}), cr_ship_mode_sk => @catalog_returns::@cr_ship_mode_sk({type = !db.nullable<i32>}), cr_store_credit => @catalog_returns::@cr_store_credit({type = !db.nullable<!db.decimal<7, 2>>}), cr_warehouse_sk => @catalog_returns::@cr_warehouse_sk({type = !db.nullable<i32>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.scan  {rows = 1.000000e+01 : f64, table_identifier = "warehouse", total_rows = 1.000000e+01 : f64} strategy = full columns: {w_state => @warehouse::@w_state({type = !db.nullable<!db.char<2>>}), w_warehouse_sk => @warehouse::@w_warehouse_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.scan  {pushdown = ["i_current_price not null", "i_current_price >= '0.99'", "i_current_price <= '1.49'", "i_current_price not null", "i_current_price not null"], rows = 7769.53125 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_item_id => @item::@i_item_id({type = !db.char<16>}), i_item_sk => @item::@i_item_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000F00000000000000695F63757272656E745F707269636500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F00000000000000695F63757272656E745F70726963650000010000000000000000000100020005020003000000000000000000030004000400000000000000302E39390400050000000000000000000500060000000000000000000600FFFFFEFF00000F00000000000000695F63757272656E745F70726963650000010000000000000000000100020003020003000000000000000000030004000400000000000000312E34390400050000000000000000000500060000000000000000000600FFFFFEFF00000F00000000000000695F63757272656E745F707269636500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F00000000000000695F63757272656E745F707269636500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {pushdown = ["d_date not null", "d_date >= '1999-03-26'", "d_date <= '1999-05-25'", "d_date not null", "d_date not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date => @date_dim::@d_date__notnull({type = !db.date<day>}), d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000313939392D30332D32360400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020003020003000000000000000000030004000A00000000000000313939392D30352D32350400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.join inner %4, %0  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 11935.879327574641 : f64}
    %6 = dbq.join inner %3, %5  on [@item::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 756.40709777884786 : f64}
    %7 = dbq.join inner %2, %6  on [@warehouse::@w_warehouse_sk] = [@catalog_sales::@cs_warehouse_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 756.40709777884786 : f64}
    %8 = dbq.join outer %7, %1  on [@catalog_sales::@cs_order_number,@catalog_sales::@cs_item_sk] = [@catalog_returns::@cr_order_number,@catalog_returns::@cr_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  mapping: {@oj0::@cr_refunded_cash({type = !db.nullable<!db.decimal<7, 2>>})=[@catalog_returns::@cr_refunded_cash]} strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 756.40709777884786 : f64}
    %9 = dbq.map %8 computes : [@aggMap::@tmp_attr_u_4({type = !db.nullable<!db.decimal<7, 2>>}),@aggMap::@tmp_attr_u_5({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %12 = db.constant(0 : i32) : !db.decimal<7, 2>
      %13 = db.constant("1999-04-25") : !db.date<day>
      %14 = tuples.getcol %arg0 @date_dim::@d_date__notnull : !db.date<day>
      %15 = db.compare lt %14 : !db.date<day>, %13 : !db.date<day>
      %16 = db.as_nullable %15 : i1 -> <i1>
      %17 = db.derive_truth %16 : !db.nullable<i1>
      %18 = scf.if %17 -> (!db.nullable<!db.decimal<7, 2>>) {
        %23 = tuples.getcol %arg0 @catalog_sales::@cs_sales_price : !db.nullable<!db.decimal<7, 2>>
        %24 = tuples.getcol %arg0 @oj0::@cr_refunded_cash : !db.nullable<!db.decimal<7, 2>>
        %25 = db.isnull %24 : <!db.decimal<7, 2>>
        %26 = db.not %25 : i1
        %27 = scf.if %26 -> (!db.decimal<7, 2>) {
          %30 = db.nullable_get_val %24 : <!db.decimal<7, 2>>
          scf.yield %30 : !db.decimal<7, 2>
        } else {
          scf.yield %12 : !db.decimal<7, 2>
        }
        %28 = db.as_nullable %27 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
        %29 = db.sub %23 : !db.nullable<!db.decimal<7, 2>>, %28 : !db.nullable<!db.decimal<7, 2>>
        scf.yield %29 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %23 = db.as_nullable %12 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
        scf.yield %23 : !db.nullable<!db.decimal<7, 2>>
      }
      %19 = db.compare gte %14 : !db.date<day>, %13 : !db.date<day>
      %20 = db.as_nullable %19 : i1 -> <i1>
      %21 = db.derive_truth %20 : !db.nullable<i1>
      %22 = scf.if %21 -> (!db.nullable<!db.decimal<7, 2>>) {
        %23 = tuples.getcol %arg0 @catalog_sales::@cs_sales_price : !db.nullable<!db.decimal<7, 2>>
        %24 = tuples.getcol %arg0 @oj0::@cr_refunded_cash : !db.nullable<!db.decimal<7, 2>>
        %25 = db.isnull %24 : <!db.decimal<7, 2>>
        %26 = db.not %25 : i1
        %27 = scf.if %26 -> (!db.decimal<7, 2>) {
          %30 = db.nullable_get_val %24 : <!db.decimal<7, 2>>
          scf.yield %30 : !db.decimal<7, 2>
        } else {
          scf.yield %12 : !db.decimal<7, 2>
        }
        %28 = db.as_nullable %27 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
        %29 = db.sub %23 : !db.nullable<!db.decimal<7, 2>>, %28 : !db.nullable<!db.decimal<7, 2>>
        scf.yield %29 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %23 = db.as_nullable %12 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
        scf.yield %23 : !db.nullable<!db.decimal<7, 2>>
      }
      tuples.return %18, %22 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 756.40709777884786 : f64}
    %10 = dbq.aggregate %9 [@warehouse::@w_state,@item::@i_item_id] computes : [@tmp_attr_u_2::@sum_1({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr::@sum_3({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %12 = relalg.aggrfn sum @aggMap::@tmp_attr_u_4 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %13 = relalg.aggrfn sum @aggMap::@tmp_attr_u_5 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %12, %13 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 756.40709777884786 : f64}
    %11 = dbq.topk 100 %10 [(@warehouse::@w_state,asc),(@item::@i_item_id,asc)] strategy = heap
    dbq.result %11 [@warehouse::@w_state,@item::@i_item_id,@tmp_attr_u_2::@sum_1,@tmp_attr::@sum_3] => ["w_state", "i_item_id", "sales_before", "sales_after"] : !subop.local_table<[w_state$0 : !db.nullable<!db.char<2>>, i_item_id$0 : !db.char<16>, sum_1$0 : !db.nullable<!db.decimal<7, 2>>, sum_3$0 : !db.nullable<!db.decimal<7, 2>>], ["w_state", "i_item_id", "sales_before", "sales_after"]> {result_id = 0 : i32}
    return
  }
}

