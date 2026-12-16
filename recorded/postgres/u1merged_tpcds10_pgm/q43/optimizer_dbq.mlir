module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_day_name = VARCHAR, d_year = INTEGER}}
  dbq.table @store {columns = {s_gmt_offset = DECIMAL, s_store_id = VARCHAR, s_store_name = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_sales_price = DECIMAL, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["d_year = 2000"], rows = 363.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_day_name => @date_dim::@d_day_name({type = VARCHAR}), d_year => @date_dim::@d_year({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["s_gmt_offset = '-6'"], rows = 71.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "index", pg_index = "store_pkey", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_gmt_offset => @store::@s_gmt_offset({type = DECIMAL}), s_store_id => @store::@s_store_id({type = VARCHAR}), s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %3 = dbq.join inner %0, %2  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 136906.0 : f64, pg_method = "hash"}
    %4 = dbq.join inner %1, %3  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 34.0 : f64, pg_method = "nested_loop_memoize"}
    %5 = dbq.aggregate %4 [] computes : [@out::@s_store_name({type = VARCHAR}),@out::@s_store_id({type = VARCHAR}),@out::@sun_sales({type = DECIMAL}),@out::@mon_sales({type = DECIMAL}),@out::@tue_sales({type = DECIMAL}),@out::@wed_sales({type = DECIMAL}),@out::@thu_sales({type = DECIMAL}),@out::@fri_sales({type = DECIMAL}),@out::@sat_sales({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @store::@s_store_name : VARCHAR
      duck.aggregate @store::@s_store_id : VARCHAR
      duck.aggregate sum(CASE WHEN (@date_dim::@d_day_name = 'Sunday') THEN @store_sales::@ss_sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN (@date_dim::@d_day_name = 'Monday') THEN @store_sales::@ss_sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN (@date_dim::@d_day_name = 'Tuesday') THEN @store_sales::@ss_sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN (@date_dim::@d_day_name = 'Wednesday') THEN @store_sales::@ss_sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN (@date_dim::@d_day_name = 'Thursday') THEN @store_sales::@ss_sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN (@date_dim::@d_day_name = 'Friday') THEN @store_sales::@ss_sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN (@date_dim::@d_day_name = 'Saturday') THEN @store_sales::@ss_sales_price ELSE NULL END) : DECIMAL
      tuples.return
    }
    dbq.result %5 [@out::@s_store_name,@out::@s_store_id,@out::@sun_sales,@out::@mon_sales,@out::@tue_sales,@out::@wed_sales,@out::@thu_sales,@out::@fri_sales,@out::@sat_sales] => ["s_store_name", "s_store_id", "sun_sales", "mon_sales", "tue_sales", "wed_sales", "thu_sales", "fri_sales", "sat_sales"] {result_id = 0 : i32, workers = 2}
    return
  }
}
