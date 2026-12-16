module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_brand = VARCHAR, i_brand_id = INTEGER, i_item_sk = INTEGER, i_manufact_id = INTEGER}}
  dbq.table @store_sales {columns = {ss_item_sk = INTEGER, ss_sales_price = DECIMAL, ss_sold_date_sk = INTEGER}}
  func.func @main() {
    %1 = dbq.scan  {pushdown = ["i_manufact_id = 816"], rows = 89.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_brand => @item::@i_brand({type = VARCHAR}), i_brand_id => @item::@i_brand_id({type = INTEGER}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manufact_id => @item::@i_manufact_id({type = INTEGER})}
    %2 = dbq.scan  {access_index = "store_sales_pkey", access = "index", rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "bitmap", pg_index = "store_sales_pkey", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %6 = dbq.join inner %1, %2  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "nested_loop", nulls_equal = [0 : i8]}
    %0 = dbq.scan  {access = "index", pushdown = ["d_moy = 11"], rows = 6119.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "index", pg_index = "date_dim_pkey", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @dt::@d_date_sk({type = INTEGER}), d_moy => @dt::@d_moy({type = INTEGER}), d_year => @dt::@d_year({type = INTEGER})}
    %7 = dbq.join inner %6, %0  on [@store_sales::@ss_sold_date_sk] = [@dt::@d_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "nested_loop_memoize", nulls_equal = [0 : i8]}
    %5 = dbq.aggregate %7 [] computes : [@out::@d_year({type = INTEGER}),@out::@brand_id({type = INTEGER}),@out::@brand({type = VARCHAR}),@out::@sum_agg({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @dt::@d_year : INTEGER
      duck.aggregate @item::@i_brand_id : INTEGER
      duck.aggregate @item::@i_brand : VARCHAR
      duck.aggregate sum@store_sales::@ss_sales_price : DECIMAL
      tuples.return
    }
    dbq.result %5 [@out::@d_year,@out::@brand_id,@out::@brand,@out::@sum_agg] => ["d_year", "brand_id", "brand", "sum_agg"] {result_id = 0 : i32, workers = 2}
    return
  }
}
