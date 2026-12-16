module {
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @inventory {columns = {inv_date_sk = INTEGER, inv_item_sk = INTEGER, inv_quantity_on_hand = INTEGER}}
  dbq.table @item {columns = {i_current_price = DECIMAL(7,2), i_item_desc = VARCHAR, i_item_id = VARCHAR, i_item_sk = INTEGER, i_manufact_id = INTEGER}}
  dbq.table @store_sales {columns = {ss_item_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(CAST(i_current_price AS DECIMAL(12,2)) BETWEEN CAST(34 AS DECIMAL(12,2)) AND CAST((34 + 30) AS DECIMAL(12,2))) AND (i_manufact_id IN (CAST(840 AS INTEGER), CAST(109 AS INTEGER), CAST(510 AS INTEGER), CAST(582 AS INTEGER)))"], rows = 4080.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_current_price => @item::@i_current_price({type = DECIMAL(7,2)}), i_item_desc => @item::@i_item_desc({type = VARCHAR}), i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manufact_id => @item::@i_manufact_id({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(inv_quantity_on_hand >= CAST(100 AS INTEGER)) AND (inv_quantity_on_hand <= CAST(500 AS INTEGER))"], rows = 26622000.0 : f64, table_identifier = "inventory", total_rows = 133110000.0 : f64} strategy = full columns: {inv_date_sk => @inventory::@inv_date_sk({type = INTEGER}), inv_item_sk => @inventory::@inv_item_sk({type = INTEGER}), inv_quantity_on_hand => @inventory::@inv_quantity_on_hand({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["CAST(d_date AS TIMESTAMP) BETWEEN CAST(CAST('2002-04-30' AS DATE) AS TIMESTAMP) AND ('2002-04-30'::DATE + '60 days'::INTERVAL)"], rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER})}
    %4 = dbq.join inner %0, %1  on [@item::@i_item_sk] = [@inventory::@inv_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1130846.0 : f64}
    %5 = dbq.join inner %2, %4  on [@date_dim::@d_date_sk] = [@inventory::@inv_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 226156.0 : f64}
    %6 = dbq.join inner %5, %3  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 67814060.0 : f64}
    %7 = dbq.aggregate %6 [] computes : [@out::@i_item_id({type = VARCHAR}),@out::@i_item_desc({type = VARCHAR}),@out::@i_current_price({type = DECIMAL(7,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection i_item_id : VARCHAR
      duck.projection i_item_desc : VARCHAR
      duck.projection i_current_price : DECIMAL(7,2)
      duck.aggregate @item::@i_item_id : VARCHAR
      duck.aggregate @item::@i_item_desc : VARCHAR
      duck.aggregate @item::@i_current_price : DECIMAL(7,2)
      tuples.return
    }
    dbq.result %7 [@out::@i_item_id,@out::@i_item_desc,@out::@i_current_price] => ["i_item_id", "i_item_desc", "i_current_price"] {result_id = 0 : i32, workers = 8}
    return
  }
}
