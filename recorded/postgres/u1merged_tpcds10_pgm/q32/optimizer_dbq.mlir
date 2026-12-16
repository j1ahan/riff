module {
  dbq.table @catalog_sales {columns = {cs_ext_discount_amt = DECIMAL, cs_item_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @item {columns = {i_item_sk = INTEGER, i_manufact_id = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "seq", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_ext_discount_amt => @catalog_sales::@cs_ext_discount_amt({type = DECIMAL}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "bitmap", pg_index = "catalog_sales_pkey", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_ext_discount_amt => @catalog_sales_1::@cs_ext_discount_amt({type = DECIMAL}), cs_item_sk => @catalog_sales_1::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales_1::@cs_sold_date_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(d_date >= '2001-03-14') AND (d_date <= '2001-06-12 00:00:00' without time zone)"], rows = 90.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(d_date >= '2001-03-14') AND (d_date <= '2001-06-12 00:00:00' without time zone)"], rows = 90.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "index", pg_index = "date_dim_pkey", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim_1::@d_date({type = DATE}), d_date_sk => @date_dim_1::@d_date_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["i_manufact_id = 994"], rows = 89.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manufact_id => @item::@i_manufact_id({type = INTEGER})}
    %5 = dbq.join inner %2, %0  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 17658.0 : f64, pg_method = "hash"}
    %6 = dbq.fence %5, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %7 = dbq.join inner %3, %1  on [@date_dim_1::@d_date_sk] = [@catalog_sales_1::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop_memoize"}
    %8 = dbq.fence %6, %7 computes : [@out::@excess_discount_amount({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate sum@catalog_sales::@cs_ext_discount_amt : DECIMAL
      duck.join inner @catalog_sales::@cs_item_sk = @item::@i_item_sk : BOOLEAN
      duck.join inner @catalog_sales::@cs_ext_discount_amt > (SubPlan expr_1) : BOOLEAN
      duck.filter @catalog_sales_1::@cs_item_sk = @item::@i_item_sk : BOOLEAN
      tuples.return
    }
    dbq.result %8 [@out::@excess_discount_amount] => ["excess_discount_amount"] {result_id = 0 : i32, workers = 2}
    return
  }
}
