module {
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_country = VARCHAR, ca_state = VARCHAR}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_education_status = VARCHAR, cd_marital_status = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @reason {columns = {r_reason_desc = VARCHAR, r_reason_sk = INTEGER}}
  dbq.table @web_page {columns = {wp_web_page_sk = INTEGER}}
  dbq.table @web_returns {columns = {wr_fee = DECIMAL, wr_item_sk = INTEGER, wr_order_number = INTEGER, wr_reason_sk = INTEGER, wr_refunded_addr_sk = INTEGER, wr_refunded_cash = DECIMAL, wr_refunded_cdemo_sk = INTEGER, wr_returning_cdemo_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_item_sk = INTEGER, ws_net_profit = DECIMAL, ws_order_number = INTEGER, ws_quantity = INTEGER, ws_sales_price = DECIMAL, ws_sold_date_sk = INTEGER, ws_web_page_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["((cd_marital_status = 'U') AND (cd_education_status = 'Advanced Degree')) OR ((cd_marital_status = 'D') AND (cd_education_status = 'Secondary')) OR ((cd_marital_status = 'M') AND (cd_education_status = '2 yr Degree'))"], rows = 159629.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64, pg_access = "index", pg_index = "customer_demographics_pkey", pg_indexes = "customer_demographics_pkey on (cd_demo_sk)"} strategy = full columns: {cd_demo_sk => @cd1::@cd_demo_sk({type = INTEGER}), cd_education_status => @cd1::@cd_education_status({type = VARCHAR}), cd_marital_status => @cd1::@cd_marital_status({type = VARCHAR})}
    %1 = dbq.scan  {rows = 1920800.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64, pg_access = "index", pg_index = "customer_demographics_pkey", pg_indexes = "customer_demographics_pkey on (cd_demo_sk)"} strategy = full columns: {cd_demo_sk => @cd2::@cd_demo_sk({type = INTEGER}), cd_education_status => @cd2::@cd_education_status({type = VARCHAR}), cd_marital_status => @cd2::@cd_marital_status({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["(ca_country = 'United States') AND ((ca_state = ANY ('{KY,OK,MO}')) OR (ca_state = ANY ('{IN,AK,MN}')) OR (ca_state = ANY ('{WI,KS,GA}')))"], rows = 57744.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "seq", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_country => @customer_address::@ca_country({type = VARCHAR}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["d_year = 1999"], rows = 363.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "index", pg_index = "date_dim_pkey", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %4 = dbq.scan  {rows = 75.0 : f64, table_identifier = "reason", total_rows = 75.0 : f64, pg_access = "seq", pg_indexes = "reason_pkey on (r_reason_sk)"} strategy = full columns: {r_reason_desc => @reason::@r_reason_desc({type = VARCHAR}), r_reason_sk => @reason::@r_reason_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 200.0 : f64, table_identifier = "web_page", total_rows = 200.0 : f64, pg_access = "seq", pg_indexes = "web_page_pkey on (wp_web_page_sk)"} strategy = full columns: {wp_web_page_sk => @web_page::@wp_web_page_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 719217.0 : f64, table_identifier = "web_returns", total_rows = 719217.0 : f64, pg_access = "seq", pg_indexes = "web_returns_pkey on (wr_item_sk wr_order_number)"} strategy = full columns: {wr_fee => @web_returns::@wr_fee({type = DECIMAL}), wr_item_sk => @web_returns::@wr_item_sk({type = INTEGER}), wr_order_number => @web_returns::@wr_order_number({type = INTEGER}), wr_reason_sk => @web_returns::@wr_reason_sk({type = INTEGER}), wr_refunded_addr_sk => @web_returns::@wr_refunded_addr_sk({type = INTEGER}), wr_refunded_cash => @web_returns::@wr_refunded_cash({type = DECIMAL}), wr_refunded_cdemo_sk => @web_returns::@wr_refunded_cdemo_sk({type = INTEGER}), wr_returning_cdemo_sk => @web_returns::@wr_returning_cdemo_sk({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["(((ws_sales_price >= 100.00) AND (ws_sales_price <= 150.00)) OR ((ws_sales_price >= 50.00) AND (ws_sales_price <= 100.00)) OR ((ws_sales_price >= 150.00) AND (ws_sales_price <= 200.00))) AND (((ws_net_profit >= '100') AND (ws_net_profit <= '200')) OR ((ws_net_profit >= '150') AND (ws_net_profit <= '300')) OR ((ws_net_profit >= '50') AND (ws_net_profit <= '250')))"], rows = 357515.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "index", pg_index = "web_sales_pkey", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_net_profit => @web_sales::@ws_net_profit({type = DECIMAL}), ws_order_number => @web_sales::@ws_order_number({type = INTEGER}), ws_quantity => @web_sales::@ws_quantity({type = INTEGER}), ws_sales_price => @web_sales::@ws_sales_price({type = DECIMAL}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER}), ws_web_page_sk => @web_sales::@ws_web_page_sk({type = INTEGER})}
    %8 = dbq.join inner %2, %6  on [@customer_address::@ca_address_sk] = [@web_returns::@wr_refunded_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 158646.0 : f64, pg_method = "hash"}
    %9 = dbq.join inner %4, %8  on [@reason::@r_reason_sk] = [@web_returns::@wr_reason_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 151084.0 : f64, pg_method = "hash"}
    %10 = dbq.join inner %0, %9  on [@cd1::@cd_demo_sk] = [@web_returns::@wr_refunded_cdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 11976.0 : f64, pg_method = "nested_loop"}
    %11 = dbq.join inner %1, %10  on [@cd2::@cd_education_status,@cd2::@cd_marital_status,@cd2::@cd_demo_sk] = [@cd1::@cd_education_status,@cd1::@cd_marital_status,@web_returns::@wr_returning_cdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 327.0 : f64, pg_method = "nested_loop"}
    %12 = dbq.join inner %7, %11  on [@web_sales::@ws_item_sk,@web_sales::@ws_order_number] = [@web_returns::@wr_item_sk,@web_returns::@wr_order_number] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %13 = dbq.join inner %5, %12  on [@web_page::@wp_web_page_sk] = [@web_sales::@ws_web_page_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %14 = dbq.join inner %3, %13  on [@date_dim::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %15 = dbq.aggregate %14 [] computes : [@out::@c0({type = VARCHAR}),@out::@c1({type = VARCHAR}),@out::@c2({type = VARCHAR}),@out::@c3({type = VARCHAR}),@out::@c4({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate substr(@reason::@r_reason_desc, 1, 20) : VARCHAR
      duck.aggregate avg@web_sales::@ws_quantity : VARCHAR
      duck.aggregate avg@web_returns::@wr_refunded_cash : VARCHAR
      duck.aggregate avg@web_returns::@wr_fee : VARCHAR
      duck.aggregate @reason::@r_reason_desc : VARCHAR
      duck.filter ((@customer_address::@ca_state = ANY ('{KY,OK,MO}')) AND (@web_sales::@ws_net_profit >= '100') AND (@web_sales::@ws_net_profit <= '200')) OR ((@customer_address::@ca_state = ANY ('{IN,AK,MN}')) AND (@web_sales::@ws_net_profit >= '150') AND (@web_sales::@ws_net_profit <= '300')) OR ((@customer_address::@ca_state = ANY ('{WI,KS,GA}')) AND (@web_sales::@ws_net_profit >= '50') AND (@web_sales::@ws_net_profit <= '250')) : BOOLEAN
      duck.filter ((@cd1::@cd_marital_status = 'U') AND (@cd1::@cd_education_status = 'Advanced Degree') AND (@web_sales::@ws_sales_price >= 100.00) AND (@web_sales::@ws_sales_price <= 150.00)) OR ((@cd1::@cd_marital_status = 'D') AND (@cd1::@cd_education_status = 'Secondary') AND (@web_sales::@ws_sales_price >= 50.00) AND (@web_sales::@ws_sales_price <= 100.00)) OR ((@cd1::@cd_marital_status = 'M') AND (@cd1::@cd_education_status = '2 yr Degree') AND (@web_sales::@ws_sales_price >= 150.00) AND (@web_sales::@ws_sales_price <= 200.00)) : BOOLEAN
      tuples.return
    }
    dbq.result %15 [@out::@c0,@out::@c1,@out::@c2,@out::@c3,@out::@c4] => ["c0", "c1", "c2", "c3", "c4"] {result_id = 0 : i32, workers = 2}
    return
  }
}
