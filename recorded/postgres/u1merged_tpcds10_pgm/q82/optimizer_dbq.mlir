module {
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @inventory {columns = {inv_date_sk = INTEGER, inv_item_sk = INTEGER, inv_quantity_on_hand = INTEGER}}
  dbq.table @item {columns = {i_current_price = DECIMAL, i_item_desc = VARCHAR, i_item_id = VARCHAR, i_item_sk = INTEGER, i_manufact_id = INTEGER}}
  dbq.table @store_sales {columns = {ss_item_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(d_date >= '2002-04-30') AND (d_date <= '2002-06-29 00:00:00' without time zone)"], rows = 63.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(inv_quantity_on_hand >= 100) AND (inv_quantity_on_hand <= 500)"], rows = 50777978.0 : f64, table_identifier = "inventory", total_rows = 133111200.0 : f64, pg_access = "index", pg_index = "inventory_pkey", pg_indexes = "inventory_pkey on (inv_date_sk inv_item_sk inv_warehouse_sk)"} strategy = full columns: {inv_date_sk => @inventory::@inv_date_sk({type = INTEGER}), inv_item_sk => @inventory::@inv_item_sk({type = INTEGER}), inv_quantity_on_hand => @inventory::@inv_quantity_on_hand({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(i_current_price >= '34') AND (i_current_price <= '64') AND (i_manufact_id = ANY ('{840,109,510,582}'))"], rows = 16.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_current_price => @item::@i_current_price({type = DECIMAL}), i_item_desc => @item::@i_item_desc({type = VARCHAR}), i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manufact_id => @item::@i_manufact_id({type = INTEGER})}
    %3 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "index_only", pg_index = "store_sales_pkey", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER})}
    %4 = dbq.join inner %1, %0  on [@inventory::@inv_date_sk] = [@date_dim::@d_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 126.0 : f64, pg_method = "nested_loop"}
    %5 = dbq.join inner %4, %2  on [@inventory::@inv_item_sk] = [@item::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7.0 : f64, pg_method = "nested_loop"}
    %6 = dbq.join inner %3, %5  on [@store_sales::@ss_item_sk] = [@inventory::@inv_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2419.0 : f64, pg_method = "nested_loop"}
    %7 = dbq.aggregate %6 [] computes : [@out::@i_item_id({type = VARCHAR}),@out::@i_item_desc({type = VARCHAR}),@out::@i_current_price({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @item::@i_item_id : VARCHAR
      duck.projection @item::@i_item_desc : VARCHAR
      duck.projection @item::@i_current_price : DECIMAL
      tuples.return
    }
    dbq.result %7 [@out::@i_item_id,@out::@i_item_desc,@out::@i_current_price] => ["i_item_id", "i_item_desc", "i_current_price"] {result_id = 0 : i32, workers = 2}
    return
  }
}
