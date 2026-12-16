module {
  dbq.table @catalog_sales {columns = {cs_ext_sales_price = DECIMAL(7,2), cs_item_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER, d_week_seq = INTEGER}}
  dbq.table @item {columns = {i_item_id = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_ext_sales_price = DECIMAL(7,2), ss_item_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = DECIMAL(7,2), ws_item_sk = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL(7,2)}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_2::@d_date({type = DATE}), d_week_seq => @date_dim_2::@d_week_seq({type = INTEGER})}
    %4 = dbq.scan  {table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_3::@d_date({type = DATE}), d_week_seq => @date_dim_3::@d_week_seq({type = INTEGER})}
    %5 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL(7,2)}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_id => @item_2::@i_item_id({type = VARCHAR}), i_item_sk => @item_2::@i_item_sk({type = INTEGER})}
    %7 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_4::@d_date({type = DATE}), d_date_sk => @date_dim_4::@d_date_sk({type = INTEGER})}
    %8 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_5::@d_date({type = DATE}), d_week_seq => @date_dim_5::@d_week_seq({type = INTEGER})}
    %9 = dbq.scan  {table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_6::@d_date({type = DATE}), d_week_seq => @date_dim_6::@d_week_seq({type = INTEGER})}
    %10 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL(7,2)}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %11 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_id => @item_3::@i_item_id({type = VARCHAR}), i_item_sk => @item_3::@i_item_sk({type = INTEGER})}
    %12 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_7::@d_date({type = DATE}), d_date_sk => @date_dim_7::@d_date_sk({type = INTEGER})}
    %13 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_8::@d_date({type = DATE}), d_week_seq => @date_dim_8::@d_week_seq({type = INTEGER})}
    %14 = dbq.scan  {rows = 1.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_9::@d_date({type = DATE}), d_week_seq => @date_dim_9::@d_week_seq({type = INTEGER})}
    %15 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %16 = dbq.fence %15, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %17 = dbq.fence %3, %4 computes : [@t13::@c0({type = DATE}),@t28::@c0({type = INTEGER}),@t26::@c0({type = INTEGER}),@t26::@c1({type = BIGINT}),@t20::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @date_dim_2::@d_date : DATE
      duck.filter (@date_dim_2::@d_week_seq = SUBQUERY) : BOOLEAN
      duck.projection CASE  WHEN ((#[26.1] > 1)) THEN ('error'('More than one row returned by a subquery used as an expression - scalar subqueries can only return a single row.

Use 'SET scalar_subquery_error_on_multiple_rows=false' to revert to previous behavior of returning a random row.')) ELSE #[26.0] END : INTEGER
      duck.aggregate 'first'(#[20.0]) : INTEGER
      duck.aggregate count_star() : BIGINT
      duck.projection @date_dim_3::@d_week_seq : INTEGER
      duck.filter (@date_dim_3::@d_date = CAST('1998-06-23' AS DATE)) : BOOLEAN
      tuples.return
    }
    %18 = dbq.fence %16, %17 computes : [@t6::@c0({type = VARCHAR}),@t6::@c1({type = DECIMAL(38,2)}),@t7::@c0({type = VARCHAR}),@t8::@c0({type = DECIMAL(38,2)}),@t29::@c0({type = BOOLEAN})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection item_id : VARCHAR
      duck.projection ss_item_rev : DECIMAL(38,2)
      duck.aggregate @item::@i_item_id : VARCHAR
      duck.aggregate sum(@store_sales::@ss_ext_sales_price) : DECIMAL(38,2)
      duck.filter (@store_sales::@ss_item_sk = @item::@i_item_sk) : BOOLEAN
      duck.filter SUBQUERY : BOOLEAN
      duck.filter (@store_sales::@ss_sold_date_sk = @date_dim::@d_date_sk) : BOOLEAN
      duck.comparison_join mark (@date_dim::@d_date = @t13::@c0) : BOOLEAN
      tuples.return
    }
    %19 = dbq.fence %5, %6 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %20 = dbq.fence %19, %7 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %21 = dbq.fence %8, %9 computes : [@t41::@c0({type = DATE}),@t56::@c0({type = INTEGER}),@t54::@c0({type = INTEGER}),@t54::@c1({type = BIGINT}),@t48::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @date_dim_5::@d_date : DATE
      duck.filter (@date_dim_5::@d_week_seq = SUBQUERY) : BOOLEAN
      duck.projection CASE  WHEN ((#[54.1] > 1)) THEN ('error'('More than one row returned by a subquery used as an expression - scalar subqueries can only return a single row.

Use 'SET scalar_subquery_error_on_multiple_rows=false' to revert to previous behavior of returning a random row.')) ELSE #[54.0] END : INTEGER
      duck.aggregate 'first'(#[48.0]) : INTEGER
      duck.aggregate count_star() : BIGINT
      duck.projection @date_dim_6::@d_week_seq : INTEGER
      duck.filter (@date_dim_6::@d_date = CAST('1998-06-23' AS DATE)) : BOOLEAN
      tuples.return
    }
    %22 = dbq.fence %20, %21 computes : [@t34::@c0({type = VARCHAR}),@t34::@c1({type = DECIMAL(38,2)}),@t35::@c0({type = VARCHAR}),@t36::@c0({type = DECIMAL(38,2)}),@t57::@c0({type = BOOLEAN})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection item_id : VARCHAR
      duck.projection cs_item_rev : DECIMAL(38,2)
      duck.aggregate @item_2::@i_item_id : VARCHAR
      duck.aggregate sum(@catalog_sales::@cs_ext_sales_price) : DECIMAL(38,2)
      duck.filter (@catalog_sales::@cs_item_sk = @item_2::@i_item_sk) : BOOLEAN
      duck.filter SUBQUERY : BOOLEAN
      duck.filter (@catalog_sales::@cs_sold_date_sk = @date_dim_4::@d_date_sk) : BOOLEAN
      duck.comparison_join mark (@date_dim_4::@d_date = @t41::@c0) : BOOLEAN
      tuples.return
    }
    %23 = dbq.fence %10, %11 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %24 = dbq.fence %23, %12 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %25 = dbq.fence %13, %14 computes : [@t69::@c0({type = DATE}),@t84::@c0({type = INTEGER}),@t82::@c0({type = INTEGER}),@t82::@c1({type = BIGINT}),@t76::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @date_dim_8::@d_date : DATE
      duck.filter (@date_dim_8::@d_week_seq = SUBQUERY) : BOOLEAN
      duck.projection CASE  WHEN ((#[82.1] > 1)) THEN ('error'('More than one row returned by a subquery used as an expression - scalar subqueries can only return a single row.

Use 'SET scalar_subquery_error_on_multiple_rows=false' to revert to previous behavior of returning a random row.')) ELSE #[82.0] END : INTEGER
      duck.aggregate 'first'(#[76.0]) : INTEGER
      duck.aggregate count_star() : BIGINT
      duck.projection @date_dim_9::@d_week_seq : INTEGER
      duck.filter (@date_dim_9::@d_date = CAST('1998-06-23' AS DATE)) : BOOLEAN
      tuples.return
    }
    %26 = dbq.fence %24, %25 computes : [@t62::@c0({type = VARCHAR}),@t62::@c1({type = DECIMAL(38,2)}),@t63::@c0({type = VARCHAR}),@t64::@c0({type = DECIMAL(38,2)}),@t85::@c0({type = BOOLEAN})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection item_id : VARCHAR
      duck.projection ws_item_rev : DECIMAL(38,2)
      duck.aggregate @item_3::@i_item_id : VARCHAR
      duck.aggregate sum(@web_sales::@ws_ext_sales_price) : DECIMAL(38,2)
      duck.filter (@web_sales::@ws_item_sk = @item_3::@i_item_sk) : BOOLEAN
      duck.filter SUBQUERY : BOOLEAN
      duck.filter (@web_sales::@ws_sold_date_sk = @date_dim_7::@d_date_sk) : BOOLEAN
      duck.comparison_join mark (@date_dim_7::@d_date = @t69::@c0) : BOOLEAN
      tuples.return
    }
    %27 = dbq.fence %26 computes : [@t87::@c0({type = VARCHAR}),@t87::@c1({type = DECIMAL(38,2)}),@t87::@c2({type = DOUBLE}),@t87::@c3({type = DECIMAL(38,2)}),@t87::@c4({type = DOUBLE}),@t87::@c5({type = DECIMAL(38,2)}),@t87::@c6({type = DOUBLE}),@t87::@c7({type = DOUBLE}),@t30::@c0({type = VARCHAR}),@t30::@c1({type = DECIMAL(38,2)}),@t58::@c0({type = VARCHAR}),@t58::@c1({type = DECIMAL(38,2)}),@t86::@c0({type = VARCHAR}),@t86::@c1({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection item_id : VARCHAR
      duck.projection ss_item_rev : DECIMAL(38,2)
      duck.projection ((CAST(ss_item_rev AS DOUBLE) / (CAST(((ss_item_rev + cs_item_rev) + ws_item_rev) AS DOUBLE) / CAST(3 AS DOUBLE))) * CAST(100 AS DOUBLE)) : DOUBLE
      duck.projection cs_item_rev : DECIMAL(38,2)
      duck.projection ((CAST(cs_item_rev AS DOUBLE) / (CAST(((ss_item_rev + cs_item_rev) + ws_item_rev) AS DOUBLE) / CAST(3 AS DOUBLE))) * CAST(100 AS DOUBLE)) : DOUBLE
      duck.projection ws_item_rev : DECIMAL(38,2)
      duck.projection ((CAST(ws_item_rev AS DOUBLE) / (CAST(((ss_item_rev + cs_item_rev) + ws_item_rev) AS DOUBLE) / CAST(3 AS DOUBLE))) * CAST(100 AS DOUBLE)) : DOUBLE
      duck.projection (CAST(((ss_item_rev + cs_item_rev) + ws_item_rev) AS DOUBLE) / CAST(3 AS DOUBLE)) : DOUBLE
      duck.filter (item_id = item_id) : BOOLEAN
      duck.filter (item_id = item_id) : BOOLEAN
      duck.filter (CAST(ss_item_rev AS DECIMAL(38,3)) BETWEEN (CAST(0.9 AS DECIMAL(38,1)) * cs_item_rev) AND (CAST(1.1 AS DECIMAL(38,1)) * cs_item_rev)) : BOOLEAN
      duck.filter (CAST(ss_item_rev AS DECIMAL(38,3)) BETWEEN (CAST(0.9 AS DECIMAL(38,1)) * ws_item_rev) AND (CAST(1.1 AS DECIMAL(38,1)) * ws_item_rev)) : BOOLEAN
      duck.filter (CAST(cs_item_rev AS DECIMAL(38,3)) BETWEEN (CAST(0.9 AS DECIMAL(38,1)) * ss_item_rev) AND (CAST(1.1 AS DECIMAL(38,1)) * ss_item_rev)) : BOOLEAN
      duck.filter (CAST(cs_item_rev AS DECIMAL(38,3)) BETWEEN (CAST(0.9 AS DECIMAL(38,1)) * ws_item_rev) AND (CAST(1.1 AS DECIMAL(38,1)) * ws_item_rev)) : BOOLEAN
      duck.filter (CAST(ws_item_rev AS DECIMAL(38,3)) BETWEEN (CAST(0.9 AS DECIMAL(38,1)) * ss_item_rev) AND (CAST(1.1 AS DECIMAL(38,1)) * ss_item_rev)) : BOOLEAN
      duck.filter (CAST(ws_item_rev AS DECIMAL(38,3)) BETWEEN (CAST(0.9 AS DECIMAL(38,1)) * cs_item_rev) AND (CAST(1.1 AS DECIMAL(38,1)) * cs_item_rev)) : BOOLEAN
      tuples.return
    }
    %28 = dbq.fence %22, %27 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %29 = dbq.fence %18, %28 computes : [@out::@item_id({type = VARCHAR}),@out::@ss_item_rev({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    dbq.result %29 [@out::@item_id,@out::@ss_item_rev] => ["item_id", "ss_item_rev"] {result_id = 0 : i32, workers = 8}
    return
  }
}
