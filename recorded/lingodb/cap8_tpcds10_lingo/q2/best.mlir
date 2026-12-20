module {
  dbq.table @catalog_sales {columns = {cs_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, cs_sold_date_sk = i32}}
  dbq.table @date_dim {columns = {d_date_sk = i32, d_day_name = !db.nullable<!db.char<9>>, d_week_seq = i32}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, ws_sold_date_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["d_week_seq not null", "d_year not null", "d_year == 1998", "d_year not null", "d_week_seq not null", "d_year not null"], rows = 428.021484375 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_week_seq => @date_dim_u_1::@d_week_seq__notnull({type = i32})} datasource: "0000FEFF00000600000000000000FEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400CE070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["d_week_seq not null"], rows = 7.304900e+04 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32}), d_day_name => @date_dim::@d_day_name({type = !db.nullable<!db.char<9>>}), d_week_seq => @date_dim::@d_week_seq__notnull({type = i32})} datasource: "0000FEFF00000100000000000000FEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["ws_sold_date_sk not null", "ws_sold_date_sk not null"], rows = 0x415B74DF80000000 : f64, table_identifier = "web_sales", total_rows = 0x415B74DF80000000 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.map %2 computes : [@web_sales::@ws_sold_date_sk({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %22 = tuples.getcol %arg0 @web_sales::@ws_sold_date_sk__notnull : i32
      %23 = db.as_nullable %22 : i32 -> <i32>
      tuples.return %23 : !db.nullable<i32>
    }
    %4 = dbq.scan  {pushdown = ["cs_sold_date_sk not null", "cs_sold_date_sk not null"], rows = 14330942.342773438 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.map %4 computes : [@catalog_sales::@cs_sold_date_sk({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %22 = tuples.getcol %arg0 @catalog_sales::@cs_sold_date_sk__notnull : i32
      %23 = db.as_nullable %22 : i32 -> <i32>
      tuples.return %23 : !db.nullable<i32>
    }
    %6 = dbq.fence %3, %5 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %22 = relalg.union all %arg0, %arg1  mapping: {@setop::@ws_sold_date_sk({type = !db.nullable<i32>})=[@web_sales::@ws_sold_date_sk,@catalog_sales::@cs_sold_date_sk], @setop::@ws_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>})=[@web_sales::@ws_ext_sales_price,@catalog_sales::@cs_ext_sales_price]}
      tuples.return %22 : !tuples.tuplestream
    } attributes {rows = 21528508.342773438 : f64}
    %7 = dbq.rename %6 renamed : [@wscs_u_3::@ws_sold_date_sk({type = !db.nullable<i32>})=[@setop::@ws_sold_date_sk],@wscs_u_4::@ws_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>})=[@setop::@ws_ext_sales_price]] attributes {rows = 21528508.342773438 : f64}
    %8 = dbq.join inner %1, %7  on [@date_dim::@d_date_sk] = [@wscs_u_3::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 21528508.342773438 : f64}
    %9 = dbq.map %8 computes : [@aggMap_u_3::@tmp_attr_u_7({type = !db.nullable<!db.decimal<7, 2>>}),@aggMap_u_3::@tmp_attr_u_8({type = !db.nullable<!db.decimal<7, 2>>}),@aggMap_u_3::@tmp_attr_u_9({type = !db.nullable<!db.decimal<7, 2>>}),@aggMap_u_3::@tmp_attr_u_10({type = !db.nullable<!db.decimal<7, 2>>}),@aggMap_u_3::@tmp_attr_u_11({type = !db.nullable<!db.decimal<7, 2>>}),@aggMap_u_3::@tmp_attr_u_12({type = !db.nullable<!db.decimal<7, 2>>}),@aggMap_u_3::@tmp_attr_u_13({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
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
        %52 = tuples.getcol %arg0 @wscs_u_4::@ws_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %52 = db.null : <!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      }
      %34 = db.compare eq %30 : !db.nullable<!db.string>, %27 : !db.string
      %35 = db.derive_truth %34 : !db.nullable<i1>
      %36 = scf.if %35 -> (!db.nullable<!db.decimal<7, 2>>) {
        %52 = tuples.getcol %arg0 @wscs_u_4::@ws_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %52 = db.null : <!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      }
      %37 = db.compare eq %30 : !db.nullable<!db.string>, %26 : !db.string
      %38 = db.derive_truth %37 : !db.nullable<i1>
      %39 = scf.if %38 -> (!db.nullable<!db.decimal<7, 2>>) {
        %52 = tuples.getcol %arg0 @wscs_u_4::@ws_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %52 = db.null : <!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      }
      %40 = db.compare eq %29 : !db.nullable<!db.char<9>>, %25 : !db.char<9>
      %41 = db.derive_truth %40 : !db.nullable<i1>
      %42 = scf.if %41 -> (!db.nullable<!db.decimal<7, 2>>) {
        %52 = tuples.getcol %arg0 @wscs_u_4::@ws_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %52 = db.null : <!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      }
      %43 = db.compare eq %30 : !db.nullable<!db.string>, %24 : !db.string
      %44 = db.derive_truth %43 : !db.nullable<i1>
      %45 = scf.if %44 -> (!db.nullable<!db.decimal<7, 2>>) {
        %52 = tuples.getcol %arg0 @wscs_u_4::@ws_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %52 = db.null : <!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      }
      %46 = db.compare eq %30 : !db.nullable<!db.string>, %23 : !db.string
      %47 = db.derive_truth %46 : !db.nullable<i1>
      %48 = scf.if %47 -> (!db.nullable<!db.decimal<7, 2>>) {
        %52 = tuples.getcol %arg0 @wscs_u_4::@ws_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %52 = db.null : <!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      }
      %49 = db.compare eq %30 : !db.nullable<!db.string>, %22 : !db.string
      %50 = db.derive_truth %49 : !db.nullable<i1>
      %51 = scf.if %50 -> (!db.nullable<!db.decimal<7, 2>>) {
        %52 = tuples.getcol %arg0 @wscs_u_4::@ws_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      } else {
        %52 = db.null : <!db.decimal<7, 2>>
        scf.yield %52 : !db.nullable<!db.decimal<7, 2>>
      }
      tuples.return %33, %36, %39, %42, %45, %48, %51 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 21528508.342773438 : f64}
    %10 = dbq.aggregate %9 [@date_dim::@d_week_seq__notnull] computes : [@tmp_attr_u_6::@sum_0({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_5::@sum_1({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_4::@sum_2({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_1::@sum_3({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr::@sum_4({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_3::@sum_5({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_2::@sum_6({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %22 = relalg.aggrfn sum @aggMap_u_3::@tmp_attr_u_7 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %23 = relalg.aggrfn sum @aggMap_u_3::@tmp_attr_u_8 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %24 = relalg.aggrfn sum @aggMap_u_3::@tmp_attr_u_9 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %25 = relalg.aggrfn sum @aggMap_u_3::@tmp_attr_u_10 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %26 = relalg.aggrfn sum @aggMap_u_3::@tmp_attr_u_11 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %27 = relalg.aggrfn sum @aggMap_u_3::@tmp_attr_u_12 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %28 = relalg.aggrfn sum @aggMap_u_3::@tmp_attr_u_13 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %22, %23, %24, %25, %26, %27, %28 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 21528508.342773438 : f64}
    %11:2 = dbq.tmp %10 [@tmp_attr::@sum_4,@tmp_attr_u_4::@sum_2,@tmp_attr_u_1::@sum_3,@tmp_attr_u_3::@sum_5,@tmp_attr_u_5::@sum_1,@date_dim::@d_week_seq__notnull,@tmp_attr_u_2::@sum_6,@tmp_attr_u_6::@sum_0] -> !tuples.tuplestream, !tuples.tuplestream
    %12 = dbq.rename %11#1 renamed : [@wswscs_u_9::@d_week_seq__notnull({type = i32})=[@date_dim::@d_week_seq__notnull],@wswscs_u_10::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_6::@sum_0],@wswscs_u_11::@sum_1({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_5::@sum_1],@wswscs_u_12::@sum_2({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_4::@sum_2],@wswscs_u_13::@sum_3({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_1::@sum_3],@wswscs_u_14::@sum_4({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr::@sum_4],@wswscs_u_15::@sum_5({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_3::@sum_5],@wswscs_u_16::@sum_6({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_2::@sum_6]] attributes {rows = 21528508.342773438 : f64}
    %13 = dbq.join inner %0, %12  on [@date_dim_u_1::@d_week_seq__notnull] = [@wswscs_u_9::@d_week_seq__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 921466409.72534585 : f64}
    %14 = dbq.scan  {pushdown = ["d_week_seq not null", "d_year not null", "d_year == 1999", "d_year not null", "d_week_seq not null", "d_year not null"], rows = 428.021484375 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_week_seq => @date_dim_u_2::@d_week_seq__notnull({type = i32})} datasource: "0000FEFF00000600000000000000FEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400CF070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000645F7765656B5F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %15 = dbq.rename %11#0 renamed : [@wswscs_u_18::@d_week_seq__notnull({type = i32})=[@date_dim::@d_week_seq__notnull],@wswscs_u_19::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_6::@sum_0],@wswscs_u_20::@sum_1({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_5::@sum_1],@wswscs_u_21::@sum_2({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_4::@sum_2],@wswscs_u_22::@sum_3({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_1::@sum_3],@wswscs_u_23::@sum_4({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr::@sum_4],@wswscs_u_24::@sum_5({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_3::@sum_5],@wswscs_u_25::@sum_6({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_2::@sum_6]] attributes {rows = 21528508.342773438 : f64}
    %16 = dbq.join inner %14, %15  on [@date_dim_u_2::@d_week_seq__notnull] = [@wswscs_u_18::@d_week_seq__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 921466409.72534585 : f64}
    %17 = dbq.map %16 computes : [@join::@key0({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %22 = db.constant(53 : i32) : i32
      %23 = tuples.getcol %arg0 @wswscs_u_18::@d_week_seq__notnull : i32
      %24 = db.as_nullable %23 : i32 -> <i32>
      %25 = db.as_nullable %22 : i32 -> <i32>
      %26 = db.sub %24 : !db.nullable<i32>, %25 : !db.nullable<i32>
      tuples.return %26 : !db.nullable<i32>
    }
    %18 = dbq.join inner %13, %17  on [@wswscs_u_9::@d_week_seq__notnull] = [@join::@key0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 0x4372DA939F7C7EBF : f64}
    %19 = dbq.map %18 computes : [@tmp_attr_u_14::@round_8({type = !db.nullable<!db.decimal<16, 9>>}),@tmp_attr_u_15::@round_9({type = !db.nullable<!db.decimal<16, 9>>}),@tmp_attr_u_16::@round_10({type = !db.nullable<!db.decimal<16, 9>>}),@tmp_attr_u_17::@round_11({type = !db.nullable<!db.decimal<16, 9>>}),@tmp_attr_u_18::@round_12({type = !db.nullable<!db.decimal<16, 9>>}),@tmp_attr_u_19::@round_13({type = !db.nullable<!db.decimal<16, 9>>}),@tmp_attr_u_20::@round_14({type = !db.nullable<!db.decimal<16, 9>>})] (%arg0: !tuples.tuple){
      %22 = db.constant(2 : i32) : i32
      %23 = tuples.getcol %arg0 @wswscs_u_10::@sum_0 : !db.nullable<!db.decimal<7, 2>>
      %24 = tuples.getcol %arg0 @wswscs_u_19::@sum_0 : !db.nullable<!db.decimal<7, 2>>
      %25 = db.div %23 : !db.nullable<!db.decimal<7, 2>>, %24 : !db.nullable<!db.decimal<7, 2>>
      %26 = db.runtime_call "RoundDecimal"(%25, %22) : (!db.nullable<!db.decimal<16, 9>>, i32) -> !db.nullable<!db.decimal<16, 9>>
      %27 = tuples.getcol %arg0 @wswscs_u_11::@sum_1 : !db.nullable<!db.decimal<7, 2>>
      %28 = tuples.getcol %arg0 @wswscs_u_20::@sum_1 : !db.nullable<!db.decimal<7, 2>>
      %29 = db.div %27 : !db.nullable<!db.decimal<7, 2>>, %28 : !db.nullable<!db.decimal<7, 2>>
      %30 = db.runtime_call "RoundDecimal"(%29, %22) : (!db.nullable<!db.decimal<16, 9>>, i32) -> !db.nullable<!db.decimal<16, 9>>
      %31 = tuples.getcol %arg0 @wswscs_u_12::@sum_2 : !db.nullable<!db.decimal<7, 2>>
      %32 = tuples.getcol %arg0 @wswscs_u_21::@sum_2 : !db.nullable<!db.decimal<7, 2>>
      %33 = db.div %31 : !db.nullable<!db.decimal<7, 2>>, %32 : !db.nullable<!db.decimal<7, 2>>
      %34 = db.runtime_call "RoundDecimal"(%33, %22) : (!db.nullable<!db.decimal<16, 9>>, i32) -> !db.nullable<!db.decimal<16, 9>>
      %35 = tuples.getcol %arg0 @wswscs_u_13::@sum_3 : !db.nullable<!db.decimal<7, 2>>
      %36 = tuples.getcol %arg0 @wswscs_u_22::@sum_3 : !db.nullable<!db.decimal<7, 2>>
      %37 = db.div %35 : !db.nullable<!db.decimal<7, 2>>, %36 : !db.nullable<!db.decimal<7, 2>>
      %38 = db.runtime_call "RoundDecimal"(%37, %22) : (!db.nullable<!db.decimal<16, 9>>, i32) -> !db.nullable<!db.decimal<16, 9>>
      %39 = tuples.getcol %arg0 @wswscs_u_14::@sum_4 : !db.nullable<!db.decimal<7, 2>>
      %40 = tuples.getcol %arg0 @wswscs_u_23::@sum_4 : !db.nullable<!db.decimal<7, 2>>
      %41 = db.div %39 : !db.nullable<!db.decimal<7, 2>>, %40 : !db.nullable<!db.decimal<7, 2>>
      %42 = db.runtime_call "RoundDecimal"(%41, %22) : (!db.nullable<!db.decimal<16, 9>>, i32) -> !db.nullable<!db.decimal<16, 9>>
      %43 = tuples.getcol %arg0 @wswscs_u_15::@sum_5 : !db.nullable<!db.decimal<7, 2>>
      %44 = tuples.getcol %arg0 @wswscs_u_24::@sum_5 : !db.nullable<!db.decimal<7, 2>>
      %45 = db.div %43 : !db.nullable<!db.decimal<7, 2>>, %44 : !db.nullable<!db.decimal<7, 2>>
      %46 = db.runtime_call "RoundDecimal"(%45, %22) : (!db.nullable<!db.decimal<16, 9>>, i32) -> !db.nullable<!db.decimal<16, 9>>
      %47 = tuples.getcol %arg0 @wswscs_u_16::@sum_6 : !db.nullable<!db.decimal<7, 2>>
      %48 = tuples.getcol %arg0 @wswscs_u_25::@sum_6 : !db.nullable<!db.decimal<7, 2>>
      %49 = db.div %47 : !db.nullable<!db.decimal<7, 2>>, %48 : !db.nullable<!db.decimal<7, 2>>
      %50 = db.runtime_call "RoundDecimal"(%49, %22) : (!db.nullable<!db.decimal<16, 9>>, i32) -> !db.nullable<!db.decimal<16, 9>>
      tuples.return %26, %30, %34, %38, %42, %46, %50 : !db.nullable<!db.decimal<16, 9>>, !db.nullable<!db.decimal<16, 9>>, !db.nullable<!db.decimal<16, 9>>, !db.nullable<!db.decimal<16, 9>>, !db.nullable<!db.decimal<16, 9>>, !db.nullable<!db.decimal<16, 9>>, !db.nullable<!db.decimal<16, 9>>
    } attributes {rows = 0x4372DA939F7C7EBF : f64}
    %20 = dbq.sort %19 [(@wswscs_u_9::@d_week_seq__notnull,asc)] {rows = 0x4372DA939F7C7EBF : f64}
    %21 = dbq.map %20 computes : [@wswscs_u_9::@d_week_seq({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %22 = tuples.getcol %arg0 @wswscs_u_9::@d_week_seq__notnull : i32
      %23 = db.as_nullable %22 : i32 -> <i32>
      tuples.return %23 : !db.nullable<i32>
    }
    dbq.result %21 [@wswscs_u_9::@d_week_seq,@tmp_attr_u_14::@round_8,@tmp_attr_u_15::@round_9,@tmp_attr_u_16::@round_10,@tmp_attr_u_17::@round_11,@tmp_attr_u_18::@round_12,@tmp_attr_u_19::@round_13,@tmp_attr_u_20::@round_14] => ["d_week_seq1", "round", "round", "round", "round", "round", "round", "round"] : !subop.local_table<[d_week_seq$0 : !db.nullable<i32>, round_8$0 : !db.nullable<!db.decimal<16, 9>>, round_9$0 : !db.nullable<!db.decimal<16, 9>>, round_10$0 : !db.nullable<!db.decimal<16, 9>>, round_11$0 : !db.nullable<!db.decimal<16, 9>>, round_12$0 : !db.nullable<!db.decimal<16, 9>>, round_13$0 : !db.nullable<!db.decimal<16, 9>>, round_14$0 : !db.nullable<!db.decimal<16, 9>>], ["d_week_seq1", "round", "round", "round", "round", "round", "round", "round"]> {result_id = 0 : i32}
    return
  }
}

