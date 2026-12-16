module {
  dbq.table @reason {columns = {r_reason_desc = VARCHAR, r_reason_sk = INTEGER}}
  dbq.table @store_returns {columns = {sr_item_sk = INTEGER, sr_reason_sk = INTEGER, sr_return_quantity = INTEGER, sr_ticket_number = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_item_sk = INTEGER, ss_quantity = INTEGER, ss_sales_price = DECIMAL, ss_ticket_number = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["r_reason_desc = 'reason 47'"], rows = 1.0 : f64, table_identifier = "reason", total_rows = 75.0 : f64, pg_access = "seq", pg_indexes = "reason_pkey on (r_reason_sk)"} strategy = full columns: {r_reason_desc => @reason::@r_reason_desc({type = VARCHAR}), r_reason_sk => @reason::@r_reason_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 2875438.0 : f64, table_identifier = "store_returns", total_rows = 2875438.0 : f64, pg_access = "seq", pg_indexes = "store_returns_pkey on (sr_item_sk sr_ticket_number)"} strategy = full columns: {sr_item_sk => @store_returns::@sr_item_sk({type = INTEGER}), sr_reason_sk => @store_returns::@sr_reason_sk({type = INTEGER}), sr_return_quantity => @store_returns::@sr_return_quantity({type = INTEGER}), sr_ticket_number => @store_returns::@sr_ticket_number({type = INTEGER})}
    %2 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "index", pg_index = "store_sales_pkey", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %3 = dbq.join inner %0, %1  on [@reason::@r_reason_sk] = [@store_returns::@sr_reason_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 36988.0 : f64, pg_method = "hash"}
    %4 = dbq.join inner %2, %3  on [@store_sales::@ss_item_sk,@store_sales::@ss_ticket_number] = [@store_returns::@sr_item_sk,@store_returns::@sr_ticket_number] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 11.0 : f64, pg_method = "nested_loop"}
    %5 = dbq.aggregate %4 [] computes : [@out::@ss_customer_sk({type = INTEGER}),@out::@sumsales({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @store_sales::@ss_customer_sk : INTEGER
      duck.aggregate sum(CASE WHEN (@store_returns::@sr_return_quantity IS NOT NULL) THEN (((@store_sales::@ss_quantity - @store_returns::@sr_return_quantity)) * @store_sales::@ss_sales_price) ELSE (@store_sales::@ss_quantity * @store_sales::@ss_sales_price) END) : DECIMAL
      tuples.return
    }
    dbq.result %5 [@out::@ss_customer_sk,@out::@sumsales] => ["ss_customer_sk", "sumsales"] {result_id = 0 : i32, workers = 2}
    return
  }
}
