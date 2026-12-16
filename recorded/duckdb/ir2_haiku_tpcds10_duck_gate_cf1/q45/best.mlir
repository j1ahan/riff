module {
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_city = VARCHAR, ca_zip = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_qoy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_item_id = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_bill_customer_sk = INTEGER, ws_item_sk = INTEGER, ws_sales_price = DECIMAL(7,2), ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_bill_customer_sk => @web_sales::@ws_bill_customer_sk({type = INTEGER}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_sales_price => @web_sales::@ws_sales_price({type = DECIMAL(7,2)}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_city => @customer_address::@ca_city({type = VARCHAR}), ca_zip => @customer_address::@ca_zip({type = VARCHAR})}
    %3 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_qoy => @date_dim::@d_qoy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %4 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_id => @item_2::@i_item_id({type = VARCHAR}), i_item_sk => @item_2::@i_item_sk({type = INTEGER})}
    %6 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %7 = dbq.fence %6, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %8 = dbq.fence %7, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %9 = dbq.fence %8, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %10 = dbq.fence %5 computes : [@t12::@c0({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @item_2::@i_item_id : VARCHAR
      duck.filter (@item_2::@i_item_sk IN (CAST(2 AS INTEGER), CAST(3 AS INTEGER), CAST(5 AS INTEGER), CAST(7 AS INTEGER), CAST(11 AS INTEGER), CAST(13 AS INTEGER), CAST(17 AS INTEGER), CAST(19 AS INTEGER), CAST(23 AS INTEGER), CAST(29 AS INTEGER))) : BOOLEAN
      tuples.return
    }
    %11 = dbq.fence %9, %10 computes : [@out::@ca_zip({type = VARCHAR}),@out::@ca_city({type = VARCHAR}),@out::@sum_ws_sales_price_({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection ca_zip : VARCHAR
      duck.projection ca_city : VARCHAR
      duck.projection sum(ws_sales_price) : DECIMAL(38,2)
      duck.aggregate @customer_address::@ca_zip : VARCHAR
      duck.aggregate @customer_address::@ca_city : VARCHAR
      duck.aggregate sum(@web_sales::@ws_sales_price) : DECIMAL(38,2)
      duck.filter (@web_sales::@ws_bill_customer_sk = @customer::@c_customer_sk) : BOOLEAN
      duck.filter (@customer::@c_current_addr_sk = @customer_address::@ca_address_sk) : BOOLEAN
      duck.filter (@web_sales::@ws_item_sk = @item::@i_item_sk) : BOOLEAN
      duck.filter ((substr(@customer_address::@ca_zip, CAST(1 AS BIGINT), CAST(5 AS BIGINT)) IN (CAST('85669' AS VARCHAR), CAST('86197' AS VARCHAR), CAST('88274' AS VARCHAR), CAST('83405' AS VARCHAR), CAST('86475' AS VARCHAR), CAST('85392' AS VARCHAR), CAST('85460' AS VARCHAR), CAST('80348' AS VARCHAR), CAST('81792' AS VARCHAR))) OR SUBQUERY) : BOOLEAN
      duck.filter (@web_sales::@ws_sold_date_sk = @date_dim::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim::@d_qoy = CAST(2 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim::@d_year = CAST(2001 AS INTEGER)) : BOOLEAN
      duck.comparison_join mark (@item::@i_item_id = @t12::@c0) : BOOLEAN
      tuples.return
    }
    dbq.result %11 [@out::@ca_zip,@out::@ca_city,@out::@sum_ws_sales_price_] => ["ca_zip", "ca_city", "sum_ws_sales_price_"] {result_id = 0 : i32, workers = 8}
    return
  }
}
