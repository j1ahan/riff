module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER, d_qoy = INTEGER}}
  dbq.table @item {columns = {i_brand = VARCHAR, i_category = VARCHAR, i_class = VARCHAR, i_item_sk = INTEGER, i_manufact_id = INTEGER}}
  dbq.table @store {columns = {s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_item_sk = INTEGER, ss_sales_price = DECIMAL, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["d_month_seq = ANY ('{1212,1213,1214,1215,1216,1217,1218,1219,1220,1221,1222,1223}')"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "index", pg_index = "date_dim_pkey", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER}), d_qoy => @date_dim::@d_qoy({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["((i_category = ANY ('{Books,Children,Electronics}')) AND (i_class = ANY ('{personal,portable,reference,self-help}')) AND (i_brand = ANY ('{'scholaramalgamalg #14','scholaramalgamalg #7','exportiunivamalg #9','scholaramalgamalg #9'}'))) OR ((i_category = ANY ('{Women,Music,Men}')) AND (i_class = ANY ('{accessories,classical,fragrances,pants}')) AND (i_brand = ANY ('{'amalgimporto #1','edu packscholar #1','exportiimporto #1','importoamalg #1'}')))"], rows = 155.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_brand => @item::@i_brand({type = VARCHAR}), i_category => @item::@i_category({type = VARCHAR}), i_class => @item::@i_class({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manufact_id => @item::@i_manufact_id({type = INTEGER})}
    %2 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "bitmap", pg_index = "store_sales_pkey", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %4 = dbq.join inner %3, %1  on [@store_sales::@ss_item_sk] = [@item::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 43767.0 : f64, pg_method = "nested_loop"}
    %5 = dbq.join inner %0, %4  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 209.0 : f64, pg_method = "nested_loop_memoize"}
    %6 = dbq.join inner %2, %5  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 200.0 : f64, pg_method = "nested_loop_materialize"}
    %7 = dbq.aggregate %6 [] computes : [@out::@i_manufact_id({type = INTEGER}),@out::@sum_sales({type = DECIMAL}),@out::@avg_quarterly_sales({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate tmp1.i_manufact_id : INTEGER
      duck.aggregate tmp1.sum_sales : DECIMAL
      duck.aggregate tmp1.avg_quarterly_sales : DECIMAL
      duck.subquery_scan CASE WHEN (tmp1.avg_quarterly_sales > '0') THEN (abs((tmp1.sum_sales - tmp1.avg_quarterly_sales)) / tmp1.avg_quarterly_sales) ELSE NULL END > 0.1 : BOOLEAN
      tuples.return
    }
    dbq.result %7 [@out::@i_manufact_id,@out::@sum_sales,@out::@avg_quarterly_sales] => ["i_manufact_id", "sum_sales", "avg_quarterly_sales"] {result_id = 0 : i32, workers = 2}
    return
  }
}
