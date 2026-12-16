module {
  dbq.table @catalog_sales {columns = {cs_ext_list_price = DECIMAL, cs_net_paid_inc_ship = DECIMAL, cs_quantity = INTEGER, cs_ship_mode_sk = INTEGER, cs_sold_date_sk = INTEGER, cs_sold_time_sk = INTEGER, cs_warehouse_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @ship_mode {columns = {sm_carrier = VARCHAR, sm_ship_mode_sk = INTEGER}}
  dbq.table @time_dim {columns = {t_time = INTEGER, t_time_sk = INTEGER}}
  dbq.table @warehouse {columns = {w_city = VARCHAR, w_country = VARCHAR, w_county = VARCHAR, w_state = VARCHAR, w_warehouse_name = VARCHAR, w_warehouse_sk = INTEGER, w_warehouse_sq_ft = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = DECIMAL, ws_net_paid_inc_tax = DECIMAL, ws_quantity = INTEGER, ws_ship_mode_sk = INTEGER, ws_sold_date_sk = INTEGER, ws_sold_time_sk = INTEGER, ws_warehouse_sk = INTEGER}}
  func.func @main() {
    %7 = dbq.scan  {rows = 10.0 : f64, table_identifier = "warehouse", total_rows = 10.0 : f64, pg_access = "seq", pg_indexes = "warehouse_pkey on (w_warehouse_sk)"} strategy = full columns: {w_city => @warehouse::@w_city({type = VARCHAR}), w_country => @warehouse::@w_country({type = VARCHAR}), w_county => @warehouse::@w_county({type = VARCHAR}), w_state => @warehouse::@w_state({type = VARCHAR}), w_warehouse_name => @warehouse::@w_warehouse_name({type = VARCHAR}), w_warehouse_sk => @warehouse::@w_warehouse_sk({type = INTEGER}), w_warehouse_sq_ft => @warehouse::@w_warehouse_sq_ft({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(t_time >= 51277) AND (t_time <= 80077)"], rows = 29148.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64, pg_access = "index", pg_index = "time_dim_pkey", pg_indexes = "time_dim_pkey on (t_time_sk)"} strategy = full columns: {t_time => @time_dim::@t_time({type = INTEGER}), t_time_sk => @time_dim::@t_time_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["sm_carrier = ANY ('{DHL,TBS}')"], rows = 2.0 : f64, table_identifier = "ship_mode", total_rows = 20.0 : f64, pg_access = "seq", pg_indexes = "ship_mode_pkey on (sm_ship_mode_sk)"} strategy = full columns: {sm_carrier => @ship_mode::@sm_carrier({type = VARCHAR}), sm_ship_mode_sk => @ship_mode::@sm_ship_mode_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["d_year = 2002"], rows = 363.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %9 = dbq.scan  {rows = 7197632.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "seq", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL}), ws_net_paid_inc_tax => @web_sales::@ws_net_paid_inc_tax({type = DECIMAL}), ws_quantity => @web_sales::@ws_quantity({type = INTEGER}), ws_ship_mode_sk => @web_sales::@ws_ship_mode_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER}), ws_sold_time_sk => @web_sales::@ws_sold_time_sk({type = INTEGER}), ws_warehouse_sk => @web_sales::@ws_warehouse_sk({type = INTEGER})}
    %10 = dbq.join inner %1, %9  on [@date_dim::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 35759.0 : f64, pg_method = "hash"}
    %11 = dbq.join inner %3, %10  on [@ship_mode::@sm_ship_mode_sk] = [@web_sales::@ws_ship_mode_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3575.0 : f64, pg_method = "hash"}
    %12 = dbq.join inner %5, %11  on [@time_dim::@t_time_sk] = [@web_sales::@ws_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {method = "hash", nulls_equal = [0 : i8], rows = 1206.0 : f64, pg_method = "nested_loop"}
    %13 = dbq.join inner %7, %12  on [@warehouse::@w_warehouse_sk] = [@web_sales::@ws_warehouse_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1205.0 : f64, pg_method = "hash"}
    %8 = dbq.scan  {rows = 10.0 : f64, table_identifier = "warehouse", total_rows = 10.0 : f64, pg_access = "seq", pg_indexes = "warehouse_pkey on (w_warehouse_sk)"} strategy = full columns: {w_city => @warehouse_1::@w_city({type = VARCHAR}), w_country => @warehouse_1::@w_country({type = VARCHAR}), w_county => @warehouse_1::@w_county({type = VARCHAR}), w_state => @warehouse_1::@w_state({type = VARCHAR}), w_warehouse_name => @warehouse_1::@w_warehouse_name({type = VARCHAR}), w_warehouse_sk => @warehouse_1::@w_warehouse_sk({type = INTEGER}), w_warehouse_sq_ft => @warehouse_1::@w_warehouse_sq_ft({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["(t_time >= 51277) AND (t_time <= 80077)"], rows = 29148.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64, pg_access = "index", pg_index = "time_dim_pkey", pg_indexes = "time_dim_pkey on (t_time_sk)"} strategy = full columns: {t_time => @time_dim_1::@t_time({type = INTEGER}), t_time_sk => @time_dim_1::@t_time_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["sm_carrier = ANY ('{DHL,TBS}')"], rows = 2.0 : f64, table_identifier = "ship_mode", total_rows = 20.0 : f64, pg_access = "seq", pg_indexes = "ship_mode_pkey on (sm_ship_mode_sk)"} strategy = full columns: {sm_carrier => @ship_mode_1::@sm_carrier({type = VARCHAR}), sm_ship_mode_sk => @ship_mode_1::@sm_ship_mode_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["d_year = 2002"], rows = 363.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim_1::@d_date_sk({type = INTEGER}), d_moy => @date_dim_1::@d_moy({type = INTEGER}), d_year => @date_dim_1::@d_year({type = INTEGER})}
    %0 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "seq", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_ext_list_price => @catalog_sales::@cs_ext_list_price({type = DECIMAL}), cs_net_paid_inc_ship => @catalog_sales::@cs_net_paid_inc_ship({type = DECIMAL}), cs_quantity => @catalog_sales::@cs_quantity({type = INTEGER}), cs_ship_mode_sk => @catalog_sales::@cs_ship_mode_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER}), cs_sold_time_sk => @catalog_sales::@cs_sold_time_sk({type = INTEGER}), cs_warehouse_sk => @catalog_sales::@cs_warehouse_sk({type = INTEGER})}
    %14 = dbq.join inner %2, %0  on [@date_dim_1::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 71220.0 : f64, pg_method = "hash"}
    %15 = dbq.join inner %4, %14  on [@ship_mode_1::@sm_ship_mode_sk] = [@catalog_sales::@cs_ship_mode_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7089.0 : f64, pg_method = "hash"}
    %16 = dbq.join inner %6, %15  on [@time_dim_1::@t_time_sk] = [@catalog_sales::@cs_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {method = "hash", nulls_equal = [0 : i8], rows = 2379.0 : f64, pg_method = "nested_loop"}
    %17 = dbq.join inner %8, %16  on [@warehouse_1::@w_warehouse_sk] = [@catalog_sales::@cs_warehouse_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2367.0 : f64, pg_method = "hash"}
    %18 = dbq.fence %13, %17 computes : [@out::@w_warehouse_name({type = VARCHAR}),@out::@w_warehouse_sq_ft({type = INTEGER}),@out::@w_city({type = VARCHAR}),@out::@w_county({type = VARCHAR}),@out::@w_state({type = VARCHAR}),@out::@w_country({type = VARCHAR}),@out::@ship_carriers({type = VARCHAR}),@out::@year({type = INTEGER}),@out::@jan_sales({type = DECIMAL}),@out::@feb_sales({type = DECIMAL}),@out::@mar_sales({type = DECIMAL}),@out::@apr_sales({type = DECIMAL}),@out::@may_sales({type = DECIMAL}),@out::@jun_sales({type = DECIMAL}),@out::@jul_sales({type = DECIMAL}),@out::@aug_sales({type = DECIMAL}),@out::@sep_sales({type = DECIMAL}),@out::@oct_sales({type = DECIMAL}),@out::@nov_sales({type = DECIMAL}),@out::@dec_sales({type = DECIMAL}),@out::@jan_sales_per_sq_foot({type = DECIMAL}),@out::@feb_sales_per_sq_foot({type = DECIMAL}),@out::@mar_sales_per_sq_foot({type = DECIMAL}),@out::@apr_sales_per_sq_foot({type = DECIMAL}),@out::@may_sales_per_sq_foot({type = DECIMAL}),@out::@jun_sales_per_sq_foot({type = DECIMAL}),@out::@jul_sales_per_sq_foot({type = DECIMAL}),@out::@aug_sales_per_sq_foot({type = DECIMAL}),@out::@sep_sales_per_sq_foot({type = DECIMAL}),@out::@oct_sales_per_sq_foot({type = DECIMAL}),@out::@nov_sales_per_sq_foot({type = DECIMAL}),@out::@dec_sales_per_sq_foot({type = DECIMAL}),@out::@jan_net({type = DECIMAL}),@out::@feb_net({type = DECIMAL}),@out::@mar_net({type = DECIMAL}),@out::@apr_net({type = DECIMAL}),@out::@may_net({type = DECIMAL}),@out::@jun_net({type = DECIMAL}),@out::@jul_net({type = DECIMAL}),@out::@aug_net({type = DECIMAL}),@out::@sep_net({type = DECIMAL}),@out::@oct_net({type = DECIMAL}),@out::@nov_net({type = DECIMAL}),@out::@dec_net({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @warehouse::@w_warehouse_name : VARCHAR
      duck.aggregate @warehouse::@w_warehouse_sq_ft : INTEGER
      duck.aggregate @warehouse::@w_city : VARCHAR
      duck.aggregate @warehouse::@w_county : VARCHAR
      duck.aggregate @warehouse::@w_state : VARCHAR
      duck.aggregate @warehouse::@w_country : VARCHAR
      duck.aggregate 'DHL,TBS' : VARCHAR
      duck.aggregate @date_dim::@d_year : INTEGER
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 1) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 2) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 3) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 4) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 5) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 6) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 7) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 8) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 9) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 10) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 11) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 12) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum(((sum(CASE WHEN (@date_dim::@d_moy = 1) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END)) / @warehouse::@w_warehouse_sq_ft)) : DECIMAL
      duck.aggregate sum(((sum(CASE WHEN (@date_dim::@d_moy = 2) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END)) / @warehouse::@w_warehouse_sq_ft)) : DECIMAL
      duck.aggregate sum(((sum(CASE WHEN (@date_dim::@d_moy = 3) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END)) / @warehouse::@w_warehouse_sq_ft)) : DECIMAL
      duck.aggregate sum(((sum(CASE WHEN (@date_dim::@d_moy = 4) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END)) / @warehouse::@w_warehouse_sq_ft)) : DECIMAL
      duck.aggregate sum(((sum(CASE WHEN (@date_dim::@d_moy = 5) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END)) / @warehouse::@w_warehouse_sq_ft)) : DECIMAL
      duck.aggregate sum(((sum(CASE WHEN (@date_dim::@d_moy = 6) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END)) / @warehouse::@w_warehouse_sq_ft)) : DECIMAL
      duck.aggregate sum(((sum(CASE WHEN (@date_dim::@d_moy = 7) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END)) / @warehouse::@w_warehouse_sq_ft)) : DECIMAL
      duck.aggregate sum(((sum(CASE WHEN (@date_dim::@d_moy = 8) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END)) / @warehouse::@w_warehouse_sq_ft)) : DECIMAL
      duck.aggregate sum(((sum(CASE WHEN (@date_dim::@d_moy = 9) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END)) / @warehouse::@w_warehouse_sq_ft)) : DECIMAL
      duck.aggregate sum(((sum(CASE WHEN (@date_dim::@d_moy = 10) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END)) / @warehouse::@w_warehouse_sq_ft)) : DECIMAL
      duck.aggregate sum(((sum(CASE WHEN (@date_dim::@d_moy = 11) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END)) / @warehouse::@w_warehouse_sq_ft)) : DECIMAL
      duck.aggregate sum(((sum(CASE WHEN (@date_dim::@d_moy = 12) THEN (@web_sales::@ws_ext_sales_price * @web_sales::@ws_quantity) ELSE '0' END)) / @warehouse::@w_warehouse_sq_ft)) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 1) THEN (@web_sales::@ws_net_paid_inc_tax * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 2) THEN (@web_sales::@ws_net_paid_inc_tax * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 3) THEN (@web_sales::@ws_net_paid_inc_tax * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 4) THEN (@web_sales::@ws_net_paid_inc_tax * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 5) THEN (@web_sales::@ws_net_paid_inc_tax * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 6) THEN (@web_sales::@ws_net_paid_inc_tax * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 7) THEN (@web_sales::@ws_net_paid_inc_tax * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 8) THEN (@web_sales::@ws_net_paid_inc_tax * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 9) THEN (@web_sales::@ws_net_paid_inc_tax * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 10) THEN (@web_sales::@ws_net_paid_inc_tax * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 11) THEN (@web_sales::@ws_net_paid_inc_tax * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      duck.aggregate sum((sum(CASE WHEN (@date_dim::@d_moy = 12) THEN (@web_sales::@ws_net_paid_inc_tax * @web_sales::@ws_quantity) ELSE '0' END))) : DECIMAL
      tuples.return
    }
    dbq.result %18 [@out::@w_warehouse_name,@out::@w_warehouse_sq_ft,@out::@w_city,@out::@w_county,@out::@w_state,@out::@w_country,@out::@ship_carriers,@out::@year,@out::@jan_sales,@out::@feb_sales,@out::@mar_sales,@out::@apr_sales,@out::@may_sales,@out::@jun_sales,@out::@jul_sales,@out::@aug_sales,@out::@sep_sales,@out::@oct_sales,@out::@nov_sales,@out::@dec_sales,@out::@jan_sales_per_sq_foot,@out::@feb_sales_per_sq_foot,@out::@mar_sales_per_sq_foot,@out::@apr_sales_per_sq_foot,@out::@may_sales_per_sq_foot,@out::@jun_sales_per_sq_foot,@out::@jul_sales_per_sq_foot,@out::@aug_sales_per_sq_foot,@out::@sep_sales_per_sq_foot,@out::@oct_sales_per_sq_foot,@out::@nov_sales_per_sq_foot,@out::@dec_sales_per_sq_foot,@out::@jan_net,@out::@feb_net,@out::@mar_net,@out::@apr_net,@out::@may_net,@out::@jun_net,@out::@jul_net,@out::@aug_net,@out::@sep_net,@out::@oct_net,@out::@nov_net,@out::@dec_net] => ["w_warehouse_name", "w_warehouse_sq_ft", "w_city", "w_county", "w_state", "w_country", "ship_carriers", "year", "jan_sales", "feb_sales", "mar_sales", "apr_sales", "may_sales", "jun_sales", "jul_sales", "aug_sales", "sep_sales", "oct_sales", "nov_sales", "dec_sales", "jan_sales_per_sq_foot", "feb_sales_per_sq_foot", "mar_sales_per_sq_foot", "apr_sales_per_sq_foot", "may_sales_per_sq_foot", "jun_sales_per_sq_foot", "jul_sales_per_sq_foot", "aug_sales_per_sq_foot", "sep_sales_per_sq_foot", "oct_sales_per_sq_foot", "nov_sales_per_sq_foot", "dec_sales_per_sq_foot", "jan_net", "feb_net", "mar_net", "apr_net", "may_net", "jun_net", "jul_net", "aug_net", "sep_net", "oct_net", "nov_net", "dec_net"] {result_id = 0 : i32, workers = 2}
    return
  }
}
