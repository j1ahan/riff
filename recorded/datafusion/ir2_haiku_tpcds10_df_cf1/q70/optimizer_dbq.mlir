module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER}}
  dbq.table @store {columns = {s_county = VARCHAR, s_state = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_net_profit = DECIMAL, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(d_month_seq >= Int32(1224)) AND (d_month_seq <= Int32(1235))"], rows = 366.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d1::@d_date_sk({type = INTEGER}), d_month_seq => @d1::@d_month_seq({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(d_month_seq >= Int32(1224)) AND (d_month_seq <= Int32(1235))"], rows = 366.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER})}
    %2 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_county => @store::@s_county({type = VARCHAR}), s_state => @store::@s_state({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_state => @store_2::@s_state({type = VARCHAR}), s_store_sk => @store_2::@s_store_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_net_profit => @store_sales::@ss_net_profit({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_net_profit => @store_sales_2::@ss_net_profit({type = DECIMAL}), ss_sold_date_sk => @store_sales_2::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales_2::@ss_store_sk({type = INTEGER})}
    %6 = dbq.join inner %0, %4  on [@d1::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5769656.0 : f64}
    %7 = dbq.join inner %2, %6  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5769656.0 : f64}
    %8 = dbq.fence %7 computes : [@t6::@c0({type = DECIMAL}),@t6::@c1({type = VARCHAR}),@t6::@c2({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales::@ss_net_profit : DECIMAL
      duck.projection @store::@s_county : VARCHAR
      duck.projection @store::@s_state : VARCHAR
      tuples.return
    }
    %9 = dbq.join inner %3, %5  on [@store_2::@s_store_sk] = [@store_sales_2::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %10 = dbq.join inner %1, %9  on [@date_dim::@d_date_sk] = [@store_sales_2::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5769656.0 : f64}
    %11 = dbq.fence %10 computes : [@t7::@c0({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_1 : VARCHAR
      duck.subqueryalias SubqueryAlias: tmp1 : VARCHAR
      duck.projection store.s_state : VARCHAR
      duck.filter Filter: rank() PARTITION BY [store.s_state] ORDER BY [sum(store_sales.ss_net_profit) DESC NULLS FIRST] RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW <= UInt64(5) : VARCHAR
      duck.projection store.s_state : VARCHAR
      duck.projection rank() PARTITION BY [store.s_state] ORDER BY [sum(store_sales.ss_net_profit) DESC NULLS FIRST] RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW : BIGINT
      duck.window WindowAggr: windowExpr=[[rank() PARTITION BY [store.s_state] ORDER BY [sum(store_sales.ss_net_profit) DESC NULLS FIRST] RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW]] : VARCHAR
      duck.aggregate @store_2::@s_state : VARCHAR
      duck.aggregate sum(@store_sales_2::@ss_net_profit) : DECIMAL
      duck.projection @store_sales_2::@ss_net_profit : DECIMAL
      duck.projection @store_2::@s_state : VARCHAR
      tuples.return
    }
    %12 = dbq.fence %8, %11 computes : [@out::@total_sum({type = DECIMAL}),@out::@s_state({type = VARCHAR}),@out::@s_county({type = VARCHAR}),@out::@lochierarchy({type = INTEGER}),@out::@rank_within_parent({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: lochierarchy DESC NULLS FIRST, CASE WHEN lochierarchy = Int32(0) THEN store.s_state END AS CASE WHEN lochierarchy = Int64(0) THEN store.s_state END ASC NULLS LAST, rank_within_parent ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection sum(store_sales.ss_net_profit) AS total_sum : DECIMAL
      duck.projection store.s_state : VARCHAR
      duck.projection store.s_county : VARCHAR
      duck.projection grouping(store.s_state) + grouping(store.s_county) AS lochierarchy : INTEGER
      duck.projection rank() PARTITION BY [grouping(store.s_state) + grouping(store.s_county), CASE WHEN grouping(store.s_county) = Int64(0) THEN store.s_state END] ORDER BY [sum(store_sales.ss_net_profit) DESC NULLS FIRST] RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW AS rank_within_parent : BIGINT
      duck.window WindowAggr: windowExpr=[[rank() PARTITION BY [grouping(store.s_state) + grouping(store.s_county), CASE WHEN grouping(store.s_county) = Int32(0) THEN store.s_state END] ORDER BY [sum(store_sales.ss_net_profit) DESC NULLS FIRST] RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW AS rank() PARTITION BY [grouping(store.s_state) + grouping(store.s_county), CASE WHEN grouping(store.s_county) = Int64(0) THEN store.s_state END] ORDER BY [sum(store_sales.ss_net_profit) DESC NULLS FIRST] RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW]] : VARCHAR
      duck.projection store.s_state : VARCHAR
      duck.projection store.s_county : VARCHAR
      duck.projection sum(store_sales.ss_net_profit) : DECIMAL
      duck.projection CAST(__grouping_id & UInt8(2) >> UInt8(1) AS Int32) AS grouping(store.s_state) : INTEGER
      duck.projection CAST(__grouping_id & UInt8(1) AS Int32) AS grouping(store.s_county) : INTEGER
      duck.aggregate ROLLUP (@t6::@c2, @t6::@c1) : VARCHAR
      duck.aggregate sum(@t6::@c0) : VARCHAR
      duck.join leftsemi LeftSemi Join: store.s_state = __correlated_sq_1.s_state : VARCHAR
      tuples.return
    }
    dbq.result %12 [@out::@total_sum,@out::@s_state,@out::@s_county,@out::@lochierarchy,@out::@rank_within_parent] => ["total_sum", "s_state", "s_county", "lochierarchy", "rank_within_parent"] {result_id = 0 : i32, workers = 8}
    return
  }
}
