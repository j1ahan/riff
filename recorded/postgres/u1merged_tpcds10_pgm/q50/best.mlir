module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @store {columns = {s_city = VARCHAR, s_company_id = INTEGER, s_county = VARCHAR, s_state = VARCHAR, s_store_name = VARCHAR, s_store_sk = INTEGER, s_street_name = VARCHAR, s_street_number = VARCHAR, s_street_type = VARCHAR, s_suite_number = VARCHAR, s_zip = VARCHAR}}
  dbq.table @store_returns {columns = {sr_customer_sk = INTEGER, sr_item_sk = INTEGER, sr_returned_date_sk = INTEGER, sr_ticket_number = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_item_sk = INTEGER, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER, ss_ticket_number = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "index_only", pg_index = "date_dim_pkey", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @d1::@d_date_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_city => @store::@s_city({type = VARCHAR}), s_company_id => @store::@s_company_id({type = INTEGER}), s_county => @store::@s_county({type = VARCHAR}), s_state => @store::@s_state({type = VARCHAR}), s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER}), s_street_name => @store::@s_street_name({type = VARCHAR}), s_street_number => @store::@s_street_number({type = VARCHAR}), s_street_type => @store::@s_street_type({type = VARCHAR}), s_suite_number => @store::@s_suite_number({type = VARCHAR}), s_zip => @store::@s_zip({type = VARCHAR})}
    %4 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "index", pg_index = "store_sales_pkey", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(d_year = 1999) AND (d_moy = 9)"], rows = 30.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @d2::@d_date_sk({type = INTEGER}), d_moy => @d2::@d_moy({type = INTEGER}), d_year => @d2::@d_year({type = INTEGER})}
    %3 = dbq.scan  {rows = 2875438.0 : f64, table_identifier = "store_returns", total_rows = 2875438.0 : f64, pg_access = "seq", pg_indexes = "store_returns_pkey on (sr_item_sk sr_ticket_number)"} strategy = full columns: {sr_customer_sk => @store_returns::@sr_customer_sk({type = INTEGER}), sr_item_sk => @store_returns::@sr_item_sk({type = INTEGER}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk({type = INTEGER}), sr_ticket_number => @store_returns::@sr_ticket_number({type = INTEGER})}
    %5 = dbq.join inner %1, %3  on [@d2::@d_date_sk] = [@store_returns::@sr_returned_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1140.0 : f64, pg_method = "hash"}
    %6 = dbq.join inner %4, %5  on [@store_sales::@ss_customer_sk,@store_sales::@ss_item_sk,@store_sales::@ss_ticket_number] = [@store_returns::@sr_customer_sk,@store_returns::@sr_item_sk,@store_returns::@sr_ticket_number] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %7 = dbq.join inner %2, %6  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %8 = dbq.join inner %0, %7  on [@d1::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {method = "hash", nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %9 = dbq.aggregate %8 [] computes : [@out::@s_store_name({type = VARCHAR}),@out::@s_company_id({type = INTEGER}),@out::@s_street_number({type = VARCHAR}),@out::@s_street_name({type = VARCHAR}),@out::@s_street_type({type = VARCHAR}),@out::@s_suite_number({type = VARCHAR}),@out::@s_city({type = VARCHAR}),@out::@s_county({type = VARCHAR}),@out::@s_state({type = VARCHAR}),@out::@s_zip({type = VARCHAR}),@out::@30_days({type = BIGINT}),@out::@31_60_days({type = BIGINT}),@out::@61_90_days({type = BIGINT}),@out::@91_120_days({type = BIGINT}),@out::@_120_days({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @store::@s_store_name : VARCHAR
      duck.aggregate @store::@s_company_id : INTEGER
      duck.aggregate @store::@s_street_number : VARCHAR
      duck.aggregate @store::@s_street_name : VARCHAR
      duck.aggregate @store::@s_street_type : VARCHAR
      duck.aggregate @store::@s_suite_number : VARCHAR
      duck.aggregate @store::@s_city : VARCHAR
      duck.aggregate @store::@s_county : VARCHAR
      duck.aggregate @store::@s_state : VARCHAR
      duck.aggregate @store::@s_zip : VARCHAR
      duck.aggregate sum(CASE WHEN ((@store_returns::@sr_returned_date_sk - @store_sales::@ss_sold_date_sk) <= 30) THEN 1 ELSE 0 END) : BIGINT
      duck.aggregate sum(CASE WHEN (((@store_returns::@sr_returned_date_sk - @store_sales::@ss_sold_date_sk) > 30) AND ((@store_returns::@sr_returned_date_sk - @store_sales::@ss_sold_date_sk) <= 60)) THEN 1 ELSE 0 END) : BIGINT
      duck.aggregate sum(CASE WHEN (((@store_returns::@sr_returned_date_sk - @store_sales::@ss_sold_date_sk) > 60) AND ((@store_returns::@sr_returned_date_sk - @store_sales::@ss_sold_date_sk) <= 90)) THEN 1 ELSE 0 END) : BIGINT
      duck.aggregate sum(CASE WHEN (((@store_returns::@sr_returned_date_sk - @store_sales::@ss_sold_date_sk) > 90) AND ((@store_returns::@sr_returned_date_sk - @store_sales::@ss_sold_date_sk) <= 120)) THEN 1 ELSE 0 END) : BIGINT
      duck.aggregate sum(CASE WHEN ((@store_returns::@sr_returned_date_sk - @store_sales::@ss_sold_date_sk) > 120) THEN 1 ELSE 0 END) : BIGINT
      tuples.return
    }
    dbq.result %9 [@out::@s_store_name,@out::@s_company_id,@out::@s_street_number,@out::@s_street_name,@out::@s_street_type,@out::@s_suite_number,@out::@s_city,@out::@s_county,@out::@s_state,@out::@s_zip,@out::@30_days,@out::@31_60_days,@out::@61_90_days,@out::@91_120_days,@out::@_120_days] => ["s_store_name", "s_company_id", "s_street_number", "s_street_name", "s_street_type", "s_suite_number", "s_city", "s_county", "s_state", "s_zip", "30_days", "31_60_days", "61_90_days", "91_120_days", "_120_days"] {result_id = 0 : i32, workers = 2}
    return
  }
}
