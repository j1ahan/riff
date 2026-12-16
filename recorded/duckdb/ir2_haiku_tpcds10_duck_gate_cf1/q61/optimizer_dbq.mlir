module {
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_gmt_offset = DECIMAL(5,2)}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_category = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @promotion {columns = {p_channel_dmail = VARCHAR, p_channel_email = VARCHAR, p_channel_tv = VARCHAR, p_promo_sk = INTEGER}}
  dbq.table @store {columns = {s_gmt_offset = DECIMAL(5,2), s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_ext_sales_price = DECIMAL(7,2), ss_item_sk = INTEGER, ss_promo_sk = INTEGER, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL(7,2)}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_promo_sk => @store_sales::@ss_promo_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %1 = dbq.scan  {table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_gmt_offset => @store::@s_gmt_offset({type = DECIMAL(5,2)}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 500.0 : f64, table_identifier = "promotion", total_rows = 500.0 : f64} strategy = full columns: {p_channel_dmail => @promotion::@p_channel_dmail({type = VARCHAR}), p_channel_email => @promotion::@p_channel_email({type = VARCHAR}), p_channel_tv => @promotion::@p_channel_tv({type = VARCHAR}), p_promo_sk => @promotion::@p_promo_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %4 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 41667.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_gmt_offset => @customer_address::@ca_gmt_offset({type = DECIMAL(5,2)})}
    %6 = dbq.scan  {rows = 9273.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_category => @item::@i_category({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %7 = dbq.scan  {table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales_2::@ss_customer_sk({type = INTEGER}), ss_ext_sales_price => @store_sales_2::@ss_ext_sales_price({type = DECIMAL(7,2)}), ss_item_sk => @store_sales_2::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales_2::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales_2::@ss_store_sk({type = INTEGER})}
    %8 = dbq.scan  {table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_gmt_offset => @store_2::@s_gmt_offset({type = DECIMAL(5,2)}), s_store_sk => @store_2::@s_store_sk({type = INTEGER})}
    %9 = dbq.scan  {table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_moy => @date_dim_2::@d_moy({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %10 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @customer_2::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @customer_2::@c_customer_sk({type = INTEGER})}
    %11 = dbq.scan  {rows = 41667.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address_2::@ca_address_sk({type = INTEGER}), ca_gmt_offset => @customer_address_2::@ca_gmt_offset({type = DECIMAL(5,2)})}
    %12 = dbq.scan  {table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_category => @item_2::@i_category({type = VARCHAR}), i_item_sk => @item_2::@i_item_sk({type = INTEGER})}
    %13 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %14 = dbq.fence %13, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %15 = dbq.fence %14, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %16 = dbq.fence %15, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %17 = dbq.fence %16, %5 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %18 = dbq.fence %17, %6 computes : [@t7::@c0({type = DECIMAL(38,2)}),@t9::@c0({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection promotions : DECIMAL(38,2)
      duck.aggregate sum(@store_sales::@ss_ext_sales_price) : DECIMAL(38,2)
      duck.filter (@store_sales::@ss_sold_date_sk = @date_dim::@d_date_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_store_sk = @store::@s_store_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_promo_sk = @promotion::@p_promo_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_customer_sk = @customer::@c_customer_sk) : BOOLEAN
      duck.filter (@customer_address::@ca_address_sk = @customer::@c_current_addr_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_item_sk = @item::@i_item_sk) : BOOLEAN
      duck.filter (CAST(@customer_address::@ca_gmt_offset AS DECIMAL(12,2)) = CAST(-7 AS DECIMAL(12,2))) : BOOLEAN
      duck.filter (@item::@i_category = CAST('Books' AS VARCHAR)) : BOOLEAN
      duck.filter ((@promotion::@p_channel_dmail = CAST('Y' AS VARCHAR)) OR (@promotion::@p_channel_email = CAST('Y' AS VARCHAR)) OR (@promotion::@p_channel_tv = CAST('Y' AS VARCHAR))) : BOOLEAN
      duck.filter (CAST(@store::@s_gmt_offset AS DECIMAL(12,2)) = CAST(-7 AS DECIMAL(12,2))) : BOOLEAN
      duck.filter (@date_dim::@d_year = CAST(2001 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim::@d_moy = CAST(12 AS INTEGER)) : BOOLEAN
      tuples.return
    }
    %19 = dbq.fence %7, %8 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %20 = dbq.fence %19, %9 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %21 = dbq.fence %20, %10 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %22 = dbq.fence %21, %11 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %23 = dbq.fence %22, %12 computes : [@t19::@c0({type = DECIMAL(38,2)}),@t21::@c0({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection total : DECIMAL(38,2)
      duck.aggregate sum(@store_sales_2::@ss_ext_sales_price) : DECIMAL(38,2)
      duck.filter (@store_sales_2::@ss_sold_date_sk = @date_dim_2::@d_date_sk) : BOOLEAN
      duck.filter (@store_sales_2::@ss_store_sk = @store_2::@s_store_sk) : BOOLEAN
      duck.filter (@store_sales_2::@ss_customer_sk = @customer_2::@c_customer_sk) : BOOLEAN
      duck.filter (@customer_address_2::@ca_address_sk = @customer_2::@c_current_addr_sk) : BOOLEAN
      duck.filter (@store_sales_2::@ss_item_sk = @item_2::@i_item_sk) : BOOLEAN
      duck.filter (CAST(@customer_address_2::@ca_gmt_offset AS DECIMAL(12,2)) = CAST(-7 AS DECIMAL(12,2))) : BOOLEAN
      duck.filter (@item_2::@i_category = CAST('Books' AS VARCHAR)) : BOOLEAN
      duck.filter (CAST(@store_2::@s_gmt_offset AS DECIMAL(12,2)) = CAST(-7 AS DECIMAL(12,2))) : BOOLEAN
      duck.filter (@date_dim_2::@d_year = CAST(2001 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_2::@d_moy = CAST(12 AS INTEGER)) : BOOLEAN
      tuples.return
    }
    %24 = dbq.fence %18, %23 computes : [@out::@promotions({type = DECIMAL(38,2)}),@out::@total({type = DECIMAL(38,2)}),@out::@__CAST_CAST_promotions_AS_DECIMAL_15_4___AS_DOUBLE____CAST_CAST_total_AS_DECIMAL_15_4___AS_DOUBLE_____CAST_100_AS_DOUBLE__({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t7::@c0 : DECIMAL(38,2)
      duck.projection @t19::@c0 : DECIMAL(38,2)
      duck.projection ((CAST(CAST(@t7::@c0 AS DECIMAL(15,4)) AS DOUBLE) / CAST(CAST(@t19::@c0 AS DECIMAL(15,4)) AS DOUBLE)) * CAST(100 AS DOUBLE)) : DOUBLE
      tuples.return
    }
    dbq.result %24 [@out::@promotions,@out::@total,@out::@__CAST_CAST_promotions_AS_DECIMAL_15_4___AS_DOUBLE____CAST_CAST_total_AS_DECIMAL_15_4___AS_DOUBLE_____CAST_100_AS_DOUBLE__] => ["promotions", "total", "__CAST_CAST_promotions_AS_DECIMAL_15_4___AS_DOUBLE____CAST_CAST_total_AS_DECIMAL_15_4___AS_DOUBLE_____CAST_100_AS_DOUBLE__"] {result_id = 0 : i32, workers = 8}
    return
  }
}
