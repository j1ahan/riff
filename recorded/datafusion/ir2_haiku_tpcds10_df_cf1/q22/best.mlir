module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER}}
  dbq.table @inventory {columns = {inv_date_sk = INTEGER, inv_item_sk = INTEGER, inv_quantity_on_hand = INTEGER}}
  dbq.table @item {columns = {i_brand = VARCHAR, i_category = VARCHAR, i_class = VARCHAR, i_item_sk = INTEGER, i_product_name = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(d_month_seq >= Int32(1219)) AND (d_month_seq <= Int32(1230))"], rows = 366.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER})}
    %1 = dbq.scan  {rows = 133110000.0 : f64, table_identifier = "inventory", total_rows = 133110000.0 : f64} strategy = full columns: {inv_date_sk => @inventory::@inv_date_sk({type = INTEGER}), inv_item_sk => @inventory::@inv_item_sk({type = INTEGER}), inv_quantity_on_hand => @inventory::@inv_quantity_on_hand({type = INTEGER})}
    %2 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand => @item::@i_brand({type = VARCHAR}), i_category => @item::@i_category({type = VARCHAR}), i_class => @item::@i_class({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_product_name => @item::@i_product_name({type = VARCHAR})}
    %3 = dbq.join inner %0, %1  on [@date_dim::@d_date_sk] = [@inventory::@inv_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 26753574.0 : f64}
    %4 = dbq.join inner %2, %3  on [@item::@i_item_sk] = [@inventory::@inv_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 26753574.0 : f64}
    %5 = dbq.aggregate %4 [] computes : [@out::@i_product_name({type = VARCHAR}),@out::@i_brand({type = VARCHAR}),@out::@i_class({type = VARCHAR}),@out::@i_category({type = VARCHAR}),@out::@qoh({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: qoh ASC NULLS LAST, item.i_product_name ASC NULLS LAST, item.i_brand ASC NULLS LAST, item.i_class ASC NULLS LAST, item.i_category ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection item.i_product_name : VARCHAR
      duck.projection item.i_brand : VARCHAR
      duck.projection item.i_class : VARCHAR
      duck.projection item.i_category : VARCHAR
      duck.projection avg(inventory.inv_quantity_on_hand) AS qoh : DOUBLE
      duck.aggregate ROLLUP (@item::@i_product_name, @item::@i_brand, @item::@i_class, @item::@i_category) : VARCHAR
      duck.aggregate avg(CAST(CAST(@inventory::@inv_quantity_on_hand AS Int64) AS Float64)) : VARCHAR
      duck.projection @inventory::@inv_quantity_on_hand : INTEGER
      duck.projection @item::@i_brand : VARCHAR
      duck.projection @item::@i_class : VARCHAR
      duck.projection @item::@i_category : VARCHAR
      duck.projection @item::@i_product_name : VARCHAR
      tuples.return
    }
    dbq.result %5 [@out::@i_product_name,@out::@i_brand,@out::@i_class,@out::@i_category,@out::@qoh] => ["i_product_name", "i_brand", "i_class", "i_category", "qoh"] {result_id = 0 : i32, workers = 8}
    return
  }
}
