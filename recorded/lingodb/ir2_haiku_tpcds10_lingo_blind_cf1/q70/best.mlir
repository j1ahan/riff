module {
  dbq.table @date_dim {columns = {d_date_sk = i32}}
  dbq.table @store {columns = {s_county = !db.nullable<!db.string>, s_state = !db.nullable<!db.char<2>>, s_store_sk = i32}}
  dbq.table @store_sales {columns = {ss_net_profit = !db.nullable<!db.decimal<7, 2>>, ss_sold_date_sk = i32, ss_store_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1.020000e+02 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_county => @store::@s_county({type = !db.nullable<!db.string>}), s_state => @store::@s_state({type = !db.nullable<!db.char<2>>}), s_store_sk => @store::@s_store_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["s_state not null", "s_state not null"], rows = 1.020000e+02 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_state => @store_u_1::@s_state__notnull({type = !db.char<2>}), s_store_sk => @store_u_1::@s_store_sk({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000700000000000000735F737461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000700000000000000735F737461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["d_month_seq not null", "d_month_seq >= 1224", "d_month_seq <= 1235", "d_month_seq not null", "d_month_seq not null"], rows = 428.021484375 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @d1::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000502000300010000000000000003000400C8040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000302000300010000000000000003000400D3040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_store_sk not null", "ss_sold_date_sk not null", "ss_store_sk not null"], rows = 27254062.772460938 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_net_profit => @store_sales::@ss_net_profit({type = !db.nullable<!db.decimal<7, 2>>}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32}), ss_store_sk => @store_sales::@ss_store_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.join inner %2, %3  on [@d1::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 159691.77405738831 : f64}
    %5:2 = dbq.tmp %4 [@store_sales::@ss_net_profit,@store_sales::@ss_store_sk__notnull,@store_sales::@ss_sold_date_sk__notnull,@d1::@d_date_sk] -> !tuples.tuplestream, !tuples.tuplestream
    %6 = dbq.rename %5#0 renamed : [@date_dim::@d_date_sk({type = i32})=[@d1::@d_date_sk],@store_sales_u_1::@ss_net_profit({type = !db.nullable<!db.decimal<7, 2>>})=[@store_sales::@ss_net_profit],@store_sales_u_1::@ss_sold_date_sk__notnull({type = i32})=[@store_sales::@ss_sold_date_sk__notnull],@store_sales_u_1::@ss_store_sk__notnull({type = i32})=[@store_sales::@ss_store_sk__notnull]]
    %7 = dbq.join inner %1, %6  on [@store_u_1::@s_store_sk] = [@store_sales_u_1::@ss_store_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 159691.77405738831 : f64}
    %8 = dbq.aggregate %7 [@store_u_1::@s_state__notnull] computes : [@tmp_attr::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %35 = relalg.aggrfn sum @store_sales_u_1::@ss_net_profit %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %35 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 159691.77405738831 : f64}
    %9 = dbq.map %8 computes : [@store_u_1::@s_state({type = !db.nullable<!db.char<2>>})] (%arg0: !tuples.tuple){
      %35 = tuples.getcol %arg0 @store_u_1::@s_state__notnull : !db.char<2>
      %36 = db.as_nullable %35 : !db.char<2> -> <!db.char<2>>
      tuples.return %36 : !db.nullable<!db.char<2>>
    }
    %10 = dbq.fence %9 (%arg0: !tuples.tuplestream){
      %35 = relalg.window %arg0 partitionBy : [@store_u_1::@s_state] orderBy : [(@tmp_attr::@sum_0,desc)] rows_between : -9223372036854775808 and 0 computes : [@tmp_attr_u_1::@rank({type = i64})] (%arg1: !tuples.tuplestream,%arg2: !tuples.tuple){
        %36 = relalg.rank %arg1
        tuples.return %36 : i64
      }
      tuples.return %35 : !tuples.tuplestream
    } attributes {rows = 159691.77405738831 : f64}
    %11 = dbq.filter %10 (%arg0: !tuples.tuple){
      %35 = db.constant(5 : i32) : i64
      %36 = tuples.getcol %arg0 @tmp_attr_u_1::@rank : i64
      %37 = db.compare lte %36 : i64, %35 : i64
      tuples.return %37 : i1
    } attributes {evaluationCost = 2.000000e+00 : f64, rows = 39922.943514347076 : f64}
    %12 = dbq.join semi %0, %11  on [@store::@s_state] = [@store_u_1::@s_state] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.020000e+02 : f64}
    %13 = dbq.join inner %12, %5#1  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 159691.77405738831 : f64}
    %14 = dbq.aggregate %13 [@store::@s_state,@store::@s_county] computes : [@groupingSetAgg_0::@sum_2({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %35 = relalg.aggrfn sum @store_sales::@ss_net_profit %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %35 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 159691.77405738831 : f64}
    %15:2 = dbq.tmp %14 [@store::@s_state,@groupingSetAgg_0::@sum_2,@store::@s_county] -> !tuples.tuplestream, !tuples.tuplestream
    %16 = dbq.map %15#1 computes : [@groupingSetMapToNull_0::@tmp_0({type = !db.nullable<!db.char<2>>}),@groupingSetMapToNull_0::@tmp_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %35 = tuples.getcol %arg0 @store::@s_state : !db.nullable<!db.char<2>>
      %36 = tuples.getcol %arg0 @store::@s_county : !db.nullable<!db.string>
      tuples.return %35, %36 : !db.nullable<!db.char<2>>, !db.nullable<!db.string>
    } attributes {rows = 159691.77405738831 : f64}
    %17 = dbq.map %16 computes : [@aggMap_u_2::@intval0({type = i64})] (%arg0: !tuples.tuple){
      %c0_i64 = arith.constant 0 : i64
      tuples.return %c0_i64 : i64
    } attributes {rows = 159691.77405738831 : f64}
    %18 = dbq.aggregate %15#0 [@store::@s_state] computes : [@groupingSetAgg_1::@sum_2({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %35 = relalg.aggrfn sum @groupingSetAgg_0::@sum_2 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %35 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 159691.77405738831 : f64}
    %19:2 = dbq.tmp %18 [@groupingSetAgg_1::@sum_2,@store::@s_state] -> !tuples.tuplestream, !tuples.tuplestream
    %20 = dbq.map %19#1 computes : [@groupingSet_1::@tmp_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %35 = db.null : <!db.string>
      tuples.return %35 : !db.nullable<!db.string>
    } attributes {rows = 159691.77405738831 : f64}
    %21 = dbq.map %20 computes : [@groupingSetMapToNull_1::@tmp_0({type = !db.nullable<!db.char<2>>})] (%arg0: !tuples.tuple){
      %35 = tuples.getcol %arg0 @store::@s_state : !db.nullable<!db.char<2>>
      tuples.return %35 : !db.nullable<!db.char<2>>
    } attributes {rows = 159691.77405738831 : f64}
    %22 = dbq.map %21 computes : [@aggMap_u_2::@intval2({type = i64})] (%arg0: !tuples.tuple){
      %c2_i64 = arith.constant 2 : i64
      tuples.return %c2_i64 : i64
    } attributes {rows = 159691.77405738831 : f64}
    %23 = dbq.fence %17, %22 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %35 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion1::@tmp_0({type = !db.nullable<!db.char<2>>})=[@groupingSetMapToNull_0::@tmp_0,@groupingSetMapToNull_1::@tmp_0], @rollupUnion1::@tmp_1({type = !db.nullable<!db.string>})=[@groupingSetMapToNull_0::@tmp_1,@groupingSet_1::@tmp_1], @rollupUnion1::@sum_2({type = !db.nullable<!db.decimal<7, 2>>})=[@groupingSetAgg_0::@sum_2,@groupingSetAgg_1::@sum_2], @rollupUnion1::@intval0({type = i64})=[@aggMap_u_2::@intval0,@aggMap_u_2::@intval2]}
      tuples.return %35 : !tuples.tuplestream
    } attributes {rows = 319383.54811477661 : f64}
    %24 = dbq.aggregate %19#0 [] computes : [@groupingSetAgg_2::@sum_2({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %35 = relalg.aggrfn sum @groupingSetAgg_1::@sum_2 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %35 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %25 = dbq.map %24 computes : [@groupingSet_2::@tmp_0({type = !db.nullable<!db.char<2>>}),@groupingSet_2::@tmp_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %35 = db.null : <!db.char<2>>
      %36 = db.null : <!db.string>
      tuples.return %35, %36 : !db.nullable<!db.char<2>>, !db.nullable<!db.string>
    } attributes {rows = 1.000000e+00 : f64}
    %26 = dbq.map %25 computes : [@aggMap_u_2::@intval3({type = i64})] (%arg0: !tuples.tuple){
      %c3_i64 = arith.constant 3 : i64
      tuples.return %c3_i64 : i64
    } attributes {rows = 1.000000e+00 : f64}
    %27 = dbq.fence %23, %26 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %35 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_12::@tmp_0({type = !db.nullable<!db.char<2>>})=[@rollupUnion1::@tmp_0,@groupingSet_2::@tmp_0], @rollupUnion_u_12::@tmp_1({type = !db.nullable<!db.string>})=[@rollupUnion1::@tmp_1,@groupingSet_2::@tmp_1], @rollupUnion_u_12::@sum_2({type = !db.nullable<!db.decimal<7, 2>>})=[@rollupUnion1::@sum_2,@groupingSetAgg_2::@sum_2], @rollupUnion_u_12::@intval0({type = i64})=[@rollupUnion1::@intval0,@aggMap_u_2::@intval3]}
      tuples.return %35 : !tuples.tuplestream
    } attributes {rows = 319384.54811477661 : f64}
    %28 = dbq.map %27 computes : [@tmp_attr_u_3::@grouping_5({type = i64})] (%arg0: !tuples.tuple){
      %c1_i64 = arith.constant 1 : i64
      %35 = tuples.getcol %arg0 @rollupUnion_u_12::@intval0 : i64
      %36 = arith.shrui %35, %c1_i64 : i64
      %37 = arith.andi %36, %c1_i64 : i64
      tuples.return %37 : i64
    } attributes {rows = 319384.54811477661 : f64}
    %29 = dbq.map %28 computes : [@tmp_attr_u_4::@grouping_4({type = i64})] (%arg0: !tuples.tuple){
      %c1_i64 = arith.constant 1 : i64
      %35 = tuples.getcol %arg0 @rollupUnion_u_12::@intval0 : i64
      %36 = arith.andi %35, %c1_i64 : i64
      tuples.return %36 : i64
    } attributes {rows = 319384.54811477661 : f64}
    %30 = dbq.map %29 computes : [@map_u_10::@tmp_attr_u_5({type = i64}),@map_u_10::@tmp_attr_u_6({type = !db.nullable<!db.char<2>>})] (%arg0: !tuples.tuple){
      %35 = db.constant(0 : i32) : i64
      %36 = tuples.getcol %arg0 @tmp_attr_u_4::@grouping_4 : i64
      %37 = tuples.getcol %arg0 @tmp_attr_u_3::@grouping_5 : i64
      %38 = db.add %36 : i64, %37 : i64
      %39 = db.compare eq %37 : i64, %35 : i64
      %40 = db.derive_truth %39 : i1
      %41 = scf.if %40 -> (!db.nullable<!db.char<2>>) {
        %42 = tuples.getcol %arg0 @rollupUnion_u_12::@tmp_0 : !db.nullable<!db.char<2>>
        scf.yield %42 : !db.nullable<!db.char<2>>
      } else {
        %42 = db.null : <!db.char<2>>
        scf.yield %42 : !db.nullable<!db.char<2>>
      }
      tuples.return %38, %41 : i64, !db.nullable<!db.char<2>>
    } attributes {rows = 319384.54811477661 : f64}
    %31 = dbq.fence %30 (%arg0: !tuples.tuplestream){
      %35 = relalg.window %arg0 partitionBy : [@map_u_10::@tmp_attr_u_5,@map_u_10::@tmp_attr_u_6] orderBy : [(@rollupUnion_u_12::@sum_2,desc)] rows_between : -9223372036854775808 and 0 computes : [@tmp_attr_u_8::@rank({type = i64})] (%arg1: !tuples.tuplestream,%arg2: !tuples.tuple){
        %36 = relalg.rank %arg1
        tuples.return %36 : i64
      }
      tuples.return %35 : !tuples.tuplestream
    } attributes {rows = 319384.54811477661 : f64}
    %32 = dbq.map %31 computes : [@map_u_11::@tmp_attr_u_7({type = i64})] (%arg0: !tuples.tuple){
      %35 = tuples.getcol %arg0 @tmp_attr_u_4::@grouping_4 : i64
      %36 = tuples.getcol %arg0 @tmp_attr_u_3::@grouping_5 : i64
      %37 = db.add %35 : i64, %36 : i64
      tuples.return %37 : i64
    } attributes {rows = 319384.54811477661 : f64}
    %33 = dbq.map %32 computes : [@map_u_12::@tmp_attr_u_9({type = !db.nullable<!db.char<2>>})] (%arg0: !tuples.tuple){
      %35 = db.constant(0 : i32) : i64
      %36 = tuples.getcol %arg0 @map_u_11::@tmp_attr_u_7 : i64
      %37 = db.compare eq %36 : i64, %35 : i64
      %38 = db.derive_truth %37 : i1
      %39 = scf.if %38 -> (!db.nullable<!db.char<2>>) {
        %40 = tuples.getcol %arg0 @rollupUnion_u_12::@tmp_0 : !db.nullable<!db.char<2>>
        scf.yield %40 : !db.nullable<!db.char<2>>
      } else {
        %40 = db.null : <!db.char<2>>
        scf.yield %40 : !db.nullable<!db.char<2>>
      }
      tuples.return %39 : !db.nullable<!db.char<2>>
    } attributes {rows = 319384.54811477661 : f64}
    %34 = dbq.topk 100 %33 [(@map_u_11::@tmp_attr_u_7,desc),(@map_u_12::@tmp_attr_u_9,asc),(@tmp_attr_u_8::@rank,asc)] strategy = heap
    dbq.result %34 [@rollupUnion_u_12::@sum_2,@rollupUnion_u_12::@tmp_0,@rollupUnion_u_12::@tmp_1,@map_u_11::@tmp_attr_u_7,@tmp_attr_u_8::@rank] => ["total_sum", "s_state", "s_county", "lochierarchy", "rank_within_parent"] : !subop.local_table<[sum_2$0 : !db.nullable<!db.decimal<7, 2>>, tmp_0$0 : !db.nullable<!db.char<2>>, tmp_1$0 : !db.nullable<!db.string>, tmp_attr_u_7$0 : i64, rank$0 : i64], ["total_sum", "s_state", "s_county", "lochierarchy", "rank_within_parent"]> {result_id = 0 : i32, workers = 16 : i64}
    return
  }
}

