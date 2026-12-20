module {
  dbq.table @customer_address {columns = {ca_address_sk = i32, ca_state = !db.nullable<!db.char<2>>}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = i32, cd_education_status = !db.nullable<!db.char<20>>, cd_marital_status = !db.nullable<!db.char<1>>}}
  dbq.table @date_dim {columns = {d_date_sk = i32}}
  dbq.table @household_demographics {columns = {hd_demo_sk = i32, hd_dep_count = !db.nullable<i32>}}
  dbq.table @store {columns = {s_store_sk = i32}}
  dbq.table @store_sales {columns = {ss_addr_sk = i32, ss_cdemo_sk = i32, ss_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, ss_ext_wholesale_cost = !db.nullable<!db.decimal<7, 2>>, ss_hdemo_sk = i32, ss_net_profit = !db.nullable<!db.decimal<7, 2>>, ss_quantity = !db.nullable<i32>, ss_sales_price = !db.nullable<!db.decimal<7, 2>>, ss_sold_date_sk = i32, ss_store_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_cdemo_sk not null", "ss_store_sk not null", "ss_addr_sk not null", "ss_hdemo_sk not null", "ss_store_sk not null", "ss_sold_date_sk not null", "ss_hdemo_sk not null", "ss_cdemo_sk not null", "ss_addr_sk not null"], rows = 26579039.545898438 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_addr_sk => @store_sales::@ss_addr_sk__notnull({type = i32}), ss_cdemo_sk => @store_sales::@ss_cdemo_sk__notnull({type = i32}), ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_ext_wholesale_cost => @store_sales::@ss_ext_wholesale_cost({type = !db.nullable<!db.decimal<7, 2>>}), ss_hdemo_sk => @store_sales::@ss_hdemo_sk__notnull({type = i32}), ss_net_profit => @store_sales::@ss_net_profit({type = !db.nullable<!db.decimal<7, 2>>}), ss_quantity => @store_sales::@ss_quantity({type = !db.nullable<i32>}), ss_sales_price => @store_sales::@ss_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32}), ss_store_sk => @store_sales::@ss_store_sk__notnull({type = i32})} datasource: "0000FEFF00000A00000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A0000000000000073735F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F6864656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F6864656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A0000000000000073735F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.filter %0 (%arg0: !tuples.tuple){
      %18 = db.constant(250 : i32) : !db.decimal<7, 2>
      %19 = db.constant("50.00") : !db.decimal<7, 2>
      %20 = db.constant(300 : i32) : !db.decimal<7, 2>
      %21 = db.constant("150.00") : !db.decimal<7, 2>
      %22 = db.constant("200.00") : !db.decimal<7, 2>
      %23 = db.constant("100.00") : !db.decimal<7, 2>
      %24 = tuples.getcol %arg0 @store_sales::@ss_net_profit : !db.nullable<!db.decimal<7, 2>>
      %25 = db.between %24 : !db.nullable<!db.decimal<7, 2>> between %23 : !db.decimal<7, 2>, %22 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %26 = db.between %24 : !db.nullable<!db.decimal<7, 2>> between %21 : !db.decimal<7, 2>, %20 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %27 = db.between %24 : !db.nullable<!db.decimal<7, 2>> between %19 : !db.decimal<7, 2>, %18 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %28 = db.or %25, %26, %27 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %28 : !db.nullable<i1>
    } attributes {evaluationCost = 1.500000e+01 : f64, rows = 1096912.7431640625 : f64, selectivity = 0.0771484375 : f64}
    %2 = dbq.filter %1 (%arg0: !tuples.tuple){
      %18 = db.constant("200.00") : !db.decimal<7, 2>
      %19 = db.constant("50.00") : !db.decimal<7, 2>
      %20 = db.constant("150.00") : !db.decimal<7, 2>
      %21 = db.constant("100.00") : !db.decimal<7, 2>
      %22 = tuples.getcol %arg0 @store_sales::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
      %23 = db.between %22 : !db.nullable<!db.decimal<7, 2>> between %21 : !db.decimal<7, 2>, %20 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %24 = db.between %22 : !db.nullable<!db.decimal<7, 2>> between %19 : !db.decimal<7, 2>, %21 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %25 = db.between %22 : !db.nullable<!db.decimal<7, 2>> between %20 : !db.decimal<7, 2>, %18 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %26 = db.or %23, %24, %25 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %26 : !db.nullable<i1>
    } attributes {evaluationCost = 1.500000e+01 : f64, rows = 1096912.7431640625 : f64, selectivity = 0.294921875 : f64}
    %3 = dbq.scan  {rows = 1.020000e+02 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_store_sk => @store::@s_store_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %4 = dbq.scan  {rows = 1.920800e+06 : f64, table_identifier = "customer_demographics", total_rows = 1.920800e+06 : f64, virtual} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = i32}), cd_education_status => @customer_demographics::@cd_education_status({type = !db.nullable<!db.char<20>>}), cd_marital_status => @customer_demographics::@cd_marital_status({type = !db.nullable<!db.char<1>>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.scan  {pushdown = ["d_year not null", "d_year == 2001", "d_year not null", "d_year not null"], rows = 285.34765625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400D1070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.join inner %5, %2  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4284.8154029846191 : f64}
    %7 = dbq.join inner %4, %6  on [@customer_demographics::@cd_demo_sk] = [@store_sales::@ss_cdemo_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "customer_demographics.pk", nulls_equal = [0 : i8], rows = 439.36095440760255 : f64, table = "customer_demographics"}
    %8 = dbq.filter %7 (%arg0: !tuples.tuple){
      %18 = db.constant("4 yr Degree") : !db.string
      %19 = db.constant("S") : !db.char<1>
      %20 = db.constant("Primary") : !db.string
      %21 = db.constant("U") : !db.char<1>
      %22 = db.constant("Advanced Degree") : !db.string
      %23 = db.constant("W") : !db.char<1>
      %24 = tuples.getcol %arg0 @customer_demographics::@cd_marital_status : !db.nullable<!db.char<1>>
      %25 = db.compare eq %24 : !db.nullable<!db.char<1>>, %23 : !db.char<1>
      %26 = tuples.getcol %arg0 @customer_demographics::@cd_education_status : !db.nullable<!db.char<20>>
      %27 = db.cast %26 : !db.nullable<!db.char<20>> -> !db.nullable<!db.string>
      %28 = db.compare eq %27 : !db.nullable<!db.string>, %22 : !db.string
      %29 = db.and %25, %28 : !db.nullable<i1>, !db.nullable<i1>
      %30 = db.compare eq %24 : !db.nullable<!db.char<1>>, %21 : !db.char<1>
      %31 = db.compare eq %27 : !db.nullable<!db.string>, %20 : !db.string
      %32 = db.and %30, %31 : !db.nullable<i1>, !db.nullable<i1>
      %33 = db.compare eq %24 : !db.nullable<!db.char<1>>, %19 : !db.char<1>
      %34 = db.compare eq %27 : !db.nullable<!db.string>, %18 : !db.string
      %35 = db.and %33, %34 : !db.nullable<i1>, !db.nullable<i1>
      %36 = db.or %29, %32, %35 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %36 : !db.nullable<i1>
    } attributes {evaluationCost = 3.003000e+03 : f64, rows = 196957.03125 : f64, selectivity = 0.1025390625 : f64}
    %9 = dbq.scan  {pushdown = ["ca_country not null", "ca_country == 'United States'", "ca_country not null", "ca_country not null"], rows = 240478.515625 : f64, table_identifier = "customer_address", total_rows = 2.500000e+05 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = i32}), ca_state => @customer_address::@ca_state({type = !db.nullable<!db.char<2>>})} datasource: "0000FEFF00000400000000000000FEFF00000A0000000000000063615F636F756E74727900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A0000000000000063615F636F756E7472790000010000000000000000000100020000020003000000000000000000030004000D00000000000000556E69746564205374617465730400050000000000000000000500060000000000000000000600FFFFFEFF00000A0000000000000063615F636F756E74727900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A0000000000000063615F636F756E74727900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %10 = dbq.filter %9 (%arg0: !tuples.tuple){
      %18 = db.constant("FL") : !db.char<2>
      %19 = db.constant("AL") : !db.char<2>
      %20 = db.constant("TN") : !db.char<2>
      %21 = db.constant("ME") : !db.char<2>
      %22 = db.constant("GA") : !db.char<2>
      %23 = db.constant("ID") : !db.char<2>
      %24 = db.constant("NC") : !db.char<2>
      %25 = db.constant("IN") : !db.char<2>
      %26 = db.constant("NE") : !db.char<2>
      %27 = tuples.getcol %arg0 @customer_address::@ca_state : !db.nullable<!db.char<2>>
      %28 = db.oneof %27 : !db.nullable<!db.char<2>> ? %26, %25, %24 : !db.char<2>, !db.char<2>, !db.char<2>
      %29 = db.oneof %27 : !db.nullable<!db.char<2>> ? %23, %22, %21 : !db.char<2>, !db.char<2>, !db.char<2>
      %30 = db.oneof %27 : !db.nullable<!db.char<2>> ? %20, %19, %18 : !db.char<2>, !db.char<2>, !db.char<2>
      %31 = db.or %28, %29, %30 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %31 : !db.nullable<i1>
    } attributes {evaluationCost = 3.003000e+03 : f64, rows = 49316.40625 : f64, selectivity = 0.1982421875 : f64}
    %11 = dbq.join inner %8, %10  on [@store_sales::@ss_addr_sk__notnull] = [@customer_address::@ca_address_sk] (%arg0: !tuples.tuple){
      %18 = db.constant(250 : i32) : !db.decimal<7, 2>
      %19 = db.constant("50.00") : !db.decimal<7, 2>
      %20 = db.constant("FL") : !db.char<2>
      %21 = db.constant("AL") : !db.char<2>
      %22 = db.constant("TN") : !db.char<2>
      %23 = db.constant(300 : i32) : !db.decimal<7, 2>
      %24 = db.constant("150.00") : !db.decimal<7, 2>
      %25 = db.constant("ME") : !db.char<2>
      %26 = db.constant("GA") : !db.char<2>
      %27 = db.constant("ID") : !db.char<2>
      %28 = db.constant("200.00") : !db.decimal<7, 2>
      %29 = db.constant("100.00") : !db.decimal<7, 2>
      %30 = db.constant("NC") : !db.char<2>
      %31 = db.constant("IN") : !db.char<2>
      %32 = db.constant("NE") : !db.char<2>
      %33 = tuples.getcol %arg0 @customer_address::@ca_state : !db.nullable<!db.char<2>>
      %34 = db.oneof %33 : !db.nullable<!db.char<2>> ? %32, %31, %30 : !db.char<2>, !db.char<2>, !db.char<2>
      %35 = tuples.getcol %arg0 @store_sales::@ss_net_profit : !db.nullable<!db.decimal<7, 2>>
      %36 = db.between %35 : !db.nullable<!db.decimal<7, 2>> between %29 : !db.decimal<7, 2>, %28 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %37 = db.and %34, %36 : !db.nullable<i1>, !db.nullable<i1>
      %38 = db.oneof %33 : !db.nullable<!db.char<2>> ? %27, %26, %25 : !db.char<2>, !db.char<2>, !db.char<2>
      %39 = db.between %35 : !db.nullable<!db.decimal<7, 2>> between %24 : !db.decimal<7, 2>, %23 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %40 = db.and %38, %39 : !db.nullable<i1>, !db.nullable<i1>
      %41 = db.oneof %33 : !db.nullable<!db.char<2>> ? %22, %21, %20 : !db.char<2>, !db.char<2>, !db.char<2>
      %42 = db.between %35 : !db.nullable<!db.decimal<7, 2>> between %19 : !db.decimal<7, 2>, %18 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %43 = db.and %41, %42 : !db.nullable<i1>, !db.nullable<i1>
      %44 = db.or %37, %40, %43 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %44 : !db.nullable<i1>
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 86.670813271812207 : f64}
    %12 = dbq.scan  {rows = 7.200000e+03 : f64, table_identifier = "household_demographics", total_rows = 7.200000e+03 : f64} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = i32}), hd_dep_count => @household_demographics::@hd_dep_count({type = !db.nullable<i32>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %13 = dbq.filter %12 (%arg0: !tuples.tuple){
      %18 = db.constant(1 : i32) : i32
      %19 = db.constant(3 : i32) : i32
      %20 = tuples.getcol %arg0 @household_demographics::@hd_dep_count : !db.nullable<i32>
      %21 = db.compare eq %20 : !db.nullable<i32>, %19 : i32
      %22 = db.compare eq %20 : !db.nullable<i32>, %18 : i32
      %23 = db.compare eq %20 : !db.nullable<i32>, %18 : i32
      %24 = db.or %21, %22, %23 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %24 : !db.nullable<i1>
    } attributes {evaluationCost = 9.000000e+00 : f64, rows = 1476.5625 : f64, selectivity = 0.205078125 : f64}
    %14 = dbq.join inner %11, %13  on [@store_sales::@ss_hdemo_sk__notnull] = [@household_demographics::@hd_demo_sk] (%arg0: !tuples.tuple){
      %18 = db.constant("W") : !db.char<1>
      %19 = db.constant("Advanced Degree") : !db.string
      %20 = db.constant("100.00") : !db.decimal<7, 2>
      %21 = db.constant("150.00") : !db.decimal<7, 2>
      %22 = db.constant(3 : i32) : i32
      %23 = db.constant("U") : !db.char<1>
      %24 = db.constant("Primary") : !db.string
      %25 = db.constant("50.00") : !db.decimal<7, 2>
      %26 = db.constant(1 : i32) : i32
      %27 = db.constant("S") : !db.char<1>
      %28 = db.constant("4 yr Degree") : !db.string
      %29 = db.constant("200.00") : !db.decimal<7, 2>
      %30 = tuples.getcol %arg0 @customer_demographics::@cd_marital_status : !db.nullable<!db.char<1>>
      %31 = db.compare eq %30 : !db.nullable<!db.char<1>>, %18 : !db.char<1>
      %32 = tuples.getcol %arg0 @customer_demographics::@cd_education_status : !db.nullable<!db.char<20>>
      %33 = db.cast %32 : !db.nullable<!db.char<20>> -> !db.nullable<!db.string>
      %34 = db.compare eq %33 : !db.nullable<!db.string>, %19 : !db.string
      %35 = tuples.getcol %arg0 @store_sales::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
      %36 = db.between %35 : !db.nullable<!db.decimal<7, 2>> between %20 : !db.decimal<7, 2>, %21 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %37 = tuples.getcol %arg0 @household_demographics::@hd_dep_count : !db.nullable<i32>
      %38 = db.compare eq %37 : !db.nullable<i32>, %22 : i32
      %39 = db.and %31, %34, %36, %38 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      %40 = db.compare eq %30 : !db.nullable<!db.char<1>>, %23 : !db.char<1>
      %41 = db.compare eq %33 : !db.nullable<!db.string>, %24 : !db.string
      %42 = db.between %35 : !db.nullable<!db.decimal<7, 2>> between %25 : !db.decimal<7, 2>, %20 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %43 = db.compare eq %37 : !db.nullable<i32>, %26 : i32
      %44 = db.and %40, %41, %42, %43 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      %45 = db.compare eq %30 : !db.nullable<!db.char<1>>, %27 : !db.char<1>
      %46 = db.compare eq %33 : !db.nullable<!db.string>, %28 : !db.string
      %47 = db.between %35 : !db.nullable<!db.decimal<7, 2>> between %21 : !db.decimal<7, 2>, %29 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %48 = db.and %45, %46, %47, %43 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      %49 = db.or %39, %44, %48 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %49 : !db.nullable<i1>
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 17.774287878008362 : f64}
    %15 = dbq.join inner %14, %3  on [@store_sales::@ss_store_sk__notnull] = [@store::@s_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 17.774287878008362 : f64}
    %16 = dbq.aggregate %15 [] computes : [@tmp_attr::@sum_3({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw::@rw0({type = !db.nullable<i32>}),@aggr_rw::@rw1({type = i64}),@aggr_rw::@rw2({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw::@rw3({type = i64}),@aggr_rw::@rw4({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw::@rw5({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %18 = relalg.aggrfn sum @store_sales::@ss_quantity %arg0 : !db.nullable<i32>
      %19 = relalg.aggrfn count @store_sales::@ss_quantity %arg0 : i64
      %20 = relalg.aggrfn sum @store_sales::@ss_ext_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      %21 = relalg.aggrfn count @store_sales::@ss_ext_sales_price %arg0 : i64
      %22 = relalg.aggrfn sum @store_sales::@ss_ext_wholesale_cost %arg0 : !db.nullable<!db.decimal<7, 2>>
      %23 = relalg.aggrfn count @store_sales::@ss_ext_wholesale_cost %arg0 : i64
      tuples.return %22, %18, %19, %20, %21, %22, %23 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<i32>, i64, !db.nullable<!db.decimal<7, 2>>, i64, !db.nullable<!db.decimal<7, 2>>, i64
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %17 = dbq.map %16 computes : [@tmp_attr_u_3::@avg_0({type = !db.nullable<!db.decimal<38, 19>>}),@tmp_attr_u_2::@avg_1({type = !db.nullable<!db.decimal<26, 21>>}),@tmp_attr_u_1::@avg_2({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %18 = tuples.getcol %arg0 @aggr_rw::@rw4 : !db.nullable<!db.decimal<7, 2>>
      %19 = tuples.getcol %arg0 @aggr_rw::@rw1 : i64
      %20 = tuples.getcol %arg0 @aggr_rw::@rw0 : !db.nullable<i32>
      %21 = tuples.getcol %arg0 @aggr_rw::@rw2 : !db.nullable<!db.decimal<7, 2>>
      %22 = tuples.getcol %arg0 @aggr_rw::@rw3 : i64
      %23 = tuples.getcol %arg0 @aggr_rw::@rw5 : i64
      %24 = db.cast %20 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %25 = db.cast %19 : i64 -> !db.decimal<19, 0>
      %26 = db.div %24 : !db.nullable<!db.decimal<19, 0>>, %25 : !db.decimal<19, 0>
      %27 = db.cast %22 : i64 -> !db.decimal<19, 0>
      %28 = db.div %21 : !db.nullable<!db.decimal<7, 2>>, %27 : !db.decimal<19, 0>
      %29 = db.cast %23 : i64 -> !db.decimal<19, 0>
      %30 = db.div %18 : !db.nullable<!db.decimal<7, 2>>, %29 : !db.decimal<19, 0>
      tuples.return %26, %28, %30 : !db.nullable<!db.decimal<38, 19>>, !db.nullable<!db.decimal<26, 21>>, !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 1.000000e+00 : f64}
    dbq.result %17 [@tmp_attr_u_3::@avg_0,@tmp_attr_u_2::@avg_1,@tmp_attr_u_1::@avg_2,@tmp_attr::@sum_3] => ["avg", "avg", "avg", "sum"] : !subop.local_table<[avg_0$0 : !db.nullable<!db.decimal<38, 19>>, avg_1$0 : !db.nullable<!db.decimal<26, 21>>, avg_2$0 : !db.nullable<!db.decimal<26, 21>>, sum_3$0 : !db.nullable<!db.decimal<7, 2>>], ["avg", "avg", "avg", "sum"]> {result_id = 0 : i32}
    return
  }
}

