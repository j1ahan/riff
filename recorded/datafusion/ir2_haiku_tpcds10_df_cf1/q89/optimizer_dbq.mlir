module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_brand = VARCHAR, i_category = VARCHAR, i_class = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @store {columns = {s_company_name = VARCHAR, s_store_name = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_item_sk = INTEGER, ss_sales_price = DECIMAL, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["d_year = Int32(2002)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(i_category = Utf8('Children') OR i_category = Utf8('Home') OR i_category = Utf8('Shoes')) AND (i_class = Utf8('school-uniforms') OR i_class = Utf8('decor') OR i_class = Utf8('athletic')) OR (i_category = Utf8('Men') OR i_category = Utf8('Music') OR i_category = Utf8('Jewelry')) AND (i_class = Utf8('shirts') OR i_class = Utf8('rock') OR i_class = Utf8('jewelry boxes'))"], rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand => @item::@i_brand({type = VARCHAR}), i_category => @item::@i_category({type = VARCHAR}), i_class => @item::@i_class({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_company_name => @store::@s_company_name({type = VARCHAR}), s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %4 = dbq.join inner %1, %3  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5760198.0 : f64}
    %5 = dbq.join inner %0, %4  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1147625.0 : f64}
    %6 = dbq.join inner %2, %5  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1147625.0 : f64}
    %7 = dbq.aggregate %6 [] computes : [@out::@i_category({type = VARCHAR}),@out::@i_class({type = VARCHAR}),@out::@i_brand({type = VARCHAR}),@out::@s_store_name({type = VARCHAR}),@out::@s_company_name({type = VARCHAR}),@out::@d_moy({type = INTEGER}),@out::@sum_sales({type = DECIMAL}),@out::@avg_monthly_sales({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: tmp1.sum_sales - tmp1.avg_monthly_sales ASC NULLS LAST, tmp1.s_store_name ASC NULLS LAST, fetch=100 : VARCHAR
      duck.subqueryalias SubqueryAlias: tmp1 : VARCHAR
      duck.projection item.i_category : VARCHAR
      duck.projection item.i_class : VARCHAR
      duck.projection item.i_brand : VARCHAR
      duck.projection store.s_store_name : VARCHAR
      duck.projection store.s_company_name : VARCHAR
      duck.projection date_dim.d_moy : INTEGER
      duck.projection sum(store_sales.ss_sales_price) AS sum_sales : DECIMAL
      duck.projection avg(sum(store_sales.ss_sales_price)) PARTITION BY [item.i_category, item.i_brand, store.s_store_name, store.s_company_name] ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING AS avg_monthly_sales : DECIMAL
      duck.filter Filter: CASE WHEN avg(sum(store_sales.ss_sales_price)) PARTITION BY [item.i_category, item.i_brand, store.s_store_name, store.s_company_name] ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING != Decimal128(Some(0),21,6) THEN abs(sum(store_sales.ss_sales_price) - avg(sum(store_sales.ss_sales_price)) PARTITION BY [item.i_category, item.i_brand, store.s_store_name, store.s_company_name] ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) / avg(sum(store_sales.ss_sales_price)) PARTITION BY [item.i_category, item.i_brand, store.s_store_name, store.s_company_name] ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING ELSE Decimal128(None,32,10) END > Decimal128(Some(1000000000),32,10) : VARCHAR
      duck.window WindowAggr: windowExpr=[[avg(sum(store_sales.ss_sales_price)) PARTITION BY [item.i_category, item.i_brand, store.s_store_name, store.s_company_name] ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING]] : VARCHAR
      duck.aggregate @item::@i_category : VARCHAR
      duck.aggregate @item::@i_class : VARCHAR
      duck.aggregate @item::@i_brand : VARCHAR
      duck.aggregate @store::@s_store_name : VARCHAR
      duck.aggregate @store::@s_company_name : VARCHAR
      duck.aggregate @date_dim::@d_moy : INTEGER
      duck.aggregate sum(@store_sales::@ss_sales_price) : DECIMAL
      duck.projection @item::@i_brand : VARCHAR
      duck.projection @item::@i_class : VARCHAR
      duck.projection @item::@i_category : VARCHAR
      duck.projection @store_sales::@ss_sales_price : DECIMAL
      duck.projection @date_dim::@d_moy : INTEGER
      duck.projection @store::@s_store_name : VARCHAR
      duck.projection @store::@s_company_name : VARCHAR
      tuples.return
    }
    dbq.result %7 [@out::@i_category,@out::@i_class,@out::@i_brand,@out::@s_store_name,@out::@s_company_name,@out::@d_moy,@out::@sum_sales,@out::@avg_monthly_sales] => ["i_category", "i_class", "i_brand", "s_store_name", "s_company_name", "d_moy", "sum_sales", "avg_monthly_sales"] {result_id = 0 : i32, workers = 8}
    return
  }
}
