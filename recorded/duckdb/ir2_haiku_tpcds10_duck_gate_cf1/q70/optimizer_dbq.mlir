module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER}}
  dbq.table @store {columns = {s_county = VARCHAR, s_state = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_net_profit = DECIMAL(7,2), ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_net_profit => @store_sales::@ss_net_profit({type = DECIMAL(7,2)}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d1::@d_date_sk({type = INTEGER}), d_month_seq => @d1::@d_month_seq({type = INTEGER})}
    %2 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_county => @store::@s_county({type = VARCHAR}), s_state => @store::@s_state({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %3 = dbq.scan  {table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_net_profit => @store_sales_2::@ss_net_profit({type = DECIMAL(7,2)}), ss_sold_date_sk => @store_sales_2::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales_2::@ss_store_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_state => @store_2::@s_state({type = VARCHAR}), s_store_sk => @store_2::@s_store_sk({type = INTEGER})}
    %5 = dbq.scan  {table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER})}
    %6 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %7 = dbq.fence %6, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %8 = dbq.fence %3, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %9 = dbq.fence %8, %5 computes : [@t18::@c0({type = VARCHAR}),@t12::@c0({type = VARCHAR}),@t12::@c1({type = BIGINT}),@t16::@c0({type = BIGINT}),@t13::@c0({type = VARCHAR}),@t14::@c0({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection s_state : VARCHAR
      duck.filter (ranking <= CAST(5 AS BIGINT)) : BOOLEAN
      duck.projection s_state : VARCHAR
      duck.projection ranking : BIGINT
      duck.window rank() OVER (PARTITION BY s_state ORDER BY sum(ss_net_profit) DESC NULLS LAST) : BIGINT
      duck.aggregate @store_2::@s_state : VARCHAR
      duck.aggregate sum(@store_sales_2::@ss_net_profit) : DECIMAL(38,2)
      duck.filter (@date_dim::@d_month_seq >= CAST(1224 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim::@d_date_sk = @store_sales_2::@ss_sold_date_sk) : BOOLEAN
      duck.filter (@store_2::@s_store_sk = @store_sales_2::@ss_store_sk) : BOOLEAN
      duck.filter (@date_dim::@d_month_seq <= (1224 + 11)) : BOOLEAN
      tuples.return
    }
    %10 = dbq.fence %7, %9 computes : [@out::@__3_0_({type = DECIMAL(38,2)}),@out::@__3_1_({type = VARCHAR}),@out::@__3_2_({type = VARCHAR}),@out::@__3_3_({type = BIGINT}),@out::@__3_4_({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection #[3.0] : DECIMAL(38,2)
      duck.projection #[3.1] : VARCHAR
      duck.projection #[3.2] : VARCHAR
      duck.projection #[3.3] : BIGINT
      duck.projection #[3.4] : BIGINT
      duck.projection total_sum : DECIMAL(38,2)
      duck.projection s_state : VARCHAR
      duck.projection s_county : VARCHAR
      duck.projection (GROUPING(tpcds_sf10_ref.main.store.s_state) + GROUPING(tpcds_sf10_ref.main.store.s_county)) : BIGINT
      duck.projection rank_within_parent : BIGINT
      duck.projection CASE  WHEN (((GROUPING(tpcds_sf10_ref.main.store.s_state) + GROUPING(tpcds_sf10_ref.main.store.s_county)) = CAST(0 AS BIGINT))) THEN (s_state) ELSE CAST(NULL AS VARCHAR) END : VARCHAR
      duck.window rank() OVER (PARTITION BY (GROUPING(tpcds_sf10_ref.main.store.s_state) + GROUPING(tpcds_sf10_ref.main.store.s_county)), CASE  WHEN ((GROUPING(tpcds_sf10_ref.main.store.s_county) = CAST(0 AS BIGINT))) THEN (s_state) ELSE CAST(NULL AS VARCHAR) END ORDER BY sum(ss_net_profit) DESC NULLS LAST) : BIGINT
      duck.aggregate @store::@s_state : VARCHAR
      duck.aggregate @store::@s_county : VARCHAR
      duck.aggregate sum(@store_sales::@ss_net_profit) : DECIMAL(38,2)
      duck.filter (@d1::@d_month_seq >= CAST(1224 AS INTEGER)) : BOOLEAN
      duck.filter (@d1::@d_date_sk = @store_sales::@ss_sold_date_sk) : BOOLEAN
      duck.filter (@store::@s_store_sk = @store_sales::@ss_store_sk) : BOOLEAN
      duck.filter SUBQUERY : BOOLEAN
      duck.filter (@d1::@d_month_seq <= (1224 + 11)) : BOOLEAN
      duck.comparison_join mark (@store::@s_state = @t18::@c0) : BOOLEAN
      tuples.return
    }
    dbq.result %10 [@out::@__3_0_,@out::@__3_1_,@out::@__3_2_,@out::@__3_3_,@out::@__3_4_] => ["__3_0_", "__3_1_", "__3_2_", "__3_3_", "__3_4_"] {result_id = 0 : i32, workers = 8}
    return
  }
}
