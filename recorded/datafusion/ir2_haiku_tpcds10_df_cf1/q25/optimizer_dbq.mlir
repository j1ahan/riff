module {
  dbq.table @catalog_sales {columns = {cs_bill_customer_sk = INTEGER, cs_item_sk = INTEGER, cs_net_profit = DECIMAL, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_item_desc = VARCHAR, i_item_id = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @store {columns = {s_store_id = VARCHAR, s_store_name = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_returns {columns = {sr_customer_sk = INTEGER, sr_item_sk = INTEGER, sr_net_loss = DECIMAL, sr_returned_date_sk = INTEGER, sr_ticket_number = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_item_sk = INTEGER, ss_net_profit = DECIMAL, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER, ss_ticket_number = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = INTEGER}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_net_profit => @catalog_sales::@cs_net_profit({type = DECIMAL}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(d_moy = Int32(4)) AND (d_year = Int32(2002))"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d1::@d_date_sk({type = INTEGER}), d_moy => @d1::@d_moy({type = INTEGER}), d_year => @d1::@d_year({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(d_moy >= Int32(4)) AND (d_moy <= Int32(10)) AND (d_year = Int32(2002))"], rows = 212.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d2::@d_date_sk({type = INTEGER}), d_moy => @d2::@d_moy({type = INTEGER}), d_year => @d2::@d_year({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(d_moy >= Int32(4)) AND (d_moy <= Int32(10)) AND (d_year = Int32(2002))"], rows = 212.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d3::@d_date_sk({type = INTEGER}), d_moy => @d3::@d_moy({type = INTEGER}), d_year => @d3::@d_year({type = INTEGER})}
    %4 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_desc => @item::@i_item_desc({type = VARCHAR}), i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_id => @store::@s_store_id({type = VARCHAR}), s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 2875432.0 : f64, table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_customer_sk => @store_returns::@sr_customer_sk({type = INTEGER}), sr_item_sk => @store_returns::@sr_item_sk({type = INTEGER}), sr_net_loss => @store_returns::@sr_net_loss({type = DECIMAL}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk({type = INTEGER}), sr_ticket_number => @store_returns::@sr_ticket_number({type = INTEGER})}
    %7 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_net_profit => @store_sales::@ss_net_profit({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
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
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8749388.0 : f64}
    %12 = dbq.join inner %3, %11  on [@d3::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1008629.0 : f64}
    %13 = dbq.join inner %5, %12  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1008629.0 : f64}
    %14 = dbq.join inner %4, %13  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1008629.0 : f64}
    %15 = dbq.aggregate %14 [] computes : [@out::@i_item_id({type = VARCHAR}),@out::@i_item_desc({type = VARCHAR}),@out::@s_store_id({type = VARCHAR}),@out::@s_store_name({type = VARCHAR}),@out::@store_sales_profit({type = DOUBLE}),@out::@store_returns_loss({type = DOUBLE}),@out::@catalog_sales_profit({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: item.i_item_id ASC NULLS LAST, item.i_item_desc ASC NULLS LAST, store.s_store_id ASC NULLS LAST, store.s_store_name ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection item.i_item_id : VARCHAR
      duck.projection item.i_item_desc : VARCHAR
      duck.projection store.s_store_id : VARCHAR
      duck.projection store.s_store_name : VARCHAR
      duck.projection stddev(store_sales.ss_net_profit) AS store_sales_profit : DOUBLE
      duck.projection stddev(store_returns.sr_net_loss) AS store_returns_loss : DOUBLE
      duck.projection stddev(catalog_sales.cs_net_profit) AS catalog_sales_profit : DOUBLE
      duck.aggregate @item::@i_item_id : VARCHAR
      duck.aggregate @item::@i_item_desc : VARCHAR
      duck.aggregate @store::@s_store_id : VARCHAR
      duck.aggregate @store::@s_store_name : VARCHAR
      duck.aggregate stddev(@store_sales::@ss_net_profit) : DOUBLE
      duck.aggregate stddev(@store_returns::@sr_net_loss) : DOUBLE
      duck.aggregate stddev(@catalog_sales::@cs_net_profit) : DOUBLE
      duck.projection @store_sales::@ss_net_profit : DECIMAL
      duck.projection @store_returns::@sr_net_loss : DECIMAL
      duck.projection @catalog_sales::@cs_net_profit : DECIMAL
      duck.projection @store::@s_store_id : VARCHAR
      duck.projection @store::@s_store_name : VARCHAR
      duck.projection @item::@i_item_id : VARCHAR
      duck.projection @item::@i_item_desc : VARCHAR
      tuples.return
    }
    dbq.result %15 [@out::@i_item_id,@out::@i_item_desc,@out::@s_store_id,@out::@s_store_name,@out::@store_sales_profit,@out::@store_returns_loss,@out::@catalog_sales_profit] => ["i_item_id", "i_item_desc", "s_store_id", "s_store_name", "store_sales_profit", "store_returns_loss", "catalog_sales_profit"] {result_id = 0 : i32, workers = 8}
    return
  }
}
