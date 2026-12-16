module {
  dbq.table @catalog_sales {columns = {cs_bill_hdemo_sk = !db.nullable<i32>, cs_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, cs_item_sk = i32, cs_sold_date_sk = i32}}
  dbq.table @date_dim {columns = {d_date_sk = i32, d_qoy = !db.nullable<i32>, d_year = !db.nullable<i32>}}
  dbq.table @item {columns = {i_category = !db.nullable<!db.char<50>>, i_item_sk = i32}}
  dbq.table @store_sales {columns = {ss_customer_sk = !db.nullable<i32>, ss_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, ss_item_sk = i32, ss_sold_date_sk = i32}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, ws_item_sk = i32, ws_sold_date_sk = i32, ws_warehouse_sk = !db.nullable<i32>}}
  func.func @main() {
    %0 = dbq.scan  {rows = 7.304900e+04 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32}), d_qoy => @date_dim::@d_qoy({type = !db.nullable<i32>}), d_year => @date_dim::@d_year({type = !db.nullable<i32>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_category => @item::@i_category({type = !db.nullable<!db.char<50>>}), i_item_sk => @item::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_sold_date_sk not null"], rows = 27732204.224609375 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = !db.nullable<i32>}), ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_item_sk => @store_sales::@ss_item_sk({type = i32}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.filter %2 (%arg0: !tuples.tuple){
      %28 = tuples.getcol %arg0 @store_sales::@ss_customer_sk : !db.nullable<i32>
      %29 = db.isnull %28 : <i32>
      tuples.return %29 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 618771.291015625 : f64, selectivity = 0.04296875 : f64}
    %4 = dbq.join inner %1, %3  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 618771.291015625 : f64}
    %5 = dbq.join inner %0, %4  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 618771.291015625 : f64}
    %6 = dbq.map %5 computes : [@map_u_3::@tmp_attr({type = !db.char<5>}),@map_u_3::@tmp_attr_u_1({type = !db.char<14>})] (%arg0: !tuples.tuple){
      %28 = db.constant("store") : !db.char<5>
      %29 = db.constant("ss_customer_sk") : !db.char<14>
      tuples.return %28, %29 : !db.char<5>, !db.char<14>
    } attributes {rows = 618771.291015625 : f64}
    %7 = dbq.map %6 computes : [@setMap::@set_op0({type = !db.string}),@setMap::@set_op1({type = !db.string})] (%arg0: !tuples.tuple){
      %28 = tuples.getcol %arg0 @map_u_3::@tmp_attr : !db.char<5>
      %29 = db.cast %28 : !db.char<5> -> !db.string
      %30 = tuples.getcol %arg0 @map_u_3::@tmp_attr_u_1 : !db.char<14>
      %31 = db.cast %30 : !db.char<14> -> !db.string
      tuples.return %29, %31 : !db.string, !db.string
    } attributes {rows = 618771.291015625 : f64}
    %8 = dbq.scan  {pushdown = ["ws_sold_date_sk not null", "ws_sold_date_sk not null"], rows = 0x415B74DF80000000 : f64, table_identifier = "web_sales", total_rows = 0x415B74DF80000000 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ws_item_sk => @web_sales::@ws_item_sk({type = i32}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk__notnull({type = i32}), ws_warehouse_sk => @web_sales::@ws_warehouse_sk({type = !db.nullable<i32>})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %9 = dbq.filter %8 (%arg0: !tuples.tuple){
      %28 = tuples.getcol %arg0 @web_sales::@ws_warehouse_sk : !db.nullable<i32>
      %29 = db.isnull %28 : <i32>
      tuples.return %29 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 7028.873046875 : f64, selectivity = 9.765625E-4 : f64}
    %10 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_category => @item_u_1::@i_category({type = !db.nullable<!db.char<50>>}), i_item_sk => @item_u_1::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %11 = dbq.join inner %9, %10  on [@web_sales::@ws_item_sk] = [@item_u_1::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7028.873046875 : f64}
    %12 = dbq.scan  {rows = 7.304900e+04 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_1::@d_date_sk({type = i32}), d_qoy => @date_dim_u_1::@d_qoy({type = !db.nullable<i32>}), d_year => @date_dim_u_1::@d_year({type = !db.nullable<i32>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %13 = dbq.join inner %11, %12  on [@web_sales::@ws_sold_date_sk__notnull] = [@date_dim_u_1::@d_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7028.873046875 : f64}
    %14 = dbq.map %13 computes : [@map_u_7::@tmp_attr_u_2({type = !db.char<3>}),@map_u_7::@tmp_attr_u_3({type = !db.char<15>})] (%arg0: !tuples.tuple){
      %28 = db.constant("web") : !db.char<3>
      %29 = db.constant("ws_warehouse_sk") : !db.char<15>
      tuples.return %28, %29 : !db.char<3>, !db.char<15>
    } attributes {rows = 7028.873046875 : f64}
    %15 = dbq.map %14 computes : [@setMap_u_1::@set_op0({type = !db.string}),@setMap_u_1::@set_op1({type = !db.string})] (%arg0: !tuples.tuple){
      %28 = tuples.getcol %arg0 @map_u_7::@tmp_attr_u_2 : !db.char<3>
      %29 = db.cast %28 : !db.char<3> -> !db.string
      %30 = tuples.getcol %arg0 @map_u_7::@tmp_attr_u_3 : !db.char<15>
      %31 = db.cast %30 : !db.char<15> -> !db.string
      tuples.return %29, %31 : !db.string, !db.string
    } attributes {rows = 7028.873046875 : f64}
    %16 = dbq.fence %7, %15 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %28 = relalg.union all %arg0, %arg1  mapping: {@setop::@tmp_attr({type = !db.string})=[@setMap::@set_op0,@setMap_u_1::@set_op0], @setop::@tmp_attr_u_1({type = !db.string})=[@setMap::@set_op1,@setMap_u_1::@set_op1], @setop::@d_year({type = !db.nullable<i32>})=[@date_dim::@d_year,@date_dim_u_1::@d_year], @setop::@d_qoy({type = !db.nullable<i32>})=[@date_dim::@d_qoy,@date_dim_u_1::@d_qoy], @setop::@i_category({type = !db.nullable<!db.char<50>>})=[@item::@i_category,@item_u_1::@i_category], @setop::@ss_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>})=[@store_sales::@ss_ext_sales_price,@web_sales::@ws_ext_sales_price]}
      tuples.return %28 : !tuples.tuplestream
    } attributes {rows = 625800.1640625 : f64}
    %17 = dbq.scan  {pushdown = ["cs_sold_date_sk not null", "cs_sold_date_sk not null"], rows = 14330942.342773438 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_bill_hdemo_sk => @catalog_sales::@cs_bill_hdemo_sk({type = !db.nullable<i32>}), cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), cs_item_sk => @catalog_sales::@cs_item_sk({type = i32}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %18 = dbq.filter %17 (%arg0: !tuples.tuple){
      %28 = tuples.getcol %arg0 @catalog_sales::@cs_bill_hdemo_sk : !db.nullable<i32>
      %29 = db.isnull %28 : <i32>
      tuples.return %29 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 70318.6572265625 : f64, selectivity = 7.812500e-03 : f64}
    %19 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_category => @item_u_2::@i_category({type = !db.nullable<!db.char<50>>}), i_item_sk => @item_u_2::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %20 = dbq.join inner %18, %19  on [@catalog_sales::@cs_item_sk] = [@item_u_2::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 70318.6572265625 : f64}
    %21 = dbq.scan  {rows = 7.304900e+04 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_2::@d_date_sk({type = i32}), d_qoy => @date_dim_u_2::@d_qoy({type = !db.nullable<i32>}), d_year => @date_dim_u_2::@d_year({type = !db.nullable<i32>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %22 = dbq.join inner %20, %21  on [@catalog_sales::@cs_sold_date_sk__notnull] = [@date_dim_u_2::@d_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 70318.6572265625 : f64}
    %23 = dbq.map %22 computes : [@map_u_11::@tmp_attr_u_4({type = !db.char<7>}),@map_u_11::@tmp_attr_u_5({type = !db.char<16>})] (%arg0: !tuples.tuple){
      %28 = db.constant("catalog") : !db.char<7>
      %29 = db.constant("cs_bill_hdemo_sk") : !db.char<16>
      tuples.return %28, %29 : !db.char<7>, !db.char<16>
    } attributes {rows = 70318.6572265625 : f64}
    %24 = dbq.map %23 computes : [@setMap_u_3::@set_op0({type = !db.string}),@setMap_u_3::@set_op1({type = !db.string})] (%arg0: !tuples.tuple){
      %28 = tuples.getcol %arg0 @map_u_11::@tmp_attr_u_4 : !db.char<7>
      %29 = db.cast %28 : !db.char<7> -> !db.string
      %30 = tuples.getcol %arg0 @map_u_11::@tmp_attr_u_5 : !db.char<16>
      %31 = db.cast %30 : !db.char<16> -> !db.string
      tuples.return %29, %31 : !db.string, !db.string
    } attributes {rows = 70318.6572265625 : f64}
    %25 = dbq.fence %16, %24 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %28 = relalg.union all %arg0, %arg1  mapping: {@setop_u_1::@tmp_attr({type = !db.string})=[@setop::@tmp_attr,@setMap_u_3::@set_op0], @setop_u_1::@tmp_attr_u_1({type = !db.string})=[@setop::@tmp_attr_u_1,@setMap_u_3::@set_op1], @setop_u_1::@d_year({type = !db.nullable<i32>})=[@setop::@d_year,@date_dim_u_2::@d_year], @setop_u_1::@d_qoy({type = !db.nullable<i32>})=[@setop::@d_qoy,@date_dim_u_2::@d_qoy], @setop_u_1::@i_category({type = !db.nullable<!db.char<50>>})=[@setop::@i_category,@item_u_2::@i_category], @setop_u_1::@ss_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>})=[@setop::@ss_ext_sales_price,@catalog_sales::@cs_ext_sales_price]}
      tuples.return %28 : !tuples.tuplestream
    } attributes {rows = 696118.8212890625 : f64}
    %26 = dbq.aggregate %25 [@setop_u_1::@tmp_attr,@setop_u_1::@tmp_attr_u_1,@setop_u_1::@d_year,@setop_u_1::@d_qoy,@setop_u_1::@i_category] computes : [@tmp_attr_u_7::@count_6({type = i64}),@tmp_attr_u_6::@sum_7({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %28 = relalg.count %arg0
      %29 = relalg.aggrfn sum @setop_u_1::@ss_ext_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %28, %29 : i64, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 696118.8212890625 : f64}
    %27 = dbq.topk 100 %26 [(@setop_u_1::@tmp_attr,asc),(@setop_u_1::@tmp_attr_u_1,asc),(@setop_u_1::@d_year,asc),(@setop_u_1::@d_qoy,asc),(@setop_u_1::@i_category,asc)] strategy = heap
    dbq.result %27 [@setop_u_1::@tmp_attr,@setop_u_1::@tmp_attr_u_1,@setop_u_1::@d_year,@setop_u_1::@d_qoy,@setop_u_1::@i_category,@tmp_attr_u_7::@count_6,@tmp_attr_u_6::@sum_7] => ["channel", "col_name", "d_year", "d_qoy", "i_category", "sales_cnt", "sales_amt"] : !subop.local_table<[tmp_attr$0 : !db.string, tmp_attr_u_1$0 : !db.string, d_year$0 : !db.nullable<i32>, d_qoy$0 : !db.nullable<i32>, i_category$0 : !db.nullable<!db.char<50>>, count_6$0 : i64, sum_7$0 : !db.nullable<!db.decimal<7, 2>>], ["channel", "col_name", "d_year", "d_qoy", "i_category", "sales_cnt", "sales_amt"]> {result_id = 0 : i32}
    return
  }
}

