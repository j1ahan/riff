module {
  dbq.table @catalog_returns {columns = {cr_item_sk = INTEGER, cr_order_number = INTEGER, cr_return_amount = DECIMAL(7,2), cr_return_quantity = INTEGER}}
  dbq.table @catalog_sales {columns = {cs_ext_sales_price = DECIMAL(7,2), cs_item_sk = INTEGER, cs_order_number = INTEGER, cs_quantity = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_brand_id = INTEGER, i_category = VARCHAR, i_category_id = INTEGER, i_class_id = INTEGER, i_item_sk = INTEGER, i_manufact_id = INTEGER}}
  dbq.table @store_returns {columns = {sr_item_sk = INTEGER, sr_return_amt = DECIMAL(7,2), sr_return_quantity = INTEGER, sr_ticket_number = INTEGER}}
  dbq.table @store_sales {columns = {ss_ext_sales_price = DECIMAL(7,2), ss_item_sk = INTEGER, ss_quantity = INTEGER, ss_sold_date_sk = INTEGER, ss_ticket_number = INTEGER}}
  dbq.table @web_returns {columns = {wr_item_sk = INTEGER, wr_order_number = INTEGER, wr_return_amt = DECIMAL(7,2), wr_return_quantity = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = DECIMAL(7,2), ws_item_sk = INTEGER, ws_order_number = INTEGER, ws_quantity = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL(7,2)}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_order_number => @catalog_sales::@cs_order_number({type = INTEGER}), cs_quantity => @catalog_sales::@cs_quantity({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 9273.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item::@i_brand_id({type = INTEGER}), i_category => @item::@i_category({type = VARCHAR}), i_category_id => @item::@i_category_id({type = INTEGER}), i_class_id => @item::@i_class_id({type = INTEGER}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manufact_id => @item::@i_manufact_id({type = INTEGER})}
    %2 = dbq.scan  {rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %3 = dbq.scan  {rows = 1439749.0 : f64, table_identifier = "catalog_returns", total_rows = 1439749.0 : f64} strategy = full columns: {cr_item_sk => @catalog_returns::@cr_item_sk({type = INTEGER}), cr_order_number => @catalog_returns::@cr_order_number({type = INTEGER}), cr_return_amount => @catalog_returns::@cr_return_amount({type = DECIMAL(7,2)}), cr_return_quantity => @catalog_returns::@cr_return_quantity({type = INTEGER})}
    %4 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL(7,2)}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %5 = dbq.scan  {rows = 9273.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_2::@i_brand_id({type = INTEGER}), i_category => @item_2::@i_category({type = VARCHAR}), i_category_id => @item_2::@i_category_id({type = INTEGER}), i_class_id => @item_2::@i_class_id({type = INTEGER}), i_item_sk => @item_2::@i_item_sk({type = INTEGER}), i_manufact_id => @item_2::@i_manufact_id({type = INTEGER})}
    %6 = dbq.scan  {rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %7 = dbq.scan  {rows = 2875432.0 : f64, table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_item_sk => @store_returns::@sr_item_sk({type = INTEGER}), sr_return_amt => @store_returns::@sr_return_amt({type = DECIMAL(7,2)}), sr_return_quantity => @store_returns::@sr_return_quantity({type = INTEGER}), sr_ticket_number => @store_returns::@sr_ticket_number({type = INTEGER})}
    %8 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL(7,2)}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_order_number => @web_sales::@ws_order_number({type = INTEGER}), ws_quantity => @web_sales::@ws_quantity({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %9 = dbq.scan  {rows = 9273.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_3::@i_brand_id({type = INTEGER}), i_category => @item_3::@i_category({type = VARCHAR}), i_category_id => @item_3::@i_category_id({type = INTEGER}), i_class_id => @item_3::@i_class_id({type = INTEGER}), i_item_sk => @item_3::@i_item_sk({type = INTEGER}), i_manufact_id => @item_3::@i_manufact_id({type = INTEGER})}
    %10 = dbq.scan  {rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER}), d_year => @date_dim_3::@d_year({type = INTEGER})}
    %11 = dbq.scan  {rows = 719217.0 : f64, table_identifier = "web_returns", total_rows = 719217.0 : f64} strategy = full columns: {wr_item_sk => @web_returns::@wr_item_sk({type = INTEGER}), wr_order_number => @web_returns::@wr_order_number({type = INTEGER}), wr_return_amt => @web_returns::@wr_return_amt({type = DECIMAL(7,2)}), wr_return_quantity => @web_returns::@wr_return_quantity({type = INTEGER})}
    %12 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join inner (@catalog_sales::@cs_item_sk = @item::@i_item_sk) : BOOLEAN
      tuples.return
    }
    %13 = dbq.fence %12, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join inner (@catalog_sales::@cs_sold_date_sk = @date_dim::@d_date_sk) : BOOLEAN
      tuples.return
    }
    %14 = dbq.fence %13, %3 computes : [@t6::@c0({type = INTEGER}),@t6::@c1({type = INTEGER}),@t6::@c2({type = INTEGER}),@t6::@c3({type = INTEGER}),@t6::@c4({type = INTEGER}),@t6::@c5({type = INTEGER}),@t6::@c6({type = DECIMAL(8,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @date_dim::@d_year : INTEGER
      duck.projection @item::@i_brand_id : INTEGER
      duck.projection @item::@i_class_id : INTEGER
      duck.projection @item::@i_category_id : INTEGER
      duck.projection @item::@i_manufact_id : INTEGER
      duck.projection (@catalog_sales::@cs_quantity - COALESCE(@catalog_returns::@cr_return_quantity, CAST(0 AS INTEGER))) : INTEGER
      duck.projection (@catalog_sales::@cs_ext_sales_price - COALESCE(@catalog_returns::@cr_return_amount, CAST(0.0 AS DECIMAL(7,2)))) : DECIMAL(8,2)
      duck.filter (@item::@i_category = CAST('Home' AS VARCHAR)) : BOOLEAN
      duck.comparison_join left (@catalog_sales::@cs_order_number = @catalog_returns::@cr_order_number) : BOOLEAN
      duck.comparison_join left (@catalog_sales::@cs_item_sk = @catalog_returns::@cr_item_sk) : BOOLEAN
      tuples.return
    }
    %15 = dbq.fence %4, %5 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join inner (@store_sales::@ss_item_sk = @item_2::@i_item_sk) : BOOLEAN
      tuples.return
    }
    %16 = dbq.fence %15, %6 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join inner (@store_sales::@ss_sold_date_sk = @date_dim_2::@d_date_sk) : BOOLEAN
      tuples.return
    }
    %17 = dbq.fence %16, %7 computes : [@t16::@c0({type = INTEGER}),@t16::@c1({type = INTEGER}),@t16::@c2({type = INTEGER}),@t16::@c3({type = INTEGER}),@t16::@c4({type = INTEGER}),@t16::@c5({type = INTEGER}),@t16::@c6({type = DECIMAL(8,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @date_dim_2::@d_year : INTEGER
      duck.projection @item_2::@i_brand_id : INTEGER
      duck.projection @item_2::@i_class_id : INTEGER
      duck.projection @item_2::@i_category_id : INTEGER
      duck.projection @item_2::@i_manufact_id : INTEGER
      duck.projection (@store_sales::@ss_quantity - COALESCE(@store_returns::@sr_return_quantity, CAST(0 AS INTEGER))) : INTEGER
      duck.projection (@store_sales::@ss_ext_sales_price - COALESCE(@store_returns::@sr_return_amt, CAST(0.0 AS DECIMAL(7,2)))) : DECIMAL(8,2)
      duck.filter (@item_2::@i_category = CAST('Home' AS VARCHAR)) : BOOLEAN
      duck.comparison_join left (@store_sales::@ss_ticket_number = @store_returns::@sr_ticket_number) : BOOLEAN
      duck.comparison_join left (@store_sales::@ss_item_sk = @store_returns::@sr_item_sk) : BOOLEAN
      tuples.return
    }
    %18 = dbq.fence %14, %17 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %19 = dbq.fence %8, %9 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join inner (@web_sales::@ws_item_sk = @item_3::@i_item_sk) : BOOLEAN
      tuples.return
    }
    %20 = dbq.fence %19, %10 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join inner (@web_sales::@ws_sold_date_sk = @date_dim_3::@d_date_sk) : BOOLEAN
      tuples.return
    }
    %21 = dbq.fence %20, %11 computes : [@t26::@c0({type = INTEGER}),@t26::@c1({type = INTEGER}),@t26::@c2({type = INTEGER}),@t26::@c3({type = INTEGER}),@t26::@c4({type = INTEGER}),@t26::@c5({type = INTEGER}),@t26::@c6({type = DECIMAL(8,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @date_dim_3::@d_year : INTEGER
      duck.projection @item_3::@i_brand_id : INTEGER
      duck.projection @item_3::@i_class_id : INTEGER
      duck.projection @item_3::@i_category_id : INTEGER
      duck.projection @item_3::@i_manufact_id : INTEGER
      duck.projection (@web_sales::@ws_quantity - COALESCE(@web_returns::@wr_return_quantity, CAST(0 AS INTEGER))) : INTEGER
      duck.projection (@web_sales::@ws_ext_sales_price - COALESCE(@web_returns::@wr_return_amt, CAST(0.0 AS DECIMAL(7,2)))) : DECIMAL(8,2)
      duck.filter (@item_3::@i_category = CAST('Home' AS VARCHAR)) : BOOLEAN
      duck.comparison_join left (@web_sales::@ws_order_number = @web_returns::@wr_order_number) : BOOLEAN
      duck.comparison_join left (@web_sales::@ws_item_sk = @web_returns::@wr_item_sk) : BOOLEAN
      tuples.return
    }
    %22 = dbq.fence %18, %21 computes : [@t32::@c0({type = INTEGER}),@t32::@c1({type = INTEGER}),@t32::@c2({type = INTEGER}),@t32::@c3({type = INTEGER}),@t32::@c4({type = INTEGER}),@t32::@c5({type = HUGEINT}),@t32::@c6({type = DECIMAL(38,2)}),@t33::@c0({type = INTEGER}),@t33::@c1({type = INTEGER}),@t33::@c2({type = INTEGER}),@t33::@c3({type = INTEGER}),@t33::@c4({type = INTEGER}),@t34::@c0({type = HUGEINT}),@t34::@c1({type = DECIMAL(38,2)}),@t1::@c0({type = INTEGER}),@t1::@c1({type = INTEGER}),@t1::@c2({type = INTEGER}),@t1::@c3({type = INTEGER}),@t1::@c4({type = INTEGER}),@t1::@c5({type = INTEGER}),@t1::@c6({type = DECIMAL(8,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection d_year : INTEGER
      duck.projection i_brand_id : INTEGER
      duck.projection i_class_id : INTEGER
      duck.projection i_category_id : INTEGER
      duck.projection i_manufact_id : INTEGER
      duck.projection sales_cnt : HUGEINT
      duck.projection sales_amt : DECIMAL(38,2)
      duck.aggregate d_year : INTEGER
      duck.aggregate i_brand_id : INTEGER
      duck.aggregate i_class_id : INTEGER
      duck.aggregate i_category_id : INTEGER
      duck.aggregate i_manufact_id : INTEGER
      duck.aggregate sum(sales_cnt) : HUGEINT
      duck.aggregate sum(sales_amt) : DECIMAL(38,2)
      tuples.return
    }
    %23 = dbq.aggregate %22 [] computes : [@out::@prev_year({type = INTEGER}),@out::@year({type = INTEGER}),@out::@i_brand_id({type = INTEGER}),@out::@i_class_id({type = INTEGER}),@out::@i_category_id({type = INTEGER}),@out::@i_manufact_id({type = INTEGER}),@out::@prev_yr_cnt({type = HUGEINT}),@out::@curr_yr_cnt({type = HUGEINT}),@out::@sales_cnt_diff({type = HUGEINT}),@out::@sales_amt_diff({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection prev_year : INTEGER
      duck.projection year : INTEGER
      duck.projection i_brand_id : INTEGER
      duck.projection i_class_id : INTEGER
      duck.projection i_category_id : INTEGER
      duck.projection i_manufact_id : INTEGER
      duck.projection prev_yr_cnt : HUGEINT
      duck.projection curr_yr_cnt : HUGEINT
      duck.projection (sales_cnt - sales_cnt) : HUGEINT
      duck.projection (sales_amt - sales_amt) : DECIMAL(38,2)
      duck.filter (i_brand_id = i_brand_id) : BOOLEAN
      duck.filter (i_class_id = i_class_id) : BOOLEAN
      duck.filter (i_category_id = i_category_id) : BOOLEAN
      duck.filter (i_manufact_id = i_manufact_id) : BOOLEAN
      duck.filter (d_year = CAST(1999 AS INTEGER)) : BOOLEAN
      duck.filter (d_year = (1999 - 1)) : BOOLEAN
      duck.filter ((CAST(CAST(sales_cnt AS DECIMAL(17,2)) AS DOUBLE) / CAST(CAST(sales_cnt AS DECIMAL(17,2)) AS DOUBLE)) < CAST(0.9 AS DOUBLE)) : BOOLEAN
      tuples.return
    }
    dbq.result %23 [@out::@prev_year,@out::@year,@out::@i_brand_id,@out::@i_class_id,@out::@i_category_id,@out::@i_manufact_id,@out::@prev_yr_cnt,@out::@curr_yr_cnt,@out::@sales_cnt_diff,@out::@sales_amt_diff] => ["prev_year", "year", "i_brand_id", "i_class_id", "i_category_id", "i_manufact_id", "prev_yr_cnt", "curr_yr_cnt", "sales_cnt_diff", "sales_amt_diff"] {result_id = 0 : i32, workers = 8}
    return
  }
}
