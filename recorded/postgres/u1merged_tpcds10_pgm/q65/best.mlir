module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER}}
  dbq.table @item {columns = {i_brand = VARCHAR, i_current_price = DECIMAL, i_item_desc = VARCHAR, i_item_sk = INTEGER, i_wholesale_cost = DECIMAL}}
  dbq.table @store {columns = {s_store_name = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_item_sk = INTEGER, ss_sales_price = DECIMAL, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %2 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_brand => @item::@i_brand({type = VARCHAR}), i_current_price => @item::@i_current_price({type = DECIMAL}), i_item_desc => @item::@i_item_desc({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_wholesale_cost => @item::@i_wholesale_cost({type = DECIMAL})}
    %5 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_item_sk => @store_sales_1::@ss_item_sk({type = INTEGER}), ss_sales_price => @store_sales_1::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales_1::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales_1::@ss_store_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(d_month_seq >= 1206) AND (d_month_seq <= 1217)"], rows = 363.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim_1::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim_1::@d_month_seq({type = INTEGER})}
    %7 = dbq.fence %5, %1 computes : [@t7::@c0({type = INTEGER}),@t7::@c1({type = INTEGER}),@t7::@c2({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @store_sales_1::@ss_store_sk : INTEGER
      duck.aggregate @store_sales_1::@ss_item_sk : INTEGER
      duck.aggregate sum@store_sales_1::@ss_sales_price : DECIMAL
      duck.join inner @store_sales_1::@ss_sold_date_sk = @date_dim_1::@d_date_sk : BOOLEAN
      tuples.return
    } attributes {rows = 136906.0 : f64}
    %4 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %0 = dbq.scan  {pushdown = ["(d_month_seq >= 1206) AND (d_month_seq <= 1217)"], rows = 363.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER})}
    %6 = dbq.fence %4, %0 computes : [@t6::@c0({type = INTEGER}),@t6::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @store_sales::@ss_store_sk : INTEGER
      duck.aggregate avg((sum@store_sales::@ss_sales_price)) : DECIMAL
      duck.join inner @store_sales::@ss_sold_date_sk = @date_dim::@d_date_sk : BOOLEAN
      tuples.return
    } attributes {rows = 200.0 : f64}
    %3 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %8 = dbq.join inner %6, %3  on [@t6::@c0] = [@store::@s_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 102.0 : f64, pg_method = "merge"}
    %9 = dbq.join inner %7, %8  on [@t7::@c0] = [@store::@s_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 23274.0 : f64, pg_method = "merge_materialize"}
    %10 = dbq.join inner %2, %9  on [@item::@i_item_sk] = [@t7::@c1] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8], rows = 23274.0 : f64, pg_method = "nested_loop"}
    %11 = dbq.aggregate %10 [] computes : [@out::@s_store_name({type = VARCHAR}),@out::@i_item_desc({type = VARCHAR}),@out::@revenue({type = DECIMAL}),@out::@i_current_price({type = DECIMAL}),@out::@i_wholesale_cost({type = DECIMAL}),@out::@i_brand({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store::@s_store_name : VARCHAR
      duck.projection @item::@i_item_desc : VARCHAR
      duck.projection @t7::@c2 : DECIMAL
      duck.projection @item::@i_current_price : DECIMAL
      duck.projection @item::@i_wholesale_cost : DECIMAL
      duck.projection @item::@i_brand : VARCHAR
      duck.filter @t7::@c2 <= (0.1 * @t6::@c1) : BOOLEAN
      tuples.return
    }
    dbq.result %11 [@out::@s_store_name,@out::@i_item_desc,@out::@revenue,@out::@i_current_price,@out::@i_wholesale_cost,@out::@i_brand] => ["s_store_name", "i_item_desc", "revenue", "i_current_price", "i_wholesale_cost", "i_brand"] {result_id = 0 : i32, workers = 2}
    return
  }
}
