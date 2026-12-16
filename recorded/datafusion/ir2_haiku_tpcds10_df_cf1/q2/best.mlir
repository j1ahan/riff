module {
  dbq.table @catalog_sales {columns = {cs_ext_sales_price = DECIMAL, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_day_name = VARCHAR, d_week_seq = INTEGER, d_year = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = DECIMAL, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %3 = dbq.scan  {pushdown = ["d_year = Int32(1998)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_week_seq => @date_dim_2::@d_week_seq({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %2 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_day_name => @date_dim::@d_day_name({type = VARCHAR}), d_week_seq => @date_dim::@d_week_seq({type = INTEGER})}
    %6 = dbq.scan  {table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %8 = dbq.fence %6 computes : [@t16::@c0({type = INTEGER}),@t16::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: x : VARCHAR
      duck.projection @web_sales::@ws_sold_date_sk AS sold_date_sk : INTEGER
      duck.projection @web_sales::@ws_ext_sales_price AS sales_price : DECIMAL
      tuples.return
    }
    %0 = dbq.scan  {table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %9 = dbq.fence %0 computes : [@t8::@c0({type = INTEGER}),@t8::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_sales::@cs_sold_date_sk AS sold_date_sk : INTEGER
      duck.projection @catalog_sales::@cs_ext_sales_price AS sales_price : DECIMAL
      tuples.return
    }
    %10 = dbq.fence %8, %9 computes : [@t11::@c0({type = INTEGER}),@t11::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: wscs : VARCHAR
      duck.union Union : VARCHAR
      tuples.return
    } attributes {rows = 21598827.0 : f64}
    %11 = dbq.join inner %2, %10  on [@date_dim::@d_date_sk] = [@t11::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 21598827.0 : f64}
    %12 = dbq.fence %11 computes : [@t10::@c0({type = INTEGER}),@t10::@c1({type = DECIMAL}),@t10::@c2({type = DECIMAL}),@t10::@c3({type = DECIMAL}),@t10::@c4({type = DECIMAL}),@t10::@c5({type = DECIMAL}),@t10::@c6({type = DECIMAL}),@t10::@c7({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: wswscs : VARCHAR
      duck.projection date_dim.d_week_seq : INTEGER
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Sunday') THEN wscs.sales_price ELSE NULL END) AS sun_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Monday') THEN wscs.sales_price ELSE NULL END) AS mon_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Tuesday') THEN wscs.sales_price ELSE NULL END) AS tue_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Wednesday') THEN wscs.sales_price ELSE NULL END) AS wed_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Thursday') THEN wscs.sales_price ELSE NULL END) AS thu_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Friday') THEN wscs.sales_price ELSE NULL END) AS fri_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Saturday') THEN wscs.sales_price ELSE NULL END) AS sat_sales : DECIMAL
      duck.aggregate @date_dim::@d_week_seq : INTEGER
      duck.aggregate sum(CASE WHEN @date_dim::@d_day_name = Utf8('Sunday') THEN @t11::@c1 ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Sunday') THEN wscs.sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim::@d_day_name = Utf8('Monday') THEN @t11::@c1 ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Monday') THEN wscs.sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim::@d_day_name = Utf8('Tuesday') THEN @t11::@c1 ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Tuesday') THEN wscs.sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim::@d_day_name = Utf8('Wednesday') THEN @t11::@c1 ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Wednesday') THEN wscs.sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim::@d_day_name = Utf8('Thursday') THEN @t11::@c1 ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Thursday') THEN wscs.sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim::@d_day_name = Utf8('Friday') THEN @t11::@c1 ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Friday') THEN wscs.sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim::@d_day_name = Utf8('Saturday') THEN @t11::@c1 ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Saturday') THEN wscs.sales_price ELSE NULL END) : DECIMAL
      duck.projection @t11::@c1 : DECIMAL
      duck.projection @date_dim::@d_week_seq : INTEGER
      duck.projection @date_dim::@d_day_name : VARCHAR
      tuples.return
    } attributes {rows = 21598827.0 : f64}
    %13 = dbq.join inner %3, %12  on [@date_dim_2::@d_week_seq] = [@t10::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %14 = dbq.fence %13 computes : [@t9::@c0({type = INTEGER}),@t9::@c1({type = DECIMAL}),@t9::@c2({type = DECIMAL}),@t9::@c3({type = DECIMAL}),@t9::@c4({type = DECIMAL}),@t9::@c5({type = DECIMAL}),@t9::@c6({type = DECIMAL}),@t9::@c7({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: y : VARCHAR
      duck.projection @t10::@c0 AS d_week_seq1 : INTEGER
      duck.projection @t10::@c1 AS sun_sales1 : DECIMAL
      duck.projection @t10::@c2 AS mon_sales1 : DECIMAL
      duck.projection @t10::@c3 AS tue_sales1 : DECIMAL
      duck.projection @t10::@c4 AS wed_sales1 : DECIMAL
      duck.projection @t10::@c5 AS thu_sales1 : DECIMAL
      duck.projection @t10::@c6 AS fri_sales1 : DECIMAL
      duck.projection @t10::@c7 AS sat_sales1 : DECIMAL
      tuples.return
    }
    %5 = dbq.scan  {pushdown = ["d_year = Int32(1999)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_week_seq => @date_dim_4::@d_week_seq({type = INTEGER}), d_year => @date_dim_4::@d_year({type = INTEGER})}
    %4 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER}), d_day_name => @date_dim_3::@d_day_name({type = VARCHAR}), d_week_seq => @date_dim_3::@d_week_seq({type = INTEGER})}
    %7 = dbq.scan  {table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales_2::@ws_ext_sales_price({type = DECIMAL}), ws_sold_date_sk => @web_sales_2::@ws_sold_date_sk({type = INTEGER})}
    %15 = dbq.fence %7 computes : [@t17::@c0({type = INTEGER}),@t17::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: x : VARCHAR
      duck.projection @web_sales_2::@ws_sold_date_sk AS sold_date_sk : INTEGER
      duck.projection @web_sales_2::@ws_ext_sales_price AS sales_price : DECIMAL
      tuples.return
    }
    %1 = dbq.scan  {table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_ext_sales_price => @catalog_sales_2::@cs_ext_sales_price({type = DECIMAL}), cs_sold_date_sk => @catalog_sales_2::@cs_sold_date_sk({type = INTEGER})}
    %16 = dbq.fence %1 computes : [@t12::@c0({type = INTEGER}),@t12::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_sales_2::@cs_sold_date_sk AS sold_date_sk : INTEGER
      duck.projection @catalog_sales_2::@cs_ext_sales_price AS sales_price : DECIMAL
      tuples.return
    }
    %17 = dbq.fence %15, %16 computes : [@t15::@c0({type = INTEGER}),@t15::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: wscs : VARCHAR
      duck.union Union : VARCHAR
      tuples.return
    } attributes {rows = 21598827.0 : f64}
    %18 = dbq.join inner %4, %17  on [@date_dim_3::@d_date_sk] = [@t15::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 21598827.0 : f64}
    %19 = dbq.fence %18 computes : [@t14::@c0({type = INTEGER}),@t14::@c1({type = DECIMAL}),@t14::@c2({type = DECIMAL}),@t14::@c3({type = DECIMAL}),@t14::@c4({type = DECIMAL}),@t14::@c5({type = DECIMAL}),@t14::@c6({type = DECIMAL}),@t14::@c7({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: wswscs : VARCHAR
      duck.projection date_dim.d_week_seq : INTEGER
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Sunday') THEN wscs.sales_price ELSE NULL END) AS sun_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Monday') THEN wscs.sales_price ELSE NULL END) AS mon_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Tuesday') THEN wscs.sales_price ELSE NULL END) AS tue_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Wednesday') THEN wscs.sales_price ELSE NULL END) AS wed_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Thursday') THEN wscs.sales_price ELSE NULL END) AS thu_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Friday') THEN wscs.sales_price ELSE NULL END) AS fri_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Saturday') THEN wscs.sales_price ELSE NULL END) AS sat_sales : DECIMAL
      duck.aggregate @date_dim_3::@d_week_seq : INTEGER
      duck.aggregate sum(CASE WHEN @date_dim_3::@d_day_name = Utf8('Sunday') THEN @t15::@c1 ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Sunday') THEN wscs.sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim_3::@d_day_name = Utf8('Monday') THEN @t15::@c1 ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Monday') THEN wscs.sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim_3::@d_day_name = Utf8('Tuesday') THEN @t15::@c1 ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Tuesday') THEN wscs.sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim_3::@d_day_name = Utf8('Wednesday') THEN @t15::@c1 ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Wednesday') THEN wscs.sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim_3::@d_day_name = Utf8('Thursday') THEN @t15::@c1 ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Thursday') THEN wscs.sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim_3::@d_day_name = Utf8('Friday') THEN @t15::@c1 ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Friday') THEN wscs.sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim_3::@d_day_name = Utf8('Saturday') THEN @t15::@c1 ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Saturday') THEN wscs.sales_price ELSE NULL END) : DECIMAL
      duck.projection @t15::@c1 : DECIMAL
      duck.projection @date_dim_3::@d_week_seq : INTEGER
      duck.projection @date_dim_3::@d_day_name : VARCHAR
      tuples.return
    } attributes {rows = 21598827.0 : f64}
    %20 = dbq.join inner %5, %19  on [@date_dim_4::@d_week_seq] = [@t14::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %21 = dbq.fence %20 computes : [@t13::@c0({type = INTEGER}),@t13::@c1({type = DECIMAL}),@t13::@c2({type = DECIMAL}),@t13::@c3({type = DECIMAL}),@t13::@c4({type = DECIMAL}),@t13::@c5({type = DECIMAL}),@t13::@c6({type = DECIMAL}),@t13::@c7({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: z : VARCHAR
      duck.projection @t14::@c0 AS d_week_seq2 : INTEGER
      duck.projection @t14::@c1 AS sun_sales2 : DECIMAL
      duck.projection @t14::@c2 AS mon_sales2 : DECIMAL
      duck.projection @t14::@c3 AS tue_sales2 : DECIMAL
      duck.projection @t14::@c4 AS wed_sales2 : DECIMAL
      duck.projection @t14::@c5 AS thu_sales2 : DECIMAL
      duck.projection @t14::@c6 AS fri_sales2 : DECIMAL
      duck.projection @t14::@c7 AS sat_sales2 : DECIMAL
      tuples.return
    }
    %22 = dbq.fence %14, %21 computes : [@out::@d_week_seq1({type = INTEGER}),@out::@round_y_sun_sales1___z_sun_sales2_Int64_2__({type = DOUBLE}),@out::@round_y_mon_sales1___z_mon_sales2_Int64_2__({type = DOUBLE}),@out::@round_y_tue_sales1___z_tue_sales2_Int64_2__({type = DOUBLE}),@out::@round_y_wed_sales1___z_wed_sales2_Int64_2__({type = DOUBLE}),@out::@round_y_thu_sales1___z_thu_sales2_Int64_2__({type = DOUBLE}),@out::@round_y_fri_sales1___z_fri_sales2_Int64_2__({type = DOUBLE}),@out::@round_y_sat_sales1___z_sat_sales2_Int64_2__({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: y.d_week_seq1 ASC NULLS LAST : VARCHAR
      duck.projection @t9::@c0 : INTEGER
      duck.projection round(CAST(@t9::@c1 / @t13::@c1 AS Float64), Int64(2)) : DOUBLE
      duck.projection round(CAST(@t9::@c2 / @t13::@c2 AS Float64), Int64(2)) : DOUBLE
      duck.projection round(CAST(@t9::@c3 / @t13::@c3 AS Float64), Int64(2)) : DOUBLE
      duck.projection round(CAST(@t9::@c4 / @t13::@c4 AS Float64), Int64(2)) : DOUBLE
      duck.projection round(CAST(@t9::@c5 / @t13::@c5 AS Float64), Int64(2)) : DOUBLE
      duck.projection round(CAST(@t9::@c6 / @t13::@c6 AS Float64), Int64(2)) : DOUBLE
      duck.projection round(CAST(@t9::@c7 / @t13::@c7 AS Float64), Int64(2)) : DOUBLE
      duck.join inner Inner Join: CAST(y.d_week_seq1 AS Int64) = CAST(z.d_week_seq2 AS Int64) - Int64(53) : VARCHAR
      tuples.return
    }
    dbq.result %22 [@out::@d_week_seq1,@out::@round_y_sun_sales1___z_sun_sales2_Int64_2__,@out::@round_y_mon_sales1___z_mon_sales2_Int64_2__,@out::@round_y_tue_sales1___z_tue_sales2_Int64_2__,@out::@round_y_wed_sales1___z_wed_sales2_Int64_2__,@out::@round_y_thu_sales1___z_thu_sales2_Int64_2__,@out::@round_y_fri_sales1___z_fri_sales2_Int64_2__,@out::@round_y_sat_sales1___z_sat_sales2_Int64_2__] => ["d_week_seq1", "round_y_sun_sales1___z_sun_sales2_Int64_2__", "round_y_mon_sales1___z_mon_sales2_Int64_2__", "round_y_tue_sales1___z_tue_sales2_Int64_2__", "round_y_wed_sales1___z_wed_sales2_Int64_2__", "round_y_thu_sales1___z_thu_sales2_Int64_2__", "round_y_fri_sales1___z_fri_sales2_Int64_2__", "round_y_sat_sales1___z_sat_sales2_Int64_2__"] {result_id = 0 : i32, workers = 8}
    return
  }
}
