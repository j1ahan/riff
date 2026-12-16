module {
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_country = VARCHAR, ca_state = VARCHAR}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_education_status = VARCHAR, cd_marital_status = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @household_demographics {columns = {hd_demo_sk = INTEGER, hd_dep_count = INTEGER}}
  dbq.table @store {columns = {s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_addr_sk = INTEGER, ss_cdemo_sk = INTEGER, ss_ext_sales_price = DECIMAL, ss_ext_wholesale_cost = DECIMAL, ss_hdemo_sk = INTEGER, ss_net_profit = DECIMAL, ss_quantity = INTEGER, ss_sales_price = DECIMAL, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(ca_state = Utf8('NE') OR ca_state = Utf8('IN') OR ca_state = Utf8('NC') OR ca_state = Utf8('ID') OR ca_state = Utf8('GA') OR ca_state = Utf8('ME') OR ca_state = Utf8('TN') OR ca_state = Utf8('AL') OR ca_state = Utf8('FL')) AND (ca_state IN ([Utf8('NE'), Utf8('IN'), Utf8('NC'), Utf8('ID'), Utf8('GA'), Utf8('ME'), Utf8('TN'), Utf8('AL'), Utf8('FL')])) AND (ca_country = Utf8('United States'))"], rows = 50000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_country => @customer_address::@ca_country({type = VARCHAR}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["cd_marital_status = Utf8('W') AND cd_education_status = Utf8('Advanced Degree') OR cd_marital_status = Utf8('U') AND cd_education_status = Utf8('Primary') OR cd_marital_status = Utf8('S') AND cd_education_status = Utf8('4 yr Degree')"], rows = 384160.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER}), cd_education_status => @customer_demographics::@cd_education_status({type = VARCHAR}), cd_marital_status => @customer_demographics::@cd_marital_status({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["d_year = Int32(2001)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(hd_dep_count = Int32(3) OR hd_dep_count = Int32(1)) AND (hd_dep_count = Int32(3) OR hd_dep_count = Int32(1) OR hd_dep_count = Int32(1))"], table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics::@hd_dep_count({type = INTEGER})}
    %4 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(ss_net_profit >= Decimal128(Some(10000),7,2) AND ss_net_profit <= Decimal128(Some(20000),7,2) OR ss_net_profit >= Decimal128(Some(15000),7,2) AND ss_net_profit <= Decimal128(Some(30000),7,2) OR ss_net_profit >= Decimal128(Some(5000),7,2) AND ss_net_profit <= Decimal128(Some(25000),7,2)) AND (ss_sales_price >= Decimal128(Some(10000),7,2) AND ss_sales_price <= Decimal128(Some(15000),7,2) OR ss_sales_price >= Decimal128(Some(5000),7,2) AND ss_sales_price <= Decimal128(Some(10000),7,2) OR ss_sales_price >= Decimal128(Some(15000),7,2) AND ss_sales_price <= Decimal128(Some(20000),7,2))"], rows = 5760199.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_addr_sk => @store_sales::@ss_addr_sk({type = INTEGER}), ss_cdemo_sk => @store_sales::@ss_cdemo_sk({type = INTEGER}), ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL}), ss_ext_wholesale_cost => @store_sales::@ss_ext_wholesale_cost({type = DECIMAL}), ss_hdemo_sk => @store_sales::@ss_hdemo_sk({type = INTEGER}), ss_net_profit => @store_sales::@ss_net_profit({type = DECIMAL}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %6 = dbq.fence %3 computes : [@t6::@c0({type = BOOLEAN}),@t6::@c1({type = INTEGER}),@t6::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.filter Filter: (__common_expr_2 OR household_demographics.hd_dep_count = Int32(1)) AND __common_expr_2 : VARCHAR
      duck.projection @household_demographics::@hd_dep_count = Int32(3) OR @household_demographics::@hd_dep_count = Int32(1) AS __common_expr_2 : BOOLEAN
      duck.projection @household_demographics::@hd_demo_sk : INTEGER
      duck.projection @household_demographics::@hd_dep_count : INTEGER
      tuples.return
    } attributes {rows = 1440.0 : f64}
    %7 = dbq.join inner %4, %5  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5760199.0 : f64}
    %8 = dbq.join inner %1, %7  on [@customer_demographics::@cd_demo_sk] = [@store_sales::@ss_cdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1152039.0 : f64}
    %9 = dbq.join inner %6, %8  on [@t6::@c1] = [@store_sales::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1152039.0 : f64}
    %10 = dbq.join inner %0, %9  on [@customer_address::@ca_address_sk] = [@store_sales::@ss_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1152039.0 : f64}
    %11 = dbq.join inner %2, %10  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1152039.0 : f64}
    %12 = dbq.aggregate %11 [] computes : [@out::@ss_quantity({type = INTEGER}),@out::@ss_ext_sales_price({type = DECIMAL}),@out::@ss_ext_wholesale_cost({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate avg(CAST(@store_sales::@ss_quantity AS Float64)) : DOUBLE
      duck.aggregate avg(@store_sales::@ss_ext_sales_price) : DECIMAL
      duck.aggregate avg(@store_sales::@ss_ext_wholesale_cost) : DECIMAL
      duck.aggregate sum(@store_sales::@ss_ext_wholesale_cost) : DECIMAL
      duck.projection @store_sales::@ss_quantity : INTEGER
      duck.projection @store_sales::@ss_ext_sales_price : DECIMAL
      duck.projection @store_sales::@ss_ext_wholesale_cost : DECIMAL
      duck.filter @customer_demographics::@cd_marital_status = Utf8('W') AND @customer_demographics::@cd_education_status = Utf8('Advanced Degree') AND @store_sales::@ss_sales_price >= Decimal128(Some(10000),7,2) AND @store_sales::@ss_sales_price <= Decimal128(Some(15000),7,2) OR @customer_demographics::@cd_marital_status = Utf8('U') AND @customer_demographics::@cd_education_status = Utf8('Primary') AND @store_sales::@ss_sales_price >= Decimal128(Some(5000),7,2) AND @store_sales::@ss_sales_price <= Decimal128(Some(10000),7,2) OR @customer_demographics::@cd_marital_status = Utf8('S') AND @customer_demographics::@cd_education_status = Utf8('4 yr Degree') AND @store_sales::@ss_sales_price >= Decimal128(Some(15000),7,2) AND @store_sales::@ss_sales_price <= Decimal128(Some(20000),7,2) : BOOLEAN
      duck.filter @customer_demographics::@cd_marital_status = Utf8('W') AND @customer_demographics::@cd_education_status = Utf8('Advanced Degree') AND @store_sales::@ss_sales_price >= Decimal128(Some(10000),7,2) AND @store_sales::@ss_sales_price <= Decimal128(Some(15000),7,2) AND @t6::@c2 = Int32(3) OR @customer_demographics::@cd_marital_status = Utf8('U') AND @customer_demographics::@cd_education_status = Utf8('Primary') AND @store_sales::@ss_sales_price >= Decimal128(Some(5000),7,2) AND @store_sales::@ss_sales_price <= Decimal128(Some(10000),7,2) AND @t6::@c2 = Int32(1) OR @customer_demographics::@cd_marital_status = Utf8('S') AND @customer_demographics::@cd_education_status = Utf8('4 yr Degree') AND @store_sales::@ss_sales_price >= Decimal128(Some(15000),7,2) AND @store_sales::@ss_sales_price <= Decimal128(Some(20000),7,2) AND @t6::@c2 = Int32(1) : BOOLEAN
      duck.filter (@customer_address::@ca_state = Utf8('NE') OR @customer_address::@ca_state = Utf8('IN') OR @customer_address::@ca_state = Utf8('NC')) AND @store_sales::@ss_net_profit >= Decimal128(Some(10000),7,2) AND @store_sales::@ss_net_profit <= Decimal128(Some(20000),7,2) OR (@customer_address::@ca_state = Utf8('ID') OR @customer_address::@ca_state = Utf8('GA') OR @customer_address::@ca_state = Utf8('ME')) AND @store_sales::@ss_net_profit >= Decimal128(Some(15000),7,2) AND @store_sales::@ss_net_profit <= Decimal128(Some(30000),7,2) OR (@customer_address::@ca_state = Utf8('TN') OR @customer_address::@ca_state = Utf8('AL') OR @customer_address::@ca_state = Utf8('FL')) AND @store_sales::@ss_net_profit >= Decimal128(Some(5000),7,2) AND @store_sales::@ss_net_profit <= Decimal128(Some(25000),7,2) : BOOLEAN
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %12 [@out::@ss_quantity,@out::@ss_ext_sales_price,@out::@ss_ext_wholesale_cost] => ["ss_quantity", "ss_ext_sales_price", "ss_ext_wholesale_cost"] {result_id = 0 : i32, workers = 8}
    return
  }
}
