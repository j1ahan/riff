module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER}}
  dbq.table @item {columns = {i_category = VARCHAR, i_class = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_item_sk = INTEGER, ws_net_paid = DECIMAL, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(d_month_seq >= Int32(1191)) AND (d_month_seq <= Int32(1202))"], rows = 366.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d1::@d_date_sk({type = INTEGER}), d_month_seq => @d1::@d_month_seq({type = INTEGER})}
    %1 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_category => @item::@i_category({type = VARCHAR}), i_class => @item::@i_class({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_net_paid => @web_sales::@ws_net_paid({type = DECIMAL}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %3 = dbq.join inner %0, %2  on [@d1::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1441876.0 : f64}
    %4 = dbq.join inner %1, %3  on [@item::@i_item_sk] = [@web_sales::@ws_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1441876.0 : f64}
    %5 = dbq.aggregate %4 [] computes : [@out::@total_sum({type = DECIMAL}),@out::@i_category({type = VARCHAR}),@out::@i_class({type = VARCHAR}),@out::@lochierarchy({type = INTEGER}),@out::@rank_within_parent({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: lochierarchy DESC NULLS FIRST, CASE WHEN lochierarchy = Int32(0) THEN item.i_category END AS CASE WHEN lochierarchy = Int64(0) THEN item.i_category END ASC NULLS LAST, rank_within_parent ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection sum(web_sales.ws_net_paid) AS total_sum : DECIMAL
      duck.projection item.i_category : VARCHAR
      duck.projection item.i_class : VARCHAR
      duck.projection grouping(item.i_category) + grouping(item.i_class) AS lochierarchy : INTEGER
      duck.projection rank() PARTITION BY [grouping(item.i_category) + grouping(item.i_class), CASE WHEN grouping(item.i_class) = Int64(0) THEN item.i_category END] ORDER BY [sum(web_sales.ws_net_paid) DESC NULLS FIRST] RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW AS rank_within_parent : BIGINT
      duck.window WindowAggr: windowExpr=[[rank() PARTITION BY [grouping(item.i_category) + grouping(item.i_class), CASE WHEN grouping(item.i_class) = Int32(0) THEN item.i_category END] ORDER BY [sum(web_sales.ws_net_paid) DESC NULLS FIRST] RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW AS rank() PARTITION BY [grouping(item.i_category) + grouping(item.i_class), CASE WHEN grouping(item.i_class) = Int64(0) THEN item.i_category END] ORDER BY [sum(web_sales.ws_net_paid) DESC NULLS FIRST] RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW]] : VARCHAR
      duck.projection item.i_category : VARCHAR
      duck.projection item.i_class : VARCHAR
      duck.projection sum(web_sales.ws_net_paid) : DECIMAL
      duck.projection CAST(__grouping_id & UInt8(2) >> UInt8(1) AS Int32) AS grouping(item.i_category) : INTEGER
      duck.projection CAST(__grouping_id & UInt8(1) AS Int32) AS grouping(item.i_class) : INTEGER
      duck.aggregate ROLLUP (@item::@i_category, @item::@i_class) : VARCHAR
      duck.aggregate sum(@web_sales::@ws_net_paid) : VARCHAR
      duck.projection @web_sales::@ws_net_paid : DECIMAL
      duck.projection @item::@i_class : VARCHAR
      duck.projection @item::@i_category : VARCHAR
      tuples.return
    }
    dbq.result %5 [@out::@total_sum,@out::@i_category,@out::@i_class,@out::@lochierarchy,@out::@rank_within_parent] => ["total_sum", "i_category", "i_class", "lochierarchy", "rank_within_parent"] {result_id = 0 : i32, workers = 8}
    return
  }
}
