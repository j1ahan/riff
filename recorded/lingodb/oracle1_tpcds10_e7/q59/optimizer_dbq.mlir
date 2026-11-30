module {
  dbq.table @date_dim {columns = {d_date_sk = i32, d_day_name = !db.nullable<!db.char<9>>, d_week_seq = i32}, indexes = {date_dim.pk = ["d_date_sk"]}}
  dbq.table @store {columns = {s_store_id = !db.char<16>, s_store_name = !db.nullable<!db.string>, s_store_sk = i32}, indexes = {store.pk = ["s_store_sk"]}}
  dbq.table @store_sales {columns = {ss_sales_price = !db.nullable<!db.decimal<7, 2>>, ss_sold_date_sk = i32, ss_store_sk = i32}, indexes = {store_sales.pk = ["ss_item_sk", "ss_ticket_number"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_sold_date_sk not null", "ss_store_sk not null", "ss_store_sk not null"], rows = 27141558.901367188 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_sales_price => @store_sales::@ss_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32}), ss_store_sk => @store_sales::@ss_store_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["d_week_seq not null"], rows = 7.304900e+04 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32}), d_day_name => @date_dim::@d_day_name({type = !db.nullable<!db.char<9>>}), d_week_seq => @date_dim::@d_week_seq__notnull({type = i32})} datasource: "0000FEFF00000100000000000000FEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.join inner %1, %0  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 27141558.901367188 : f64}
    %3 = dbq.map %2 computes : [@aggMap::@tmp_attr_u_7({type = !db.nullable<!db.decimal<7, 2>>}),@aggMap::@tmp_attr_u_8({type = !db.nullable<!db.decimal<7, 2>>}),@aggMap::@tmp_attr_u_9({type = !db.nullable<!db.decimal<7, 2>>}),@aggMap::@tmp_attr_u_10({type = !db.nullable<!db.decimal<7, 2>>}),@aggMap::@tmp_attr_u_11({type = !db.nullable<!db.decimal<7, 2>>}),@aggMap::@tmp_attr_u_12({type = !db.nullable<!db.decimal<7, 2>>}),@aggMap::@tmp_attr_u_13({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %22 = db.constant("Saturday") : !db.string
      %23 = db.constant("Friday") : !db.string
      %24 = db.constant("Thursday") : !db.string
      %25 = db.constant("Wednesday") : !db.char<9>
      %26 = db.constant("Tuesday") : !db.string
      %27 = db.constant("Monday") : !db.string
      %28 = db.constant("Sunday") : !db.string
      %29 = tuples.getcol %arg0 @date_dim::@d_day_name : !db.nullable<!db.char<9>>
      %30 = db.cast %29 : !db.nullable<!db.char<9>> -> !db.nullable<!db.string>
      %31 = db.compare eq %30 : !db.nullable<!db.string>, %28 : !db.string
      %32 = db.derive_truth %31 : !db.nullable<i1>
      %33 = scf.if %32 -> (!db.nullable<!db.decimal<7, 2>>) {
        %52 = tuples.getcol %arg0 @store_sales::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %52 = db.null : <!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      }
      %34 = db.compare eq %30 : !db.nullable<!db.string>, %27 : !db.string
      %35 = db.derive_truth %34 : !db.nullable<i1>
      %36 = scf.if %35 -> (!db.nullable<!db.decimal<7, 2>>) {
        %52 = tuples.getcol %arg0 @store_sales::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %52 = db.null : <!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      }
      %37 = db.compare eq %30 : !db.nullable<!db.string>, %26 : !db.string
      %38 = db.derive_truth %37 : !db.nullable<i1>
      %39 = scf.if %38 -> (!db.nullable<!db.decimal<7, 2>>) {
        %52 = tuples.getcol %arg0 @store_sales::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %52 = db.null : <!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      }
      %40 = db.compare eq %29 : !db.nullable<!db.char<9>>, %25 : !db.char<9>
      %41 = db.derive_truth %40 : !db.nullable<i1>
      %42 = scf.if %41 -> (!db.nullable<!db.decimal<7, 2>>) {
        %52 = tuples.getcol %arg0 @store_sales::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %52 = db.null : <!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      }
      %43 = db.compare eq %30 : !db.nullable<!db.string>, %24 : !db.string
      %44 = db.derive_truth %43 : !db.nullable<i1>
      %45 = scf.if %44 -> (!db.nullable<!db.decimal<7, 2>>) {
        %52 = tuples.getcol %arg0 @store_sales::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %52 = db.null : <!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      }
      %46 = db.compare eq %30 : !db.nullable<!db.string>, %23 : !db.string
      %47 = db.derive_truth %46 : !db.nullable<i1>
      %48 = scf.if %47 -> (!db.nullable<!db.decimal<7, 2>>) {
        %52 = tuples.getcol %arg0 @store_sales::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %52 = db.null : <!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      }
      %49 = db.compare eq %30 : !db.nullable<!db.string>, %22 : !db.string
      %50 = db.derive_truth %49 : !db.nullable<i1>
      %51 = scf.if %50 -> (!db.nullable<!db.decimal<7, 2>>) {
        %52 = tuples.getcol %arg0 @store_sales::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %52 = db.null : <!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      }
      tuples.return %33, %36, %39, %42, %45, %48, %51 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 27141558.901367188 : f64}
    %4 = dbq.aggregate %3 [@date_dim::@d_week_seq__notnull,@store_sales::@ss_store_sk__notnull] computes : [@tmp_attr_u_6::@sum_0({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_5::@sum_1({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_4::@sum_2({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_3::@sum_3({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_2::@sum_4({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_1::@sum_5({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr::@sum_6({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %22 = relalg.aggrfn sum @aggMap::@tmp_attr_u_7 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %23 = relalg.aggrfn sum @aggMap::@tmp_attr_u_8 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %24 = relalg.aggrfn sum @aggMap::@tmp_attr_u_9 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %25 = relalg.aggrfn sum @aggMap::@tmp_attr_u_10 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %26 = relalg.aggrfn sum @aggMap::@tmp_attr_u_11 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %27 = relalg.aggrfn sum @aggMap::@tmp_attr_u_12 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %28 = relalg.aggrfn sum @aggMap::@tmp_attr_u_13 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %22, %23, %24, %25, %26, %27, %28 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 27141558.901367188 : f64}
    %5:2 = dbq.tmp %4 [@tmp_attr_u_1::@sum_5,@date_dim::@d_week_seq__notnull,@tmp_attr_u_4::@sum_2,@tmp_attr_u_5::@sum_1,@tmp_attr_u_2::@sum_4,@tmp_attr_u_6::@sum_0,@store_sales::@ss_store_sk__notnull,@tmp_attr_u_3::@sum_3,@tmp_attr::@sum_6] -> !tuples.tuplestream, !tuples.tuplestream
    %6 = dbq.filter %5#1 (%arg0: !tuples.tuple){
      %22 = db.constant(true) : i1
      tuples.return %22 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 27141558.901367188 : f64}
    %7 = dbq.rename %6 renamed : [@wss_u_10::@d_week_seq__notnull({type = i32})=[@date_dim::@d_week_seq__notnull],@wss_u_11::@ss_store_sk__notnull({type = i32})=[@store_sales::@ss_store_sk__notnull],@wss_u_12::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_6::@sum_0],@wss_u_13::@sum_1({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_5::@sum_1],@wss_u_14::@sum_2({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_4::@sum_2],@wss_u_15::@sum_3({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_3::@sum_3],@wss_u_16::@sum_4({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_2::@sum_4],@wss_u_17::@sum_5({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_1::@sum_5],@wss_u_18::@sum_6({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr::@sum_6]] attributes {rows = 27141558.901367188 : f64}
    %8 = dbq.scan  {rows = 1.020000e+02 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_store_id => @store::@s_store_id({type = !db.char<16>}), s_store_name => @store::@s_store_name({type = !db.nullable<!db.string>}), s_store_sk => @store::@s_store_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %9 = dbq.scan  {pushdown = ["d_week_seq not null", "d_month_seq not null", "d_month_seq >= 1211", "d_month_seq <= 1222", "d_month_seq not null", "d_week_seq not null", "d_month_seq not null"], rows = 285.34765625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_week_seq => @d::@d_week_seq__notnull({type = i32})} datasource: "0000FEFF00000700000000000000FEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000502000300010000000000000003000400BB040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000302000300010000000000000003000400C6040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %10 = dbq.join inner %8, %7  on [@store::@s_store_sk] = [@wss_u_11::@ss_store_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 27141558.901367188 : f64}
    %11 = dbq.join inner %9, %10  on [@d::@d_week_seq__notnull] = [@wss_u_10::@d_week_seq__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 774478021.94764519 : f64}
    %12 = dbq.rename %5#0 renamed : [@wss_u_20::@d_week_seq__notnull({type = i32})=[@date_dim::@d_week_seq__notnull],@wss_u_21::@ss_store_sk__notnull({type = i32})=[@store_sales::@ss_store_sk__notnull],@wss_u_22::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_6::@sum_0],@wss_u_23::@sum_1({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_5::@sum_1],@wss_u_24::@sum_2({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_4::@sum_2],@wss_u_25::@sum_3({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_3::@sum_3],@wss_u_26::@sum_4({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_2::@sum_4],@wss_u_27::@sum_5({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_1::@sum_5],@wss_u_28::@sum_6({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr::@sum_6]] attributes {rows = 27141558.901367188 : f64}
    %13 = dbq.scan  {rows = 1.020000e+02 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_store_id => @store_u_1::@s_store_id({type = !db.char<16>}), s_store_name => @store_u_1::@s_store_name({type = !db.nullable<!db.string>}), s_store_sk => @store_u_1::@s_store_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %14 = dbq.scan  {pushdown = ["d_week_seq not null", "d_month_seq not null", "d_month_seq >= 1223", "d_month_seq <= 1234", "d_month_seq not null", "d_week_seq not null", "d_month_seq not null"], rows = 428.021484375 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_week_seq => @d_u_1::@d_week_seq__notnull({type = i32})} datasource: "0000FEFF00000700000000000000FEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000502000300010000000000000003000400C7040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000302000300010000000000000003000400D2040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %15 = dbq.join inner %13, %12  on [@store_u_1::@s_store_sk] = [@wss_u_21::@ss_store_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 27141558.901367188 : f64}
    %16 = dbq.join inner %14, %15  on [@d_u_1::@d_week_seq__notnull] = [@wss_u_20::@d_week_seq__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1161717032.9214678 : f64}
    %17 = dbq.map %16 computes : [@join::@key0({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %22 = db.constant(52 : i32) : i32
      %23 = tuples.getcol %arg0 @wss_u_20::@d_week_seq__notnull : i32
      %24 = db.as_nullable %23 : i32 -> <i32>
      %25 = db.as_nullable %22 : i32 -> <i32>
      %26 = db.sub %24 : !db.nullable<i32>, %25 : !db.nullable<i32>
      tuples.return %26 : !db.nullable<i32>
    }
    %18 = dbq.join inner %11, %17  on [@store::@s_store_id,@wss_u_10::@d_week_seq__notnull] = [@store_u_1::@s_store_id,@join::@key0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 0x433FF6F1E6C431D4 : f64}
    %19 = dbq.map %18 computes : [@map_u_15::@tmp_attr_u_14({type = !db.nullable<!db.decimal<16, 9>>}),@map_u_15::@tmp_attr_u_15({type = !db.nullable<!db.decimal<16, 9>>}),@map_u_15::@tmp_attr_u_16({type = !db.nullable<!db.decimal<16, 9>>}),@map_u_15::@tmp_attr_u_17({type = !db.nullable<!db.decimal<16, 9>>}),@map_u_15::@tmp_attr_u_18({type = !db.nullable<!db.decimal<16, 9>>}),@map_u_15::@tmp_attr_u_19({type = !db.nullable<!db.decimal<16, 9>>}),@map_u_15::@tmp_attr_u_20({type = !db.nullable<!db.decimal<16, 9>>})] (%arg0: !tuples.tuple){
      %22 = tuples.getcol %arg0 @wss_u_12::@sum_0 : !db.nullable<!db.decimal<7, 2>>
      %23 = tuples.getcol %arg0 @wss_u_22::@sum_0 : !db.nullable<!db.decimal<7, 2>>
      %24 = db.div %22 : !db.nullable<!db.decimal<7, 2>>, %23 : !db.nullable<!db.decimal<7, 2>>
      %25 = tuples.getcol %arg0 @wss_u_13::@sum_1 : !db.nullable<!db.decimal<7, 2>>
      %26 = tuples.getcol %arg0 @wss_u_23::@sum_1 : !db.nullable<!db.decimal<7, 2>>
      %27 = db.div %25 : !db.nullable<!db.decimal<7, 2>>, %26 : !db.nullable<!db.decimal<7, 2>>
      %28 = tuples.getcol %arg0 @wss_u_14::@sum_2 : !db.nullable<!db.decimal<7, 2>>
      %29 = tuples.getcol %arg0 @wss_u_24::@sum_2 : !db.nullable<!db.decimal<7, 2>>
      %30 = db.div %28 : !db.nullable<!db.decimal<7, 2>>, %29 : !db.nullable<!db.decimal<7, 2>>
      %31 = tuples.getcol %arg0 @wss_u_15::@sum_3 : !db.nullable<!db.decimal<7, 2>>
      %32 = tuples.getcol %arg0 @wss_u_25::@sum_3 : !db.nullable<!db.decimal<7, 2>>
      %33 = db.div %31 : !db.nullable<!db.decimal<7, 2>>, %32 : !db.nullable<!db.decimal<7, 2>>
      %34 = tuples.getcol %arg0 @wss_u_16::@sum_4 : !db.nullable<!db.decimal<7, 2>>
      %35 = tuples.getcol %arg0 @wss_u_26::@sum_4 : !db.nullable<!db.decimal<7, 2>>
      %36 = db.div %34 : !db.nullable<!db.decimal<7, 2>>, %35 : !db.nullable<!db.decimal<7, 2>>
      %37 = tuples.getcol %arg0 @wss_u_17::@sum_5 : !db.nullable<!db.decimal<7, 2>>
      %38 = tuples.getcol %arg0 @wss_u_27::@sum_5 : !db.nullable<!db.decimal<7, 2>>
      %39 = db.div %37 : !db.nullable<!db.decimal<7, 2>>, %38 : !db.nullable<!db.decimal<7, 2>>
      %40 = tuples.getcol %arg0 @wss_u_18::@sum_6 : !db.nullable<!db.decimal<7, 2>>
      %41 = tuples.getcol %arg0 @wss_u_28::@sum_6 : !db.nullable<!db.decimal<7, 2>>
      %42 = db.div %40 : !db.nullable<!db.decimal<7, 2>>, %41 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %24, %27, %30, %33, %36, %39, %42 : !db.nullable<!db.decimal<16, 9>>, !db.nullable<!db.decimal<16, 9>>, !db.nullable<!db.decimal<16, 9>>, !db.nullable<!db.decimal<16, 9>>, !db.nullable<!db.decimal<16, 9>>, !db.nullable<!db.decimal<16, 9>>, !db.nullable<!db.decimal<16, 9>>
    } attributes {rows = 0x433FF6F1E6C431D4 : f64}
    %20 = dbq.topk 100 %19 [(@store::@s_store_name,asc),(@store::@s_store_id,asc),(@wss_u_10::@d_week_seq__notnull,asc)] strategy = heap
    %21 = dbq.map %20 computes : [@wss_u_10::@d_week_seq({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %22 = tuples.getcol %arg0 @wss_u_10::@d_week_seq__notnull : i32
      %23 = db.as_nullable %22 : i32 -> <i32>
      tuples.return %23 : !db.nullable<i32>
    }
    dbq.result %21 [@store::@s_store_name,@store::@s_store_id,@wss_u_10::@d_week_seq,@map_u_15::@tmp_attr_u_14,@map_u_15::@tmp_attr_u_15,@map_u_15::@tmp_attr_u_16,@map_u_15::@tmp_attr_u_17,@map_u_15::@tmp_attr_u_18,@map_u_15::@tmp_attr_u_19,@map_u_15::@tmp_attr_u_20] => ["s_store_name1", "s_store_id1", "d_week_seq1", "", "", "", "", "", "", ""] : !subop.local_table<[s_store_name$0 : !db.nullable<!db.string>, s_store_id$0 : !db.char<16>, d_week_seq$0 : !db.nullable<i32>, tmp_attr_u_14$0 : !db.nullable<!db.decimal<16, 9>>, tmp_attr_u_15$0 : !db.nullable<!db.decimal<16, 9>>, tmp_attr_u_16$0 : !db.nullable<!db.decimal<16, 9>>, tmp_attr_u_17$0 : !db.nullable<!db.decimal<16, 9>>, tmp_attr_u_18$0 : !db.nullable<!db.decimal<16, 9>>, tmp_attr_u_19$0 : !db.nullable<!db.decimal<16, 9>>, tmp_attr_u_20$0 : !db.nullable<!db.decimal<16, 9>>], ["s_store_name1", "s_store_id1", "d_week_seq1", "", "", "", "", "", "", ""]> {result_id = 0 : i32}
    return
  }
}

