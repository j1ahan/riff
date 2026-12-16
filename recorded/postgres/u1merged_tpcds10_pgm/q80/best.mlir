module {
  dbq.table @catalog_page {columns = {cp_catalog_page_id = VARCHAR, cp_catalog_page_sk = INTEGER}}
  dbq.table @catalog_returns {columns = {cr_item_sk = INTEGER, cr_order_number = INTEGER}}
  dbq.table @catalog_sales {columns = {cs_catalog_page_sk = INTEGER, cs_item_sk = INTEGER, cs_order_number = INTEGER, cs_promo_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @item {columns = {i_current_price = DECIMAL, i_item_sk = INTEGER}}
  dbq.table @promotion {columns = {p_channel_tv = VARCHAR, p_promo_sk = INTEGER}}
  dbq.table @store {columns = {s_store_id = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_returns {columns = {sr_item_sk = INTEGER, sr_ticket_number = INTEGER}}
  dbq.table @store_sales {columns = {ss_item_sk = INTEGER, ss_promo_sk = INTEGER, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER, ss_ticket_number = INTEGER}}
  dbq.table @web_returns {columns = {wr_item_sk = INTEGER, wr_order_number = INTEGER}}
  dbq.table @web_sales {columns = {ws_item_sk = INTEGER, ws_order_number = INTEGER, ws_promo_sk = INTEGER, ws_sold_date_sk = INTEGER, ws_web_site_sk = INTEGER}}
  dbq.table @web_site {columns = {web_site_id = VARCHAR, web_site_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 12000.0 : f64, table_identifier = "catalog_page", total_rows = 12000.0 : f64, pg_access = "index", pg_index = "catalog_page_pkey", pg_indexes = "catalog_page_pkey on (cp_catalog_page_sk)"} strategy = full columns: {cp_catalog_page_id => @catalog_page::@cp_catalog_page_id({type = VARCHAR}), cp_catalog_page_sk => @catalog_page::@cp_catalog_page_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 1439749.0 : f64, table_identifier = "catalog_returns", total_rows = 1439749.0 : f64, pg_access = "index", pg_index = "catalog_returns_pkey", pg_indexes = "catalog_returns_pkey on (cr_item_sk cr_order_number)"} strategy = full columns: {cr_item_sk => @catalog_returns::@cr_item_sk({type = INTEGER}), cr_order_number => @catalog_returns::@cr_order_number({type = INTEGER})}
    %2 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "seq", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_catalog_page_sk => @catalog_sales::@cs_catalog_page_sk({type = INTEGER}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_order_number => @catalog_sales::@cs_order_number({type = INTEGER}), cs_promo_sk => @catalog_sales::@cs_promo_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(d_date >= '2000-08-22') AND (d_date <= '2000-09-21 00:00:00' without time zone)"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["(d_date >= '2000-08-22') AND (d_date <= '2000-09-21 00:00:00' without time zone)"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim_1::@d_date({type = DATE}), d_date_sk => @date_dim_1::@d_date_sk({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(d_date >= '2000-08-22') AND (d_date <= '2000-09-21 00:00:00' without time zone)"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim_2::@d_date({type = DATE}), d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["i_current_price > '50'"], rows = 5682.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_current_price => @item::@i_current_price({type = DECIMAL}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["i_current_price > '50'"], rows = 5682.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_current_price => @item_1::@i_current_price({type = DECIMAL}), i_item_sk => @item_1::@i_item_sk({type = INTEGER})}
    %8 = dbq.scan  {pushdown = ["i_current_price > '50'"], rows = 5682.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_current_price => @item_2::@i_current_price({type = DECIMAL}), i_item_sk => @item_2::@i_item_sk({type = INTEGER})}
    %9 = dbq.scan  {pushdown = ["p_channel_tv = 'N'"], rows = 492.0 : f64, table_identifier = "promotion", total_rows = 500.0 : f64, pg_access = "index", pg_index = "promotion_pkey", pg_indexes = "promotion_pkey on (p_promo_sk)"} strategy = full columns: {p_channel_tv => @promotion::@p_channel_tv({type = VARCHAR}), p_promo_sk => @promotion::@p_promo_sk({type = INTEGER})}
    %10 = dbq.scan  {pushdown = ["p_channel_tv = 'N'"], rows = 492.0 : f64, table_identifier = "promotion", total_rows = 500.0 : f64, pg_access = "seq", pg_indexes = "promotion_pkey on (p_promo_sk)"} strategy = full columns: {p_channel_tv => @promotion_1::@p_channel_tv({type = VARCHAR}), p_promo_sk => @promotion_1::@p_promo_sk({type = INTEGER})}
    %11 = dbq.scan  {pushdown = ["p_channel_tv = 'N'"], rows = 492.0 : f64, table_identifier = "promotion", total_rows = 500.0 : f64, pg_access = "index", pg_index = "promotion_pkey", pg_indexes = "promotion_pkey on (p_promo_sk)"} strategy = full columns: {p_channel_tv => @promotion_2::@p_channel_tv({type = VARCHAR}), p_promo_sk => @promotion_2::@p_promo_sk({type = INTEGER})}
    %12 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_store_id => @store::@s_store_id({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %13 = dbq.scan  {rows = 2875438.0 : f64, table_identifier = "store_returns", total_rows = 2875438.0 : f64, pg_access = "index", pg_index = "store_returns_pkey", pg_indexes = "store_returns_pkey on (sr_item_sk sr_ticket_number)"} strategy = full columns: {sr_item_sk => @store_returns::@sr_item_sk({type = INTEGER}), sr_ticket_number => @store_returns::@sr_ticket_number({type = INTEGER})}
    %14 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_promo_sk => @store_sales::@ss_promo_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %15 = dbq.scan  {rows = 719217.0 : f64, table_identifier = "web_returns", total_rows = 719217.0 : f64, pg_access = "index", pg_index = "web_returns_pkey", pg_indexes = "web_returns_pkey on (wr_item_sk wr_order_number)"} strategy = full columns: {wr_item_sk => @web_returns::@wr_item_sk({type = INTEGER}), wr_order_number => @web_returns::@wr_order_number({type = INTEGER})}
    %16 = dbq.scan  {rows = 7197632.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "seq", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_order_number => @web_sales::@ws_order_number({type = INTEGER}), ws_promo_sk => @web_sales::@ws_promo_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER}), ws_web_site_sk => @web_sales::@ws_web_site_sk({type = INTEGER})}
    %17 = dbq.scan  {rows = 42.0 : f64, table_identifier = "web_site", total_rows = 42.0 : f64, pg_access = "seq", pg_indexes = "web_site_pkey on (web_site_sk)"} strategy = full columns: {web_site_id => @web_site::@web_site_id({type = VARCHAR}), web_site_sk => @web_site::@web_site_sk({type = INTEGER})}
    %18 = dbq.fence %14, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales::@ss_sold_date_sk = @date_dim::@d_date_sk : BOOLEAN
      tuples.return
    }
    %19 = dbq.fence %18, %12 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales::@ss_store_sk = @store::@s_store_sk : BOOLEAN
      tuples.return
    }
    %20 = dbq.fence %19, %6 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @item::@i_item_sk = @store_sales::@ss_item_sk : BOOLEAN
      tuples.return
    }
    %21 = dbq.fence %20, %9 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @promotion::@p_promo_sk = @store_sales::@ss_promo_sk : BOOLEAN
      tuples.return
    }
    %22 = dbq.fence %21, %13 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join left @store_sales::@ss_item_sk = @store_returns::@sr_item_sk : BOOLEAN
      duck.join left @store_sales::@ss_ticket_number = @store_returns::@sr_ticket_number : BOOLEAN
      tuples.return
    } attributes {pg_method = "nested_loop", pg_build = "right"}
    %23 = dbq.fence %2, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @catalog_sales::@cs_sold_date_sk = @date_dim_1::@d_date_sk : BOOLEAN
      tuples.return
    }
    %24 = dbq.fence %23, %7 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @item_1::@i_item_sk = @catalog_sales::@cs_item_sk : BOOLEAN
      tuples.return
    }
    %25 = dbq.fence %24, %0 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @catalog_page::@cp_catalog_page_sk = @catalog_sales::@cs_catalog_page_sk : BOOLEAN
      tuples.return
    }
    %26 = dbq.fence %25, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join left @catalog_sales::@cs_item_sk = @catalog_returns::@cr_item_sk : BOOLEAN
      duck.join left @catalog_sales::@cs_order_number = @catalog_returns::@cr_order_number : BOOLEAN
      tuples.return
    } attributes {pg_method = "nested_loop", pg_build = "right"}
    %27 = dbq.fence %26, %10 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @catalog_sales::@cs_promo_sk = @promotion_1::@p_promo_sk : BOOLEAN
      tuples.return
    }
    %28 = dbq.fence %22, %27 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %29 = dbq.fence %16, %5 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @web_sales::@ws_sold_date_sk = @date_dim_2::@d_date_sk : BOOLEAN
      tuples.return
    }
    %30 = dbq.fence %29, %8 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @item_2::@i_item_sk = @web_sales::@ws_item_sk : BOOLEAN
      tuples.return
    }
    %31 = dbq.fence %30, %11 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @promotion_2::@p_promo_sk = @web_sales::@ws_promo_sk : BOOLEAN
      tuples.return
    }
    %32 = dbq.fence %31, %15 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join left @web_sales::@ws_item_sk = @web_returns::@wr_item_sk : BOOLEAN
      duck.join left @web_sales::@ws_order_number = @web_returns::@wr_order_number : BOOLEAN
      tuples.return
    } attributes {pg_method = "nested_loop", pg_build = "right"}
    %33 = dbq.fence %32, %17 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @web_sales::@ws_web_site_sk = @web_site::@web_site_sk : BOOLEAN
      tuples.return
    }
    %34 = dbq.fence %28, %33 computes : [@out::@channel({type = VARCHAR}),@out::@id({type = VARCHAR}),@out::@sales({type = DECIMAL}),@out::@returns({type = DECIMAL}),@out::@profit({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate 'store channel' : VARCHAR
      duck.aggregate 'store' || ssr.store_id : VARCHAR
      duck.aggregate sumssr.sales : DECIMAL
      duck.aggregate sumssr.returns : DECIMAL
      duck.aggregate sumssr.profit : DECIMAL
      tuples.return
    }
    dbq.result %34 [@out::@channel,@out::@id,@out::@sales,@out::@returns,@out::@profit] => ["channel", "id", "sales", "returns", "profit"] {result_id = 0 : i32, workers = 2}
    return
  }
}
