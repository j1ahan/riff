module {
  dbq.table @catalog_returns {columns = {cr_item_sk = INTEGER, cr_order_number = INTEGER, cr_refunded_cash = DECIMAL}}
  dbq.table @catalog_sales {columns = {cs_item_sk = INTEGER, cs_order_number = INTEGER, cs_sales_price = DECIMAL, cs_sold_date_sk = INTEGER, cs_warehouse_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @item {columns = {i_current_price = DECIMAL, i_item_id = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @warehouse {columns = {w_state = VARCHAR, w_warehouse_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {table_identifier = "catalog_returns", total_rows = 1439749.0 : f64} strategy = full columns: {cr_item_sk => @catalog_returns::@cr_item_sk({type = INTEGER}), cr_order_number => @catalog_returns::@cr_order_number({type = INTEGER}), cr_refunded_cash => @catalog_returns::@cr_refunded_cash({type = DECIMAL})}
    %1 = dbq.scan  {table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_order_number => @catalog_sales::@cs_order_number({type = INTEGER}), cs_sales_price => @catalog_sales::@cs_sales_price({type = DECIMAL}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER}), cs_warehouse_sk => @catalog_sales::@cs_warehouse_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(d_date >= Date32('1999-03-26')) AND (d_date <= Date32('1999-05-25'))"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(i_current_price >= Decimal128(Some(99),7,2)) AND (i_current_price <= Decimal128(Some(149),7,2))"], rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_current_price => @item::@i_current_price({type = DECIMAL}), i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 10.0 : f64, table_identifier = "warehouse", total_rows = 10.0 : f64} strategy = full columns: {w_state => @warehouse::@w_state({type = VARCHAR}), w_warehouse_sk => @warehouse::@w_warehouse_sk({type = INTEGER})}
    %5 = dbq.fence %1, %0 computes : [@t5::@c0({type = INTEGER}),@t5::@c1({type = INTEGER}),@t5::@c2({type = INTEGER}),@t5::@c3({type = INTEGER}),@t5::@c4({type = DECIMAL}),@t5::@c5({type = INTEGER}),@t5::@c6({type = INTEGER}),@t5::@c7({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join left Left Join: catalog_sales.cs_order_number = catalog_returns.cr_order_number, catalog_sales.cs_item_sk = catalog_returns.cr_item_sk : VARCHAR
      tuples.return
    } attributes {rows = 203276481.0 : f64}
    %6 = dbq.join inner %4, %5  on [@warehouse::@w_warehouse_sk] = [@t5::@c1] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 203276481.0 : f64}
    %7 = dbq.join inner %3, %6  on [@item::@i_item_sk] = [@t5::@c2] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 40655296.0 : f64}
    %8 = dbq.join inner %2, %7  on [@date_dim::@d_date_sk] = [@t5::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 40655296.0 : f64}
    %9 = dbq.aggregate %8 [] computes : [@out::@w_state({type = VARCHAR}),@out::@i_item_id({type = VARCHAR}),@out::@sales_before({type = DECIMAL}),@out::@sales_after({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: warehouse.w_state ASC NULLS LAST, item.i_item_id ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection warehouse.w_state : VARCHAR
      duck.projection item.i_item_id : VARCHAR
      duck.projection sum(CASE WHEN date_dim.d_date < Utf8('1999-04-25') THEN catalog_sales.cs_sales_price - coalesce(catalog_returns.cr_refunded_cash,Int64(0)) ELSE Int64(0) END) AS sales_before : DECIMAL
      duck.projection sum(CASE WHEN date_dim.d_date >= Utf8('1999-04-25') THEN catalog_sales.cs_sales_price - coalesce(catalog_returns.cr_refunded_cash,Int64(0)) ELSE Int64(0) END) AS sales_after : DECIMAL
      duck.aggregate @warehouse::@w_state : VARCHAR
      duck.aggregate @item::@i_item_id : VARCHAR
      duck.aggregate sum(CASE WHEN __common_expr_1 < Date32('1999-04-25') THEN @t5::@c4 - coalesce(CAST(@t5::@c7 AS Decimal128(22, 2)), Decimal128(Some(0),22,2)) ELSE Decimal128(Some(0),23,2) END) AS sum(CASE WHEN date_dim.d_date < Utf8('1999-04-25') THEN catalog_sales.cs_sales_price - coalesce(catalog_returns.cr_refunded_cash,Int64(0)) ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(CASE WHEN __common_expr_1 >= Date32('1999-04-25') THEN @t5::@c4 - coalesce(CAST(@t5::@c7 AS Decimal128(22, 2)), Decimal128(Some(0),22,2)) ELSE Decimal128(Some(0),23,2) END) AS sum(CASE WHEN date_dim.d_date >= Utf8('1999-04-25') THEN catalog_sales.cs_sales_price - coalesce(catalog_returns.cr_refunded_cash,Int64(0)) ELSE Int64(0) END) : DECIMAL
      duck.projection CAST(@date_dim::@d_date AS Date32) AS __common_expr_1 : DATE
      duck.projection @t5::@c4 : DECIMAL
      duck.projection @t5::@c7 : DECIMAL
      duck.projection @warehouse::@w_state : VARCHAR
      duck.projection @item::@i_item_id : VARCHAR
      tuples.return
    }
    dbq.result %9 [@out::@w_state,@out::@i_item_id,@out::@sales_before,@out::@sales_after] => ["w_state", "i_item_id", "sales_before", "sales_after"] {result_id = 0 : i32, workers = 8}
    return
  }
}
