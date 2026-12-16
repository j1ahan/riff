module {
  dbq.table @call_center {columns = {cc_call_center_sk = INTEGER, cc_name = VARCHAR}}
  dbq.table @catalog_sales {columns = {cs_call_center_sk = INTEGER, cs_ship_date_sk = INTEGER, cs_ship_mode_sk = INTEGER, cs_sold_date_sk = INTEGER, cs_warehouse_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER}}
  dbq.table @ship_mode {columns = {sm_ship_mode_sk = INTEGER, sm_type = VARCHAR}}
  dbq.table @warehouse {columns = {w_warehouse_name = VARCHAR, w_warehouse_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_call_center_sk => @catalog_sales::@cs_call_center_sk({type = INTEGER}), cs_ship_date_sk => @catalog_sales::@cs_ship_date_sk({type = INTEGER}), cs_ship_mode_sk => @catalog_sales::@cs_ship_mode_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER}), cs_warehouse_sk => @catalog_sales::@cs_warehouse_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 10.0 : f64, table_identifier = "warehouse", total_rows = 10.0 : f64} strategy = full columns: {w_warehouse_name => @warehouse::@w_warehouse_name({type = VARCHAR}), w_warehouse_sk => @warehouse::@w_warehouse_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 20.0 : f64, table_identifier = "ship_mode", total_rows = 20.0 : f64} strategy = full columns: {sm_ship_mode_sk => @ship_mode::@sm_ship_mode_sk({type = INTEGER}), sm_type => @ship_mode::@sm_type({type = VARCHAR})}
    %3 = dbq.scan  {rows = 24.0 : f64, table_identifier = "call_center", total_rows = 24.0 : f64} strategy = full columns: {cc_call_center_sk => @call_center::@cc_call_center_sk({type = INTEGER}), cc_name => @call_center::@cc_name({type = VARCHAR})}
    %4 = dbq.scan  {pushdown = ["(d_month_seq >= CAST(1179 AS INTEGER)) AND (d_month_seq <= (1179 + 11))"], rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER})}
    %5 = dbq.join inner %4, %0  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_ship_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2880094.0 : f64}
    %6 = dbq.join inner %1, %5  on [@warehouse::@w_warehouse_sk] = [@catalog_sales::@cs_warehouse_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2618267.0 : f64}
    %7 = dbq.join inner %2, %6  on [@ship_mode::@sm_ship_mode_sk] = [@catalog_sales::@cs_ship_mode_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2493588.0 : f64}
    %8 = dbq.join inner %3, %7  on [@call_center::@cc_call_center_sk] = [@catalog_sales::@cs_call_center_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2493588.0 : f64}
    %9 = dbq.aggregate %8 [] computes : [@out::@substr_tpcds_sf10_ref_main_warehouse_w_warehouse_name__1__20_({type = VARCHAR}),@out::@sm_type({type = VARCHAR}),@out::@cc_name({type = VARCHAR}),@out::@30_days({type = HUGEINT}),@out::@31_60_days({type = HUGEINT}),@out::@61_90_days({type = HUGEINT}),@out::@91_120_days({type = HUGEINT}),@out::@_120_days({type = HUGEINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection substr(tpcds_sf10_ref.main.warehouse.w_warehouse_name, 1, 20) : VARCHAR
      duck.projection sm_type : VARCHAR
      duck.projection cc_name : VARCHAR
      duck.projection 30 days : HUGEINT
      duck.projection 31-60 days : HUGEINT
      duck.projection 61-90 days : HUGEINT
      duck.projection 91-120 days : HUGEINT
      duck.projection >120 days : HUGEINT
      duck.aggregate substr(@warehouse::@w_warehouse_name, CAST(1 AS BIGINT), CAST(20 AS BIGINT)) : VARCHAR
      duck.aggregate @ship_mode::@sm_type : VARCHAR
      duck.aggregate @call_center::@cc_name : VARCHAR
      duck.aggregate sum(CASE  WHEN (((@catalog_sales::@cs_ship_date_sk - @catalog_sales::@cs_sold_date_sk) <= CAST(30 AS INTEGER))) THEN (CAST(1 AS INTEGER)) ELSE CAST(0 AS INTEGER) END) : HUGEINT
      duck.aggregate sum(CASE  WHEN ((((@catalog_sales::@cs_ship_date_sk - @catalog_sales::@cs_sold_date_sk) > CAST(30 AS INTEGER)) AND ((@catalog_sales::@cs_ship_date_sk - @catalog_sales::@cs_sold_date_sk) <= CAST(60 AS INTEGER)))) THEN (CAST(1 AS INTEGER)) ELSE CAST(0 AS INTEGER) END) : HUGEINT
      duck.aggregate sum(CASE  WHEN ((((@catalog_sales::@cs_ship_date_sk - @catalog_sales::@cs_sold_date_sk) > CAST(60 AS INTEGER)) AND ((@catalog_sales::@cs_ship_date_sk - @catalog_sales::@cs_sold_date_sk) <= CAST(90 AS INTEGER)))) THEN (CAST(1 AS INTEGER)) ELSE CAST(0 AS INTEGER) END) : HUGEINT
      duck.aggregate sum(CASE  WHEN ((((@catalog_sales::@cs_ship_date_sk - @catalog_sales::@cs_sold_date_sk) > CAST(90 AS INTEGER)) AND ((@catalog_sales::@cs_ship_date_sk - @catalog_sales::@cs_sold_date_sk) <= CAST(120 AS INTEGER)))) THEN (CAST(1 AS INTEGER)) ELSE CAST(0 AS INTEGER) END) : HUGEINT
      duck.aggregate sum(CASE  WHEN (((@catalog_sales::@cs_ship_date_sk - @catalog_sales::@cs_sold_date_sk) > CAST(120 AS INTEGER))) THEN (CAST(1 AS INTEGER)) ELSE CAST(0 AS INTEGER) END) : HUGEINT
      tuples.return
    }
    dbq.result %9 [@out::@substr_tpcds_sf10_ref_main_warehouse_w_warehouse_name__1__20_,@out::@sm_type,@out::@cc_name,@out::@30_days,@out::@31_60_days,@out::@61_90_days,@out::@91_120_days,@out::@_120_days] => ["substr_tpcds_sf10_ref_main_warehouse_w_warehouse_name__1__20_", "sm_type", "cc_name", "30_days", "31_60_days", "61_90_days", "91_120_days", "_120_days"] {result_id = 0 : i32, workers = 8}
    return
  }
}
