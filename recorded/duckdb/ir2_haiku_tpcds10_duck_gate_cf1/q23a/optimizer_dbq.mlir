module {
  dbq.table @catalog_sales {columns = {cs_bill_customer_sk = INTEGER, cs_item_sk = INTEGER, cs_list_price = DECIMAL(7,2), cs_quantity = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @customer {columns = {c_customer_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_item_desc = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_item_sk = INTEGER, ss_quantity = INTEGER, ss_sales_price = DECIMAL(7,2), ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_bill_customer_sk = INTEGER, ws_item_sk = INTEGER, ws_list_price = DECIMAL(7,2), ws_quantity = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = INTEGER}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_list_price => @catalog_sales::@cs_list_price({type = DECIMAL(7,2)}), cs_quantity => @catalog_sales::@cs_quantity({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %2 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_2::@d_date({type = DATE}), d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %4 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_desc => @item::@i_item_desc({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %5 = dbq.scan  {table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales_2::@ss_customer_sk({type = INTEGER}), ss_quantity => @store_sales_2::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales_2::@ss_sales_price({type = DECIMAL(7,2)})}
    %6 = dbq.scan  {table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_customer_sk => @customer::@c_customer_sk({type = INTEGER})}
    %7 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales_3::@ss_customer_sk({type = INTEGER}), ss_quantity => @store_sales_3::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales_3::@ss_sales_price({type = DECIMAL(7,2)}), ss_sold_date_sk => @store_sales_3::@ss_sold_date_sk({type = INTEGER})}
    %8 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_customer_sk => @customer_2::@c_customer_sk({type = INTEGER})}
    %9 = dbq.scan  {rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER}), d_year => @date_dim_3::@d_year({type = INTEGER})}
    %10 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_bill_customer_sk => @web_sales::@ws_bill_customer_sk({type = INTEGER}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_list_price => @web_sales::@ws_list_price({type = DECIMAL(7,2)}), ws_quantity => @web_sales::@ws_quantity({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %11 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_4::@d_date_sk({type = INTEGER}), d_moy => @date_dim_4::@d_moy({type = INTEGER}), d_year => @date_dim_4::@d_year({type = INTEGER})}
    %12 = dbq.fence %2, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %13 = dbq.fence %12, %4 computes : [@t15::@c0({type = VARCHAR}),@t15::@c1({type = INTEGER}),@t15::@c2({type = DATE}),@t15::@c3({type = BIGINT}),@t16::@c0({type = VARCHAR}),@t16::@c1({type = INTEGER}),@t16::@c2({type = DATE}),@t17::@c0({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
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
    %14 = dbq.fence %7, %8 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %15 = dbq.fence %14, %9 computes : [@t45::@c0({type = DECIMAL(38,2)}),@t47::@c0({type = DECIMAL(38,2)}),@t39::@c0({type = INTEGER}),@t39::@c1({type = DECIMAL(38,2)}),@t40::@c0({type = INTEGER}),@t41::@c0({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection tpcds_cmax : DECIMAL(38,2)
      duck.aggregate max(csales) : DECIMAL(38,2)
      duck.projection c_customer_sk : INTEGER
      duck.projection csales : DECIMAL(38,2)
      duck.aggregate @customer_2::@c_customer_sk : INTEGER
      duck.aggregate sum((CAST(@store_sales_3::@ss_quantity AS DECIMAL(17,0)) * CAST(@store_sales_3::@ss_sales_price AS DECIMAL(17,2)))) : DECIMAL(38,2)
      duck.filter (@store_sales_3::@ss_customer_sk = @customer_2::@c_customer_sk) : BOOLEAN
      duck.filter (@store_sales_3::@ss_sold_date_sk = @date_dim_3::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_3::@d_year IN (CAST(1999 AS INTEGER), (1999 + 1), (1999 + 2), (1999 + 3))) : BOOLEAN
      tuples.return
    }
    %16 = dbq.fence %5, %6 computes : [@t30::@c0({type = INTEGER}),@t30::@c1({type = DECIMAL(38,2)}),@t31::@c0({type = INTEGER}),@t32::@c0({type = DECIMAL(38,2)}),@t60::@c0({type = DECIMAL(38,2)}),@t58::@c0({type = DECIMAL(38,2)}),@t58::@c1({type = BIGINT}),@t52::@c0({type = DECIMAL(38,2)}),@t51::@c0({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection c_customer_sk : INTEGER
      duck.projection ssales : DECIMAL(38,2)
      duck.filter (CAST(sum((CAST(ss_quantity AS DECIMAL(17,0)) * CAST(ss_sales_price AS DECIMAL(17,2)))) AS DOUBLE) > (0.95 * CAST(SUBQUERY AS DOUBLE))) : BOOLEAN
      duck.aggregate @customer::@c_customer_sk : INTEGER
      duck.aggregate sum((CAST(@store_sales_2::@ss_quantity AS DECIMAL(17,0)) * CAST(@store_sales_2::@ss_sales_price AS DECIMAL(17,2)))) : DECIMAL(38,2)
      duck.filter (@store_sales_2::@ss_customer_sk = @customer::@c_customer_sk) : BOOLEAN
      duck.projection CASE  WHEN ((#[58.1] > 1)) THEN ('error'('More than one row returned by a subquery used as an expression - scalar subqueries can only return a single row.

Use 'SET scalar_subquery_error_on_multiple_rows=false' to revert to previous behavior of returning a random row.')) ELSE #[58.0] END : DECIMAL(38,2)
      duck.aggregate 'first'(#[52.0]) : DECIMAL(38,2)
      duck.aggregate count_star() : BIGINT
      duck.projection tpcds_cmax : DECIMAL(38,2)
      tuples.return
    }
    %17 = dbq.fence %0, %1 computes : [@t6::@c0({type = DECIMAL(17,2)}),@t69::@c0({type = BOOLEAN}),@t68::@c0({type = BOOLEAN}),@t22::@c0({type = INTEGER}),@t21::@c0({type = VARCHAR}),@t21::@c1({type = INTEGER}),@t21::@c2({type = DATE}),@t21::@c3({type = BIGINT}),@t62::@c0({type = INTEGER}),@t61::@c0({type = INTEGER}),@t61::@c1({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection (CAST(@catalog_sales::@cs_quantity AS DECIMAL(17,0)) * CAST(@catalog_sales::@cs_list_price AS DECIMAL(17,2))) : DECIMAL(17,2)
      duck.filter (@date_dim::@d_year = CAST(1999 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim::@d_moy = CAST(7 AS INTEGER)) : BOOLEAN
      duck.filter (@catalog_sales::@cs_sold_date_sk = @date_dim::@d_date_sk) : BOOLEAN
      duck.filter SUBQUERY : BOOLEAN
      duck.filter SUBQUERY : BOOLEAN
      duck.comparison_join mark (@catalog_sales::@cs_bill_customer_sk = #[62.0]) : BOOLEAN
      duck.comparison_join mark (@catalog_sales::@cs_item_sk = #[22.0]) : BOOLEAN
      duck.projection item_sk : INTEGER
      duck.projection c_customer_sk : INTEGER
      tuples.return
    }
    %18 = dbq.fence %10, %11 computes : [@t72::@c0({type = DECIMAL(17,2)}),@t93::@c0({type = BOOLEAN}),@t92::@c0({type = BOOLEAN}),@t79::@c0({type = INTEGER}),@t78::@c0({type = VARCHAR}),@t78::@c1({type = INTEGER}),@t78::@c2({type = DATE}),@t78::@c3({type = BIGINT}),@t86::@c0({type = INTEGER}),@t85::@c0({type = INTEGER}),@t85::@c1({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection (CAST(@web_sales::@ws_quantity AS DECIMAL(17,0)) * CAST(@web_sales::@ws_list_price AS DECIMAL(17,2))) : DECIMAL(17,2)
      duck.filter (@date_dim_4::@d_year = CAST(1999 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_4::@d_moy = CAST(7 AS INTEGER)) : BOOLEAN
      duck.filter (@web_sales::@ws_sold_date_sk = @date_dim_4::@d_date_sk) : BOOLEAN
      duck.filter SUBQUERY : BOOLEAN
      duck.filter SUBQUERY : BOOLEAN
      duck.comparison_join mark (@web_sales::@ws_bill_customer_sk = #[86.0]) : BOOLEAN
      duck.comparison_join mark (@web_sales::@ws_item_sk = #[79.0]) : BOOLEAN
      duck.projection item_sk : INTEGER
      duck.projection c_customer_sk : INTEGER
      tuples.return
    }
    %19 = dbq.fence %17, %18 computes : [@t94::@c0({type = DECIMAL(38,2)}),@t96::@c0({type = DECIMAL(38,2)}),@t3::@c0({type = DECIMAL(17,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection sum(sales) : DECIMAL(38,2)
      duck.aggregate sum(sales) : DECIMAL(38,2)
      tuples.return
    }
    %20 = dbq.fence %16, %19 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %21 = dbq.fence %15, %20 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %22 = dbq.fence %13, %21 computes : [@out::@itemdesc({type = VARCHAR}),@out::@item_sk({type = INTEGER}),@out::@solddate({type = DATE}),@out::@cnt({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    dbq.result %22 [@out::@itemdesc,@out::@item_sk,@out::@solddate,@out::@cnt] => ["itemdesc", "item_sk", "solddate", "cnt"] {result_id = 0 : i32, workers = 8}
    return
  }
}
