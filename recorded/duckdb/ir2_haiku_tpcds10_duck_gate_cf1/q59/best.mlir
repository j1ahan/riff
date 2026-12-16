module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_day_name = VARCHAR, d_month_seq = INTEGER, d_week_seq = INTEGER}}
  dbq.table @store {columns = {s_store_id = VARCHAR, s_store_name = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_sales_price = DECIMAL(7,2), ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL(7,2)}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_day_name => @date_dim::@d_day_name({type = VARCHAR}), d_week_seq => @date_dim::@d_week_seq({type = INTEGER})}
    %2 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_id => @store::@s_store_id({type = VARCHAR}), s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_month_seq => @date_dim_2::@d_month_seq({type = INTEGER}), d_week_seq => @date_dim_2::@d_week_seq({type = INTEGER})}
    %4 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_id => @store_2::@s_store_id({type = VARCHAR}), s_store_name => @store_2::@s_store_name({type = VARCHAR}), s_store_sk => @store_2::@s_store_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_month_seq => @date_dim_3::@d_month_seq({type = INTEGER}), d_week_seq => @date_dim_3::@d_week_seq({type = INTEGER})}
    %6 = dbq.join inner %1, %0  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %7 = dbq.fence %6 computes : [@t3::@c0({type = INTEGER}),@t3::@c1({type = INTEGER}),@t3::@c2({type = DECIMAL(38,2)}),@t3::@c3({type = DECIMAL(38,2)}),@t3::@c4({type = DECIMAL(38,2)}),@t3::@c5({type = DECIMAL(38,2)}),@t3::@c6({type = DECIMAL(38,2)}),@t3::@c7({type = DECIMAL(38,2)}),@t3::@c8({type = DECIMAL(38,2)}),@t4::@c0({type = INTEGER}),@t4::@c1({type = INTEGER}),@t5::@c0({type = DECIMAL(38,2)}),@t5::@c1({type = DECIMAL(38,2)}),@t5::@c2({type = DECIMAL(38,2)}),@t5::@c3({type = DECIMAL(38,2)}),@t5::@c4({type = DECIMAL(38,2)}),@t5::@c5({type = DECIMAL(38,2)}),@t5::@c6({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection d_week_seq : INTEGER
      duck.projection ss_store_sk : INTEGER
      duck.projection sun_sales : DECIMAL(38,2)
      duck.projection mon_sales : DECIMAL(38,2)
      duck.projection tue_sales : DECIMAL(38,2)
      duck.projection wed_sales : DECIMAL(38,2)
      duck.projection thu_sales : DECIMAL(38,2)
      duck.projection fri_sales : DECIMAL(38,2)
      duck.projection sat_sales : DECIMAL(38,2)
      duck.aggregate @date_dim::@d_week_seq : INTEGER
      duck.aggregate @store_sales::@ss_store_sk : INTEGER
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_day_name = CAST('Sunday' AS VARCHAR))) THEN (@store_sales::@ss_sales_price) ELSE CAST(NULL AS DECIMAL(7,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_day_name = CAST('Monday' AS VARCHAR))) THEN (@store_sales::@ss_sales_price) ELSE CAST(NULL AS DECIMAL(7,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_day_name = CAST('Tuesday' AS VARCHAR))) THEN (@store_sales::@ss_sales_price) ELSE CAST(NULL AS DECIMAL(7,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_day_name = CAST('Wednesday' AS VARCHAR))) THEN (@store_sales::@ss_sales_price) ELSE CAST(NULL AS DECIMAL(7,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_day_name = CAST('Thursday' AS VARCHAR))) THEN (@store_sales::@ss_sales_price) ELSE CAST(NULL AS DECIMAL(7,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_day_name = CAST('Friday' AS VARCHAR))) THEN (@store_sales::@ss_sales_price) ELSE CAST(NULL AS DECIMAL(7,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_day_name = CAST('Saturday' AS VARCHAR))) THEN (@store_sales::@ss_sales_price) ELSE CAST(NULL AS DECIMAL(7,2)) END) : DECIMAL(38,2)
      tuples.return
    }
    %8 = dbq.fence %2, %3 computes : [@t12::@c0({type = VARCHAR}),@t12::@c1({type = INTEGER}),@t12::@c2({type = VARCHAR}),@t12::@c3({type = DECIMAL(38,2)}),@t12::@c4({type = DECIMAL(38,2)}),@t12::@c5({type = DECIMAL(38,2)}),@t12::@c6({type = DECIMAL(38,2)}),@t12::@c7({type = DECIMAL(38,2)}),@t12::@c8({type = DECIMAL(38,2)}),@t12::@c9({type = DECIMAL(38,2)}),@t9::@c0({type = INTEGER}),@t9::@c1({type = INTEGER}),@t9::@c2({type = DECIMAL(38,2)}),@t9::@c3({type = DECIMAL(38,2)}),@t9::@c4({type = DECIMAL(38,2)}),@t9::@c5({type = DECIMAL(38,2)}),@t9::@c6({type = DECIMAL(38,2)}),@t9::@c7({type = DECIMAL(38,2)}),@t9::@c8({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store::@s_store_name : VARCHAR
      duck.projection d_week_seq1 : INTEGER
      duck.projection @store::@s_store_id : VARCHAR
      duck.projection sun_sales1 : DECIMAL(38,2)
      duck.projection mon_sales1 : DECIMAL(38,2)
      duck.projection tue_sales1 : DECIMAL(38,2)
      duck.projection wed_sales1 : DECIMAL(38,2)
      duck.projection thu_sales1 : DECIMAL(38,2)
      duck.projection fri_sales1 : DECIMAL(38,2)
      duck.projection sat_sales1 : DECIMAL(38,2)
      duck.filter (@date_dim_2::@d_week_seq = d_week_seq) : BOOLEAN
      duck.filter (ss_store_sk = @store::@s_store_sk) : BOOLEAN
      duck.filter (@date_dim_2::@d_month_seq >= CAST(1211 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_2::@d_month_seq <= (1211 + 11)) : BOOLEAN
      tuples.return
    }
    %9 = dbq.fence %4, %5 computes : [@t21::@c0({type = VARCHAR}),@t21::@c1({type = INTEGER}),@t21::@c2({type = VARCHAR}),@t21::@c3({type = DECIMAL(38,2)}),@t21::@c4({type = DECIMAL(38,2)}),@t21::@c5({type = DECIMAL(38,2)}),@t21::@c6({type = DECIMAL(38,2)}),@t21::@c7({type = DECIMAL(38,2)}),@t21::@c8({type = DECIMAL(38,2)}),@t21::@c9({type = DECIMAL(38,2)}),@t18::@c0({type = INTEGER}),@t18::@c1({type = INTEGER}),@t18::@c2({type = DECIMAL(38,2)}),@t18::@c3({type = DECIMAL(38,2)}),@t18::@c4({type = DECIMAL(38,2)}),@t18::@c5({type = DECIMAL(38,2)}),@t18::@c6({type = DECIMAL(38,2)}),@t18::@c7({type = DECIMAL(38,2)}),@t18::@c8({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_2::@s_store_name : VARCHAR
      duck.projection d_week_seq2 : INTEGER
      duck.projection @store_2::@s_store_id : VARCHAR
      duck.projection sun_sales2 : DECIMAL(38,2)
      duck.projection mon_sales2 : DECIMAL(38,2)
      duck.projection tue_sales2 : DECIMAL(38,2)
      duck.projection wed_sales2 : DECIMAL(38,2)
      duck.projection thu_sales2 : DECIMAL(38,2)
      duck.projection fri_sales2 : DECIMAL(38,2)
      duck.projection sat_sales2 : DECIMAL(38,2)
      duck.filter (@date_dim_3::@d_week_seq = d_week_seq) : BOOLEAN
      duck.filter (ss_store_sk = @store_2::@s_store_sk) : BOOLEAN
      duck.filter (@date_dim_3::@d_month_seq >= (1211 + 12)) : BOOLEAN
      duck.filter (@date_dim_3::@d_month_seq <= (1211 + 23)) : BOOLEAN
      tuples.return
    }
    %10 = dbq.fence %8, %9 computes : [@t27::@c0({type = VARCHAR}),@t27::@c1({type = VARCHAR}),@t27::@c2({type = INTEGER}),@t27::@c3({type = DOUBLE}),@t27::@c4({type = DOUBLE}),@t27::@c5({type = DOUBLE}),@t27::@c6({type = DOUBLE}),@t27::@c7({type = DOUBLE}),@t27::@c8({type = DOUBLE}),@t27::@c9({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t12::@c0 : VARCHAR
      duck.projection @t12::@c2 : VARCHAR
      duck.projection @t12::@c1 : INTEGER
      duck.projection (CAST(@t12::@c3 AS DOUBLE) / CAST(@t21::@c3 AS DOUBLE)) : DOUBLE
      duck.projection (CAST(@t12::@c4 AS DOUBLE) / CAST(@t21::@c4 AS DOUBLE)) : DOUBLE
      duck.projection (CAST(@t12::@c5 AS DOUBLE) / CAST(@t21::@c5 AS DOUBLE)) : DOUBLE
      duck.projection (CAST(@t12::@c6 AS DOUBLE) / CAST(@t21::@c6 AS DOUBLE)) : DOUBLE
      duck.projection (CAST(@t12::@c7 AS DOUBLE) / CAST(@t21::@c7 AS DOUBLE)) : DOUBLE
      duck.projection (CAST(@t12::@c8 AS DOUBLE) / CAST(@t21::@c8 AS DOUBLE)) : DOUBLE
      duck.projection (CAST(@t12::@c9 AS DOUBLE) / CAST(@t21::@c9 AS DOUBLE)) : DOUBLE
      duck.filter (@t12::@c2 = @t21::@c2) : BOOLEAN
      duck.filter (@t12::@c1 = (@t21::@c1 - 52)) : BOOLEAN
      tuples.return
    }
    %11 = dbq.fence %7, %10 computes : [@out::@d_week_seq({type = INTEGER}),@out::@ss_store_sk({type = INTEGER}),@out::@sun_sales({type = DECIMAL(38,2)}),@out::@mon_sales({type = DECIMAL(38,2)}),@out::@tue_sales({type = DECIMAL(38,2)}),@out::@wed_sales({type = DECIMAL(38,2)}),@out::@thu_sales({type = DECIMAL(38,2)}),@out::@fri_sales({type = DECIMAL(38,2)}),@out::@sat_sales({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    dbq.result %11 [@out::@d_week_seq,@out::@ss_store_sk,@out::@sun_sales,@out::@mon_sales,@out::@tue_sales,@out::@wed_sales,@out::@thu_sales,@out::@fri_sales,@out::@sat_sales] => ["d_week_seq", "ss_store_sk", "sun_sales", "mon_sales", "tue_sales", "wed_sales", "thu_sales", "fri_sales", "sat_sales"] {result_id = 0 : i32, workers = 8}
    return
  }
}
