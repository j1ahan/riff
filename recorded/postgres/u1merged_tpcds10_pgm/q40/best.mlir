module {
  dbq.table @catalog_returns {columns = {cr_item_sk = INTEGER, cr_order_number = INTEGER, cr_refunded_cash = DECIMAL}}
  dbq.table @catalog_sales {columns = {cs_item_sk = INTEGER, cs_order_number = INTEGER, cs_sales_price = DECIMAL, cs_sold_date_sk = INTEGER, cs_warehouse_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @item {columns = {i_current_price = DECIMAL, i_item_id = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @warehouse {columns = {w_state = VARCHAR, w_warehouse_sk = INTEGER}}
  func.func @main() {
    %4 = dbq.scan  {rows = 10.0 : f64, table_identifier = "warehouse", total_rows = 10.0 : f64, pg_access = "seq", pg_indexes = "warehouse_pkey on (w_warehouse_sk)"} strategy = full columns: {w_state => @warehouse::@w_state({type = VARCHAR}), w_warehouse_sk => @warehouse::@w_warehouse_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(i_current_price >= 0.99) AND (i_current_price <= 1.49)"], rows = 6777.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_current_price => @item::@i_current_price({type = DECIMAL}), i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(d_date >= '1999-03-26 00:00:00' without time zone) AND (d_date <= '1999-05-25 00:00:00' without time zone)"], rows = 59.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "seq", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_order_number => @catalog_sales::@cs_order_number({type = INTEGER}), cs_sales_price => @catalog_sales::@cs_sales_price({type = DECIMAL}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER}), cs_warehouse_sk => @catalog_sales::@cs_warehouse_sk({type = INTEGER})}
    %5 = dbq.join inner %2, %1  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 11576.0 : f64, pg_method = "hash"}
    %6 = dbq.join inner %3, %5  on [@item::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {method = "hash", nulls_equal = [0 : i8], rows = 769.0 : f64, pg_method = "nested_loop"}
    %7 = dbq.join inner %4, %6  on [@warehouse::@w_warehouse_sk] = [@catalog_sales::@cs_warehouse_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 765.0 : f64, pg_method = "nested_loop_materialize"}
    %0 = dbq.scan  {rows = 1439749.0 : f64, table_identifier = "catalog_returns", total_rows = 1439749.0 : f64, pg_access = "index", pg_index = "catalog_returns_pkey", pg_indexes = "catalog_returns_pkey on (cr_item_sk cr_order_number)"} strategy = full columns: {cr_item_sk => @catalog_returns::@cr_item_sk({type = INTEGER}), cr_order_number => @catalog_returns::@cr_order_number({type = INTEGER}), cr_refunded_cash => @catalog_returns::@cr_refunded_cash({type = DECIMAL})}
    %8 = dbq.fence %7, %0 computes : [@out::@w_state({type = VARCHAR}),@out::@i_item_id({type = VARCHAR}),@out::@sales_before({type = DECIMAL}),@out::@sales_after({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @warehouse::@w_state : VARCHAR
      duck.aggregate @item::@i_item_id : VARCHAR
      duck.aggregate sum(CASE WHEN (@date_dim::@d_date < '1999-04-25') THEN (@catalog_sales::@cs_sales_price - COALESCE(@catalog_returns::@cr_refunded_cash, '0')) ELSE '0' END) : DECIMAL
      duck.aggregate sum(CASE WHEN (@date_dim::@d_date >= '1999-04-25') THEN (@catalog_sales::@cs_sales_price - COALESCE(@catalog_returns::@cr_refunded_cash, '0')) ELSE '0' END) : DECIMAL
      duck.join left @catalog_sales::@cs_item_sk = @catalog_returns::@cr_item_sk : BOOLEAN
      duck.join left @catalog_sales::@cs_order_number = @catalog_returns::@cr_order_number : BOOLEAN
      tuples.return
    } attributes {pg_method = "nested_loop", pg_build = "right"}
    dbq.result %8 [@out::@w_state,@out::@i_item_id,@out::@sales_before,@out::@sales_after] => ["w_state", "i_item_id", "sales_before", "sales_after"] {result_id = 0 : i32, workers = 2}
    return
  }
}
