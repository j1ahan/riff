module {
  dbq.table @catalog_sales {columns = {cs_item_sk = INTEGER, cs_list_price = DECIMAL(7,2), cs_quantity = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_brand_id = INTEGER, i_category_id = INTEGER, i_class_id = INTEGER, i_item_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_item_sk = INTEGER, ss_list_price = DECIMAL(7,2), ss_quantity = INTEGER, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_item_sk = INTEGER, ws_list_price = DECIMAL(7,2), ws_quantity = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_list_price => @store_sales::@ss_list_price({type = DECIMAL(7,2)}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item::@i_brand_id({type = INTEGER}), i_category_id => @item::@i_category_id({type = INTEGER}), i_class_id => @item::@i_class_id({type = INTEGER}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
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
    %13 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_list_price => @store_sales_3::@ss_list_price({type = DECIMAL(7,2)}), ss_quantity => @store_sales_3::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales_3::@ss_sold_date_sk({type = INTEGER})}
    %14 = dbq.scan  {rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_5::@d_date_sk({type = INTEGER}), d_year => @date_dim_5::@d_year({type = INTEGER})}
    %15 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_list_price => @catalog_sales_2::@cs_list_price({type = DECIMAL(7,2)}), cs_quantity => @catalog_sales_2::@cs_quantity({type = INTEGER}), cs_sold_date_sk => @catalog_sales_2::@cs_sold_date_sk({type = INTEGER})}
    %16 = dbq.scan  {rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_6::@d_date_sk({type = INTEGER}), d_year => @date_dim_6::@d_year({type = INTEGER})}
    %17 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_list_price => @web_sales_2::@ws_list_price({type = DECIMAL(7,2)}), ws_quantity => @web_sales_2::@ws_quantity({type = INTEGER}), ws_sold_date_sk => @web_sales_2::@ws_sold_date_sk({type = INTEGER})}
    %18 = dbq.scan  {rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_7::@d_date_sk({type = INTEGER}), d_year => @date_dim_7::@d_year({type = INTEGER})}
    %19 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_item_sk => @catalog_sales_3::@cs_item_sk({type = INTEGER}), cs_list_price => @catalog_sales_3::@cs_list_price({type = DECIMAL(7,2)}), cs_quantity => @catalog_sales_3::@cs_quantity({type = INTEGER}), cs_sold_date_sk => @catalog_sales_3::@cs_sold_date_sk({type = INTEGER})}
    %20 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_6::@i_brand_id({type = INTEGER}), i_category_id => @item_6::@i_category_id({type = INTEGER}), i_class_id => @item_6::@i_class_id({type = INTEGER}), i_item_sk => @item_6::@i_item_sk({type = INTEGER})}
    %21 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_8::@d_date_sk({type = INTEGER}), d_moy => @date_dim_8::@d_moy({type = INTEGER}), d_year => @date_dim_8::@d_year({type = INTEGER})}
    %22 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_item_sk => @web_sales_3::@ws_item_sk({type = INTEGER}), ws_list_price => @web_sales_3::@ws_list_price({type = DECIMAL(7,2)}), ws_quantity => @web_sales_3::@ws_quantity({type = INTEGER}), ws_sold_date_sk => @web_sales_3::@ws_sold_date_sk({type = INTEGER})}
    %23 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_7::@i_brand_id({type = INTEGER}), i_category_id => @item_7::@i_category_id({type = INTEGER}), i_class_id => @item_7::@i_class_id({type = INTEGER}), i_item_sk => @item_7::@i_item_sk({type = INTEGER})}
    %24 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_9::@d_date_sk({type = INTEGER}), d_moy => @date_dim_9::@d_moy({type = INTEGER}), d_year => @date_dim_9::@d_year({type = INTEGER})}
    %25 = dbq.fence %4, %5 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %26 = dbq.fence %25, %6 computes : [@t18::@c0({type = INTEGER}),@t18::@c1({type = INTEGER}),@t18::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @item_3::@i_brand_id : INTEGER
      duck.projection @item_3::@i_class_id : INTEGER
      duck.projection @item_3::@i_category_id : INTEGER
      duck.filter (@store_sales_2::@ss_item_sk = @item_3::@i_item_sk) : BOOLEAN
      duck.filter (@store_sales_2::@ss_sold_date_sk = @date_dim_2::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_2::@d_year >= CAST(1998 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_2::@d_year <= (1998 + 2)) : BOOLEAN
      tuples.return
    }
    %27 = dbq.fence %7, %8 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %28 = dbq.fence %27, %9 computes : [@t27::@c0({type = INTEGER}),@t27::@c1({type = INTEGER}),@t27::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @item_4::@i_brand_id : INTEGER
      duck.projection @item_4::@i_class_id : INTEGER
      duck.projection @item_4::@i_category_id : INTEGER
      duck.filter (@catalog_sales::@cs_item_sk = @item_4::@i_item_sk) : BOOLEAN
      duck.filter (@catalog_sales::@cs_sold_date_sk = @date_dim_3::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_3::@d_year >= CAST(1998 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_3::@d_year <= (1998 + 2)) : BOOLEAN
      tuples.return
    }
    %29 = dbq.fence %26, %28 computes : [@t14::@c0({type = INTEGER}),@t14::@c1({type = INTEGER}),@t14::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %30 = dbq.fence %10, %11 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %31 = dbq.fence %30, %12 computes : [@t36::@c0({type = INTEGER}),@t36::@c1({type = INTEGER}),@t36::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @item_5::@i_brand_id : INTEGER
      duck.projection @item_5::@i_class_id : INTEGER
      duck.projection @item_5::@i_category_id : INTEGER
      duck.filter (@web_sales::@ws_item_sk = @item_5::@i_item_sk) : BOOLEAN
      duck.filter (@web_sales::@ws_sold_date_sk = @date_dim_4::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_4::@d_year >= CAST(1998 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_4::@d_year <= (1998 + 2)) : BOOLEAN
      tuples.return
    }
    %32 = dbq.fence %29, %31 computes : [@t13::@c0({type = INTEGER}),@t13::@c1({type = INTEGER}),@t13::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %33 = dbq.fence %3, %32 computes : [@t42::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @item_2::@i_item_sk : INTEGER
      duck.filter (@item_2::@i_brand_id = @t13::@c0) : BOOLEAN
      duck.filter (@item_2::@i_class_id = @t13::@c1) : BOOLEAN
      duck.filter (@item_2::@i_category_id = @t13::@c2) : BOOLEAN
      tuples.return
    }
    %34 = dbq.fence %13, %14 computes : [@t59::@c0({type = INTEGER}),@t59::@c1({type = DECIMAL(7,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales_3::@ss_quantity : INTEGER
      duck.projection @store_sales_3::@ss_list_price : DECIMAL(7,2)
      duck.filter (@store_sales_3::@ss_sold_date_sk = @date_dim_5::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_5::@d_year >= CAST(1998 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_5::@d_year <= (1998 + 2)) : BOOLEAN
      tuples.return
    }
    %35 = dbq.fence %15, %16 computes : [@t67::@c0({type = INTEGER}),@t67::@c1({type = DECIMAL(7,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_sales_2::@cs_quantity : INTEGER
      duck.projection @catalog_sales_2::@cs_list_price : DECIMAL(7,2)
      duck.filter (@catalog_sales_2::@cs_sold_date_sk = @date_dim_6::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_6::@d_year >= CAST(1998 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_6::@d_year <= (1998 + 2)) : BOOLEAN
      tuples.return
    }
    %36 = dbq.fence %34, %35 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %37 = dbq.fence %17, %18 computes : [@t75::@c0({type = INTEGER}),@t75::@c1({type = DECIMAL(7,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_sales_2::@ws_quantity : INTEGER
      duck.projection @web_sales_2::@ws_list_price : DECIMAL(7,2)
      duck.filter (@web_sales_2::@ws_sold_date_sk = @date_dim_7::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_7::@d_year >= CAST(1998 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_7::@d_year <= (1998 + 2)) : BOOLEAN
      tuples.return
    }
    %38 = dbq.fence %36, %37 computes : [@t81::@c0({type = DOUBLE}),@t83::@c0({type = DOUBLE}),@t56::@c0({type = INTEGER}),@t56::@c1({type = DECIMAL(7,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection average_sales : DOUBLE
      duck.aggregate avg((CAST(quantity AS DECIMAL(17,0)) * CAST(list_price AS DECIMAL(17,2)))) : DOUBLE
      tuples.return
    }
    %39 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %40 = dbq.fence %39, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %41 = dbq.fence %40 computes : [@t7::@c0({type = INTEGER}),@t7::@c1({type = INTEGER}),@t7::@c2({type = INTEGER}),@t8::@c0({type = DECIMAL(38,2)}),@t8::@c1({type = BIGINT}),@t55::@c0({type = BOOLEAN}),@t49::@c0({type = INTEGER}),@t48::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @item::@i_brand_id : INTEGER
      duck.aggregate @item::@i_class_id : INTEGER
      duck.aggregate @item::@i_category_id : INTEGER
      duck.aggregate sum((CAST(@store_sales::@ss_quantity AS DECIMAL(17,0)) * CAST(@store_sales::@ss_list_price AS DECIMAL(17,2)))) : DECIMAL(38,2)
      duck.aggregate count_star() : BIGINT
      duck.filter SUBQUERY : BOOLEAN
      duck.filter (@store_sales::@ss_item_sk = @item::@i_item_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_sold_date_sk = @date_dim::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim::@d_year = (1998 + 2)) : BOOLEAN
      duck.filter (@date_dim::@d_moy = CAST(11 AS INTEGER)) : BOOLEAN
      duck.comparison_join mark (@store_sales::@ss_item_sk = #[49.0]) : BOOLEAN
      duck.projection ss_item_sk : INTEGER
      tuples.return
    }
    %42 = dbq.fence %41 computes : [@t6::@c0({type = VARCHAR}),@t6::@c1({type = INTEGER}),@t6::@c2({type = INTEGER}),@t6::@c3({type = INTEGER}),@t6::@c4({type = DECIMAL(38,2)}),@t6::@c5({type = BIGINT}),@t96::@c0({type = DOUBLE}),@t94::@c0({type = DOUBLE}),@t94::@c1({type = BIGINT}),@t88::@c0({type = DOUBLE}),@t87::@c0({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection 'store' : VARCHAR
      duck.projection @t7::@c0 : INTEGER
      duck.projection @t7::@c1 : INTEGER
      duck.projection @t7::@c2 : INTEGER
      duck.projection @t8::@c0 : DECIMAL(38,2)
      duck.projection @t8::@c1 : BIGINT
      duck.filter (CAST(@t8::@c0 AS DOUBLE) > SUBQUERY) : BOOLEAN
      duck.projection CASE  WHEN ((#[94.1] > 1)) THEN ('error'('More than one row returned by a subquery used as an expression - scalar subqueries can only return a single row.

Use 'SET scalar_subquery_error_on_multiple_rows=false' to revert to previous behavior of returning a random row.')) ELSE #[94.0] END : DOUBLE
      duck.aggregate 'first'(#[88.0]) : DOUBLE
      duck.aggregate count_star() : BIGINT
      duck.projection average_sales : DOUBLE
      tuples.return
    }
    %43 = dbq.fence %19, %20 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %44 = dbq.fence %43, %21 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %45 = dbq.fence %44 computes : [@t101::@c0({type = INTEGER}),@t101::@c1({type = INTEGER}),@t101::@c2({type = INTEGER}),@t102::@c0({type = DECIMAL(38,2)}),@t102::@c1({type = BIGINT}),@t113::@c0({type = BOOLEAN}),@t107::@c0({type = INTEGER}),@t106::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @item_6::@i_brand_id : INTEGER
      duck.aggregate @item_6::@i_class_id : INTEGER
      duck.aggregate @item_6::@i_category_id : INTEGER
      duck.aggregate sum((CAST(@catalog_sales_3::@cs_quantity AS DECIMAL(17,0)) * CAST(@catalog_sales_3::@cs_list_price AS DECIMAL(17,2)))) : DECIMAL(38,2)
      duck.aggregate count_star() : BIGINT
      duck.filter SUBQUERY : BOOLEAN
      duck.filter (@catalog_sales_3::@cs_item_sk = @item_6::@i_item_sk) : BOOLEAN
      duck.filter (@catalog_sales_3::@cs_sold_date_sk = @date_dim_8::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_8::@d_year = (1998 + 2)) : BOOLEAN
      duck.filter (@date_dim_8::@d_moy = CAST(11 AS INTEGER)) : BOOLEAN
      duck.comparison_join mark (@catalog_sales_3::@cs_item_sk = #[107.0]) : BOOLEAN
      duck.projection ss_item_sk : INTEGER
      tuples.return
    }
    %46 = dbq.fence %45 computes : [@t100::@c0({type = VARCHAR}),@t100::@c1({type = INTEGER}),@t100::@c2({type = INTEGER}),@t100::@c3({type = INTEGER}),@t100::@c4({type = DECIMAL(38,2)}),@t100::@c5({type = BIGINT}),@t123::@c0({type = DOUBLE}),@t121::@c0({type = DOUBLE}),@t121::@c1({type = BIGINT}),@t115::@c0({type = DOUBLE}),@t114::@c0({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection 'catalog' : VARCHAR
      duck.projection @t101::@c0 : INTEGER
      duck.projection @t101::@c1 : INTEGER
      duck.projection @t101::@c2 : INTEGER
      duck.projection @t102::@c0 : DECIMAL(38,2)
      duck.projection @t102::@c1 : BIGINT
      duck.filter (CAST(@t102::@c0 AS DOUBLE) > SUBQUERY) : BOOLEAN
      duck.projection CASE  WHEN ((#[121.1] > 1)) THEN ('error'('More than one row returned by a subquery used as an expression - scalar subqueries can only return a single row.

Use 'SET scalar_subquery_error_on_multiple_rows=false' to revert to previous behavior of returning a random row.')) ELSE #[121.0] END : DOUBLE
      duck.aggregate 'first'(#[115.0]) : DOUBLE
      duck.aggregate count_star() : BIGINT
      duck.projection average_sales : DOUBLE
      tuples.return
    }
    %47 = dbq.fence %42, %46 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %48 = dbq.fence %22, %23 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %49 = dbq.fence %48, %24 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %50 = dbq.fence %49 computes : [@t128::@c0({type = INTEGER}),@t128::@c1({type = INTEGER}),@t128::@c2({type = INTEGER}),@t129::@c0({type = DECIMAL(38,2)}),@t129::@c1({type = BIGINT}),@t140::@c0({type = BOOLEAN}),@t134::@c0({type = INTEGER}),@t133::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @item_7::@i_brand_id : INTEGER
      duck.aggregate @item_7::@i_class_id : INTEGER
      duck.aggregate @item_7::@i_category_id : INTEGER
      duck.aggregate sum((CAST(@web_sales_3::@ws_quantity AS DECIMAL(17,0)) * CAST(@web_sales_3::@ws_list_price AS DECIMAL(17,2)))) : DECIMAL(38,2)
      duck.aggregate count_star() : BIGINT
      duck.filter SUBQUERY : BOOLEAN
      duck.filter (@web_sales_3::@ws_item_sk = @item_7::@i_item_sk) : BOOLEAN
      duck.filter (@web_sales_3::@ws_sold_date_sk = @date_dim_9::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_9::@d_year = (1998 + 2)) : BOOLEAN
      duck.filter (@date_dim_9::@d_moy = CAST(11 AS INTEGER)) : BOOLEAN
      duck.comparison_join mark (@web_sales_3::@ws_item_sk = #[134.0]) : BOOLEAN
      duck.projection ss_item_sk : INTEGER
      tuples.return
    }
    %51 = dbq.fence %50 computes : [@t127::@c0({type = VARCHAR}),@t127::@c1({type = INTEGER}),@t127::@c2({type = INTEGER}),@t127::@c3({type = INTEGER}),@t127::@c4({type = DECIMAL(38,2)}),@t127::@c5({type = BIGINT}),@t150::@c0({type = DOUBLE}),@t148::@c0({type = DOUBLE}),@t148::@c1({type = BIGINT}),@t142::@c0({type = DOUBLE}),@t141::@c0({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection 'web' : VARCHAR
      duck.projection @t128::@c0 : INTEGER
      duck.projection @t128::@c1 : INTEGER
      duck.projection @t128::@c2 : INTEGER
      duck.projection @t129::@c0 : DECIMAL(38,2)
      duck.projection @t129::@c1 : BIGINT
      duck.filter (CAST(@t129::@c0 AS DOUBLE) > SUBQUERY) : BOOLEAN
      duck.projection CASE  WHEN ((#[148.1] > 1)) THEN ('error'('More than one row returned by a subquery used as an expression - scalar subqueries can only return a single row.

Use 'SET scalar_subquery_error_on_multiple_rows=false' to revert to previous behavior of returning a random row.')) ELSE #[148.0] END : DOUBLE
      duck.aggregate 'first'(#[142.0]) : DOUBLE
      duck.aggregate count_star() : BIGINT
      duck.projection average_sales : DOUBLE
      tuples.return
    }
    %52 = dbq.fence %47, %51 computes : [@t151::@c0({type = VARCHAR}),@t151::@c1({type = INTEGER}),@t151::@c2({type = INTEGER}),@t151::@c3({type = INTEGER}),@t151::@c4({type = DECIMAL(38,2)}),@t151::@c5({type = INTEGER}),@t152::@c0({type = VARCHAR}),@t152::@c1({type = INTEGER}),@t152::@c2({type = INTEGER}),@t152::@c3({type = INTEGER}),@t153::@c0({type = DECIMAL(38,2)}),@t153::@c1({type = HUGEINT}),@t2::@c0({type = VARCHAR}),@t2::@c1({type = INTEGER}),@t2::@c2({type = INTEGER}),@t2::@c3({type = INTEGER}),@t2::@c4({type = DECIMAL(38,2)}),@t2::@c5({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection channel : VARCHAR
      duck.projection i_brand_id : INTEGER
      duck.projection i_class_id : INTEGER
      duck.projection i_category_id : INTEGER
      duck.projection sum(sales) : DECIMAL(38,2)
      duck.projection CAST(sum(number_sales) AS INTEGER) : INTEGER
      duck.aggregate channel : VARCHAR
      duck.aggregate i_brand_id : INTEGER
      duck.aggregate i_class_id : INTEGER
      duck.aggregate i_category_id : INTEGER
      duck.aggregate sum(sales) : DECIMAL(38,2)
      duck.aggregate sum(number_sales) : HUGEINT
      tuples.return
    }
    %53 = dbq.fence %38, %52 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %54 = dbq.fence %33, %53 computes : [@out::@ss_item_sk({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    dbq.result %54 [@out::@ss_item_sk] => ["ss_item_sk"] {result_id = 0 : i32, workers = 8}
    return
  }
}
