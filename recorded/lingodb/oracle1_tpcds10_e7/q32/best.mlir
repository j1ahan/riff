module {
  dbq.table @catalog_sales {columns = {cs_ext_discount_amt = !db.nullable<!db.decimal<7, 2>>, cs_item_sk = i32, cs_sold_date_sk = i32}, indexes = {catalog_sales.pk = ["cs_item_sk", "cs_order_number"]}}
  dbq.table @date_dim {columns = {d_date_sk = i32}, indexes = {date_dim.pk = ["d_date_sk"]}}
  dbq.table @item {columns = {i_item_sk = i32}, indexes = {item.pk = ["i_item_sk"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["cs_sold_date_sk not null", "cs_sold_date_sk not null"], rows = 14288751.1484375 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_ext_discount_amt => @catalog_sales::@cs_ext_discount_amt({type = !db.nullable<!db.decimal<7, 2>>}), cs_item_sk => @catalog_sales::@cs_item_sk({type = i32}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["i_manufact_id not null", "i_manufact_id == 994", "i_manufact_id not null", "i_manufact_id not null"], rows = 99.609375 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_item_sk => @item::@i_item_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000D00000000000000695F6D616E75666163745F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F6D616E75666163745F6964000001000000000000000000010002000002000300010000000000000003000400E2030000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F6D616E75666163745F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D00000000000000695F6D616E75666163745F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["d_date not null", "d_date >= '2001-03-14'", "d_date <= '2001-06-12'", "d_date not null", "d_date not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000323030312D30332D31340400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020003020003000000000000000000030004000A00000000000000323030312D30362D31320400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.scan  {pushdown = ["d_date not null", "d_date >= '2001-03-14'", "d_date <= '2001-06-12'", "d_date not null", "d_date not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_1::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000323030312D30332D31340400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020003020003000000000000000000030004000A00000000000000323030312D30362D31320400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {pushdown = ["cs_sold_date_sk not null", "cs_sold_date_sk not null"], rows = 14288751.1484375 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_ext_discount_amt => @catalog_sales_u_1::@cs_ext_discount_amt({type = !db.nullable<!db.decimal<7, 2>>}), cs_item_sk => @catalog_sales_u_1::@cs_item_sk({type = i32}), cs_sold_date_sk => @catalog_sales_u_1::@cs_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.join inner %3, %4  on [@date_dim_u_1::@d_date_sk] = [@catalog_sales_u_1::@cs_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 17850.555216361619 : f64}
    %6 = dbq.join inner %1, %5  on [@item::@i_item_sk] = [@catalog_sales_u_1::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4.7251469690368992 : f64}
    %7 = dbq.aggregate %6 [@catalog_sales_u_1::@cs_item_sk] computes : [@aggr_rw::@rw0({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw::@rw1({type = i64}),@moved_aggr::@i_item_sk({type = i32})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %17 = relalg.aggrfn sum @catalog_sales_u_1::@cs_ext_discount_amt %arg0 : !db.nullable<!db.decimal<7, 2>>
      %18 = relalg.aggrfn count @catalog_sales_u_1::@cs_ext_discount_amt %arg0 : i64
      %19 = relalg.aggrfn any @item::@i_item_sk %arg0 : i32
      tuples.return %17, %18, %19 : !db.nullable<!db.decimal<7, 2>>, i64, i32
    } strategy = hash attributes {rows = 17850.555216361619 : f64}
    %8 = dbq.rename %7 renamed : [@item::@i_item_sk({type = i32})=[@moved_aggr::@i_item_sk]]
    %9 = dbq.map %8 computes : [@tmp_attr::@avg_0({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %17 = tuples.getcol %arg0 @aggr_rw::@rw0 : !db.nullable<!db.decimal<7, 2>>
      %18 = tuples.getcol %arg0 @aggr_rw::@rw1 : i64
      %19 = db.cast %18 : i64 -> !db.decimal<19, 0>
      %20 = db.div %17 : !db.nullable<!db.decimal<7, 2>>, %19 : !db.decimal<19, 0>
      tuples.return %20 : !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 17850.555216361619 : f64}
    %10 = dbq.map %9 computes : [@map_u_3::@tmp_attr_u_1({type = !db.nullable<!db.decimal<28, 22>>})] (%arg0: !tuples.tuple){
      %17 = db.constant("1.3") : !db.decimal<2, 1>
      %18 = tuples.getcol %arg0 @tmp_attr::@avg_0 : !db.nullable<!db.decimal<26, 21>>
      %19 = db.mul %17 : !db.decimal<2, 1>, %18 : !db.nullable<!db.decimal<26, 21>>
      tuples.return %19 : !db.nullable<!db.decimal<28, 22>>
    } attributes {rows = 17850.555216361619 : f64}
    %11 = dbq.filter %10 (%arg0: !tuples.tuple){
      %17 = tuples.getcol %arg0 @map_u_3::@tmp_attr_u_1 : !db.nullable<!db.decimal<28, 22>>
      %18 = db.isnull %17 : <!db.decimal<28, 22>>
      %19 = db.not %18 : i1
      tuples.return %19 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 17850.555216361619 : f64}
    %12 = dbq.map %11 computes : [@map_u_3::@tmp_attr_u_1__notnullsel({type = !db.decimal<28, 22>})] (%arg0: !tuples.tuple){
      %17 = tuples.getcol %arg0 @map_u_3::@tmp_attr_u_1 : !db.nullable<!db.decimal<28, 22>>
      %18 = db.nullable_get_val %17 : <!db.decimal<28, 22>>
      tuples.return %18 : !db.decimal<28, 22>
    }
    %13 = dbq.join inner %12, %0  on [@item::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      %17 = tuples.getcol %arg0 @catalog_sales::@cs_ext_discount_amt : !db.nullable<!db.decimal<7, 2>>
      %18 = db.cast %17 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<!db.decimal<28, 22>>
      %19 = tuples.getcol %arg0 @map_u_3::@tmp_attr_u_1__notnullsel : !db.decimal<28, 22>
      %20 = db.compare gt %18 : !db.nullable<!db.decimal<28, 22>>, %19 : !db.decimal<28, 22>
      tuples.return %20 : !db.nullable<i1>
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 165.95096020013924 : f64}
    %14 = dbq.join inner %2, %13  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0.20673160999072773 : f64}
    %15 = dbq.aggregate %14 [] computes : [@tmp_attr_u_2::@sum_2({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %17 = relalg.aggrfn sum @catalog_sales::@cs_ext_discount_amt %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %17 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %16 = dbq.limit 100 %15 {rows = 1.000000e+00 : f64}
    dbq.result %16 [@tmp_attr_u_2::@sum_2] => ["excess discount amount"] : !subop.local_table<[sum_2$0 : !db.nullable<!db.decimal<7, 2>>], ["excess discount amount"]> {result_id = 0 : i32}
    return
  }
}

