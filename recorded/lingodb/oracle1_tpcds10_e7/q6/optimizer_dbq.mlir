module {
  dbq.table @customer {columns = {c_current_addr_sk = i32, c_customer_sk = i32}, indexes = {customer.pk = ["c_customer_sk"]}}
  dbq.table @customer_address {columns = {ca_address_sk = i32, ca_state = !db.nullable<!db.char<2>>}, indexes = {customer_address.pk = ["ca_address_sk"]}}
  dbq.table @date_dim {columns = {d_date_sk = i32, d_month_seq = i32}, indexes = {date_dim.pk = ["d_date_sk"]}}
  dbq.table @item {columns = {i_category = !db.nullable<!db.char<50>>, i_current_price = !db.nullable<!db.decimal<7, 2>>, i_item_sk = i32}, indexes = {item.pk = ["i_item_sk"]}}
  dbq.table @store_sales {columns = {ss_customer_sk = i32, ss_item_sk = i32, ss_sold_date_sk = i32}, indexes = {store_sales.pk = ["ss_item_sk", "ss_ticket_number"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 2.500000e+05 : f64, table_identifier = "customer_address", total_rows = 2.500000e+05 : f64} strategy = full columns: {ca_address_sk => @a::@ca_address_sk({type = i32}), ca_state => @a::@ca_state({type = !db.nullable<!db.char<2>>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["c_current_addr_sk not null", "c_current_addr_sk not null"], rows = 5.000000e+05 : f64, table_identifier = "customer", total_rows = 5.000000e+05 : f64} strategy = full columns: {c_current_addr_sk => @c::@c_current_addr_sk__notnull({type = i32}), c_customer_sk => @c::@c_customer_sk({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00001100000000000000635F63757272656E745F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001100000000000000635F63757272656E745F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["ss_customer_sk not null", "ss_sold_date_sk not null", "ss_customer_sk not null", "ss_sold_date_sk not null"], rows = 27085306.965820313 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_customer_sk => @s::@ss_customer_sk__notnull({type = i32}), ss_item_sk => @s::@ss_item_sk({type = i32}), ss_sold_date_sk => @s::@ss_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000E0000000000000073735F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000073735F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.join inner %0, %1  on [@a::@ca_address_sk] = [@c::@c_current_addr_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5.000000e+05 : f64}
    %4 = dbq.scan  {pushdown = ["d_month_seq not null", "d_month_seq not null"], rows = 7.304900e+04 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @d::@d_date_sk({type = i32}), d_month_seq => @d::@d_month_seq__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_category => @i::@i_category({type = !db.nullable<!db.char<50>>}), i_current_price => @i::@i_current_price({type = !db.nullable<!db.decimal<7, 2>>}), i_item_sk => @i::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %6 = dbq.scan  {pushdown = ["i_category not null", "i_category not null"], rows = 101701.171875 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_category => @j::@i_category__notnull({type = !db.char<50>}), i_current_price => @j::@i_current_price({type = !db.nullable<!db.decimal<7, 2>>})} datasource: "0000FEFF00000200000000000000FEFF00000A00000000000000695F63617465676F727900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000695F63617465676F727900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.aggregate %6 [@j::@i_category__notnull] computes : [@aggr_rw::@rw0({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw::@rw1({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %20 = relalg.aggrfn sum @j::@i_current_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      %21 = relalg.aggrfn count @j::@i_current_price %arg0 : i64
      tuples.return %20, %21 : !db.nullable<!db.decimal<7, 2>>, i64
    } strategy = hash attributes {rows = 101701.171875 : f64}
    %8 = dbq.map %7 computes : [@tmp_attr::@avg_0({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %20 = tuples.getcol %arg0 @aggr_rw::@rw0 : !db.nullable<!db.decimal<7, 2>>
      %21 = tuples.getcol %arg0 @aggr_rw::@rw1 : i64
      %22 = db.cast %21 : i64 -> !db.decimal<19, 0>
      %23 = db.div %20 : !db.nullable<!db.decimal<7, 2>>, %22 : !db.decimal<19, 0>
      tuples.return %23 : !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 101701.171875 : f64}
    %9 = dbq.join single %5, %8  on [@i::@i_category] = [@j::@i_category__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  mapping: {@singlejoin_u_1::@sjattr({type = !db.nullable<!db.decimal<26, 21>>})=[@tmp_attr::@avg_0]} strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 1.020000e+05 : f64}
    %10 = dbq.filter %9 (%arg0: !tuples.tuple){
      %20 = db.constant("1.2") : !db.decimal<2, 1>
      %21 = tuples.getcol %arg0 @i::@i_current_price : !db.nullable<!db.decimal<7, 2>>
      %22 = db.cast %21 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<!db.decimal<28, 22>>
      %23 = tuples.getcol %arg0 @singlejoin_u_1::@sjattr : !db.nullable<!db.decimal<26, 21>>
      %24 = db.mul %20 : !db.decimal<2, 1>, %23 : !db.nullable<!db.decimal<26, 21>>
      %25 = db.compare gt %22 : !db.nullable<!db.decimal<28, 22>>, %24 : !db.nullable<!db.decimal<28, 22>>
      tuples.return %25 : !db.nullable<i1>
    } attributes {evaluationCost = 2.001000e+03 : f64, rows = 1.020000e+05 : f64}
    %11 = dbq.join inner %10, %2  on [@i::@i_item_sk] = [@s::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 27085306.965820313 : f64}
    %12 = dbq.join inner %3, %11  on [@c::@c_customer_sk] = [@s::@ss_customer_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 27085306.965820313 : f64}
    %13 = dbq.scan  {pushdown = ["d_year not null", "d_year == 2002", "d_year not null", "d_moy not null", "d_moy == 3", "d_moy not null", "d_year not null", "d_moy not null", "d_month_seq not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_month_seq => @date_dim::@d_month_seq__notnull({type = i32})} datasource: "0000FEFF00000900000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400D2070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200000200030001000000000000000300040003000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000645F6D6F6E74685F73657100000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %14 = dbq.project distinct [@date_dim::@d_month_seq__notnull] %13 {rows = 71.3369140625 : f64}
    %15 = dbq.join inner %14, %4  on [@date_dim::@d_month_seq__notnull] = [@d::@d_month_seq__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 521109.02353515627 : f64}
    %16 = dbq.join inner %15, %12  on [@d::@d_date_sk] = [@s::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 193218221.53771564 : f64}
    %17 = dbq.aggregate %16 [@a::@ca_state] computes : [@tmp_attr_u_1::@count_1({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %20 = relalg.count %arg0
      tuples.return %20 : i64
    } strategy = hash attributes {rows = 193218221.53771564 : f64}
    %18 = dbq.filter %17 (%arg0: !tuples.tuple){
      %20 = db.constant(10 : i32) : i64
      %21 = tuples.getcol %arg0 @tmp_attr_u_1::@count_1 : i64
      %22 = db.compare gte %21 : i64, %20 : i64
      tuples.return %22 : i1
    } attributes {evaluationCost = 2.000000e+00 : f64, rows = 48304555.384428911 : f64}
    %19 = dbq.topk 100 %18 [(@tmp_attr_u_1::@count_1,asc),(@a::@ca_state,asc)] strategy = heap
    dbq.result %19 [@a::@ca_state,@tmp_attr_u_1::@count_1] => ["state", "cnt"] : !subop.local_table<[ca_state$0 : !db.nullable<!db.char<2>>, count_1$0 : i64], ["state", "cnt"]> {result_id = 0 : i32}
    return
  }
}

