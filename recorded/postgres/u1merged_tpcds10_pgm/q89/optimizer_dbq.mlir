module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_brand = VARCHAR, i_category = VARCHAR, i_class = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @store {columns = {s_company_name = VARCHAR, s_store_name = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_item_sk = INTEGER, ss_sales_price = DECIMAL, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["d_year = 2002"], rows = 363.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["((i_category = ANY ('{Children,Home,Shoes}')) AND (i_class = ANY ('{school-uniforms,decor,athletic}'))) OR ((i_category = ANY ('{Men,Music,Jewelry}')) AND (i_class = ANY ('{shirts,rock,'jewelry boxes'}')))"], rows = 3458.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_brand => @item::@i_brand({type = VARCHAR}), i_category => @item::@i_category({type = VARCHAR}), i_class => @item::@i_class({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_company_name => @store::@s_company_name({type = VARCHAR}), s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %4 = dbq.join inner %0, %3  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 136906.0 : f64, pg_method = "hash"}
    %5 = dbq.join inner %1, %4  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4641.0 : f64, pg_method = "hash"}
    %6 = dbq.join inner %2, %5  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4433.0 : f64, pg_method = "hash"}
    %7 = dbq.aggregate %6 [] computes : [@out::@c0({type = VARCHAR}),@out::@c1({type = VARCHAR}),@out::@c2({type = VARCHAR}),@out::@c3({type = VARCHAR}),@out::@c4({type = VARCHAR}),@out::@c5({type = VARCHAR}),@out::@c6({type = VARCHAR}),@out::@c7({type = VARCHAR}),@out::@c8({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate tmp1.i_category : VARCHAR
      duck.aggregate tmp1.i_class : VARCHAR
      duck.aggregate tmp1.i_brand : VARCHAR
      duck.aggregate tmp1.s_store_name : VARCHAR
      duck.aggregate tmp1.s_company_name : VARCHAR
      duck.aggregate tmp1.d_moy : VARCHAR
      duck.aggregate tmp1.sum_sales : VARCHAR
      duck.aggregate tmp1.avg_monthly_sales : VARCHAR
      duck.aggregate tmp1.sum_sales - tmp1.avg_monthly_sales : VARCHAR
      duck.subquery_scan CASE WHEN (tmp1.avg_monthly_sales <> '0') THEN (abs((tmp1.sum_sales - tmp1.avg_monthly_sales)) / tmp1.avg_monthly_sales) ELSE NULL END > 0.1 : BOOLEAN
      tuples.return
    }
    dbq.result %7 [@out::@c0,@out::@c1,@out::@c2,@out::@c3,@out::@c4,@out::@c5,@out::@c6,@out::@c7,@out::@c8] => ["c0", "c1", "c2", "c3", "c4", "c5", "c6", "c7", "c8"] {result_id = 0 : i32, workers = 2}
    return
  }
}
