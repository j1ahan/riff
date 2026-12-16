module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER, d_moy = INTEGER, d_qoy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_brand = VARCHAR, i_category = VARCHAR, i_class = VARCHAR, i_item_sk = INTEGER, i_product_name = VARCHAR}}
  dbq.table @store {columns = {s_store_id = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_item_sk = INTEGER, ss_quantity = INTEGER, ss_sales_price = DECIMAL, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %1 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand => @item::@i_brand({type = VARCHAR}), i_category => @item::@i_category({type = VARCHAR}), i_class => @item::@i_class({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_product_name => @item::@i_product_name({type = VARCHAR})}
    %2 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_id => @store::@s_store_id({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %0 = dbq.scan  {pushdown = ["(d_month_seq >= Int32(1178)) AND (d_month_seq <= Int32(1189))"], rows = 366.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_qoy => @date_dim::@d_qoy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %3 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %4 = dbq.join inner %0, %3  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5769656.0 : f64}
    %5 = dbq.join inner %2, %4  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5769656.0 : f64}
    %6 = dbq.join inner %1, %5  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 5769656.0 : f64}
    %7 = dbq.aggregate %6 [] computes : [@out::@i_category({type = VARCHAR}),@out::@i_class({type = VARCHAR}),@out::@i_brand({type = VARCHAR}),@out::@i_product_name({type = VARCHAR}),@out::@d_year({type = INTEGER}),@out::@d_qoy({type = INTEGER}),@out::@d_moy({type = INTEGER}),@out::@s_store_id({type = VARCHAR}),@out::@sumsales({type = DECIMAL}),@out::@rk({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: dw2.i_category ASC NULLS LAST, dw2.i_class ASC NULLS LAST, dw2.i_brand ASC NULLS LAST, dw2.i_product_name ASC NULLS LAST, dw2.d_year ASC NULLS LAST, dw2.d_qoy ASC NULLS LAST, dw2.d_moy ASC NULLS LAST, dw2.s_store_id ASC NULLS LAST, dw2.sumsales ASC NULLS LAST, dw2.rk ASC NULLS LAST, fetch=100 : VARCHAR
      duck.subqueryalias SubqueryAlias: dw2 : VARCHAR
      duck.projection dw1.i_category : VARCHAR
      duck.projection dw1.i_class : VARCHAR
      duck.projection dw1.i_brand : VARCHAR
      duck.projection dw1.i_product_name : VARCHAR
      duck.projection dw1.d_year : INTEGER
      duck.projection dw1.d_qoy : INTEGER
      duck.projection dw1.d_moy : INTEGER
      duck.projection dw1.s_store_id : VARCHAR
      duck.projection dw1.sumsales : DECIMAL
      duck.projection rank() PARTITION BY [dw1.i_category] ORDER BY [dw1.sumsales DESC NULLS FIRST] RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW AS rk : BIGINT
      duck.filter Filter: rank() PARTITION BY [dw1.i_category] ORDER BY [dw1.sumsales DESC NULLS FIRST] RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW <= UInt64(100) : VARCHAR
      duck.window WindowAggr: windowExpr=[[rank() PARTITION BY [dw1.i_category] ORDER BY [dw1.sumsales DESC NULLS FIRST] RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW]] : VARCHAR
      duck.subqueryalias SubqueryAlias: dw1 : VARCHAR
      duck.projection item.i_category : VARCHAR
      duck.projection item.i_class : VARCHAR
      duck.projection item.i_brand : VARCHAR
      duck.projection item.i_product_name : VARCHAR
      duck.projection date_dim.d_year : INTEGER
      duck.projection date_dim.d_qoy : INTEGER
      duck.projection date_dim.d_moy : INTEGER
      duck.projection store.s_store_id : VARCHAR
      duck.projection sum(coalesce(store_sales.ss_sales_price * store_sales.ss_quantity,Int64(0))) AS sumsales : DECIMAL
      duck.aggregate ROLLUP (@item::@i_category, @item::@i_class, @item::@i_brand, @item::@i_product_name, @date_dim::@d_year, @date_dim::@d_qoy, @date_dim::@d_moy, @store::@s_store_id) : VARCHAR
      duck.aggregate sum(coalesce(CAST(@store_sales::@ss_sales_price * CAST(@store_sales::@ss_quantity AS Decimal128(10, 0)) AS Decimal128(22, 2)), Decimal128(Some(0),22,2))) AS sum(coalesce(store_sales.ss_sales_price * store_sales.ss_quantity,Int64(0))) : VARCHAR
      duck.projection @store_sales::@ss_quantity : INTEGER
      duck.projection @store_sales::@ss_sales_price : DECIMAL
      duck.projection @date_dim::@d_year : INTEGER
      duck.projection @date_dim::@d_moy : INTEGER
      duck.projection @date_dim::@d_qoy : INTEGER
      duck.projection @store::@s_store_id : VARCHAR
      duck.projection @item::@i_brand : VARCHAR
      duck.projection @item::@i_class : VARCHAR
      duck.projection @item::@i_category : VARCHAR
      duck.projection @item::@i_product_name : VARCHAR
      tuples.return
    }
    dbq.result %7 [@out::@i_category,@out::@i_class,@out::@i_brand,@out::@i_product_name,@out::@d_year,@out::@d_qoy,@out::@d_moy,@out::@s_store_id,@out::@sumsales,@out::@rk] => ["i_category", "i_class", "i_brand", "i_product_name", "d_year", "d_qoy", "d_moy", "s_store_id", "sumsales", "rk"] {result_id = 0 : i32, workers = 8}
    return
  }
}
