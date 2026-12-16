module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_brand = VARCHAR, i_brand_id = INTEGER, i_item_sk = INTEGER, i_manufact_id = INTEGER}}
  dbq.table @store_sales {columns = {ss_item_sk = INTEGER, ss_sales_price = DECIMAL, ss_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["d_moy = Int32(11)"], rows = 6088.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @dt::@d_date_sk({type = INTEGER}), d_moy => @dt::@d_moy({type = INTEGER}), d_year => @dt::@d_year({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["i_manufact_id = Int32(816)"], rows = 102.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand => @item::@i_brand({type = VARCHAR}), i_brand_id => @item::@i_brand_id({type = INTEGER}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manufact_id => @item::@i_manufact_id({type = INTEGER})}
    %2 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %3 = dbq.join inner %0, %2  on [@dt::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %4 = dbq.join inner %1, %3  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800.0 : f64}
    %5 = dbq.aggregate %4 [] computes : [@out::@d_year({type = INTEGER}),@out::@brand_id({type = INTEGER}),@out::@brand({type = VARCHAR}),@out::@sum_agg({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: dt.d_year ASC NULLS LAST, sum_agg DESC NULLS FIRST, brand_id ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection dt.d_year : INTEGER
      duck.projection item.i_brand_id AS brand_id : INTEGER
      duck.projection item.i_brand AS brand : VARCHAR
      duck.projection sum(store_sales.ss_sales_price) AS sum_agg : DECIMAL
      duck.aggregate @dt::@d_year : INTEGER
      duck.aggregate @item::@i_brand : VARCHAR
      duck.aggregate @item::@i_brand_id : INTEGER
      duck.aggregate sum(@store_sales::@ss_sales_price) : DECIMAL
      duck.projection @dt::@d_year : INTEGER
      duck.projection @store_sales::@ss_sales_price : DECIMAL
      duck.projection @item::@i_brand_id : INTEGER
      duck.projection @item::@i_brand : VARCHAR
      tuples.return
    }
    dbq.result %5 [@out::@d_year,@out::@brand_id,@out::@brand,@out::@sum_agg] => ["d_year", "brand_id", "brand", "sum_agg"] {result_id = 0 : i32, workers = 8}
    return
  }
}
