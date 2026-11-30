module {
  dbq.table @date_dim {columns = {d_date_sk = i32}, indexes = {date_dim.pk = ["d_date_sk"]}}
  dbq.table @item {columns = {i_brand = !db.nullable<!db.char<50>>, i_current_price = !db.nullable<!db.decimal<7, 2>>, i_item_desc = !db.nullable<!db.string>, i_item_sk = i32, i_wholesale_cost = !db.nullable<!db.decimal<7, 2>>}, indexes = {item.pk = ["i_item_sk"]}}
  dbq.table @store {columns = {s_store_name = !db.nullable<!db.string>, s_store_sk = i32}, indexes = {store.pk = ["s_store_sk"]}}
  dbq.table @store_sales {columns = {ss_item_sk = i32, ss_sales_price = !db.nullable<!db.decimal<7, 2>>, ss_sold_date_sk = i32, ss_store_sk = i32}, indexes = {store_sales.pk = ["ss_item_sk", "ss_ticket_number"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1.020000e+02 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_store_name => @store::@s_store_name({type = !db.nullable<!db.string>}), s_store_sk => @store::@s_store_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_brand => @item::@i_brand({type = !db.nullable<!db.char<50>>}), i_current_price => @item::@i_current_price({type = !db.nullable<!db.decimal<7, 2>>}), i_item_desc => @item::@i_item_desc({type = !db.nullable<!db.string>}), i_item_sk => @item::@i_item_sk({type = i32}), i_wholesale_cost => @item::@i_wholesale_cost({type = !db.nullable<!db.decimal<7, 2>>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_sold_date_sk not null", "ss_store_sk not null", "ss_store_sk not null"], rows = 27141558.901367188 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = i32}), ss_sales_price => @store_sales::@ss_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32}), ss_store_sk => @store_sales::@ss_store_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.scan  {pushdown = ["d_month_seq not null", "d_month_seq >= 1206", "d_month_seq <= 1217", "d_month_seq not null", "d_month_seq not null"], rows = 428.021484375 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000502000300010000000000000003000400B6040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000302000300010000000000000003000400C1040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.join inner %3, %2  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 134194.27938780817 : f64}
    %5 = dbq.aggregate %4 [@store_sales::@ss_store_sk__notnull,@store_sales::@ss_item_sk] computes : [@tmp_attr::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %16 = relalg.aggrfn sum @store_sales::@ss_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %16 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 134194.27938780817 : f64}
    %6 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_sold_date_sk not null", "ss_store_sk not null", "ss_store_sk not null", "ss_store_sk not null", "ss_store_sk not null"], rows = 27141558.901367188 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_item_sk => @store_sales_u_1::@ss_item_sk({type = i32}), ss_sales_price => @store_sales_u_1::@ss_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_sold_date_sk => @store_sales_u_1::@ss_sold_date_sk__notnull({type = i32}), ss_store_sk => @store_sales_u_1::@ss_store_sk__notnull({type = i32})} datasource: "0000FEFF00000600000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.scan  {pushdown = ["d_month_seq not null", "d_month_seq >= 1206", "d_month_seq <= 1217", "d_month_seq not null", "d_month_seq not null"], rows = 428.021484375 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_1::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000502000300010000000000000003000400B6040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F736571000001000000000000000000010002000302000300010000000000000003000400C1040000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %8 = dbq.join inner %7, %6  on [@date_dim_u_1::@d_date_sk] = [@store_sales_u_1::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 134194.27938780817 : f64}
    %9 = dbq.aggregate %8 [@store_sales_u_1::@ss_store_sk__notnull,@store_sales_u_1::@ss_item_sk] computes : [@tmp_attr_u_2::@sum_2({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %16 = relalg.aggrfn sum @store_sales_u_1::@ss_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %16 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 134194.27938780817 : f64}
    %10 = dbq.groupjoin %0, %5 behavior = inner [@store::@s_store_sk] = [@store_sales::@ss_store_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    } mapped : [] (){
      tuples.return
    } computes : [@aggr_rw_u_1::@rw0({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw_u_1::@rw1({type = i64}),@moved_aggr::@s_store_name({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %16 = relalg.aggrfn sum @tmp_attr::@sum_0 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %17 = relalg.aggrfn count @tmp_attr::@sum_0 %arg0 : i64
      %18 = relalg.aggrfn any @store::@s_store_name %arg0 : !db.nullable<!db.string>
      tuples.return %16, %17, %18 : !db.nullable<!db.decimal<7, 2>>, i64, !db.nullable<!db.string>
    }
    %11 = dbq.rename %10 renamed : [@store::@s_store_name({type = !db.nullable<!db.string>})=[@moved_aggr::@s_store_name]]
    %12 = dbq.join inner %1, %9  on [@item::@i_item_sk] = [@store_sales_u_1::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 134194.27938780817 : f64}
    %13 = dbq.map %11 computes : [@tmp_attr_u_1::@avg_1({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %16 = tuples.getcol %arg0 @aggr_rw_u_1::@rw0 : !db.nullable<!db.decimal<7, 2>>
      %17 = tuples.getcol %arg0 @aggr_rw_u_1::@rw1 : i64
      %18 = db.cast %17 : i64 -> !db.decimal<19, 0>
      %19 = db.div %16 : !db.nullable<!db.decimal<7, 2>>, %18 : !db.decimal<19, 0>
      tuples.return %19 : !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 134194.27938780817 : f64}
    %14 = dbq.join inner %13, %12  on [@store_sales::@ss_store_sk__notnull] = [@store_sales_u_1::@ss_store_sk__notnull] (%arg0: !tuples.tuple){
      %16 = db.constant("0.1") : !db.decimal<2, 1>
      %17 = tuples.getcol %arg0 @tmp_attr_u_2::@sum_2 : !db.nullable<!db.decimal<7, 2>>
      %18 = db.cast %17 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<!db.decimal<28, 22>>
      %19 = tuples.getcol %arg0 @tmp_attr_u_1::@avg_1 : !db.nullable<!db.decimal<26, 21>>
      %20 = db.mul %16 : !db.decimal<2, 1>, %19 : !db.nullable<!db.decimal<26, 21>>
      %21 = db.compare lte %18 : !db.nullable<!db.decimal<28, 22>>, %20 : !db.nullable<!db.decimal<28, 22>>
      tuples.return %21 : !db.nullable<i1>
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 450202615.51032794 : f64}
    %15 = dbq.topk 100 %14 [(@store::@s_store_name,asc),(@item::@i_item_desc,asc)] strategy = heap
    dbq.result %15 [@store::@s_store_name,@item::@i_item_desc,@tmp_attr_u_2::@sum_2,@item::@i_current_price,@item::@i_wholesale_cost,@item::@i_brand] => ["s_store_name", "i_item_desc", "revenue", "i_current_price", "i_wholesale_cost", "i_brand"] : !subop.local_table<[s_store_name$0 : !db.nullable<!db.string>, i_item_desc$0 : !db.nullable<!db.string>, sum_2$0 : !db.nullable<!db.decimal<7, 2>>, i_current_price$0 : !db.nullable<!db.decimal<7, 2>>, i_wholesale_cost$0 : !db.nullable<!db.decimal<7, 2>>, i_brand$0 : !db.nullable<!db.char<50>>], ["s_store_name", "i_item_desc", "revenue", "i_current_price", "i_wholesale_cost", "i_brand"]> {result_id = 0 : i32}
    return
  }
}

