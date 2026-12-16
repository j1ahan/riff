module {
  dbq.table @catalog_sales {columns = {cs_bill_cdemo_sk = INTEGER, cs_bill_customer_sk = INTEGER, cs_coupon_amt = DECIMAL(7,2), cs_item_sk = INTEGER, cs_list_price = DECIMAL(7,2), cs_net_profit = DECIMAL(7,2), cs_quantity = INTEGER, cs_sales_price = DECIMAL(7,2), cs_sold_date_sk = INTEGER}}
  dbq.table @customer {columns = {c_birth_month = INTEGER, c_birth_year = INTEGER, c_current_addr_sk = INTEGER, c_current_cdemo_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_country = VARCHAR, ca_county = VARCHAR, ca_state = VARCHAR}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_dep_count = INTEGER, cd_education_status = VARCHAR, cd_gender = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_item_id = VARCHAR, i_item_sk = INTEGER}}
  func.func @main() {
    %3 = dbq.scan  {pushdown = ["c_birth_month IN (CAST(6 AS INTEGER), CAST(8 AS INTEGER), CAST(3 AS INTEGER), CAST(11 AS INTEGER), CAST(9 AS INTEGER), CAST(10 AS INTEGER))"], rows = 100000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_birth_month => @customer::@c_birth_month({type = INTEGER}), c_birth_year => @customer::@c_birth_year({type = INTEGER}), c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_current_cdemo_sk => @customer::@c_current_cdemo_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["d_year = CAST(2001 AS INTEGER)"], rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %0 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_bill_cdemo_sk => @catalog_sales::@cs_bill_cdemo_sk({type = INTEGER}), cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = INTEGER}), cs_coupon_amt => @catalog_sales::@cs_coupon_amt({type = DECIMAL(7,2)}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_list_price => @catalog_sales::@cs_list_price({type = DECIMAL(7,2)}), cs_net_profit => @catalog_sales::@cs_net_profit({type = DECIMAL(7,2)}), cs_quantity => @catalog_sales::@cs_quantity({type = INTEGER}), cs_sales_price => @catalog_sales::@cs_sales_price({type = DECIMAL(7,2)}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %7 = dbq.join inner %5, %0  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 56186.0 : f64}
    %1 = dbq.scan  {pushdown = ["(cd_gender = 'M') AND (cd_education_status = '4 yr Degree')"], rows = 274400.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @cd1::@cd_demo_sk({type = INTEGER}), cd_dep_count => @cd1::@cd_dep_count({type = INTEGER}), cd_education_status => @cd1::@cd_education_status({type = VARCHAR}), cd_gender => @cd1::@cd_gender({type = VARCHAR})}
    %8 = dbq.join inner %7, %1  on [@catalog_sales::@cs_bill_cdemo_sk] = [@cd1::@cd_demo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 8937.0 : f64}
    %9 = dbq.join inner %3, %8  on [@customer::@c_customer_sk] = [@catalog_sales::@cs_bill_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1791.0 : f64}
    %4 = dbq.scan  {pushdown = ["ca_state IN ('AR', 'TN', 'KS', 'TX', 'SD', 'NY', 'IN')"], rows = 50000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_country => @customer_address::@ca_country({type = VARCHAR}), ca_county => @customer_address::@ca_county({type = VARCHAR}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %10 = dbq.join inner %9, %4  on [@customer::@c_current_addr_sk] = [@customer_address::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 267.0 : f64}
    %6 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %11 = dbq.join inner %10, %6  on [@catalog_sales::@cs_item_sk] = [@item::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 283.0 : f64}
    %2 = dbq.scan  {rows = 1920800.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @cd2::@cd_demo_sk({type = INTEGER})}
    %12 = dbq.join inner %11, %2  on [@customer::@c_current_cdemo_sk] = [@cd2::@cd_demo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 315.0 : f64}
    %13 = dbq.aggregate %12 [] computes : [@out::@i_item_id({type = VARCHAR}),@out::@ca_country({type = VARCHAR}),@out::@ca_state({type = VARCHAR}),@out::@ca_county({type = VARCHAR}),@out::@agg1({type = DOUBLE}),@out::@agg2({type = DOUBLE}),@out::@agg3({type = DOUBLE}),@out::@agg4({type = DOUBLE}),@out::@agg5({type = DOUBLE}),@out::@agg6({type = DOUBLE}),@out::@agg7({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection i_item_id : VARCHAR
      duck.projection ca_country : VARCHAR
      duck.projection ca_state : VARCHAR
      duck.projection ca_county : VARCHAR
      duck.projection agg1 : DOUBLE
      duck.projection agg2 : DOUBLE
      duck.projection agg3 : DOUBLE
      duck.projection agg4 : DOUBLE
      duck.projection agg5 : DOUBLE
      duck.projection agg6 : DOUBLE
      duck.projection agg7 : DOUBLE
      duck.aggregate @item::@i_item_id : VARCHAR
      duck.aggregate @customer_address::@ca_country : VARCHAR
      duck.aggregate @customer_address::@ca_state : VARCHAR
      duck.aggregate @customer_address::@ca_county : VARCHAR
      duck.aggregate avg(CAST(@catalog_sales::@cs_quantity AS DECIMAL(12,2))) : DOUBLE
      duck.aggregate avg(CAST(@catalog_sales::@cs_list_price AS DECIMAL(12,2))) : DOUBLE
      duck.aggregate avg(CAST(@catalog_sales::@cs_coupon_amt AS DECIMAL(12,2))) : DOUBLE
      duck.aggregate avg(CAST(@catalog_sales::@cs_sales_price AS DECIMAL(12,2))) : DOUBLE
      duck.aggregate avg(CAST(@catalog_sales::@cs_net_profit AS DECIMAL(12,2))) : DOUBLE
      duck.aggregate avg(CAST(@customer::@c_birth_year AS DECIMAL(12,2))) : DOUBLE
      duck.aggregate avg(CAST(@cd1::@cd_dep_count AS DECIMAL(12,2))) : DOUBLE
      tuples.return
    }
    dbq.result %13 [@out::@i_item_id,@out::@ca_country,@out::@ca_state,@out::@ca_county,@out::@agg1,@out::@agg2,@out::@agg3,@out::@agg4,@out::@agg5,@out::@agg6,@out::@agg7] => ["i_item_id", "ca_country", "ca_state", "ca_county", "agg1", "agg2", "agg3", "agg4", "agg5", "agg6", "agg7"] {result_id = 0 : i32, workers = 8}
    return
  }
}
