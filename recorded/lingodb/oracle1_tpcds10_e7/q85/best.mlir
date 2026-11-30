module {
  dbq.table @customer_address {columns = {ca_address_sk = i32, ca_state = !db.nullable<!db.char<2>>}, indexes = {customer_address.pk = ["ca_address_sk"]}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = i32, cd_education_status = !db.char<20>, cd_marital_status = !db.char<1>}, indexes = {customer_demographics.pk = ["cd_demo_sk"]}}
  dbq.table @date_dim {columns = {d_date_sk = i32}, indexes = {date_dim.pk = ["d_date_sk"]}}
  dbq.table @reason {columns = {r_reason_desc = !db.nullable<!db.char<100>>, r_reason_sk = i32}, indexes = {reason.pk = ["r_reason_sk"]}}
  dbq.table @web_page {columns = {wp_web_page_sk = i32}, indexes = {web_page.pk = ["wp_web_page_sk"]}}
  dbq.table @web_returns {columns = {wr_fee = !db.nullable<!db.decimal<7, 2>>, wr_item_sk = i32, wr_order_number = i32, wr_reason_sk = i32, wr_refunded_addr_sk = i32, wr_refunded_cash = !db.nullable<!db.decimal<7, 2>>, wr_refunded_cdemo_sk = i32, wr_returning_cdemo_sk = i32}, indexes = {web_returns.pk = ["wr_item_sk", "wr_order_number"]}}
  dbq.table @web_sales {columns = {ws_item_sk = i32, ws_net_profit = !db.nullable<!db.decimal<7, 2>>, ws_order_number = i32, ws_quantity = !db.nullable<i32>, ws_sales_price = !db.nullable<!db.decimal<7, 2>>, ws_sold_date_sk = i32, ws_web_page_sk = i32}, indexes = {web_sales.pk = ["ws_item_sk", "ws_order_number"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["ws_web_page_sk not null", "ws_sold_date_sk not null", "ws_web_page_sk not null", "ws_sold_date_sk not null"], rows = 7190537.126953125 : f64, table_identifier = "web_sales", total_rows = 0x415B74DF80000000 : f64} strategy = full columns: {ws_item_sk => @web_sales::@ws_item_sk({type = i32}), ws_net_profit => @web_sales::@ws_net_profit({type = !db.nullable<!db.decimal<7, 2>>}), ws_order_number => @web_sales::@ws_order_number({type = i32}), ws_quantity => @web_sales::@ws_quantity({type = !db.nullable<i32>}), ws_sales_price => @web_sales::@ws_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk__notnull({type = i32}), ws_web_page_sk => @web_sales::@ws_web_page_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000E0000000000000077735F7765625F706167655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000077735F7765625F706167655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.filter %0 (%arg0: !tuples.tuple){
      %24 = db.constant(250 : i32) : !db.decimal<7, 2>
      %25 = db.constant("50.00") : !db.decimal<7, 2>
      %26 = db.constant(300 : i32) : !db.decimal<7, 2>
      %27 = db.constant("150.00") : !db.decimal<7, 2>
      %28 = db.constant("200.00") : !db.decimal<7, 2>
      %29 = db.constant("100.00") : !db.decimal<7, 2>
      %30 = tuples.getcol %arg0 @web_sales::@ws_net_profit : !db.nullable<!db.decimal<7, 2>>
      %31 = db.between %30 : !db.nullable<!db.decimal<7, 2>> between %29 : !db.decimal<7, 2>, %28 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %32 = db.between %30 : !db.nullable<!db.decimal<7, 2>> between %27 : !db.decimal<7, 2>, %26 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %33 = db.between %30 : !db.nullable<!db.decimal<7, 2>> between %25 : !db.decimal<7, 2>, %24 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %34 = db.or %31, %32, %33 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %34 : !db.nullable<i1>
    } attributes {evaluationCost = 1.500000e+01 : f64, rows = 2.561470e+05 : f64, selectivity = 0.091796875 : f64}
    %2 = dbq.filter %1 (%arg0: !tuples.tuple){
      %24 = db.constant("200.00") : !db.decimal<7, 2>
      %25 = db.constant("50.00") : !db.decimal<7, 2>
      %26 = db.constant("150.00") : !db.decimal<7, 2>
      %27 = db.constant("100.00") : !db.decimal<7, 2>
      %28 = tuples.getcol %arg0 @web_sales::@ws_sales_price : !db.nullable<!db.decimal<7, 2>>
      %29 = db.between %28 : !db.nullable<!db.decimal<7, 2>> between %27 : !db.decimal<7, 2>, %26 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %30 = db.between %28 : !db.nullable<!db.decimal<7, 2>> between %25 : !db.decimal<7, 2>, %27 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %31 = db.between %28 : !db.nullable<!db.decimal<7, 2>> between %26 : !db.decimal<7, 2>, %24 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %32 = db.or %29, %30, %31 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %32 : !db.nullable<i1>
    } attributes {evaluationCost = 1.500000e+01 : f64, rows = 2.561470e+05 : f64, selectivity = 0.392578125 : f64}
    %3 = dbq.scan  {pushdown = ["wr_refunded_cdemo_sk not null", "wr_refunded_addr_sk not null", "wr_reason_sk not null", "wr_returning_cdemo_sk not null", "wr_refunded_cdemo_sk not null", "wr_returning_cdemo_sk not null", "wr_refunded_addr_sk not null", "wr_reason_sk not null"], rows = 657409.2890625 : f64, table_identifier = "web_returns", total_rows = 7.192170e+05 : f64} strategy = full columns: {wr_fee => @web_returns::@wr_fee({type = !db.nullable<!db.decimal<7, 2>>}), wr_item_sk => @web_returns::@wr_item_sk({type = i32}), wr_order_number => @web_returns::@wr_order_number({type = i32}), wr_reason_sk => @web_returns::@wr_reason_sk__notnull({type = i32}), wr_refunded_addr_sk => @web_returns::@wr_refunded_addr_sk__notnull({type = i32}), wr_refunded_cash => @web_returns::@wr_refunded_cash({type = !db.nullable<!db.decimal<7, 2>>}), wr_refunded_cdemo_sk => @web_returns::@wr_refunded_cdemo_sk__notnull({type = i32}), wr_returning_cdemo_sk => @web_returns::@wr_returning_cdemo_sk__notnull({type = i32})} datasource: "0000FEFF00000800000000000000FEFF0000140000000000000077725F726566756E6465645F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000077725F726566756E6465645F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C0000000000000077725F726561736F6E5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000150000000000000077725F72657475726E696E675F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000140000000000000077725F726566756E6465645F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000150000000000000077725F72657475726E696E675F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000077725F726566756E6465645F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C0000000000000077725F726561736F6E5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {rows = 2.000000e+02 : f64, table_identifier = "web_page", total_rows = 2.000000e+02 : f64} strategy = full columns: {wp_web_page_sk => @web_page::@wp_web_page_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.scan  {rows = 7.500000e+01 : f64, table_identifier = "reason", total_rows = 7.500000e+01 : f64} strategy = full columns: {r_reason_desc => @reason::@r_reason_desc({type = !db.nullable<!db.char<100>>}), r_reason_sk => @reason::@r_reason_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %6 = dbq.scan  {pushdown = ["cd_marital_status not null", "cd_education_status not null", "cd_marital_status not null", "cd_education_status not null"], rows = 1.920800e+06 : f64, table_identifier = "customer_demographics", total_rows = 1.920800e+06 : f64} strategy = full columns: {cd_demo_sk => @cd1::@cd_demo_sk({type = i32}), cd_education_status => @cd1::@cd_education_status__notnull({type = !db.char<20>}), cd_marital_status => @cd1::@cd_marital_status__notnull({type = !db.char<1>})} datasource: "0000FEFF00000400000000000000FEFF0000110000000000000063645F6D61726974616C5F73746174757300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000063645F656475636174696F6E5F73746174757300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000110000000000000063645F6D61726974616C5F73746174757300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000063645F656475636174696F6E5F73746174757300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.filter %6 (%arg0: !tuples.tuple){
      %24 = db.constant("2 yr Degree") : !db.string
      %25 = db.constant("M") : !db.char<1>
      %26 = db.constant("Secondary") : !db.string
      %27 = db.constant("D") : !db.char<1>
      %28 = db.constant("Advanced Degree") : !db.string
      %29 = db.constant("U") : !db.char<1>
      %30 = tuples.getcol %arg0 @cd1::@cd_marital_status__notnull : !db.char<1>
      %31 = db.compare eq %30 : !db.char<1>, %29 : !db.char<1>
      %32 = tuples.getcol %arg0 @cd1::@cd_education_status__notnull : !db.char<20>
      %33 = db.as_nullable %32 : !db.char<20> -> <!db.char<20>>
      %34 = db.cast %33 : !db.nullable<!db.char<20>> -> !db.nullable<!db.string>
      %35 = db.compare eq %34 : !db.nullable<!db.string>, %28 : !db.string
      %36 = db.and %31, %35 : i1, !db.nullable<i1>
      %37 = db.compare eq %30 : !db.char<1>, %27 : !db.char<1>
      %38 = db.compare eq %34 : !db.nullable<!db.string>, %26 : !db.string
      %39 = db.and %37, %38 : i1, !db.nullable<i1>
      %40 = db.compare eq %30 : !db.char<1>, %25 : !db.char<1>
      %41 = db.compare eq %34 : !db.nullable<!db.string>, %24 : !db.string
      %42 = db.and %40, %41 : i1, !db.nullable<i1>
      %43 = db.or %36, %39, %42 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %43 : !db.nullable<i1>
    } attributes {evaluationCost = 3.003000e+03 : f64, rows = 1.646400e+05 : f64}
    %8 = dbq.join inner %7, %3  on [@cd1::@cd_demo_sk] = [@web_returns::@wr_refunded_cdemo_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 56427.428571428572 : f64}
    %9 = dbq.scan  {pushdown = ["cd_marital_status not null", "cd_education_status not null", "cd_marital_status not null", "cd_education_status not null"], rows = 1.920800e+06 : f64, table_identifier = "customer_demographics", total_rows = 1.920800e+06 : f64} strategy = full columns: {cd_demo_sk => @cd2::@cd_demo_sk({type = i32}), cd_education_status => @cd2::@cd_education_status__notnull({type = !db.char<20>}), cd_marital_status => @cd2::@cd_marital_status__notnull({type = !db.char<1>})} datasource: "0000FEFF00000400000000000000FEFF0000110000000000000063645F6D61726974616C5F73746174757300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000063645F656475636174696F6E5F73746174757300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000110000000000000063645F6D61726974616C5F73746174757300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000063645F656475636174696F6E5F73746174757300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %10 = dbq.join inner %8, %9  on [@cd1::@cd_education_status__notnull,@cd1::@cd_marital_status__notnull,@web_returns::@wr_returning_cdemo_sk__notnull] = [@cd2::@cd_education_status__notnull,@cd2::@cd_marital_status__notnull,@cd2::@cd_demo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 564.27428571428584 : f64}
    %11 = dbq.scan  {pushdown = ["ca_country not null", "ca_country == 'United States'", "ca_country not null", "ca_country not null"], rows = 242431.640625 : f64, table_identifier = "customer_address", total_rows = 2.500000e+05 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = i32}), ca_state => @customer_address::@ca_state({type = !db.nullable<!db.char<2>>})} datasource: "0000FEFF00000400000000000000FEFF00000A0000000000000063615F636F756E74727900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A0000000000000063615F636F756E7472790000010000000000000000000100020000020003000000000000000000030004000D00000000000000556E69746564205374617465730400050000000000000000000500060000000000000000000600FFFFFEFF00000A0000000000000063615F636F756E74727900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A0000000000000063615F636F756E74727900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %12 = dbq.filter %11 (%arg0: !tuples.tuple){
      %24 = db.constant("GA") : !db.char<2>
      %25 = db.constant("KS") : !db.char<2>
      %26 = db.constant("WI") : !db.char<2>
      %27 = db.constant("MN") : !db.char<2>
      %28 = db.constant("AK") : !db.char<2>
      %29 = db.constant("IN") : !db.char<2>
      %30 = db.constant("MO") : !db.char<2>
      %31 = db.constant("OK") : !db.char<2>
      %32 = db.constant("KY") : !db.char<2>
      %33 = tuples.getcol %arg0 @customer_address::@ca_state : !db.nullable<!db.char<2>>
      %34 = db.oneof %33 : !db.nullable<!db.char<2>> ? %32, %31, %30 : !db.char<2>, !db.char<2>, !db.char<2>
      %35 = db.oneof %33 : !db.nullable<!db.char<2>> ? %29, %28, %27 : !db.char<2>, !db.char<2>, !db.char<2>
      %36 = db.oneof %33 : !db.nullable<!db.char<2>> ? %26, %25, %24 : !db.char<2>, !db.char<2>, !db.char<2>
      %37 = db.or %34, %35, %36 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %37 : !db.nullable<i1>
    } attributes {evaluationCost = 3.003000e+03 : f64, rows = 6.400400e+04 : f64, selectivity = 0.23046875 : f64}
    %13 = dbq.join inner %10, %12  on [@web_returns::@wr_refunded_addr_sk__notnull] = [@customer_address::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 144.46324553142861 : f64}
    %14 = dbq.join inner %5, %13  on [@reason::@r_reason_sk] = [@web_returns::@wr_reason_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 144.46324553142864 : f64}
    %15 = dbq.scan  {pushdown = ["d_year not null", "d_year == 1999", "d_year not null", "d_year not null"], rows = 214.0107421875 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400CF070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %16 = dbq.join inner %15, %2  on [@date_dim::@d_date_sk] = [@web_sales::@ws_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1279.8759052143082 : f64}
    %17 = dbq.join inner %4, %16  on [@web_page::@wp_web_page_sk] = [@web_sales::@ws_web_page_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1279.8759052143082 : f64}
    %18 = dbq.join inner %14, %17  on [@web_returns::@wr_order_number,@web_returns::@wr_item_sk] = [@web_sales::@ws_order_number,@web_sales::@ws_item_sk] (%arg0: !tuples.tuple){
      %24 = db.constant("U") : !db.char<1>
      %25 = db.constant("Advanced Degree") : !db.string
      %26 = db.constant("D") : !db.char<1>
      %27 = db.constant("Secondary") : !db.string
      %28 = db.constant("M") : !db.char<1>
      %29 = db.constant("2 yr Degree") : !db.string
      %30 = db.constant(250 : i32) : !db.decimal<7, 2>
      %31 = db.constant("50.00") : !db.decimal<7, 2>
      %32 = db.constant("GA") : !db.char<2>
      %33 = db.constant("KS") : !db.char<2>
      %34 = db.constant("WI") : !db.char<2>
      %35 = db.constant(300 : i32) : !db.decimal<7, 2>
      %36 = db.constant("150.00") : !db.decimal<7, 2>
      %37 = db.constant("MN") : !db.char<2>
      %38 = db.constant("AK") : !db.char<2>
      %39 = db.constant("IN") : !db.char<2>
      %40 = db.constant("200.00") : !db.decimal<7, 2>
      %41 = db.constant("100.00") : !db.decimal<7, 2>
      %42 = db.constant("MO") : !db.char<2>
      %43 = db.constant("OK") : !db.char<2>
      %44 = db.constant("KY") : !db.char<2>
      %45 = tuples.getcol %arg0 @customer_address::@ca_state : !db.nullable<!db.char<2>>
      %46 = db.oneof %45 : !db.nullable<!db.char<2>> ? %44, %43, %42 : !db.char<2>, !db.char<2>, !db.char<2>
      %47 = tuples.getcol %arg0 @web_sales::@ws_net_profit : !db.nullable<!db.decimal<7, 2>>
      %48 = db.between %47 : !db.nullable<!db.decimal<7, 2>> between %41 : !db.decimal<7, 2>, %40 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %49 = db.and %46, %48 : !db.nullable<i1>, !db.nullable<i1>
      %50 = db.oneof %45 : !db.nullable<!db.char<2>> ? %39, %38, %37 : !db.char<2>, !db.char<2>, !db.char<2>
      %51 = db.between %47 : !db.nullable<!db.decimal<7, 2>> between %36 : !db.decimal<7, 2>, %35 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %52 = db.and %50, %51 : !db.nullable<i1>, !db.nullable<i1>
      %53 = db.oneof %45 : !db.nullable<!db.char<2>> ? %34, %33, %32 : !db.char<2>, !db.char<2>, !db.char<2>
      %54 = db.between %47 : !db.nullable<!db.decimal<7, 2>> between %31 : !db.decimal<7, 2>, %30 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %55 = db.and %53, %54 : !db.nullable<i1>, !db.nullable<i1>
      %56 = db.or %49, %52, %55 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      %57 = tuples.getcol %arg0 @cd1::@cd_marital_status__notnull : !db.char<1>
      %58 = db.compare eq %57 : !db.char<1>, %24 : !db.char<1>
      %59 = tuples.getcol %arg0 @cd1::@cd_education_status__notnull : !db.char<20>
      %60 = db.as_nullable %59 : !db.char<20> -> <!db.char<20>>
      %61 = db.cast %60 : !db.nullable<!db.char<20>> -> !db.nullable<!db.string>
      %62 = db.compare eq %61 : !db.nullable<!db.string>, %25 : !db.string
      %63 = tuples.getcol %arg0 @web_sales::@ws_sales_price : !db.nullable<!db.decimal<7, 2>>
      %64 = db.between %63 : !db.nullable<!db.decimal<7, 2>> between %41 : !db.decimal<7, 2>, %36 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %65 = db.and %58, %62, %64 : i1, !db.nullable<i1>, !db.nullable<i1>
      %66 = db.compare eq %57 : !db.char<1>, %26 : !db.char<1>
      %67 = db.compare eq %61 : !db.nullable<!db.string>, %27 : !db.string
      %68 = db.between %63 : !db.nullable<!db.decimal<7, 2>> between %31 : !db.decimal<7, 2>, %41 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %69 = db.and %66, %67, %68 : i1, !db.nullable<i1>, !db.nullable<i1>
      %70 = db.compare eq %57 : !db.char<1>, %28 : !db.char<1>
      %71 = db.compare eq %61 : !db.nullable<!db.string>, %29 : !db.string
      %72 = db.between %63 : !db.nullable<!db.decimal<7, 2>> between %36 : !db.decimal<7, 2>, %40 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %73 = db.and %70, %71, %72 : i1, !db.nullable<i1>, !db.nullable<i1>
      %74 = db.or %65, %69, %73 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      %75 = db.and %74, %56 : !db.nullable<i1>, !db.nullable<i1>
      tuples.return %75 : !db.nullable<i1>
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 1848.9502714473415 : f64}
    %19 = dbq.aggregate %18 [@reason::@r_reason_desc] computes : [@aggr_rw::@rw0({type = !db.nullable<i32>}),@aggr_rw::@rw1({type = i64}),@aggr_rw::@rw2({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw::@rw3({type = i64}),@aggr_rw::@rw4({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw::@rw5({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %24 = relalg.aggrfn sum @web_sales::@ws_quantity %arg0 : !db.nullable<i32>
      %25 = relalg.aggrfn count @web_sales::@ws_quantity %arg0 : i64
      %26 = relalg.aggrfn sum @web_returns::@wr_refunded_cash %arg0 : !db.nullable<!db.decimal<7, 2>>
      %27 = relalg.aggrfn count @web_returns::@wr_refunded_cash %arg0 : i64
      %28 = relalg.aggrfn sum @web_returns::@wr_fee %arg0 : !db.nullable<!db.decimal<7, 2>>
      %29 = relalg.aggrfn count @web_returns::@wr_fee %arg0 : i64
      tuples.return %24, %25, %26, %27, %28, %29 : !db.nullable<i32>, i64, !db.nullable<!db.decimal<7, 2>>, i64, !db.nullable<!db.decimal<7, 2>>, i64
    } strategy = hash attributes {rows = 1848.9502714473415 : f64}
    %20 = dbq.map %19 computes : [@tmp_attr_u_2::@avg_1({type = !db.nullable<!db.decimal<38, 19>>}),@tmp_attr_u_1::@avg_2({type = !db.nullable<!db.decimal<26, 21>>}),@tmp_attr::@avg_3({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %24 = tuples.getcol %arg0 @aggr_rw::@rw5 : i64
      %25 = tuples.getcol %arg0 @aggr_rw::@rw1 : i64
      %26 = tuples.getcol %arg0 @aggr_rw::@rw2 : !db.nullable<!db.decimal<7, 2>>
      %27 = tuples.getcol %arg0 @aggr_rw::@rw4 : !db.nullable<!db.decimal<7, 2>>
      %28 = tuples.getcol %arg0 @aggr_rw::@rw0 : !db.nullable<i32>
      %29 = tuples.getcol %arg0 @aggr_rw::@rw3 : i64
      %30 = db.cast %28 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %31 = db.cast %25 : i64 -> !db.decimal<19, 0>
      %32 = db.div %30 : !db.nullable<!db.decimal<19, 0>>, %31 : !db.decimal<19, 0>
      %33 = db.cast %29 : i64 -> !db.decimal<19, 0>
      %34 = db.div %26 : !db.nullable<!db.decimal<7, 2>>, %33 : !db.decimal<19, 0>
      %35 = db.cast %24 : i64 -> !db.decimal<19, 0>
      %36 = db.div %27 : !db.nullable<!db.decimal<7, 2>>, %35 : !db.decimal<19, 0>
      tuples.return %32, %34, %36 : !db.nullable<!db.decimal<38, 19>>, !db.nullable<!db.decimal<26, 21>>, !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 1848.9502714473415 : f64}
    %21 = dbq.map %20 computes : [@tmp_attr_u_3::@substr_1({type = !db.nullable<!db.char<100>>})] (%arg0: !tuples.tuple){
      %24 = db.constant(20 : i32) : i32
      %25 = db.constant(1 : i32) : i32
      %26 = tuples.getcol %arg0 @reason::@r_reason_desc : !db.nullable<!db.char<100>>
      %27 = db.runtime_call "Substring"(%26, %25, %24) : (!db.nullable<!db.char<100>>, i32, i32) -> !db.nullable<!db.char<100>>
      tuples.return %27 : !db.nullable<!db.char<100>>
    } attributes {rows = 1848.9502714473415 : f64}
    %22 = dbq.map %21 computes : [@tmp_attr_u_4::@substr_5({type = !db.nullable<!db.char<100>>})] (%arg0: !tuples.tuple){
      %24 = db.constant(20 : i32) : i32
      %25 = db.constant(1 : i32) : i32
      %26 = tuples.getcol %arg0 @reason::@r_reason_desc : !db.nullable<!db.char<100>>
      %27 = db.runtime_call "Substring"(%26, %25, %24) : (!db.nullable<!db.char<100>>, i32, i32) -> !db.nullable<!db.char<100>>
      tuples.return %27 : !db.nullable<!db.char<100>>
    } attributes {rows = 1848.9502714473415 : f64}
    %23 = dbq.topk 100 %22 [(@tmp_attr_u_4::@substr_5,asc),(@tmp_attr_u_2::@avg_1,asc),(@tmp_attr_u_1::@avg_2,asc),(@tmp_attr::@avg_3,asc)] strategy = heap
    dbq.result %23 [@tmp_attr_u_3::@substr_1,@tmp_attr_u_2::@avg_1,@tmp_attr_u_1::@avg_2,@tmp_attr::@avg_3] => ["substr", "avg", "avg", "avg"] : !subop.local_table<[substr_1$0 : !db.nullable<!db.char<100>>, avg_1$0 : !db.nullable<!db.decimal<38, 19>>, avg_2$0 : !db.nullable<!db.decimal<26, 21>>, avg_3$0 : !db.nullable<!db.decimal<26, 21>>], ["substr", "avg", "avg", "avg"]> {result_id = 0 : i32}
    return
  }
}

