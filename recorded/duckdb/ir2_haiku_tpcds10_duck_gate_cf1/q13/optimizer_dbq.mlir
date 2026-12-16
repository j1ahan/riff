module {
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_country = VARCHAR, ca_state = VARCHAR}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_education_status = VARCHAR, cd_marital_status = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @household_demographics {columns = {hd_demo_sk = INTEGER, hd_dep_count = INTEGER}}
  dbq.table @store {columns = {s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_addr_sk = INTEGER, ss_cdemo_sk = INTEGER, ss_ext_sales_price = DECIMAL(7,2), ss_ext_wholesale_cost = DECIMAL(7,2), ss_hdemo_sk = INTEGER, ss_net_profit = DECIMAL(7,2), ss_quantity = INTEGER, ss_sales_price = DECIMAL(7,2), ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 5760198.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_addr_sk => @store_sales::@ss_addr_sk({type = INTEGER}), ss_cdemo_sk => @store_sales::@ss_cdemo_sk({type = INTEGER}), ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL(7,2)}), ss_ext_wholesale_cost => @store_sales::@ss_ext_wholesale_cost({type = DECIMAL(7,2)}), ss_hdemo_sk => @store_sales::@ss_hdemo_sk({type = INTEGER}), ss_net_profit => @store_sales::@ss_net_profit({type = DECIMAL(7,2)}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL(7,2)}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 384160.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER}), cd_education_status => @customer_demographics::@cd_education_status({type = VARCHAR}), cd_marital_status => @customer_demographics::@cd_marital_status({type = VARCHAR})}
    %3 = dbq.scan  {rows = 7200.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics::@hd_dep_count({type = INTEGER})}
    %4 = dbq.scan  {rows = 50000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_country => @customer_address::@ca_country({type = VARCHAR}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %5 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %6 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %7 = dbq.fence %6, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %8 = dbq.fence %7, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %9 = dbq.fence %8, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %10 = dbq.fence %9, %5 computes : [@out::@avg_ss_quantity_({type = DOUBLE}),@out::@avg_ss_ext_sales_price_({type = DOUBLE}),@out::@avg_ss_ext_wholesale_cost_({type = DOUBLE}),@out::@sum_ss_ext_wholesale_cost_({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection avg(ss_quantity) : DOUBLE
      duck.projection avg(ss_ext_sales_price) : DOUBLE
      duck.projection avg(ss_ext_wholesale_cost) : DOUBLE
      duck.projection sum(ss_ext_wholesale_cost) : DECIMAL(38,2)
      duck.aggregate avg(@store_sales::@ss_quantity) : DOUBLE
      duck.aggregate avg(@store_sales::@ss_ext_sales_price) : DOUBLE
      duck.aggregate avg(@store_sales::@ss_ext_wholesale_cost) : DOUBLE
      duck.aggregate sum(@store_sales::@ss_ext_wholesale_cost) : DECIMAL(38,2)
      duck.filter (@store::@s_store_sk = @store_sales::@ss_store_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_sold_date_sk = @date_dim::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim::@d_year = CAST(2001 AS INTEGER)) : BOOLEAN
      duck.filter (((@store_sales::@ss_hdemo_sk = @household_demographics::@hd_demo_sk) AND (@customer_demographics::@cd_demo_sk = @store_sales::@ss_cdemo_sk) AND (@customer_demographics::@cd_marital_status = CAST('W' AS VARCHAR)) AND (@customer_demographics::@cd_education_status = CAST('Advanced Degree' AS VARCHAR)) AND ((@store_sales::@ss_sales_price >= CAST(100.00 AS DECIMAL(7,2))) AND (@store_sales::@ss_sales_price <= CAST(150.00 AS DECIMAL(7,2)))) AND (@household_demographics::@hd_dep_count = CAST(3 AS INTEGER))) OR ((@store_sales::@ss_hdemo_sk = @household_demographics::@hd_demo_sk) AND (@customer_demographics::@cd_demo_sk = @store_sales::@ss_cdemo_sk) AND (@customer_demographics::@cd_marital_status = CAST('U' AS VARCHAR)) AND (@customer_demographics::@cd_education_status = CAST('Primary' AS VARCHAR)) AND ((@store_sales::@ss_sales_price >= CAST(50.00 AS DECIMAL(7,2))) AND (@store_sales::@ss_sales_price <= CAST(100.00 AS DECIMAL(7,2)))) AND (@household_demographics::@hd_dep_count = CAST(1 AS INTEGER))) OR ((@store_sales::@ss_hdemo_sk = @household_demographics::@hd_demo_sk) AND (@customer_demographics::@cd_demo_sk = @store_sales::@ss_cdemo_sk) AND (@customer_demographics::@cd_marital_status = CAST('S' AS VARCHAR)) AND (@customer_demographics::@cd_education_status = CAST('4 yr Degree' AS VARCHAR)) AND ((@store_sales::@ss_sales_price >= CAST(150.00 AS DECIMAL(7,2))) AND (@store_sales::@ss_sales_price <= CAST(200.00 AS DECIMAL(7,2)))) AND (@household_demographics::@hd_dep_count = CAST(1 AS INTEGER)))) : BOOLEAN
      duck.filter (((@store_sales::@ss_addr_sk = @customer_address::@ca_address_sk) AND (@customer_address::@ca_country = CAST('United States' AS VARCHAR)) AND (@customer_address::@ca_state IN (CAST('NE' AS VARCHAR), CAST('IN' AS VARCHAR), CAST('NC' AS VARCHAR))) AND (CAST(@store_sales::@ss_net_profit AS DECIMAL(12,2)) BETWEEN CAST(100 AS DECIMAL(12,2)) AND CAST(200 AS DECIMAL(12,2)))) OR ((@store_sales::@ss_addr_sk = @customer_address::@ca_address_sk) AND (@customer_address::@ca_country = CAST('United States' AS VARCHAR)) AND (@customer_address::@ca_state IN (CAST('ID' AS VARCHAR), CAST('GA' AS VARCHAR), CAST('ME' AS VARCHAR))) AND (CAST(@store_sales::@ss_net_profit AS DECIMAL(12,2)) BETWEEN CAST(150 AS DECIMAL(12,2)) AND CAST(300 AS DECIMAL(12,2)))) OR ((@store_sales::@ss_addr_sk = @customer_address::@ca_address_sk) AND (@customer_address::@ca_country = CAST('United States' AS VARCHAR)) AND (@customer_address::@ca_state IN (CAST('TN' AS VARCHAR), CAST('AL' AS VARCHAR), CAST('FL' AS VARCHAR))) AND (CAST(@store_sales::@ss_net_profit AS DECIMAL(12,2)) BETWEEN CAST(50 AS DECIMAL(12,2)) AND CAST(250 AS DECIMAL(12,2))))) : BOOLEAN
      tuples.return
    }
    dbq.result %10 [@out::@avg_ss_quantity_,@out::@avg_ss_ext_sales_price_,@out::@avg_ss_ext_wholesale_cost_,@out::@sum_ss_ext_wholesale_cost_] => ["avg_ss_quantity_", "avg_ss_ext_sales_price_", "avg_ss_ext_wholesale_cost_", "sum_ss_ext_wholesale_cost_"] {result_id = 0 : i32, workers = 8}
    return
  }
}
