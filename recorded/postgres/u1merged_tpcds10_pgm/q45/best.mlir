module {
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_city = VARCHAR, ca_zip = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_qoy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_item_id = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_bill_customer_sk = INTEGER, ws_item_sk = INTEGER, ws_sales_price = DECIMAL, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %1 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "index", pg_index = "customer_address_pkey", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_city => @customer_address::@ca_city({type = VARCHAR}), ca_zip => @customer_address::@ca_zip({type = VARCHAR})}
    %0 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64, pg_access = "index", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_customer_sk)"} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(d_qoy = 2) AND (d_year = 2001)"], rows = 91.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_qoy => @date_dim::@d_qoy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %5 = dbq.scan  {rows = 7197632.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "seq", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_bill_customer_sk => @web_sales::@ws_bill_customer_sk({type = INTEGER}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_sales_price => @web_sales::@ws_sales_price({type = DECIMAL}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %6 = dbq.join inner %2, %5  on [@date_dim::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8964.0 : f64, pg_method = "hash"}
    %7 = dbq.join inner %0, %6  on [@customer::@c_customer_sk] = [@web_sales::@ws_bill_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 8961.0 : f64, pg_method = "nested_loop"}
    %8 = dbq.join inner %1, %7  on [@customer_address::@ca_address_sk] = [@customer::@c_current_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 8961.0 : f64, pg_method = "nested_loop"}
    %3 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %9 = dbq.fence %8, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %4 = dbq.scan  {pushdown = ["i_item_sk = ANY ('{2,3,5,7,11,13,17,19,23,29}')"], rows = 10.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_item_sk => @item_1::@i_item_sk({type = INTEGER})}
    %10 = dbq.fence %9, %4 computes : [@out::@ca_zip({type = VARCHAR}),@out::@ca_city({type = VARCHAR}),@out::@sum({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @customer_address::@ca_zip : VARCHAR
      duck.aggregate @customer_address::@ca_city : VARCHAR
      duck.aggregate sum@web_sales::@ws_sales_price : DECIMAL
      duck.join inner (substr(@customer_address::@ca_zip, 1, 5) = ANY ('{85669,86197,88274,83405,86475,85392,85460,80348,81792}')) OR (ANY (@item::@i_item_id = (hashed SubPlan any_1).col1)) : BOOLEAN
      duck.join inner @item::@i_item_sk = @web_sales::@ws_item_sk : BOOLEAN
      tuples.return
    }
    dbq.result %10 [@out::@ca_zip,@out::@ca_city,@out::@sum] => ["ca_zip", "ca_city", "sum"] {result_id = 0 : i32, workers = 2}
    return
  }
}
