module {
  dbq.table @date_dim {columns = {d_date_sk = i32}, indexes = {date_dim.pk = ["d_date_sk"]}}
  dbq.table @item {columns = {i_item_sk = i32}, indexes = {item.pk = ["i_item_sk"]}}
  dbq.table @web_sales {columns = {ws_ext_discount_amt = !db.nullable<!db.decimal<7, 2>>, ws_item_sk = i32, ws_sold_date_sk = i32}, indexes = {web_sales.pk = ["ws_item_sk", "ws_order_number"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["ws_sold_date_sk not null", "ws_sold_date_sk not null"], rows = 7190537.126953125 : f64, table_identifier = "web_sales", total_rows = 0x415B74DF80000000 : f64} strategy = full columns: {ws_ext_discount_amt => @web_sales::@ws_ext_discount_amt({type = !db.nullable<!db.decimal<7, 2>>}), ws_item_sk => @web_sales::@ws_item_sk({type = i32}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["i_manufact_id not null", "i_manufact_id == 790", "i_manufact_id not null", "i_manufact_id not null"], rows = 99.609375 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_item_sk => @item::@i_item_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000D00000000000000695F6D616E75666163745F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F6D616E75666163745F696400000100000000000000000001000200000200030001000000000000000300040016030000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F6D616E75666163745F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F6D616E75666163745F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["d_date not null", "d_date >= '2002-03-17'", "d_date <= '2002-06-15'", "d_date not null", "d_date not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000323030322D30332D31370400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020003020003000000000000000000030004000A00000000000000323030322D30362D31350400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.scan  {pushdown = ["d_date not null", "d_date >= '2002-03-17'", "d_date <= '2002-06-15'", "d_date not null", "d_date not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_1::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000323030322D30332D31370400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020003020003000000000000000000030004000A00000000000000323030322D30362D31350400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {pushdown = ["ws_sold_date_sk not null", "ws_sold_date_sk not null"], rows = 7190537.126953125 : f64, table_identifier = "web_sales", total_rows = 0x415B74DF80000000 : f64} strategy = full columns: {ws_ext_discount_amt => @web_sales_u_1::@ws_ext_discount_amt({type = !db.nullable<!db.decimal<7, 2>>}), ws_item_sk => @web_sales_u_1::@ws_item_sk({type = i32}), ws_sold_date_sk => @web_sales_u_1::@ws_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.join inner %3, %4  on [@date_dim_u_1::@d_date_sk] = [@web_sales_u_1::@ws_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8964.0624512313643 : f64}
    %6 = dbq.join inner %1, %5  on [@item::@i_item_sk] = [@web_sales_u_1::@ws_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2.5486059910363683 : f64}
    %7 = dbq.aggregate %6 [@web_sales_u_1::@ws_item_sk] computes : [@aggr_rw::@rw0({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw::@rw1({type = i64}),@moved_aggr::@i_item_sk({type = i32})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %17 = relalg.aggrfn sum @web_sales_u_1::@ws_ext_discount_amt %arg0 : !db.nullable<!db.decimal<7, 2>>
      %18 = relalg.aggrfn count @web_sales_u_1::@ws_ext_discount_amt %arg0 : i64
      %19 = relalg.aggrfn any @item::@i_item_sk %arg0 : i32
      tuples.return %17, %18, %19 : !db.nullable<!db.decimal<7, 2>>, i64, i32
    } strategy = hash attributes {rows = 8964.0624512313643 : f64}
    %8 = dbq.rename %7 renamed : [@item::@i_item_sk({type = i32})=[@moved_aggr::@i_item_sk]]
    %9 = dbq.map %8 computes : [@tmp_attr::@avg_0({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %17 = tuples.getcol %arg0 @aggr_rw::@rw1 : i64
      %18 = tuples.getcol %arg0 @aggr_rw::@rw0 : !db.nullable<!db.decimal<7, 2>>
      %19 = db.cast %17 : i64 -> !db.decimal<19, 0>
      %20 = db.div %18 : !db.nullable<!db.decimal<7, 2>>, %19 : !db.decimal<19, 0>
      tuples.return %20 : !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 8964.0624512313643 : f64}
    %10 = dbq.map %9 computes : [@map_u_3::@tmp_attr_u_1({type = !db.nullable<!db.decimal<28, 22>>})] (%arg0: !tuples.tuple){
      %17 = db.constant("1.3") : !db.decimal<2, 1>
      %18 = tuples.getcol %arg0 @tmp_attr::@avg_0 : !db.nullable<!db.decimal<26, 21>>
      %19 = db.mul %17 : !db.decimal<2, 1>, %18 : !db.nullable<!db.decimal<26, 21>>
      tuples.return %19 : !db.nullable<!db.decimal<28, 22>>
    } attributes {rows = 8964.0624512313643 : f64}
    %11 = dbq.filter %10 (%arg0: !tuples.tuple){
      %17 = tuples.getcol %arg0 @map_u_3::@tmp_attr_u_1 : !db.nullable<!db.decimal<28, 22>>
      %18 = db.isnull %17 : <!db.decimal<28, 22>>
      %19 = db.not %18 : i1
      tuples.return %19 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 8964.0624512313643 : f64}
    %12 = dbq.map %11 computes : [@map_u_3::@tmp_attr_u_1__notnullsel({type = !db.decimal<28, 22>})] (%arg0: !tuples.tuple){
      %17 = tuples.getcol %arg0 @map_u_3::@tmp_attr_u_1 : !db.nullable<!db.decimal<28, 22>>
      %18 = db.nullable_get_val %17 : <!db.decimal<28, 22>>
      tuples.return %18 : !db.decimal<28, 22>
    }
    %13 = dbq.join inner %12, %0  on [@item::@i_item_sk] = [@web_sales::@ws_item_sk] (%arg0: !tuples.tuple){
      %17 = tuples.getcol %arg0 @web_sales::@ws_ext_discount_amt : !db.nullable<!db.decimal<7, 2>>
      %18 = db.cast %17 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<!db.decimal<28, 22>>
      %19 = tuples.getcol %arg0 @map_u_3::@tmp_attr_u_1__notnullsel : !db.decimal<28, 22>
      %20 = db.compare gt %18 : !db.nullable<!db.decimal<28, 22>>, %19 : !db.decimal<28, 22>
      tuples.return %20 : !db.nullable<i1>
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 44.94902676707769 : f64}
    %14 = dbq.join inner %13, %2  on [@web_sales::@ws_sold_date_sk__notnull] = [@date_dim::@d_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0.055994762909883367 : f64}
    %15 = dbq.aggregate %14 [] computes : [@tmp_attr_u_2::@sum_2({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %17 = relalg.aggrfn sum @web_sales::@ws_ext_discount_amt %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %17 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %16 = dbq.topk 100 %15 [(@tmp_attr_u_2::@sum_2,asc)] strategy = heap
    dbq.result %16 [@tmp_attr_u_2::@sum_2] => ["sum"] : !subop.local_table<[sum_2$0 : !db.nullable<!db.decimal<7, 2>>], ["sum"]> {result_id = 0 : i32}
    return
  }
}

