module {
  dbq.table @catalog_sales {columns = {cs_bill_customer_sk = i32, cs_sales_price = !db.nullable<!db.decimal<7, 2>>, cs_sold_date_sk = i32}, indexes = {catalog_sales.pk = ["cs_item_sk", "cs_order_number"]}}
  dbq.table @customer {columns = {c_current_addr_sk = i32, c_customer_sk = i32}, indexes = {customer.pk = ["c_customer_sk"]}}
  dbq.table @customer_address {columns = {ca_address_sk = i32, ca_state = !db.nullable<!db.char<2>>, ca_zip = !db.nullable<!db.char<10>>}, indexes = {customer_address.pk = ["ca_address_sk"]}}
  dbq.table @date_dim {columns = {d_date_sk = i32}, indexes = {date_dim.pk = ["d_date_sk"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["cs_bill_customer_sk not null", "cs_sold_date_sk not null", "cs_bill_customer_sk not null", "cs_sold_date_sk not null"], rows = 14246559.954101563 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk__notnull({type = i32}), cs_sales_price => @catalog_sales::@cs_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF0000130000000000000063735F62696C6C5F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000063735F62696C6C5F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["c_current_addr_sk not null", "c_current_addr_sk not null"], rows = 5.000000e+05 : f64, table_identifier = "customer", total_rows = 5.000000e+05 : f64} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk__notnull({type = i32}), c_customer_sk => @customer::@c_customer_sk({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00001100000000000000635F63757272656E745F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001100000000000000635F63757272656E745F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {rows = 2.500000e+05 : f64, table_identifier = "customer_address", total_rows = 2.500000e+05 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = i32}), ca_state => @customer_address::@ca_state({type = !db.nullable<!db.char<2>>}), ca_zip => @customer_address::@ca_zip({type = !db.nullable<!db.char<10>>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.scan  {pushdown = ["d_qoy not null", "d_qoy == 1", "d_qoy not null", "d_year not null", "d_year == 2000", "d_year not null", "d_qoy not null", "d_year not null"], rows = 142.673828125 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000800000000000000FEFF00000500000000000000645F716F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F716F7900000100000000000000000001000200000200030001000000000000000300040001000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F716F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400D0070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F716F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.join inner %3, %0  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 17806.026270037921 : f64}
    %5 = dbq.join inner %4, %1  on [@catalog_sales::@cs_bill_customer_sk__notnull] = [@customer::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 17806.026270037921 : f64}
    %6 = dbq.join inner %5, %2  on [@customer::@c_current_addr_sk__notnull] = [@customer_address::@ca_address_sk] (%arg0: !tuples.tuple){
      %9 = db.constant(1 : i32) : i32
      %10 = db.constant(5 : i32) : i32
      %11 = db.constant("85669") : !db.string
      %12 = db.constant("86197") : !db.string
      %13 = db.constant("88274") : !db.string
      %14 = db.constant("83405") : !db.string
      %15 = db.constant("86475") : !db.string
      %16 = db.constant("85392") : !db.string
      %17 = db.constant("85460") : !db.string
      %18 = db.constant("80348") : !db.string
      %19 = db.constant("81792") : !db.string
      %20 = db.constant("CA") : !db.char<2>
      %21 = db.constant("WA") : !db.char<2>
      %22 = db.constant("GA") : !db.char<2>
      %23 = db.constant(500 : i32) : !db.decimal<7, 2>
      %24 = tuples.getcol %arg0 @customer_address::@ca_zip : !db.nullable<!db.char<10>>
      %25 = db.runtime_call "Substring"(%24, %9, %10) : (!db.nullable<!db.char<10>>, i32, i32) -> !db.nullable<!db.char<10>>
      %26 = db.cast %25 : !db.nullable<!db.char<10>> -> !db.nullable<!db.string>
      %27 = db.oneof %26 : !db.nullable<!db.string> ? %11, %12, %13, %14, %15, %16, %17, %18, %19 : !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string
      %28 = tuples.getcol %arg0 @customer_address::@ca_state : !db.nullable<!db.char<2>>
      %29 = db.oneof %28 : !db.nullable<!db.char<2>> ? %20, %21, %22 : !db.char<2>, !db.char<2>, !db.char<2>
      %30 = tuples.getcol %arg0 @catalog_sales::@cs_sales_price : !db.nullable<!db.decimal<7, 2>>
      %31 = db.compare gt %30 : !db.nullable<!db.decimal<7, 2>>, %23 : !db.decimal<7, 2>
      %32 = db.or %27, %29, %31 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %32 : !db.nullable<i1>
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4451.5065675094802 : f64}
    %7 = dbq.aggregate %6 [@customer_address::@ca_zip] computes : [@tmp_attr_u_1::@sum_1({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %9 = relalg.aggrfn sum @catalog_sales::@cs_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %9 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 4451.5065675094802 : f64}
    %8 = dbq.topk 100 %7 [(@customer_address::@ca_zip,asc)] strategy = heap
    dbq.result %8 [@customer_address::@ca_zip,@tmp_attr_u_1::@sum_1] => ["ca_zip", "sum"] : !subop.local_table<[ca_zip$0 : !db.nullable<!db.char<10>>, sum_1$0 : !db.nullable<!db.decimal<7, 2>>], ["ca_zip", "sum"]> {result_id = 0 : i32}
    return
  }
}

