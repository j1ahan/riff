module {
  dbq.table @reason {columns = {r_reason_desc = VARCHAR, r_reason_sk = INTEGER}}
  dbq.table @store_returns {columns = {sr_item_sk = INTEGER, sr_reason_sk = INTEGER, sr_return_quantity = INTEGER, sr_ticket_number = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_item_sk = INTEGER, ss_quantity = INTEGER, ss_sales_price = DECIMAL(7,2), ss_ticket_number = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL(7,2)}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %1 = dbq.scan  {rows = 2875432.0 : f64, table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_item_sk => @store_returns::@sr_item_sk({type = INTEGER}), sr_reason_sk => @store_returns::@sr_reason_sk({type = INTEGER}), sr_return_quantity => @store_returns::@sr_return_quantity({type = INTEGER}), sr_ticket_number => @store_returns::@sr_ticket_number({type = INTEGER})}
    %2 = dbq.scan  {rows = 1.0 : f64, table_identifier = "reason", total_rows = 75.0 : f64} strategy = full columns: {r_reason_desc => @reason::@r_reason_desc({type = VARCHAR}), r_reason_sk => @reason::@r_reason_sk({type = INTEGER})}
    %3 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join left (@store_sales::@ss_item_sk = @store_returns::@sr_item_sk) : BOOLEAN
      duck.comparison_join left (@store_sales::@ss_ticket_number = @store_returns::@sr_ticket_number) : BOOLEAN
      tuples.return
    }
    %4 = dbq.fence %3, %2 computes : [@out::@ss_customer_sk({type = INTEGER}),@out::@sumsales({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection ss_customer_sk : INTEGER
      duck.projection sumsales : DECIMAL(38,2)
      duck.aggregate ss_customer_sk : INTEGER
      duck.aggregate sum(act_sales) : DECIMAL(38,2)
      duck.projection @store_sales::@ss_item_sk : INTEGER
      duck.projection @store_sales::@ss_ticket_number : INTEGER
      duck.projection @store_sales::@ss_customer_sk : INTEGER
      duck.projection CASE  WHEN ((@store_returns::@sr_return_quantity IS NOT NULL)) THEN ((CAST((@store_sales::@ss_quantity - @store_returns::@sr_return_quantity) AS DECIMAL(17,0)) * CAST(@store_sales::@ss_sales_price AS DECIMAL(17,2)))) ELSE (CAST(@store_sales::@ss_quantity AS DECIMAL(17,0)) * CAST(@store_sales::@ss_sales_price AS DECIMAL(17,2))) END : DECIMAL(17,2)
      duck.filter (@store_returns::@sr_reason_sk = @reason::@r_reason_sk) : BOOLEAN
      duck.filter (@reason::@r_reason_desc = CAST('reason 47' AS VARCHAR)) : BOOLEAN
      tuples.return
    }
    dbq.result %4 [@out::@ss_customer_sk,@out::@sumsales] => ["ss_customer_sk", "sumsales"] {result_id = 0 : i32, workers = 8}
    return
  }
}
