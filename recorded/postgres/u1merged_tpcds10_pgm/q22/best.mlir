module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER}}
  dbq.table @inventory {columns = {inv_date_sk = INTEGER, inv_item_sk = INTEGER, inv_quantity_on_hand = INTEGER}}
  dbq.table @item {columns = {i_brand = VARCHAR, i_category = VARCHAR, i_class = VARCHAR, i_item_sk = INTEGER, i_product_name = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(d_month_seq >= 1219) AND (d_month_seq <= 1230)"], rows = 371.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER})}
    %1 = dbq.scan  {access_index = "inventory_pkey", access = "index", rows = 133111200.0 : f64, table_identifier = "inventory", total_rows = 133111200.0 : f64, pg_access = "seq", pg_indexes = "inventory_pkey on (inv_date_sk inv_item_sk inv_warehouse_sk)"} strategy = full columns: {inv_date_sk => @inventory::@inv_date_sk({type = INTEGER}), inv_item_sk => @inventory::@inv_item_sk({type = INTEGER}), inv_quantity_on_hand => @inventory::@inv_quantity_on_hand({type = INTEGER})}
    %3 = dbq.join inner %0, %1  on [@date_dim::@d_date_sk] = [@inventory::@inv_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "nested_loop", nulls_equal = [0 : i8], rows = 676043.0 : f64, pg_method = "hash"}
    %2 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_brand => @item::@i_brand({type = VARCHAR}), i_category => @item::@i_category({type = VARCHAR}), i_class => @item::@i_class({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_product_name => @item::@i_product_name({type = VARCHAR})}
    %6 = dbq.join inner %3, %2  on [@inventory::@inv_item_sk] = [@item::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %5 = dbq.aggregate %6 [] computes : [@out::@i_product_name({type = VARCHAR}),@out::@i_brand({type = VARCHAR}),@out::@i_class({type = VARCHAR}),@out::@i_category({type = VARCHAR}),@out::@qoh({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @item::@i_product_name : VARCHAR
      duck.aggregate @item::@i_brand : VARCHAR
      duck.aggregate @item::@i_class : VARCHAR
      duck.aggregate @item::@i_category : VARCHAR
      duck.aggregate avg(@inventory::@inv_quantity_on_hand) : DECIMAL
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %5 [@out::@i_product_name,@out::@i_brand,@out::@i_class,@out::@i_category,@out::@qoh] => ["i_product_name", "i_brand", "i_class", "i_category", "qoh"] {result_id = 0 : i32, workers = 2}
    return
  }
}
