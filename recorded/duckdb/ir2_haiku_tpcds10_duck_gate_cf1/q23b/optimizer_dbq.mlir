module {
  dbq.table @catalog_sales {columns = {cs_bill_customer_sk = INTEGER, cs_item_sk = INTEGER, cs_list_price = DECIMAL(7,2), cs_quantity = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @customer {columns = {c_customer_sk = INTEGER, c_first_name = VARCHAR, c_last_name = VARCHAR}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_item_desc = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_item_sk = INTEGER, ss_quantity = INTEGER, ss_sales_price = DECIMAL(7,2), ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_bill_customer_sk = INTEGER, ws_item_sk = INTEGER, ws_list_price = DECIMAL(7,2), ws_quantity = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = INTEGER}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_list_price => @catalog_sales::@cs_list_price({type = DECIMAL(7,2)}), cs_quantity => @catalog_sales::@cs_quantity({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_customer_sk => @customer::@c_customer_sk({type = INTEGER}), c_first_name => @customer::@c_first_name({type = VARCHAR}), c_last_name => @customer::@c_last_name({type = VARCHAR})}
    %2 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %3 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_2::@d_date({type = DATE}), d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %5 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_desc => @item::@i_item_desc({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %6 = dbq.scan  {table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales_2::@ss_customer_sk({type = INTEGER}), ss_quantity => @store_sales_2::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales_2::@ss_sales_price({type = DECIMAL(7,2)})}
    %7 = dbq.scan  {table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_customer_sk => @customer_2::@c_customer_sk({type = INTEGER})}
    %8 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales_3::@ss_customer_sk({type = INTEGER}), ss_quantity => @store_sales_3::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales_3::@ss_sales_price({type = DECIMAL(7,2)}), ss_sold_date_sk => @store_sales_3::@ss_sold_date_sk({type = INTEGER})}
    %9 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_customer_sk => @customer_3::@c_customer_sk({type = INTEGER})}
    %10 = dbq.scan  {rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER}), d_year => @date_dim_3::@d_year({type = INTEGER})}
    %11 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_bill_customer_sk => @web_sales::@ws_bill_customer_sk({type = INTEGER}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_list_price => @web_sales::@ws_list_price({type = DECIMAL(7,2)}), ws_quantity => @web_sales::@ws_quantity({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %12 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_customer_sk => @customer_4::@c_customer_sk({type = INTEGER}), c_first_name => @customer_4::@c_first_name({type = VARCHAR}), c_last_name => @customer_4::@c_last_name({type = VARCHAR})}
    %13 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_4::@d_date_sk({type = INTEGER}), d_moy => @date_dim_4::@d_moy({type = INTEGER}), d_year => @date_dim_4::@d_year({type = INTEGER})}
    %14 = dbq.fence %3, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %15 = dbq.fence %14, %5 computes : [@t16::@c0({type = VARCHAR}),@t16::@c1({type = INTEGER}),@t16::@c2({type = DATE}),@t16::@c3({type = BIGINT}),@t17::@c0({type = VARCHAR}),@t17::@c1({type = INTEGER}),@t17::@c2({type = DATE}),@t18::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection itemdesc : VARCHAR
      duck.projection item_sk : INTEGER
      duck.projection solddate : DATE
      duck.projection cnt : BIGINT
      duck.filter (count_star() > CAST(4 AS BIGINT)) : BOOLEAN
      duck.aggregate substr(@item::@i_item_desc, CAST(1 AS BIGINT), CAST(30 AS BIGINT)) : VARCHAR
      duck.aggregate @item::@i_item_sk : INTEGER
      duck.aggregate @date_dim_2::@d_date : DATE
      duck.aggregate count_star() : BIGINT
      duck.filter (@store_sales::@ss_sold_date_sk = @date_dim_2::@d_date_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_item_sk = @item::@i_item_sk) : BOOLEAN
      duck.filter (@date_dim_2::@d_year IN (CAST(1999 AS INTEGER), (1999 + 1), (1999 + 2), (1999 + 3))) : BOOLEAN
      tuples.return
    }
    %16 = dbq.fence %8, %9 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %17 = dbq.fence %16, %10 computes : [@t46::@c0({type = DECIMAL(38,2)}),@t48::@c0({type = DECIMAL(38,2)}),@t40::@c0({type = INTEGER}),@t40::@c1({type = DECIMAL(38,2)}),@t41::@c0({type = INTEGER}),@t42::@c0({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection tpcds_cmax : DECIMAL(38,2)
      duck.aggregate max(csales) : DECIMAL(38,2)
      duck.projection c_customer_sk : INTEGER
      duck.projection csales : DECIMAL(38,2)
      duck.aggregate @customer_3::@c_customer_sk : INTEGER
      duck.aggregate sum((CAST(@store_sales_3::@ss_quantity AS DECIMAL(17,0)) * CAST(@store_sales_3::@ss_sales_price AS DECIMAL(17,2)))) : DECIMAL(38,2)
      duck.filter (@store_sales_3::@ss_customer_sk = @customer_3::@c_customer_sk) : BOOLEAN
      duck.filter (@store_sales_3::@ss_sold_date_sk = @date_dim_3::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_3::@d_year IN (CAST(1999 AS INTEGER), (1999 + 1), (1999 + 2), (1999 + 3))) : BOOLEAN
      tuples.return
    }
    %18 = dbq.fence %6, %7 computes : [@t31::@c0({type = INTEGER}),@t31::@c1({type = DECIMAL(38,2)}),@t32::@c0({type = INTEGER}),@t33::@c0({type = DECIMAL(38,2)}),@t61::@c0({type = DECIMAL(38,2)}),@t59::@c0({type = DECIMAL(38,2)}),@t59::@c1({type = BIGINT}),@t53::@c0({type = DECIMAL(38,2)}),@t52::@c0({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection c_customer_sk : INTEGER
      duck.projection ssales : DECIMAL(38,2)
      duck.filter (CAST(sum((CAST(ss_quantity AS DECIMAL(17,0)) * CAST(ss_sales_price AS DECIMAL(17,2)))) AS DOUBLE) > (0.95 * CAST(SUBQUERY AS DOUBLE))) : BOOLEAN
      duck.aggregate @customer_2::@c_customer_sk : INTEGER
      duck.aggregate sum((CAST(@store_sales_2::@ss_quantity AS DECIMAL(17,0)) * CAST(@store_sales_2::@ss_sales_price AS DECIMAL(17,2)))) : DECIMAL(38,2)
      duck.filter (@store_sales_2::@ss_customer_sk = @customer_2::@c_customer_sk) : BOOLEAN
      duck.projection CASE  WHEN ((#[59.1] > 1)) THEN ('error'('More than one row returned by a subquery used as an expression - scalar subqueries can only return a single row.

Use 'SET scalar_subquery_error_on_multiple_rows=false' to revert to previous behavior of returning a random row.')) ELSE #[59.0] END : DECIMAL(38,2)
      duck.aggregate 'first'(#[53.0]) : DECIMAL(38,2)
      duck.aggregate count_star() : BIGINT
      duck.projection tpcds_cmax : DECIMAL(38,2)
      tuples.return
    }
    %19 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %20 = dbq.fence %19, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %21 = dbq.fence %20 computes : [@t69::@c0({type = BOOLEAN}),@t23::@c0({type = INTEGER}),@t22::@c0({type = VARCHAR}),@t22::@c1({type = INTEGER}),@t22::@c2({type = DATE}),@t22::@c3({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join mark (@catalog_sales::@cs_item_sk = #[23.0]) : BOOLEAN
      duck.projection item_sk : INTEGER
      tuples.return
    }
    %22 = dbq.fence %21 computes : [@t7::@c0({type = VARCHAR}),@t7::@c1({type = VARCHAR}),@t7::@c2({type = DECIMAL(38,2)}),@t8::@c0({type = VARCHAR}),@t8::@c1({type = VARCHAR}),@t9::@c0({type = DECIMAL(38,2)}),@t70::@c0({type = BOOLEAN}),@t63::@c0({type = INTEGER}),@t62::@c0({type = INTEGER}),@t62::@c1({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection c_last_name : VARCHAR
      duck.projection c_first_name : VARCHAR
      duck.projection sales : DECIMAL(38,2)
      duck.aggregate @customer::@c_last_name : VARCHAR
      duck.aggregate @customer::@c_first_name : VARCHAR
      duck.aggregate sum((CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)) * CAST(@catalog_sales::@cs_list_price AS DECIMAL(17,2)))) : DECIMAL(38,2)
      duck.filter (@date_dim::@d_year = CAST(1999 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim::@d_moy = CAST(7 AS INTEGER)) : BOOLEAN
      duck.filter (@catalog_sales::@cs_sold_date_sk = @date_dim::@d_date_sk) : BOOLEAN
      duck.filter @t69::@c0 : BOOLEAN
      duck.filter SUBQUERY : BOOLEAN
      duck.filter (@catalog_sales::@cs_bill_customer_sk = @customer::@c_customer_sk) : BOOLEAN
      duck.comparison_join mark (@catalog_sales::@cs_bill_customer_sk = #[63.0]) : BOOLEAN
      duck.projection c_customer_sk : INTEGER
      tuples.return
    }
    %23 = dbq.fence %11, %12 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %24 = dbq.fence %23, %13 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %25 = dbq.fence %24 computes : [@t94::@c0({type = BOOLEAN}),@t81::@c0({type = INTEGER}),@t80::@c0({type = VARCHAR}),@t80::@c1({type = INTEGER}),@t80::@c2({type = DATE}),@t80::@c3({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join mark (@web_sales::@ws_item_sk = #[81.0]) : BOOLEAN
      duck.projection item_sk : INTEGER
      tuples.return
    }
    %26 = dbq.fence %25 computes : [@t74::@c0({type = VARCHAR}),@t74::@c1({type = VARCHAR}),@t74::@c2({type = DECIMAL(38,2)}),@t75::@c0({type = VARCHAR}),@t75::@c1({type = VARCHAR}),@t76::@c0({type = DECIMAL(38,2)}),@t95::@c0({type = BOOLEAN}),@t88::@c0({type = INTEGER}),@t87::@c0({type = INTEGER}),@t87::@c1({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection c_last_name : VARCHAR
      duck.projection c_first_name : VARCHAR
      duck.projection sales : DECIMAL(38,2)
      duck.aggregate @customer_4::@c_last_name : VARCHAR
      duck.aggregate @customer_4::@c_first_name : VARCHAR
      duck.aggregate sum((CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)) * CAST(@web_sales::@ws_list_price AS DECIMAL(17,2)))) : DECIMAL(38,2)
      duck.filter (@date_dim_4::@d_year = CAST(1999 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_4::@d_moy = CAST(7 AS INTEGER)) : BOOLEAN
      duck.filter (@web_sales::@ws_sold_date_sk = @date_dim_4::@d_date_sk) : BOOLEAN
      duck.filter @t94::@c0 : BOOLEAN
      duck.filter SUBQUERY : BOOLEAN
      duck.filter (@web_sales::@ws_bill_customer_sk = @customer_4::@c_customer_sk) : BOOLEAN
      duck.comparison_join mark (@web_sales::@ws_bill_customer_sk = #[88.0]) : BOOLEAN
      duck.projection c_customer_sk : INTEGER
      tuples.return
    }
    %27 = dbq.fence %22, %26 computes : [@t96::@c0({type = VARCHAR}),@t96::@c1({type = VARCHAR}),@t96::@c2({type = DECIMAL(38,2)}),@t3::@c0({type = VARCHAR}),@t3::@c1({type = VARCHAR}),@t3::@c2({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection c_last_name : VARCHAR
      duck.projection c_first_name : VARCHAR
      duck.projection sales : DECIMAL(38,2)
      tuples.return
    }
    %28 = dbq.fence %18, %27 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %29 = dbq.fence %17, %28 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %30 = dbq.fence %15, %29 computes : [@out::@itemdesc({type = VARCHAR}),@out::@item_sk({type = INTEGER}),@out::@solddate({type = DATE}),@out::@cnt({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    dbq.result %30 [@out::@itemdesc,@out::@item_sk,@out::@solddate,@out::@cnt] => ["itemdesc", "item_sk", "solddate", "cnt"] {result_id = 0 : i32, workers = 8}
    return
  }
}
