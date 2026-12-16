module {
  dbq.table @household_demographics {columns = {hd_demo_sk = INTEGER, hd_dep_count = INTEGER}}
  dbq.table @time_dim {columns = {t_hour = INTEGER, t_time_sk = INTEGER}}
  dbq.table @web_page {columns = {wp_char_count = INTEGER, wp_web_page_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_ship_hdemo_sk = INTEGER, ws_sold_time_sk = INTEGER, ws_web_page_sk = INTEGER}}
  func.func @main() {
    %4 = dbq.scan  {pushdown = ["(wp_char_count >= Int32(5000)) AND (wp_char_count <= Int32(5200))"], rows = 7.0 : f64, table_identifier = "web_page", total_rows = 200.0 : f64} strategy = full columns: {wp_char_count => @web_page::@wp_char_count({type = INTEGER}), wp_web_page_sk => @web_page::@wp_web_page_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ship_hdemo_sk => @web_sales::@ws_ship_hdemo_sk({type = INTEGER}), ws_sold_time_sk => @web_sales::@ws_sold_time_sk({type = INTEGER}), ws_web_page_sk => @web_sales::@ws_web_page_sk({type = INTEGER})}
    %17 = dbq.join inner %4, %6  on [@web_page::@wp_web_page_sk] = [@web_sales::@ws_web_page_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %2 = dbq.scan  {pushdown = ["(t_hour >= Int32(10)) AND (t_hour <= Int32(11))"], rows = 7200.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim::@t_hour({type = INTEGER}), t_time_sk => @time_dim::@t_time_sk({type = INTEGER})}
    %18 = dbq.join inner %17, %2  on [@web_sales::@ws_sold_time_sk] = [@time_dim::@t_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %0 = dbq.scan  {pushdown = ["hd_dep_count = Int32(7)"], rows = 720.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics::@hd_dep_count({type = INTEGER})}
    %19 = dbq.join inner %18, %0  on [@web_sales::@ws_ship_hdemo_sk] = [@household_demographics::@hd_demo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %11 = dbq.fence %19 computes : [@t8::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: at_ : VARCHAR
      duck.projection count(Int64(1)) AS count(*) AS amc : BIGINT
      duck.aggregate count(Int64(1)) : BIGINT
      tuples.return
    }
    %5 = dbq.scan  {pushdown = ["(wp_char_count >= Int32(5000)) AND (wp_char_count <= Int32(5200))"], rows = 7.0 : f64, table_identifier = "web_page", total_rows = 200.0 : f64} strategy = full columns: {wp_char_count => @web_page_2::@wp_char_count({type = INTEGER}), wp_web_page_sk => @web_page_2::@wp_web_page_sk({type = INTEGER})}
    %7 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ship_hdemo_sk => @web_sales_2::@ws_ship_hdemo_sk({type = INTEGER}), ws_sold_time_sk => @web_sales_2::@ws_sold_time_sk({type = INTEGER}), ws_web_page_sk => @web_sales_2::@ws_web_page_sk({type = INTEGER})}
    %20 = dbq.join inner %5, %7  on [@web_page_2::@wp_web_page_sk] = [@web_sales_2::@ws_web_page_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %3 = dbq.scan  {pushdown = ["(t_hour >= Int32(20)) AND (t_hour <= Int32(21))"], rows = 7200.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim_2::@t_hour({type = INTEGER}), t_time_sk => @time_dim_2::@t_time_sk({type = INTEGER})}
    %21 = dbq.join inner %20, %3  on [@web_sales_2::@ws_sold_time_sk] = [@time_dim_2::@t_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %1 = dbq.scan  {pushdown = ["hd_dep_count = Int32(7)"], rows = 720.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics_2::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics_2::@hd_dep_count({type = INTEGER})}
    %22 = dbq.join inner %21, %1  on [@web_sales_2::@ws_ship_hdemo_sk] = [@household_demographics_2::@hd_demo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %15 = dbq.fence %22 computes : [@t9::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: pt : VARCHAR
      duck.projection count(Int64(1)) AS count(*) AS pmc : BIGINT
      duck.aggregate count(Int64(1)) : BIGINT
      tuples.return
    }
    %16 = dbq.fence %11, %15 computes : [@out::@am_pm_ratio({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: am_pm_ratio ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection CAST(@t8::@c0 AS Decimal128(15, 4)) / CAST(@t9::@c0 AS Decimal128(15, 4)) AS am_pm_ratio : DECIMAL
      duck.join inner Cross Join:  : VARCHAR
      tuples.return
    }
    dbq.result %16 [@out::@am_pm_ratio] => ["am_pm_ratio"] {result_id = 0 : i32, workers = 8}
    return
  }
}
