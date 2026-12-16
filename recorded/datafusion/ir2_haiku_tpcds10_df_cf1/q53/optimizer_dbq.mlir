module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER, d_qoy = INTEGER}}
  dbq.table @item {columns = {i_brand = VARCHAR, i_category = VARCHAR, i_class = VARCHAR, i_item_sk = INTEGER, i_manufact_id = INTEGER}}
  dbq.table @store {columns = {s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_item_sk = INTEGER, ss_sales_price = DECIMAL, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["d_month_seq IN ([Int32(1212), Int32(1213), Int32(1214), Int32(1215), Int32(1216), Int32(1217), Int32(1218), Int32(1219), Int32(1220), Int32(1221), Int32(1222), Int32(1223)])"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER}), d_qoy => @date_dim::@d_qoy({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(i_category = Utf8('Books') OR i_category = Utf8('Children') OR i_category = Utf8('Electronics')) AND i_class IN ([Utf8('personal'), Utf8('portable'), Utf8('reference'), Utf8('self-help')]) AND i_brand IN ([Utf8('scholaramalgamalg #14'), Utf8('scholaramalgamalg #7'), Utf8('exportiunivamalg #9'), Utf8('scholaramalgamalg #9')]) OR (i_category = Utf8('Women') OR i_category = Utf8('Music') OR i_category = Utf8('Men')) AND i_class IN ([Utf8('accessories'), Utf8('classical'), Utf8('fragrances'), Utf8('pants')]) AND i_brand IN ([Utf8('amalgimporto #1'), Utf8('edu packscholar #1'), Utf8('exportiimporto #1'), Utf8('importoamalg #1')])"], rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand => @item::@i_brand({type = VARCHAR}), i_category => @item::@i_category({type = VARCHAR}), i_class => @item::@i_class({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manufact_id => @item::@i_manufact_id({type = INTEGER})}
    %2 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %4 = dbq.join inner %1, %3  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5760198.0 : f64}
    %5 = dbq.join inner %0, %4  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5760198.0 : f64}
    %6 = dbq.join inner %2, %5  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5760198.0 : f64}
    %7 = dbq.aggregate %6 [] computes : [@out::@i_manufact_id({type = INTEGER}),@out::@sum_sales({type = DECIMAL}),@out::@avg_quarterly_sales({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: tmp1.avg_quarterly_sales ASC NULLS LAST, tmp1.sum_sales ASC NULLS LAST, tmp1.i_manufact_id ASC NULLS LAST, fetch=100 : VARCHAR
      duck.subqueryalias SubqueryAlias: tmp1 : VARCHAR
      duck.projection item.i_manufact_id : INTEGER
      duck.projection sum(store_sales.ss_sales_price) AS sum_sales : DECIMAL
      duck.projection avg(sum(store_sales.ss_sales_price)) PARTITION BY [item.i_manufact_id] ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING AS avg_quarterly_sales : DECIMAL
      duck.filter Filter: CASE WHEN avg(sum(store_sales.ss_sales_price)) PARTITION BY [item.i_manufact_id] ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING > Decimal128(Some(0),21,6) THEN abs(sum(store_sales.ss_sales_price) - avg(sum(store_sales.ss_sales_price)) PARTITION BY [item.i_manufact_id] ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) / avg(sum(store_sales.ss_sales_price)) PARTITION BY [item.i_manufact_id] ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING ELSE Decimal128(None,32,10) END > Decimal128(Some(1000000000),32,10) : VARCHAR
      duck.window WindowAggr: windowExpr=[[avg(sum(store_sales.ss_sales_price)) PARTITION BY [item.i_manufact_id] ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING]] : VARCHAR
      duck.projection item.i_manufact_id : INTEGER
      duck.projection sum(store_sales.ss_sales_price) : DECIMAL
      duck.aggregate @item::@i_manufact_id : INTEGER
      duck.aggregate @date_dim::@d_qoy : INTEGER
      duck.aggregate sum(@store_sales::@ss_sales_price) : DECIMAL
      duck.projection @item::@i_manufact_id : INTEGER
      duck.projection @store_sales::@ss_sales_price : DECIMAL
      duck.projection @date_dim::@d_qoy : INTEGER
      tuples.return
    }
    dbq.result %7 [@out::@i_manufact_id,@out::@sum_sales,@out::@avg_quarterly_sales] => ["i_manufact_id", "sum_sales", "avg_quarterly_sales"] {result_id = 0 : i32, workers = 8}
    return
  }
}
