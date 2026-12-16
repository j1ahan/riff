module {
  dbq.table @cte_wss {columns = {d_week_seq = VARCHAR, fri_sales = VARCHAR, mon_sales = VARCHAR, sat_sales = VARCHAR, ss_store_sk = VARCHAR, sun_sales = VARCHAR, thu_sales = VARCHAR, tue_sales = VARCHAR, wed_sales = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_day_name = VARCHAR, d_month_seq = INTEGER, d_week_seq = INTEGER}}
  dbq.table @store {columns = {s_store_id = VARCHAR, s_store_name = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_sales_price = DECIMAL, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(d_month_seq >= 1211) AND (d_month_seq <= 1222)"], rows = 363.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_month_seq => @d::@d_month_seq({type = INTEGER}), d_week_seq => @d::@d_week_seq({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(d_month_seq >= 1223) AND (d_month_seq <= 1234)"], rows = 376.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_month_seq => @d_1::@d_month_seq({type = INTEGER}), d_week_seq => @d_1::@d_week_seq({type = INTEGER})}
    %2 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_day_name => @date_dim::@d_day_name({type = VARCHAR}), d_week_seq => @date_dim::@d_week_seq({type = INTEGER})}
    %3 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_store_id => @store::@s_store_id({type = VARCHAR}), s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_store_id => @store_1::@s_store_id({type = VARCHAR}), s_store_sk => @store_1::@s_store_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %6 = dbq.scan  {table_identifier = "cte_wss", total_rows = 0.0 : f64, pg_access = "cte_scan"} strategy = full columns: {d_week_seq => @wss::@d_week_seq({type = VARCHAR}), fri_sales => @wss::@fri_sales({type = VARCHAR}), mon_sales => @wss::@mon_sales({type = VARCHAR}), sat_sales => @wss::@sat_sales({type = VARCHAR}), ss_store_sk => @wss::@ss_store_sk({type = VARCHAR}), sun_sales => @wss::@sun_sales({type = VARCHAR}), thu_sales => @wss::@thu_sales({type = VARCHAR}), tue_sales => @wss::@tue_sales({type = VARCHAR}), wed_sales => @wss::@wed_sales({type = VARCHAR})}
    %7 = dbq.scan  {table_identifier = "cte_wss", total_rows = 0.0 : f64, pg_access = "cte_scan"} strategy = full columns: {d_week_seq => @wss_1::@d_week_seq({type = VARCHAR}), fri_sales => @wss_1::@fri_sales({type = VARCHAR}), mon_sales => @wss_1::@mon_sales({type = VARCHAR}), sat_sales => @wss_1::@sat_sales({type = VARCHAR}), ss_store_sk => @wss_1::@ss_store_sk({type = VARCHAR}), sun_sales => @wss_1::@sun_sales({type = VARCHAR}), thu_sales => @wss_1::@thu_sales({type = VARCHAR}), tue_sales => @wss_1::@tue_sales({type = VARCHAR}), wed_sales => @wss_1::@wed_sales({type = VARCHAR})}
    %8 = dbq.join inner %2, %5  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 27550536.0 : f64, pg_method = "hash"}
    %9 = dbq.join inner %4, %7  on [@store_1::@s_store_sk] = [@wss_1::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 271648.0 : f64, pg_method = "hash"}
    %10 = dbq.join inner %1, %9  on [@d_1::@d_week_seq] = [@wss_1::@d_week_seq] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 9780.0 : f64, pg_method = "hash"}
    %11 = dbq.join inner %3, %6  on [@store::@s_store_sk] = [@wss::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 271648.0 : f64, pg_method = "hash"}
    %12 = dbq.join inner %0, %11  on [@d::@d_week_seq] = [@wss::@d_week_seq] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 9442.0 : f64, pg_method = "hash"}
    %13 = dbq.join inner %10, %12  on [@store_1::@s_store_id] = [@store::@s_store_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 202.0 : f64, pg_method = "merge"}
    %14 = dbq.fence %8, %13 computes : [@out::@s_store_name1({type = VARCHAR}),@out::@s_store_id1({type = VARCHAR}),@out::@d_week_seq1({type = INTEGER}),@out::@_column_({type = DECIMAL}),@out::@_column__5({type = DECIMAL}),@out::@_column__6({type = DECIMAL}),@out::@_column__7({type = DECIMAL}),@out::@_column__8({type = DECIMAL}),@out::@_column__9({type = DECIMAL}),@out::@_column__10({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store::@s_store_name : VARCHAR
      duck.projection @store::@s_store_id : VARCHAR
      duck.projection @wss::@d_week_seq : INTEGER
      duck.projection @wss::@sun_sales / @wss_1::@sun_sales : DECIMAL
      duck.projection @wss::@mon_sales / @wss_1::@mon_sales : DECIMAL
      duck.projection @wss::@tue_sales / @wss_1::@tue_sales : DECIMAL
      duck.projection @wss::@wed_sales / @wss_1::@wed_sales : DECIMAL
      duck.projection @wss::@thu_sales / @wss_1::@thu_sales : DECIMAL
      duck.projection @wss::@fri_sales / @wss_1::@fri_sales : DECIMAL
      duck.projection @wss::@sat_sales / @wss_1::@sat_sales : DECIMAL
      duck.filter @d::@d_week_seq = ((@wss_1::@d_week_seq - 52)) : BOOLEAN
      tuples.return
    }
    dbq.result %14 [@out::@s_store_name1,@out::@s_store_id1,@out::@d_week_seq1,@out::@_column_,@out::@_column__5,@out::@_column__6,@out::@_column__7,@out::@_column__8,@out::@_column__9,@out::@_column__10] => ["s_store_name1", "s_store_id1", "d_week_seq1", "_column_", "_column__5", "_column__6", "_column__7", "_column__8", "_column__9", "_column__10"] {result_id = 0 : i32, workers = 2}
    return
  }
}
