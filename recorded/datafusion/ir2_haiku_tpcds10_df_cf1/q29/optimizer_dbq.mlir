module {
  dbq.table @catalog_sales {columns = {cs_bill_customer_sk = INTEGER, cs_item_sk = INTEGER, cs_quantity = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_item_desc = VARCHAR, i_item_id = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @store {columns = {s_store_id = VARCHAR, s_store_name = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_returns {columns = {sr_customer_sk = INTEGER, sr_item_sk = INTEGER, sr_return_quantity = INTEGER, sr_returned_date_sk = INTEGER, sr_ticket_number = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_item_sk = INTEGER, ss_quantity = INTEGER, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER, ss_ticket_number = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = INTEGER}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_quantity => @catalog_sales::@cs_quantity({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(d_moy = Int32(4)) AND (d_year = Int32(2000))"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d1::@d_date_sk({type = INTEGER}), d_moy => @d1::@d_moy({type = INTEGER}), d_year => @d1::@d_year({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(d_moy >= Int32(4)) AND (d_moy <= Int32(7)) AND (d_year = Int32(2000))"], rows = 122.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d2::@d_date_sk({type = INTEGER}), d_moy => @d2::@d_moy({type = INTEGER}), d_year => @d2::@d_year({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["d_year = Int32(2000) OR d_year = Int32(2001) OR d_year = Int32(2002)"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d3::@d_date_sk({type = INTEGER}), d_year => @d3::@d_year({type = INTEGER})}
    %4 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_desc => @item::@i_item_desc({type = VARCHAR}), i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_id => @store::@s_store_id({type = VARCHAR}), s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 2875432.0 : f64, table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_customer_sk => @store_returns::@sr_customer_sk({type = INTEGER}), sr_item_sk => @store_returns::@sr_item_sk({type = INTEGER}), sr_return_quantity => @store_returns::@sr_return_quantity({type = INTEGER}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk({type = INTEGER}), sr_ticket_number => @store_returns::@sr_ticket_number({type = INTEGER})}
    %7 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %8 = dbq.join inner %6, %7  on [@store_returns::@sr_customer_sk,@store_returns::@sr_item_sk,@store_returns::@sr_ticket_number] = [@store_sales::@ss_customer_sk,@store_sales::@ss_item_sk,@store_sales::@ss_ticket_number] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 34506371.0 : f64}
    %9 = dbq.join inner %0, %8  on [@catalog_sales::@cs_bill_customer_sk,@catalog_sales::@cs_item_sk] = [@store_returns::@sr_customer_sk,@store_returns::@sr_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 4871914264.0 : f64}
    %10 = dbq.join inner %1, %9  on [@d1::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 82665211.0 : f64}
    %11 = dbq.join inner %2, %10  on [@d2::@d_date_sk] = [@store_returns::@sr_returned_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5035025.0 : f64}
    %12 = dbq.join inner %3, %11  on [@d3::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5035025.0 : f64}
    %13 = dbq.join inner %5, %12  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5035025.0 : f64}
    %14 = dbq.join inner %4, %13  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5035025.0 : f64}
    %15 = dbq.aggregate %14 [] computes : [@out::@i_item_id({type = VARCHAR}),@out::@i_item_desc({type = VARCHAR}),@out::@s_store_id({type = VARCHAR}),@out::@s_store_name({type = VARCHAR}),@out::@store_sales_quantity({type = DOUBLE}),@out::@store_returns_quantity({type = DOUBLE}),@out::@catalog_sales_quantity({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: item.i_item_id ASC NULLS LAST, item.i_item_desc ASC NULLS LAST, store.s_store_id ASC NULLS LAST, store.s_store_name ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection item.i_item_id : VARCHAR
      duck.projection item.i_item_desc : VARCHAR
      duck.projection store.s_store_id : VARCHAR
      duck.projection store.s_store_name : VARCHAR
      duck.projection stddev(store_sales.ss_quantity) AS store_sales_quantity : DOUBLE
      duck.projection stddev(store_returns.sr_return_quantity) AS store_returns_quantity : DOUBLE
      duck.projection stddev(catalog_sales.cs_quantity) AS catalog_sales_quantity : DOUBLE
      duck.aggregate @item::@i_item_id : VARCHAR
      duck.aggregate @item::@i_item_desc : VARCHAR
      duck.aggregate @store::@s_store_id : VARCHAR
      duck.aggregate @store::@s_store_name : VARCHAR
      duck.aggregate stddev(@store_sales::@ss_quantity) : DOUBLE
      duck.aggregate stddev(@store_returns::@sr_return_quantity) : DOUBLE
      duck.aggregate stddev(@catalog_sales::@cs_quantity) : DOUBLE
      duck.projection @store_sales::@ss_quantity : INTEGER
      duck.projection @store_returns::@sr_return_quantity : INTEGER
      duck.projection @catalog_sales::@cs_quantity : INTEGER
      duck.projection @store::@s_store_id : VARCHAR
      duck.projection @store::@s_store_name : VARCHAR
      duck.projection @item::@i_item_id : VARCHAR
      duck.projection @item::@i_item_desc : VARCHAR
      tuples.return
    }
    dbq.result %15 [@out::@i_item_id,@out::@i_item_desc,@out::@s_store_id,@out::@s_store_name,@out::@store_sales_quantity,@out::@store_returns_quantity,@out::@catalog_sales_quantity] => ["i_item_id", "i_item_desc", "s_store_id", "s_store_name", "store_sales_quantity", "store_returns_quantity", "catalog_sales_quantity"] {result_id = 0 : i32, workers = 8}
    return
  }
}
