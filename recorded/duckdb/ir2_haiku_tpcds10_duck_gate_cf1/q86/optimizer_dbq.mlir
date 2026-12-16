module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER}}
  dbq.table @item {columns = {i_category = VARCHAR, i_class = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_item_sk = INTEGER, ws_net_paid = DECIMAL(7,2), ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_net_paid => @web_sales::@ws_net_paid({type = DECIMAL(7,2)}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(d_month_seq >= CAST(1191 AS INTEGER)) AND (d_month_seq <= (1191 + 11))"], rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d1::@d_date_sk({type = INTEGER}), d_month_seq => @d1::@d_month_seq({type = INTEGER})}
    %2 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_category => @item::@i_category({type = VARCHAR}), i_class => @item::@i_class({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %3 = dbq.join inner %1, %0  on [@d1::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1439434.0 : f64}
    %4 = dbq.join inner %2, %3  on [@item::@i_item_sk] = [@web_sales::@ws_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1522358.0 : f64}
    %5 = dbq.aggregate %4 [] computes : [@out::@__3_0_({type = DECIMAL(38,2)}),@out::@__3_1_({type = VARCHAR}),@out::@__3_2_({type = VARCHAR}),@out::@__3_3_({type = BIGINT}),@out::@__3_4_({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection #[3.0] : DECIMAL(38,2)
      duck.projection #[3.1] : VARCHAR
      duck.projection #[3.2] : VARCHAR
      duck.projection #[3.3] : BIGINT
      duck.projection #[3.4] : BIGINT
      duck.projection total_sum : DECIMAL(38,2)
      duck.projection i_category : VARCHAR
      duck.projection i_class : VARCHAR
      duck.projection (GROUPING(tpcds_sf10_ref.main.item.i_category) + GROUPING(tpcds_sf10_ref.main.item.i_class)) : BIGINT
      duck.projection rank_within_parent : BIGINT
      duck.projection CASE  WHEN (((GROUPING(tpcds_sf10_ref.main.item.i_category) + GROUPING(tpcds_sf10_ref.main.item.i_class)) = CAST(0 AS BIGINT))) THEN (i_category) ELSE CAST(NULL AS VARCHAR) END : VARCHAR
      duck.window rank() OVER (PARTITION BY (GROUPING(tpcds_sf10_ref.main.item.i_category) + GROUPING(tpcds_sf10_ref.main.item.i_class)), CASE  WHEN ((GROUPING(tpcds_sf10_ref.main.item.i_class) = CAST(0 AS BIGINT))) THEN (i_category) ELSE CAST(NULL AS VARCHAR) END ORDER BY sum(ws_net_paid) DESC NULLS LAST) : BIGINT
      duck.aggregate @item::@i_category : VARCHAR
      duck.aggregate @item::@i_class : VARCHAR
      duck.aggregate sum(@web_sales::@ws_net_paid) : DECIMAL(38,2)
      tuples.return
    }
    dbq.result %5 [@out::@__3_0_,@out::@__3_1_,@out::@__3_2_,@out::@__3_3_,@out::@__3_4_] => ["__3_0_", "__3_1_", "__3_2_", "__3_3_", "__3_4_"] {result_id = 0 : i32, workers = 8}
    return
  }
}
