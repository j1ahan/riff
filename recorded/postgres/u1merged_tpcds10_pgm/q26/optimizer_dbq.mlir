module {
  dbq.table @catalog_sales {columns = {cs_bill_cdemo_sk = INTEGER, cs_coupon_amt = DECIMAL, cs_item_sk = INTEGER, cs_list_price = DECIMAL, cs_promo_sk = INTEGER, cs_quantity = INTEGER, cs_sales_price = DECIMAL, cs_sold_date_sk = INTEGER}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_education_status = VARCHAR, cd_gender = VARCHAR, cd_marital_status = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_item_id = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @promotion {columns = {p_channel_email = VARCHAR, p_channel_event = VARCHAR, p_promo_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "seq", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_bill_cdemo_sk => @catalog_sales::@cs_bill_cdemo_sk({type = INTEGER}), cs_coupon_amt => @catalog_sales::@cs_coupon_amt({type = DECIMAL}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_list_price => @catalog_sales::@cs_list_price({type = DECIMAL}), cs_promo_sk => @catalog_sales::@cs_promo_sk({type = INTEGER}), cs_quantity => @catalog_sales::@cs_quantity({type = INTEGER}), cs_sales_price => @catalog_sales::@cs_sales_price({type = DECIMAL}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(cd_gender = 'M') AND (cd_marital_status = 'D') AND (cd_education_status = 'Secondary')"], rows = 28254.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64, pg_access = "index", pg_index = "customer_demographics_pkey", pg_indexes = "customer_demographics_pkey on (cd_demo_sk)"} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER}), cd_education_status => @customer_demographics::@cd_education_status({type = VARCHAR}), cd_gender => @customer_demographics::@cd_gender({type = VARCHAR}), cd_marital_status => @customer_demographics::@cd_marital_status({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["d_year = 2001"], rows = 363.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %3 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["(p_channel_email = 'N') OR (p_channel_event = 'N')"], rows = 500.0 : f64, table_identifier = "promotion", total_rows = 500.0 : f64, pg_access = "index", pg_index = "promotion_pkey", pg_indexes = "promotion_pkey on (p_promo_sk)"} strategy = full columns: {p_channel_email => @promotion::@p_channel_email({type = VARCHAR}), p_channel_event => @promotion::@p_channel_event({type = VARCHAR}), p_promo_sk => @promotion::@p_promo_sk({type = INTEGER})}
    %5 = dbq.join inner %2, %0  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 71220.0 : f64, pg_method = "hash"}
    %6 = dbq.join inner %1, %5  on [@customer_demographics::@cd_demo_sk] = [@catalog_sales::@cs_bill_cdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1042.0 : f64, pg_method = "nested_loop"}
    %7 = dbq.join inner %4, %6  on [@promotion::@p_promo_sk] = [@catalog_sales::@cs_promo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1036.0 : f64, pg_method = "nested_loop"}
    %8 = dbq.join inner %7, %3  on [@catalog_sales::@cs_item_sk] = [@item::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1036.0 : f64, pg_method = "nested_loop_materialize"}
    %9 = dbq.aggregate %8 [] computes : [@out::@i_item_id({type = VARCHAR}),@out::@agg1({type = DECIMAL}),@out::@agg2({type = DECIMAL}),@out::@agg3({type = DECIMAL}),@out::@agg4({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @item::@i_item_id : VARCHAR
      duck.aggregate avg@catalog_sales::@cs_quantity : DECIMAL
      duck.aggregate avg@catalog_sales::@cs_list_price : DECIMAL
      duck.aggregate avg@catalog_sales::@cs_coupon_amt : DECIMAL
      duck.aggregate avg@catalog_sales::@cs_sales_price : DECIMAL
      tuples.return
    }
    dbq.result %9 [@out::@i_item_id,@out::@agg1,@out::@agg2,@out::@agg3,@out::@agg4] => ["i_item_id", "agg1", "agg2", "agg3", "agg4"] {result_id = 0 : i32, workers = 2}
    return
  }
}
