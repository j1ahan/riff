module {
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_country = VARCHAR, ca_state = VARCHAR}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_education_status = VARCHAR, cd_marital_status = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @store {columns = {s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_addr_sk = INTEGER, ss_cdemo_sk = INTEGER, ss_net_profit = DECIMAL(7,2), ss_quantity = INTEGER, ss_sales_price = DECIMAL(7,2), ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 5760198.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_addr_sk => @store_sales::@ss_addr_sk({type = INTEGER}), ss_cdemo_sk => @store_sales::@ss_cdemo_sk({type = INTEGER}), ss_net_profit => @store_sales::@ss_net_profit({type = DECIMAL(7,2)}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL(7,2)}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 384160.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER}), cd_education_status => @customer_demographics::@cd_education_status({type = VARCHAR}), cd_marital_status => @customer_demographics::@cd_marital_status({type = VARCHAR})}
    %3 = dbq.scan  {rows = 50000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_country => @customer_address::@ca_country({type = VARCHAR}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %4 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %5 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %6 = dbq.fence %5, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %7 = dbq.fence %6, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %8 = dbq.fence %7, %4 computes : [@out::@sum_ss_quantity_({type = HUGEINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection sum(ss_quantity) : HUGEINT
      duck.aggregate sum(@store_sales::@ss_quantity) : HUGEINT
      duck.filter (@store::@s_store_sk = @store_sales::@ss_store_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_sold_date_sk = @date_dim::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim::@d_year = CAST(1999 AS INTEGER)) : BOOLEAN
      duck.filter (((@customer_demographics::@cd_demo_sk = @store_sales::@ss_cdemo_sk) AND (@customer_demographics::@cd_marital_status = CAST('W' AS VARCHAR)) AND (@customer_demographics::@cd_education_status = CAST('Unknown' AS VARCHAR)) AND ((@store_sales::@ss_sales_price >= CAST(100.00 AS DECIMAL(7,2))) AND (@store_sales::@ss_sales_price <= CAST(150.00 AS DECIMAL(7,2))))) OR ((@customer_demographics::@cd_demo_sk = @store_sales::@ss_cdemo_sk) AND (@customer_demographics::@cd_marital_status = CAST('S' AS VARCHAR)) AND (@customer_demographics::@cd_education_status = CAST('Primary' AS VARCHAR)) AND ((@store_sales::@ss_sales_price >= CAST(50.00 AS DECIMAL(7,2))) AND (@store_sales::@ss_sales_price <= CAST(100.00 AS DECIMAL(7,2))))) OR ((@customer_demographics::@cd_demo_sk = @store_sales::@ss_cdemo_sk) AND (@customer_demographics::@cd_marital_status = CAST('D' AS VARCHAR)) AND (@customer_demographics::@cd_education_status = CAST('4 yr Degree' AS VARCHAR)) AND ((@store_sales::@ss_sales_price >= CAST(150.00 AS DECIMAL(7,2))) AND (@store_sales::@ss_sales_price <= CAST(200.00 AS DECIMAL(7,2)))))) : BOOLEAN
      duck.filter (((@store_sales::@ss_addr_sk = @customer_address::@ca_address_sk) AND (@customer_address::@ca_country = CAST('United States' AS VARCHAR)) AND (@customer_address::@ca_state IN (CAST('WA' AS VARCHAR), CAST('NC' AS VARCHAR), CAST('SD' AS VARCHAR))) AND (CAST(@store_sales::@ss_net_profit AS DECIMAL(12,2)) BETWEEN CAST(0 AS DECIMAL(12,2)) AND CAST(2000 AS DECIMAL(12,2)))) OR ((@store_sales::@ss_addr_sk = @customer_address::@ca_address_sk) AND (@customer_address::@ca_country = CAST('United States' AS VARCHAR)) AND (@customer_address::@ca_state IN (CAST('WI' AS VARCHAR), CAST('TN' AS VARCHAR), CAST('MN' AS VARCHAR))) AND (CAST(@store_sales::@ss_net_profit AS DECIMAL(12,2)) BETWEEN CAST(150 AS DECIMAL(12,2)) AND CAST(3000 AS DECIMAL(12,2)))) OR ((@store_sales::@ss_addr_sk = @customer_address::@ca_address_sk) AND (@customer_address::@ca_country = CAST('United States' AS VARCHAR)) AND (@customer_address::@ca_state IN (CAST('IL' AS VARCHAR), CAST('OH' AS VARCHAR), CAST('NE' AS VARCHAR))) AND (CAST(@store_sales::@ss_net_profit AS DECIMAL(12,2)) BETWEEN CAST(50 AS DECIMAL(12,2)) AND CAST(25000 AS DECIMAL(12,2))))) : BOOLEAN
      tuples.return
    }
    dbq.result %8 [@out::@sum_ss_quantity_] => ["sum_ss_quantity_"] {result_id = 0 : i32, workers = 8}
    return
  }
}
