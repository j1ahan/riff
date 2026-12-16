module {
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_country = VARCHAR, ca_state = VARCHAR}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_education_status = VARCHAR, cd_marital_status = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @reason {columns = {r_reason_desc = VARCHAR, r_reason_sk = INTEGER}}
  dbq.table @web_page {columns = {wp_web_page_sk = INTEGER}}
  dbq.table @web_returns {columns = {wr_fee = DECIMAL, wr_item_sk = INTEGER, wr_order_number = INTEGER, wr_reason_sk = INTEGER, wr_refunded_addr_sk = INTEGER, wr_refunded_cash = DECIMAL, wr_refunded_cdemo_sk = INTEGER, wr_returning_cdemo_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_item_sk = INTEGER, ws_net_profit = DECIMAL, ws_order_number = INTEGER, ws_quantity = INTEGER, ws_sales_price = DECIMAL, ws_sold_date_sk = INTEGER, ws_web_page_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["cd_marital_status = Utf8('U') AND cd_education_status = Utf8('Advanced Degree') OR cd_marital_status = Utf8('D') AND cd_education_status = Utf8('Secondary') OR cd_marital_status = Utf8('M') AND cd_education_status = Utf8('2 yr Degree')"], rows = 384160.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @cd1::@cd_demo_sk({type = INTEGER}), cd_education_status => @cd1::@cd_education_status({type = VARCHAR}), cd_marital_status => @cd1::@cd_marital_status({type = VARCHAR})}
    %1 = dbq.scan  {rows = 1920800.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @cd2::@cd_demo_sk({type = INTEGER}), cd_education_status => @cd2::@cd_education_status({type = VARCHAR}), cd_marital_status => @cd2::@cd_marital_status({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["(ca_state = Utf8('KY') OR ca_state = Utf8('OK') OR ca_state = Utf8('MO') OR ca_state = Utf8('IN') OR ca_state = Utf8('AK') OR ca_state = Utf8('MN') OR ca_state = Utf8('WI') OR ca_state = Utf8('KS') OR ca_state = Utf8('GA')) AND (ca_state IN ([Utf8('KY'), Utf8('OK'), Utf8('MO'), Utf8('IN'), Utf8('AK'), Utf8('MN'), Utf8('WI'), Utf8('KS'), Utf8('GA')])) AND (ca_country = Utf8('United States'))"], rows = 50000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_country => @customer_address::@ca_country({type = VARCHAR}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["d_year = Int32(1999)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %4 = dbq.scan  {rows = 75.0 : f64, table_identifier = "reason", total_rows = 75.0 : f64} strategy = full columns: {r_reason_desc => @reason::@r_reason_desc({type = VARCHAR}), r_reason_sk => @reason::@r_reason_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 200.0 : f64, table_identifier = "web_page", total_rows = 200.0 : f64} strategy = full columns: {wp_web_page_sk => @web_page::@wp_web_page_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 719217.0 : f64, table_identifier = "web_returns", total_rows = 719217.0 : f64} strategy = full columns: {wr_fee => @web_returns::@wr_fee({type = DECIMAL}), wr_item_sk => @web_returns::@wr_item_sk({type = INTEGER}), wr_order_number => @web_returns::@wr_order_number({type = INTEGER}), wr_reason_sk => @web_returns::@wr_reason_sk({type = INTEGER}), wr_refunded_addr_sk => @web_returns::@wr_refunded_addr_sk({type = INTEGER}), wr_refunded_cash => @web_returns::@wr_refunded_cash({type = DECIMAL}), wr_refunded_cdemo_sk => @web_returns::@wr_refunded_cdemo_sk({type = INTEGER}), wr_returning_cdemo_sk => @web_returns::@wr_returning_cdemo_sk({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["(ws_net_profit >= Decimal128(Some(10000),7,2) AND ws_net_profit <= Decimal128(Some(20000),7,2) OR ws_net_profit >= Decimal128(Some(15000),7,2) AND ws_net_profit <= Decimal128(Some(30000),7,2) OR ws_net_profit >= Decimal128(Some(5000),7,2) AND ws_net_profit <= Decimal128(Some(25000),7,2)) AND (ws_sales_price >= Decimal128(Some(10000),7,2) AND ws_sales_price <= Decimal128(Some(15000),7,2) OR ws_sales_price >= Decimal128(Some(5000),7,2) AND ws_sales_price <= Decimal128(Some(10000),7,2) OR ws_sales_price >= Decimal128(Some(15000),7,2) AND ws_sales_price <= Decimal128(Some(20000),7,2))"], rows = 1439514.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_net_profit => @web_sales::@ws_net_profit({type = DECIMAL}), ws_order_number => @web_sales::@ws_order_number({type = INTEGER}), ws_quantity => @web_sales::@ws_quantity({type = INTEGER}), ws_sales_price => @web_sales::@ws_sales_price({type = DECIMAL}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER}), ws_web_page_sk => @web_sales::@ws_web_page_sk({type = INTEGER})}
    %8 = dbq.join inner %6, %7  on [@web_returns::@wr_item_sk,@web_returns::@wr_order_number] = [@web_sales::@ws_item_sk,@web_sales::@ws_order_number] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 1725538.0 : f64}
    %9 = dbq.join inner %5, %8  on [@web_page::@wp_web_page_sk] = [@web_sales::@ws_web_page_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1725538.0 : f64}
    %10 = dbq.join inner %0, %9  on [@cd1::@cd_demo_sk] = [@web_returns::@wr_refunded_cdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 391564.0 : f64}
    %11 = dbq.join inner %10, %1  on [@web_returns::@wr_returning_cdemo_sk,@cd1::@cd_marital_status,@cd1::@cd_education_status] = [@cd2::@cd_demo_sk,@cd2::@cd_marital_status,@cd2::@cd_education_status] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 391564.0 : f64}
    %12 = dbq.join inner %2, %11  on [@customer_address::@ca_address_sk] = [@web_returns::@wr_refunded_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 78312.0 : f64}
    %13 = dbq.join inner %3, %12  on [@date_dim::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 15602.0 : f64}
    %14 = dbq.join inner %4, %13  on [@reason::@r_reason_sk] = [@web_returns::@wr_reason_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 15602.0 : f64}
    %15 = dbq.aggregate %14 [] computes : [@out::@substr_reason_r_reason_desc_Int64_1__Int64_20__({type = VARCHAR}),@out::@avg_web_sales_ws_quantity_({type = DOUBLE}),@out::@avg_web_returns_wr_refunded_cash_({type = DECIMAL}),@out::@avg_web_returns_wr_fee_({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection CAST(substr(reason.r_reason_desc,Int64(1),Int64(20)) AS LargeUtf8) : VARCHAR
      duck.projection avg(web_sales.ws_quantity) : DOUBLE
      duck.projection avg(web_returns.wr_refunded_cash) : DECIMAL
      duck.projection avg(web_returns.wr_fee) : DECIMAL
      duck.sort Sort: substr(reason.r_reason_desc,Int64(1),Int64(20)) ASC NULLS LAST, avg(web_sales.ws_quantity) ASC NULLS LAST, avg(web_returns.wr_refunded_cash) ASC NULLS LAST, avg(web_returns.wr_fee) ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection substr(reason.r_reason_desc, Int64(1), Int64(20)) : VARCHAR
      duck.projection avg(web_sales.ws_quantity) : DOUBLE
      duck.projection avg(web_returns.wr_refunded_cash) : DECIMAL
      duck.projection avg(web_returns.wr_fee) : DECIMAL
      duck.aggregate @reason::@r_reason_desc : VARCHAR
      duck.aggregate avg(CAST(@web_sales::@ws_quantity AS Float64)) : DOUBLE
      duck.aggregate avg(@web_returns::@wr_refunded_cash) : DECIMAL
      duck.aggregate avg(@web_returns::@wr_fee) : DECIMAL
      duck.projection @web_sales::@ws_quantity : INTEGER
      duck.projection @web_returns::@wr_fee : DECIMAL
      duck.projection @web_returns::@wr_refunded_cash : DECIMAL
      duck.projection @reason::@r_reason_desc : VARCHAR
      duck.filter @cd1::@cd_marital_status = Utf8('U') AND @cd1::@cd_education_status = Utf8('Advanced Degree') AND @web_sales::@ws_sales_price >= Decimal128(Some(10000),7,2) AND @web_sales::@ws_sales_price <= Decimal128(Some(15000),7,2) OR @cd1::@cd_marital_status = Utf8('D') AND @cd1::@cd_education_status = Utf8('Secondary') AND @web_sales::@ws_sales_price >= Decimal128(Some(5000),7,2) AND @web_sales::@ws_sales_price <= Decimal128(Some(10000),7,2) OR @cd1::@cd_marital_status = Utf8('M') AND @cd1::@cd_education_status = Utf8('2 yr Degree') AND @web_sales::@ws_sales_price >= Decimal128(Some(15000),7,2) AND @web_sales::@ws_sales_price <= Decimal128(Some(20000),7,2) : BOOLEAN
      duck.filter (@customer_address::@ca_state = Utf8('KY') OR @customer_address::@ca_state = Utf8('OK') OR @customer_address::@ca_state = Utf8('MO')) AND @web_sales::@ws_net_profit >= Decimal128(Some(10000),7,2) AND @web_sales::@ws_net_profit <= Decimal128(Some(20000),7,2) OR (@customer_address::@ca_state = Utf8('IN') OR @customer_address::@ca_state = Utf8('AK') OR @customer_address::@ca_state = Utf8('MN')) AND @web_sales::@ws_net_profit >= Decimal128(Some(15000),7,2) AND @web_sales::@ws_net_profit <= Decimal128(Some(30000),7,2) OR (@customer_address::@ca_state = Utf8('WI') OR @customer_address::@ca_state = Utf8('KS') OR @customer_address::@ca_state = Utf8('GA')) AND @web_sales::@ws_net_profit >= Decimal128(Some(5000),7,2) AND @web_sales::@ws_net_profit <= Decimal128(Some(25000),7,2) : BOOLEAN
      tuples.return
    }
    dbq.result %15 [@out::@substr_reason_r_reason_desc_Int64_1__Int64_20__,@out::@avg_web_sales_ws_quantity_,@out::@avg_web_returns_wr_refunded_cash_,@out::@avg_web_returns_wr_fee_] => ["substr_reason_r_reason_desc_Int64_1__Int64_20__", "avg_web_sales_ws_quantity_", "avg_web_returns_wr_refunded_cash_", "avg_web_returns_wr_fee_"] {result_id = 0 : i32, workers = 8}
    return
  }
}
