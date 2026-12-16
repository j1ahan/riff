module {
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_city = VARCHAR, ca_zip = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_qoy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_item_id = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_bill_customer_sk = INTEGER, ws_item_sk = INTEGER, ws_sales_price = DECIMAL, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["i_item_sk IN ([Int32(2), Int32(3), Int32(5), Int32(7), Int32(11), Int32(13), Int32(17), Int32(19), Int32(23), Int32(29)])"], table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_id => @__correlated_sq_1::@i_item_id({type = VARCHAR}), i_item_sk => @__correlated_sq_1::@i_item_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_city => @customer_address::@ca_city({type = VARCHAR}), ca_zip => @customer_address::@ca_zip({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["(d_qoy = Int32(2)) AND (d_year = Int32(2001))"], rows = 91.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_qoy => @date_dim::@d_qoy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %4 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_bill_customer_sk => @web_sales::@ws_bill_customer_sk({type = INTEGER}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_sales_price => @web_sales::@ws_sales_price({type = DECIMAL}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %6 = dbq.join inner %1, %5  on [@customer::@c_customer_sk] = [@web_sales::@ws_bill_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7197566.0 : f64}
    %7 = dbq.join inner %2, %6  on [@customer_address::@ca_address_sk] = [@customer::@c_current_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7197566.0 : f64}
    %8 = dbq.join inner %3, %7  on [@date_dim::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 358499.0 : f64}
    %9 = dbq.join inner %4, %8  on [@item::@i_item_sk] = [@web_sales::@ws_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 358499.0 : f64}
    %10 = dbq.fence %9 computes : [@t6::@c0({type = DECIMAL}),@t6::@c1({type = VARCHAR}),@t6::@c2({type = VARCHAR}),@t6::@c3({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_sales::@ws_sales_price : DECIMAL
      duck.projection @customer_address::@ca_city : VARCHAR
      duck.projection @customer_address::@ca_zip : VARCHAR
      duck.projection @item::@i_item_id : VARCHAR
      tuples.return
    }
    %11 = dbq.fence %10, %0 computes : [@out::@ws_sales_price({type = DECIMAL}),@out::@ca_city({type = VARCHAR}),@out::@ca_zip({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: customer_address.ca_zip ASC NULLS LAST, customer_address.ca_city ASC NULLS LAST, fetch=100 : VARCHAR
      duck.aggregate customer_address.ca_zip : VARCHAR
      duck.aggregate customer_address.ca_city : VARCHAR
      duck.aggregate sum(web_sales.ws_sales_price) : DECIMAL
      duck.projection web_sales.ws_sales_price : DECIMAL
      duck.projection customer_address.ca_city : VARCHAR
      duck.projection customer_address.ca_zip : VARCHAR
      duck.filter Filter: substr(customer_address.ca_zip, Int64(1), Int64(5)) IN ([Utf8View('85669'), Utf8View('86197'), Utf8View('88274'), Utf8View('83405'), Utf8View('86475'), Utf8View('85392'), Utf8View('85460'), Utf8View('80348'), Utf8View('81792')]) OR __correlated_sq_1.mark : VARCHAR
      duck.projection web_sales.ws_sales_price : DECIMAL
      duck.projection customer_address.ca_city : VARCHAR
      duck.projection customer_address.ca_zip : VARCHAR
      duck.projection __correlated_sq_1.mark : BOOLEAN
      duck.join leftmark LeftMark Join: item.i_item_id = __correlated_sq_1.i_item_id : VARCHAR
      tuples.return
    }
    dbq.result %11 [@out::@ws_sales_price,@out::@ca_city,@out::@ca_zip] => ["ws_sales_price", "ca_city", "ca_zip"] {result_id = 0 : i32, workers = 8}
    return
  }
}
