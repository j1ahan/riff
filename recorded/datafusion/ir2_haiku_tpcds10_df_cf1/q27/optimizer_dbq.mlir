module {
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_education_status = VARCHAR, cd_gender = VARCHAR, cd_marital_status = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_item_id = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @store {columns = {s_state = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_cdemo_sk = INTEGER, ss_coupon_amt = DECIMAL, ss_item_sk = INTEGER, ss_list_price = DECIMAL, ss_quantity = INTEGER, ss_sales_price = DECIMAL, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(cd_gender = Utf8('F')) AND (cd_marital_status = Utf8('M')) AND (cd_education_status = Utf8('Advanced Degree'))"], rows = 384160.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER}), cd_education_status => @customer_demographics::@cd_education_status({type = VARCHAR}), cd_gender => @customer_demographics::@cd_gender({type = VARCHAR}), cd_marital_status => @customer_demographics::@cd_marital_status({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["d_year = Int32(1998)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %2 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["s_state IN ([Utf8('TN'), Utf8('AL'), Utf8('SD'), Utf8('SD'), Utf8('SD'), Utf8('SD')])"], rows = 21.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_state => @store::@s_state({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_cdemo_sk => @store_sales::@ss_cdemo_sk({type = INTEGER}), ss_coupon_amt => @store_sales::@ss_coupon_amt({type = DECIMAL}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_list_price => @store_sales::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %5 = dbq.join inner %0, %4  on [@customer_demographics::@cd_demo_sk] = [@store_sales::@ss_cdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5760198.0 : f64}
    %6 = dbq.join inner %1, %5  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1147625.0 : f64}
    %7 = dbq.join inner %3, %6  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1147625.0 : f64}
    %8 = dbq.join inner %2, %7  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1147625.0 : f64}
    %9 = dbq.aggregate %8 [] computes : [@out::@i_item_id({type = VARCHAR}),@out::@s_state({type = VARCHAR}),@out::@g_state({type = INTEGER}),@out::@agg1({type = DOUBLE}),@out::@agg2({type = DECIMAL}),@out::@agg3({type = DECIMAL}),@out::@agg4({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: item.i_item_id ASC NULLS LAST, store.s_state ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection item.i_item_id : VARCHAR
      duck.projection store.s_state : VARCHAR
      duck.projection CAST(__grouping_id & UInt8(1) AS Int32) AS g_state : INTEGER
      duck.projection avg(store_sales.ss_quantity) AS agg1 : DOUBLE
      duck.projection avg(store_sales.ss_list_price) AS agg2 : DECIMAL
      duck.projection avg(store_sales.ss_coupon_amt) AS agg3 : DECIMAL
      duck.projection avg(store_sales.ss_sales_price) AS agg4 : DECIMAL
      duck.aggregate ROLLUP (@item::@i_item_id, @store::@s_state) : VARCHAR
      duck.aggregate avg(CAST(@store_sales::@ss_quantity AS Float64)) : VARCHAR
      duck.aggregate avg(@store_sales::@ss_list_price) : INTEGER
      duck.aggregate avg(@store_sales::@ss_coupon_amt) : DOUBLE
      duck.aggregate avg(@store_sales::@ss_sales_price) : DECIMAL
      duck.projection @store_sales::@ss_quantity : INTEGER
      duck.projection @store_sales::@ss_list_price : DECIMAL
      duck.projection @store_sales::@ss_sales_price : DECIMAL
      duck.projection @store_sales::@ss_coupon_amt : DECIMAL
      duck.projection @store::@s_state : VARCHAR
      duck.projection @item::@i_item_id : VARCHAR
      tuples.return
    }
    dbq.result %9 [@out::@i_item_id,@out::@s_state,@out::@g_state,@out::@agg1,@out::@agg2,@out::@agg3,@out::@agg4] => ["i_item_id", "s_state", "g_state", "agg1", "agg2", "agg3", "agg4"] {result_id = 0 : i32, workers = 8}
    return
  }
}
