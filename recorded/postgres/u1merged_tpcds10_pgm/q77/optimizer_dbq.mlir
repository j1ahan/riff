module {
  dbq.table @catalog_returns {columns = {cr_call_center_sk = INTEGER, cr_net_loss = DECIMAL, cr_return_amount = DECIMAL, cr_returned_date_sk = INTEGER}}
  dbq.table @catalog_sales {columns = {cs_call_center_sk = INTEGER, cs_ext_sales_price = DECIMAL, cs_net_profit = DECIMAL, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @store {columns = {s_store_sk = INTEGER}}
  dbq.table @store_returns {columns = {sr_net_loss = DECIMAL, sr_return_amt = DECIMAL, sr_returned_date_sk = INTEGER, sr_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_ext_sales_price = DECIMAL, ss_net_profit = DECIMAL, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  dbq.table @web_page {columns = {wp_web_page_sk = INTEGER}}
  dbq.table @web_returns {columns = {wr_net_loss = DECIMAL, wr_return_amt = DECIMAL, wr_returned_date_sk = INTEGER, wr_web_page_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = DECIMAL, ws_net_profit = DECIMAL, ws_sold_date_sk = INTEGER, ws_web_page_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1439749.0 : f64, table_identifier = "catalog_returns", total_rows = 1439749.0 : f64, pg_access = "seq", pg_indexes = "catalog_returns_pkey on (cr_item_sk cr_order_number)"} strategy = full columns: {cr_call_center_sk => @catalog_returns::@cr_call_center_sk({type = INTEGER}), cr_net_loss => @catalog_returns::@cr_net_loss({type = DECIMAL}), cr_return_amount => @catalog_returns::@cr_return_amount({type = DECIMAL}), cr_returned_date_sk => @catalog_returns::@cr_returned_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "seq", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_call_center_sk => @catalog_sales::@cs_call_center_sk({type = INTEGER}), cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL}), cs_net_profit => @catalog_sales::@cs_net_profit({type = DECIMAL}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(d_date >= '2001-08-29') AND (d_date <= '2001-09-28 00:00:00' without time zone)"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(d_date >= '2001-08-29') AND (d_date <= '2001-09-28 00:00:00' without time zone)"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim_1::@d_date({type = DATE}), d_date_sk => @date_dim_1::@d_date_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["(d_date >= '2001-08-29') AND (d_date <= '2001-09-28 00:00:00' without time zone)"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim_2::@d_date({type = DATE}), d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(d_date >= '2001-08-29') AND (d_date <= '2001-09-28 00:00:00' without time zone)"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim_3::@d_date({type = DATE}), d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["(d_date >= '2001-08-29') AND (d_date <= '2001-09-28 00:00:00' without time zone)"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim_4::@d_date({type = DATE}), d_date_sk => @date_dim_4::@d_date_sk({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["(d_date >= '2001-08-29') AND (d_date <= '2001-09-28 00:00:00' without time zone)"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim_5::@d_date({type = DATE}), d_date_sk => @date_dim_5::@d_date_sk({type = INTEGER})}
    %8 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %9 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_store_sk => @store_1::@s_store_sk({type = INTEGER})}
    %10 = dbq.scan  {rows = 2875438.0 : f64, table_identifier = "store_returns", total_rows = 2875438.0 : f64, pg_access = "seq", pg_indexes = "store_returns_pkey on (sr_item_sk sr_ticket_number)"} strategy = full columns: {sr_net_loss => @store_returns::@sr_net_loss({type = DECIMAL}), sr_return_amt => @store_returns::@sr_return_amt({type = DECIMAL}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk({type = INTEGER}), sr_store_sk => @store_returns::@sr_store_sk({type = INTEGER})}
    %11 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL}), ss_net_profit => @store_sales::@ss_net_profit({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %12 = dbq.scan  {rows = 200.0 : f64, table_identifier = "web_page", total_rows = 200.0 : f64, pg_access = "seq", pg_indexes = "web_page_pkey on (wp_web_page_sk)"} strategy = full columns: {wp_web_page_sk => @web_page::@wp_web_page_sk({type = INTEGER})}
    %13 = dbq.scan  {rows = 200.0 : f64, table_identifier = "web_page", total_rows = 200.0 : f64, pg_access = "seq", pg_indexes = "web_page_pkey on (wp_web_page_sk)"} strategy = full columns: {wp_web_page_sk => @web_page_1::@wp_web_page_sk({type = INTEGER})}
    %14 = dbq.scan  {rows = 719217.0 : f64, table_identifier = "web_returns", total_rows = 719217.0 : f64, pg_access = "seq", pg_indexes = "web_returns_pkey on (wr_item_sk wr_order_number)"} strategy = full columns: {wr_net_loss => @web_returns::@wr_net_loss({type = DECIMAL}), wr_return_amt => @web_returns::@wr_return_amt({type = DECIMAL}), wr_returned_date_sk => @web_returns::@wr_returned_date_sk({type = INTEGER}), wr_web_page_sk => @web_returns::@wr_web_page_sk({type = INTEGER})}
    %15 = dbq.scan  {rows = 7197632.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "seq", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL}), ws_net_profit => @web_sales::@ws_net_profit({type = DECIMAL}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER}), ws_web_page_sk => @web_sales::@ws_web_page_sk({type = INTEGER})}
    %16 = dbq.join inner %2, %11  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 11692.0 : f64, pg_method = "hash"}
    %17 = dbq.join inner %8, %16  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 11169.0 : f64, pg_method = "hash"}
    %18 = dbq.join inner %3, %10  on [@date_dim_1::@d_date_sk] = [@store_returns::@sr_returned_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1178.0 : f64, pg_method = "hash"}
    %19 = dbq.join inner %9, %18  on [@store_1::@s_store_sk] = [@store_returns::@sr_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1136.0 : f64, pg_method = "hash"}
    %20 = dbq.fence %17, %19 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join left @store::@s_store_sk = @store_1::@s_store_sk : BOOLEAN
      tuples.return
    } attributes {pg_method = "merge", pg_build = "right"}
    %21 = dbq.join inner %4, %1  on [@date_dim_2::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6082.0 : f64, pg_method = "hash"}
    %22 = dbq.join inner %5, %0  on [@date_dim_3::@d_date_sk] = [@catalog_returns::@cr_returned_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 611.0 : f64, pg_method = "hash"}
    %23 = dbq.fence %21, %22 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %24 = dbq.fence %20, %23 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %25 = dbq.join inner %6, %15  on [@date_dim_4::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3054.0 : f64, pg_method = "hash"}
    %26 = dbq.join inner %12, %25  on [@web_page::@wp_web_page_sk] = [@web_sales::@ws_web_page_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3053.0 : f64, pg_method = "hash"}
    %27 = dbq.join inner %7, %14  on [@date_dim_5::@d_date_sk] = [@web_returns::@wr_returned_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 291.0 : f64, pg_method = "hash"}
    %28 = dbq.join inner %13, %27  on [@web_page_1::@wp_web_page_sk] = [@web_returns::@wr_web_page_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 277.0 : f64, pg_method = "hash"}
    %29 = dbq.fence %26, %28 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join left @web_page::@wp_web_page_sk = @web_page_1::@wp_web_page_sk : BOOLEAN
      tuples.return
    } attributes {pg_method = "merge", pg_build = "right"}
    %30 = dbq.fence %24, %29 computes : [@out::@channel({type = VARCHAR}),@out::@id({type = INTEGER}),@out::@sales({type = DECIMAL}),@out::@returns({type = DECIMAL}),@out::@profit({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate 'store channel' : VARCHAR
      duck.aggregate @store::@s_store_sk : INTEGER
      duck.aggregate sum((sum@store_sales::@ss_ext_sales_price)) : DECIMAL
      duck.aggregate sum((COALESCE((sum@store_returns::@sr_return_amt), '0'))) : DECIMAL
      duck.aggregate sum((((sum@store_sales::@ss_net_profit) - COALESCE((sum@store_returns::@sr_net_loss), '0')))) : DECIMAL
      tuples.return
    }
    dbq.result %30 [@out::@channel,@out::@id,@out::@sales,@out::@returns,@out::@profit] => ["channel", "id", "sales", "returns", "profit"] {result_id = 0 : i32, workers = 2}
    return
  }
}
