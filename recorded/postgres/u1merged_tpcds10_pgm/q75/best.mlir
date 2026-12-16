module {
  dbq.table @catalog_returns {columns = {cr_item_sk = INTEGER, cr_order_number = INTEGER}}
  dbq.table @catalog_sales {columns = {cs_item_sk = INTEGER, cs_order_number = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @cte_all_sales {columns = {d_year = VARCHAR, i_brand_id = VARCHAR, i_category_id = VARCHAR, i_class_id = VARCHAR, i_manufact_id = VARCHAR, sales_amt = VARCHAR, sales_cnt = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_brand_id = INTEGER, i_category = VARCHAR, i_category_id = INTEGER, i_class_id = INTEGER, i_item_sk = INTEGER, i_manufact_id = INTEGER}}
  dbq.table @store_returns {columns = {sr_item_sk = INTEGER, sr_return_amt = DECIMAL, sr_return_quantity = INTEGER, sr_ticket_number = INTEGER}}
  dbq.table @store_sales {columns = {ss_ext_sales_price = DECIMAL, ss_item_sk = INTEGER, ss_quantity = INTEGER, ss_sold_date_sk = INTEGER, ss_ticket_number = INTEGER}}
  dbq.table @web_returns {columns = {wr_item_sk = INTEGER, wr_order_number = INTEGER}}
  dbq.table @web_sales {columns = {ws_item_sk = INTEGER, ws_order_number = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1439749.0 : f64, table_identifier = "catalog_returns", total_rows = 1439749.0 : f64, pg_access = "seq", pg_indexes = "catalog_returns_pkey on (cr_item_sk cr_order_number)"} strategy = full columns: {cr_item_sk => @catalog_returns::@cr_item_sk({type = INTEGER}), cr_order_number => @catalog_returns::@cr_order_number({type = INTEGER})}
    %1 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "seq", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_order_number => @catalog_sales::@cs_order_number({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["d_year = 1999"], table_identifier = "cte_all_sales", total_rows = 0.0 : f64, pg_access = "cte_scan"} strategy = full columns: {d_year => @curr_yr::@d_year({type = VARCHAR}), i_brand_id => @curr_yr::@i_brand_id({type = VARCHAR}), i_category_id => @curr_yr::@i_category_id({type = VARCHAR}), i_class_id => @curr_yr::@i_class_id({type = VARCHAR}), i_manufact_id => @curr_yr::@i_manufact_id({type = VARCHAR}), sales_amt => @curr_yr::@sales_amt({type = VARCHAR}), sales_cnt => @curr_yr::@sales_cnt({type = VARCHAR})}
    %3 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %4 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim_1::@d_date_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["i_category = 'Home'"], rows = 10186.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_brand_id => @item::@i_brand_id({type = INTEGER}), i_category => @item::@i_category({type = VARCHAR}), i_category_id => @item::@i_category_id({type = INTEGER}), i_class_id => @item::@i_class_id({type = INTEGER}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manufact_id => @item::@i_manufact_id({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["i_category = 'Home'"], rows = 10186.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_category => @item_1::@i_category({type = VARCHAR}), i_item_sk => @item_1::@i_item_sk({type = INTEGER})}
    %8 = dbq.scan  {pushdown = ["i_category = 'Home'"], rows = 10186.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_category => @item_2::@i_category({type = VARCHAR}), i_item_sk => @item_2::@i_item_sk({type = INTEGER})}
    %9 = dbq.scan  {pushdown = ["d_year = 1998"], table_identifier = "cte_all_sales", total_rows = 0.0 : f64, pg_access = "cte_scan"} strategy = full columns: {d_year => @prev_yr::@d_year({type = VARCHAR}), i_brand_id => @prev_yr::@i_brand_id({type = VARCHAR}), i_category_id => @prev_yr::@i_category_id({type = VARCHAR}), i_class_id => @prev_yr::@i_class_id({type = VARCHAR}), i_manufact_id => @prev_yr::@i_manufact_id({type = VARCHAR}), sales_amt => @prev_yr::@sales_amt({type = VARCHAR}), sales_cnt => @prev_yr::@sales_cnt({type = VARCHAR})}
    %10 = dbq.scan  {rows = 2875438.0 : f64, table_identifier = "store_returns", total_rows = 2875438.0 : f64, pg_access = "seq", pg_indexes = "store_returns_pkey on (sr_item_sk sr_ticket_number)"} strategy = full columns: {sr_item_sk => @store_returns::@sr_item_sk({type = INTEGER}), sr_return_amt => @store_returns::@sr_return_amt({type = DECIMAL}), sr_return_quantity => @store_returns::@sr_return_quantity({type = INTEGER}), sr_ticket_number => @store_returns::@sr_ticket_number({type = INTEGER})}
    %11 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %12 = dbq.scan  {rows = 719217.0 : f64, table_identifier = "web_returns", total_rows = 719217.0 : f64, pg_access = "seq", pg_indexes = "web_returns_pkey on (wr_item_sk wr_order_number)"} strategy = full columns: {wr_item_sk => @web_returns::@wr_item_sk({type = INTEGER}), wr_order_number => @web_returns::@wr_order_number({type = INTEGER})}
    %13 = dbq.scan  {rows = 7197632.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "seq", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_order_number => @web_sales::@ws_order_number({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %14 = dbq.fence %11, %6 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales::@ss_item_sk = @item::@i_item_sk : BOOLEAN
      tuples.return
    }
    %15 = dbq.fence %14, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales::@ss_sold_date_sk = @date_dim::@d_date_sk : BOOLEAN
      tuples.return
    }
    %16 = dbq.fence %15, %10 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join left @store_sales::@ss_item_sk = @store_returns::@sr_item_sk : BOOLEAN
      duck.join left @store_sales::@ss_ticket_number = @store_returns::@sr_ticket_number : BOOLEAN
      tuples.return
    } attributes {pg_method = "hash", pg_build = "right"}
    %17 = dbq.fence %1, %7 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @catalog_sales::@cs_item_sk = @item_1::@i_item_sk : BOOLEAN
      tuples.return
    }
    %18 = dbq.fence %17, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @catalog_sales::@cs_sold_date_sk = @date_dim_1::@d_date_sk : BOOLEAN
      tuples.return
    }
    %19 = dbq.fence %18, %0 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join left @catalog_sales::@cs_item_sk = @catalog_returns::@cr_item_sk : BOOLEAN
      duck.join left @catalog_sales::@cs_order_number = @catalog_returns::@cr_order_number : BOOLEAN
      tuples.return
    } attributes {pg_method = "hash", pg_build = "right"}
    %20 = dbq.fence %16, %19 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %21 = dbq.fence %13, %8 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @web_sales::@ws_item_sk = @item_2::@i_item_sk : BOOLEAN
      tuples.return
    }
    %22 = dbq.fence %21, %5 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @web_sales::@ws_sold_date_sk = @date_dim_2::@d_date_sk : BOOLEAN
      tuples.return
    }
    %23 = dbq.fence %22, %12 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join left @web_sales::@ws_item_sk = @web_returns::@wr_item_sk : BOOLEAN
      duck.join left @web_sales::@ws_order_number = @web_returns::@wr_order_number : BOOLEAN
      tuples.return
    } attributes {pg_method = "hash", pg_build = "right"}
    %24 = dbq.fence %20, %23 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %25 = dbq.join inner %9, %2  on [@prev_yr::@i_brand_id,@prev_yr::@i_category_id,@prev_yr::@i_class_id,@prev_yr::@i_manufact_id] = [@curr_yr::@i_brand_id,@curr_yr::@i_category_id,@curr_yr::@i_class_id,@curr_yr::@i_manufact_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8, 0 : i8], rows = 1.0 : f64, pg_method = "merge"}
    %26 = dbq.fence %24, %25 computes : [@out::@prev_year({type = INTEGER}),@out::@year({type = INTEGER}),@out::@i_brand_id({type = INTEGER}),@out::@i_class_id({type = INTEGER}),@out::@i_category_id({type = INTEGER}),@out::@i_manufact_id({type = INTEGER}),@out::@prev_yr_cnt({type = BIGINT}),@out::@curr_yr_cnt({type = BIGINT}),@out::@sales_cnt_diff({type = BIGINT}),@out::@sales_amt_diff({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @prev_yr::@d_year : INTEGER
      duck.projection @curr_yr::@d_year : INTEGER
      duck.projection @curr_yr::@i_brand_id : INTEGER
      duck.projection @curr_yr::@i_class_id : INTEGER
      duck.projection @curr_yr::@i_category_id : INTEGER
      duck.projection @curr_yr::@i_manufact_id : INTEGER
      duck.projection @prev_yr::@sales_cnt : BIGINT
      duck.projection @curr_yr::@sales_cnt : BIGINT
      duck.projection @curr_yr::@sales_cnt - @prev_yr::@sales_cnt : BIGINT
      duck.projection @curr_yr::@sales_amt - @prev_yr::@sales_amt : DECIMAL
      duck.filter (@curr_yr::@sales_cnt / @prev_yr::@sales_cnt) < 0.9 : BOOLEAN
      tuples.return
    }
    dbq.result %26 [@out::@prev_year,@out::@year,@out::@i_brand_id,@out::@i_class_id,@out::@i_category_id,@out::@i_manufact_id,@out::@prev_yr_cnt,@out::@curr_yr_cnt,@out::@sales_cnt_diff,@out::@sales_amt_diff] => ["prev_year", "year", "i_brand_id", "i_class_id", "i_category_id", "i_manufact_id", "prev_yr_cnt", "curr_yr_cnt", "sales_cnt_diff", "sales_amt_diff"] {result_id = 0 : i32, workers = 2}
    return
  }
}
