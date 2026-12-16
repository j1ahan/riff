module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_day_name = VARCHAR, d_year = INTEGER}}
  dbq.table @store {columns = {s_gmt_offset = DECIMAL(5,2), s_store_id = VARCHAR, s_store_name = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_sales_price = DECIMAL(7,2), ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["d_year = CAST(2000 AS INTEGER)"], rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_day_name => @date_dim::@d_day_name({type = VARCHAR}), d_year => @date_dim::@d_year({type = INTEGER})}
    %1 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL(7,2)}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["CAST(s_gmt_offset AS DECIMAL(12,2)) = CAST(-6 AS DECIMAL(12,2))"], rows = 51.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_gmt_offset => @store::@s_gmt_offset({type = DECIMAL(5,2)}), s_store_id => @store::@s_store_id({type = VARCHAR}), s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %3 = dbq.join inner %0, %1  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 112366.0 : f64}
    %4 = dbq.join inner %2, %3  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 57307.0 : f64}
    %5 = dbq.aggregate %4 [] computes : [@out::@s_store_name({type = VARCHAR}),@out::@s_store_id({type = VARCHAR}),@out::@sun_sales({type = DECIMAL(38,2)}),@out::@mon_sales({type = DECIMAL(38,2)}),@out::@tue_sales({type = DECIMAL(38,2)}),@out::@wed_sales({type = DECIMAL(38,2)}),@out::@thu_sales({type = DECIMAL(38,2)}),@out::@fri_sales({type = DECIMAL(38,2)}),@out::@sat_sales({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection s_store_name : VARCHAR
      duck.projection s_store_id : VARCHAR
      duck.projection sun_sales : DECIMAL(38,2)
      duck.projection mon_sales : DECIMAL(38,2)
      duck.projection tue_sales : DECIMAL(38,2)
      duck.projection wed_sales : DECIMAL(38,2)
      duck.projection thu_sales : DECIMAL(38,2)
      duck.projection fri_sales : DECIMAL(38,2)
      duck.projection sat_sales : DECIMAL(38,2)
      duck.aggregate @store::@s_store_name : VARCHAR
      duck.aggregate @store::@s_store_id : VARCHAR
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_day_name = CAST('Sunday' AS VARCHAR))) THEN (@store_sales::@ss_sales_price) ELSE CAST(NULL AS DECIMAL(7,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_day_name = CAST('Monday' AS VARCHAR))) THEN (@store_sales::@ss_sales_price) ELSE CAST(NULL AS DECIMAL(7,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_day_name = CAST('Tuesday' AS VARCHAR))) THEN (@store_sales::@ss_sales_price) ELSE CAST(NULL AS DECIMAL(7,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_day_name = CAST('Wednesday' AS VARCHAR))) THEN (@store_sales::@ss_sales_price) ELSE CAST(NULL AS DECIMAL(7,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_day_name = CAST('Thursday' AS VARCHAR))) THEN (@store_sales::@ss_sales_price) ELSE CAST(NULL AS DECIMAL(7,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_day_name = CAST('Friday' AS VARCHAR))) THEN (@store_sales::@ss_sales_price) ELSE CAST(NULL AS DECIMAL(7,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_day_name = CAST('Saturday' AS VARCHAR))) THEN (@store_sales::@ss_sales_price) ELSE CAST(NULL AS DECIMAL(7,2)) END) : DECIMAL(38,2)
      tuples.return
    }
    dbq.result %5 [@out::@s_store_name,@out::@s_store_id,@out::@sun_sales,@out::@mon_sales,@out::@tue_sales,@out::@wed_sales,@out::@thu_sales,@out::@fri_sales,@out::@sat_sales] => ["s_store_name", "s_store_id", "sun_sales", "mon_sales", "tue_sales", "wed_sales", "thu_sales", "fri_sales", "sat_sales"] {result_id = 0 : i32, workers = 8}
    return
  }
}
