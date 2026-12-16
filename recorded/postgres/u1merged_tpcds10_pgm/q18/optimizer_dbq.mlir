module {
  dbq.table @catalog_sales {columns = {cs_bill_cdemo_sk = INTEGER, cs_bill_customer_sk = INTEGER, cs_coupon_amt = DECIMAL, cs_item_sk = INTEGER, cs_list_price = DECIMAL, cs_net_profit = DECIMAL, cs_quantity = INTEGER, cs_sales_price = DECIMAL, cs_sold_date_sk = INTEGER}}
  dbq.table @customer {columns = {c_birth_month = INTEGER, c_birth_year = INTEGER, c_current_addr_sk = INTEGER, c_current_cdemo_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_country = VARCHAR, ca_county = VARCHAR, ca_state = VARCHAR}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_dep_count = INTEGER, cd_education_status = VARCHAR, cd_gender = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_item_id = VARCHAR, i_item_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "seq", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_bill_cdemo_sk => @catalog_sales::@cs_bill_cdemo_sk({type = INTEGER}), cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = INTEGER}), cs_coupon_amt => @catalog_sales::@cs_coupon_amt({type = DECIMAL}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_list_price => @catalog_sales::@cs_list_price({type = DECIMAL}), cs_net_profit => @catalog_sales::@cs_net_profit({type = DECIMAL}), cs_quantity => @catalog_sales::@cs_quantity({type = INTEGER}), cs_sales_price => @catalog_sales::@cs_sales_price({type = DECIMAL}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(cd_gender = 'M') AND (cd_education_status = '4 yr Degree')"], rows = 139526.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64, pg_access = "index", pg_index = "customer_demographics_pkey", pg_indexes = "customer_demographics_pkey on (cd_demo_sk)"} strategy = full columns: {cd_demo_sk => @cd1::@cd_demo_sk({type = INTEGER}), cd_dep_count => @cd1::@cd_dep_count({type = INTEGER}), cd_education_status => @cd1::@cd_education_status({type = VARCHAR}), cd_gender => @cd1::@cd_gender({type = VARCHAR})}
    %2 = dbq.scan  {rows = 1920800.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64, pg_access = "index_only", pg_index = "customer_demographics_pkey", pg_indexes = "customer_demographics_pkey on (cd_demo_sk)"} strategy = full columns: {cd_demo_sk => @cd2::@cd_demo_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["c_birth_month = ANY ('{6,8,3,11,9,10}')"], rows = 240867.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64, pg_access = "index", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_customer_sk)"} strategy = full columns: {c_birth_month => @customer::@c_birth_month({type = INTEGER}), c_birth_year => @customer::@c_birth_year({type = INTEGER}), c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_current_cdemo_sk => @customer::@c_current_cdemo_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["ca_state = ANY ('{AR,TN,KS,TX,SD,NY,IN}')"], rows = 57583.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "index", pg_index = "customer_address_pkey", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_country => @customer_address::@ca_country({type = VARCHAR}), ca_county => @customer_address::@ca_county({type = VARCHAR}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %5 = dbq.scan  {pushdown = ["d_year = 2001"], rows = 363.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %6 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %7 = dbq.join inner %5, %0  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 71220.0 : f64, pg_method = "hash"}
    %8 = dbq.join inner %1, %7  on [@cd1::@cd_demo_sk] = [@catalog_sales::@cs_bill_cdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5146.0 : f64, pg_method = "nested_loop"}
    %9 = dbq.join inner %3, %8  on [@customer::@c_customer_sk] = [@catalog_sales::@cs_bill_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2467.0 : f64, pg_method = "nested_loop"}
    %10 = dbq.join inner %4, %9  on [@customer_address::@ca_address_sk] = [@customer::@c_current_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 568.0 : f64, pg_method = "nested_loop"}
    %11 = dbq.join inner %2, %10  on [@cd2::@cd_demo_sk] = [@customer::@c_current_cdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 549.0 : f64, pg_method = "nested_loop"}
    %12 = dbq.join inner %6, %11  on [@item::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 549.0 : f64, pg_method = "nested_loop"}
    %13 = dbq.aggregate %12 [] computes : [@out::@i_item_id({type = VARCHAR}),@out::@ca_country({type = VARCHAR}),@out::@ca_state({type = VARCHAR}),@out::@ca_county({type = VARCHAR}),@out::@agg1({type = DECIMAL}),@out::@agg2({type = DECIMAL}),@out::@agg3({type = DECIMAL}),@out::@agg4({type = DECIMAL}),@out::@agg5({type = DECIMAL}),@out::@agg6({type = DECIMAL}),@out::@agg7({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @item::@i_item_id : VARCHAR
      duck.aggregate @customer_address::@ca_country : VARCHAR
      duck.aggregate @customer_address::@ca_state : VARCHAR
      duck.aggregate @customer_address::@ca_county : VARCHAR
      duck.aggregate avg(@catalog_sales::@cs_quantity) : DECIMAL
      duck.aggregate avg(@catalog_sales::@cs_list_price) : DECIMAL
      duck.aggregate avg(@catalog_sales::@cs_coupon_amt) : DECIMAL
      duck.aggregate avg(@catalog_sales::@cs_sales_price) : DECIMAL
      duck.aggregate avg(@catalog_sales::@cs_net_profit) : DECIMAL
      duck.aggregate avg(@customer::@c_birth_year) : DECIMAL
      duck.aggregate avg(@cd1::@cd_dep_count) : DECIMAL
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %13 [@out::@i_item_id,@out::@ca_country,@out::@ca_state,@out::@ca_county,@out::@agg1,@out::@agg2,@out::@agg3,@out::@agg4,@out::@agg5,@out::@agg6,@out::@agg7] => ["i_item_id", "ca_country", "ca_state", "ca_county", "agg1", "agg2", "agg3", "agg4", "agg5", "agg6", "agg7"] {result_id = 0 : i32, workers = 2}
    return
  }
}
