module {
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_country = VARCHAR, ca_state = VARCHAR}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_education_status = VARCHAR, cd_marital_status = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @reason {columns = {r_reason_desc = VARCHAR, r_reason_sk = INTEGER}}
  dbq.table @web_page {columns = {wp_web_page_sk = INTEGER}}
  dbq.table @web_returns {columns = {wr_fee = DECIMAL(7,2), wr_item_sk = INTEGER, wr_order_number = INTEGER, wr_reason_sk = INTEGER, wr_refunded_addr_sk = INTEGER, wr_refunded_cash = DECIMAL(7,2), wr_refunded_cdemo_sk = INTEGER, wr_returning_cdemo_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_item_sk = INTEGER, ws_net_profit = DECIMAL(7,2), ws_order_number = INTEGER, ws_quantity = INTEGER, ws_sales_price = DECIMAL(7,2), ws_sold_date_sk = INTEGER, ws_web_page_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1439513.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_net_profit => @web_sales::@ws_net_profit({type = DECIMAL(7,2)}), ws_order_number => @web_sales::@ws_order_number({type = INTEGER}), ws_quantity => @web_sales::@ws_quantity({type = INTEGER}), ws_sales_price => @web_sales::@ws_sales_price({type = DECIMAL(7,2)}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER}), ws_web_page_sk => @web_sales::@ws_web_page_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 719217.0 : f64, table_identifier = "web_returns", total_rows = 719217.0 : f64} strategy = full columns: {wr_fee => @web_returns::@wr_fee({type = DECIMAL(7,2)}), wr_item_sk => @web_returns::@wr_item_sk({type = INTEGER}), wr_order_number => @web_returns::@wr_order_number({type = INTEGER}), wr_reason_sk => @web_returns::@wr_reason_sk({type = INTEGER}), wr_refunded_addr_sk => @web_returns::@wr_refunded_addr_sk({type = INTEGER}), wr_refunded_cash => @web_returns::@wr_refunded_cash({type = DECIMAL(7,2)}), wr_refunded_cdemo_sk => @web_returns::@wr_refunded_cdemo_sk({type = INTEGER}), wr_returning_cdemo_sk => @web_returns::@wr_returning_cdemo_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 200.0 : f64, table_identifier = "web_page", total_rows = 200.0 : f64} strategy = full columns: {wp_web_page_sk => @web_page::@wp_web_page_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 384160.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @cd1::@cd_demo_sk({type = INTEGER}), cd_education_status => @cd1::@cd_education_status({type = VARCHAR}), cd_marital_status => @cd1::@cd_marital_status({type = VARCHAR})}
    %4 = dbq.scan  {rows = 1920800.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @cd2::@cd_demo_sk({type = INTEGER}), cd_education_status => @cd2::@cd_education_status({type = VARCHAR}), cd_marital_status => @cd2::@cd_marital_status({type = VARCHAR})}
    %5 = dbq.scan  {rows = 50000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_country => @customer_address::@ca_country({type = VARCHAR}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %6 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %7 = dbq.scan  {rows = 75.0 : f64, table_identifier = "reason", total_rows = 75.0 : f64} strategy = full columns: {r_reason_desc => @reason::@r_reason_desc({type = VARCHAR}), r_reason_sk => @reason::@r_reason_sk({type = INTEGER})}
    %8 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %9 = dbq.fence %8, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %10 = dbq.fence %9, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %11 = dbq.fence %10, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %12 = dbq.fence %11, %5 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %13 = dbq.fence %12, %6 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %14 = dbq.fence %13, %7 computes : [@out::@substr_r_reason_desc__CAST_1_AS_BIGINT___CAST_20_AS_BIGINT__({type = VARCHAR}),@out::@avg_ws_quantity_({type = DOUBLE}),@out::@avg_wr_refunded_cash_({type = DOUBLE}),@out::@avg_wr_fee_({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection substr(r_reason_desc, CAST(1 AS BIGINT), CAST(20 AS BIGINT)) : VARCHAR
      duck.projection avg(ws_quantity) : DOUBLE
      duck.projection avg(wr_refunded_cash) : DOUBLE
      duck.projection avg(wr_fee) : DOUBLE
      duck.aggregate @reason::@r_reason_desc : VARCHAR
      duck.aggregate avg(@web_sales::@ws_quantity) : DOUBLE
      duck.aggregate avg(@web_returns::@wr_refunded_cash) : DOUBLE
      duck.aggregate avg(@web_returns::@wr_fee) : DOUBLE
      duck.filter (@web_sales::@ws_web_page_sk = @web_page::@wp_web_page_sk) : BOOLEAN
      duck.filter (@web_sales::@ws_item_sk = @web_returns::@wr_item_sk) : BOOLEAN
      duck.filter (@web_sales::@ws_order_number = @web_returns::@wr_order_number) : BOOLEAN
      duck.filter (@web_sales::@ws_sold_date_sk = @date_dim::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim::@d_year = CAST(1999 AS INTEGER)) : BOOLEAN
      duck.filter (@cd1::@cd_demo_sk = @web_returns::@wr_refunded_cdemo_sk) : BOOLEAN
      duck.filter (@cd2::@cd_demo_sk = @web_returns::@wr_returning_cdemo_sk) : BOOLEAN
      duck.filter (@customer_address::@ca_address_sk = @web_returns::@wr_refunded_addr_sk) : BOOLEAN
      duck.filter (@reason::@r_reason_sk = @web_returns::@wr_reason_sk) : BOOLEAN
      duck.filter (((@cd1::@cd_marital_status = CAST('U' AS VARCHAR)) AND (@cd1::@cd_marital_status = @cd2::@cd_marital_status) AND (@cd1::@cd_education_status = CAST('Advanced Degree' AS VARCHAR)) AND (@cd1::@cd_education_status = @cd2::@cd_education_status) AND ((@web_sales::@ws_sales_price >= CAST(100.00 AS DECIMAL(7,2))) AND (@web_sales::@ws_sales_price <= CAST(150.00 AS DECIMAL(7,2))))) OR ((@cd1::@cd_marital_status = CAST('D' AS VARCHAR)) AND (@cd1::@cd_marital_status = @cd2::@cd_marital_status) AND (@cd1::@cd_education_status = CAST('Secondary' AS VARCHAR)) AND (@cd1::@cd_education_status = @cd2::@cd_education_status) AND ((@web_sales::@ws_sales_price >= CAST(50.00 AS DECIMAL(7,2))) AND (@web_sales::@ws_sales_price <= CAST(100.00 AS DECIMAL(7,2))))) OR ((@cd1::@cd_marital_status = CAST('M' AS VARCHAR)) AND (@cd1::@cd_marital_status = @cd2::@cd_marital_status) AND (@cd1::@cd_education_status = CAST('2 yr Degree' AS VARCHAR)) AND (@cd1::@cd_education_status = @cd2::@cd_education_status) AND ((@web_sales::@ws_sales_price >= CAST(150.00 AS DECIMAL(7,2))) AND (@web_sales::@ws_sales_price <= CAST(200.00 AS DECIMAL(7,2)))))) : BOOLEAN
      duck.filter (((@customer_address::@ca_country = CAST('United States' AS VARCHAR)) AND (@customer_address::@ca_state IN (CAST('KY' AS VARCHAR), CAST('OK' AS VARCHAR), CAST('MO' AS VARCHAR))) AND (CAST(@web_sales::@ws_net_profit AS DECIMAL(12,2)) BETWEEN CAST(100 AS DECIMAL(12,2)) AND CAST(200 AS DECIMAL(12,2)))) OR ((@customer_address::@ca_country = CAST('United States' AS VARCHAR)) AND (@customer_address::@ca_state IN (CAST('IN' AS VARCHAR), CAST('AK' AS VARCHAR), CAST('MN' AS VARCHAR))) AND (CAST(@web_sales::@ws_net_profit AS DECIMAL(12,2)) BETWEEN CAST(150 AS DECIMAL(12,2)) AND CAST(300 AS DECIMAL(12,2)))) OR ((@customer_address::@ca_country = CAST('United States' AS VARCHAR)) AND (@customer_address::@ca_state IN (CAST('WI' AS VARCHAR), CAST('KS' AS VARCHAR), CAST('GA' AS VARCHAR))) AND (CAST(@web_sales::@ws_net_profit AS DECIMAL(12,2)) BETWEEN CAST(50 AS DECIMAL(12,2)) AND CAST(250 AS DECIMAL(12,2))))) : BOOLEAN
      tuples.return
    }
    dbq.result %14 [@out::@substr_r_reason_desc__CAST_1_AS_BIGINT___CAST_20_AS_BIGINT__,@out::@avg_ws_quantity_,@out::@avg_wr_refunded_cash_,@out::@avg_wr_fee_] => ["substr_r_reason_desc__CAST_1_AS_BIGINT___CAST_20_AS_BIGINT__", "avg_ws_quantity_", "avg_wr_refunded_cash_", "avg_wr_fee_"] {result_id = 0 : i32, workers = 8}
    return
  }
}
