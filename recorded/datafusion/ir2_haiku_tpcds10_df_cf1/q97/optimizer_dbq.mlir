module {
  dbq.table @catalog_sales {columns = {cs_bill_customer_sk = INTEGER, cs_item_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_item_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = INTEGER}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(d_month_seq >= Int32(1204)) AND (d_month_seq <= Int32(1215))"], rows = 366.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(d_month_seq >= Int32(1204)) AND (d_month_seq <= Int32(1215))"], rows = 366.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim_2::@d_month_seq({type = INTEGER})}
    %3 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %4 = dbq.join inner %1, %3  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5769656.0 : f64}
    %5 = dbq.fence %4 computes : [@t5::@c0({type = INTEGER}),@t5::@c1({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: ssci : VARCHAR
      duck.projection store_sales.ss_customer_sk AS customer_sk : INTEGER
      duck.projection store_sales.ss_item_sk AS item_sk : INTEGER
      duck.aggregate @store_sales::@ss_customer_sk : INTEGER
      duck.aggregate @store_sales::@ss_item_sk : INTEGER
      duck.projection @store_sales::@ss_item_sk : INTEGER
      duck.projection @store_sales::@ss_customer_sk : INTEGER
      tuples.return
    }
    %6 = dbq.join inner %2, %0  on [@date_dim_2::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2866156.0 : f64}
    %7 = dbq.fence %6 computes : [@t4::@c0({type = INTEGER}),@t4::@c1({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: csci : VARCHAR
      duck.projection catalog_sales.cs_bill_customer_sk AS customer_sk : INTEGER
      duck.projection catalog_sales.cs_item_sk AS item_sk : INTEGER
      duck.aggregate @catalog_sales::@cs_bill_customer_sk : INTEGER
      duck.aggregate @catalog_sales::@cs_item_sk : INTEGER
      duck.projection @catalog_sales::@cs_bill_customer_sk : INTEGER
      duck.projection @catalog_sales::@cs_item_sk : INTEGER
      tuples.return
    }
    %8 = dbq.fence %5, %7 computes : [@out::@store_only({type = BIGINT}),@out::@catalog_only({type = BIGINT}),@out::@store_and_catalog({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection sum(CASE WHEN ssci.customer_sk IS NOT NULL AND csci.customer_sk IS NULL THEN Int64(1) ELSE Int64(0) END) AS store_only : BIGINT
      duck.projection sum(CASE WHEN ssci.customer_sk IS NULL AND csci.customer_sk IS NOT NULL THEN Int64(1) ELSE Int64(0) END) AS catalog_only : BIGINT
      duck.projection sum(CASE WHEN ssci.customer_sk IS NOT NULL AND csci.customer_sk IS NOT NULL THEN Int64(1) ELSE Int64(0) END) AS store_and_catalog : BIGINT
      duck.limit Limit: skip=0, fetch=100 : VARCHAR
      duck.aggregate sum(CASE WHEN __common_expr_1 AS ssci.customer_sk IS NOT NULL AND @t4::@c0 IS NULL THEN Int64(1) ELSE Int64(0) END) : BIGINT
      duck.aggregate sum(CASE WHEN @t5::@c0 IS NULL AND @t4::@c0 IS NOT NULL THEN Int64(1) ELSE Int64(0) END) : BIGINT
      duck.aggregate sum(CASE WHEN __common_expr_1 AS ssci.customer_sk IS NOT NULL AND @t4::@c0 IS NOT NULL THEN Int64(1) ELSE Int64(0) END) : BIGINT
      duck.projection @t5::@c0 IS NOT NULL AS __common_expr_1 : BOOLEAN
      duck.projection @t5::@c0 : INTEGER
      duck.projection @t4::@c0 : INTEGER
      duck.join full Full Join: ssci.customer_sk = csci.customer_sk, ssci.item_sk = csci.item_sk : VARCHAR
      tuples.return
    }
    dbq.result %8 [@out::@store_only,@out::@catalog_only,@out::@store_and_catalog] => ["store_only", "catalog_only", "store_and_catalog"] {result_id = 0 : i32, workers = 8}
    return
  }
}
