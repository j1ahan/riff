module {
  dbq.table @date_dim {columns = {d_date_sk = i32, d_moy = !db.nullable<i32>}}
  dbq.table @item {columns = {i_brand = !db.nullable<!db.char<50>>, i_category = !db.nullable<!db.char<50>>, i_class = !db.nullable<!db.char<50>>, i_item_sk = i32}}
  dbq.table @store {columns = {s_company_name = !db.nullable<!db.string>, s_store_name = !db.nullable<!db.string>, s_store_sk = i32}}
  dbq.table @store_sales {columns = {ss_item_sk = i32, ss_sales_price = !db.nullable<!db.decimal<7, 2>>, ss_sold_date_sk = i32, ss_store_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_brand => @item::@i_brand({type = !db.nullable<!db.char<50>>}), i_category => @item::@i_category({type = !db.nullable<!db.char<50>>}), i_class => @item::@i_class({type = !db.nullable<!db.char<50>>}), i_item_sk => @item::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_store_sk not null", "ss_sold_date_sk not null", "ss_store_sk not null"], rows = 27254062.772460938 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = i32}), ss_sales_price => @store_sales::@ss_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32}), ss_store_sk => @store_sales::@ss_store_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.filter %0 (%arg0: !tuples.tuple){
      %14 = db.constant("jewelry boxes") : !db.string
      %15 = db.constant("rock") : !db.string
      %16 = db.constant("shirts") : !db.string
      %17 = db.constant("Jewelry") : !db.string
      %18 = db.constant("Music") : !db.string
      %19 = db.constant("Men") : !db.string
      %20 = db.constant("athletic") : !db.string
      %21 = db.constant("decor") : !db.string
      %22 = db.constant("school-uniforms") : !db.string
      %23 = db.constant("Shoes") : !db.string
      %24 = db.constant("Home") : !db.string
      %25 = db.constant("Children") : !db.string
      %26 = tuples.getcol %arg0 @item::@i_category : !db.nullable<!db.char<50>>
      %27 = db.cast %26 : !db.nullable<!db.char<50>> -> !db.nullable<!db.string>
      %28 = db.oneof %27 : !db.nullable<!db.string> ? %25, %24, %23 : !db.string, !db.string, !db.string
      %29 = tuples.getcol %arg0 @item::@i_class : !db.nullable<!db.char<50>>
      %30 = db.cast %29 : !db.nullable<!db.char<50>> -> !db.nullable<!db.string>
      %31 = db.oneof %30 : !db.nullable<!db.string> ? %22, %21, %20 : !db.string, !db.string, !db.string
      %32 = db.and %28, %31 : !db.nullable<i1>, !db.nullable<i1>
      %33 = db.oneof %27 : !db.nullable<!db.string> ? %19, %18, %17 : !db.string, !db.string, !db.string
      %34 = db.oneof %30 : !db.nullable<!db.string> ? %16, %15, %14 : !db.string, !db.string, !db.string
      %35 = db.and %33, %34 : !db.nullable<i1>, !db.nullable<i1>
      %36 = db.or %32, %35 : !db.nullable<i1>, !db.nullable<i1>
      tuples.return %36 : !db.nullable<i1>
    } attributes {evaluationCost = 2.002000e+03 : f64, rows = 11953.125 : f64, selectivity = 0.1171875 : f64}
    %3 = dbq.scan  {pushdown = ["d_year not null", "d_year >= 2002", "d_year <= 2002", "d_year not null", "d_year not null"], rows = 428.021484375 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32}), d_moy => @date_dim::@d_moy({type = !db.nullable<i32>})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000502000300010000000000000003000400D2070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000302000300010000000000000003000400D2070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.join inner %3, %1  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 159691.77405738831 : f64}
    %5 = dbq.join inner %2, %4  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 18713.879772350192 : f64}
    %6 = dbq.scan  {rows = 1.020000e+02 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_company_name => @store::@s_company_name({type = !db.nullable<!db.string>}), s_store_name => @store::@s_store_name({type = !db.nullable<!db.string>}), s_store_sk => @store::@s_store_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %7 = dbq.join inner %6, %5  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 18713.879772350192 : f64}
    %8 = dbq.aggregate %7 [@item::@i_category,@item::@i_class,@item::@i_brand,@store::@s_store_name,@store::@s_company_name,@date_dim::@d_moy] computes : [@tmp_attr::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %14 = relalg.aggrfn sum @store_sales::@ss_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %14 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 18713.879772350192 : f64}
    %9 = dbq.fence %8 (%arg0: !tuples.tuplestream){
      %14 = relalg.window %arg0 partitionBy : [@item::@i_category,@item::@i_brand,@store::@s_store_name,@store::@s_company_name] orderBy : [] rows_between : -9223372036854775808 and 9223372036854775807 computes : [@aggr_rw_u_1::@rw0({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw_u_1::@rw1({type = i64})] (%arg1: !tuples.tuplestream,%arg2: !tuples.tuple){
        %15 = relalg.aggrfn sum @tmp_attr::@sum_0 %arg1 : !db.nullable<!db.decimal<7, 2>>
        %16 = relalg.aggrfn count @tmp_attr::@sum_0 %arg1 : i64
        tuples.return %15, %16 : !db.nullable<!db.decimal<7, 2>>, i64
      }
      tuples.return %14 : !tuples.tuplestream
    } attributes {rows = 18713.879772350192 : f64}
    %10 = dbq.map %9 computes : [@tmp_attr_u_1::@avg({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %14 = tuples.getcol %arg0 @aggr_rw_u_1::@rw1 : i64
      %15 = tuples.getcol %arg0 @aggr_rw_u_1::@rw0 : !db.nullable<!db.decimal<7, 2>>
      %16 = db.cast %14 : i64 -> !db.decimal<19, 0>
      %17 = db.div %15 : !db.nullable<!db.decimal<7, 2>>, %16 : !db.decimal<19, 0>
      tuples.return %17 : !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 18713.879772350192 : f64}
    %11 = dbq.filter %10 (%arg0: !tuples.tuple){
      %14 = db.constant("0.1") : !db.decimal<38, 12>
      %15 = db.constant(0 : i32) : !db.decimal<26, 21>
      %16 = tuples.getcol %arg0 @tmp_attr_u_1::@avg : !db.nullable<!db.decimal<26, 21>>
      %17 = db.compare neq %16 : !db.nullable<!db.decimal<26, 21>>, %15 : !db.decimal<26, 21>
      %18 = db.derive_truth %17 : !db.nullable<i1>
      %19 = scf.if %18 -> (!db.nullable<!db.decimal<38, 12>>) {
        %21 = tuples.getcol %arg0 @tmp_attr::@sum_0 : !db.nullable<!db.decimal<7, 2>>
        %22 = db.cast %21 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<!db.decimal<26, 21>>
        %23 = db.sub %22 : !db.nullable<!db.decimal<26, 21>>, %16 : !db.nullable<!db.decimal<26, 21>>
        %24 = db.runtime_call "AbsDecimal"(%23) : (!db.nullable<!db.decimal<26, 21>>) -> !db.nullable<!db.decimal<26, 21>>
        %25 = db.div %24 : !db.nullable<!db.decimal<26, 21>>, %16 : !db.nullable<!db.decimal<26, 21>>
        scf.yield %25 : !db.nullable<!db.decimal<38, 12>>
      } else {
        %21 = db.null : <!db.decimal<38, 12>>
        scf.yield %21 : !db.nullable<!db.decimal<38, 12>>
      }
      %20 = db.compare gt %19 : !db.nullable<!db.decimal<38, 12>>, %14 : !db.decimal<38, 12>
      tuples.return %20 : !db.nullable<i1>
    } attributes {evaluationCost = 1.001000e+03 : f64, rows = 1169.617485771887 : f64}
    %12 = dbq.map %11 computes : [@map_u_8::@tmp_attr_u_3({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %14 = tuples.getcol %arg0 @tmp_attr::@sum_0 : !db.nullable<!db.decimal<7, 2>>
      %15 = tuples.getcol %arg0 @tmp_attr_u_1::@avg : !db.nullable<!db.decimal<26, 21>>
      %16 = db.cast %14 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<!db.decimal<26, 21>>
      %17 = db.sub %16 : !db.nullable<!db.decimal<26, 21>>, %15 : !db.nullable<!db.decimal<26, 21>>
      tuples.return %17 : !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 1169.617485771887 : f64}
    %13 = dbq.topk 100 %12 [(@map_u_8::@tmp_attr_u_3,asc),(@store::@s_store_name,asc)] strategy = heap
    dbq.result %13 [@item::@i_category,@item::@i_class,@item::@i_brand,@store::@s_store_name,@store::@s_company_name,@date_dim::@d_moy,@tmp_attr::@sum_0,@tmp_attr_u_1::@avg] => ["i_category", "i_class", "i_brand", "s_store_name", "s_company_name", "d_moy", "sum_sales", "avg_monthly_sales"] : !subop.local_table<[i_category$0 : !db.nullable<!db.char<50>>, i_class$0 : !db.nullable<!db.char<50>>, i_brand$0 : !db.nullable<!db.char<50>>, s_store_name$0 : !db.nullable<!db.string>, s_company_name$0 : !db.nullable<!db.string>, d_moy$0 : !db.nullable<i32>, sum_0$0 : !db.nullable<!db.decimal<7, 2>>, avg$0 : !db.nullable<!db.decimal<26, 21>>], ["i_category", "i_class", "i_brand", "s_store_name", "s_company_name", "d_moy", "sum_sales", "avg_monthly_sales"]> {result_id = 0 : i32}
    return
  }
}

