module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER, d_qoy = INTEGER}}
  dbq.table @item {columns = {i_brand = VARCHAR, i_category = VARCHAR, i_class = VARCHAR, i_item_sk = INTEGER, i_manufact_id = INTEGER}}
  dbq.table @store {columns = {s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_item_sk = INTEGER, ss_sales_price = DECIMAL(7,2), ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["((i_category IN ('Books', 'Children', 'Electronics')) AND (i_class IN ('personal', 'portable', 'reference', 'self-help')) AND (i_brand IN ('scholaramalgamalg #14', 'scholaramalgamalg #7', 'exportiunivamalg #9', 'scholaramalgamalg #9'))) OR ((i_category IN ('Women', 'Music', 'Men')) AND (i_class IN ('accessories', 'classical', 'fragrances', 'pants')) AND (i_brand IN ('amalgimporto #1', 'edu packscholar #1', 'exportiimporto #1', 'importoamalg #1')))"], rows = 4080.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand => @item::@i_brand({type = VARCHAR}), i_category => @item::@i_category({type = VARCHAR}), i_class => @item::@i_class({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manufact_id => @item::@i_manufact_id({type = INTEGER})}
    %1 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL(7,2)}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["d_month_seq IN (CAST(1212 AS INTEGER), (1212 + 1), (1212 + 2), (1212 + 3), (1212 + 4), (1212 + 5), (1212 + 6), (1212 + 7), (1212 + 8), (1212 + 9), (1212 + 10), (1212 + 11))"], rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER}), d_qoy => @date_dim::@d_qoy({type = INTEGER})}
    %3 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %4 = dbq.join inner %0, %1  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1223404.0 : f64}
    %5 = dbq.join inner %2, %4  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 244667.0 : f64}
    %6 = dbq.join inner %3, %5  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 249560.0 : f64}
    %7 = dbq.aggregate %6 [] computes : [@out::@i_manufact_id({type = INTEGER}),@out::@sum_sales({type = DECIMAL(38,2)}),@out::@avg_quarterly_sales({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection i_manufact_id : INTEGER
      duck.projection sum_sales : DECIMAL(38,2)
      duck.projection avg_quarterly_sales : DOUBLE
      duck.filter (CASE  WHEN ((avg_quarterly_sales > CAST(0 AS DOUBLE))) THEN ((abs((CAST(sum_sales AS DOUBLE) - avg_quarterly_sales)) / avg_quarterly_sales)) ELSE CAST(NULL AS DOUBLE) END > CAST(0.1 AS DOUBLE)) : BOOLEAN
      duck.projection i_manufact_id : INTEGER
      duck.projection sum_sales : DECIMAL(38,2)
      duck.projection avg_quarterly_sales : DOUBLE
      duck.window avg(sum(ss_sales_price)) OVER (PARTITION BY i_manufact_id) : DOUBLE
      duck.aggregate @item::@i_manufact_id : INTEGER
      duck.aggregate @date_dim::@d_qoy : INTEGER
      duck.aggregate sum(@store_sales::@ss_sales_price) : DECIMAL(38,2)
      tuples.return
    }
    dbq.result %7 [@out::@i_manufact_id,@out::@sum_sales,@out::@avg_quarterly_sales] => ["i_manufact_id", "sum_sales", "avg_quarterly_sales"] {result_id = 0 : i32, workers = 8}
    return
  }
}
