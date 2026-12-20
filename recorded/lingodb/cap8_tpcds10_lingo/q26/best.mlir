module {
  dbq.table @catalog_sales {columns = {cs_bill_cdemo_sk = i32, cs_coupon_amt = !db.nullable<!db.decimal<7, 2>>, cs_item_sk = i32, cs_list_price = !db.nullable<!db.decimal<7, 2>>, cs_promo_sk = i32, cs_quantity = !db.nullable<i32>, cs_sales_price = !db.nullable<!db.decimal<7, 2>>, cs_sold_date_sk = i32}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = i32}}
  dbq.table @date_dim {columns = {d_date_sk = i32}}
  dbq.table @item {columns = {i_item_id = !db.char<16>, i_item_sk = i32}}
  dbq.table @promotion {columns = {p_channel_email = !db.nullable<!db.char<1>>, p_channel_event = !db.nullable<!db.char<1>>, p_promo_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["cs_sold_date_sk not null", "cs_bill_cdemo_sk not null", "cs_promo_sk not null", "cs_sold_date_sk not null", "cs_bill_cdemo_sk not null", "cs_promo_sk not null"], rows = 14246559.954101563 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_bill_cdemo_sk => @catalog_sales::@cs_bill_cdemo_sk__notnull({type = i32}), cs_coupon_amt => @catalog_sales::@cs_coupon_amt({type = !db.nullable<!db.decimal<7, 2>>}), cs_item_sk => @catalog_sales::@cs_item_sk({type = i32}), cs_list_price => @catalog_sales::@cs_list_price({type = !db.nullable<!db.decimal<7, 2>>}), cs_promo_sk => @catalog_sales::@cs_promo_sk__notnull({type = i32}), cs_quantity => @catalog_sales::@cs_quantity({type = !db.nullable<i32>}), cs_sales_price => @catalog_sales::@cs_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000600000000000000FEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000100000000000000063735F62696C6C5F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000063735F70726F6D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000100000000000000063735F62696C6C5F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000063735F70726F6D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["cd_gender not null", "cd_gender == 'M'", "cd_gender not null", "cd_marital_status not null", "cd_marital_status == 'D'", "cd_marital_status not null", "cd_education_status not null", "cd_education_status == 'Secondary'", "cd_gender not null", "cd_marital_status not null"], rows = 24385.15625 : f64, table_identifier = "customer_demographics", total_rows = 1.920800e+06 : f64} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = i32})} datasource: "0000FEFF00000A00000000000000FEFF0000090000000000000063645F67656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000090000000000000063645F67656E64657200000100000000000000000001000200000200030000000000000000000300040001000000000000004D0400050000000000000000000500060000000000000000000600FFFFFEFF0000090000000000000063645F67656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000110000000000000063645F6D61726974616C5F73746174757300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000110000000000000063645F6D61726974616C5F7374617475730000010000000000000000000100020000020003000000000000000000030004000100000000000000440400050000000000000000000500060000000000000000000600FFFFFEFF0000110000000000000063645F6D61726974616C5F73746174757300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000063645F656475636174696F6E5F73746174757300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000063645F656475636174696F6E5F73746174757300000100000000000000000001000200000200030000000000000000000300040009000000000000005365636F6E646172790400050000000000000000000500060000000000000000000600FFFFFEFF0000090000000000000063645F67656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000110000000000000063645F6D61726974616C5F73746174757300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["d_year not null", "d_year == 2001", "d_year not null", "d_year not null"], rows = 285.34765625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400D1070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.join inner %2, %0  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 55650.624820709229 : f64}
    %4 = dbq.join inner %1, %3  on [@customer_demographics::@cd_demo_sk] = [@catalog_sales::@cs_bill_cdemo_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 706.50207291916001 : f64}
    %5 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64, virtual} strategy = full columns: {i_item_id => @item::@i_item_id({type = !db.char<16>}), i_item_sk => @item::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %6 = dbq.scan  {rows = 5.000000e+02 : f64, table_identifier = "promotion", total_rows = 5.000000e+02 : f64} strategy = full columns: {p_channel_email => @promotion::@p_channel_email({type = !db.nullable<!db.char<1>>}), p_channel_event => @promotion::@p_channel_event({type = !db.nullable<!db.char<1>>}), p_promo_sk => @promotion::@p_promo_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %7 = dbq.filter %6 (%arg0: !tuples.tuple){
      %13 = db.constant("N") : !db.char<1>
      %14 = tuples.getcol %arg0 @promotion::@p_channel_email : !db.nullable<!db.char<1>>
      %15 = db.compare eq %14 : !db.nullable<!db.char<1>>, %13 : !db.char<1>
      %16 = tuples.getcol %arg0 @promotion::@p_channel_event : !db.nullable<!db.char<1>>
      %17 = db.compare eq %16 : !db.nullable<!db.char<1>>, %13 : !db.char<1>
      %18 = db.or %15, %17 : !db.nullable<i1>, !db.nullable<i1>
      tuples.return %18 : !db.nullable<i1>
    } attributes {evaluationCost = 6.000000e+00 : f64, rows = 4.980000e+02 : f64, selectivity = 0.99599999999999999 : f64}
    %8 = dbq.join inner %7, %4  on [@promotion::@p_promo_sk] = [@catalog_sales::@cs_promo_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 703.67606462748336 : f64}
    %9 = dbq.join inner %5, %8  on [@item::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "item.pk", nulls_equal = [0 : i8], rows = 703.67606462748336 : f64, table = "item"}
    %10 = dbq.aggregate %9 [@item::@i_item_id] computes : [@aggr_rw::@rw0({type = !db.nullable<i32>}),@aggr_rw::@rw1({type = i64}),@aggr_rw::@rw2({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw::@rw3({type = i64}),@aggr_rw::@rw4({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw::@rw5({type = i64}),@aggr_rw::@rw6({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw::@rw7({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %13 = relalg.aggrfn sum @catalog_sales::@cs_quantity %arg0 : !db.nullable<i32>
      %14 = relalg.aggrfn count @catalog_sales::@cs_quantity %arg0 : i64
      %15 = relalg.aggrfn sum @catalog_sales::@cs_list_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      %16 = relalg.aggrfn count @catalog_sales::@cs_list_price %arg0 : i64
      %17 = relalg.aggrfn sum @catalog_sales::@cs_coupon_amt %arg0 : !db.nullable<!db.decimal<7, 2>>
      %18 = relalg.aggrfn count @catalog_sales::@cs_coupon_amt %arg0 : i64
      %19 = relalg.aggrfn sum @catalog_sales::@cs_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      %20 = relalg.aggrfn count @catalog_sales::@cs_sales_price %arg0 : i64
      tuples.return %13, %14, %15, %16, %17, %18, %19, %20 : !db.nullable<i32>, i64, !db.nullable<!db.decimal<7, 2>>, i64, !db.nullable<!db.decimal<7, 2>>, i64, !db.nullable<!db.decimal<7, 2>>, i64
    } strategy = hash attributes {rows = 703.67606462748336 : f64}
    %11 = dbq.map %10 computes : [@tmp_attr_u_3::@avg_0({type = !db.nullable<!db.decimal<38, 19>>}),@tmp_attr_u_2::@avg_1({type = !db.nullable<!db.decimal<26, 21>>}),@tmp_attr::@avg_2({type = !db.nullable<!db.decimal<26, 21>>}),@tmp_attr_u_1::@avg_3({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %13 = tuples.getcol %arg0 @aggr_rw::@rw2 : !db.nullable<!db.decimal<7, 2>>
      %14 = tuples.getcol %arg0 @aggr_rw::@rw3 : i64
      %15 = tuples.getcol %arg0 @aggr_rw::@rw1 : i64
      %16 = tuples.getcol %arg0 @aggr_rw::@rw0 : !db.nullable<i32>
      %17 = tuples.getcol %arg0 @aggr_rw::@rw7 : i64
      %18 = tuples.getcol %arg0 @aggr_rw::@rw6 : !db.nullable<!db.decimal<7, 2>>
      %19 = tuples.getcol %arg0 @aggr_rw::@rw5 : i64
      %20 = tuples.getcol %arg0 @aggr_rw::@rw4 : !db.nullable<!db.decimal<7, 2>>
      %21 = db.cast %16 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %22 = db.cast %15 : i64 -> !db.decimal<19, 0>
      %23 = db.div %21 : !db.nullable<!db.decimal<19, 0>>, %22 : !db.decimal<19, 0>
      %24 = db.cast %14 : i64 -> !db.decimal<19, 0>
      %25 = db.div %13 : !db.nullable<!db.decimal<7, 2>>, %24 : !db.decimal<19, 0>
      %26 = db.cast %19 : i64 -> !db.decimal<19, 0>
      %27 = db.div %20 : !db.nullable<!db.decimal<7, 2>>, %26 : !db.decimal<19, 0>
      %28 = db.cast %17 : i64 -> !db.decimal<19, 0>
      %29 = db.div %18 : !db.nullable<!db.decimal<7, 2>>, %28 : !db.decimal<19, 0>
      tuples.return %23, %25, %27, %29 : !db.nullable<!db.decimal<38, 19>>, !db.nullable<!db.decimal<26, 21>>, !db.nullable<!db.decimal<26, 21>>, !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 703.67606462748336 : f64}
    %12 = dbq.topk 100 %11 [(@item::@i_item_id,asc)] strategy = heap
    dbq.result %12 [@item::@i_item_id,@tmp_attr_u_3::@avg_0,@tmp_attr_u_2::@avg_1,@tmp_attr::@avg_2,@tmp_attr_u_1::@avg_3] => ["i_item_id", "agg1", "agg2", "agg3", "agg4"] : !subop.local_table<[i_item_id$0 : !db.char<16>, avg_0$0 : !db.nullable<!db.decimal<38, 19>>, avg_1$0 : !db.nullable<!db.decimal<26, 21>>, avg_2$0 : !db.nullable<!db.decimal<26, 21>>, avg_3$0 : !db.nullable<!db.decimal<26, 21>>], ["i_item_id", "agg1", "agg2", "agg3", "agg4"]> {result_id = 0 : i32}
    return
  }
}

