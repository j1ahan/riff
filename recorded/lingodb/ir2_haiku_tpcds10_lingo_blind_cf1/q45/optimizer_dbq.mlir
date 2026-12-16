module {
  dbq.table @customer {columns = {c_current_addr_sk = i32, c_customer_sk = i32}}
  dbq.table @customer_address {columns = {ca_address_sk = i32, ca_city = !db.nullable<!db.string>, ca_zip = !db.nullable<!db.char<10>>}}
  dbq.table @date_dim {columns = {d_date_sk = i32, d_qoy = !db.nullable<i32>, d_year = !db.nullable<i32>}}
  dbq.table @item {columns = {i_item_id = !db.char<16>, i_item_sk = i32}}
  dbq.table @web_sales {columns = {ws_bill_customer_sk = i32, ws_item_sk = i32, ws_sales_price = !db.nullable<!db.decimal<7, 2>>, ws_sold_date_sk = !db.nullable<i32>}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["ws_bill_customer_sk not null"], rows = 0x415B74DF80000000 : f64, table_identifier = "web_sales", total_rows = 0x415B74DF80000000 : f64} strategy = full columns: {ws_bill_customer_sk => @web_sales::@ws_bill_customer_sk__notnull({type = i32}), ws_item_sk => @web_sales::@ws_item_sk({type = i32}), ws_sales_price => @web_sales::@ws_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = !db.nullable<i32>})} datasource: "0000FEFF00000100000000000000FEFF0000130000000000000077735F62696C6C5F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["c_current_addr_sk not null"], rows = 5.000000e+05 : f64, table_identifier = "customer", total_rows = 5.000000e+05 : f64} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk__notnull({type = i32}), c_customer_sk => @customer::@c_customer_sk({type = i32})} datasource: "0000FEFF00000100000000000000FEFF00001100000000000000635F63757272656E745F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {rows = 2.500000e+05 : f64, table_identifier = "customer_address", total_rows = 2.500000e+05 : f64, virtual} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = i32}), ca_city => @customer_address::@ca_city({type = !db.nullable<!db.string>}), ca_zip => @customer_address::@ca_zip({type = !db.nullable<!db.char<10>>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.scan  {rows = 7.304900e+04 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32}), d_qoy => @date_dim::@d_qoy({type = !db.nullable<i32>}), d_year => @date_dim::@d_year({type = !db.nullable<i32>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %4 = dbq.filter %3 (%arg0: !tuples.tuple){
      %25 = tuples.getcol %arg0 @date_dim::@d_qoy : !db.nullable<i32>
      %26 = db.isnull %25 : <i32>
      %27 = db.not %26 : i1
      tuples.return %27 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 71.3369140625 : f64, selectivity = 1.000000e+00 : f64}
    %5 = dbq.map %4 computes : [@date_dim::@d_qoy__notnullsel({type = i32})] (%arg0: !tuples.tuple){
      %25 = tuples.getcol %arg0 @date_dim::@d_qoy : !db.nullable<i32>
      %26 = db.nullable_get_val %25 : <i32>
      tuples.return %26 : i32
    }
    %6 = dbq.filter %5 (%arg0: !tuples.tuple){
      %25 = tuples.getcol %arg0 @date_dim::@d_year : !db.nullable<i32>
      %26 = db.isnull %25 : <i32>
      %27 = db.not %26 : i1
      tuples.return %27 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 71.3369140625 : f64}
    %7 = dbq.filter %6 (%arg0: !tuples.tuple){
      %25 = db.constant(2 : i32) : i32
      %26 = tuples.getcol %arg0 @date_dim::@d_qoy__notnullsel : i32
      %27 = db.compare eq %26 : i32, %25 : i32
      tuples.return %27 : i1
    } attributes {evaluationCost = 2.000000e+00 : f64, rows = 71.3369140625 : f64}
    %8 = dbq.filter %7 (%arg0: !tuples.tuple){
      %25 = db.constant(true) : i1
      tuples.return %25 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 71.3369140625 : f64}
    %9 = dbq.filter %8 (%arg0: !tuples.tuple){
      %25 = db.constant(2001 : i32) : i32
      %26 = tuples.getcol %arg0 @date_dim::@d_year : !db.nullable<i32>
      %27 = db.compare eq %26 : !db.nullable<i32>, %25 : i32
      tuples.return %27 : !db.nullable<i1>
    } attributes {evaluationCost = 2.000000e+00 : f64, rows = 71.3369140625 : f64}
    %10 = dbq.map %9 computes : [@date_dim::@d_year__notnullsel({type = i32})] (%arg0: !tuples.tuple){
      %25 = tuples.getcol %arg0 @date_dim::@d_year : !db.nullable<i32>
      %26 = db.nullable_get_val %25 : <i32>
      tuples.return %26 : i32
    }
    %11 = dbq.filter %0 (%arg0: !tuples.tuple){
      %25 = tuples.getcol %arg0 @web_sales::@ws_sold_date_sk : !db.nullable<i32>
      %26 = db.isnull %25 : <i32>
      %27 = db.not %26 : i1
      tuples.return %27 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 0x415B74DF80000000 : f64, selectivity = 1.000000e+00 : f64}
    %12 = dbq.map %11 computes : [@web_sales::@ws_sold_date_sk__notnullsel({type = i32})] (%arg0: !tuples.tuple){
      %25 = tuples.getcol %arg0 @web_sales::@ws_sold_date_sk : !db.nullable<i32>
      %26 = db.nullable_get_val %25 : <i32>
      tuples.return %26 : i32
    }
    %13 = dbq.filter %12 (%arg0: !tuples.tuple){
      %25 = db.constant(true) : i1
      tuples.return %25 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 0x415B74DF80000000 : f64}
    %14 = dbq.join inner %10, %13  on [@date_dim::@d_date_sk] = [@web_sales::@ws_sold_date_sk__notnullsel] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7028.873046875 : f64}
    %15 = dbq.filter %1 (%arg0: !tuples.tuple){
      %25 = db.constant(true) : i1
      tuples.return %25 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 5.000000e+05 : f64}
    %16 = dbq.join inner %14, %15  on [@web_sales::@ws_bill_customer_sk__notnull] = [@customer::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7028.873046875 : f64}
    %17 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_item_id => @item::@i_item_id({type = !db.char<16>}), i_item_sk => @item::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %18 = dbq.join inner %16, %17  on [@web_sales::@ws_item_sk] = [@item::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7028.873046875 : f64}
    %19 = dbq.join inner %2, %18  on [@customer_address::@ca_address_sk] = [@customer::@c_current_addr_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "customer_address.pk", nulls_equal = [0 : i8], rows = 7028.873046875 : f64, table = "customer_address"}
    %20 = dbq.scan  {pushdown = ["i_item_sk in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29)"], rows = 99.609375 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_item_id => @item_u_1::@i_item_id({type = !db.char<16>}), i_item_sk => @item_u_1::@i_item_sk({type = i32})} datasource: "0000FEFF00000100000000000000FEFF00000900000000000000695F6974656D5F736B0000010000000000000000000100020007020003000100000000000000030004000000000000000000040005000100000000000000050006000A0000000000000002000000000000000300000000000000050000000000000007000000000000000B000000000000000D000000000000001100000000000000130000000000000017000000000000001D000000000000000600FFFF0000FFFF0000"
    %21 = dbq.fence %19, %20 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %25 = relalg.markjoin @markjoin::@markattr({type = i1}) %arg0, %arg1 (%arg2: !tuples.tuple){
        tuples.return
      } {impl = "hash", leftHash = [#tuples.columnref<@item::@i_item_id>], nullsEqual = [0 : i8], rightHash = [#tuples.columnref<@item_u_1::@i_item_id>], useHashJoin}
      tuples.return %25 : !tuples.tuplestream
    } attributes {rows = 7028.873046875 : f64}
    %22 = dbq.filter %21 (%arg0: !tuples.tuple){
      %25 = db.constant("81792") : !db.string
      %26 = db.constant("80348") : !db.string
      %27 = db.constant("85460") : !db.string
      %28 = db.constant("85392") : !db.string
      %29 = db.constant("86475") : !db.string
      %30 = db.constant("83405") : !db.string
      %31 = db.constant("88274") : !db.string
      %32 = db.constant("86197") : !db.string
      %33 = db.constant("85669") : !db.string
      %34 = db.constant(5 : i32) : i32
      %35 = db.constant(1 : i32) : i32
      %36 = tuples.getcol %arg0 @customer_address::@ca_zip : !db.nullable<!db.char<10>>
      %37 = db.runtime_call "Substring"(%36, %35, %34) : (!db.nullable<!db.char<10>>, i32, i32) -> !db.nullable<!db.char<10>>
      %38 = db.cast %37 : !db.nullable<!db.char<10>> -> !db.nullable<!db.string>
      %39 = db.oneof %38 : !db.nullable<!db.string> ? %33, %32, %31, %30, %29, %28, %27, %26, %25 : !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string, !db.string
      %40 = tuples.getcol %arg0 @markjoin::@markattr : i1
      %41 = db.or %39, %40 : !db.nullable<i1>, i1
      tuples.return %41 : !db.nullable<i1>
    } attributes {evaluationCost = 1.003000e+03 : f64, rows = 7028.873046875 : f64}
    %23 = dbq.aggregate %22 [@customer_address::@ca_zip,@customer_address::@ca_city] computes : [@tmp_attr_u_1::@sum_1({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %25 = relalg.aggrfn sum @web_sales::@ws_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %25 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 7028.873046875 : f64}
    %24 = dbq.topk 100 %23 [(@customer_address::@ca_zip,asc),(@customer_address::@ca_city,asc)] strategy = heap
    dbq.result %24 [@customer_address::@ca_zip,@customer_address::@ca_city,@tmp_attr_u_1::@sum_1] => ["ca_zip", "ca_city", "sum"] : !subop.local_table<[ca_zip$0 : !db.nullable<!db.char<10>>, ca_city$0 : !db.nullable<!db.string>, sum_1$0 : !db.nullable<!db.decimal<7, 2>>], ["ca_zip", "ca_city", "sum"]> {result_id = 0 : i32}
    return
  }
}

