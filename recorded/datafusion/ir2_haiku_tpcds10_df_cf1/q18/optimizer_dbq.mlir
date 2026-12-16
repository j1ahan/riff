module {
  dbq.table @catalog_sales {columns = {cs_bill_cdemo_sk = INTEGER, cs_bill_customer_sk = INTEGER, cs_coupon_amt = DECIMAL, cs_item_sk = INTEGER, cs_list_price = DECIMAL, cs_net_profit = DECIMAL, cs_quantity = INTEGER, cs_sales_price = DECIMAL, cs_sold_date_sk = INTEGER}}
  dbq.table @customer {columns = {c_birth_month = INTEGER, c_birth_year = INTEGER, c_current_addr_sk = INTEGER, c_current_cdemo_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_country = VARCHAR, ca_county = VARCHAR, ca_state = VARCHAR}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_dep_count = INTEGER, cd_education_status = VARCHAR, cd_gender = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_item_id = VARCHAR, i_item_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_bill_cdemo_sk => @catalog_sales::@cs_bill_cdemo_sk({type = INTEGER}), cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = INTEGER}), cs_coupon_amt => @catalog_sales::@cs_coupon_amt({type = DECIMAL}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_list_price => @catalog_sales::@cs_list_price({type = DECIMAL}), cs_net_profit => @catalog_sales::@cs_net_profit({type = DECIMAL}), cs_quantity => @catalog_sales::@cs_quantity({type = INTEGER}), cs_sales_price => @catalog_sales::@cs_sales_price({type = DECIMAL}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(cd_gender = Utf8('M')) AND (cd_education_status = Utf8('4 yr Degree'))"], rows = 384160.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @cd1::@cd_demo_sk({type = INTEGER}), cd_dep_count => @cd1::@cd_dep_count({type = INTEGER}), cd_education_status => @cd1::@cd_education_status({type = VARCHAR}), cd_gender => @cd1::@cd_gender({type = VARCHAR})}
    %2 = dbq.scan  {rows = 1920800.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @cd2::@cd_demo_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["c_birth_month IN ([Int32(6), Int32(8), Int32(3), Int32(11), Int32(9), Int32(10)])"], rows = 100000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_birth_month => @customer::@c_birth_month({type = INTEGER}), c_birth_year => @customer::@c_birth_year({type = INTEGER}), c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_current_cdemo_sk => @customer::@c_current_cdemo_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["ca_state IN ([Utf8('AR'), Utf8('TN'), Utf8('KS'), Utf8('TX'), Utf8('SD'), Utf8('NY'), Utf8('IN')])"], rows = 50000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_country => @customer_address::@ca_country({type = VARCHAR}), ca_county => @customer_address::@ca_county({type = VARCHAR}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %5 = dbq.scan  {pushdown = ["d_year = Int32(2001)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %6 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %7 = dbq.join inner %1, %0  on [@cd1::@cd_demo_sk] = [@catalog_sales::@cs_bill_cdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2880253.0 : f64}
    %8 = dbq.join inner %3, %7  on [@customer::@c_customer_sk] = [@catalog_sales::@cs_bill_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 576050.0 : f64}
    %9 = dbq.join inner %2, %8  on [@cd2::@cd_demo_sk] = [@customer::@c_current_cdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 576050.0 : f64}
    %10 = dbq.join inner %4, %9  on [@customer_address::@ca_address_sk] = [@customer::@c_current_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 115210.0 : f64}
    %11 = dbq.join inner %5, %10  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 22803.0 : f64}
    %12 = dbq.join inner %11, %6  on [@catalog_sales::@cs_item_sk] = [@item::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 22803.0 : f64}
    %13 = dbq.aggregate %12 [] computes : [@out::@i_item_id({type = VARCHAR}),@out::@ca_country({type = VARCHAR}),@out::@ca_state({type = VARCHAR}),@out::@ca_county({type = VARCHAR}),@out::@agg1({type = DECIMAL}),@out::@agg2({type = DECIMAL}),@out::@agg3({type = DECIMAL}),@out::@agg4({type = DECIMAL}),@out::@agg5({type = DECIMAL}),@out::@agg6({type = DECIMAL}),@out::@agg7({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: customer_address.ca_country ASC NULLS LAST, customer_address.ca_state ASC NULLS LAST, customer_address.ca_county ASC NULLS LAST, item.i_item_id ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection item.i_item_id : VARCHAR
      duck.projection customer_address.ca_country : VARCHAR
      duck.projection customer_address.ca_state : VARCHAR
      duck.projection customer_address.ca_county : VARCHAR
      duck.projection avg(catalog_sales.cs_quantity) AS agg1 : DECIMAL
      duck.projection avg(catalog_sales.cs_list_price) AS agg2 : DECIMAL
      duck.projection avg(catalog_sales.cs_coupon_amt) AS agg3 : DECIMAL
      duck.projection avg(catalog_sales.cs_sales_price) AS agg4 : DECIMAL
      duck.projection avg(catalog_sales.cs_net_profit) AS agg5 : DECIMAL
      duck.projection avg(customer.c_birth_year) AS agg6 : DECIMAL
      duck.projection avg(cd1.cd_dep_count) AS agg7 : DECIMAL
      duck.aggregate ROLLUP (@item::@i_item_id, @customer_address::@ca_country, @customer_address::@ca_state, @customer_address::@ca_county) : VARCHAR
      duck.aggregate avg(CAST(@catalog_sales::@cs_quantity AS Decimal128(12, 2))) : VARCHAR
      duck.aggregate avg(CAST(@catalog_sales::@cs_list_price AS Decimal128(12, 2))) : VARCHAR
      duck.aggregate avg(CAST(@catalog_sales::@cs_coupon_amt AS Decimal128(12, 2))) : VARCHAR
      duck.aggregate avg(CAST(@catalog_sales::@cs_sales_price AS Decimal128(12, 2))) : INTEGER
      duck.aggregate avg(CAST(@catalog_sales::@cs_net_profit AS Decimal128(12, 2))) : DECIMAL
      duck.aggregate avg(CAST(@customer::@c_birth_year AS Decimal128(12, 2))) : DECIMAL
      duck.aggregate avg(CAST(@cd1::@cd_dep_count AS Decimal128(12, 2))) : DECIMAL
      duck.projection @catalog_sales::@cs_quantity : INTEGER
      duck.projection @catalog_sales::@cs_list_price : DECIMAL
      duck.projection @catalog_sales::@cs_sales_price : DECIMAL
      duck.projection @catalog_sales::@cs_coupon_amt : DECIMAL
      duck.projection @catalog_sales::@cs_net_profit : DECIMAL
      duck.projection @cd1::@cd_dep_count : INTEGER
      duck.projection @customer::@c_birth_year : INTEGER
      duck.projection @customer_address::@ca_county : VARCHAR
      duck.projection @customer_address::@ca_state : VARCHAR
      duck.projection @customer_address::@ca_country : VARCHAR
      duck.projection @item::@i_item_id : VARCHAR
      tuples.return
    }
    dbq.result %13 [@out::@i_item_id,@out::@ca_country,@out::@ca_state,@out::@ca_county,@out::@agg1,@out::@agg2,@out::@agg3,@out::@agg4,@out::@agg5,@out::@agg6,@out::@agg7] => ["i_item_id", "ca_country", "ca_state", "ca_county", "agg1", "agg2", "agg3", "agg4", "agg5", "agg6", "agg7"] {result_id = 0 : i32, workers = 8}
    return
  }
}
