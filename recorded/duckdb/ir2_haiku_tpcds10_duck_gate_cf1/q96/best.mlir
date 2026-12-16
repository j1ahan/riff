module {
  dbq.table @household_demographics {columns = {hd_demo_sk = INTEGER, hd_dep_count = INTEGER}}
  dbq.table @store {columns = {s_store_name = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_hdemo_sk = INTEGER, ss_sold_time_sk = INTEGER, ss_store_sk = INTEGER}}
  dbq.table @time_dim {columns = {t_hour = INTEGER, t_minute = INTEGER, t_time_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_hdemo_sk => @store_sales::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["hd_dep_count = CAST(0 AS INTEGER)"], rows = 655.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics::@hd_dep_count({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(t_hour = CAST(16 AS INTEGER)) AND (t_minute >= CAST(30 AS INTEGER))"], rows = 3600.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim::@t_hour({type = INTEGER}), t_minute => @time_dim::@t_minute({type = INTEGER}), t_time_sk => @time_dim::@t_time_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["s_store_name = 'ese'"], rows = 12.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %4 = dbq.join inner %2, %0  on [@time_dim::@t_time_sk] = [@store_sales::@ss_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1200041.0 : f64}
    %5 = dbq.join inner %1, %4  on [@household_demographics::@hd_demo_sk] = [@store_sales::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 117370.0 : f64}
    %6 = dbq.join inner %3, %5  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 14084.0 : f64}
    %7 = dbq.aggregate %6 [] computes : [@out::@count_star__({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection count_star() : BIGINT
      duck.aggregate count_star() : BIGINT
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %7 [@out::@count_star__] => ["count_star__"] {result_id = 0 : i32, workers = 8}
    return
  }
}
