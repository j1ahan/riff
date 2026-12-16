module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER}}
  dbq.table @item {columns = {i_brand = VARCHAR, i_current_price = DECIMAL(7,2), i_item_desc = VARCHAR, i_item_sk = INTEGER, i_wholesale_cost = DECIMAL(7,2)}}
  dbq.table @store {columns = {s_store_name = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_item_sk = INTEGER, ss_sales_price = DECIMAL(7,2), ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand => @item::@i_brand({type = VARCHAR}), i_current_price => @item::@i_current_price({type = DECIMAL(7,2)}), i_item_desc => @item::@i_item_desc({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_wholesale_cost => @item::@i_wholesale_cost({type = DECIMAL(7,2)})}
    %2 = dbq.scan  {table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL(7,2)}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %3 = dbq.scan  {table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER})}
    %4 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales_2::@ss_item_sk({type = INTEGER}), ss_sales_price => @store_sales_2::@ss_sales_price({type = DECIMAL(7,2)}), ss_sold_date_sk => @store_sales_2::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales_2::@ss_store_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim_2::@d_month_seq({type = INTEGER})}
    %6 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %7 = dbq.fence %2, %3 computes : [@t10::@c0({type = INTEGER}),@t10::@c1({type = DOUBLE}),@t11::@c0({type = INTEGER}),@t12::@c0({type = DOUBLE}),@t4::@c0({type = INTEGER}),@t4::@c1({type = INTEGER}),@t4::@c2({type = DECIMAL(38,2)}),@t5::@c0({type = INTEGER}),@t5::@c1({type = INTEGER}),@t6::@c0({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection ss_store_sk : INTEGER
      duck.projection ave : DOUBLE
      duck.aggregate ss_store_sk : INTEGER
      duck.aggregate avg(revenue) : DOUBLE
      duck.projection ss_store_sk : INTEGER
      duck.projection ss_item_sk : INTEGER
      duck.projection revenue : DECIMAL(38,2)
      duck.aggregate @store_sales::@ss_store_sk : INTEGER
      duck.aggregate @store_sales::@ss_item_sk : INTEGER
      duck.aggregate sum(@store_sales::@ss_sales_price) : DECIMAL(38,2)
      duck.filter (@store_sales::@ss_sold_date_sk = @date_dim::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim::@d_month_seq >= CAST(1206 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim::@d_month_seq <= (1206 + 11)) : BOOLEAN
      tuples.return
    }
    %8 = dbq.fence %6, %7 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %9 = dbq.fence %4, %5 computes : [@t18::@c0({type = INTEGER}),@t18::@c1({type = INTEGER}),@t18::@c2({type = DECIMAL(38,2)}),@t19::@c0({type = INTEGER}),@t19::@c1({type = INTEGER}),@t20::@c0({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection ss_store_sk : INTEGER
      duck.projection ss_item_sk : INTEGER
      duck.projection revenue : DECIMAL(38,2)
      duck.aggregate @store_sales_2::@ss_store_sk : INTEGER
      duck.aggregate @store_sales_2::@ss_item_sk : INTEGER
      duck.aggregate sum(@store_sales_2::@ss_sales_price) : DECIMAL(38,2)
      duck.filter (@store_sales_2::@ss_sold_date_sk = @date_dim_2::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_2::@d_month_seq >= CAST(1206 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_2::@d_month_seq <= (1206 + 11)) : BOOLEAN
      tuples.return
    }
    %10 = dbq.fence %8, %9 computes : [@out::@s_store_name({type = VARCHAR}),@out::@i_item_desc({type = VARCHAR}),@out::@revenue({type = DECIMAL(38,2)}),@out::@i_current_price({type = DECIMAL(7,2)}),@out::@i_wholesale_cost({type = DECIMAL(7,2)}),@out::@i_brand({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store::@s_store_name : VARCHAR
      duck.projection @item::@i_item_desc : VARCHAR
      duck.projection @t18::@c2 : DECIMAL(38,2)
      duck.projection @item::@i_current_price : DECIMAL(7,2)
      duck.projection @item::@i_wholesale_cost : DECIMAL(7,2)
      duck.projection @item::@i_brand : VARCHAR
      duck.filter (@t10::@c0 = @t18::@c0) : BOOLEAN
      duck.filter (CAST(@t18::@c2 AS DOUBLE) <= (CAST(0.1 AS DOUBLE) * @t10::@c1)) : BOOLEAN
      duck.filter (@store::@s_store_sk = @t18::@c0) : BOOLEAN
      duck.filter (@item::@i_item_sk = @t18::@c1) : BOOLEAN
      tuples.return
    }
    dbq.result %10 [@out::@s_store_name,@out::@i_item_desc,@out::@revenue,@out::@i_current_price,@out::@i_wholesale_cost,@out::@i_brand] => ["s_store_name", "i_item_desc", "revenue", "i_current_price", "i_wholesale_cost", "i_brand"] {result_id = 0 : i32, workers = 8}
    return
  }
}
