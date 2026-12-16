module {
  dbq.table @call_center {columns = {cc_call_center_sk = INTEGER, cc_name = VARCHAR}}
  dbq.table @catalog_sales {columns = {cs_call_center_sk = INTEGER, cs_ship_date_sk = INTEGER, cs_ship_mode_sk = INTEGER, cs_sold_date_sk = INTEGER, cs_warehouse_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER}}
  dbq.table @ship_mode {columns = {sm_ship_mode_sk = INTEGER, sm_type = VARCHAR}}
  dbq.table @warehouse {columns = {w_warehouse_name = VARCHAR, w_warehouse_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 24.0 : f64, table_identifier = "call_center", total_rows = 24.0 : f64, pg_access = "index", pg_index = "call_center_pkey", pg_indexes = "call_center_pkey on (cc_call_center_sk)"} strategy = full columns: {cc_call_center_sk => @call_center::@cc_call_center_sk({type = INTEGER}), cc_name => @call_center::@cc_name({type = VARCHAR})}
    %1 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "seq", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_call_center_sk => @catalog_sales::@cs_call_center_sk({type = INTEGER}), cs_ship_date_sk => @catalog_sales::@cs_ship_date_sk({type = INTEGER}), cs_ship_mode_sk => @catalog_sales::@cs_ship_mode_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER}), cs_warehouse_sk => @catalog_sales::@cs_warehouse_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(d_month_seq >= 1179) AND (d_month_seq <= 1190)"], rows = 326.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER})}
    %3 = dbq.scan  {rows = 20.0 : f64, table_identifier = "ship_mode", total_rows = 20.0 : f64, pg_access = "index", pg_index = "ship_mode_pkey", pg_indexes = "ship_mode_pkey on (sm_ship_mode_sk)"} strategy = full columns: {sm_ship_mode_sk => @ship_mode::@sm_ship_mode_sk({type = INTEGER}), sm_type => @ship_mode::@sm_type({type = VARCHAR})}
    %4 = dbq.scan  {rows = 10.0 : f64, table_identifier = "warehouse", total_rows = 10.0 : f64, pg_access = "seq", pg_indexes = "warehouse_pkey on (w_warehouse_sk)"} strategy = full columns: {w_warehouse_name => @warehouse::@w_warehouse_name({type = VARCHAR}), w_warehouse_sk => @warehouse::@w_warehouse_sk({type = INTEGER})}
    %5 = dbq.join inner %2, %1  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_ship_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 63941.0 : f64, pg_method = "hash"}
    %6 = dbq.join inner %4, %5  on [@warehouse::@w_warehouse_sk] = [@catalog_sales::@cs_warehouse_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 63624.0 : f64, pg_method = "nested_loop_materialize"}
    %7 = dbq.join inner %0, %6  on [@call_center::@cc_call_center_sk] = [@catalog_sales::@cs_call_center_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 63329.0 : f64, pg_method = "nested_loop"}
    %8 = dbq.join inner %3, %7  on [@ship_mode::@sm_ship_mode_sk] = [@catalog_sales::@cs_ship_mode_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 63038.0 : f64, pg_method = "nested_loop"}
    %9 = dbq.aggregate %8 [] computes : [@out::@substr({type = VARCHAR}),@out::@sm_type({type = VARCHAR}),@out::@cc_name({type = VARCHAR}),@out::@30_days({type = BIGINT}),@out::@31_60_days({type = BIGINT}),@out::@61_90_days({type = BIGINT}),@out::@91_120_days({type = BIGINT}),@out::@_120_days({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate substr(@warehouse::@w_warehouse_name, 1, 20) : VARCHAR
      duck.aggregate @ship_mode::@sm_type : VARCHAR
      duck.aggregate @call_center::@cc_name : VARCHAR
      duck.aggregate sum(CASE WHEN ((@catalog_sales::@cs_ship_date_sk - @catalog_sales::@cs_sold_date_sk) <= 30) THEN 1 ELSE 0 END) : BIGINT
      duck.aggregate sum(CASE WHEN (((@catalog_sales::@cs_ship_date_sk - @catalog_sales::@cs_sold_date_sk) > 30) AND ((@catalog_sales::@cs_ship_date_sk - @catalog_sales::@cs_sold_date_sk) <= 60)) THEN 1 ELSE 0 END) : BIGINT
      duck.aggregate sum(CASE WHEN (((@catalog_sales::@cs_ship_date_sk - @catalog_sales::@cs_sold_date_sk) > 60) AND ((@catalog_sales::@cs_ship_date_sk - @catalog_sales::@cs_sold_date_sk) <= 90)) THEN 1 ELSE 0 END) : BIGINT
      duck.aggregate sum(CASE WHEN (((@catalog_sales::@cs_ship_date_sk - @catalog_sales::@cs_sold_date_sk) > 90) AND ((@catalog_sales::@cs_ship_date_sk - @catalog_sales::@cs_sold_date_sk) <= 120)) THEN 1 ELSE 0 END) : BIGINT
      duck.aggregate sum(CASE WHEN ((@catalog_sales::@cs_ship_date_sk - @catalog_sales::@cs_sold_date_sk) > 120) THEN 1 ELSE 0 END) : BIGINT
      tuples.return
    }
    dbq.result %9 [@out::@substr,@out::@sm_type,@out::@cc_name,@out::@30_days,@out::@31_60_days,@out::@61_90_days,@out::@91_120_days,@out::@_120_days] => ["substr", "sm_type", "cc_name", "30_days", "31_60_days", "61_90_days", "91_120_days", "_120_days"] {result_id = 0 : i32, workers = 2}
    return
  }
}
