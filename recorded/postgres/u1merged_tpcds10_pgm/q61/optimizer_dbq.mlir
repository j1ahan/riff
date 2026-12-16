module {
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_gmt_offset = DECIMAL}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_category = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @promotion {columns = {p_channel_dmail = VARCHAR, p_channel_email = VARCHAR, p_channel_tv = VARCHAR, p_promo_sk = INTEGER}}
  dbq.table @store {columns = {s_gmt_offset = DECIMAL, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_ext_sales_price = DECIMAL, ss_item_sk = INTEGER, ss_promo_sk = INTEGER, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64, pg_access = "index", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_customer_sk)"} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64, pg_access = "index", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_customer_sk)"} strategy = full columns: {c_current_addr_sk => @customer_1::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @customer_1::@c_customer_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["ca_gmt_offset = '-7'"], rows = 27433.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "index", pg_index = "customer_address_pkey", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_gmt_offset => @customer_address::@ca_gmt_offset({type = DECIMAL})}
    %3 = dbq.scan  {pushdown = ["ca_gmt_offset = '-7'"], rows = 27433.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "index", pg_index = "customer_address_pkey", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @customer_address_1::@ca_address_sk({type = INTEGER}), ca_gmt_offset => @customer_address_1::@ca_gmt_offset({type = DECIMAL})}
    %4 = dbq.scan  {pushdown = ["(d_year = 2001) AND (d_moy = 12)"], rows = 30.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(d_year = 2001) AND (d_moy = 12)"], rows = 30.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim_1::@d_date_sk({type = INTEGER}), d_moy => @date_dim_1::@d_moy({type = INTEGER}), d_year => @date_dim_1::@d_year({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["i_category = 'Books'"], rows = 9833.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_category => @item::@i_category({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["i_category = 'Books'"], rows = 9833.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_category => @item_1::@i_category({type = VARCHAR}), i_item_sk => @item_1::@i_item_sk({type = INTEGER})}
    %8 = dbq.scan  {pushdown = ["(p_channel_dmail = 'Y') OR (p_channel_email = 'Y') OR (p_channel_tv = 'Y')"], rows = 251.0 : f64, table_identifier = "promotion", total_rows = 500.0 : f64, pg_access = "index", pg_index = "promotion_pkey", pg_indexes = "promotion_pkey on (p_promo_sk)"} strategy = full columns: {p_channel_dmail => @promotion::@p_channel_dmail({type = VARCHAR}), p_channel_email => @promotion::@p_channel_email({type = VARCHAR}), p_channel_tv => @promotion::@p_channel_tv({type = VARCHAR}), p_promo_sk => @promotion::@p_promo_sk({type = INTEGER})}
    %9 = dbq.scan  {pushdown = ["s_gmt_offset = '-7'"], rows = 1.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "index", pg_index = "store_pkey", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_gmt_offset => @store::@s_gmt_offset({type = DECIMAL}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %10 = dbq.scan  {pushdown = ["s_gmt_offset = '-7'"], rows = 1.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_gmt_offset => @store_1::@s_gmt_offset({type = DECIMAL}), s_store_sk => @store_1::@s_store_sk({type = INTEGER})}
    %11 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_promo_sk => @store_sales::@ss_promo_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %12 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_customer_sk => @store_sales_1::@ss_customer_sk({type = INTEGER}), ss_ext_sales_price => @store_sales_1::@ss_ext_sales_price({type = DECIMAL}), ss_item_sk => @store_sales_1::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales_1::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales_1::@ss_store_sk({type = INTEGER})}
    %13 = dbq.join inner %4, %11  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 11315.0 : f64, pg_method = "hash"}
    %14 = dbq.join inner %8, %13  on [@promotion::@p_promo_sk] = [@store_sales::@ss_promo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5417.0 : f64, pg_method = "nested_loop_memoize"}
    %15 = dbq.join inner %6, %14  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 522.0 : f64, pg_method = "nested_loop"}
    %16 = dbq.join inner %0, %15  on [@customer::@c_customer_sk] = [@store_sales::@ss_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 499.0 : f64, pg_method = "nested_loop"}
    %17 = dbq.join inner %2, %16  on [@customer_address::@ca_address_sk] = [@customer::@c_current_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 55.0 : f64, pg_method = "nested_loop"}
    %18 = dbq.join inner %9, %17  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %19 = dbq.join inner %5, %12  on [@date_dim_1::@d_date_sk] = [@store_sales_1::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 11315.0 : f64, pg_method = "hash"}
    %20 = dbq.join inner %7, %19  on [@item_1::@i_item_sk] = [@store_sales_1::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1091.0 : f64, pg_method = "nested_loop"}
    %21 = dbq.join inner %1, %20  on [@customer_1::@c_customer_sk] = [@store_sales_1::@ss_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1043.0 : f64, pg_method = "nested_loop"}
    %22 = dbq.join inner %3, %21  on [@customer_address_1::@ca_address_sk] = [@customer_1::@c_current_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 114.0 : f64, pg_method = "nested_loop"}
    %23 = dbq.join inner %10, %22  on [@store_1::@s_store_sk] = [@store_sales_1::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "hash"}
    %24 = dbq.fence %18, %23 computes : [@out::@promotions({type = DECIMAL}),@out::@total({type = DECIMAL}),@out::@_column_({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection sum@store_sales::@ss_ext_sales_price : DECIMAL
      duck.projection sum@store_sales_1::@ss_ext_sales_price : DECIMAL
      duck.projection (((sum@store_sales::@ss_ext_sales_price)) / ((sum@store_sales_1::@ss_ext_sales_price))) * '100' : DECIMAL
      tuples.return
    }
    dbq.result %24 [@out::@promotions,@out::@total,@out::@_column_] => ["promotions", "total", "_column_"] {result_id = 0 : i32, workers = 2}
    return
  }
}
