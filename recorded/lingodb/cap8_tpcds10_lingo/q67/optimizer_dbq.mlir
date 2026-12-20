module {
  dbq.table @date_dim {columns = {d_date_sk = i32, d_moy = !db.nullable<i32>, d_qoy = !db.nullable<i32>, d_year = !db.nullable<i32>}}
  dbq.table @item {columns = {i_brand = !db.nullable<!db.char<50>>, i_category = !db.nullable<!db.char<50>>, i_class = !db.nullable<!db.char<50>>, i_item_sk = i32, i_product_name = !db.nullable<!db.char<50>>}}
  dbq.table @store {columns = {s_store_id = !db.char<16>, s_store_sk = i32}}
  dbq.table @store_sales {columns = {ss_item_sk = i32, ss_quantity = !db.nullable<i32>, ss_sales_price = !db.nullable<!db.decimal<7, 2>>, ss_sold_date_sk = i32, ss_store_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_store_sk not null", "ss_sold_date_sk not null", "ss_store_sk not null"], rows = 27254062.772460938 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = i32}), ss_quantity => @store_sales::@ss_quantity({type = !db.nullable<i32>}), ss_sales_price => @store_sales::@ss_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32}), ss_store_sk => @store_sales::@ss_store_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["d_month_seq not null", "d_month_seq >= 1178", "d_month_seq <= 1189", "d_month_seq not null", "d_month_seq not null"], rows = 499.3583984375 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32}), d_moy => @date_dim::@d_moy({type = !db.nullable<i32>}), d_qoy => @date_dim::@d_qoy({type = !db.nullable<i32>}), d_year => @date_dim::@d_year({type = !db.nullable<i32>})} datasource: "0000FEFF00000500000000000000FEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F7365710000010000000000000000000100020005020003000100000000000000030004009A040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000302000300010000000000000003000400A5040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {rows = 1.020000e+02 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_store_id => @store::@s_store_id({type = !db.char<16>}), s_store_sk => @store::@s_store_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.join inner %1, %0  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 186307.06973361966 : f64}
    %4 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_brand => @item::@i_brand({type = !db.nullable<!db.char<50>>}), i_category => @item::@i_category({type = !db.nullable<!db.char<50>>}), i_class => @item::@i_class({type = !db.nullable<!db.char<50>>}), i_item_sk => @item::@i_item_sk({type = i32}), i_product_name => @item::@i_product_name({type = !db.nullable<!db.char<50>>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.join inner %2, %3  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 186307.06973361966 : f64}
    %6 = dbq.join inner %4, %5  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 186307.06973361966 : f64}
    %7 = dbq.map %6 computes : [@aggMap::@tmp_attr_u_2({type = !db.decimal<26, 2>})] (%arg0: !tuples.tuple){
      %61 = db.constant(0 : i32) : !db.decimal<26, 2>
      %62 = tuples.getcol %arg0 @store_sales::@ss_sales_price : !db.nullable<!db.decimal<7, 2>>
      %63 = tuples.getcol %arg0 @store_sales::@ss_quantity : !db.nullable<i32>
      %64 = db.cast %63 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %65 = db.mul %62 : !db.nullable<!db.decimal<7, 2>>, %64 : !db.nullable<!db.decimal<19, 0>>
      %66 = db.isnull %65 : <!db.decimal<26, 2>>
      %67 = db.not %66 : i1
      %68 = scf.if %67 -> (!db.decimal<26, 2>) {
        %69 = db.nullable_get_val %65 : <!db.decimal<26, 2>>
        scf.yield %69 : !db.decimal<26, 2>
      } else {
        scf.yield %61 : !db.decimal<26, 2>
      }
      tuples.return %68 : !db.decimal<26, 2>
    } attributes {rows = 186307.06973361966 : f64}
    %8 = dbq.aggregate %7 [@item::@i_category,@item::@i_class,@item::@i_brand,@item::@i_product_name,@date_dim::@d_year,@date_dim::@d_qoy,@date_dim::@d_moy,@store::@s_store_id] computes : [@groupingSetAgg_0::@sum_1({type = !db.decimal<26, 2>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %61 = relalg.aggrfn sum @aggMap::@tmp_attr_u_2 %arg0 : !db.decimal<26, 2>
      tuples.return %61 : !db.decimal<26, 2>
    } strategy = hash attributes {rows = 186307.06973361966 : f64}
    %9:2 = dbq.tmp %8 [@store::@s_store_id,@date_dim::@d_year,@item::@i_brand,@item::@i_category,@date_dim::@d_qoy,@item::@i_product_name,@groupingSetAgg_0::@sum_1,@item::@i_class,@date_dim::@d_moy] -> !tuples.tuplestream, !tuples.tuplestream
    %10 = dbq.map %9#1 computes : [@groupingSetMapToNull_0::@tmp_0({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_0::@tmp_1({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_0::@tmp_2({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_0::@tmp_3({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_0::@tmp_4({type = !db.nullable<i32>}),@groupingSetMapToNull_0::@tmp_5({type = !db.nullable<i32>}),@groupingSetMapToNull_0::@tmp_6({type = !db.nullable<i32>}),@groupingSetMapToNull_0::@tmp_7({type = !db.nullable<!db.char<16>>})] (%arg0: !tuples.tuple){
      %61 = tuples.getcol %arg0 @item::@i_category : !db.nullable<!db.char<50>>
      %62 = tuples.getcol %arg0 @item::@i_class : !db.nullable<!db.char<50>>
      %63 = tuples.getcol %arg0 @item::@i_brand : !db.nullable<!db.char<50>>
      %64 = tuples.getcol %arg0 @item::@i_product_name : !db.nullable<!db.char<50>>
      %65 = tuples.getcol %arg0 @date_dim::@d_year : !db.nullable<i32>
      %66 = tuples.getcol %arg0 @date_dim::@d_qoy : !db.nullable<i32>
      %67 = tuples.getcol %arg0 @date_dim::@d_moy : !db.nullable<i32>
      %68 = tuples.getcol %arg0 @store::@s_store_id : !db.char<16>
      %69 = db.as_nullable %68 : !db.char<16> -> <!db.char<16>>
      tuples.return %61, %62, %63, %64, %65, %66, %67, %69 : !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<!db.char<16>>
    } attributes {rows = 186307.06973361966 : f64}
    %11 = dbq.map %10 computes : [@aggMap::@intval0({type = i64})] (%arg0: !tuples.tuple){
      %c0_i64 = arith.constant 0 : i64
      tuples.return %c0_i64 : i64
    } attributes {rows = 186307.06973361966 : f64}
    %12 = dbq.aggregate %9#0 [@item::@i_category,@item::@i_class,@item::@i_brand,@item::@i_product_name,@date_dim::@d_year,@date_dim::@d_qoy,@date_dim::@d_moy] computes : [@groupingSetAgg_1::@sum_1({type = !db.decimal<26, 2>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %61 = relalg.aggrfn sum @groupingSetAgg_0::@sum_1 %arg0 : !db.decimal<26, 2>
      tuples.return %61 : !db.decimal<26, 2>
    } strategy = hash attributes {rows = 186307.06973361966 : f64}
    %13:2 = dbq.tmp %12 [@groupingSetAgg_1::@sum_1,@item::@i_brand,@item::@i_category,@date_dim::@d_qoy,@date_dim::@d_year,@item::@i_product_name,@item::@i_class,@date_dim::@d_moy] -> !tuples.tuplestream, !tuples.tuplestream
    %14 = dbq.map %13#1 computes : [@groupingSet_1::@tmp_7({type = !db.nullable<!db.char<16>>})] (%arg0: !tuples.tuple){
      %61 = db.null : <!db.char<16>>
      tuples.return %61 : !db.nullable<!db.char<16>>
    } attributes {rows = 186307.06973361966 : f64}
    %15 = dbq.map %14 computes : [@groupingSetMapToNull_1::@tmp_0({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_1::@tmp_1({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_1::@tmp_2({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_1::@tmp_3({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_1::@tmp_4({type = !db.nullable<i32>}),@groupingSetMapToNull_1::@tmp_5({type = !db.nullable<i32>}),@groupingSetMapToNull_1::@tmp_6({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %61 = tuples.getcol %arg0 @item::@i_category : !db.nullable<!db.char<50>>
      %62 = tuples.getcol %arg0 @item::@i_class : !db.nullable<!db.char<50>>
      %63 = tuples.getcol %arg0 @item::@i_brand : !db.nullable<!db.char<50>>
      %64 = tuples.getcol %arg0 @item::@i_product_name : !db.nullable<!db.char<50>>
      %65 = tuples.getcol %arg0 @date_dim::@d_year : !db.nullable<i32>
      %66 = tuples.getcol %arg0 @date_dim::@d_qoy : !db.nullable<i32>
      %67 = tuples.getcol %arg0 @date_dim::@d_moy : !db.nullable<i32>
      tuples.return %61, %62, %63, %64, %65, %66, %67 : !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>
    } attributes {rows = 186307.06973361966 : f64}
    %16 = dbq.map %15 computes : [@aggMap::@intval128({type = i64})] (%arg0: !tuples.tuple){
      %c128_i64 = arith.constant 128 : i64
      tuples.return %c128_i64 : i64
    } attributes {rows = 186307.06973361966 : f64}
    %17 = dbq.aggregate %13#0 [@item::@i_category,@item::@i_class,@item::@i_brand,@item::@i_product_name,@date_dim::@d_year,@date_dim::@d_qoy] computes : [@groupingSetAgg_2::@sum_1({type = !db.decimal<26, 2>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %61 = relalg.aggrfn sum @groupingSetAgg_1::@sum_1 %arg0 : !db.decimal<26, 2>
      tuples.return %61 : !db.decimal<26, 2>
    } strategy = hash attributes {rows = 186307.06973361966 : f64}
    %18:2 = dbq.tmp %17 [@item::@i_brand,@item::@i_category,@date_dim::@d_qoy,@groupingSetAgg_2::@sum_1,@date_dim::@d_year,@item::@i_product_name,@item::@i_class] -> !tuples.tuplestream, !tuples.tuplestream
    %19 = dbq.map %18#1 computes : [@groupingSet_2::@tmp_6({type = !db.nullable<i32>}),@groupingSet_2::@tmp_7({type = !db.nullable<!db.char<16>>})] (%arg0: !tuples.tuple){
      %61 = db.null : <i32>
      %62 = db.null : <!db.char<16>>
      tuples.return %61, %62 : !db.nullable<i32>, !db.nullable<!db.char<16>>
    } attributes {rows = 186307.06973361966 : f64}
    %20 = dbq.map %19 computes : [@groupingSetMapToNull_2::@tmp_0({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_2::@tmp_1({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_2::@tmp_2({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_2::@tmp_3({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_2::@tmp_4({type = !db.nullable<i32>}),@groupingSetMapToNull_2::@tmp_5({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %61 = tuples.getcol %arg0 @item::@i_category : !db.nullable<!db.char<50>>
      %62 = tuples.getcol %arg0 @item::@i_class : !db.nullable<!db.char<50>>
      %63 = tuples.getcol %arg0 @item::@i_brand : !db.nullable<!db.char<50>>
      %64 = tuples.getcol %arg0 @item::@i_product_name : !db.nullable<!db.char<50>>
      %65 = tuples.getcol %arg0 @date_dim::@d_year : !db.nullable<i32>
      %66 = tuples.getcol %arg0 @date_dim::@d_qoy : !db.nullable<i32>
      tuples.return %61, %62, %63, %64, %65, %66 : !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<i32>, !db.nullable<i32>
    } attributes {rows = 186307.06973361966 : f64}
    %21 = dbq.map %20 computes : [@aggMap::@intval192({type = i64})] (%arg0: !tuples.tuple){
      %c192_i64 = arith.constant 192 : i64
      tuples.return %c192_i64 : i64
    } attributes {rows = 186307.06973361966 : f64}
    %22 = dbq.aggregate %18#0 [@item::@i_category,@item::@i_class,@item::@i_brand,@item::@i_product_name,@date_dim::@d_year] computes : [@groupingSetAgg_3::@sum_1({type = !db.decimal<26, 2>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %61 = relalg.aggrfn sum @groupingSetAgg_2::@sum_1 %arg0 : !db.decimal<26, 2>
      tuples.return %61 : !db.decimal<26, 2>
    } strategy = hash attributes {rows = 186307.06973361966 : f64}
    %23:2 = dbq.tmp %22 [@item::@i_brand,@item::@i_category,@groupingSetAgg_3::@sum_1,@date_dim::@d_year,@item::@i_product_name,@item::@i_class] -> !tuples.tuplestream, !tuples.tuplestream
    %24 = dbq.map %23#1 computes : [@groupingSet_3::@tmp_5({type = !db.nullable<i32>}),@groupingSet_3::@tmp_6({type = !db.nullable<i32>}),@groupingSet_3::@tmp_7({type = !db.nullable<!db.char<16>>})] (%arg0: !tuples.tuple){
      %61 = db.null : <i32>
      %62 = db.null : <!db.char<16>>
      tuples.return %61, %61, %62 : !db.nullable<i32>, !db.nullable<i32>, !db.nullable<!db.char<16>>
    } attributes {rows = 186307.06973361966 : f64}
    %25 = dbq.map %24 computes : [@groupingSetMapToNull_3::@tmp_0({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_3::@tmp_1({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_3::@tmp_2({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_3::@tmp_3({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_3::@tmp_4({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %61 = tuples.getcol %arg0 @item::@i_category : !db.nullable<!db.char<50>>
      %62 = tuples.getcol %arg0 @item::@i_class : !db.nullable<!db.char<50>>
      %63 = tuples.getcol %arg0 @item::@i_brand : !db.nullable<!db.char<50>>
      %64 = tuples.getcol %arg0 @item::@i_product_name : !db.nullable<!db.char<50>>
      %65 = tuples.getcol %arg0 @date_dim::@d_year : !db.nullable<i32>
      tuples.return %61, %62, %63, %64, %65 : !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<i32>
    } attributes {rows = 186307.06973361966 : f64}
    %26 = dbq.map %25 computes : [@aggMap::@intval224({type = i64})] (%arg0: !tuples.tuple){
      %c224_i64 = arith.constant 224 : i64
      tuples.return %c224_i64 : i64
    } attributes {rows = 186307.06973361966 : f64}
    %27 = dbq.aggregate %23#0 [@item::@i_category,@item::@i_class,@item::@i_brand,@item::@i_product_name] computes : [@groupingSetAgg_4::@sum_1({type = !db.decimal<26, 2>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %61 = relalg.aggrfn sum @groupingSetAgg_3::@sum_1 %arg0 : !db.decimal<26, 2>
      tuples.return %61 : !db.decimal<26, 2>
    } strategy = hash attributes {rows = 186307.06973361966 : f64}
    %28:2 = dbq.tmp %27 [@item::@i_brand,@item::@i_category,@item::@i_product_name,@item::@i_class,@groupingSetAgg_4::@sum_1] -> !tuples.tuplestream, !tuples.tuplestream
    %29 = dbq.map %28#1 computes : [@groupingSet_4::@tmp_4({type = !db.nullable<i32>}),@groupingSet_4::@tmp_5({type = !db.nullable<i32>}),@groupingSet_4::@tmp_6({type = !db.nullable<i32>}),@groupingSet_4::@tmp_7({type = !db.nullable<!db.char<16>>})] (%arg0: !tuples.tuple){
      %61 = db.null : <i32>
      %62 = db.null : <!db.char<16>>
      tuples.return %61, %61, %61, %62 : !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<!db.char<16>>
    } attributes {rows = 186307.06973361966 : f64}
    %30 = dbq.map %29 computes : [@groupingSetMapToNull_4::@tmp_0({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_4::@tmp_1({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_4::@tmp_2({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_4::@tmp_3({type = !db.nullable<!db.char<50>>})] (%arg0: !tuples.tuple){
      %61 = tuples.getcol %arg0 @item::@i_category : !db.nullable<!db.char<50>>
      %62 = tuples.getcol %arg0 @item::@i_class : !db.nullable<!db.char<50>>
      %63 = tuples.getcol %arg0 @item::@i_brand : !db.nullable<!db.char<50>>
      %64 = tuples.getcol %arg0 @item::@i_product_name : !db.nullable<!db.char<50>>
      tuples.return %61, %62, %63, %64 : !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>
    } attributes {rows = 186307.06973361966 : f64}
    %31 = dbq.map %30 computes : [@aggMap::@intval240({type = i64})] (%arg0: !tuples.tuple){
      %c240_i64 = arith.constant 240 : i64
      tuples.return %c240_i64 : i64
    } attributes {rows = 186307.06973361966 : f64}
    %32 = dbq.aggregate %28#0 [@item::@i_category,@item::@i_class,@item::@i_brand] computes : [@groupingSetAgg_5::@sum_1({type = !db.decimal<26, 2>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %61 = relalg.aggrfn sum @groupingSetAgg_4::@sum_1 %arg0 : !db.decimal<26, 2>
      tuples.return %61 : !db.decimal<26, 2>
    } strategy = hash attributes {rows = 186307.06973361966 : f64}
    %33:2 = dbq.tmp %32 [@item::@i_category,@item::@i_brand,@item::@i_class,@groupingSetAgg_5::@sum_1] -> !tuples.tuplestream, !tuples.tuplestream
    %34 = dbq.map %33#1 computes : [@groupingSet_5::@tmp_3({type = !db.nullable<!db.char<50>>}),@groupingSet_5::@tmp_4({type = !db.nullable<i32>}),@groupingSet_5::@tmp_5({type = !db.nullable<i32>}),@groupingSet_5::@tmp_6({type = !db.nullable<i32>}),@groupingSet_5::@tmp_7({type = !db.nullable<!db.char<16>>})] (%arg0: !tuples.tuple){
      %61 = db.null : <!db.char<50>>
      %62 = db.null : <i32>
      %63 = db.null : <!db.char<16>>
      tuples.return %61, %62, %62, %62, %63 : !db.nullable<!db.char<50>>, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<!db.char<16>>
    } attributes {rows = 186307.06973361966 : f64}
    %35 = dbq.map %34 computes : [@groupingSetMapToNull_5::@tmp_0({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_5::@tmp_1({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_5::@tmp_2({type = !db.nullable<!db.char<50>>})] (%arg0: !tuples.tuple){
      %61 = tuples.getcol %arg0 @item::@i_category : !db.nullable<!db.char<50>>
      %62 = tuples.getcol %arg0 @item::@i_class : !db.nullable<!db.char<50>>
      %63 = tuples.getcol %arg0 @item::@i_brand : !db.nullable<!db.char<50>>
      tuples.return %61, %62, %63 : !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>
    } attributes {rows = 186307.06973361966 : f64}
    %36 = dbq.map %35 computes : [@aggMap::@intval248({type = i64})] (%arg0: !tuples.tuple){
      %c248_i64 = arith.constant 248 : i64
      tuples.return %c248_i64 : i64
    } attributes {rows = 186307.06973361966 : f64}
    %37 = dbq.aggregate %33#0 [@item::@i_category,@item::@i_class] computes : [@groupingSetAgg_6::@sum_1({type = !db.decimal<26, 2>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %61 = relalg.aggrfn sum @groupingSetAgg_5::@sum_1 %arg0 : !db.decimal<26, 2>
      tuples.return %61 : !db.decimal<26, 2>
    } strategy = hash attributes {rows = 186307.06973361966 : f64}
    %38:2 = dbq.tmp %37 [@item::@i_category,@groupingSetAgg_6::@sum_1,@item::@i_class] -> !tuples.tuplestream, !tuples.tuplestream
    %39 = dbq.map %38#1 computes : [@groupingSet_6::@tmp_2({type = !db.nullable<!db.char<50>>}),@groupingSet_6::@tmp_3({type = !db.nullable<!db.char<50>>}),@groupingSet_6::@tmp_4({type = !db.nullable<i32>}),@groupingSet_6::@tmp_5({type = !db.nullable<i32>}),@groupingSet_6::@tmp_6({type = !db.nullable<i32>}),@groupingSet_6::@tmp_7({type = !db.nullable<!db.char<16>>})] (%arg0: !tuples.tuple){
      %61 = db.null : <!db.char<50>>
      %62 = db.null : <i32>
      %63 = db.null : <!db.char<16>>
      tuples.return %61, %61, %62, %62, %62, %63 : !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<!db.char<16>>
    } attributes {rows = 186307.06973361966 : f64}
    %40 = dbq.map %39 computes : [@groupingSetMapToNull_6::@tmp_0({type = !db.nullable<!db.char<50>>}),@groupingSetMapToNull_6::@tmp_1({type = !db.nullable<!db.char<50>>})] (%arg0: !tuples.tuple){
      %61 = tuples.getcol %arg0 @item::@i_category : !db.nullable<!db.char<50>>
      %62 = tuples.getcol %arg0 @item::@i_class : !db.nullable<!db.char<50>>
      tuples.return %61, %62 : !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>
    } attributes {rows = 186307.06973361966 : f64}
    %41 = dbq.map %40 computes : [@aggMap::@intval252({type = i64})] (%arg0: !tuples.tuple){
      %c252_i64 = arith.constant 252 : i64
      tuples.return %c252_i64 : i64
    } attributes {rows = 186307.06973361966 : f64}
    %42 = dbq.aggregate %38#0 [@item::@i_category] computes : [@groupingSetAgg_7::@sum_1({type = !db.decimal<26, 2>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %61 = relalg.aggrfn sum @groupingSetAgg_6::@sum_1 %arg0 : !db.decimal<26, 2>
      tuples.return %61 : !db.decimal<26, 2>
    } strategy = hash attributes {rows = 186307.06973361966 : f64}
    %43:2 = dbq.tmp %42 [@groupingSetAgg_7::@sum_1,@item::@i_category] -> !tuples.tuplestream, !tuples.tuplestream
    %44 = dbq.map %43#1 computes : [@groupingSet_7::@tmp_1({type = !db.nullable<!db.char<50>>}),@groupingSet_7::@tmp_2({type = !db.nullable<!db.char<50>>}),@groupingSet_7::@tmp_3({type = !db.nullable<!db.char<50>>}),@groupingSet_7::@tmp_4({type = !db.nullable<i32>}),@groupingSet_7::@tmp_5({type = !db.nullable<i32>}),@groupingSet_7::@tmp_6({type = !db.nullable<i32>}),@groupingSet_7::@tmp_7({type = !db.nullable<!db.char<16>>})] (%arg0: !tuples.tuple){
      %61 = db.null : <!db.char<50>>
      %62 = db.null : <i32>
      %63 = db.null : <!db.char<16>>
      tuples.return %61, %61, %61, %62, %62, %62, %63 : !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<!db.char<16>>
    } attributes {rows = 186307.06973361966 : f64}
    %45 = dbq.map %44 computes : [@groupingSetMapToNull_7::@tmp_0({type = !db.nullable<!db.char<50>>})] (%arg0: !tuples.tuple){
      %61 = tuples.getcol %arg0 @item::@i_category : !db.nullable<!db.char<50>>
      tuples.return %61 : !db.nullable<!db.char<50>>
    } attributes {rows = 186307.06973361966 : f64}
    %46 = dbq.map %45 computes : [@aggMap::@intval254({type = i64})] (%arg0: !tuples.tuple){
      %c254_i64 = arith.constant 254 : i64
      tuples.return %c254_i64 : i64
    } attributes {rows = 186307.06973361966 : f64}
    %47 = dbq.aggregate %43#0 [] computes : [@groupingSetAgg_8::@sum_1({type = !db.decimal<26, 2>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %61 = relalg.aggrfn sum @groupingSetAgg_7::@sum_1 %arg0 : !db.decimal<26, 2>
      tuples.return %61 : !db.decimal<26, 2>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %48 = dbq.map %47 computes : [@groupingSet_8::@tmp_0({type = !db.nullable<!db.char<50>>}),@groupingSet_8::@tmp_1({type = !db.nullable<!db.char<50>>}),@groupingSet_8::@tmp_2({type = !db.nullable<!db.char<50>>}),@groupingSet_8::@tmp_3({type = !db.nullable<!db.char<50>>}),@groupingSet_8::@tmp_4({type = !db.nullable<i32>}),@groupingSet_8::@tmp_5({type = !db.nullable<i32>}),@groupingSet_8::@tmp_6({type = !db.nullable<i32>}),@groupingSet_8::@tmp_7({type = !db.nullable<!db.char<16>>})] (%arg0: !tuples.tuple){
      %61 = db.null : <!db.char<50>>
      %62 = db.null : <i32>
      %63 = db.null : <!db.char<16>>
      tuples.return %61, %61, %61, %61, %62, %62, %62, %63 : !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<!db.char<50>>, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<!db.char<16>>
    } attributes {rows = 1.000000e+00 : f64}
    %49 = dbq.map %48 computes : [@aggMap::@intval255({type = i64})] (%arg0: !tuples.tuple){
      %c255_i64 = arith.constant 255 : i64
      tuples.return %c255_i64 : i64
    } attributes {rows = 1.000000e+00 : f64}
    %50 = dbq.fence %11, %16 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %61 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion1::@tmp_0({type = !db.nullable<!db.char<50>>})=[@groupingSetMapToNull_0::@tmp_0,@groupingSetMapToNull_1::@tmp_0], @rollupUnion1::@tmp_1({type = !db.nullable<!db.char<50>>})=[@groupingSetMapToNull_0::@tmp_1,@groupingSetMapToNull_1::@tmp_1], @rollupUnion1::@tmp_2({type = !db.nullable<!db.char<50>>})=[@groupingSetMapToNull_0::@tmp_2,@groupingSetMapToNull_1::@tmp_2], @rollupUnion1::@tmp_3({type = !db.nullable<!db.char<50>>})=[@groupingSetMapToNull_0::@tmp_3,@groupingSetMapToNull_1::@tmp_3], @rollupUnion1::@tmp_4({type = !db.nullable<i32>})=[@groupingSetMapToNull_0::@tmp_4,@groupingSetMapToNull_1::@tmp_4], @rollupUnion1::@tmp_5({type = !db.nullable<i32>})=[@groupingSetMapToNull_0::@tmp_5,@groupingSetMapToNull_1::@tmp_5], @rollupUnion1::@tmp_6({type = !db.nullable<i32>})=[@groupingSetMapToNull_0::@tmp_6,@groupingSetMapToNull_1::@tmp_6], @rollupUnion1::@tmp_7({type = !db.nullable<!db.char<16>>})=[@groupingSetMapToNull_0::@tmp_7,@groupingSet_1::@tmp_7], @rollupUnion1::@sum_1({type = !db.decimal<26, 2>})=[@groupingSetAgg_0::@sum_1,@groupingSetAgg_1::@sum_1], @rollupUnion1::@intval0({type = i64})=[@aggMap::@intval0,@aggMap::@intval128]}
      tuples.return %61 : !tuples.tuplestream
    } attributes {rows = 372614.13946723932 : f64}
    %51 = dbq.fence %50, %21 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %61 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_12::@tmp_0({type = !db.nullable<!db.char<50>>})=[@rollupUnion1::@tmp_0,@groupingSetMapToNull_2::@tmp_0], @rollupUnion_u_12::@tmp_1({type = !db.nullable<!db.char<50>>})=[@rollupUnion1::@tmp_1,@groupingSetMapToNull_2::@tmp_1], @rollupUnion_u_12::@tmp_2({type = !db.nullable<!db.char<50>>})=[@rollupUnion1::@tmp_2,@groupingSetMapToNull_2::@tmp_2], @rollupUnion_u_12::@tmp_3({type = !db.nullable<!db.char<50>>})=[@rollupUnion1::@tmp_3,@groupingSetMapToNull_2::@tmp_3], @rollupUnion_u_12::@tmp_4({type = !db.nullable<i32>})=[@rollupUnion1::@tmp_4,@groupingSetMapToNull_2::@tmp_4], @rollupUnion_u_12::@tmp_5({type = !db.nullable<i32>})=[@rollupUnion1::@tmp_5,@groupingSetMapToNull_2::@tmp_5], @rollupUnion_u_12::@tmp_6({type = !db.nullable<i32>})=[@rollupUnion1::@tmp_6,@groupingSet_2::@tmp_6], @rollupUnion_u_12::@tmp_7({type = !db.nullable<!db.char<16>>})=[@rollupUnion1::@tmp_7,@groupingSet_2::@tmp_7], @rollupUnion_u_12::@sum_1({type = !db.decimal<26, 2>})=[@rollupUnion1::@sum_1,@groupingSetAgg_2::@sum_1], @rollupUnion_u_12::@intval0({type = i64})=[@rollupUnion1::@intval0,@aggMap::@intval192]}
      tuples.return %61 : !tuples.tuplestream
    } attributes {rows = 558921.20920085895 : f64}
    %52 = dbq.fence %51, %26 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %61 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_23::@tmp_0({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_12::@tmp_0,@groupingSetMapToNull_3::@tmp_0], @rollupUnion_u_23::@tmp_1({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_12::@tmp_1,@groupingSetMapToNull_3::@tmp_1], @rollupUnion_u_23::@tmp_2({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_12::@tmp_2,@groupingSetMapToNull_3::@tmp_2], @rollupUnion_u_23::@tmp_3({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_12::@tmp_3,@groupingSetMapToNull_3::@tmp_3], @rollupUnion_u_23::@tmp_4({type = !db.nullable<i32>})=[@rollupUnion_u_12::@tmp_4,@groupingSetMapToNull_3::@tmp_4], @rollupUnion_u_23::@tmp_5({type = !db.nullable<i32>})=[@rollupUnion_u_12::@tmp_5,@groupingSet_3::@tmp_5], @rollupUnion_u_23::@tmp_6({type = !db.nullable<i32>})=[@rollupUnion_u_12::@tmp_6,@groupingSet_3::@tmp_6], @rollupUnion_u_23::@tmp_7({type = !db.nullable<!db.char<16>>})=[@rollupUnion_u_12::@tmp_7,@groupingSet_3::@tmp_7], @rollupUnion_u_23::@sum_1({type = !db.decimal<26, 2>})=[@rollupUnion_u_12::@sum_1,@groupingSetAgg_3::@sum_1], @rollupUnion_u_23::@intval0({type = i64})=[@rollupUnion_u_12::@intval0,@aggMap::@intval224]}
      tuples.return %61 : !tuples.tuplestream
    } attributes {rows = 745228.27893447864 : f64}
    %53 = dbq.fence %52, %31 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %61 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_34::@tmp_0({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_23::@tmp_0,@groupingSetMapToNull_4::@tmp_0], @rollupUnion_u_34::@tmp_1({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_23::@tmp_1,@groupingSetMapToNull_4::@tmp_1], @rollupUnion_u_34::@tmp_2({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_23::@tmp_2,@groupingSetMapToNull_4::@tmp_2], @rollupUnion_u_34::@tmp_3({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_23::@tmp_3,@groupingSetMapToNull_4::@tmp_3], @rollupUnion_u_34::@tmp_4({type = !db.nullable<i32>})=[@rollupUnion_u_23::@tmp_4,@groupingSet_4::@tmp_4], @rollupUnion_u_34::@tmp_5({type = !db.nullable<i32>})=[@rollupUnion_u_23::@tmp_5,@groupingSet_4::@tmp_5], @rollupUnion_u_34::@tmp_6({type = !db.nullable<i32>})=[@rollupUnion_u_23::@tmp_6,@groupingSet_4::@tmp_6], @rollupUnion_u_34::@tmp_7({type = !db.nullable<!db.char<16>>})=[@rollupUnion_u_23::@tmp_7,@groupingSet_4::@tmp_7], @rollupUnion_u_34::@sum_1({type = !db.decimal<26, 2>})=[@rollupUnion_u_23::@sum_1,@groupingSetAgg_4::@sum_1], @rollupUnion_u_34::@intval0({type = i64})=[@rollupUnion_u_23::@intval0,@aggMap::@intval240]}
      tuples.return %61 : !tuples.tuplestream
    } attributes {rows = 931535.34866809833 : f64}
    %54 = dbq.fence %53, %36 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %61 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_45::@tmp_0({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_34::@tmp_0,@groupingSetMapToNull_5::@tmp_0], @rollupUnion_u_45::@tmp_1({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_34::@tmp_1,@groupingSetMapToNull_5::@tmp_1], @rollupUnion_u_45::@tmp_2({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_34::@tmp_2,@groupingSetMapToNull_5::@tmp_2], @rollupUnion_u_45::@tmp_3({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_34::@tmp_3,@groupingSet_5::@tmp_3], @rollupUnion_u_45::@tmp_4({type = !db.nullable<i32>})=[@rollupUnion_u_34::@tmp_4,@groupingSet_5::@tmp_4], @rollupUnion_u_45::@tmp_5({type = !db.nullable<i32>})=[@rollupUnion_u_34::@tmp_5,@groupingSet_5::@tmp_5], @rollupUnion_u_45::@tmp_6({type = !db.nullable<i32>})=[@rollupUnion_u_34::@tmp_6,@groupingSet_5::@tmp_6], @rollupUnion_u_45::@tmp_7({type = !db.nullable<!db.char<16>>})=[@rollupUnion_u_34::@tmp_7,@groupingSet_5::@tmp_7], @rollupUnion_u_45::@sum_1({type = !db.decimal<26, 2>})=[@rollupUnion_u_34::@sum_1,@groupingSetAgg_5::@sum_1], @rollupUnion_u_45::@intval0({type = i64})=[@rollupUnion_u_34::@intval0,@aggMap::@intval248]}
      tuples.return %61 : !tuples.tuplestream
    } attributes {rows = 1117842.4184017179 : f64}
    %55 = dbq.fence %54, %41 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %61 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_56::@tmp_0({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_45::@tmp_0,@groupingSetMapToNull_6::@tmp_0], @rollupUnion_u_56::@tmp_1({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_45::@tmp_1,@groupingSetMapToNull_6::@tmp_1], @rollupUnion_u_56::@tmp_2({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_45::@tmp_2,@groupingSet_6::@tmp_2], @rollupUnion_u_56::@tmp_3({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_45::@tmp_3,@groupingSet_6::@tmp_3], @rollupUnion_u_56::@tmp_4({type = !db.nullable<i32>})=[@rollupUnion_u_45::@tmp_4,@groupingSet_6::@tmp_4], @rollupUnion_u_56::@tmp_5({type = !db.nullable<i32>})=[@rollupUnion_u_45::@tmp_5,@groupingSet_6::@tmp_5], @rollupUnion_u_56::@tmp_6({type = !db.nullable<i32>})=[@rollupUnion_u_45::@tmp_6,@groupingSet_6::@tmp_6], @rollupUnion_u_56::@tmp_7({type = !db.nullable<!db.char<16>>})=[@rollupUnion_u_45::@tmp_7,@groupingSet_6::@tmp_7], @rollupUnion_u_56::@sum_1({type = !db.decimal<26, 2>})=[@rollupUnion_u_45::@sum_1,@groupingSetAgg_6::@sum_1], @rollupUnion_u_56::@intval0({type = i64})=[@rollupUnion_u_45::@intval0,@aggMap::@intval252]}
      tuples.return %61 : !tuples.tuplestream
    } attributes {rows = 1304149.4881353376 : f64}
    %56 = dbq.fence %55, %46 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %61 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_67::@tmp_0({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_56::@tmp_0,@groupingSetMapToNull_7::@tmp_0], @rollupUnion_u_67::@tmp_1({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_56::@tmp_1,@groupingSet_7::@tmp_1], @rollupUnion_u_67::@tmp_2({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_56::@tmp_2,@groupingSet_7::@tmp_2], @rollupUnion_u_67::@tmp_3({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_56::@tmp_3,@groupingSet_7::@tmp_3], @rollupUnion_u_67::@tmp_4({type = !db.nullable<i32>})=[@rollupUnion_u_56::@tmp_4,@groupingSet_7::@tmp_4], @rollupUnion_u_67::@tmp_5({type = !db.nullable<i32>})=[@rollupUnion_u_56::@tmp_5,@groupingSet_7::@tmp_5], @rollupUnion_u_67::@tmp_6({type = !db.nullable<i32>})=[@rollupUnion_u_56::@tmp_6,@groupingSet_7::@tmp_6], @rollupUnion_u_67::@tmp_7({type = !db.nullable<!db.char<16>>})=[@rollupUnion_u_56::@tmp_7,@groupingSet_7::@tmp_7], @rollupUnion_u_67::@sum_1({type = !db.decimal<26, 2>})=[@rollupUnion_u_56::@sum_1,@groupingSetAgg_7::@sum_1], @rollupUnion_u_67::@intval0({type = i64})=[@rollupUnion_u_56::@intval0,@aggMap::@intval254]}
      tuples.return %61 : !tuples.tuplestream
    } attributes {rows = 1490456.5578689573 : f64}
    %57 = dbq.fence %56, %49 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %61 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_78::@tmp_0({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_67::@tmp_0,@groupingSet_8::@tmp_0], @rollupUnion_u_78::@tmp_1({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_67::@tmp_1,@groupingSet_8::@tmp_1], @rollupUnion_u_78::@tmp_2({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_67::@tmp_2,@groupingSet_8::@tmp_2], @rollupUnion_u_78::@tmp_3({type = !db.nullable<!db.char<50>>})=[@rollupUnion_u_67::@tmp_3,@groupingSet_8::@tmp_3], @rollupUnion_u_78::@tmp_4({type = !db.nullable<i32>})=[@rollupUnion_u_67::@tmp_4,@groupingSet_8::@tmp_4], @rollupUnion_u_78::@tmp_5({type = !db.nullable<i32>})=[@rollupUnion_u_67::@tmp_5,@groupingSet_8::@tmp_5], @rollupUnion_u_78::@tmp_6({type = !db.nullable<i32>})=[@rollupUnion_u_67::@tmp_6,@groupingSet_8::@tmp_6], @rollupUnion_u_78::@tmp_7({type = !db.nullable<!db.char<16>>})=[@rollupUnion_u_67::@tmp_7,@groupingSet_8::@tmp_7], @rollupUnion_u_78::@sum_1({type = !db.decimal<26, 2>})=[@rollupUnion_u_67::@sum_1,@groupingSetAgg_8::@sum_1], @rollupUnion_u_78::@intval0({type = i64})=[@rollupUnion_u_67::@intval0,@aggMap::@intval255]}
      tuples.return %61 : !tuples.tuplestream
    } attributes {rows = 1490457.5578689573 : f64}
    %58 = dbq.fence %57 (%arg0: !tuples.tuplestream){
      %61 = relalg.window %arg0 partitionBy : [@rollupUnion_u_78::@tmp_0] orderBy : [(@rollupUnion_u_78::@sum_1,desc)] rows_between : -9223372036854775808 and 0 computes : [@tmp_attr_u_3::@rank({type = i64})] (%arg1: !tuples.tuplestream,%arg2: !tuples.tuple){
        %62 = relalg.rank %arg1
        tuples.return %62 : i64
      }
      tuples.return %61 : !tuples.tuplestream
    } attributes {rows = 1490457.5578689573 : f64}
    %59 = dbq.filter %58 (%arg0: !tuples.tuple){
      %61 = db.constant(100 : i32) : i64
      %62 = tuples.getcol %arg0 @tmp_attr_u_3::@rank : i64
      %63 = db.compare lte %62 : i64, %61 : i64
      tuples.return %63 : i1
    } attributes {evaluationCost = 2.000000e+00 : f64, rows = 372614.38946723932 : f64}
    %60 = dbq.topk 100 %59 [(@rollupUnion_u_78::@tmp_0,asc),(@rollupUnion_u_78::@tmp_1,asc),(@rollupUnion_u_78::@tmp_2,asc),(@rollupUnion_u_78::@tmp_3,asc),(@rollupUnion_u_78::@tmp_4,asc),(@rollupUnion_u_78::@tmp_5,asc),(@rollupUnion_u_78::@tmp_6,asc),(@rollupUnion_u_78::@tmp_7,asc),(@rollupUnion_u_78::@sum_1,asc),(@tmp_attr_u_3::@rank,asc)] strategy = heap
    dbq.result %60 [@rollupUnion_u_78::@tmp_0,@rollupUnion_u_78::@tmp_1,@rollupUnion_u_78::@tmp_2,@rollupUnion_u_78::@tmp_3,@rollupUnion_u_78::@tmp_4,@rollupUnion_u_78::@tmp_5,@rollupUnion_u_78::@tmp_6,@rollupUnion_u_78::@tmp_7,@rollupUnion_u_78::@sum_1,@tmp_attr_u_3::@rank] => ["i_category", "i_class", "i_brand", "i_product_name", "d_year", "d_qoy", "d_moy", "s_store_id", "sumsales", "rk"] : !subop.local_table<[tmp_0$0 : !db.nullable<!db.char<50>>, tmp_1$0 : !db.nullable<!db.char<50>>, tmp_2$0 : !db.nullable<!db.char<50>>, tmp_3$0 : !db.nullable<!db.char<50>>, tmp_4$0 : !db.nullable<i32>, tmp_5$0 : !db.nullable<i32>, tmp_6$0 : !db.nullable<i32>, tmp_7$0 : !db.nullable<!db.char<16>>, sum_1$0 : !db.decimal<26, 2>, rank$0 : i64], ["i_category", "i_class", "i_brand", "i_product_name", "d_year", "d_qoy", "d_moy", "s_store_id", "sumsales", "rk"]> {result_id = 0 : i32}
    return
  }
}

