module {
  dbq.table @reason {columns = {r_reason_desc = VARCHAR, r_reason_sk = INTEGER}}
  dbq.table @store_returns {columns = {sr_item_sk = INTEGER, sr_reason_sk = INTEGER, sr_return_quantity = INTEGER, sr_ticket_number = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_item_sk = INTEGER, ss_quantity = INTEGER, ss_sales_price = DECIMAL, ss_ticket_number = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["r_reason_desc = Utf8('reason 47')"], rows = 15.0 : f64, table_identifier = "reason", total_rows = 75.0 : f64} strategy = full columns: {r_reason_desc => @reason::@r_reason_desc({type = VARCHAR}), r_reason_sk => @reason::@r_reason_sk({type = INTEGER})}
    %1 = dbq.scan  {table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_item_sk => @store_returns::@sr_item_sk({type = INTEGER}), sr_reason_sk => @store_returns::@sr_reason_sk({type = INTEGER}), sr_return_quantity => @store_returns::@sr_return_quantity({type = INTEGER}), sr_ticket_number => @store_returns::@sr_ticket_number({type = INTEGER})}
    %2 = dbq.scan  {table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %3 = dbq.fence %2, %1 computes : [@t3::@c0({type = INTEGER}),@t3::@c1({type = INTEGER}),@t3::@c2({type = INTEGER}),@t3::@c3({type = INTEGER}),@t3::@c4({type = DECIMAL}),@t3::@c5({type = INTEGER}),@t3::@c6({type = INTEGER}),@t3::@c7({type = INTEGER}),@t3::@c8({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join left Left Join: store_sales.ss_item_sk = store_returns.sr_item_sk, store_sales.ss_ticket_number = store_returns.sr_ticket_number : VARCHAR
      tuples.return
    } attributes {rows = 34506371.0 : f64}
    %4 = dbq.join inner %0, %3  on [@reason::@r_reason_sk] = [@t3::@c6] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6901274.0 : f64}
    %5 = dbq.aggregate %4 [] computes : [@out::@ss_customer_sk({type = INTEGER}),@out::@sumsales({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: sumsales ASC NULLS LAST, t.ss_customer_sk ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection t.ss_customer_sk : INTEGER
      duck.projection sum(t.act_sales) AS sumsales : DECIMAL
      duck.aggregate @t3::@c1 : INTEGER
      duck.aggregate sum(t.act_sales) : DECIMAL
      duck.subqueryalias SubqueryAlias: t : VARCHAR
      duck.projection @t3::@c1 : INTEGER
      duck.projection CASE WHEN @t3::@c8 IS NOT NULL THEN CAST(@t3::@c3 - @t3::@c8 AS Decimal128(10, 0)) * @t3::@c4 ELSE CAST(@t3::@c3 AS Decimal128(10, 0)) * @t3::@c4 END AS act_sales : DECIMAL
      tuples.return
    }
    dbq.result %5 [@out::@ss_customer_sk,@out::@sumsales] => ["ss_customer_sk", "sumsales"] {result_id = 0 : i32, workers = 8}
    return
  }
}
