module {
  dbq.table @catalog_sales {columns = {cs_bill_customer_sk = INTEGER, cs_item_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_item_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "seq", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = INTEGER}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(d_month_seq >= 1204) AND (d_month_seq <= 1215)"], rows = 363.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(d_month_seq >= 1204) AND (d_month_seq <= 1215)"], rows = 363.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim_1::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim_1::@d_month_seq({type = INTEGER})}
    %3 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %4 = dbq.join inner %1, %3  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 136906.0 : f64, pg_method = "hash"}
    %5 = dbq.join inner %2, %0  on [@date_dim_1::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 71220.0 : f64, pg_method = "hash"}
    %6 = dbq.fence %4, %5 computes : [@out::@store_only({type = BIGINT}),@out::@catalog_only({type = BIGINT}),@out::@store_and_catalog({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate sum(CASE WHEN ((@store_sales::@ss_customer_sk IS NOT NULL) AND (@catalog_sales::@cs_bill_customer_sk IS NULL)) THEN 1 ELSE 0 END) : BIGINT
      duck.aggregate sum(CASE WHEN ((@store_sales::@ss_customer_sk IS NULL) AND (@catalog_sales::@cs_bill_customer_sk IS NOT NULL)) THEN 1 ELSE 0 END) : BIGINT
      duck.aggregate sum(CASE WHEN ((@store_sales::@ss_customer_sk IS NOT NULL) AND (@catalog_sales::@cs_bill_customer_sk IS NOT NULL)) THEN 1 ELSE 0 END) : BIGINT
      duck.join full @store_sales::@ss_customer_sk = @catalog_sales::@cs_bill_customer_sk : BOOLEAN
      duck.join full @store_sales::@ss_item_sk = @catalog_sales::@cs_item_sk : BOOLEAN
      tuples.return
    }
    dbq.result %6 [@out::@store_only,@out::@catalog_only,@out::@store_and_catalog] => ["store_only", "catalog_only", "store_and_catalog"] {result_id = 0 : i32, workers = 2}
    return
  }
}
