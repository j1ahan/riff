module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @store {columns = {s_city = VARCHAR, s_company_id = INTEGER, s_county = VARCHAR, s_state = VARCHAR, s_store_name = VARCHAR, s_store_sk = INTEGER, s_street_name = VARCHAR, s_street_number = VARCHAR, s_street_type = VARCHAR, s_suite_number = VARCHAR, s_zip = VARCHAR}}
  dbq.table @store_returns {columns = {sr_customer_sk = INTEGER, sr_item_sk = INTEGER, sr_returned_date_sk = INTEGER, sr_ticket_number = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_item_sk = INTEGER, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER, ss_ticket_number = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %1 = dbq.scan  {rows = 2875432.0 : f64, table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_customer_sk => @store_returns::@sr_customer_sk({type = INTEGER}), sr_item_sk => @store_returns::@sr_item_sk({type = INTEGER}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk({type = INTEGER}), sr_ticket_number => @store_returns::@sr_ticket_number({type = INTEGER})}
    %2 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_city => @store::@s_city({type = VARCHAR}), s_company_id => @store::@s_company_id({type = INTEGER}), s_county => @store::@s_county({type = VARCHAR}), s_state => @store::@s_state({type = VARCHAR}), s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER}), s_street_name => @store::@s_street_name({type = VARCHAR}), s_street_number => @store::@s_street_number({type = VARCHAR}), s_street_type => @store::@s_street_type({type = VARCHAR}), s_suite_number => @store::@s_suite_number({type = VARCHAR}), s_zip => @store::@s_zip({type = VARCHAR})}
    %3 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d1::@d_date_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d2::@d_date_sk({type = INTEGER}), d_moy => @d2::@d_moy({type = INTEGER}), d_year => @d2::@d_year({type = INTEGER})}
    %5 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %6 = dbq.fence %5, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %7 = dbq.fence %6, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %8 = dbq.fence %7, %4 computes : [@out::@s_store_name({type = VARCHAR}),@out::@s_company_id({type = INTEGER}),@out::@s_street_number({type = VARCHAR}),@out::@s_street_name({type = VARCHAR}),@out::@s_street_type({type = VARCHAR}),@out::@s_suite_number({type = VARCHAR}),@out::@s_city({type = VARCHAR}),@out::@s_county({type = VARCHAR}),@out::@s_state({type = VARCHAR}),@out::@s_zip({type = VARCHAR}),@out::@30_days({type = HUGEINT}),@out::@31_60_days({type = HUGEINT}),@out::@61_90_days({type = HUGEINT}),@out::@91_120_days({type = HUGEINT}),@out::@_120_days({type = HUGEINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection s_store_name : VARCHAR
      duck.projection s_company_id : INTEGER
      duck.projection s_street_number : VARCHAR
      duck.projection s_street_name : VARCHAR
      duck.projection s_street_type : VARCHAR
      duck.projection s_suite_number : VARCHAR
      duck.projection s_city : VARCHAR
      duck.projection s_county : VARCHAR
      duck.projection s_state : VARCHAR
      duck.projection s_zip : VARCHAR
      duck.projection 30 days : HUGEINT
      duck.projection 31-60 days : HUGEINT
      duck.projection 61-90 days : HUGEINT
      duck.projection 91-120 days : HUGEINT
      duck.projection >120 days : HUGEINT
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
      duck.aggregate sum(CASE  WHEN (((@store_returns::@sr_returned_date_sk - @store_sales::@ss_sold_date_sk) <= CAST(30 AS INTEGER))) THEN (CAST(1 AS INTEGER)) ELSE CAST(0 AS INTEGER) END) : HUGEINT
      duck.aggregate sum(CASE  WHEN ((((@store_returns::@sr_returned_date_sk - @store_sales::@ss_sold_date_sk) > CAST(30 AS INTEGER)) AND ((@store_returns::@sr_returned_date_sk - @store_sales::@ss_sold_date_sk) <= CAST(60 AS INTEGER)))) THEN (CAST(1 AS INTEGER)) ELSE CAST(0 AS INTEGER) END) : HUGEINT
      duck.aggregate sum(CASE  WHEN ((((@store_returns::@sr_returned_date_sk - @store_sales::@ss_sold_date_sk) > CAST(60 AS INTEGER)) AND ((@store_returns::@sr_returned_date_sk - @store_sales::@ss_sold_date_sk) <= CAST(90 AS INTEGER)))) THEN (CAST(1 AS INTEGER)) ELSE CAST(0 AS INTEGER) END) : HUGEINT
      duck.aggregate sum(CASE  WHEN ((((@store_returns::@sr_returned_date_sk - @store_sales::@ss_sold_date_sk) > CAST(90 AS INTEGER)) AND ((@store_returns::@sr_returned_date_sk - @store_sales::@ss_sold_date_sk) <= CAST(120 AS INTEGER)))) THEN (CAST(1 AS INTEGER)) ELSE CAST(0 AS INTEGER) END) : HUGEINT
      duck.aggregate sum(CASE  WHEN (((@store_returns::@sr_returned_date_sk - @store_sales::@ss_sold_date_sk) > CAST(120 AS INTEGER))) THEN (CAST(1 AS INTEGER)) ELSE CAST(0 AS INTEGER) END) : HUGEINT
      duck.filter (@d2::@d_year = CAST(1999 AS INTEGER)) : BOOLEAN
      duck.filter (@d2::@d_moy = CAST(9 AS INTEGER)) : BOOLEAN
      duck.filter (@store_sales::@ss_ticket_number = @store_returns::@sr_ticket_number) : BOOLEAN
      duck.filter (@store_sales::@ss_item_sk = @store_returns::@sr_item_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_sold_date_sk = @d1::@d_date_sk) : BOOLEAN
      duck.filter (@store_returns::@sr_returned_date_sk = @d2::@d_date_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_customer_sk = @store_returns::@sr_customer_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_store_sk = @store::@s_store_sk) : BOOLEAN
      tuples.return
    }
    dbq.result %8 [@out::@s_store_name,@out::@s_company_id,@out::@s_street_number,@out::@s_street_name,@out::@s_street_type,@out::@s_suite_number,@out::@s_city,@out::@s_county,@out::@s_state,@out::@s_zip,@out::@30_days,@out::@31_60_days,@out::@61_90_days,@out::@91_120_days,@out::@_120_days] => ["s_store_name", "s_company_id", "s_street_number", "s_street_name", "s_street_type", "s_suite_number", "s_city", "s_county", "s_state", "s_zip", "30_days", "31_60_days", "61_90_days", "91_120_days", "_120_days"] {result_id = 0 : i32, workers = 8}
    return
  }
}
