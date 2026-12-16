module {
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_education_status = VARCHAR, cd_gender = VARCHAR, cd_marital_status = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_item_id = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @promotion {columns = {p_channel_email = VARCHAR, p_channel_event = VARCHAR, p_promo_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_cdemo_sk = INTEGER, ss_coupon_amt = DECIMAL(7,2), ss_item_sk = INTEGER, ss_list_price = DECIMAL(7,2), ss_promo_sk = INTEGER, ss_quantity = INTEGER, ss_sales_price = DECIMAL(7,2), ss_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_cdemo_sk => @store_sales::@ss_cdemo_sk({type = INTEGER}), ss_coupon_amt => @store_sales::@ss_coupon_amt({type = DECIMAL(7,2)}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_list_price => @store_sales::@ss_list_price({type = DECIMAL(7,2)}), ss_promo_sk => @store_sales::@ss_promo_sk({type = INTEGER}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL(7,2)}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(cd_gender = 'F') AND (cd_marital_status = 'W') AND (cd_education_status = 'College')"], rows = 274400.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER}), cd_education_status => @customer_demographics::@cd_education_status({type = VARCHAR}), cd_gender => @customer_demographics::@cd_gender({type = VARCHAR}), cd_marital_status => @customer_demographics::@cd_marital_status({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["d_year = CAST(2001 AS INTEGER)"], rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %3 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["(p_channel_email = 'N') OR (p_channel_event = 'N')"], rows = 100.0 : f64, table_identifier = "promotion", total_rows = 500.0 : f64} strategy = full columns: {p_channel_email => @promotion::@p_channel_email({type = VARCHAR}), p_channel_event => @promotion::@p_channel_event({type = VARCHAR}), p_promo_sk => @promotion::@p_promo_sk({type = INTEGER})}
    %5 = dbq.join inner %2, %0  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 112366.0 : f64}
    %6 = dbq.join inner %1, %5  on [@customer_demographics::@cd_demo_sk] = [@store_sales::@ss_cdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 17874.0 : f64}
    %7 = dbq.join inner %4, %6  on [@promotion::@p_promo_sk] = [@store_sales::@ss_promo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3437.0 : f64}
    %8 = dbq.join inner %7, %3  on [@store_sales::@ss_item_sk] = [@item::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3650.0 : f64}
    %9 = dbq.aggregate %8 [] computes : [@out::@i_item_id({type = VARCHAR}),@out::@agg1({type = DOUBLE}),@out::@agg2({type = DOUBLE}),@out::@agg3({type = DOUBLE}),@out::@agg4({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection i_item_id : VARCHAR
      duck.projection agg1 : DOUBLE
      duck.projection agg2 : DOUBLE
      duck.projection agg3 : DOUBLE
      duck.projection agg4 : DOUBLE
      duck.aggregate @item::@i_item_id : VARCHAR
      duck.aggregate avg(@store_sales::@ss_quantity) : DOUBLE
      duck.aggregate avg(@store_sales::@ss_list_price) : DOUBLE
      duck.aggregate avg(@store_sales::@ss_coupon_amt) : DOUBLE
      duck.aggregate avg(@store_sales::@ss_sales_price) : DOUBLE
      tuples.return
    }
    dbq.result %9 [@out::@i_item_id,@out::@agg1,@out::@agg2,@out::@agg3,@out::@agg4] => ["i_item_id", "agg1", "agg2", "agg3", "agg4"] {result_id = 0 : i32, workers = 8}
    return
  }
}
