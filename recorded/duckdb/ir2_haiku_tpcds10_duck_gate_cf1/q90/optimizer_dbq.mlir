module {
  dbq.table @household_demographics {columns = {hd_demo_sk = INTEGER, hd_dep_count = INTEGER}}
  dbq.table @time_dim {columns = {t_hour = INTEGER, t_time_sk = INTEGER}}
  dbq.table @web_page {columns = {wp_char_count = INTEGER, wp_web_page_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_ship_hdemo_sk = INTEGER, ws_sold_time_sk = INTEGER, ws_web_page_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ship_hdemo_sk => @web_sales::@ws_ship_hdemo_sk({type = INTEGER}), ws_sold_time_sk => @web_sales::@ws_sold_time_sk({type = INTEGER}), ws_web_page_sk => @web_sales::@ws_web_page_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 655.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics::@hd_dep_count({type = INTEGER})}
    %2 = dbq.scan  {rows = 17280.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim::@t_hour({type = INTEGER}), t_time_sk => @time_dim::@t_time_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 40.0 : f64, table_identifier = "web_page", total_rows = 200.0 : f64} strategy = full columns: {wp_char_count => @web_page::@wp_char_count({type = INTEGER}), wp_web_page_sk => @web_page::@wp_web_page_sk({type = INTEGER})}
    %4 = dbq.scan  {table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ship_hdemo_sk => @web_sales_2::@ws_ship_hdemo_sk({type = INTEGER}), ws_sold_time_sk => @web_sales_2::@ws_sold_time_sk({type = INTEGER}), ws_web_page_sk => @web_sales_2::@ws_web_page_sk({type = INTEGER})}
    %5 = dbq.scan  {table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics_2::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_2::@hd_dep_count({type = INTEGER})}
    %6 = dbq.scan  {rows = 17280.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim_2::@t_hour({type = INTEGER}), t_time_sk => @time_dim_2::@t_time_sk({type = INTEGER})}
    %7 = dbq.scan  {table_identifier = "web_page", total_rows = 200.0 : f64} strategy = full columns: {wp_char_count => @web_page_2::@wp_char_count({type = INTEGER}), wp_web_page_sk => @web_page_2::@wp_web_page_sk({type = INTEGER})}
    %8 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %9 = dbq.fence %8, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %10 = dbq.fence %9, %3 computes : [@t4::@c0({type = BIGINT}),@t6::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection amc : BIGINT
      duck.aggregate count_star() : BIGINT
      duck.filter (@web_sales::@ws_sold_time_sk = @time_dim::@t_time_sk) : BOOLEAN
      duck.filter (@web_sales::@ws_ship_hdemo_sk = @household_demographics::@hd_demo_sk) : BOOLEAN
      duck.filter (@web_sales::@ws_web_page_sk = @web_page::@wp_web_page_sk) : BOOLEAN
      duck.filter (@time_dim::@t_hour >= CAST(10 AS INTEGER)) : BOOLEAN
      duck.filter (@household_demographics::@hd_dep_count = CAST(7 AS INTEGER)) : BOOLEAN
      duck.filter (@web_page::@wp_char_count >= CAST(5000 AS INTEGER)) : BOOLEAN
      duck.filter (@time_dim::@t_hour <= (10 + 1)) : BOOLEAN
      duck.filter (@web_page::@wp_char_count <= CAST(5200 AS INTEGER)) : BOOLEAN
      tuples.return
    }
    %11 = dbq.fence %4, %5 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %12 = dbq.fence %11, %6 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %13 = dbq.fence %12, %7 computes : [@t14::@c0({type = BIGINT}),@t16::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection pmc : BIGINT
      duck.aggregate count_star() : BIGINT
      duck.filter (@web_sales_2::@ws_sold_time_sk = @time_dim_2::@t_time_sk) : BOOLEAN
      duck.filter (@web_sales_2::@ws_ship_hdemo_sk = @household_demographics_2::@hd_demo_sk) : BOOLEAN
      duck.filter (@web_sales_2::@ws_web_page_sk = @web_page_2::@wp_web_page_sk) : BOOLEAN
      duck.filter (@time_dim_2::@t_hour >= CAST(20 AS INTEGER)) : BOOLEAN
      duck.filter (@household_demographics_2::@hd_dep_count = CAST(7 AS INTEGER)) : BOOLEAN
      duck.filter (@web_page_2::@wp_char_count >= CAST(5000 AS INTEGER)) : BOOLEAN
      duck.filter (@time_dim_2::@t_hour <= (20 + 1)) : BOOLEAN
      duck.filter (@web_page_2::@wp_char_count <= CAST(5200 AS INTEGER)) : BOOLEAN
      tuples.return
    }
    %14 = dbq.fence %10, %13 computes : [@out::@am_pm_ratio({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection (CAST(CAST(@t4::@c0 AS DECIMAL(15,4)) AS DOUBLE) / CAST(CAST(@t14::@c0 AS DECIMAL(15,4)) AS DOUBLE)) : DOUBLE
      tuples.return
    }
    dbq.result %14 [@out::@am_pm_ratio] => ["am_pm_ratio"] {result_id = 0 : i32, workers = 8}
    return
  }
}
