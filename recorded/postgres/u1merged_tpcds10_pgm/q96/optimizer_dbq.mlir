module {
  dbq.table @household_demographics {columns = {hd_demo_sk = INTEGER, hd_dep_count = INTEGER}}
  dbq.table @store {columns = {s_store_name = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_hdemo_sk = INTEGER, ss_sold_time_sk = INTEGER, ss_store_sk = INTEGER}}
  dbq.table @time_dim {columns = {t_hour = INTEGER, t_minute = INTEGER, t_time_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["hd_dep_count = 0"], rows = 720.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64, pg_access = "seq", pg_indexes = "household_demographics_pkey on (hd_demo_sk)"} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics::@hd_dep_count({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["s_store_name = 'ese'"], rows = 14.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_hdemo_sk => @store_sales::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(t_minute >= 30) AND (t_hour = 16)"], rows = 1850.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64, pg_access = "seq", pg_indexes = "time_dim_pkey on (t_time_sk)"} strategy = full columns: {t_hour => @time_dim::@t_hour({type = INTEGER}), t_minute => @time_dim::@t_minute({type = INTEGER}), t_time_sk => @time_dim::@t_time_sk({type = INTEGER})}
    %4 = dbq.join inner %3, %2  on [@time_dim::@t_time_sk] = [@store_sales::@ss_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 589029.0 : f64, pg_method = "hash"}
    %5 = dbq.join inner %0, %4  on [@household_demographics::@hd_demo_sk] = [@store_sales::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 56268.0 : f64, pg_method = "hash"}
    %6 = dbq.join inner %1, %5  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7377.0 : f64, pg_method = "hash"}
    %7 = dbq.aggregate %6 [] computes : [@out::@count({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate count(*) : BIGINT
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %7 [@out::@count] => ["count"] {result_id = 0 : i32, workers = 2}
    return
  }
}
