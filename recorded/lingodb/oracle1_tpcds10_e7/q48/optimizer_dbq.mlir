module {
  dbq.table @customer_address {columns = {ca_address_sk = i32, ca_state = !db.nullable<!db.char<2>>}, indexes = {customer_address.pk = ["ca_address_sk"]}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = i32, cd_education_status = !db.nullable<!db.char<20>>, cd_marital_status = !db.nullable<!db.char<1>>}, indexes = {customer_demographics.pk = ["cd_demo_sk"]}}
  dbq.table @date_dim {columns = {d_date_sk = i32}, indexes = {date_dim.pk = ["d_date_sk"]}}
  dbq.table @store {columns = {s_store_sk = i32}, indexes = {store.pk = ["s_store_sk"]}}
  dbq.table @store_sales {columns = {ss_addr_sk = i32, ss_cdemo_sk = i32, ss_net_profit = !db.nullable<!db.decimal<7, 2>>, ss_quantity = !db.nullable<i32>, ss_sales_price = !db.nullable<!db.decimal<7, 2>>, ss_sold_date_sk = i32, ss_store_sk = i32}, indexes = {store_sales.pk = ["ss_item_sk", "ss_ticket_number"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["ss_addr_sk not null", "ss_sold_date_sk not null", "ss_cdemo_sk not null", "ss_store_sk not null", "ss_store_sk not null", "ss_sold_date_sk not null", "ss_cdemo_sk not null", "ss_addr_sk not null"], rows = 26663417.44921875 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_addr_sk => @store_sales::@ss_addr_sk__notnull({type = i32}), ss_cdemo_sk => @store_sales::@ss_cdemo_sk__notnull({type = i32}), ss_net_profit => @store_sales::@ss_net_profit({type = !db.nullable<!db.decimal<7, 2>>}), ss_quantity => @store_sales::@ss_quantity({type = !db.nullable<i32>}), ss_sales_price => @store_sales::@ss_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32}), ss_store_sk => @store_sales::@ss_store_sk__notnull({type = i32})} datasource: "0000FEFF00000800000000000000FEFF00000A0000000000000073735F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A0000000000000073735F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.filter %0 (%arg0: !tuples.tuple){
      %14 = db.constant(25000 : i32) : !db.decimal<7, 2>
      %15 = db.constant("50.00") : !db.decimal<7, 2>
      %16 = db.constant(3000 : i32) : !db.decimal<7, 2>
      %17 = db.constant("150.00") : !db.decimal<7, 2>
      %18 = db.constant(2000 : i32) : !db.decimal<7, 2>
      %19 = db.constant(0 : i32) : !db.decimal<7, 2>
      %20 = tuples.getcol %arg0 @store_sales::@ss_net_profit : !db.nullable<!db.decimal<7, 2>>
      %21 = db.between %20 : !db.nullable<!db.decimal<7, 2>> between %19 : !db.decimal<7, 2>, %18 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %22 = db.between %20 : !db.nullable<!db.decimal<7, 2>> between %17 : !db.decimal<7, 2>, %16 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %23 = db.between %20 : !db.nullable<!db.decimal<7, 2>> between %15 : !db.decimal<7, 2>, %14 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %24 = db.or %21, %22, %23 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %24 : !db.nullable<i1>
    } attributes {evaluationCost = 1.500000e+01 : f64, rows = 4303273.0693359375 : f64, selectivity = 0.251953125 : f64}
    %2 = dbq.filter %1 (%arg0: !tuples.tuple){
      %14 = db.constant("200.00") : !db.decimal<7, 2>
      %15 = db.constant("50.00") : !db.decimal<7, 2>
      %16 = db.constant("150.00") : !db.decimal<7, 2>
      %17 = db.constant("100.00") : !db.decimal<7, 2>
      %18 = tuples.getcol %arg0 @store_sales::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
      %19 = db.between %18 : !db.nullable<!db.decimal<7, 2>> between %17 : !db.decimal<7, 2>, %16 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %20 = db.between %18 : !db.nullable<!db.decimal<7, 2>> between %15 : !db.decimal<7, 2>, %17 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %21 = db.between %18 : !db.nullable<!db.decimal<7, 2>> between %16 : !db.decimal<7, 2>, %14 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %22 = db.or %19, %20, %21 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %22 : !db.nullable<i1>
    } attributes {evaluationCost = 1.500000e+01 : f64, rows = 4303273.0693359375 : f64, selectivity = 0.2958984375 : f64}
    %3 = dbq.scan  {rows = 1.020000e+02 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_store_sk => @store::@s_store_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %4 = dbq.scan  {rows = 1.920800e+06 : f64, table_identifier = "customer_demographics", total_rows = 1.920800e+06 : f64} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = i32}), cd_education_status => @customer_demographics::@cd_education_status({type = !db.nullable<!db.char<20>>}), cd_marital_status => @customer_demographics::@cd_marital_status({type = !db.nullable<!db.char<1>>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.filter %4 (%arg0: !tuples.tuple){
      %14 = db.constant("4 yr Degree") : !db.string
      %15 = db.constant("D") : !db.char<1>
      %16 = db.constant("Primary") : !db.string
      %17 = db.constant("S") : !db.char<1>
      %18 = db.constant("Unknown") : !db.string
      %19 = db.constant("W") : !db.char<1>
      %20 = tuples.getcol %arg0 @customer_demographics::@cd_marital_status : !db.nullable<!db.char<1>>
      %21 = db.compare eq %20 : !db.nullable<!db.char<1>>, %19 : !db.char<1>
      %22 = tuples.getcol %arg0 @customer_demographics::@cd_education_status : !db.nullable<!db.char<20>>
      %23 = db.cast %22 : !db.nullable<!db.char<20>> -> !db.nullable<!db.string>
      %24 = db.compare eq %23 : !db.nullable<!db.string>, %18 : !db.string
      %25 = db.and %21, %24 : !db.nullable<i1>, !db.nullable<i1>
      %26 = db.compare eq %20 : !db.nullable<!db.char<1>>, %17 : !db.char<1>
      %27 = db.compare eq %23 : !db.nullable<!db.string>, %16 : !db.string
      %28 = db.and %26, %27 : !db.nullable<i1>, !db.nullable<i1>
      %29 = db.compare eq %20 : !db.nullable<!db.char<1>>, %15 : !db.char<1>
      %30 = db.compare eq %23 : !db.nullable<!db.string>, %14 : !db.string
      %31 = db.and %29, %30 : !db.nullable<i1>, !db.nullable<i1>
      %32 = db.or %25, %28, %31 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %32 : !db.nullable<i1>
    } attributes {evaluationCost = 3.003000e+03 : f64, rows = 155689.84375 : f64, selectivity = 0.0810546875 : f64}
    %6 = dbq.scan  {pushdown = ["d_year not null", "d_year == 1999", "d_year not null", "d_year not null"], rows = 214.0107421875 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400CF070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.join inner %6, %2  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12607.245320320129 : f64}
    %8 = dbq.join inner %7, %5  on [@store_sales::@ss_cdemo_sk__notnull] = [@customer_demographics::@cd_demo_sk] (%arg0: !tuples.tuple){
      %14 = db.constant("200.00") : !db.decimal<7, 2>
      %15 = db.constant("4 yr Degree") : !db.string
      %16 = db.constant("D") : !db.char<1>
      %17 = db.constant("50.00") : !db.decimal<7, 2>
      %18 = db.constant("Primary") : !db.string
      %19 = db.constant("S") : !db.char<1>
      %20 = db.constant("150.00") : !db.decimal<7, 2>
      %21 = db.constant("100.00") : !db.decimal<7, 2>
      %22 = db.constant("Unknown") : !db.string
      %23 = db.constant("W") : !db.char<1>
      %24 = tuples.getcol %arg0 @customer_demographics::@cd_marital_status : !db.nullable<!db.char<1>>
      %25 = db.compare eq %24 : !db.nullable<!db.char<1>>, %23 : !db.char<1>
      %26 = tuples.getcol %arg0 @customer_demographics::@cd_education_status : !db.nullable<!db.char<20>>
      %27 = db.cast %26 : !db.nullable<!db.char<20>> -> !db.nullable<!db.string>
      %28 = db.compare eq %27 : !db.nullable<!db.string>, %22 : !db.string
      %29 = tuples.getcol %arg0 @store_sales::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
      %30 = db.between %29 : !db.nullable<!db.decimal<7, 2>> between %21 : !db.decimal<7, 2>, %20 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %31 = db.and %25, %28, %30 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      %32 = db.compare eq %24 : !db.nullable<!db.char<1>>, %19 : !db.char<1>
      %33 = db.compare eq %27 : !db.nullable<!db.string>, %18 : !db.string
      %34 = db.between %29 : !db.nullable<!db.decimal<7, 2>> between %17 : !db.decimal<7, 2>, %21 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %35 = db.and %32, %33, %34 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      %36 = db.compare eq %24 : !db.nullable<!db.char<1>>, %16 : !db.char<1>
      %37 = db.compare eq %27 : !db.nullable<!db.string>, %15 : !db.string
      %38 = db.between %29 : !db.nullable<!db.decimal<7, 2>> between %20 : !db.decimal<7, 2>, %14 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %39 = db.and %36, %37, %38 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      %40 = db.or %31, %35, %39 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %40 : !db.nullable<i1>
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1021.8763296743855 : f64}
    %9 = dbq.scan  {pushdown = ["ca_country not null", "ca_country == 'United States'", "ca_country not null", "ca_country not null"], rows = 242431.640625 : f64, table_identifier = "customer_address", total_rows = 2.500000e+05 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = i32}), ca_state => @customer_address::@ca_state({type = !db.nullable<!db.char<2>>})} datasource: "0000FEFF00000400000000000000FEFF00000A0000000000000063615F636F756E74727900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A0000000000000063615F636F756E7472790000010000000000000000000100020000020003000000000000000000030004000D00000000000000556E69746564205374617465730400050000000000000000000500060000000000000000000600FFFFFEFF00000A0000000000000063615F636F756E74727900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A0000000000000063615F636F756E74727900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %10 = dbq.filter %9 (%arg0: !tuples.tuple){
      %14 = db.constant("NE") : !db.char<2>
      %15 = db.constant("OH") : !db.char<2>
      %16 = db.constant("IL") : !db.char<2>
      %17 = db.constant("MN") : !db.char<2>
      %18 = db.constant("TN") : !db.char<2>
      %19 = db.constant("WI") : !db.char<2>
      %20 = db.constant("SD") : !db.char<2>
      %21 = db.constant("NC") : !db.char<2>
      %22 = db.constant("WA") : !db.char<2>
      %23 = tuples.getcol %arg0 @customer_address::@ca_state : !db.nullable<!db.char<2>>
      %24 = db.oneof %23 : !db.nullable<!db.char<2>> ? %22, %21, %20 : !db.char<2>, !db.char<2>, !db.char<2>
      %25 = db.oneof %23 : !db.nullable<!db.char<2>> ? %19, %18, %17 : !db.char<2>, !db.char<2>, !db.char<2>
      %26 = db.oneof %23 : !db.nullable<!db.char<2>> ? %16, %15, %14 : !db.char<2>, !db.char<2>, !db.char<2>
      %27 = db.or %24, %25, %26 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %27 : !db.nullable<i1>
    } attributes {evaluationCost = 3.003000e+03 : f64, rows = 62011.71875 : f64, selectivity = 0.2529296875 : f64}
    %11 = dbq.join inner %8, %10  on [@store_sales::@ss_addr_sk__notnull] = [@customer_address::@ca_address_sk] (%arg0: !tuples.tuple){
      %14 = db.constant(25000 : i32) : !db.decimal<7, 2>
      %15 = db.constant("50.00") : !db.decimal<7, 2>
      %16 = db.constant("NE") : !db.char<2>
      %17 = db.constant("OH") : !db.char<2>
      %18 = db.constant("IL") : !db.char<2>
      %19 = db.constant(3000 : i32) : !db.decimal<7, 2>
      %20 = db.constant("150.00") : !db.decimal<7, 2>
      %21 = db.constant("MN") : !db.char<2>
      %22 = db.constant("TN") : !db.char<2>
      %23 = db.constant("WI") : !db.char<2>
      %24 = db.constant(2000 : i32) : !db.decimal<7, 2>
      %25 = db.constant(0 : i32) : !db.decimal<7, 2>
      %26 = db.constant("SD") : !db.char<2>
      %27 = db.constant("NC") : !db.char<2>
      %28 = db.constant("WA") : !db.char<2>
      %29 = tuples.getcol %arg0 @customer_address::@ca_state : !db.nullable<!db.char<2>>
      %30 = db.oneof %29 : !db.nullable<!db.char<2>> ? %28, %27, %26 : !db.char<2>, !db.char<2>, !db.char<2>
      %31 = tuples.getcol %arg0 @store_sales::@ss_net_profit : !db.nullable<!db.decimal<7, 2>>
      %32 = db.between %31 : !db.nullable<!db.decimal<7, 2>> between %25 : !db.decimal<7, 2>, %24 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %33 = db.and %30, %32 : !db.nullable<i1>, !db.nullable<i1>
      %34 = db.oneof %29 : !db.nullable<!db.char<2>> ? %23, %22, %21 : !db.char<2>, !db.char<2>, !db.char<2>
      %35 = db.between %31 : !db.nullable<!db.decimal<7, 2>> between %20 : !db.decimal<7, 2>, %19 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %36 = db.and %34, %35 : !db.nullable<i1>, !db.nullable<i1>
      %37 = db.oneof %29 : !db.nullable<!db.char<2>> ? %18, %17, %16 : !db.char<2>, !db.char<2>, !db.char<2>
      %38 = db.between %31 : !db.nullable<!db.decimal<7, 2>> between %15 : !db.decimal<7, 2>, %14 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %39 = db.and %37, %38 : !db.nullable<i1>, !db.nullable<i1>
      %40 = db.or %33, %36, %39 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %40 : !db.nullable<i1>
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 253.47323021220109 : f64}
    %12 = dbq.join inner %3, %11  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 253.47323021220109 : f64}
    %13 = dbq.aggregate %12 [] computes : [@tmp_attr::@sum_0({type = !db.nullable<i32>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %14 = relalg.aggrfn sum @store_sales::@ss_quantity %arg0 : !db.nullable<i32>
      tuples.return %14 : !db.nullable<i32>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %13 [@tmp_attr::@sum_0] => ["sum"] : !subop.local_table<[sum_0$0 : !db.nullable<i32>], ["sum"]> {result_id = 0 : i32}
    return
  }
}

