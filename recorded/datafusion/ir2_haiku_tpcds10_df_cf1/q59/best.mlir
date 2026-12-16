module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_day_name = VARCHAR, d_month_seq = INTEGER, d_week_seq = INTEGER}}
  dbq.table @store {columns = {s_store_id = VARCHAR, s_store_name = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_sales_price = DECIMAL, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(d_month_seq >= Int32(1211)) AND (d_month_seq <= Int32(1222))"], rows = 366.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_month_seq => @d::@d_month_seq({type = INTEGER}), d_week_seq => @d::@d_week_seq({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(d_month_seq >= Int32(1223)) AND (d_month_seq <= Int32(1234))"], rows = 366.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_month_seq => @d_2::@d_month_seq({type = INTEGER}), d_week_seq => @d_2::@d_week_seq({type = INTEGER})}
    %2 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_day_name => @date_dim::@d_day_name({type = VARCHAR}), d_week_seq => @date_dim::@d_week_seq({type = INTEGER})}
    %3 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_day_name => @date_dim_2::@d_day_name({type = VARCHAR}), d_week_seq => @date_dim_2::@d_week_seq({type = INTEGER})}
    %4 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_id => @store::@s_store_id({type = VARCHAR}), s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_id => @store_2::@s_store_id({type = VARCHAR}), s_store_sk => @store_2::@s_store_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %7 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_sales_price => @store_sales_2::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales_2::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales_2::@ss_store_sk({type = INTEGER})}
    %8 = dbq.join inner %2, %6  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %9 = dbq.fence %8 computes : [@t10::@c0({type = INTEGER}),@t10::@c1({type = INTEGER}),@t10::@c2({type = DECIMAL}),@t10::@c3({type = DECIMAL}),@t10::@c4({type = DECIMAL}),@t10::@c5({type = DECIMAL}),@t10::@c6({type = DECIMAL}),@t10::@c7({type = DECIMAL}),@t10::@c8({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: wss : VARCHAR
      duck.projection date_dim.d_week_seq : INTEGER
      duck.projection store_sales.ss_store_sk : INTEGER
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Sunday') THEN store_sales.ss_sales_price ELSE NULL END) AS sun_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Monday') THEN store_sales.ss_sales_price ELSE NULL END) AS mon_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Tuesday') THEN store_sales.ss_sales_price ELSE NULL END) AS tue_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Wednesday') THEN store_sales.ss_sales_price ELSE NULL END) AS wed_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Thursday') THEN store_sales.ss_sales_price ELSE NULL END) AS thu_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Friday') THEN store_sales.ss_sales_price ELSE NULL END) AS fri_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Saturday') THEN store_sales.ss_sales_price ELSE NULL END) AS sat_sales : DECIMAL
      duck.aggregate @date_dim::@d_week_seq : INTEGER
      duck.aggregate @store_sales::@ss_store_sk : INTEGER
      duck.aggregate sum(CASE WHEN @date_dim::@d_day_name = Utf8('Sunday') THEN @store_sales::@ss_sales_price ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Sunday') THEN store_sales.ss_sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim::@d_day_name = Utf8('Monday') THEN @store_sales::@ss_sales_price ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Monday') THEN store_sales.ss_sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim::@d_day_name = Utf8('Tuesday') THEN @store_sales::@ss_sales_price ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Tuesday') THEN store_sales.ss_sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim::@d_day_name = Utf8('Wednesday') THEN @store_sales::@ss_sales_price ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Wednesday') THEN store_sales.ss_sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim::@d_day_name = Utf8('Thursday') THEN @store_sales::@ss_sales_price ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Thursday') THEN store_sales.ss_sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim::@d_day_name = Utf8('Friday') THEN @store_sales::@ss_sales_price ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Friday') THEN store_sales.ss_sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim::@d_day_name = Utf8('Saturday') THEN @store_sales::@ss_sales_price ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Saturday') THEN store_sales.ss_sales_price ELSE NULL END) : DECIMAL
      duck.projection @store_sales::@ss_store_sk : INTEGER
      duck.projection @store_sales::@ss_sales_price : DECIMAL
      duck.projection @date_dim::@d_week_seq : INTEGER
      duck.projection @date_dim::@d_day_name : VARCHAR
      tuples.return
    } attributes {rows = 28800991.0 : f64}
    %10 = dbq.join inner %4, %9  on [@store::@s_store_sk] = [@t10::@c1] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %11 = dbq.join inner %0, %10  on [@d::@d_week_seq] = [@t10::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %12 = dbq.fence %11 computes : [@t8::@c0({type = VARCHAR}),@t8::@c1({type = INTEGER}),@t8::@c2({type = VARCHAR}),@t8::@c3({type = DECIMAL}),@t8::@c4({type = DECIMAL}),@t8::@c5({type = DECIMAL}),@t8::@c6({type = DECIMAL}),@t8::@c7({type = DECIMAL}),@t8::@c8({type = DECIMAL}),@t8::@c9({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: y : VARCHAR
      duck.projection @store::@s_store_name AS s_store_name1 : VARCHAR
      duck.projection @t10::@c0 AS d_week_seq1 : INTEGER
      duck.projection @store::@s_store_id AS s_store_id1 : VARCHAR
      duck.projection @t10::@c2 AS sun_sales1 : DECIMAL
      duck.projection @t10::@c3 AS mon_sales1 : DECIMAL
      duck.projection @t10::@c4 AS tue_sales1 : DECIMAL
      duck.projection @t10::@c5 AS wed_sales1 : DECIMAL
      duck.projection @t10::@c6 AS thu_sales1 : DECIMAL
      duck.projection @t10::@c7 AS fri_sales1 : DECIMAL
      duck.projection @t10::@c8 AS sat_sales1 : DECIMAL
      tuples.return
    }
    %13 = dbq.join inner %3, %7  on [@date_dim_2::@d_date_sk] = [@store_sales_2::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %14 = dbq.fence %13 computes : [@t11::@c0({type = INTEGER}),@t11::@c1({type = INTEGER}),@t11::@c2({type = DECIMAL}),@t11::@c3({type = DECIMAL}),@t11::@c4({type = DECIMAL}),@t11::@c5({type = DECIMAL}),@t11::@c6({type = DECIMAL}),@t11::@c7({type = DECIMAL}),@t11::@c8({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: wss : VARCHAR
      duck.projection date_dim.d_week_seq : INTEGER
      duck.projection store_sales.ss_store_sk : INTEGER
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Sunday') THEN store_sales.ss_sales_price ELSE NULL END) AS sun_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Monday') THEN store_sales.ss_sales_price ELSE NULL END) AS mon_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Tuesday') THEN store_sales.ss_sales_price ELSE NULL END) AS tue_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Wednesday') THEN store_sales.ss_sales_price ELSE NULL END) AS wed_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Thursday') THEN store_sales.ss_sales_price ELSE NULL END) AS thu_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Friday') THEN store_sales.ss_sales_price ELSE NULL END) AS fri_sales : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_day_name = Utf8('Saturday') THEN store_sales.ss_sales_price ELSE NULL END) AS sat_sales : DECIMAL
      duck.aggregate @date_dim_2::@d_week_seq : INTEGER
      duck.aggregate @store_sales_2::@ss_store_sk : INTEGER
      duck.aggregate sum(CASE WHEN @date_dim_2::@d_day_name = Utf8('Sunday') THEN @store_sales_2::@ss_sales_price ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Sunday') THEN store_sales.ss_sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim_2::@d_day_name = Utf8('Monday') THEN @store_sales_2::@ss_sales_price ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Monday') THEN store_sales.ss_sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim_2::@d_day_name = Utf8('Tuesday') THEN @store_sales_2::@ss_sales_price ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Tuesday') THEN store_sales.ss_sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim_2::@d_day_name = Utf8('Wednesday') THEN @store_sales_2::@ss_sales_price ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Wednesday') THEN store_sales.ss_sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim_2::@d_day_name = Utf8('Thursday') THEN @store_sales_2::@ss_sales_price ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Thursday') THEN store_sales.ss_sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim_2::@d_day_name = Utf8('Friday') THEN @store_sales_2::@ss_sales_price ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Friday') THEN store_sales.ss_sales_price ELSE NULL END) : DECIMAL
      duck.aggregate sum(CASE WHEN @date_dim_2::@d_day_name = Utf8('Saturday') THEN @store_sales_2::@ss_sales_price ELSE Decimal128(None,7,2) END) AS sum(CASE WHEN date_dim.d_day_name = Utf8('Saturday') THEN store_sales.ss_sales_price ELSE NULL END) : DECIMAL
      duck.projection @store_sales_2::@ss_store_sk : INTEGER
      duck.projection @store_sales_2::@ss_sales_price : DECIMAL
      duck.projection @date_dim_2::@d_week_seq : INTEGER
      duck.projection @date_dim_2::@d_day_name : VARCHAR
      tuples.return
    } attributes {rows = 28800991.0 : f64}
    %15 = dbq.join inner %5, %14  on [@store_2::@s_store_sk] = [@t11::@c1] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %16 = dbq.join inner %1, %15  on [@d_2::@d_week_seq] = [@t11::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %17 = dbq.fence %16 computes : [@t9::@c0({type = INTEGER}),@t9::@c1({type = VARCHAR}),@t9::@c2({type = DECIMAL}),@t9::@c3({type = DECIMAL}),@t9::@c4({type = DECIMAL}),@t9::@c5({type = DECIMAL}),@t9::@c6({type = DECIMAL}),@t9::@c7({type = DECIMAL}),@t9::@c8({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: x : VARCHAR
      duck.projection @t11::@c0 AS d_week_seq2 : INTEGER
      duck.projection @store_2::@s_store_id AS s_store_id2 : VARCHAR
      duck.projection @t11::@c2 AS sun_sales2 : DECIMAL
      duck.projection @t11::@c3 AS mon_sales2 : DECIMAL
      duck.projection @t11::@c4 AS tue_sales2 : DECIMAL
      duck.projection @t11::@c5 AS wed_sales2 : DECIMAL
      duck.projection @t11::@c6 AS thu_sales2 : DECIMAL
      duck.projection @t11::@c7 AS fri_sales2 : DECIMAL
      duck.projection @t11::@c8 AS sat_sales2 : DECIMAL
      tuples.return
    }
    %18 = dbq.fence %12, %17 computes : [@out::@s_store_name1({type = VARCHAR}),@out::@s_store_id1({type = VARCHAR}),@out::@d_week_seq1({type = INTEGER}),@out::@y_sun_sales1___x_sun_sales2({type = DECIMAL}),@out::@y_mon_sales1___x_mon_sales2({type = DECIMAL}),@out::@y_tue_sales1___x_tue_sales2({type = DECIMAL}),@out::@y_wed_sales1___x_wed_sales2({type = DECIMAL}),@out::@y_thu_sales1___x_thu_sales2({type = DECIMAL}),@out::@y_fri_sales1___x_fri_sales2({type = DECIMAL}),@out::@y_sat_sales1___x_sat_sales2({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: y.s_store_name1 ASC NULLS LAST, y.s_store_id1 ASC NULLS LAST, y.d_week_seq1 ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection @t8::@c0 : VARCHAR
      duck.projection @t8::@c2 : VARCHAR
      duck.projection @t8::@c1 : INTEGER
      duck.projection @t8::@c3 / @t9::@c2 : DECIMAL
      duck.projection @t8::@c4 / @t9::@c3 : DECIMAL
      duck.projection @t8::@c5 / @t9::@c4 : DECIMAL
      duck.projection @t8::@c6 / @t9::@c5 : DECIMAL
      duck.projection @t8::@c7 / @t9::@c6 : DECIMAL
      duck.projection @t8::@c8 / @t9::@c7 : DECIMAL
      duck.projection @t8::@c9 / @t9::@c8 : DECIMAL
      duck.join inner Inner Join: y.s_store_id1 = x.s_store_id2, CAST(y.d_week_seq1 AS Int64) = CAST(x.d_week_seq2 AS Int64) - Int64(52) : VARCHAR
      tuples.return
    }
    dbq.result %18 [@out::@s_store_name1,@out::@s_store_id1,@out::@d_week_seq1,@out::@y_sun_sales1___x_sun_sales2,@out::@y_mon_sales1___x_mon_sales2,@out::@y_tue_sales1___x_tue_sales2,@out::@y_wed_sales1___x_wed_sales2,@out::@y_thu_sales1___x_thu_sales2,@out::@y_fri_sales1___x_fri_sales2,@out::@y_sat_sales1___x_sat_sales2] => ["s_store_name1", "s_store_id1", "d_week_seq1", "y_sun_sales1___x_sun_sales2", "y_mon_sales1___x_mon_sales2", "y_tue_sales1___x_tue_sales2", "y_wed_sales1___x_wed_sales2", "y_thu_sales1___x_thu_sales2", "y_fri_sales1___x_fri_sales2", "y_sat_sales1___x_sat_sales2"] {result_id = 0 : i32, workers = 8}
    return
  }
}
