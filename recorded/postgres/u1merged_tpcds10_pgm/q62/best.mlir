module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER}}
  dbq.table @ship_mode {columns = {sm_ship_mode_sk = INTEGER, sm_type = VARCHAR}}
  dbq.table @warehouse {columns = {w_warehouse_name = VARCHAR, w_warehouse_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_ship_date_sk = INTEGER, ws_ship_mode_sk = INTEGER, ws_sold_date_sk = INTEGER, ws_warehouse_sk = INTEGER, ws_web_site_sk = INTEGER}}
  dbq.table @web_site {columns = {web_name = VARCHAR, web_site_sk = INTEGER}}
  func.func @main() {
    %2 = dbq.scan  {rows = 10.0 : f64, table_identifier = "warehouse", total_rows = 10.0 : f64, pg_access = "seq", pg_indexes = "warehouse_pkey on (w_warehouse_sk)"} strategy = full columns: {w_warehouse_name => @warehouse::@w_warehouse_name({type = VARCHAR}), w_warehouse_sk => @warehouse::@w_warehouse_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 20.0 : f64, table_identifier = "ship_mode", total_rows = 20.0 : f64, pg_access = "index", pg_index = "ship_mode_pkey", pg_indexes = "ship_mode_pkey on (sm_ship_mode_sk)"} strategy = full columns: {sm_ship_mode_sk => @ship_mode::@sm_ship_mode_sk({type = INTEGER}), sm_type => @ship_mode::@sm_type({type = VARCHAR})}
    %4 = dbq.scan  {rows = 42.0 : f64, table_identifier = "web_site", total_rows = 42.0 : f64, pg_access = "seq", pg_indexes = "web_site_pkey on (web_site_sk)"} strategy = full columns: {web_name => @web_site::@web_name({type = VARCHAR}), web_site_sk => @web_site::@web_site_sk({type = INTEGER})}
    %0 = dbq.scan  {pushdown = ["(d_month_seq >= 1213) AND (d_month_seq <= 1224)"], rows = 363.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER})}
    %3 = dbq.scan  {rows = 7197632.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "seq", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_ship_date_sk => @web_sales::@ws_ship_date_sk({type = INTEGER}), ws_ship_mode_sk => @web_sales::@ws_ship_mode_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER}), ws_warehouse_sk => @web_sales::@ws_warehouse_sk({type = INTEGER}), ws_web_site_sk => @web_sales::@ws_web_site_sk({type = INTEGER})}
    %5 = dbq.join inner %0, %3  on [@date_dim::@d_date_sk] = [@web_sales::@ws_ship_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 35762.0 : f64, pg_method = "hash"}
    %6 = dbq.join inner %4, %5  on [@web_site::@web_site_sk] = [@web_sales::@ws_web_site_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 35755.0 : f64, pg_method = "hash"}
    %7 = dbq.join inner %1, %6  on [@ship_mode::@sm_ship_mode_sk] = [@web_sales::@ws_ship_mode_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {method = "hash", nulls_equal = [0 : i8], rows = 35746.0 : f64, pg_method = "nested_loop_memoize"}
    %8 = dbq.join inner %2, %7  on [@warehouse::@w_warehouse_sk] = [@web_sales::@ws_warehouse_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {method = "hash", nulls_equal = [0 : i8], rows = 35731.0 : f64, pg_method = "nested_loop_materialize"}
    %9 = dbq.aggregate %8 [] computes : [@out::@substr({type = VARCHAR}),@out::@sm_type({type = VARCHAR}),@out::@web_name({type = VARCHAR}),@out::@30_days({type = BIGINT}),@out::@31_60_days({type = BIGINT}),@out::@61_90_days({type = BIGINT}),@out::@91_120_days({type = BIGINT}),@out::@_120_days({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate substr(@warehouse::@w_warehouse_name, 1, 20) : VARCHAR
      duck.aggregate @ship_mode::@sm_type : VARCHAR
      duck.aggregate @web_site::@web_name : VARCHAR
      duck.aggregate sum(CASE WHEN ((@web_sales::@ws_ship_date_sk - @web_sales::@ws_sold_date_sk) <= 30) THEN 1 ELSE 0 END) : BIGINT
      duck.aggregate sum(CASE WHEN (((@web_sales::@ws_ship_date_sk - @web_sales::@ws_sold_date_sk) > 30) AND ((@web_sales::@ws_ship_date_sk - @web_sales::@ws_sold_date_sk) <= 60)) THEN 1 ELSE 0 END) : BIGINT
      duck.aggregate sum(CASE WHEN (((@web_sales::@ws_ship_date_sk - @web_sales::@ws_sold_date_sk) > 60) AND ((@web_sales::@ws_ship_date_sk - @web_sales::@ws_sold_date_sk) <= 90)) THEN 1 ELSE 0 END) : BIGINT
      duck.aggregate sum(CASE WHEN (((@web_sales::@ws_ship_date_sk - @web_sales::@ws_sold_date_sk) > 90) AND ((@web_sales::@ws_ship_date_sk - @web_sales::@ws_sold_date_sk) <= 120)) THEN 1 ELSE 0 END) : BIGINT
      duck.aggregate sum(CASE WHEN ((@web_sales::@ws_ship_date_sk - @web_sales::@ws_sold_date_sk) > 120) THEN 1 ELSE 0 END) : BIGINT
      tuples.return
    }
    dbq.result %9 [@out::@substr,@out::@sm_type,@out::@web_name,@out::@30_days,@out::@31_60_days,@out::@61_90_days,@out::@91_120_days,@out::@_120_days] => ["substr", "sm_type", "web_name", "30_days", "31_60_days", "61_90_days", "91_120_days", "_120_days"] {result_id = 0 : i32, workers = 2}
    return
  }
}
