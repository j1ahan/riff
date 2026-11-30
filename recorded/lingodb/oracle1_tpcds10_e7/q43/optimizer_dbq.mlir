module {
  dbq.table @date_dim {columns = {d_date_sk = i32, d_day_name = !db.nullable<!db.char<9>>}, indexes = {date_dim.pk = ["d_date_sk"]}}
  dbq.table @store {columns = {s_store_id = !db.char<16>, s_store_name = !db.nullable<!db.string>, s_store_sk = i32}, indexes = {store.pk = ["s_store_sk"]}}
  dbq.table @store_sales {columns = {ss_sales_price = !db.nullable<!db.decimal<7, 2>>, ss_sold_date_sk = i32, ss_store_sk = i32}, indexes = {store_sales.pk = ["ss_item_sk", "ss_ticket_number"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["d_year not null", "d_year == 2000", "d_year not null", "d_year not null"], rows = 285.34765625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32}), d_day_name => @date_dim::@d_day_name({type = !db.nullable<!db.char<9>>})} datasource: "0000FEFF00000400000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400D0070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_store_sk not null", "ss_sold_date_sk not null", "ss_store_sk not null"], rows = 27141558.901367188 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_sales_price => @store_sales::@ss_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32}), ss_store_sk => @store_sales::@ss_store_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["s_gmt_offset not null", "s_gmt_offset == -6", "s_gmt_offset not null", "s_gmt_offset not null"], rows = 7.100000e+01 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_store_id => @store::@s_store_id({type = !db.char<16>}), s_store_name => @store::@s_store_name({type = !db.nullable<!db.string>}), s_store_sk => @store::@s_store_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000C00000000000000735F676D745F6F666673657400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000735F676D745F6F6666736574000001000000000000000000010002000002000300010000000000000003000400FAFFFFFFFFFFFFFF0400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000735F676D745F6F666673657400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000735F676D745F6F666673657400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.join inner %0, %1  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 106021.71445846558 : f64}
    %4 = dbq.join inner %2, %3  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 73799.428691677022 : f64}
    %5 = dbq.map %4 computes : [@aggMap::@tmp_attr_u_7({type = !db.nullable<!db.decimal<7, 2>>}),@aggMap::@tmp_attr_u_8({type = !db.nullable<!db.decimal<7, 2>>}),@aggMap::@tmp_attr_u_9({type = !db.nullable<!db.decimal<7, 2>>}),@aggMap::@tmp_attr_u_10({type = !db.nullable<!db.decimal<7, 2>>}),@aggMap::@tmp_attr_u_11({type = !db.nullable<!db.decimal<7, 2>>}),@aggMap::@tmp_attr_u_12({type = !db.nullable<!db.decimal<7, 2>>}),@aggMap::@tmp_attr_u_13({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %8 = db.constant("Saturday") : !db.string
      %9 = db.constant("Friday") : !db.string
      %10 = db.constant("Thursday") : !db.string
      %11 = db.constant("Wednesday") : !db.char<9>
      %12 = db.constant("Tuesday") : !db.string
      %13 = db.constant("Monday") : !db.string
      %14 = db.constant("Sunday") : !db.string
      %15 = tuples.getcol %arg0 @date_dim::@d_day_name : !db.nullable<!db.char<9>>
      %16 = db.cast %15 : !db.nullable<!db.char<9>> -> !db.nullable<!db.string>
      %17 = db.compare eq %16 : !db.nullable<!db.string>, %14 : !db.string
      %18 = db.derive_truth %17 : !db.nullable<i1>
      %19 = scf.if %18 -> (!db.nullable<!db.decimal<7, 2>>) {
        %38 = tuples.getcol %arg0 @store_sales::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
        scf.yield %38 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %38 = db.null : <!db.decimal<7, 2>>
        scf.yield %38 : !db.nullable<!db.decimal<7, 2>>
      }
      %20 = db.compare eq %16 : !db.nullable<!db.string>, %13 : !db.string
      %21 = db.derive_truth %20 : !db.nullable<i1>
      %22 = scf.if %21 -> (!db.nullable<!db.decimal<7, 2>>) {
        %38 = tuples.getcol %arg0 @store_sales::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
        scf.yield %38 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %38 = db.null : <!db.decimal<7, 2>>
        scf.yield %38 : !db.nullable<!db.decimal<7, 2>>
      }
      %23 = db.compare eq %16 : !db.nullable<!db.string>, %12 : !db.string
      %24 = db.derive_truth %23 : !db.nullable<i1>
      %25 = scf.if %24 -> (!db.nullable<!db.decimal<7, 2>>) {
        %38 = tuples.getcol %arg0 @store_sales::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
        scf.yield %38 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %38 = db.null : <!db.decimal<7, 2>>
        scf.yield %38 : !db.nullable<!db.decimal<7, 2>>
      }
      %26 = db.compare eq %15 : !db.nullable<!db.char<9>>, %11 : !db.char<9>
      %27 = db.derive_truth %26 : !db.nullable<i1>
      %28 = scf.if %27 -> (!db.nullable<!db.decimal<7, 2>>) {
        %38 = tuples.getcol %arg0 @store_sales::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
        scf.yield %38 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %38 = db.null : <!db.decimal<7, 2>>
        scf.yield %38 : !db.nullable<!db.decimal<7, 2>>
      }
      %29 = db.compare eq %16 : !db.nullable<!db.string>, %10 : !db.string
      %30 = db.derive_truth %29 : !db.nullable<i1>
      %31 = scf.if %30 -> (!db.nullable<!db.decimal<7, 2>>) {
        %38 = tuples.getcol %arg0 @store_sales::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
        scf.yield %38 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %38 = db.null : <!db.decimal<7, 2>>
        scf.yield %38 : !db.nullable<!db.decimal<7, 2>>
      }
      %32 = db.compare eq %16 : !db.nullable<!db.string>, %9 : !db.string
      %33 = db.derive_truth %32 : !db.nullable<i1>
      %34 = scf.if %33 -> (!db.nullable<!db.decimal<7, 2>>) {
        %38 = tuples.getcol %arg0 @store_sales::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
        scf.yield %38 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %38 = db.null : <!db.decimal<7, 2>>
        scf.yield %38 : !db.nullable<!db.decimal<7, 2>>
      }
      %35 = db.compare eq %16 : !db.nullable<!db.string>, %8 : !db.string
      %36 = db.derive_truth %35 : !db.nullable<i1>
      %37 = scf.if %36 -> (!db.nullable<!db.decimal<7, 2>>) {
        %38 = tuples.getcol %arg0 @store_sales::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
        scf.yield %38 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %38 = db.null : <!db.decimal<7, 2>>
        scf.yield %38 : !db.nullable<!db.decimal<7, 2>>
      }
      tuples.return %19, %22, %25, %28, %31, %34, %37 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 73799.428691677022 : f64}
    %6 = dbq.aggregate %5 [@store::@s_store_name,@store::@s_store_id] computes : [@tmp_attr_u_6::@sum_0({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_5::@sum_1({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_4::@sum_2({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_3::@sum_3({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_2::@sum_4({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_1::@sum_5({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr::@sum_6({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %8 = relalg.aggrfn sum @aggMap::@tmp_attr_u_7 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %9 = relalg.aggrfn sum @aggMap::@tmp_attr_u_8 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %10 = relalg.aggrfn sum @aggMap::@tmp_attr_u_9 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %11 = relalg.aggrfn sum @aggMap::@tmp_attr_u_10 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %12 = relalg.aggrfn sum @aggMap::@tmp_attr_u_11 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %13 = relalg.aggrfn sum @aggMap::@tmp_attr_u_12 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %14 = relalg.aggrfn sum @aggMap::@tmp_attr_u_13 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %8, %9, %10, %11, %12, %13, %14 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 73799.428691677022 : f64}
    %7 = dbq.topk 100 %6 [(@store::@s_store_name,asc),(@store::@s_store_id,asc),(@tmp_attr_u_6::@sum_0,asc),(@tmp_attr_u_5::@sum_1,asc),(@tmp_attr_u_4::@sum_2,asc),(@tmp_attr_u_3::@sum_3,asc),(@tmp_attr_u_2::@sum_4,asc),(@tmp_attr_u_1::@sum_5,asc),(@tmp_attr::@sum_6,asc)] strategy = heap
    dbq.result %7 [@store::@s_store_name,@store::@s_store_id,@tmp_attr_u_6::@sum_0,@tmp_attr_u_5::@sum_1,@tmp_attr_u_4::@sum_2,@tmp_attr_u_3::@sum_3,@tmp_attr_u_2::@sum_4,@tmp_attr_u_1::@sum_5,@tmp_attr::@sum_6] => ["s_store_name", "s_store_id", "sun_sales", "mon_sales", "tue_sales", "wed_sales", "thu_sales", "fri_sales", "sat_sales"] : !subop.local_table<[s_store_name$0 : !db.nullable<!db.string>, s_store_id$0 : !db.char<16>, sum_0$0 : !db.nullable<!db.decimal<7, 2>>, sum_1$0 : !db.nullable<!db.decimal<7, 2>>, sum_2$0 : !db.nullable<!db.decimal<7, 2>>, sum_3$0 : !db.nullable<!db.decimal<7, 2>>, sum_4$0 : !db.nullable<!db.decimal<7, 2>>, sum_5$0 : !db.nullable<!db.decimal<7, 2>>, sum_6$0 : !db.nullable<!db.decimal<7, 2>>], ["s_store_name", "s_store_id", "sun_sales", "mon_sales", "tue_sales", "wed_sales", "thu_sales", "fri_sales", "sat_sales"]> {result_id = 0 : i32}
    return
  }
}

