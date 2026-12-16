module {
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_gmt_offset = DECIMAL}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_category = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @promotion {columns = {p_channel_dmail = VARCHAR, p_channel_email = VARCHAR, p_channel_tv = VARCHAR, p_promo_sk = INTEGER}}
  dbq.table @store {columns = {s_gmt_offset = DECIMAL, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_ext_sales_price = DECIMAL, ss_item_sk = INTEGER, ss_promo_sk = INTEGER, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @customer_2::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @customer_2::@c_customer_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["ca_gmt_offset = Decimal128(Some(-700),5,2)"], rows = 50000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_gmt_offset => @customer_address::@ca_gmt_offset({type = DECIMAL})}
    %3 = dbq.scan  {pushdown = ["ca_gmt_offset = Decimal128(Some(-700),5,2)"], rows = 50000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address_2::@ca_address_sk({type = INTEGER}), ca_gmt_offset => @customer_address_2::@ca_gmt_offset({type = DECIMAL})}
    %4 = dbq.scan  {pushdown = ["(d_year = Int32(2001)) AND (d_moy = Int32(12))"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(d_year = Int32(2001)) AND (d_moy = Int32(12))"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_moy => @date_dim_2::@d_moy({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["i_category = Utf8('Books')"], rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_category => @item::@i_category({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["i_category = Utf8('Books')"], rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_category => @item_2::@i_category({type = VARCHAR}), i_item_sk => @item_2::@i_item_sk({type = INTEGER})}
    %8 = dbq.scan  {pushdown = ["p_channel_dmail = Utf8('Y') OR p_channel_email = Utf8('Y') OR p_channel_tv = Utf8('Y')"], rows = 100.0 : f64, table_identifier = "promotion", total_rows = 500.0 : f64} strategy = full columns: {p_channel_dmail => @promotion::@p_channel_dmail({type = VARCHAR}), p_channel_email => @promotion::@p_channel_email({type = VARCHAR}), p_channel_tv => @promotion::@p_channel_tv({type = VARCHAR}), p_promo_sk => @promotion::@p_promo_sk({type = INTEGER})}
    %9 = dbq.scan  {pushdown = ["s_gmt_offset = Decimal128(Some(-700),5,2)"], rows = 21.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_gmt_offset => @store::@s_gmt_offset({type = DECIMAL}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %10 = dbq.scan  {pushdown = ["s_gmt_offset = Decimal128(Some(-700),5,2)"], rows = 21.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_gmt_offset => @store_2::@s_gmt_offset({type = DECIMAL}), s_store_sk => @store_2::@s_store_sk({type = INTEGER})}
    %11 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_promo_sk => @store_sales::@ss_promo_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %12 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales_2::@ss_customer_sk({type = INTEGER}), ss_ext_sales_price => @store_sales_2::@ss_ext_sales_price({type = DECIMAL}), ss_item_sk => @store_sales_2::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales_2::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales_2::@ss_store_sk({type = INTEGER})}
    %13 = dbq.join inner %9, %11  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6048208.0 : f64}
    %14 = dbq.join inner %8, %13  on [@promotion::@p_promo_sk] = [@store_sales::@ss_promo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1209641.0 : f64}
    %15 = dbq.join inner %4, %14  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1209641.0 : f64}
    %16 = dbq.join inner %15, %0  on [@store_sales::@ss_customer_sk] = [@customer::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1209641.0 : f64}
    %17 = dbq.join inner %2, %16  on [@customer_address::@ca_address_sk] = [@customer::@c_current_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 241928.0 : f64}
    %18 = dbq.join inner %6, %17  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 48385.0 : f64}
    %19 = dbq.fence %18 computes : [@t13::@c0({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: promotional_sales : VARCHAR
      duck.projection sum(store_sales.ss_ext_sales_price) AS promotions : DECIMAL
      duck.aggregate sum(@store_sales::@ss_ext_sales_price) : DECIMAL
      duck.projection @store_sales::@ss_ext_sales_price : DECIMAL
      tuples.return
    }
    %20 = dbq.join inner %10, %12  on [@store_2::@s_store_sk] = [@store_sales_2::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6048208.0 : f64}
    %21 = dbq.join inner %5, %20  on [@date_dim_2::@d_date_sk] = [@store_sales_2::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 102624.0 : f64}
    %22 = dbq.join inner %21, %1  on [@store_sales_2::@ss_customer_sk] = [@customer_2::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 102624.0 : f64}
    %23 = dbq.join inner %3, %22  on [@customer_address_2::@ca_address_sk] = [@customer_2::@c_current_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 50000.0 : f64}
    %24 = dbq.join inner %7, %23  on [@item_2::@i_item_sk] = [@store_sales_2::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 20400.0 : f64}
    %25 = dbq.fence %24 computes : [@t14::@c0({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: all_sales : VARCHAR
      duck.projection sum(store_sales.ss_ext_sales_price) AS total : DECIMAL
      duck.aggregate sum(@store_sales_2::@ss_ext_sales_price) : DECIMAL
      duck.projection @store_sales_2::@ss_ext_sales_price : DECIMAL
      tuples.return
    }
    %26 = dbq.fence %19, %25 computes : [@out::@promotions({type = DECIMAL}),@out::@total({type = DECIMAL}),@out::@promotional_sales_promotions___all_sales_total___Int64_100_({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: promotional_sales.promotions ASC NULLS LAST, all_sales.total ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection @t13::@c0 : DECIMAL
      duck.projection @t14::@c0 : DECIMAL
      duck.projection CAST(@t13::@c0 AS Decimal128(15, 4)) / CAST(@t14::@c0 AS Decimal128(15, 4)) * Decimal128(Some(100),20,0) AS promotional_sales.promotions / all_sales.total * Int64(100) : DECIMAL
      duck.join inner Cross Join:  : VARCHAR
      tuples.return
    }
    dbq.result %26 [@out::@promotions,@out::@total,@out::@promotional_sales_promotions___all_sales_total___Int64_100_] => ["promotions", "total", "promotional_sales_promotions___all_sales_total___Int64_100_"] {result_id = 0 : i32, workers = 8}
    return
  }
}
