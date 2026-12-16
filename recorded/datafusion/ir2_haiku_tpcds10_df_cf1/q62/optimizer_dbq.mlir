module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER}}
  dbq.table @ship_mode {columns = {sm_ship_mode_sk = INTEGER, sm_type = VARCHAR}}
  dbq.table @warehouse {columns = {w_warehouse_name = VARCHAR, w_warehouse_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_ship_date_sk = INTEGER, ws_ship_mode_sk = INTEGER, ws_sold_date_sk = INTEGER, ws_warehouse_sk = INTEGER, ws_web_site_sk = INTEGER}}
  dbq.table @web_site {columns = {web_name = VARCHAR, web_site_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(d_month_seq >= Int32(1213)) AND (d_month_seq <= Int32(1224))"], rows = 366.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER})}
    %1 = dbq.scan  {rows = 20.0 : f64, table_identifier = "ship_mode", total_rows = 20.0 : f64} strategy = full columns: {sm_ship_mode_sk => @ship_mode::@sm_ship_mode_sk({type = INTEGER}), sm_type => @ship_mode::@sm_type({type = VARCHAR})}
    %2 = dbq.scan  {rows = 10.0 : f64, table_identifier = "warehouse", total_rows = 10.0 : f64} strategy = full columns: {w_warehouse_name => @warehouse::@w_warehouse_name({type = VARCHAR}), w_warehouse_sk => @warehouse::@w_warehouse_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ship_date_sk => @web_sales::@ws_ship_date_sk({type = INTEGER}), ws_ship_mode_sk => @web_sales::@ws_ship_mode_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER}), ws_warehouse_sk => @web_sales::@ws_warehouse_sk({type = INTEGER}), ws_web_site_sk => @web_sales::@ws_web_site_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 42.0 : f64, table_identifier = "web_site", total_rows = 42.0 : f64} strategy = full columns: {web_name => @web_site::@web_name({type = VARCHAR}), web_site_sk => @web_site::@web_site_sk({type = INTEGER})}
    %5 = dbq.join inner %2, %3  on [@warehouse::@w_warehouse_sk] = [@web_sales::@ws_warehouse_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7197566.0 : f64}
    %6 = dbq.join inner %1, %5  on [@ship_mode::@sm_ship_mode_sk] = [@web_sales::@ws_ship_mode_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7197566.0 : f64}
    %7 = dbq.join inner %4, %6  on [@web_site::@web_site_sk] = [@web_sales::@ws_web_site_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7197566.0 : f64}
    %8 = dbq.join inner %0, %7  on [@date_dim::@d_date_sk] = [@web_sales::@ws_ship_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1353704.0 : f64}
    %9 = dbq.aggregate %8 [] computes : [@out::@substr_warehouse_w_warehouse_name_Int64_1__Int64_20__({type = VARCHAR}),@out::@sm_type({type = VARCHAR}),@out::@web_name({type = VARCHAR}),@out::@30_days({type = BIGINT}),@out::@31_60_days({type = BIGINT}),@out::@61_90_days({type = BIGINT}),@out::@91_120_days({type = BIGINT}),@out::@_120_days({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection CAST(substr(warehouse.w_warehouse_name,Int64(1),Int64(20)) AS LargeUtf8) : VARCHAR
      duck.projection ship_mode.sm_type : VARCHAR
      duck.projection web_site.web_name : VARCHAR
      duck.projection 30 days : BIGINT
      duck.projection 31-60 days : BIGINT
      duck.projection 61-90 days : BIGINT
      duck.projection 91-120 days : BIGINT
      duck.projection >120 days : BIGINT
      duck.sort Sort: substr(warehouse.w_warehouse_name,Int64(1),Int64(20)) ASC NULLS LAST, ship_mode.sm_type ASC NULLS LAST, web_site.web_name ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection substr(warehouse.w_warehouse_name,Int64(1),Int64(20)) : VARCHAR
      duck.projection ship_mode.sm_type : VARCHAR
      duck.projection web_site.web_name : VARCHAR
      duck.projection sum(CASE WHEN web_sales.ws_ship_date_sk - web_sales.ws_sold_date_sk <= Int64(30) THEN Int64(1) ELSE Int64(0) END) AS 30 days : BIGINT
      duck.projection sum(CASE WHEN web_sales.ws_ship_date_sk - web_sales.ws_sold_date_sk > Int64(30) AND web_sales.ws_ship_date_sk - web_sales.ws_sold_date_sk <= Int64(60) THEN Int64(1) ELSE Int64(0) END) AS 31-60 days : BIGINT
      duck.projection sum(CASE WHEN web_sales.ws_ship_date_sk - web_sales.ws_sold_date_sk > Int64(60) AND web_sales.ws_ship_date_sk - web_sales.ws_sold_date_sk <= Int64(90) THEN Int64(1) ELSE Int64(0) END) AS 61-90 days : BIGINT
      duck.projection sum(CASE WHEN web_sales.ws_ship_date_sk - web_sales.ws_sold_date_sk > Int64(90) AND web_sales.ws_ship_date_sk - web_sales.ws_sold_date_sk <= Int64(120) THEN Int64(1) ELSE Int64(0) END) AS 91-120 days : BIGINT
      duck.projection sum(CASE WHEN web_sales.ws_ship_date_sk - web_sales.ws_sold_date_sk > Int64(120) THEN Int64(1) ELSE Int64(0) END) AS >120 days : BIGINT
      duck.aggregate substr(@warehouse::@w_warehouse_name, Int64(1), Int64(20)) : VARCHAR
      duck.aggregate @ship_mode::@sm_type : VARCHAR
      duck.aggregate @web_site::@web_name : VARCHAR
      duck.aggregate sum(CASE WHEN __common_expr_1 <= Int32(30) THEN Int64(1) ELSE Int64(0) END) AS sum(CASE WHEN web_sales.ws_ship_date_sk - web_sales.ws_sold_date_sk <= Int64(30) THEN Int64(1) ELSE Int64(0) END) : BIGINT
      duck.aggregate sum(CASE WHEN __common_expr_1 > Int32(30) AND __common_expr_1 <= Int32(60) THEN Int64(1) ELSE Int64(0) END) AS sum(CASE WHEN web_sales.ws_ship_date_sk - web_sales.ws_sold_date_sk > Int64(30) AND web_sales.ws_ship_date_sk - web_sales.ws_sold_date_sk <= Int64(60) THEN Int64(1) ELSE Int64(0) END) : BIGINT
      duck.aggregate sum(CASE WHEN __common_expr_1 > Int32(60) AND __common_expr_1 <= Int32(90) THEN Int64(1) ELSE Int64(0) END) AS sum(CASE WHEN web_sales.ws_ship_date_sk - web_sales.ws_sold_date_sk > Int64(60) AND web_sales.ws_ship_date_sk - web_sales.ws_sold_date_sk <= Int64(90) THEN Int64(1) ELSE Int64(0) END) : BIGINT
      duck.aggregate sum(CASE WHEN __common_expr_1 > Int32(90) AND __common_expr_1 <= Int32(120) THEN Int64(1) ELSE Int64(0) END) AS sum(CASE WHEN web_sales.ws_ship_date_sk - web_sales.ws_sold_date_sk > Int64(90) AND web_sales.ws_ship_date_sk - web_sales.ws_sold_date_sk <= Int64(120) THEN Int64(1) ELSE Int64(0) END) : BIGINT
      duck.aggregate sum(CASE WHEN __common_expr_1 > Int32(120) THEN Int64(1) ELSE Int64(0) END) AS sum(CASE WHEN web_sales.ws_ship_date_sk - web_sales.ws_sold_date_sk > Int64(120) THEN Int64(1) ELSE Int64(0) END) : BIGINT
      duck.projection @web_sales::@ws_ship_date_sk - @web_sales::@ws_sold_date_sk AS __common_expr_1 : INTEGER
      duck.projection @warehouse::@w_warehouse_name : VARCHAR
      duck.projection @ship_mode::@sm_type : VARCHAR
      duck.projection @web_site::@web_name : VARCHAR
      tuples.return
    }
    dbq.result %9 [@out::@substr_warehouse_w_warehouse_name_Int64_1__Int64_20__,@out::@sm_type,@out::@web_name,@out::@30_days,@out::@31_60_days,@out::@61_90_days,@out::@91_120_days,@out::@_120_days] => ["substr_warehouse_w_warehouse_name_Int64_1__Int64_20__", "sm_type", "web_name", "30_days", "31_60_days", "61_90_days", "91_120_days", "_120_days"] {result_id = 0 : i32, workers = 8}
    return
  }
}
