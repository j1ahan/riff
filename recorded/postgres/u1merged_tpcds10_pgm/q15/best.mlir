module {
  dbq.table @catalog_sales {columns = {cs_bill_customer_sk = INTEGER, cs_sales_price = DECIMAL, cs_sold_date_sk = INTEGER}}
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_state = VARCHAR, ca_zip = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_qoy = INTEGER, d_year = INTEGER}}
  func.func @main() {
    %2 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "index", pg_index = "customer_address_pkey", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_state => @customer_address::@ca_state({type = VARCHAR}), ca_zip => @customer_address::@ca_zip({type = VARCHAR})}
    %1 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64, pg_access = "index", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_customer_sk)"} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(d_qoy = 1) AND (d_year = 2000)"], rows = 89.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_qoy => @date_dim::@d_qoy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %0 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "seq", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = INTEGER}), cs_sales_price => @catalog_sales::@cs_sales_price({type = DECIMAL}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %4 = dbq.join inner %3, %0  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 17462.0 : f64, pg_method = "hash"}
    %5 = dbq.join inner %1, %4  on [@customer::@c_customer_sk] = [@catalog_sales::@cs_bill_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 17379.0 : f64, pg_method = "nested_loop"}
    %6 = dbq.join inner %2, %5  on [@customer_address::@ca_address_sk] = [@customer::@c_current_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 2074.0 : f64, pg_method = "nested_loop"}
    %7 = dbq.aggregate %6 [] computes : [@out::@ca_zip({type = VARCHAR}),@out::@sum({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @customer_address::@ca_zip : VARCHAR
      duck.aggregate sum@catalog_sales::@cs_sales_price : DECIMAL
      duck.filter (substr(@customer_address::@ca_zip, 1, 5) = ANY ('{85669,86197,88274,83405,86475,85392,85460,80348,81792}')) OR (@customer_address::@ca_state = ANY ('{CA,WA,GA}')) OR (@catalog_sales::@cs_sales_price > '500') : BOOLEAN
      tuples.return
    }
    dbq.result %7 [@out::@ca_zip,@out::@sum] => ["ca_zip", "sum"] {result_id = 0 : i32, workers = 2}
    return
  }
}
