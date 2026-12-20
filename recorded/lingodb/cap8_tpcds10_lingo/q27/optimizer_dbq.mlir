module {
  dbq.table @customer_demographics {columns = {cd_demo_sk = i32}}
  dbq.table @date_dim {columns = {d_date_sk = i32}}
  dbq.table @item {columns = {i_item_id = !db.char<16>, i_item_sk = i32}}
  dbq.table @store {columns = {s_state = !db.char<2>, s_store_sk = i32}}
  dbq.table @store_sales {columns = {ss_cdemo_sk = i32, ss_coupon_amt = !db.nullable<!db.decimal<7, 2>>, ss_item_sk = i32, ss_list_price = !db.nullable<!db.decimal<7, 2>>, ss_quantity = !db.nullable<i32>, ss_sales_price = !db.nullable<!db.decimal<7, 2>>, ss_sold_date_sk = i32, ss_store_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_store_sk not null", "ss_cdemo_sk not null", "ss_sold_date_sk not null", "ss_store_sk not null", "ss_cdemo_sk not null"], rows = 26916551.159179688 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_cdemo_sk => @store_sales::@ss_cdemo_sk__notnull({type = i32}), ss_coupon_amt => @store_sales::@ss_coupon_amt({type = !db.nullable<!db.decimal<7, 2>>}), ss_item_sk => @store_sales::@ss_item_sk({type = i32}), ss_list_price => @store_sales::@ss_list_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_quantity => @store_sales::@ss_quantity({type = !db.nullable<i32>}), ss_sales_price => @store_sales::@ss_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32}), ss_store_sk => @store_sales::@ss_store_sk__notnull({type = i32})} datasource: "0000FEFF00000600000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["cd_gender not null", "cd_gender == 'F'", "cd_gender not null", "cd_marital_status not null", "cd_marital_status == 'M'", "cd_marital_status not null", "cd_education_status not null", "cd_education_status == 'Advanced Degree'", "cd_gender not null", "cd_marital_status not null"], rows = 22509.375 : f64, table_identifier = "customer_demographics", total_rows = 1.920800e+06 : f64} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = i32})} datasource: "0000FEFF00000A00000000000000FEFF0000090000000000000063645F67656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000090000000000000063645F67656E6465720000010000000000000000000100020000020003000000000000000000030004000100000000000000460400050000000000000000000500060000000000000000000600FFFFFEFF0000090000000000000063645F67656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000110000000000000063645F6D61726974616C5F73746174757300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000110000000000000063645F6D61726974616C5F73746174757300000100000000000000000001000200000200030000000000000000000300040001000000000000004D0400050000000000000000000500060000000000000000000600FFFFFEFF0000110000000000000063645F6D61726974616C5F73746174757300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000063645F656475636174696F6E5F73746174757300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000063645F656475636174696F6E5F7374617475730000010000000000000000000100020000020003000000000000000000030004000F00000000000000416476616E636564204465677265650400050000000000000000000500060000000000000000000600FFFFFEFF0000090000000000000063645F67656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000110000000000000063645F6D61726974616C5F73746174757300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["d_year not null", "d_year == 1998", "d_year not null", "d_year not null"], rows = 428.021484375 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400CE070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.join inner %2, %0  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 157714.16694831848 : f64}
    %4 = dbq.join inner %1, %3  on [@customer_demographics::@cd_demo_sk] = [@store_sales::@ss_cdemo_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1848.2128939256072 : f64}
    %5 = dbq.scan  {pushdown = ["s_state not null", "s_state in ('TN', 'AL', 'SD', 'SD', 'SD', 'SD')", "s_state not null", "s_state not null"], rows = 1.020000e+02 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_state => @store::@s_state__notnull({type = !db.char<2>}), s_store_sk => @store::@s_store_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000700000000000000735F737461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000700000000000000735F737461746500000100000000000000000001000200070200030001000000000000000300040000000000000000000400050000000000000000000500060006000000000000000200000000000000544E0200000000000000414C020000000000000053440200000000000000534402000000000000005344020000000000000053440600FFFFFEFF00000700000000000000735F737461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000700000000000000735F737461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64, virtual} strategy = full columns: {i_item_id => @item::@i_item_id({type = !db.char<16>}), i_item_sk => @item::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %7 = dbq.join inner %5, %4  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1848.2128939256072 : f64}
    %8 = dbq.join inner %6, %7  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "item.pk", nulls_equal = [0 : i8], rows = 1848.2128939256072 : f64, table = "item"}
    %9 = dbq.aggregate %8 [@item::@i_item_id,@store::@s_state__notnull] computes : [@groupingSetAgg_0::@avg_1_sum({type = !db.nullable<i32>}),@groupingSetAgg_0::@avg_1_count({type = i64}),@groupingSetAgg_0::@avg_2_sum({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_0::@avg_2_count({type = i64}),@groupingSetAgg_0::@avg_3_sum({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_0::@avg_3_count({type = i64}),@groupingSetAgg_0::@avg_4_sum({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_0::@avg_4_count({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %29 = relalg.aggrfn sum @store_sales::@ss_quantity %arg0 : !db.nullable<i32>
      %30 = relalg.aggrfn count @store_sales::@ss_quantity %arg0 : i64
      %31 = relalg.aggrfn sum @store_sales::@ss_list_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      %32 = relalg.aggrfn count @store_sales::@ss_list_price %arg0 : i64
      %33 = relalg.aggrfn sum @store_sales::@ss_coupon_amt %arg0 : !db.nullable<!db.decimal<7, 2>>
      %34 = relalg.aggrfn count @store_sales::@ss_coupon_amt %arg0 : i64
      %35 = relalg.aggrfn sum @store_sales::@ss_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      %36 = relalg.aggrfn count @store_sales::@ss_sales_price %arg0 : i64
      tuples.return %29, %30, %31, %32, %33, %34, %35, %36 : !db.nullable<i32>, i64, !db.nullable<!db.decimal<7, 2>>, i64, !db.nullable<!db.decimal<7, 2>>, i64, !db.nullable<!db.decimal<7, 2>>, i64
    } strategy = hash attributes {rows = 1848.2128939256072 : f64}
    %10:2 = dbq.tmp %9 [@groupingSetAgg_0::@avg_2_count,@item::@i_item_id,@store::@s_state__notnull,@groupingSetAgg_0::@avg_3_count,@groupingSetAgg_0::@avg_2_sum,@groupingSetAgg_0::@avg_4_sum,@groupingSetAgg_0::@avg_1_sum,@groupingSetAgg_0::@avg_1_count,@groupingSetAgg_0::@avg_3_sum,@groupingSetAgg_0::@avg_4_count] -> !tuples.tuplestream, !tuples.tuplestream
    %11 = dbq.map %10#1 computes : [@groupingSetAgg_0::@avg_1({type = !db.nullable<!db.decimal<38, 19>>}),@groupingSetAgg_0::@avg_2({type = !db.nullable<!db.decimal<26, 21>>}),@groupingSetAgg_0::@avg_3({type = !db.nullable<!db.decimal<26, 21>>}),@groupingSetAgg_0::@avg_4({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %29 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_1_sum : !db.nullable<i32>
      %30 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_1_count : i64
      %31 = db.cast %29 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %32 = db.cast %30 : i64 -> !db.decimal<19, 0>
      %33 = db.div %31 : !db.nullable<!db.decimal<19, 0>>, %32 : !db.decimal<19, 0>
      %34 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_2_sum : !db.nullable<!db.decimal<7, 2>>
      %35 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_2_count : i64
      %36 = db.cast %35 : i64 -> !db.decimal<19, 0>
      %37 = db.div %34 : !db.nullable<!db.decimal<7, 2>>, %36 : !db.decimal<19, 0>
      %38 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_3_sum : !db.nullable<!db.decimal<7, 2>>
      %39 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_3_count : i64
      %40 = db.cast %39 : i64 -> !db.decimal<19, 0>
      %41 = db.div %38 : !db.nullable<!db.decimal<7, 2>>, %40 : !db.decimal<19, 0>
      %42 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_4_sum : !db.nullable<!db.decimal<7, 2>>
      %43 = tuples.getcol %arg0 @groupingSetAgg_0::@avg_4_count : i64
      %44 = db.cast %43 : i64 -> !db.decimal<19, 0>
      %45 = db.div %42 : !db.nullable<!db.decimal<7, 2>>, %44 : !db.decimal<19, 0>
      tuples.return %33, %37, %41, %45 : !db.nullable<!db.decimal<38, 19>>, !db.nullable<!db.decimal<26, 21>>, !db.nullable<!db.decimal<26, 21>>, !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 1848.2128939256072 : f64}
    %12 = dbq.map %11 computes : [@groupingSetMapToNull_0::@tmp_0({type = !db.nullable<!db.char<16>>}),@groupingSetMapToNull_0::@tmp_1__notnull({type = !db.char<2>})] (%arg0: !tuples.tuple){
      %29 = tuples.getcol %arg0 @item::@i_item_id : !db.char<16>
      %30 = db.as_nullable %29 : !db.char<16> -> <!db.char<16>>
      %31 = tuples.getcol %arg0 @store::@s_state__notnull : !db.char<2>
      tuples.return %30, %31 : !db.nullable<!db.char<16>>, !db.char<2>
    } attributes {rows = 1848.2128939256072 : f64}
    %13 = dbq.map %12 computes : [@aggMap::@intval0({type = i64})] (%arg0: !tuples.tuple){
      %c0_i64 = arith.constant 0 : i64
      tuples.return %c0_i64 : i64
    } attributes {rows = 1848.2128939256072 : f64}
    %14 = dbq.aggregate %10#0 [@item::@i_item_id] computes : [@groupingSetAgg_1::@avg_1_sum({type = !db.nullable<i32>}),@groupingSetAgg_1::@avg_1_count({type = i64}),@groupingSetAgg_1::@avg_2_sum({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_1::@avg_2_count({type = i64}),@groupingSetAgg_1::@avg_3_sum({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_1::@avg_3_count({type = i64}),@groupingSetAgg_1::@avg_4_sum({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_1::@avg_4_count({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %29 = relalg.aggrfn sum @groupingSetAgg_0::@avg_1_sum %arg0 : !db.nullable<i32>
      %30 = relalg.aggrfn sum @groupingSetAgg_0::@avg_1_count %arg0 : i64
      %31 = relalg.aggrfn sum @groupingSetAgg_0::@avg_2_sum %arg0 : !db.nullable<!db.decimal<7, 2>>
      %32 = relalg.aggrfn sum @groupingSetAgg_0::@avg_2_count %arg0 : i64
      %33 = relalg.aggrfn sum @groupingSetAgg_0::@avg_3_sum %arg0 : !db.nullable<!db.decimal<7, 2>>
      %34 = relalg.aggrfn sum @groupingSetAgg_0::@avg_3_count %arg0 : i64
      %35 = relalg.aggrfn sum @groupingSetAgg_0::@avg_4_sum %arg0 : !db.nullable<!db.decimal<7, 2>>
      %36 = relalg.aggrfn sum @groupingSetAgg_0::@avg_4_count %arg0 : i64
      tuples.return %29, %30, %31, %32, %33, %34, %35, %36 : !db.nullable<i32>, i64, !db.nullable<!db.decimal<7, 2>>, i64, !db.nullable<!db.decimal<7, 2>>, i64, !db.nullable<!db.decimal<7, 2>>, i64
    } strategy = hash attributes {rows = 1848.2128939256072 : f64}
    %15:2 = dbq.tmp %14 [@groupingSetAgg_1::@avg_1_count,@groupingSetAgg_1::@avg_3_sum,@item::@i_item_id,@groupingSetAgg_1::@avg_4_count,@groupingSetAgg_1::@avg_1_sum,@groupingSetAgg_1::@avg_4_sum,@groupingSetAgg_1::@avg_2_sum,@groupingSetAgg_1::@avg_2_count,@groupingSetAgg_1::@avg_3_count] -> !tuples.tuplestream, !tuples.tuplestream
    %16 = dbq.map %15#1 computes : [@groupingSetAgg_1::@avg_1({type = !db.nullable<!db.decimal<38, 19>>}),@groupingSetAgg_1::@avg_2({type = !db.nullable<!db.decimal<26, 21>>}),@groupingSetAgg_1::@avg_3({type = !db.nullable<!db.decimal<26, 21>>}),@groupingSetAgg_1::@avg_4({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %29 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_1_sum : !db.nullable<i32>
      %30 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_1_count : i64
      %31 = db.cast %29 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %32 = db.cast %30 : i64 -> !db.decimal<19, 0>
      %33 = db.div %31 : !db.nullable<!db.decimal<19, 0>>, %32 : !db.decimal<19, 0>
      %34 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_2_sum : !db.nullable<!db.decimal<7, 2>>
      %35 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_2_count : i64
      %36 = db.cast %35 : i64 -> !db.decimal<19, 0>
      %37 = db.div %34 : !db.nullable<!db.decimal<7, 2>>, %36 : !db.decimal<19, 0>
      %38 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_3_sum : !db.nullable<!db.decimal<7, 2>>
      %39 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_3_count : i64
      %40 = db.cast %39 : i64 -> !db.decimal<19, 0>
      %41 = db.div %38 : !db.nullable<!db.decimal<7, 2>>, %40 : !db.decimal<19, 0>
      %42 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_4_sum : !db.nullable<!db.decimal<7, 2>>
      %43 = tuples.getcol %arg0 @groupingSetAgg_1::@avg_4_count : i64
      %44 = db.cast %43 : i64 -> !db.decimal<19, 0>
      %45 = db.div %42 : !db.nullable<!db.decimal<7, 2>>, %44 : !db.decimal<19, 0>
      tuples.return %33, %37, %41, %45 : !db.nullable<!db.decimal<38, 19>>, !db.nullable<!db.decimal<26, 21>>, !db.nullable<!db.decimal<26, 21>>, !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 1848.2128939256072 : f64}
    %17 = dbq.map %16 computes : [@groupingSet_1::@tmp_1({type = !db.nullable<!db.char<2>>})] (%arg0: !tuples.tuple){
      %29 = db.null : <!db.char<2>>
      tuples.return %29 : !db.nullable<!db.char<2>>
    } attributes {rows = 1848.2128939256072 : f64}
    %18 = dbq.map %17 computes : [@groupingSetMapToNull_1::@tmp_0({type = !db.nullable<!db.char<16>>})] (%arg0: !tuples.tuple){
      %29 = tuples.getcol %arg0 @item::@i_item_id : !db.char<16>
      %30 = db.as_nullable %29 : !db.char<16> -> <!db.char<16>>
      tuples.return %30 : !db.nullable<!db.char<16>>
    } attributes {rows = 1848.2128939256072 : f64}
    %19 = dbq.map %18 computes : [@aggMap::@intval2({type = i64})] (%arg0: !tuples.tuple){
      %c2_i64 = arith.constant 2 : i64
      tuples.return %c2_i64 : i64
    } attributes {rows = 1848.2128939256072 : f64}
    %20 = dbq.aggregate %15#0 [] computes : [@groupingSetAgg_2::@avg_1_sum({type = !db.nullable<i32>}),@groupingSetAgg_2::@avg_1_count({type = i64}),@groupingSetAgg_2::@avg_2_sum({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_2::@avg_2_count({type = i64}),@groupingSetAgg_2::@avg_3_sum({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_2::@avg_3_count({type = i64}),@groupingSetAgg_2::@avg_4_sum({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_2::@avg_4_count({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %29 = relalg.aggrfn sum @groupingSetAgg_1::@avg_1_sum %arg0 : !db.nullable<i32>
      %30 = relalg.aggrfn sum @groupingSetAgg_1::@avg_1_count %arg0 : i64
      %31 = relalg.aggrfn sum @groupingSetAgg_1::@avg_2_sum %arg0 : !db.nullable<!db.decimal<7, 2>>
      %32 = relalg.aggrfn sum @groupingSetAgg_1::@avg_2_count %arg0 : i64
      %33 = relalg.aggrfn sum @groupingSetAgg_1::@avg_3_sum %arg0 : !db.nullable<!db.decimal<7, 2>>
      %34 = relalg.aggrfn sum @groupingSetAgg_1::@avg_3_count %arg0 : i64
      %35 = relalg.aggrfn sum @groupingSetAgg_1::@avg_4_sum %arg0 : !db.nullable<!db.decimal<7, 2>>
      %36 = relalg.aggrfn sum @groupingSetAgg_1::@avg_4_count %arg0 : i64
      tuples.return %29, %30, %31, %32, %33, %34, %35, %36 : !db.nullable<i32>, i64, !db.nullable<!db.decimal<7, 2>>, i64, !db.nullable<!db.decimal<7, 2>>, i64, !db.nullable<!db.decimal<7, 2>>, i64
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %21 = dbq.map %20 computes : [@groupingSetAgg_2::@avg_1({type = !db.nullable<!db.decimal<38, 19>>}),@groupingSetAgg_2::@avg_2({type = !db.nullable<!db.decimal<26, 21>>}),@groupingSetAgg_2::@avg_3({type = !db.nullable<!db.decimal<26, 21>>}),@groupingSetAgg_2::@avg_4({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %29 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_1_sum : !db.nullable<i32>
      %30 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_1_count : i64
      %31 = db.cast %29 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %32 = db.cast %30 : i64 -> !db.decimal<19, 0>
      %33 = db.div %31 : !db.nullable<!db.decimal<19, 0>>, %32 : !db.decimal<19, 0>
      %34 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_2_sum : !db.nullable<!db.decimal<7, 2>>
      %35 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_2_count : i64
      %36 = db.cast %35 : i64 -> !db.decimal<19, 0>
      %37 = db.div %34 : !db.nullable<!db.decimal<7, 2>>, %36 : !db.decimal<19, 0>
      %38 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_3_sum : !db.nullable<!db.decimal<7, 2>>
      %39 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_3_count : i64
      %40 = db.cast %39 : i64 -> !db.decimal<19, 0>
      %41 = db.div %38 : !db.nullable<!db.decimal<7, 2>>, %40 : !db.decimal<19, 0>
      %42 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_4_sum : !db.nullable<!db.decimal<7, 2>>
      %43 = tuples.getcol %arg0 @groupingSetAgg_2::@avg_4_count : i64
      %44 = db.cast %43 : i64 -> !db.decimal<19, 0>
      %45 = db.div %42 : !db.nullable<!db.decimal<7, 2>>, %44 : !db.decimal<19, 0>
      tuples.return %33, %37, %41, %45 : !db.nullable<!db.decimal<38, 19>>, !db.nullable<!db.decimal<26, 21>>, !db.nullable<!db.decimal<26, 21>>, !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 1.000000e+00 : f64}
    %22 = dbq.map %21 computes : [@groupingSet_2::@tmp_0({type = !db.nullable<!db.char<16>>}),@groupingSet_2::@tmp_1({type = !db.nullable<!db.char<2>>})] (%arg0: !tuples.tuple){
      %29 = db.null : <!db.char<16>>
      %30 = db.null : <!db.char<2>>
      tuples.return %29, %30 : !db.nullable<!db.char<16>>, !db.nullable<!db.char<2>>
    } attributes {rows = 1.000000e+00 : f64}
    %23 = dbq.map %22 computes : [@aggMap::@intval3({type = i64})] (%arg0: !tuples.tuple){
      %c3_i64 = arith.constant 3 : i64
      tuples.return %c3_i64 : i64
    } attributes {rows = 1.000000e+00 : f64}
    %24 = dbq.map %13 computes : [@groupingSetMapToNull_0::@tmp_1({type = !db.nullable<!db.char<2>>})] (%arg0: !tuples.tuple){
      %29 = tuples.getcol %arg0 @groupingSetMapToNull_0::@tmp_1__notnull : !db.char<2>
      %30 = db.as_nullable %29 : !db.char<2> -> <!db.char<2>>
      tuples.return %30 : !db.nullable<!db.char<2>>
    }
    %25 = dbq.fence %24, %19 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %29 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion1::@tmp_0({type = !db.nullable<!db.char<16>>})=[@groupingSetMapToNull_0::@tmp_0,@groupingSetMapToNull_1::@tmp_0], @rollupUnion1::@tmp_1({type = !db.nullable<!db.char<2>>})=[@groupingSetMapToNull_0::@tmp_1,@groupingSet_1::@tmp_1], @rollupUnion1::@avg_1_sum({type = !db.nullable<i32>})=[@groupingSetAgg_0::@avg_1_sum,@groupingSetAgg_1::@avg_1_sum], @rollupUnion1::@avg_1_count({type = i64})=[@groupingSetAgg_0::@avg_1_count,@groupingSetAgg_1::@avg_1_count], @rollupUnion1::@avg_1({type = !db.nullable<!db.decimal<38, 19>>})=[@groupingSetAgg_0::@avg_1,@groupingSetAgg_1::@avg_1], @rollupUnion1::@avg_2_sum({type = !db.nullable<!db.decimal<7, 2>>})=[@groupingSetAgg_0::@avg_2_sum,@groupingSetAgg_1::@avg_2_sum], @rollupUnion1::@avg_2_count({type = i64})=[@groupingSetAgg_0::@avg_2_count,@groupingSetAgg_1::@avg_2_count], @rollupUnion1::@avg_2({type = !db.nullable<!db.decimal<26, 21>>})=[@groupingSetAgg_0::@avg_2,@groupingSetAgg_1::@avg_2], @rollupUnion1::@avg_3_sum({type = !db.nullable<!db.decimal<7, 2>>})=[@groupingSetAgg_0::@avg_3_sum,@groupingSetAgg_1::@avg_3_sum], @rollupUnion1::@avg_3_count({type = i64})=[@groupingSetAgg_0::@avg_3_count,@groupingSetAgg_1::@avg_3_count], @rollupUnion1::@avg_3({type = !db.nullable<!db.decimal<26, 21>>})=[@groupingSetAgg_0::@avg_3,@groupingSetAgg_1::@avg_3], @rollupUnion1::@avg_4_sum({type = !db.nullable<!db.decimal<7, 2>>})=[@groupingSetAgg_0::@avg_4_sum,@groupingSetAgg_1::@avg_4_sum], @rollupUnion1::@avg_4_count({type = i64})=[@groupingSetAgg_0::@avg_4_count,@groupingSetAgg_1::@avg_4_count], @rollupUnion1::@avg_4({type = !db.nullable<!db.decimal<26, 21>>})=[@groupingSetAgg_0::@avg_4,@groupingSetAgg_1::@avg_4], @rollupUnion1::@intval0({type = i64})=[@aggMap::@intval0,@aggMap::@intval2]}
      tuples.return %29 : !tuples.tuplestream
    } attributes {rows = 3696.4257878512144 : f64}
    %26 = dbq.fence %25, %23 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %29 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_12::@tmp_0({type = !db.nullable<!db.char<16>>})=[@rollupUnion1::@tmp_0,@groupingSet_2::@tmp_0], @rollupUnion_u_12::@tmp_1({type = !db.nullable<!db.char<2>>})=[@rollupUnion1::@tmp_1,@groupingSet_2::@tmp_1], @rollupUnion_u_12::@avg_1_sum({type = !db.nullable<i32>})=[@rollupUnion1::@avg_1_sum,@groupingSetAgg_2::@avg_1_sum], @rollupUnion_u_12::@avg_1_count({type = i64})=[@rollupUnion1::@avg_1_count,@groupingSetAgg_2::@avg_1_count], @rollupUnion_u_12::@avg_1({type = !db.nullable<!db.decimal<38, 19>>})=[@rollupUnion1::@avg_1,@groupingSetAgg_2::@avg_1], @rollupUnion_u_12::@avg_2_sum({type = !db.nullable<!db.decimal<7, 2>>})=[@rollupUnion1::@avg_2_sum,@groupingSetAgg_2::@avg_2_sum], @rollupUnion_u_12::@avg_2_count({type = i64})=[@rollupUnion1::@avg_2_count,@groupingSetAgg_2::@avg_2_count], @rollupUnion_u_12::@avg_2({type = !db.nullable<!db.decimal<26, 21>>})=[@rollupUnion1::@avg_2,@groupingSetAgg_2::@avg_2], @rollupUnion_u_12::@avg_3_sum({type = !db.nullable<!db.decimal<7, 2>>})=[@rollupUnion1::@avg_3_sum,@groupingSetAgg_2::@avg_3_sum], @rollupUnion_u_12::@avg_3_count({type = i64})=[@rollupUnion1::@avg_3_count,@groupingSetAgg_2::@avg_3_count], @rollupUnion_u_12::@avg_3({type = !db.nullable<!db.decimal<26, 21>>})=[@rollupUnion1::@avg_3,@groupingSetAgg_2::@avg_3], @rollupUnion_u_12::@avg_4_sum({type = !db.nullable<!db.decimal<7, 2>>})=[@rollupUnion1::@avg_4_sum,@groupingSetAgg_2::@avg_4_sum], @rollupUnion_u_12::@avg_4_count({type = i64})=[@rollupUnion1::@avg_4_count,@groupingSetAgg_2::@avg_4_count], @rollupUnion_u_12::@avg_4({type = !db.nullable<!db.decimal<26, 21>>})=[@rollupUnion1::@avg_4,@groupingSetAgg_2::@avg_4], @rollupUnion_u_12::@intval0({type = i64})=[@rollupUnion1::@intval0,@aggMap::@intval3]}
      tuples.return %29 : !tuples.tuplestream
    } attributes {rows = 3697.4257878512144 : f64}
    %27 = dbq.map %26 computes : [@tmp_attr_u_4::@g_state({type = i64})] (%arg0: !tuples.tuple){
      %c1_i64 = arith.constant 1 : i64
      %29 = tuples.getcol %arg0 @rollupUnion_u_12::@intval0 : i64
      %30 = arith.shrui %29, %c1_i64 : i64
      %31 = arith.andi %30, %c1_i64 : i64
      tuples.return %31 : i64
    } attributes {rows = 3697.4257878512144 : f64}
    %28 = dbq.topk 100 %27 [(@rollupUnion_u_12::@tmp_0,asc),(@rollupUnion_u_12::@tmp_1,asc)] strategy = heap
    dbq.result %28 [@rollupUnion_u_12::@tmp_0,@rollupUnion_u_12::@tmp_1,@tmp_attr_u_4::@g_state,@rollupUnion_u_12::@avg_1,@rollupUnion_u_12::@avg_2,@rollupUnion_u_12::@avg_3,@rollupUnion_u_12::@avg_4] => ["i_item_id", "s_state", "g_state", "agg1", "agg2", "agg3", "agg4"] : !subop.local_table<[tmp_0$0 : !db.nullable<!db.char<16>>, tmp_1$0 : !db.nullable<!db.char<2>>, g_state$0 : i64, avg_1$0 : !db.nullable<!db.decimal<38, 19>>, avg_2$0 : !db.nullable<!db.decimal<26, 21>>, avg_3$0 : !db.nullable<!db.decimal<26, 21>>, avg_4$0 : !db.nullable<!db.decimal<26, 21>>], ["i_item_id", "s_state", "g_state", "agg1", "agg2", "agg3", "agg4"]> {result_id = 0 : i32}
    return
  }
}

