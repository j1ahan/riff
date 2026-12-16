module {
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_country = VARCHAR, ca_state = VARCHAR}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_education_status = VARCHAR, cd_marital_status = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @store {columns = {s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_addr_sk = INTEGER, ss_cdemo_sk = INTEGER, ss_net_profit = DECIMAL, ss_quantity = INTEGER, ss_sales_price = DECIMAL, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(ca_state = Utf8('WA') OR ca_state = Utf8('NC') OR ca_state = Utf8('SD') OR ca_state = Utf8('WI') OR ca_state = Utf8('TN') OR ca_state = Utf8('MN') OR ca_state = Utf8('IL') OR ca_state = Utf8('OH') OR ca_state = Utf8('NE')) AND (ca_state IN ([Utf8('WA'), Utf8('NC'), Utf8('SD'), Utf8('WI'), Utf8('TN'), Utf8('MN'), Utf8('IL'), Utf8('OH'), Utf8('NE')])) AND (ca_country = Utf8('United States'))"], rows = 50000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_country => @customer_address::@ca_country({type = VARCHAR}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["cd_marital_status = Utf8('W') AND cd_education_status = Utf8('Unknown') OR cd_marital_status = Utf8('S') AND cd_education_status = Utf8('Primary') OR cd_marital_status = Utf8('D') AND cd_education_status = Utf8('4 yr Degree')"], rows = 384160.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER}), cd_education_status => @customer_demographics::@cd_education_status({type = VARCHAR}), cd_marital_status => @customer_demographics::@cd_marital_status({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["d_year = Int32(1999)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %3 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["(ss_net_profit >= Decimal128(Some(0),7,2) AND ss_net_profit <= Decimal128(Some(200000),7,2) OR ss_net_profit >= Decimal128(Some(15000),7,2) AND ss_net_profit <= Decimal128(Some(300000),7,2) OR ss_net_profit >= Decimal128(Some(5000),7,2) AND ss_net_profit <= Decimal128(Some(2500000),7,2)) AND (ss_sales_price >= Decimal128(Some(10000),7,2) AND ss_sales_price <= Decimal128(Some(15000),7,2) OR ss_sales_price >= Decimal128(Some(5000),7,2) AND ss_sales_price <= Decimal128(Some(10000),7,2) OR ss_sales_price >= Decimal128(Some(15000),7,2) AND ss_sales_price <= Decimal128(Some(20000),7,2))"], rows = 5760199.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_addr_sk => @store_sales::@ss_addr_sk({type = INTEGER}), ss_cdemo_sk => @store_sales::@ss_cdemo_sk({type = INTEGER}), ss_net_profit => @store_sales::@ss_net_profit({type = DECIMAL}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %5 = dbq.join inner %3, %4  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5760199.0 : f64}
    %6 = dbq.join inner %1, %5  on [@customer_demographics::@cd_demo_sk] = [@store_sales::@ss_cdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1152039.0 : f64}
    %7 = dbq.join inner %0, %6  on [@customer_address::@ca_address_sk] = [@store_sales::@ss_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1152039.0 : f64}
    %8 = dbq.join inner %2, %7  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1152039.0 : f64}
    %9 = dbq.aggregate %8 [] computes : [@out::@ss_quantity({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate sum(CAST(@store_sales::@ss_quantity AS Int64)) : BIGINT
      duck.projection @store_sales::@ss_quantity : INTEGER
      duck.filter @customer_demographics::@cd_marital_status = Utf8('W') AND @customer_demographics::@cd_education_status = Utf8('Unknown') AND @store_sales::@ss_sales_price >= Decimal128(Some(10000),7,2) AND @store_sales::@ss_sales_price <= Decimal128(Some(15000),7,2) OR @customer_demographics::@cd_marital_status = Utf8('S') AND @customer_demographics::@cd_education_status = Utf8('Primary') AND @store_sales::@ss_sales_price >= Decimal128(Some(5000),7,2) AND @store_sales::@ss_sales_price <= Decimal128(Some(10000),7,2) OR @customer_demographics::@cd_marital_status = Utf8('D') AND @customer_demographics::@cd_education_status = Utf8('4 yr Degree') AND @store_sales::@ss_sales_price >= Decimal128(Some(15000),7,2) AND @store_sales::@ss_sales_price <= Decimal128(Some(20000),7,2) : BOOLEAN
      duck.filter (@customer_address::@ca_state = Utf8('WA') OR @customer_address::@ca_state = Utf8('NC') OR @customer_address::@ca_state = Utf8('SD')) AND @store_sales::@ss_net_profit >= Decimal128(Some(0),7,2) AND @store_sales::@ss_net_profit <= Decimal128(Some(200000),7,2) OR (@customer_address::@ca_state = Utf8('WI') OR @customer_address::@ca_state = Utf8('TN') OR @customer_address::@ca_state = Utf8('MN')) AND @store_sales::@ss_net_profit >= Decimal128(Some(15000),7,2) AND @store_sales::@ss_net_profit <= Decimal128(Some(300000),7,2) OR (@customer_address::@ca_state = Utf8('IL') OR @customer_address::@ca_state = Utf8('OH') OR @customer_address::@ca_state = Utf8('NE')) AND @store_sales::@ss_net_profit >= Decimal128(Some(5000),7,2) AND @store_sales::@ss_net_profit <= Decimal128(Some(2500000),7,2) : BOOLEAN
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %9 [@out::@ss_quantity] => ["ss_quantity"] {result_id = 0 : i32, workers = 8}
    return
  }
}
