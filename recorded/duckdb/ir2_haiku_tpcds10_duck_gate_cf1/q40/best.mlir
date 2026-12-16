module {
  dbq.table @catalog_returns {columns = {cr_item_sk = INTEGER, cr_order_number = INTEGER, cr_refunded_cash = DECIMAL(7,2)}}
  dbq.table @catalog_sales {columns = {cs_item_sk = INTEGER, cs_order_number = INTEGER, cs_sales_price = DECIMAL(7,2), cs_sold_date_sk = INTEGER, cs_warehouse_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @item {columns = {i_current_price = DECIMAL(7,2), i_item_id = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @warehouse {columns = {w_state = VARCHAR, w_warehouse_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_order_number => @catalog_sales::@cs_order_number({type = INTEGER}), cs_sales_price => @catalog_sales::@cs_sales_price({type = DECIMAL(7,2)}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER}), cs_warehouse_sk => @catalog_sales::@cs_warehouse_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 1439749.0 : f64, table_identifier = "catalog_returns", total_rows = 1439749.0 : f64} strategy = full columns: {cr_item_sk => @catalog_returns::@cr_item_sk({type = INTEGER}), cr_order_number => @catalog_returns::@cr_order_number({type = INTEGER}), cr_refunded_cash => @catalog_returns::@cr_refunded_cash({type = DECIMAL(7,2)})}
    %2 = dbq.scan  {rows = 10.0 : f64, table_identifier = "warehouse", total_rows = 10.0 : f64} strategy = full columns: {w_state => @warehouse::@w_state({type = VARCHAR}), w_warehouse_sk => @warehouse::@w_warehouse_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_current_price => @item::@i_current_price({type = DECIMAL(7,2)}), i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %5 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join left (@catalog_sales::@cs_order_number = @catalog_returns::@cr_order_number) : BOOLEAN
      duck.comparison_join left (@catalog_sales::@cs_item_sk = @catalog_returns::@cr_item_sk) : BOOLEAN
      tuples.return
    }
    %6 = dbq.fence %5, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %7 = dbq.fence %6, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %8 = dbq.fence %7, %4 computes : [@out::@w_state({type = VARCHAR}),@out::@i_item_id({type = VARCHAR}),@out::@sales_before({type = DECIMAL(38,2)}),@out::@sales_after({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection w_state : VARCHAR
      duck.projection i_item_id : VARCHAR
      duck.projection sales_before : DECIMAL(38,2)
      duck.projection sales_after : DECIMAL(38,2)
      duck.aggregate @warehouse::@w_state : VARCHAR
      duck.aggregate @item::@i_item_id : VARCHAR
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_date < CAST('1999-04-25' AS DATE))) THEN ((CAST(@catalog_sales::@cs_sales_price AS DECIMAL(13,2)) - COALESCE(CAST(@catalog_returns::@cr_refunded_cash AS DECIMAL(12,2)), CAST(0 AS DECIMAL(12,2))))) ELSE CAST(0 AS DECIMAL(13,2)) END) : DECIMAL(38,2)
      duck.aggregate sum(CASE  WHEN ((@date_dim::@d_date >= CAST('1999-04-25' AS DATE))) THEN ((CAST(@catalog_sales::@cs_sales_price AS DECIMAL(13,2)) - COALESCE(CAST(@catalog_returns::@cr_refunded_cash AS DECIMAL(12,2)), CAST(0 AS DECIMAL(12,2))))) ELSE CAST(0 AS DECIMAL(13,2)) END) : DECIMAL(38,2)
      duck.filter (@item::@i_current_price >= CAST(0.99 AS DECIMAL(7,2))) : BOOLEAN
      duck.filter (@item::@i_item_sk = @catalog_sales::@cs_item_sk) : BOOLEAN
      duck.filter (@catalog_sales::@cs_warehouse_sk = @warehouse::@w_warehouse_sk) : BOOLEAN
      duck.filter (@catalog_sales::@cs_sold_date_sk = @date_dim::@d_date_sk) : BOOLEAN
      duck.filter (CAST(@date_dim::@d_date AS TIMESTAMP) BETWEEN ('1999-04-25'::DATE - '30 days'::INTERVAL) AND ('1999-04-25'::DATE + '30 days'::INTERVAL)) : BOOLEAN
      duck.filter (@item::@i_current_price <= CAST(1.49 AS DECIMAL(7,2))) : BOOLEAN
      tuples.return
    }
    dbq.result %8 [@out::@w_state,@out::@i_item_id,@out::@sales_before,@out::@sales_after] => ["w_state", "i_item_id", "sales_before", "sales_after"] {result_id = 0 : i32, workers = 8}
    return
  }
}
