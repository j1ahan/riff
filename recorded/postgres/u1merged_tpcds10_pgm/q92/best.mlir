module {
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @item {columns = {i_item_sk = INTEGER, i_manufact_id = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_discount_amt = DECIMAL, ws_item_sk = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(d_date >= '2002-03-17') AND (d_date <= '2002-06-15 00:00:00' without time zone)"], rows = 93.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(d_date >= '2002-03-17') AND (d_date <= '2002-06-15 00:00:00' without time zone)"], rows = 93.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "index", pg_index = "date_dim_pkey", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim_1::@d_date({type = DATE}), d_date_sk => @date_dim_1::@d_date_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["i_manufact_id = 790"], rows = 89.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manufact_id => @item::@i_manufact_id({type = INTEGER})}
    %3 = dbq.scan  {rows = 7197632.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "seq", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_ext_discount_amt => @web_sales::@ws_ext_discount_amt({type = DECIMAL}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 7197632.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "bitmap", pg_index = "web_sales_pkey", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_ext_discount_amt => @web_sales_1::@ws_ext_discount_amt({type = DECIMAL}), ws_item_sk => @web_sales_1::@ws_item_sk({type = INTEGER}), ws_sold_date_sk => @web_sales_1::@ws_sold_date_sk({type = INTEGER})}
    %5 = dbq.join inner %0, %3  on [@date_dim::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 9161.0 : f64, pg_method = "hash"}
    %6 = dbq.fence %5, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %7 = dbq.join inner %1, %4  on [@date_dim_1::@d_date_sk] = [@web_sales_1::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop_memoize"}
    %8 = dbq.fence %6, %7 computes : [@out::@Excess_Discount_Amount({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate sum@web_sales::@ws_ext_discount_amt : DECIMAL
      duck.join inner @web_sales::@ws_item_sk = @item::@i_item_sk : BOOLEAN
      duck.join inner @web_sales::@ws_ext_discount_amt > (SubPlan expr_1) : BOOLEAN
      duck.filter @web_sales_1::@ws_item_sk = @item::@i_item_sk : BOOLEAN
      tuples.return
    }
    dbq.result %8 [@out::@Excess_Discount_Amount] => ["Excess_Discount_Amount"] {result_id = 0 : i32, workers = 2}
    return
  }
}
