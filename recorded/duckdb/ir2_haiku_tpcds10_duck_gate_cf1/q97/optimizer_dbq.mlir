module {
  dbq.table @catalog_sales {columns = {cs_bill_customer_sk = INTEGER, cs_item_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_item_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(d_month_seq >= CAST(1204 AS INTEGER)) AND (d_month_seq <= (1204 + 11))"], rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER})}
    %2 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = INTEGER}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(d_month_seq >= CAST(1204 AS INTEGER)) AND (d_month_seq <= (1204 + 11))"], rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim_2::@d_month_seq({type = INTEGER})}
    %4 = dbq.join inner %1, %0  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5759882.0 : f64}
    %5 = dbq.join inner %3, %2  on [@date_dim_2::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2880094.0 : f64}
    %6 = dbq.fence %4, %5 computes : [@out::@customer_sk({type = INTEGER}),@out::@item_sk({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection customer_sk : INTEGER
      duck.projection item_sk : INTEGER
      duck.aggregate @store_sales::@ss_customer_sk : INTEGER
      duck.aggregate @store_sales::@ss_item_sk : INTEGER
      duck.projection customer_sk : INTEGER
      duck.projection item_sk : INTEGER
      duck.aggregate @catalog_sales::@cs_bill_customer_sk : INTEGER
      duck.aggregate @catalog_sales::@cs_item_sk : INTEGER
      duck.projection store_only : HUGEINT
      duck.projection catalog_only : HUGEINT
      duck.projection store_and_catalog : HUGEINT
      duck.aggregate sum(CASE  WHEN (((customer_sk IS NOT NULL) AND (customer_sk IS NULL))) THEN (CAST(1 AS INTEGER)) ELSE CAST(0 AS INTEGER) END) : HUGEINT
      duck.aggregate sum(CASE  WHEN (((customer_sk IS NULL) AND (customer_sk IS NOT NULL))) THEN (CAST(1 AS INTEGER)) ELSE CAST(0 AS INTEGER) END) : HUGEINT
      duck.aggregate sum(CASE  WHEN (((customer_sk IS NOT NULL) AND (customer_sk IS NOT NULL))) THEN (CAST(1 AS INTEGER)) ELSE CAST(0 AS INTEGER) END) : HUGEINT
      duck.comparison_join full (customer_sk = customer_sk) : BOOLEAN
      duck.comparison_join full (item_sk = item_sk) : BOOLEAN
      tuples.return
    }
    dbq.result %6 [@out::@customer_sk,@out::@item_sk] => ["customer_sk", "item_sk"] {result_id = 0 : i32, workers = 8}
    return
  }
}
