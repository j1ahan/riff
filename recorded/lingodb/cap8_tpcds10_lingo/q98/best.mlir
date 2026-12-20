module {
  dbq.table @date_dim {columns = {d_date_sk = i32}}
  dbq.table @item {columns = {i_category = !db.char<50>, i_class = !db.nullable<!db.char<50>>, i_current_price = !db.nullable<!db.decimal<7, 2>>, i_item_desc = !db.nullable<!db.string>, i_item_id = !db.char<16>, i_item_sk = i32}}
  dbq.table @store_sales {columns = {ss_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, ss_item_sk = i32, ss_sold_date_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["d_date not null", "d_date >= '1998-02-22'", "d_date <= '1998-03-24'", "d_date not null", "d_date not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000313939382D30322D32320400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020003020003000000000000000000030004000A00000000000000313939382D30332D32340400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_sold_date_sk not null"], rows = 27732204.224609375 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_item_sk => @store_sales::@ss_item_sk({type = i32}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.join inner %0, %1  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 27082.230688095093 : f64}
    %3 = dbq.scan  {pushdown = ["i_category not null", "i_category in ('Books', 'Home', 'Music')"], rows = 28886.71875 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_category => @item::@i_category__notnull({type = !db.char<50>}), i_class => @item::@i_class({type = !db.nullable<!db.char<50>>}), i_current_price => @item::@i_current_price({type = !db.nullable<!db.decimal<7, 2>>}), i_item_desc => @item::@i_item_desc({type = !db.nullable<!db.string>}), i_item_id => @item::@i_item_id({type = !db.char<16>}), i_item_sk => @item::@i_item_sk({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000A00000000000000695F63617465676F727900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F63617465676F727900000100000000000000000001000200070200030001000000000000000300040000000000000000000400050000000000000000000500060003000000000000000500000000000000426F6F6B730400000000000000486F6D6505000000000000004D757369630600FFFF0000FFFF0000"
    %4 = dbq.join inner %2, %3  on [@store_sales::@ss_item_sk] = [@item::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 7669.7723628394306 : f64}
    %5 = dbq.aggregate %4 [@item::@i_item_id,@item::@i_item_desc,@item::@i_category__notnull,@item::@i_class,@item::@i_current_price] computes : [@tmp_attr::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %10 = relalg.aggrfn sum @store_sales::@ss_ext_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %10 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 7669.7723628394306 : f64}
    %6 = dbq.map %5 computes : [@item::@i_category({type = !db.nullable<!db.char<50>>})] (%arg0: !tuples.tuple){
      %10 = tuples.getcol %arg0 @item::@i_category__notnull : !db.char<50>
      %11 = db.as_nullable %10 : !db.char<50> -> <!db.char<50>>
      tuples.return %11 : !db.nullable<!db.char<50>>
    }
    %7 = dbq.fence %6 (%arg0: !tuples.tuplestream){
      %10 = relalg.window %arg0 partitionBy : [@item::@i_class] orderBy : [] rows_between : -9223372036854775808 and 9223372036854775807 computes : [@tmp_attr_u_1::@sum({type = !db.nullable<!db.decimal<7, 2>>})] (%arg1: !tuples.tuplestream,%arg2: !tuples.tuple){
        %11 = relalg.aggrfn sum @tmp_attr::@sum_0 %arg1 : !db.nullable<!db.decimal<7, 2>>
        tuples.return %11 : !db.nullable<!db.decimal<7, 2>>
      }
      tuples.return %10 : !tuples.tuplestream
    } attributes {rows = 7669.7723628394306 : f64}
    %8 = dbq.map %7 computes : [@map_u_3::@tmp_attr_u_2({type = !db.nullable<!db.decimal<35, 9>>})] (%arg0: !tuples.tuple){
      %10 = db.constant(100 : i32) : !db.decimal<19, 0>
      %11 = tuples.getcol %arg0 @tmp_attr::@sum_0 : !db.nullable<!db.decimal<7, 2>>
      %12 = db.mul %11 : !db.nullable<!db.decimal<7, 2>>, %10 : !db.decimal<19, 0>
      %13 = tuples.getcol %arg0 @tmp_attr_u_1::@sum : !db.nullable<!db.decimal<7, 2>>
      %14 = db.div %12 : !db.nullable<!db.decimal<26, 2>>, %13 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %14 : !db.nullable<!db.decimal<35, 9>>
    } attributes {rows = 7669.7723628394306 : f64}
    %9 = dbq.sort %8 [(@item::@i_category,asc),(@item::@i_class,asc),(@item::@i_item_id,asc),(@item::@i_item_desc,asc),(@map_u_3::@tmp_attr_u_2,asc)] {rows = 7669.7723628394306 : f64}
    dbq.result %9 [@item::@i_item_id,@item::@i_item_desc,@item::@i_category,@item::@i_class,@item::@i_current_price,@tmp_attr::@sum_0,@map_u_3::@tmp_attr_u_2] => ["i_item_id", "i_item_desc", "i_category", "i_class", "i_current_price", "itemrevenue", "revenueratio"] : !subop.local_table<[i_item_id$0 : !db.char<16>, i_item_desc$0 : !db.nullable<!db.string>, i_category$0 : !db.nullable<!db.char<50>>, i_class$0 : !db.nullable<!db.char<50>>, i_current_price$0 : !db.nullable<!db.decimal<7, 2>>, sum_0$0 : !db.nullable<!db.decimal<7, 2>>, tmp_attr_u_2$0 : !db.nullable<!db.decimal<35, 9>>], ["i_item_id", "i_item_desc", "i_category", "i_class", "i_current_price", "itemrevenue", "revenueratio"]> {result_id = 0 : i32}
    return
  }
}

