module {
  dbq.table @catalog_sales {columns = {cs_bill_customer_sk = !db.nullable<i32>, cs_item_sk = i32, cs_sold_date_sk = i32}, indexes = {catalog_sales.pk = ["cs_item_sk", "cs_order_number"]}}
  dbq.table @date_dim {columns = {d_date_sk = i32}, indexes = {date_dim.pk = ["d_date_sk"]}}
  dbq.table @store_sales {columns = {ss_customer_sk = !db.nullable<i32>, ss_item_sk = i32, ss_sold_date_sk = i32}, indexes = {store_sales.pk = ["ss_item_sk", "ss_ticket_number"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["cs_sold_date_sk not null", "cs_sold_date_sk not null"], rows = 14288751.1484375 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = !db.nullable<i32>}), cs_item_sk => @catalog_sales::@cs_item_sk({type = i32}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["d_month_seq not null", "d_month_seq >= 1204", "d_month_seq <= 1215", "d_month_seq not null", "d_month_seq not null"], rows = 428.021484375 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_1::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000502000300010000000000000003000400B4040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000302000300010000000000000003000400BF040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.join inner %1, %0  on [@date_dim_u_1::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 83723.151260375977 : f64}
    %3 = dbq.aggregate %2 [@catalog_sales::@cs_bill_customer_sk,@catalog_sales::@cs_item_sk] computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    } strategy = hash attributes {rows = 83723.151260375977 : f64}
    %4 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_sold_date_sk not null"], rows = 27619700.353515625 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = !db.nullable<i32>}), ss_item_sk => @store_sales::@ss_item_sk({type = i32}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.scan  {pushdown = ["d_month_seq not null", "d_month_seq >= 1204", "d_month_seq <= 1215", "d_month_seq not null", "d_month_seq not null"], rows = 428.021484375 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000502000300010000000000000003000400B4040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000302000300010000000000000003000400BF040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.join inner %5, %4  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 161834.18175888062 : f64}
    %7 = dbq.aggregate %6 [@store_sales::@ss_customer_sk,@store_sales::@ss_item_sk] computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    } strategy = hash attributes {rows = 161834.18175888062 : f64}
    %8 = dbq.rename %7 renamed : [@ssci_u_3::@ss_customer_sk({type = !db.nullable<i32>})=[@store_sales::@ss_customer_sk],@ssci_u_4::@ss_item_sk({type = i32})=[@store_sales::@ss_item_sk]] attributes {rows = 161834.18175888062 : f64}
    %9 = dbq.rename %3 renamed : [@csci_u_3::@cs_bill_customer_sk({type = !db.nullable<i32>})=[@catalog_sales::@cs_bill_customer_sk],@csci_u_4::@cs_item_sk({type = i32})=[@catalog_sales::@cs_item_sk]] attributes {rows = 83723.151260375977 : f64}
    %10 = dbq.join full %8, %9  on [@ssci_u_3::@ss_customer_sk,@ssci_u_4::@ss_item_sk] = [@csci_u_3::@cs_bill_customer_sk,@csci_u_4::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  mapping: {@foj0::@cs_bill_customer_sk_1({type = !db.nullable<i32>})=[@csci_u_3::@cs_bill_customer_sk], @foj0::@ss_customer_sk_5({type = !db.nullable<i32>})=[@ssci_u_3::@ss_customer_sk]} strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8]}
    %11 = dbq.map %10 computes : [@aggMap_u_2::@tmp_attr_u_3({type = i32}),@aggMap_u_2::@tmp_attr_u_4({type = i32}),@aggMap_u_2::@tmp_attr_u_5({type = i32})] (%arg0: !tuples.tuple){
      %14 = tuples.getcol %arg0 @foj0::@ss_customer_sk_5 : !db.nullable<i32>
      %15 = db.isnull %14 : <i32>
      %16 = db.not %15 : i1
      %17 = tuples.getcol %arg0 @foj0::@cs_bill_customer_sk_1 : !db.nullable<i32>
      %18 = db.isnull %17 : <i32>
      %19 = db.and %16, %18 : i1, i1
      %20 = db.derive_truth %19 : i1
      %21 = arith.extui %20 : i1 to i32
      %22 = db.not %18 : i1
      %23 = db.and %15, %22 : i1, i1
      %24 = db.derive_truth %23 : i1
      %25 = arith.extui %24 : i1 to i32
      %26 = db.and %16, %22 : i1, i1
      %27 = db.derive_truth %26 : i1
      %28 = arith.extui %27 : i1 to i32
      tuples.return %21, %25, %28 : i32, i32, i32
    }
    %12 = dbq.aggregate %11 [] computes : [@tmp_attr_u_2::@sum_0({type = !db.nullable<i32>}),@tmp_attr_u_1::@sum_1({type = !db.nullable<i32>}),@tmp_attr::@sum_2({type = !db.nullable<i32>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %14 = relalg.aggrfn sum @aggMap_u_2::@tmp_attr_u_3 %arg0 : !db.nullable<i32>
      %15 = relalg.aggrfn sum @aggMap_u_2::@tmp_attr_u_4 %arg0 : !db.nullable<i32>
      %16 = relalg.aggrfn sum @aggMap_u_2::@tmp_attr_u_5 %arg0 : !db.nullable<i32>
      tuples.return %14, %15, %16 : !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %13 = dbq.limit 100 %12 {rows = 1.000000e+00 : f64}
    dbq.result %13 [@tmp_attr_u_2::@sum_0,@tmp_attr_u_1::@sum_1,@tmp_attr::@sum_2] => ["store_only", "catalog_only", "store_and_catalog"] : !subop.local_table<[sum_0$0 : !db.nullable<i32>, sum_1$0 : !db.nullable<i32>, sum_2$0 : !db.nullable<i32>], ["store_only", "catalog_only", "store_and_catalog"]> {result_id = 0 : i32}
    return
  }
}

