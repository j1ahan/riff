module {
  dbq.table @household_demographics {columns = {hd_demo_sk = INTEGER, hd_dep_count = INTEGER}}
  dbq.table @store {columns = {s_store_name = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_hdemo_sk = INTEGER, ss_sold_time_sk = INTEGER, ss_store_sk = INTEGER}}
  dbq.table @time_dim {columns = {t_hour = INTEGER, t_minute = INTEGER, t_time_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["hd_dep_count = Int32(0)"], rows = 720.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics::@hd_dep_count({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["s_store_name = Utf8('ese')"], rows = 21.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_hdemo_sk => @store_sales::@ss_hdemo_sk({type = INTEGER}), ss_sold_time_sk => @store_sales::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(t_hour = Int32(16)) AND (t_minute >= Int32(30))"], rows = 1800.0 : f64, table_identifier = "time_dim", total_rows = 86400.0 : f64} strategy = full columns: {t_hour => @time_dim::@t_hour({type = INTEGER}), t_minute => @time_dim::@t_minute({type = INTEGER}), t_time_sk => @time_dim::@t_time_sk({type = INTEGER})}
    %4 = dbq.join inner %0, %2  on [@household_demographics::@hd_demo_sk] = [@store_sales::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2880099.0 : f64}
    %5 = dbq.join inner %3, %4  on [@time_dim::@t_time_sk] = [@store_sales::@ss_sold_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 110773.0 : f64}
    %6 = dbq.join inner %1, %5  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 110773.0 : f64}
    %7 = dbq.aggregate %6 [] computes : [@out::@count___({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection count(*) : BIGINT
      duck.sort Sort: count(Int64(1)) AS count(*) AS count(*) ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection count(Int64(1)) AS count(*) : BIGINT
      duck.projection count(Int64(1)) : BIGINT
      duck.aggregate count(Int64(1)) : BIGINT
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %7 [@out::@count___] => ["count___"] {result_id = 0 : i32, workers = 8}
    return
  }
}
