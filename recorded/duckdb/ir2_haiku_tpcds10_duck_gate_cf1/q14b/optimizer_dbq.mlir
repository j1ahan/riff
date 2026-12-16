module {
  dbq.table @catalog_sales {columns = {cs_item_sk = INTEGER, cs_list_price = DECIMAL(7,2), cs_quantity = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_dom = INTEGER, d_moy = INTEGER, d_week_seq = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_brand_id = INTEGER, i_category_id = INTEGER, i_class_id = INTEGER, i_item_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_item_sk = INTEGER, ss_list_price = DECIMAL(7,2), ss_quantity = INTEGER, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_item_sk = INTEGER, ws_list_price = DECIMAL(7,2), ws_quantity = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_list_price => @store_sales::@ss_list_price({type = DECIMAL(7,2)}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item::@i_brand_id({type = INTEGER}), i_category_id => @item::@i_category_id({type = INTEGER}), i_class_id => @item::@i_class_id({type = INTEGER}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_week_seq => @date_dim::@d_week_seq({type = INTEGER})}
    %3 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_2::@i_brand_id({type = INTEGER}), i_category_id => @item_2::@i_category_id({type = INTEGER}), i_class_id => @item_2::@i_class_id({type = INTEGER}), i_item_sk => @item_2::@i_item_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales_2::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales_2::@ss_sold_date_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_3::@i_brand_id({type = INTEGER}), i_category_id => @item_3::@i_category_id({type = INTEGER}), i_class_id => @item_3::@i_class_id({type = INTEGER}), i_item_sk => @item_3::@i_item_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %7 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %8 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_4::@i_brand_id({type = INTEGER}), i_category_id => @item_4::@i_category_id({type = INTEGER}), i_class_id => @item_4::@i_class_id({type = INTEGER}), i_item_sk => @item_4::@i_item_sk({type = INTEGER})}
    %9 = dbq.scan  {rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER}), d_year => @date_dim_3::@d_year({type = INTEGER})}
    %10 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %11 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_5::@i_brand_id({type = INTEGER}), i_category_id => @item_5::@i_category_id({type = INTEGER}), i_class_id => @item_5::@i_class_id({type = INTEGER}), i_item_sk => @item_5::@i_item_sk({type = INTEGER})}
    %12 = dbq.scan  {rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_4::@d_date_sk({type = INTEGER}), d_year => @date_dim_4::@d_year({type = INTEGER})}
    %13 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_dom => @date_dim_5::@d_dom({type = INTEGER}), d_moy => @date_dim_5::@d_moy({type = INTEGER}), d_week_seq => @date_dim_5::@d_week_seq({type = INTEGER}), d_year => @date_dim_5::@d_year({type = INTEGER})}
    %14 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_list_price => @store_sales_3::@ss_list_price({type = DECIMAL(7,2)}), ss_quantity => @store_sales_3::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales_3::@ss_sold_date_sk({type = INTEGER})}
    %15 = dbq.scan  {rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_6::@d_date_sk({type = INTEGER}), d_year => @date_dim_6::@d_year({type = INTEGER})}
    %16 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_list_price => @catalog_sales_2::@cs_list_price({type = DECIMAL(7,2)}), cs_quantity => @catalog_sales_2::@cs_quantity({type = INTEGER}), cs_sold_date_sk => @catalog_sales_2::@cs_sold_date_sk({type = INTEGER})}
    %17 = dbq.scan  {rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_7::@d_date_sk({type = INTEGER}), d_year => @date_dim_7::@d_year({type = INTEGER})}
    %18 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_list_price => @web_sales_2::@ws_list_price({type = DECIMAL(7,2)}), ws_quantity => @web_sales_2::@ws_quantity({type = INTEGER}), ws_sold_date_sk => @web_sales_2::@ws_sold_date_sk({type = INTEGER})}
    %19 = dbq.scan  {rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_8::@d_date_sk({type = INTEGER}), d_year => @date_dim_8::@d_year({type = INTEGER})}
    %20 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales_4::@ss_item_sk({type = INTEGER}), ss_list_price => @store_sales_4::@ss_list_price({type = DECIMAL(7,2)}), ss_quantity => @store_sales_4::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales_4::@ss_sold_date_sk({type = INTEGER})}
    %21 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_6::@i_brand_id({type = INTEGER}), i_category_id => @item_6::@i_category_id({type = INTEGER}), i_class_id => @item_6::@i_class_id({type = INTEGER}), i_item_sk => @item_6::@i_item_sk({type = INTEGER})}
    %22 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_9::@d_date_sk({type = INTEGER}), d_week_seq => @date_dim_9::@d_week_seq({type = INTEGER})}
    %23 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_dom => @date_dim_10::@d_dom({type = INTEGER}), d_moy => @date_dim_10::@d_moy({type = INTEGER}), d_week_seq => @date_dim_10::@d_week_seq({type = INTEGER}), d_year => @date_dim_10::@d_year({type = INTEGER})}
    %24 = dbq.fence %4, %5 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %25 = dbq.fence %24, %6 computes : [@t17::@c0({type = INTEGER}),@t17::@c1({type = INTEGER}),@t17::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @item_3::@i_brand_id : INTEGER
      duck.projection @item_3::@i_class_id : INTEGER
      duck.projection @item_3::@i_category_id : INTEGER
      duck.filter (@store_sales_2::@ss_item_sk = @item_3::@i_item_sk) : BOOLEAN
      duck.filter (@store_sales_2::@ss_sold_date_sk = @date_dim_2::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_2::@d_year >= CAST(1998 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_2::@d_year <= (1998 + 2)) : BOOLEAN
      tuples.return
    }
    %26 = dbq.fence %7, %8 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %27 = dbq.fence %26, %9 computes : [@t26::@c0({type = INTEGER}),@t26::@c1({type = INTEGER}),@t26::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @item_4::@i_brand_id : INTEGER
      duck.projection @item_4::@i_class_id : INTEGER
      duck.projection @item_4::@i_category_id : INTEGER
      duck.filter (@catalog_sales::@cs_item_sk = @item_4::@i_item_sk) : BOOLEAN
      duck.filter (@catalog_sales::@cs_sold_date_sk = @date_dim_3::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_3::@d_year >= CAST(1998 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_3::@d_year <= (1998 + 2)) : BOOLEAN
      tuples.return
    }
    %28 = dbq.fence %25, %27 computes : [@t13::@c0({type = INTEGER}),@t13::@c1({type = INTEGER}),@t13::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %29 = dbq.fence %10, %11 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %30 = dbq.fence %29, %12 computes : [@t35::@c0({type = INTEGER}),@t35::@c1({type = INTEGER}),@t35::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @item_5::@i_brand_id : INTEGER
      duck.projection @item_5::@i_class_id : INTEGER
      duck.projection @item_5::@i_category_id : INTEGER
      duck.filter (@web_sales::@ws_item_sk = @item_5::@i_item_sk) : BOOLEAN
      duck.filter (@web_sales::@ws_sold_date_sk = @date_dim_4::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_4::@d_year >= CAST(1998 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_4::@d_year <= (1998 + 2)) : BOOLEAN
      tuples.return
    }
    %31 = dbq.fence %28, %30 computes : [@t12::@c0({type = INTEGER}),@t12::@c1({type = INTEGER}),@t12::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %32 = dbq.fence %3, %31 computes : [@t41::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @item_2::@i_item_sk : INTEGER
      duck.filter (@item_2::@i_brand_id = @t12::@c0) : BOOLEAN
      duck.filter (@item_2::@i_class_id = @t12::@c1) : BOOLEAN
      duck.filter (@item_2::@i_category_id = @t12::@c2) : BOOLEAN
      tuples.return
    }
    %33 = dbq.fence %14, %15 computes : [@t68::@c0({type = INTEGER}),@t68::@c1({type = DECIMAL(7,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales_3::@ss_quantity : INTEGER
      duck.projection @store_sales_3::@ss_list_price : DECIMAL(7,2)
      duck.filter (@store_sales_3::@ss_sold_date_sk = @date_dim_6::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_6::@d_year >= CAST(1998 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_6::@d_year <= (1998 + 2)) : BOOLEAN
      tuples.return
    }
    %34 = dbq.fence %16, %17 computes : [@t76::@c0({type = INTEGER}),@t76::@c1({type = DECIMAL(7,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_sales_2::@cs_quantity : INTEGER
      duck.projection @catalog_sales_2::@cs_list_price : DECIMAL(7,2)
      duck.filter (@catalog_sales_2::@cs_sold_date_sk = @date_dim_7::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_7::@d_year >= CAST(1998 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_7::@d_year <= (1998 + 2)) : BOOLEAN
      tuples.return
    }
    %35 = dbq.fence %33, %34 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %36 = dbq.fence %18, %19 computes : [@t84::@c0({type = INTEGER}),@t84::@c1({type = DECIMAL(7,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_sales_2::@ws_quantity : INTEGER
      duck.projection @web_sales_2::@ws_list_price : DECIMAL(7,2)
      duck.filter (@web_sales_2::@ws_sold_date_sk = @date_dim_8::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_8::@d_year >= CAST(1998 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_8::@d_year <= (1998 + 2)) : BOOLEAN
      tuples.return
    }
    %37 = dbq.fence %35, %36 computes : [@t90::@c0({type = DOUBLE}),@t92::@c0({type = DOUBLE}),@t65::@c0({type = INTEGER}),@t65::@c1({type = DECIMAL(7,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection average_sales : DOUBLE
      duck.aggregate avg((CAST(quantity AS DECIMAL(17,0)) * CAST(list_price AS DECIMAL(17,2)))) : DOUBLE
      tuples.return
    }
    %38 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %39 = dbq.fence %38, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %40 = dbq.fence %39 computes : [@t61::@c0({type = BOOLEAN}),@t48::@c0({type = INTEGER}),@t47::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join mark (@store_sales::@ss_item_sk = #[48.0]) : BOOLEAN
      duck.projection ss_item_sk : INTEGER
      tuples.return
    }
    %41 = dbq.fence %13 computes : [@t64::@c0({type = INTEGER}),@t62::@c0({type = INTEGER}),@t62::@c1({type = BIGINT}),@t55::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection CASE  WHEN ((#[62.1] > 1)) THEN ('error'('More than one row returned by a subquery used as an expression - scalar subqueries can only return a single row.

Use 'SET scalar_subquery_error_on_multiple_rows=false' to revert to previous behavior of returning a random row.')) ELSE #[62.0] END : INTEGER
      duck.aggregate 'first'(#[55.0]) : INTEGER
      duck.aggregate count_star() : BIGINT
      duck.projection @date_dim_5::@d_week_seq : INTEGER
      duck.filter (@date_dim_5::@d_year = (1998 + 1)) : BOOLEAN
      duck.filter (@date_dim_5::@d_moy = CAST(12 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_5::@d_dom = CAST(20 AS INTEGER)) : BOOLEAN
      tuples.return
    }
    %42 = dbq.fence %40, %41 computes : [@t6::@c0({type = INTEGER}),@t6::@c1({type = INTEGER}),@t6::@c2({type = INTEGER}),@t7::@c0({type = DECIMAL(38,2)}),@t7::@c1({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @item::@i_brand_id : INTEGER
      duck.aggregate @item::@i_class_id : INTEGER
      duck.aggregate @item::@i_category_id : INTEGER
      duck.aggregate sum((CAST(@store_sales::@ss_quantity AS DECIMAL(17,0)) * CAST(@store_sales::@ss_list_price AS DECIMAL(17,2)))) : DECIMAL(38,2)
      duck.aggregate count_star() : BIGINT
      duck.filter @t61::@c0 : BOOLEAN
      duck.filter (@store_sales::@ss_item_sk = @item::@i_item_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_sold_date_sk = @date_dim::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim::@d_week_seq = @t64::@c0) : BOOLEAN
      tuples.return
    }
    %43 = dbq.fence %42 computes : [@t5::@c0({type = VARCHAR}),@t5::@c1({type = INTEGER}),@t5::@c2({type = INTEGER}),@t5::@c3({type = INTEGER}),@t5::@c4({type = DECIMAL(38,2)}),@t5::@c5({type = BIGINT}),@t105::@c0({type = DOUBLE}),@t103::@c0({type = DOUBLE}),@t103::@c1({type = BIGINT}),@t97::@c0({type = DOUBLE}),@t96::@c0({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection 'store' : VARCHAR
      duck.projection @t6::@c0 : INTEGER
      duck.projection @t6::@c1 : INTEGER
      duck.projection @t6::@c2 : INTEGER
      duck.projection @t7::@c0 : DECIMAL(38,2)
      duck.projection @t7::@c1 : BIGINT
      duck.filter (CAST(@t7::@c0 AS DOUBLE) > SUBQUERY) : BOOLEAN
      duck.projection CASE  WHEN ((#[103.1] > 1)) THEN ('error'('More than one row returned by a subquery used as an expression - scalar subqueries can only return a single row.

Use 'SET scalar_subquery_error_on_multiple_rows=false' to revert to previous behavior of returning a random row.')) ELSE #[103.0] END : DOUBLE
      duck.aggregate 'first'(#[97.0]) : DOUBLE
      duck.aggregate count_star() : BIGINT
      duck.projection average_sales : DOUBLE
      tuples.return
    }
    %44 = dbq.fence %20, %21 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %45 = dbq.fence %44, %22 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %46 = dbq.fence %45 computes : [@t129::@c0({type = BOOLEAN}),@t116::@c0({type = INTEGER}),@t115::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join mark (@store_sales_4::@ss_item_sk = #[116.0]) : BOOLEAN
      duck.projection ss_item_sk : INTEGER
      tuples.return
    }
    %47 = dbq.fence %23 computes : [@t132::@c0({type = INTEGER}),@t130::@c0({type = INTEGER}),@t130::@c1({type = BIGINT}),@t123::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection CASE  WHEN ((#[130.1] > 1)) THEN ('error'('More than one row returned by a subquery used as an expression - scalar subqueries can only return a single row.

Use 'SET scalar_subquery_error_on_multiple_rows=false' to revert to previous behavior of returning a random row.')) ELSE #[130.0] END : INTEGER
      duck.aggregate 'first'(#[123.0]) : INTEGER
      duck.aggregate count_star() : BIGINT
      duck.projection @date_dim_10::@d_week_seq : INTEGER
      duck.filter (@date_dim_10::@d_year = CAST(1998 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_10::@d_moy = CAST(12 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_10::@d_dom = CAST(20 AS INTEGER)) : BOOLEAN
      tuples.return
    }
    %48 = dbq.fence %46, %47 computes : [@t110::@c0({type = INTEGER}),@t110::@c1({type = INTEGER}),@t110::@c2({type = INTEGER}),@t111::@c0({type = DECIMAL(38,2)}),@t111::@c1({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @item_6::@i_brand_id : INTEGER
      duck.aggregate @item_6::@i_class_id : INTEGER
      duck.aggregate @item_6::@i_category_id : INTEGER
      duck.aggregate sum((CAST(@store_sales_4::@ss_quantity AS DECIMAL(17,0)) * CAST(@store_sales_4::@ss_list_price AS DECIMAL(17,2)))) : DECIMAL(38,2)
      duck.aggregate count_star() : BIGINT
      duck.filter @t129::@c0 : BOOLEAN
      duck.filter (@store_sales_4::@ss_item_sk = @item_6::@i_item_sk) : BOOLEAN
      duck.filter (@store_sales_4::@ss_sold_date_sk = @date_dim_9::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_9::@d_week_seq = @t132::@c0) : BOOLEAN
      tuples.return
    }
    %49 = dbq.fence %48 computes : [@t109::@c0({type = VARCHAR}),@t109::@c1({type = INTEGER}),@t109::@c2({type = INTEGER}),@t109::@c3({type = INTEGER}),@t109::@c4({type = DECIMAL(38,2)}),@t109::@c5({type = BIGINT}),@t142::@c0({type = DOUBLE}),@t140::@c0({type = DOUBLE}),@t140::@c1({type = BIGINT}),@t134::@c0({type = DOUBLE}),@t133::@c0({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection 'store' : VARCHAR
      duck.projection @t110::@c0 : INTEGER
      duck.projection @t110::@c1 : INTEGER
      duck.projection @t110::@c2 : INTEGER
      duck.projection @t111::@c0 : DECIMAL(38,2)
      duck.projection @t111::@c1 : BIGINT
      duck.filter (CAST(@t111::@c0 AS DOUBLE) > SUBQUERY) : BOOLEAN
      duck.projection CASE  WHEN ((#[140.1] > 1)) THEN ('error'('More than one row returned by a subquery used as an expression - scalar subqueries can only return a single row.

Use 'SET scalar_subquery_error_on_multiple_rows=false' to revert to previous behavior of returning a random row.')) ELSE #[140.0] END : DOUBLE
      duck.aggregate 'first'(#[134.0]) : DOUBLE
      duck.aggregate count_star() : BIGINT
      duck.projection average_sales : DOUBLE
      tuples.return
    }
    %50 = dbq.fence %43, %49 computes : [@t143::@c0({type = VARCHAR}),@t143::@c1({type = INTEGER}),@t143::@c2({type = INTEGER}),@t143::@c3({type = INTEGER}),@t143::@c4({type = DECIMAL(38,2)}),@t143::@c5({type = BIGINT}),@t143::@c6({type = VARCHAR}),@t143::@c7({type = INTEGER}),@t143::@c8({type = INTEGER}),@t143::@c9({type = INTEGER}),@t143::@c10({type = DECIMAL(38,2)}),@t143::@c11({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t5::@c0 : VARCHAR
      duck.projection @t5::@c1 : INTEGER
      duck.projection @t5::@c2 : INTEGER
      duck.projection @t5::@c3 : INTEGER
      duck.projection @t5::@c4 : DECIMAL(38,2)
      duck.projection @t5::@c5 : BIGINT
      duck.projection @t109::@c0 : VARCHAR
      duck.projection @t109::@c1 : INTEGER
      duck.projection @t109::@c2 : INTEGER
      duck.projection @t109::@c3 : INTEGER
      duck.projection @t109::@c4 : DECIMAL(38,2)
      duck.projection @t109::@c5 : BIGINT
      duck.filter (@t5::@c1 = @t109::@c1) : BOOLEAN
      duck.filter (@t5::@c2 = @t109::@c2) : BOOLEAN
      duck.filter (@t5::@c3 = @t109::@c3) : BOOLEAN
      tuples.return
    }
    %51 = dbq.fence %37, %50 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %52 = dbq.fence %32, %51 computes : [@out::@ss_item_sk({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    dbq.result %52 [@out::@ss_item_sk] => ["ss_item_sk"] {result_id = 0 : i32, workers = 8}
    return
  }
}
