module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER}}
  dbq.table @inventory {columns = {inv_date_sk = INTEGER, inv_item_sk = INTEGER, inv_quantity_on_hand = INTEGER}}
  dbq.table @item {columns = {i_brand = VARCHAR, i_category = VARCHAR, i_class = VARCHAR, i_item_sk = INTEGER, i_product_name = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {rows = 133110000.0 : f64, table_identifier = "inventory", total_rows = 133110000.0 : f64} strategy = full columns: {inv_date_sk => @inventory::@inv_date_sk({type = INTEGER}), inv_item_sk => @inventory::@inv_item_sk({type = INTEGER}), inv_quantity_on_hand => @inventory::@inv_quantity_on_hand({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(d_month_seq >= CAST(1219 AS INTEGER)) AND (d_month_seq <= (1219 + 11))"], rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER})}
    %2 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand => @item::@i_brand({type = VARCHAR}), i_category => @item::@i_category({type = VARCHAR}), i_class => @item::@i_class({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_product_name => @item::@i_product_name({type = VARCHAR})}
    %3 = dbq.join inner %1, %0  on [@date_dim::@d_date_sk] = [@inventory::@inv_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 26620542.0 : f64}
    %4 = dbq.join inner %2, %3  on [@item::@i_item_sk] = [@inventory::@inv_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28276667.0 : f64}
    %5 = dbq.aggregate %4 [] computes : [@out::@i_product_name({type = VARCHAR}),@out::@i_brand({type = VARCHAR}),@out::@i_class({type = VARCHAR}),@out::@i_category({type = VARCHAR}),@out::@qoh({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection i_product_name : VARCHAR
      duck.projection i_brand : VARCHAR
      duck.projection i_class : VARCHAR
      duck.projection i_category : VARCHAR
      duck.projection qoh : DOUBLE
      duck.aggregate @item::@i_product_name : VARCHAR
      duck.aggregate @item::@i_brand : VARCHAR
      duck.aggregate @item::@i_class : VARCHAR
      duck.aggregate @item::@i_category : VARCHAR
      duck.aggregate avg(CAST(@inventory::@inv_quantity_on_hand AS BIGINT)) : DOUBLE
      tuples.return
    }
    dbq.result %5 [@out::@i_product_name,@out::@i_brand,@out::@i_class,@out::@i_category,@out::@qoh] => ["i_product_name", "i_brand", "i_class", "i_category", "qoh"] {result_id = 0 : i32, workers = 8}
    return
  }
}
