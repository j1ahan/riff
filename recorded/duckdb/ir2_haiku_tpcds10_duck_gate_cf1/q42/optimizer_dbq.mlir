module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_category = VARCHAR, i_category_id = INTEGER, i_item_sk = INTEGER, i_manager_id = INTEGER}}
  dbq.table @store_sales {columns = {ss_ext_sales_price = DECIMAL(7,2), ss_item_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(d_moy = CAST(12 AS INTEGER)) AND (d_year = CAST(1999 AS INTEGER))"], rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @dt::@d_date_sk({type = INTEGER}), d_moy => @dt::@d_moy({type = INTEGER}), d_year => @dt::@d_year({type = INTEGER})}
    %1 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL(7,2)}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["i_manager_id = CAST(1 AS INTEGER)"], rows = 1063.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_category => @item::@i_category({type = VARCHAR}), i_category_id => @item::@i_category_id({type = INTEGER}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manager_id => @item::@i_manager_id({type = INTEGER})}
    %3 = dbq.join inner %0, %1  on [@dt::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 112366.0 : f64}
    %4 = dbq.join inner %2, %3  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1243.0 : f64}
    %5 = dbq.aggregate %4 [] computes : [@out::@d_year({type = INTEGER}),@out::@i_category_id({type = INTEGER}),@out::@i_category({type = VARCHAR}),@out::@sum_ss_ext_sales_price_({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection d_year : INTEGER
      duck.projection i_category_id : INTEGER
      duck.projection i_category : VARCHAR
      duck.projection sum(ss_ext_sales_price) : DECIMAL(38,2)
      duck.aggregate @dt::@d_year : INTEGER
      duck.aggregate @item::@i_category_id : INTEGER
      duck.aggregate @item::@i_category : VARCHAR
      duck.aggregate sum(@store_sales::@ss_ext_sales_price) : DECIMAL(38,2)
      tuples.return
    }
    dbq.result %5 [@out::@d_year,@out::@i_category_id,@out::@i_category,@out::@sum_ss_ext_sales_price_] => ["d_year", "i_category_id", "i_category", "sum_ss_ext_sales_price_"] {result_id = 0 : i32, workers = 8}
    return
  }
}
