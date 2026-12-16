module {
  dbq.table @household_demographics {columns = {hd_demo_sk = INTEGER, hd_dep_count = INTEGER}}
  dbq.table @time_dim {columns = {t_hour = INTEGER, t_time_sk = INTEGER}}
  dbq.table @web_page {columns = {wp_char_count = INTEGER, wp_web_page_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_ship_hdemo_sk = INTEGER, ws_sold_time_sk = INTEGER, ws_web_page_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["hd_dep_count = 7"], rows = 720.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64, pg_access = "seq", pg_indexes = "household_demographics_pkey on (hd_demo_sk)"} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics::@hd_dep_count({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["hd_dep_count = 7"], rows = 720.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64, pg_access = "seq", pg_indexes = "household_demographics_pkey on (hd_demo_sk)"} strategy = full columns: {hd_demo_sk => @household_demographics_1::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_1::@hd_dep_count({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(t_hour >= 10) AND (t_hour <= 11)"], rows = 7332.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64, pg_access = "index", pg_index = "time_dim_pkey", pg_indexes = "time_dim_pkey on (t_time_sk)"} strategy = full columns: {t_hour => @time_dim::@t_hour({type = INTEGER}), t_time_sk => @time_dim::@t_time_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(t_hour >= 20) AND (t_hour <= 21)"], rows = 7416.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64, pg_access = "index", pg_index = "time_dim_pkey", pg_indexes = "time_dim_pkey on (t_time_sk)"} strategy = full columns: {t_hour => @time_dim_1::@t_hour({type = INTEGER}), t_time_sk => @time_dim_1::@t_time_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["(wp_char_count >= 5000) AND (wp_char_count <= 5200)"], rows = 4.0 : f64, table_identifier = "web_page", total_rows = 200.0 : f64, pg_access = "seq", pg_indexes = "web_page_pkey on (wp_web_page_sk)"} strategy = full columns: {wp_char_count => @web_page::@wp_char_count({type = INTEGER}), wp_web_page_sk => @web_page::@wp_web_page_sk({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(wp_char_count >= 5000) AND (wp_char_count <= 5200)"], rows = 4.0 : f64, table_identifier = "web_page", total_rows = 200.0 : f64, pg_access = "seq", pg_indexes = "web_page_pkey on (wp_web_page_sk)"} strategy = full columns: {wp_char_count => @web_page_1::@wp_char_count({type = INTEGER}), wp_web_page_sk => @web_page_1::@wp_web_page_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 7197632.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "seq", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_ship_hdemo_sk => @web_sales::@ws_ship_hdemo_sk({type = INTEGER}), ws_sold_time_sk => @web_sales::@ws_sold_time_sk({type = INTEGER}), ws_web_page_sk => @web_sales::@ws_web_page_sk({type = INTEGER})}
    %7 = dbq.scan  {rows = 7197632.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "seq", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_ship_hdemo_sk => @web_sales_1::@ws_ship_hdemo_sk({type = INTEGER}), ws_sold_time_sk => @web_sales_1::@ws_sold_time_sk({type = INTEGER}), ws_web_page_sk => @web_sales_1::@ws_web_page_sk({type = INTEGER})}
    %8 = dbq.fence %6, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @web_sales::@ws_web_page_sk = @web_page::@wp_web_page_sk : BOOLEAN
      tuples.return
    }
    %9 = dbq.fence %8, %0 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @web_sales::@ws_ship_hdemo_sk = @household_demographics::@hd_demo_sk : BOOLEAN
      tuples.return
    }
    %10 = dbq.fence %9, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @time_dim::@t_time_sk = @web_sales::@ws_sold_time_sk : BOOLEAN
      tuples.return
    }
    %11 = dbq.fence %7, %5 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @web_sales_1::@ws_web_page_sk = @web_page_1::@wp_web_page_sk : BOOLEAN
      tuples.return
    }
    %12 = dbq.fence %11, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @web_sales_1::@ws_ship_hdemo_sk = @household_demographics_1::@hd_demo_sk : BOOLEAN
      tuples.return
    }
    %13 = dbq.fence %12, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @time_dim_1::@t_time_sk = @web_sales_1::@ws_sold_time_sk : BOOLEAN
      tuples.return
    }
    %14 = dbq.fence %10, %13 computes : [@out::@am_pm_ratio({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection ((count(*))) / ((count(*))) : DECIMAL
      tuples.return
    }
    dbq.result %14 [@out::@am_pm_ratio] => ["am_pm_ratio"] {result_id = 0 : i32, workers = 2}
    return
  }
}
