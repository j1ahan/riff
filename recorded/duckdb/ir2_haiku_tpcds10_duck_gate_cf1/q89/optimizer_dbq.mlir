module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_brand = VARCHAR, i_category = VARCHAR, i_class = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @store {columns = {s_company_name = VARCHAR, s_store_name = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_item_sk = INTEGER, ss_sales_price = DECIMAL(7,2), ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["((i_category IN ('Children', 'Home', 'Shoes')) AND (i_class IN ('school-uniforms', 'decor', 'athletic'))) OR ((i_category IN ('Men', 'Music', 'Jewelry')) AND (i_class IN ('shirts', 'rock', 'jewelry boxes')))"], rows = 4080.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand => @item::@i_brand({type = VARCHAR}), i_category => @item::@i_category({type = VARCHAR}), i_class => @item::@i_class({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL(7,2)}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["d_year IN (CAST(2002 AS INTEGER))"], rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %3 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_company_name => @store::@s_company_name({type = VARCHAR}), s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %4 = dbq.join inner %2, %1  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 112366.0 : f64}
    %5 = dbq.join inner %0, %4  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4773.0 : f64}
    %6 = dbq.join inner %3, %5  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4868.0 : f64}
    %7 = dbq.aggregate %6 [] computes : [@out::@__10_0_({type = VARCHAR}),@out::@__10_1_({type = VARCHAR}),@out::@__10_2_({type = VARCHAR}),@out::@__10_3_({type = VARCHAR}),@out::@__10_4_({type = VARCHAR}),@out::@__10_5_({type = INTEGER}),@out::@__10_6_({type = DECIMAL(38,2)}),@out::@__10_7_({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection #[10.0] : VARCHAR
      duck.projection #[10.1] : VARCHAR
      duck.projection #[10.2] : VARCHAR
      duck.projection #[10.3] : VARCHAR
      duck.projection #[10.4] : VARCHAR
      duck.projection #[10.5] : INTEGER
      duck.projection #[10.6] : DECIMAL(38,2)
      duck.projection #[10.7] : DOUBLE
      duck.projection i_category : VARCHAR
      duck.projection i_class : VARCHAR
      duck.projection i_brand : VARCHAR
      duck.projection s_store_name : VARCHAR
      duck.projection s_company_name : VARCHAR
      duck.projection d_moy : INTEGER
      duck.projection sum_sales : DECIMAL(38,2)
      duck.projection avg_monthly_sales : DOUBLE
      duck.projection (CAST(sum_sales AS DOUBLE) - avg_monthly_sales) : DOUBLE
      duck.filter (CASE  WHEN ((avg_monthly_sales != CAST(0 AS DOUBLE))) THEN ((abs((CAST(sum_sales AS DOUBLE) - avg_monthly_sales)) / avg_monthly_sales)) ELSE CAST(NULL AS DOUBLE) END > CAST(0.1 AS DOUBLE)) : BOOLEAN
      duck.projection i_category : VARCHAR
      duck.projection i_class : VARCHAR
      duck.projection i_brand : VARCHAR
      duck.projection s_store_name : VARCHAR
      duck.projection s_company_name : VARCHAR
      duck.projection d_moy : INTEGER
      duck.projection sum_sales : DECIMAL(38,2)
      duck.projection avg_monthly_sales : DOUBLE
      duck.window avg(sum(ss_sales_price)) OVER (PARTITION BY i_category, i_brand, s_store_name, s_company_name) : DOUBLE
      duck.aggregate @item::@i_category : VARCHAR
      duck.aggregate @item::@i_class : VARCHAR
      duck.aggregate @item::@i_brand : VARCHAR
      duck.aggregate @store::@s_store_name : VARCHAR
      duck.aggregate @store::@s_company_name : VARCHAR
      duck.aggregate @date_dim::@d_moy : INTEGER
      duck.aggregate sum(@store_sales::@ss_sales_price) : DECIMAL(38,2)
      tuples.return
    }
    dbq.result %7 [@out::@__10_0_,@out::@__10_1_,@out::@__10_2_,@out::@__10_3_,@out::@__10_4_,@out::@__10_5_,@out::@__10_6_,@out::@__10_7_] => ["__10_0_", "__10_1_", "__10_2_", "__10_3_", "__10_4_", "__10_5_", "__10_6_", "__10_7_"] {result_id = 0 : i32, workers = 8}
    return
  }
}
