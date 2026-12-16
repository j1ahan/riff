module {
  dbq.table @catalog_sales {columns = {cs_bill_cdemo_sk = INTEGER, cs_coupon_amt = DECIMAL, cs_item_sk = INTEGER, cs_list_price = DECIMAL, cs_promo_sk = INTEGER, cs_quantity = INTEGER, cs_sales_price = DECIMAL, cs_sold_date_sk = INTEGER}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_education_status = VARCHAR, cd_gender = VARCHAR, cd_marital_status = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_item_id = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @promotion {columns = {p_channel_email = VARCHAR, p_channel_event = VARCHAR, p_promo_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_bill_cdemo_sk => @catalog_sales::@cs_bill_cdemo_sk({type = INTEGER}), cs_coupon_amt => @catalog_sales::@cs_coupon_amt({type = DECIMAL}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_list_price => @catalog_sales::@cs_list_price({type = DECIMAL}), cs_promo_sk => @catalog_sales::@cs_promo_sk({type = INTEGER}), cs_quantity => @catalog_sales::@cs_quantity({type = INTEGER}), cs_sales_price => @catalog_sales::@cs_sales_price({type = DECIMAL}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(cd_gender = Utf8('M')) AND (cd_marital_status = Utf8('D')) AND (cd_education_status = Utf8('Secondary'))"], rows = 384160.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER}), cd_education_status => @customer_demographics::@cd_education_status({type = VARCHAR}), cd_gender => @customer_demographics::@cd_gender({type = VARCHAR}), cd_marital_status => @customer_demographics::@cd_marital_status({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["d_year = Int32(2001)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %3 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["p_channel_email = Utf8('N') OR p_channel_event = Utf8('N')"], rows = 100.0 : f64, table_identifier = "promotion", total_rows = 500.0 : f64} strategy = full columns: {p_channel_email => @promotion::@p_channel_email({type = VARCHAR}), p_channel_event => @promotion::@p_channel_event({type = VARCHAR}), p_promo_sk => @promotion::@p_promo_sk({type = INTEGER})}
    %5 = dbq.join inner %1, %0  on [@customer_demographics::@cd_demo_sk] = [@catalog_sales::@cs_bill_cdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2880253.0 : f64}
    %6 = dbq.join inner %2, %5  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 570099.0 : f64}
    %7 = dbq.join inner %3, %6  on [@item::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 570099.0 : f64}
    %8 = dbq.join inner %4, %7  on [@promotion::@p_promo_sk] = [@catalog_sales::@cs_promo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 114019.0 : f64}
    %9 = dbq.aggregate %8 [] computes : [@out::@i_item_id({type = VARCHAR}),@out::@agg1({type = DOUBLE}),@out::@agg2({type = DECIMAL}),@out::@agg3({type = DECIMAL}),@out::@agg4({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: item.i_item_id ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection item.i_item_id : VARCHAR
      duck.projection avg(catalog_sales.cs_quantity) AS agg1 : DOUBLE
      duck.projection avg(catalog_sales.cs_list_price) AS agg2 : DECIMAL
      duck.projection avg(catalog_sales.cs_coupon_amt) AS agg3 : DECIMAL
      duck.projection avg(catalog_sales.cs_sales_price) AS agg4 : DECIMAL
      duck.aggregate @item::@i_item_id : VARCHAR
      duck.aggregate avg(CAST(@catalog_sales::@cs_quantity AS Float64)) : DOUBLE
      duck.aggregate avg(@catalog_sales::@cs_list_price) : DECIMAL
      duck.aggregate avg(@catalog_sales::@cs_coupon_amt) : DECIMAL
      duck.aggregate avg(@catalog_sales::@cs_sales_price) : DECIMAL
      duck.projection @catalog_sales::@cs_quantity : INTEGER
      duck.projection @catalog_sales::@cs_list_price : DECIMAL
      duck.projection @catalog_sales::@cs_sales_price : DECIMAL
      duck.projection @catalog_sales::@cs_coupon_amt : DECIMAL
      duck.projection @item::@i_item_id : VARCHAR
      tuples.return
    }
    dbq.result %9 [@out::@i_item_id,@out::@agg1,@out::@agg2,@out::@agg3,@out::@agg4] => ["i_item_id", "agg1", "agg2", "agg3", "agg4"] {result_id = 0 : i32, workers = 8}
    return
  }
}
