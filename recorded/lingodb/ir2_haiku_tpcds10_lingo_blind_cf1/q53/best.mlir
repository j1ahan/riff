module {
  dbq.table @date_dim {columns = {d_date_sk = i32, d_qoy = !db.nullable<i32>}}
  dbq.table @item {columns = {i_brand = !db.nullable<!db.char<50>>, i_category = !db.nullable<!db.char<50>>, i_class = !db.nullable<!db.char<50>>, i_item_sk = i32, i_manufact_id = !db.nullable<i32>}}
  dbq.table @store {columns = {s_store_sk = i32}}
  dbq.table @store_sales {columns = {ss_item_sk = i32, ss_sales_price = !db.nullable<!db.decimal<7, 2>>, ss_sold_date_sk = i32, ss_store_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1.020000e+02 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_store_sk => @store::@s_store_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_brand => @item::@i_brand({type = !db.nullable<!db.char<50>>}), i_category => @item::@i_category({type = !db.nullable<!db.char<50>>}), i_class => @item::@i_class({type = !db.nullable<!db.char<50>>}), i_item_sk => @item::@i_item_sk({type = i32}), i_manufact_id => @item::@i_manufact_id({type = !db.nullable<i32>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.filter %1 (%arg0: !tuples.tuple){
      %13 = db.constant("importoamalg #1") : !db.string
      %14 = db.constant("exportiimporto #1") : !db.string
      %15 = db.constant("edu packscholar #1") : !db.string
      %16 = db.constant("amalgimporto #1") : !db.string
      %17 = db.constant("pants") : !db.string
      %18 = db.constant("fragrances") : !db.string
      %19 = db.constant("classical") : !db.string
      %20 = db.constant("accessories") : !db.string
      %21 = db.constant("Men") : !db.string
      %22 = db.constant("Music") : !db.string
      %23 = db.constant("Women") : !db.string
      %24 = db.constant("scholaramalgamalg #9") : !db.string
      %25 = db.constant("exportiunivamalg #9") : !db.string
      %26 = db.constant("scholaramalgamalg #7") : !db.string
      %27 = db.constant("scholaramalgamalg #14") : !db.string
      %28 = db.constant("self-help") : !db.string
      %29 = db.constant("reference") : !db.string
      %30 = db.constant("portable") : !db.string
      %31 = db.constant("personal") : !db.string
      %32 = db.constant("Electronics") : !db.string
      %33 = db.constant("Children") : !db.string
      %34 = db.constant("Books") : !db.string
      %35 = tuples.getcol %arg0 @item::@i_category : !db.nullable<!db.char<50>>
      %36 = db.cast %35 : !db.nullable<!db.char<50>> -> !db.nullable<!db.string>
      %37 = db.oneof %36 : !db.nullable<!db.string> ? %34, %33, %32 : !db.string, !db.string, !db.string
      %38 = tuples.getcol %arg0 @item::@i_class : !db.nullable<!db.char<50>>
      %39 = db.cast %38 : !db.nullable<!db.char<50>> -> !db.nullable<!db.string>
      %40 = db.oneof %39 : !db.nullable<!db.string> ? %31, %30, %29, %28 : !db.string, !db.string, !db.string, !db.string
      %41 = tuples.getcol %arg0 @item::@i_brand : !db.nullable<!db.char<50>>
      %42 = db.cast %41 : !db.nullable<!db.char<50>> -> !db.nullable<!db.string>
      %43 = db.oneof %42 : !db.nullable<!db.string> ? %27, %26, %25, %24 : !db.string, !db.string, !db.string, !db.string
      %44 = db.and %37, %40, %43 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      %45 = db.oneof %36 : !db.nullable<!db.string> ? %23, %22, %21 : !db.string, !db.string, !db.string
      %46 = db.oneof %39 : !db.nullable<!db.string> ? %20, %19, %18, %17 : !db.string, !db.string, !db.string, !db.string
      %47 = db.oneof %42 : !db.nullable<!db.string> ? %16, %15, %14, %13 : !db.string, !db.string, !db.string, !db.string
      %48 = db.and %45, %46, %47 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      %49 = db.or %44, %48 : !db.nullable<i1>, !db.nullable<i1>
      tuples.return %49 : !db.nullable<i1>
    } attributes {evaluationCost = 2.002000e+03 : f64, rows = 5976.5625 : f64, selectivity = 0.05859375 : f64}
    %3 = dbq.scan  {pushdown = ["d_month_seq not null", "d_month_seq >= 1212", "d_month_seq <= 1223", "d_month_seq not null", "d_month_seq not null"], rows = 285.34765625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32}), d_qoy => @date_dim::@d_qoy({type = !db.nullable<i32>})} datasource: "0000FEFF00000500000000000000FEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000502000300010000000000000003000400BC040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000302000300010000000000000003000400C7040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_store_sk not null", "ss_sold_date_sk not null", "ss_store_sk not null"], rows = 27254062.772460938 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = i32}), ss_sales_price => @store_sales::@ss_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32}), ss_store_sk => @store_sales::@ss_store_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.join inner %3, %4  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 106461.18270492554 : f64}
    %6 = dbq.join inner %2, %5  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6237.9599241167307 : f64}
    %7 = dbq.join inner %0, %6  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6237.9599241167307 : f64}
    %8 = dbq.aggregate %7 [@item::@i_manufact_id,@date_dim::@d_qoy] computes : [@tmp_attr::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %13 = relalg.aggrfn sum @store_sales::@ss_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %13 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 6237.9599241167307 : f64}
    %9 = dbq.fence %8 (%arg0: !tuples.tuplestream){
      %13 = relalg.window %arg0 partitionBy : [@item::@i_manufact_id] orderBy : [] rows_between : -9223372036854775808 and 9223372036854775807 computes : [@aggr_rw_u_1::@rw0({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw_u_1::@rw1({type = i64})] (%arg1: !tuples.tuplestream,%arg2: !tuples.tuple){
        %14 = relalg.aggrfn sum @tmp_attr::@sum_0 %arg1 : !db.nullable<!db.decimal<7, 2>>
        %15 = relalg.aggrfn count @tmp_attr::@sum_0 %arg1 : i64
        tuples.return %14, %15 : !db.nullable<!db.decimal<7, 2>>, i64
      }
      tuples.return %13 : !tuples.tuplestream
    } attributes {rows = 6237.9599241167307 : f64}
    %10 = dbq.map %9 computes : [@tmp_attr_u_1::@avg({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %13 = tuples.getcol %arg0 @aggr_rw_u_1::@rw0 : !db.nullable<!db.decimal<7, 2>>
      %14 = tuples.getcol %arg0 @aggr_rw_u_1::@rw1 : i64
      %15 = db.cast %14 : i64 -> !db.decimal<19, 0>
      %16 = db.div %13 : !db.nullable<!db.decimal<7, 2>>, %15 : !db.decimal<19, 0>
      tuples.return %16 : !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 6237.9599241167307 : f64}
    %11 = dbq.filter %10 (%arg0: !tuples.tuple){
      %13 = db.constant("0.1") : !db.decimal<38, 12>
      %14 = db.constant(0 : i32) : !db.decimal<26, 21>
      %15 = tuples.getcol %arg0 @tmp_attr_u_1::@avg : !db.nullable<!db.decimal<26, 21>>
      %16 = db.compare gt %15 : !db.nullable<!db.decimal<26, 21>>, %14 : !db.decimal<26, 21>
      %17 = db.derive_truth %16 : !db.nullable<i1>
      %18 = scf.if %17 -> (!db.nullable<!db.decimal<38, 12>>) {
        %20 = tuples.getcol %arg0 @tmp_attr::@sum_0 : !db.nullable<!db.decimal<7, 2>>
        %21 = db.cast %20 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<!db.decimal<26, 21>>
        %22 = db.sub %21 : !db.nullable<!db.decimal<26, 21>>, %15 : !db.nullable<!db.decimal<26, 21>>
        %23 = db.runtime_call "AbsDecimal"(%22) : (!db.nullable<!db.decimal<26, 21>>) -> !db.nullable<!db.decimal<26, 21>>
        %24 = db.div %23 : !db.nullable<!db.decimal<26, 21>>, %15 : !db.nullable<!db.decimal<26, 21>>
        scf.yield %24 : !db.nullable<!db.decimal<38, 12>>
      } else {
        %20 = db.null : <!db.decimal<38, 12>>
        scf.yield %20 : !db.nullable<!db.decimal<38, 12>>
      }
      %19 = db.compare gt %18 : !db.nullable<!db.decimal<38, 12>>, %13 : !db.decimal<38, 12>
      tuples.return %19 : !db.nullable<i1>
    } attributes {evaluationCost = 1.001000e+03 : f64, rows = 389.87249525729567 : f64}
    %12 = dbq.topk 100 %11 [(@tmp_attr_u_1::@avg,asc),(@tmp_attr::@sum_0,asc),(@item::@i_manufact_id,asc)] strategy = heap
    dbq.result %12 [@item::@i_manufact_id,@tmp_attr::@sum_0,@tmp_attr_u_1::@avg] => ["i_manufact_id", "sum_sales", "avg_quarterly_sales"] : !subop.local_table<[i_manufact_id$0 : !db.nullable<i32>, sum_0$0 : !db.nullable<!db.decimal<7, 2>>, avg$0 : !db.nullable<!db.decimal<26, 21>>], ["i_manufact_id", "sum_sales", "avg_quarterly_sales"]> {result_id = 0 : i32, workers = 10 : i64}
    return
  }
}

