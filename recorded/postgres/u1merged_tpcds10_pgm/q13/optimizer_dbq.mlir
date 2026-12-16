module {
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_country = VARCHAR, ca_state = VARCHAR}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_education_status = VARCHAR, cd_marital_status = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @household_demographics {columns = {hd_demo_sk = INTEGER, hd_dep_count = INTEGER}}
  dbq.table @store {columns = {s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_addr_sk = INTEGER, ss_cdemo_sk = INTEGER, ss_ext_sales_price = DECIMAL, ss_ext_wholesale_cost = DECIMAL, ss_hdemo_sk = INTEGER, ss_net_profit = DECIMAL, ss_quantity = INTEGER, ss_sales_price = DECIMAL, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(ca_country = 'United States') AND ((ca_state = ANY ('{NE,IN,NC}')) OR (ca_state = ANY ('{ID,GA,ME}')) OR (ca_state = ANY ('{TN,AL,FL}')))"], rows = 50437.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "index", pg_index = "customer_address_pkey", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_country => @customer_address::@ca_country({type = VARCHAR}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["((cd_marital_status = 'W') AND (cd_education_status = 'Advanced Degree')) OR ((cd_marital_status = 'U') AND (cd_education_status = 'Primary')) OR ((cd_marital_status = 'S') AND (cd_education_status = '4 yr Degree'))"], rows = 159957.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64, pg_access = "index", pg_index = "customer_demographics_pkey", pg_indexes = "customer_demographics_pkey on (cd_demo_sk)"} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER}), cd_education_status => @customer_demographics::@cd_education_status({type = VARCHAR}), cd_marital_status => @customer_demographics::@cd_marital_status({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["d_year = 2001"], rows = 363.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "index", pg_index = "date_dim_pkey", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(hd_dep_count = 3) OR (hd_dep_count = 1) OR (hd_dep_count = 1)"], rows = 1951.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64, pg_access = "index", pg_index = "household_demographics_pkey", pg_indexes = "household_demographics_pkey on (hd_demo_sk)"} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics::@hd_dep_count({type = INTEGER})}
    %4 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "index_only", pg_index = "store_pkey", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(((ss_sales_price >= 100.00) AND (ss_sales_price <= 150.00)) OR ((ss_sales_price >= 50.00) AND (ss_sales_price <= 100.00)) OR ((ss_sales_price >= 150.00) AND (ss_sales_price <= 200.00))) AND (((ss_net_profit >= '100') AND (ss_net_profit <= '200')) OR ((ss_net_profit >= '150') AND (ss_net_profit <= '300')) OR ((ss_net_profit >= '50') AND (ss_net_profit <= '250')))"], rows = 901731.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_addr_sk => @store_sales::@ss_addr_sk({type = INTEGER}), ss_cdemo_sk => @store_sales::@ss_cdemo_sk({type = INTEGER}), ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL}), ss_ext_wholesale_cost => @store_sales::@ss_ext_wholesale_cost({type = DECIMAL}), ss_hdemo_sk => @store_sales::@ss_hdemo_sk({type = INTEGER}), ss_net_profit => @store_sales::@ss_net_profit({type = DECIMAL}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %6 = dbq.join inner %2, %5  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4286.0 : f64, pg_method = "nested_loop_memoize"}
    %7 = dbq.join inner %3, %6  on [@household_demographics::@hd_demo_sk] = [@store_sales::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1110.0 : f64, pg_method = "nested_loop"}
    %8 = dbq.join inner %1, %7  on [@customer_demographics::@cd_demo_sk] = [@store_sales::@ss_cdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12.0 : f64, pg_method = "nested_loop"}
    %9 = dbq.join inner %0, %8  on [@customer_address::@ca_address_sk] = [@store_sales::@ss_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %10 = dbq.join inner %4, %9  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %11 = dbq.aggregate %10 [] computes : [@out::@avg({type = DECIMAL}),@out::@avg_2({type = DECIMAL}),@out::@avg_3({type = DECIMAL}),@out::@sum({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate avg@store_sales::@ss_quantity : DECIMAL
      duck.aggregate avg@store_sales::@ss_ext_sales_price : DECIMAL
      duck.aggregate avg@store_sales::@ss_ext_wholesale_cost : DECIMAL
      duck.aggregate sum@store_sales::@ss_ext_wholesale_cost : DECIMAL
      duck.filter ((@customer_demographics::@cd_marital_status = 'W') AND (@customer_demographics::@cd_education_status = 'Advanced Degree') AND (@store_sales::@ss_sales_price >= 100.00) AND (@store_sales::@ss_sales_price <= 150.00) AND (@household_demographics::@hd_dep_count = 3)) OR ((@customer_demographics::@cd_marital_status = 'U') AND (@customer_demographics::@cd_education_status = 'Primary') AND (@store_sales::@ss_sales_price >= 50.00) AND (@store_sales::@ss_sales_price <= 100.00) AND (@household_demographics::@hd_dep_count = 1)) OR ((@customer_demographics::@cd_marital_status = 'S') AND (@customer_demographics::@cd_education_status = '4 yr Degree') AND (@store_sales::@ss_sales_price >= 150.00) AND (@store_sales::@ss_sales_price <= 200.00) AND (@household_demographics::@hd_dep_count = 1)) : BOOLEAN
      duck.filter ((@customer_address::@ca_state = ANY ('{NE,IN,NC}')) AND (@store_sales::@ss_net_profit >= '100') AND (@store_sales::@ss_net_profit <= '200')) OR ((@customer_address::@ca_state = ANY ('{ID,GA,ME}')) AND (@store_sales::@ss_net_profit >= '150') AND (@store_sales::@ss_net_profit <= '300')) OR ((@customer_address::@ca_state = ANY ('{TN,AL,FL}')) AND (@store_sales::@ss_net_profit >= '50') AND (@store_sales::@ss_net_profit <= '250')) : BOOLEAN
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %11 [@out::@avg,@out::@avg_2,@out::@avg_3,@out::@sum] => ["avg", "avg_2", "avg_3", "sum"] {result_id = 0 : i32, workers = 2}
    return
  }
}
