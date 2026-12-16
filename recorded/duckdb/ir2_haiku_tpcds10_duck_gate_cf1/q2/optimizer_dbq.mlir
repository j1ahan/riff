module {
  dbq.table @catalog_sales {columns = {cs_ext_sales_price = DECIMAL(7,2), cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_day_name = VARCHAR, d_week_seq = INTEGER, d_year = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = DECIMAL(7,2), ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL(7,2)}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL(7,2)}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_day_name => @date_dim::@d_day_name({type = VARCHAR}), d_week_seq => @date_dim::@d_week_seq({type = INTEGER})}
    %3 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_week_seq => @date_dim_2::@d_week_seq({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %4 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_week_seq => @date_dim_3::@d_week_seq({type = INTEGER}), d_year => @date_dim_3::@d_year({type = INTEGER})}
    %5 = dbq.fence %0, %1 computes : [@t2::@c0({type = INTEGER}),@t2::@c1({type = DECIMAL(7,2)}),@t10::@c0({type = INTEGER}),@t10::@c1({type = DECIMAL(7,2)}),@t4::@c0({type = INTEGER}),@t4::@c1({type = DECIMAL(7,2)}),@t17::@c0({type = INTEGER}),@t17::@c1({type = DECIMAL(7,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection sold_date_sk : INTEGER
      duck.projection sales_price : DECIMAL(7,2)
      duck.projection @web_sales::@ws_sold_date_sk : INTEGER
      duck.projection @web_sales::@ws_ext_sales_price : DECIMAL(7,2)
      duck.projection @catalog_sales::@cs_sold_date_sk : INTEGER
      duck.projection @catalog_sales::@cs_ext_sales_price : DECIMAL(7,2)
      tuples.return
    }
    %6 = dbq.fence %2 computes : [@t25::@c0({type = INTEGER}),@t25::@c1({type = DECIMAL(38,2)}),@t25::@c2({type = DECIMAL(38,2)}),@t25::@c3({type = DECIMAL(38,2)}),@t25::@c4({type = DECIMAL(38,2)}),@t25::@c5({type = DECIMAL(38,2)}),@t25::@c6({type = DECIMAL(38,2)}),@t25::@c7({type = DECIMAL(38,2)}),@t26::@c0({type = INTEGER}),@t27::@c0({type = DECIMAL(38,2)}),@t27::@c1({type = DECIMAL(38,2)}),@t27::@c2({type = DECIMAL(38,2)}),@t27::@c3({type = DECIMAL(38,2)}),@t27::@c4({type = DECIMAL(38,2)}),@t27::@c5({type = DECIMAL(38,2)}),@t27::@c6({type = DECIMAL(38,2)}),@t23::@c0({type = INTEGER}),@t23::@c1({type = DECIMAL(7,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection d_week_seq : INTEGER
      duck.projection sun_sales : DECIMAL(38,2)
      duck.projection mon_sales : DECIMAL(38,2)
      duck.projection tue_sales : DECIMAL(38,2)
      duck.projection wed_sales : DECIMAL(38,2)
      duck.projection thu_sales : DECIMAL(38,2)
      duck.projection fri_sales : DECIMAL(38,2)
      duck.projection sat_sales : DECIMAL(38,2)
      duck.aggregate @date_dim::@d_week_seq : INTEGER
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_day_name = CAST('Sunday' AS VARCHAR))) THEN (sales_price) ELSE CAST(NULL AS DECIMAL(7,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_day_name = CAST('Monday' AS VARCHAR))) THEN (sales_price) ELSE CAST(NULL AS DECIMAL(7,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_day_name = CAST('Tuesday' AS VARCHAR))) THEN (sales_price) ELSE CAST(NULL AS DECIMAL(7,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_day_name = CAST('Wednesday' AS VARCHAR))) THEN (sales_price) ELSE CAST(NULL AS DECIMAL(7,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_day_name = CAST('Thursday' AS VARCHAR))) THEN (sales_price) ELSE CAST(NULL AS DECIMAL(7,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_day_name = CAST('Friday' AS VARCHAR))) THEN (sales_price) ELSE CAST(NULL AS DECIMAL(7,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_day_name = CAST('Saturday' AS VARCHAR))) THEN (sales_price) ELSE CAST(NULL AS DECIMAL(7,2)) END) : DECIMAL(38,2)
      duck.filter (@date_dim::@d_date_sk = sold_date_sk) : BOOLEAN
      tuples.return
    }
    %7 = dbq.fence %3, %4 computes : [@t47::@c0({type = INTEGER}),@t47::@c1({type = DOUBLE}),@t47::@c2({type = DOUBLE}),@t47::@c3({type = DOUBLE}),@t47::@c4({type = DOUBLE}),@t47::@c5({type = DOUBLE}),@t47::@c6({type = DOUBLE}),@t47::@c7({type = DOUBLE}),@t33::@c0({type = INTEGER}),@t33::@c1({type = DECIMAL(38,2)}),@t33::@c2({type = DECIMAL(38,2)}),@t33::@c3({type = DECIMAL(38,2)}),@t33::@c4({type = DECIMAL(38,2)}),@t33::@c5({type = DECIMAL(38,2)}),@t33::@c6({type = DECIMAL(38,2)}),@t33::@c7({type = DECIMAL(38,2)}),@t31::@c0({type = INTEGER}),@t31::@c1({type = DECIMAL(38,2)}),@t31::@c2({type = DECIMAL(38,2)}),@t31::@c3({type = DECIMAL(38,2)}),@t31::@c4({type = DECIMAL(38,2)}),@t31::@c5({type = DECIMAL(38,2)}),@t31::@c6({type = DECIMAL(38,2)}),@t31::@c7({type = DECIMAL(38,2)}),@t41::@c0({type = INTEGER}),@t41::@c1({type = DECIMAL(38,2)}),@t41::@c2({type = DECIMAL(38,2)}),@t41::@c3({type = DECIMAL(38,2)}),@t41::@c4({type = DECIMAL(38,2)}),@t41::@c5({type = DECIMAL(38,2)}),@t41::@c6({type = DECIMAL(38,2)}),@t41::@c7({type = DECIMAL(38,2)}),@t39::@c0({type = INTEGER}),@t39::@c1({type = DECIMAL(38,2)}),@t39::@c2({type = DECIMAL(38,2)}),@t39::@c3({type = DECIMAL(38,2)}),@t39::@c4({type = DECIMAL(38,2)}),@t39::@c5({type = DECIMAL(38,2)}),@t39::@c6({type = DECIMAL(38,2)}),@t39::@c7({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection d_week_seq1 : INTEGER
      duck.projection round((CAST(sun_sales1 AS DOUBLE) / CAST(sun_sales2 AS DOUBLE)), 2) : DOUBLE
      duck.projection round((CAST(mon_sales1 AS DOUBLE) / CAST(mon_sales2 AS DOUBLE)), 2) : DOUBLE
      duck.projection round((CAST(tue_sales1 AS DOUBLE) / CAST(tue_sales2 AS DOUBLE)), 2) : DOUBLE
      duck.projection round((CAST(wed_sales1 AS DOUBLE) / CAST(wed_sales2 AS DOUBLE)), 2) : DOUBLE
      duck.projection round((CAST(thu_sales1 AS DOUBLE) / CAST(thu_sales2 AS DOUBLE)), 2) : DOUBLE
      duck.projection round((CAST(fri_sales1 AS DOUBLE) / CAST(fri_sales2 AS DOUBLE)), 2) : DOUBLE
      duck.projection round((CAST(sat_sales1 AS DOUBLE) / CAST(sat_sales2 AS DOUBLE)), 2) : DOUBLE
      duck.filter (d_week_seq1 = (d_week_seq2 - 53)) : BOOLEAN
      duck.projection d_week_seq1 : INTEGER
      duck.projection sun_sales1 : DECIMAL(38,2)
      duck.projection mon_sales1 : DECIMAL(38,2)
      duck.projection tue_sales1 : DECIMAL(38,2)
      duck.projection wed_sales1 : DECIMAL(38,2)
      duck.projection thu_sales1 : DECIMAL(38,2)
      duck.projection fri_sales1 : DECIMAL(38,2)
      duck.projection sat_sales1 : DECIMAL(38,2)
      duck.filter (@date_dim_2::@d_week_seq = d_week_seq) : BOOLEAN
      duck.filter (@date_dim_2::@d_year = CAST(1998 AS INTEGER)) : BOOLEAN
      duck.projection d_week_seq2 : INTEGER
      duck.projection sun_sales2 : DECIMAL(38,2)
      duck.projection mon_sales2 : DECIMAL(38,2)
      duck.projection tue_sales2 : DECIMAL(38,2)
      duck.projection wed_sales2 : DECIMAL(38,2)
      duck.projection thu_sales2 : DECIMAL(38,2)
      duck.projection fri_sales2 : DECIMAL(38,2)
      duck.projection sat_sales2 : DECIMAL(38,2)
      duck.filter (@date_dim_3::@d_week_seq = d_week_seq) : BOOLEAN
      duck.filter (@date_dim_3::@d_year = (1998 + 1)) : BOOLEAN
      tuples.return
    }
    %8 = dbq.fence %6, %7 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %9 = dbq.fence %5, %8 computes : [@out::@sold_date_sk({type = INTEGER}),@out::@sales_price({type = DECIMAL(7,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    dbq.result %9 [@out::@sold_date_sk,@out::@sales_price] => ["sold_date_sk", "sales_price"] {result_id = 0 : i32, workers = 8}
    return
  }
}
