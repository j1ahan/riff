module {
  dbq.table @catalog_sales {columns = {cs_bill_customer_sk = INTEGER, cs_item_sk = INTEGER, cs_quantity = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_item_desc = VARCHAR, i_item_id = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @store {columns = {s_store_id = VARCHAR, s_store_name = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_returns {columns = {sr_customer_sk = INTEGER, sr_item_sk = INTEGER, sr_return_quantity = INTEGER, sr_returned_date_sk = INTEGER, sr_ticket_number = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_item_sk = INTEGER, ss_quantity = INTEGER, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER, ss_ticket_number = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %1 = dbq.scan  {rows = 2875432.0 : f64, table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_customer_sk => @store_returns::@sr_customer_sk({type = INTEGER}), sr_item_sk => @store_returns::@sr_item_sk({type = INTEGER}), sr_return_quantity => @store_returns::@sr_return_quantity({type = INTEGER}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk({type = INTEGER}), sr_ticket_number => @store_returns::@sr_ticket_number({type = INTEGER})}
    %2 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = INTEGER}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_quantity => @catalog_sales::@cs_quantity({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(d_moy = CAST(4 AS INTEGER)) AND (d_year = CAST(2000 AS INTEGER))"], rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d1::@d_date_sk({type = INTEGER}), d_moy => @d1::@d_moy({type = INTEGER}), d_year => @d1::@d_year({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["(d_moy >= CAST(4 AS INTEGER)) AND (d_year = CAST(2000 AS INTEGER)) AND (d_moy <= (4 + 3))"], rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d2::@d_date_sk({type = INTEGER}), d_moy => @d2::@d_moy({type = INTEGER}), d_year => @d2::@d_year({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["d_year IN (CAST(2000 AS INTEGER), (2000 + 1), (2000 + 2))"], rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d3::@d_date_sk({type = INTEGER}), d_year => @d3::@d_year({type = INTEGER})}
    %6 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_id => @store::@s_store_id({type = VARCHAR}), s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %7 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_desc => @item::@i_item_desc({type = VARCHAR}), i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %8 = dbq.join inner %4, %1  on [@d2::@d_date_sk] = [@store_returns::@sr_returned_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 11218.0 : f64}
    %9 = dbq.join inner %3, %0  on [@d1::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 112366.0 : f64}
    %10 = dbq.join inner %8, %9  on [@store_returns::@sr_item_sk,@store_returns::@sr_customer_sk,@store_returns::@sr_ticket_number] = [@store_sales::@ss_item_sk,@store_sales::@ss_customer_sk,@store_sales::@ss_ticket_number] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 438.0 : f64}
    %11 = dbq.join inner %10, %2  on [@store_sales::@ss_item_sk,@store_sales::@ss_customer_sk] = [@catalog_sales::@cs_item_sk,@catalog_sales::@cs_bill_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 2195.0 : f64}
    %12 = dbq.join inner %5, %11  on [@d3::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 439.0 : f64}
    %13 = dbq.join inner %6, %12  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 447.0 : f64}
    %14 = dbq.join inner %13, %7  on [@store_sales::@ss_item_sk] = [@item::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 463.0 : f64}
    %15 = dbq.aggregate %14 [] computes : [@out::@i_item_id({type = VARCHAR}),@out::@i_item_desc({type = VARCHAR}),@out::@s_store_id({type = VARCHAR}),@out::@s_store_name({type = VARCHAR}),@out::@store_sales_quantity({type = DOUBLE}),@out::@store_returns_quantity({type = DOUBLE}),@out::@catalog_sales_quantity({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection i_item_id : VARCHAR
      duck.projection i_item_desc : VARCHAR
      duck.projection s_store_id : VARCHAR
      duck.projection s_store_name : VARCHAR
      duck.projection store_sales_quantity : DOUBLE
      duck.projection store_returns_quantity : DOUBLE
      duck.projection catalog_sales_quantity : DOUBLE
      duck.aggregate @item::@i_item_id : VARCHAR
      duck.aggregate @item::@i_item_desc : VARCHAR
      duck.aggregate @store::@s_store_id : VARCHAR
      duck.aggregate @store::@s_store_name : VARCHAR
      duck.aggregate stddev_samp(CAST(@store_sales::@ss_quantity AS DOUBLE)) : DOUBLE
      duck.aggregate stddev_samp(CAST(@store_returns::@sr_return_quantity AS DOUBLE)) : DOUBLE
      duck.aggregate stddev_samp(CAST(@catalog_sales::@cs_quantity AS DOUBLE)) : DOUBLE
      tuples.return
    }
    dbq.result %15 [@out::@i_item_id,@out::@i_item_desc,@out::@s_store_id,@out::@s_store_name,@out::@store_sales_quantity,@out::@store_returns_quantity,@out::@catalog_sales_quantity] => ["i_item_id", "i_item_desc", "s_store_id", "s_store_name", "store_sales_quantity", "store_returns_quantity", "catalog_sales_quantity"] {result_id = 0 : i32, workers = 8}
    return
  }
}
