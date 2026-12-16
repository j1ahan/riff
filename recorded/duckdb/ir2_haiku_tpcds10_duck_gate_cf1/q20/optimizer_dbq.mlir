module {
  dbq.table @catalog_sales {columns = {cs_ext_sales_price = DECIMAL(7,2), cs_item_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @item {columns = {i_category = VARCHAR, i_class = VARCHAR, i_current_price = DECIMAL(7,2), i_item_desc = VARCHAR, i_item_id = VARCHAR, i_item_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL(7,2)}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["i_category IN ('Children', 'Men', 'Sports')"], rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_category => @item::@i_category({type = VARCHAR}), i_class => @item::@i_class({type = VARCHAR}), i_current_price => @item::@i_current_price({type = DECIMAL(7,2)}), i_item_desc => @item::@i_item_desc({type = VARCHAR}), i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["CAST(d_date AS TIMESTAMP) BETWEEN CAST(CAST('1999-05-24' AS DATE) AS TIMESTAMP) AND ('1999-05-24'::DATE + '30 days'::INTERVAL)"], rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %3 = dbq.join inner %2, %0  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2880094.0 : f64}
    %4 = dbq.join inner %1, %3  on [@item::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 611205.0 : f64}
    %5 = dbq.aggregate %4 [] computes : [@out::@i_item_id({type = VARCHAR}),@out::@i_item_desc({type = VARCHAR}),@out::@i_category({type = VARCHAR}),@out::@i_class({type = VARCHAR}),@out::@i_current_price({type = DECIMAL(7,2)}),@out::@itemrevenue({type = DECIMAL(38,2)}),@out::@revenueratio({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection i_item_id : VARCHAR
      duck.projection i_item_desc : VARCHAR
      duck.projection i_category : VARCHAR
      duck.projection i_class : VARCHAR
      duck.projection i_current_price : DECIMAL(7,2)
      duck.projection itemrevenue : DECIMAL(38,2)
      duck.projection (CAST((sum(cs_ext_sales_price) * CAST(100 AS DECIMAL(38,0))) AS DOUBLE) / CAST(#[7.0] AS DOUBLE)) : DOUBLE
      duck.window sum(sum(cs_ext_sales_price)) OVER (PARTITION BY i_class) : DECIMAL(38,2)
      duck.aggregate @item::@i_item_id : VARCHAR
      duck.aggregate @item::@i_item_desc : VARCHAR
      duck.aggregate @item::@i_category : VARCHAR
      duck.aggregate @item::@i_class : VARCHAR
      duck.aggregate @item::@i_current_price : DECIMAL(7,2)
      duck.aggregate sum(@catalog_sales::@cs_ext_sales_price) : DECIMAL(38,2)
      tuples.return
    }
    dbq.result %5 [@out::@i_item_id,@out::@i_item_desc,@out::@i_category,@out::@i_class,@out::@i_current_price,@out::@itemrevenue,@out::@revenueratio] => ["i_item_id", "i_item_desc", "i_category", "i_class", "i_current_price", "itemrevenue", "revenueratio"] {result_id = 0 : i32, workers = 8}
    return
  }
}
