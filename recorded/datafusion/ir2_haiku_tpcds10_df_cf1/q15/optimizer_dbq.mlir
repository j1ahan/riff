module {
  dbq.table @catalog_sales {columns = {cs_bill_customer_sk = INTEGER, cs_sales_price = DECIMAL, cs_sold_date_sk = INTEGER}}
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_state = VARCHAR, ca_zip = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_qoy = INTEGER, d_year = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = INTEGER}), cs_sales_price => @catalog_sales::@cs_sales_price({type = DECIMAL}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER})}
    %2 = dbq.scan  {table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_state => @customer_address::@ca_state({type = VARCHAR}), ca_zip => @customer_address::@ca_zip({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["(d_qoy = Int32(1)) AND (d_year = Int32(2000))"], rows = 91.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_qoy => @date_dim::@d_qoy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %4 = dbq.join inner %1, %0  on [@customer::@c_customer_sk] = [@catalog_sales::@cs_bill_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 14401261.0 : f64}
    %5 = dbq.fence %4 computes : [@t4::@c0({type = INTEGER}),@t4::@c1({type = DECIMAL}),@t4::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_sales::@cs_sold_date_sk : INTEGER
      duck.projection @catalog_sales::@cs_sales_price : DECIMAL
      duck.projection @customer::@c_current_addr_sk : INTEGER
      tuples.return
    }
    %6 = dbq.fence %5, %2 computes : [@t5::@c0({type = INTEGER}),@t5::@c1({type = DECIMAL}),@t5::@c2({type = INTEGER}),@t5::@c3({type = INTEGER}),@t5::@c4({type = VARCHAR}),@t5::@c5({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner Inner Join: customer.c_current_addr_sk = customer_address.ca_address_sk Filter: substr(customer_address.ca_zip, Int64(1), Int64(5)) IN ([Utf8View('85669'), Utf8View('86197'), Utf8View('88274'), Utf8View('83405'), Utf8View('86475'), Utf8View('85392'), Utf8View('85460'), Utf8View('80348'), Utf8View('81792')]) OR customer_address.ca_state = Utf8('CA') OR customer_address.ca_state = Utf8('WA') OR customer_address.ca_state = Utf8('GA') OR catalog_sales.cs_sales_price > Decimal128(Some(50000),7,2) : VARCHAR
      tuples.return
    } attributes {rows = 14401261.0 : f64}
    %7 = dbq.join inner %3, %6  on [@date_dim::@d_date_sk] = [@t5::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 712623.0 : f64}
    %8 = dbq.aggregate %7 [] computes : [@out::@cs_sales_price({type = DECIMAL}),@out::@ca_zip({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: customer_address.ca_zip ASC NULLS LAST, fetch=100 : VARCHAR
      duck.aggregate @t5::@c5 : VARCHAR
      duck.aggregate sum(@t5::@c1) : DECIMAL
      duck.projection @t5::@c1 : DECIMAL
      duck.projection @t5::@c5 : VARCHAR
      tuples.return
    }
    dbq.result %8 [@out::@cs_sales_price,@out::@ca_zip] => ["cs_sales_price", "ca_zip"] {result_id = 0 : i32, workers = 8}
    return
  }
}
