module {
  dbq.table @customer {columns = {c_birth_country = !db.string, c_current_addr_sk = i32, c_customer_sk = i32, c_first_name = !db.nullable<!db.char<20>>, c_last_name = !db.nullable<!db.char<30>>}}
  dbq.table @customer_address {columns = {ca_address_sk = i32, ca_country = !db.nullable<!db.string>, ca_state = !db.nullable<!db.char<2>>, ca_zip = !db.char<10>}}
  dbq.table @item {columns = {i_color = !db.nullable<!db.char<20>>, i_current_price = !db.nullable<!db.decimal<7, 2>>, i_item_sk = i32, i_manager_id = !db.nullable<i32>, i_size = !db.nullable<!db.char<20>>, i_units = !db.nullable<!db.char<10>>}}
  dbq.table @store {columns = {s_state = !db.nullable<!db.char<2>>, s_store_name = !db.nullable<!db.string>, s_store_sk = i32, s_zip = !db.char<10>}}
  dbq.table @store_returns {columns = {sr_item_sk = i32, sr_ticket_number = i32}}
  dbq.table @store_sales {columns = {ss_customer_sk = i32, ss_item_sk = i32, ss_sales_price = !db.nullable<!db.decimal<7, 2>>, ss_store_sk = i32, ss_ticket_number = i32}}
  func.func @main() {
    %0 = dbq.scan  {rows = 0x4145F01400000000 : f64, table_identifier = "store_returns", total_rows = 0x4145F01400000000 : f64, virtual} strategy = full columns: {sr_item_sk => @store_returns::@sr_item_sk({type = i32}), sr_ticket_number => @store_returns::@sr_ticket_number({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["s_market_id == 9", "s_zip not null", "s_market_id not null", "s_market_id not null", "s_zip not null", "s_market_id not null"], rows = 7.0000000000000009 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_state => @store::@s_state({type = !db.nullable<!db.char<2>>}), s_store_name => @store::@s_store_name({type = !db.nullable<!db.string>}), s_store_sk => @store::@s_store_sk({type = i32}), s_zip => @store::@s_zip__notnull({type = !db.char<10>})} datasource: "0000FEFF00000600000000000000FEFF00000500000000000000735F7A697000000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000735F6D61726B65745F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000735F6D61726B65745F696400000100000000000000000001000200000200030001000000000000000300040009000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000735F6D61726B65745F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000735F7A697000000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B00000000000000735F6D61726B65745F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["ca_zip not null", "ca_zip not null"], rows = 240478.515625 : f64, table_identifier = "customer_address", total_rows = 2.500000e+05 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = i32}), ca_country => @customer_address::@ca_country({type = !db.nullable<!db.string>}), ca_state => @customer_address::@ca_state({type = !db.nullable<!db.char<2>>}), ca_zip => @customer_address::@ca_zip__notnull({type = !db.char<10>})} datasource: "0000FEFF00000200000000000000FEFF0000060000000000000063615F7A697000000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000063615F7A697000000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.scan  {pushdown = ["c_current_addr_sk not null", "c_birth_country not null", "c_current_addr_sk not null", "c_birth_country not null"], rows = 482910.15625 : f64, table_identifier = "customer", total_rows = 5.000000e+05 : f64} strategy = full columns: {c_birth_country => @customer::@c_birth_country__notnull({type = !db.string}), c_current_addr_sk => @customer::@c_current_addr_sk__notnull({type = i32}), c_customer_sk => @customer::@c_customer_sk({type = i32}), c_first_name => @customer::@c_first_name({type = !db.nullable<!db.char<20>>}), c_last_name => @customer::@c_last_name({type = !db.nullable<!db.char<30>>})} datasource: "0000FEFF00000400000000000000FEFF00001100000000000000635F63757272656E745F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F00000000000000635F62697274685F636F756E74727900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001100000000000000635F63757272656E745F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F00000000000000635F62697274685F636F756E74727900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.join inner %2, %3  on [@customer_address::@ca_address_sk] = [@customer::@c_current_addr_sk__notnull] (%arg0: !tuples.tuple){
      %24 = tuples.getcol %arg0 @customer::@c_birth_country__notnull : !db.string
      %25 = tuples.getcol %arg0 @customer_address::@ca_country : !db.nullable<!db.string>
      %26 = db.runtime_call "ToUpper"(%25) : (!db.nullable<!db.string>) -> !db.nullable<!db.string>
      %27 = db.compare neq %24 : !db.string, %26 : !db.nullable<!db.string>
      tuples.return %27 : !db.nullable<i1>
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 116129.51755523682 : f64}
    %5 = dbq.join inner %1, %4  on [@store::@s_zip__notnull] = [@customer_address::@ca_zip__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 81290.662288665786 : f64}
    %6 = dbq.scan  {pushdown = ["ss_customer_sk not null", "ss_store_sk not null", "ss_customer_sk not null", "ss_store_sk not null"], rows = 27085306.965820313 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk__notnull({type = i32}), ss_item_sk => @store_sales::@ss_item_sk({type = i32}), ss_sales_price => @store_sales::@ss_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_store_sk => @store_sales::@ss_store_sk__notnull({type = i32}), ss_ticket_number => @store_sales::@ss_ticket_number({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000E0000000000000073735F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000073735F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.join inner %5, %6  on [@store::@s_store_sk,@customer::@c_customer_sk] = [@store_sales::@ss_store_sk__notnull,@store_sales::@ss_customer_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 43172.206696928355 : f64}
    %8 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_color => @item::@i_color({type = !db.nullable<!db.char<20>>}), i_current_price => @item::@i_current_price({type = !db.nullable<!db.decimal<7, 2>>}), i_item_sk => @item::@i_item_sk({type = i32}), i_manager_id => @item::@i_manager_id({type = !db.nullable<i32>}), i_size => @item::@i_size({type = !db.nullable<!db.char<20>>}), i_units => @item::@i_units({type = !db.nullable<!db.char<10>>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %9 = dbq.join inner %7, %8  on [@store_sales::@ss_item_sk] = [@item::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 43172.206696928355 : f64}
    %10 = dbq.join inner %0, %9  on [@store_returns::@sr_ticket_number,@store_returns::@sr_item_sk] = [@store_sales::@ss_ticket_number,@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "store_returns.pk", nulls_equal = [0 : i8, 0 : i8], rows = 1241387446.4696212 : f64, table = "store_returns"}
    %11 = dbq.aggregate %10 [@customer::@c_last_name,@customer::@c_first_name,@store::@s_store_name,@customer_address::@ca_state,@store::@s_state,@item::@i_color,@item::@i_current_price,@item::@i_manager_id,@item::@i_units,@item::@i_size] computes : [@tmp_attr_u_1::@sum_1({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %24 = relalg.aggrfn sum @store_sales::@ss_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %24 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 1241387446.4696212 : f64}
    %12:2 = dbq.tmp %11 [@item::@i_units,@store::@s_store_name,@item::@i_manager_id,@customer_address::@ca_state,@tmp_attr_u_1::@sum_1,@item::@i_current_price,@store::@s_state,@item::@i_color,@customer::@c_last_name,@customer::@c_first_name,@item::@i_size] -> !tuples.tuplestream, !tuples.tuplestream
    %13 = dbq.rename %12#0 renamed : [@ssales_u_24::@c_last_name({type = !db.nullable<!db.char<30>>})=[@customer::@c_last_name],@ssales_u_25::@c_first_name({type = !db.nullable<!db.char<20>>})=[@customer::@c_first_name],@ssales_u_26::@s_store_name({type = !db.nullable<!db.string>})=[@store::@s_store_name],@ssales_u_27::@ca_state({type = !db.nullable<!db.char<2>>})=[@customer_address::@ca_state],@ssales_u_28::@s_state({type = !db.nullable<!db.char<2>>})=[@store::@s_state],@ssales_u_29::@i_color({type = !db.nullable<!db.char<20>>})=[@item::@i_color],@ssales_u_30::@i_current_price({type = !db.nullable<!db.decimal<7, 2>>})=[@item::@i_current_price],@ssales_u_31::@i_manager_id({type = !db.nullable<i32>})=[@item::@i_manager_id],@ssales_u_32::@i_units({type = !db.nullable<!db.char<10>>})=[@item::@i_units],@ssales_u_33::@i_size({type = !db.nullable<!db.char<20>>})=[@item::@i_size],@ssales_u_34::@sum_1({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_1::@sum_1]] attributes {rows = 1241387446.4696212 : f64}
    %14 = dbq.aggregate %13 [] computes : [@aggr_rw_u_2::@rw0({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw_u_2::@rw1({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %24 = relalg.aggrfn sum @ssales_u_34::@sum_1 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %25 = relalg.aggrfn count @ssales_u_34::@sum_1 %arg0 : i64
      tuples.return %24, %25 : !db.nullable<!db.decimal<7, 2>>, i64
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %15 = dbq.map %14 computes : [@tmp_attr_u_3::@avg_3({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %24 = tuples.getcol %arg0 @aggr_rw_u_2::@rw0 : !db.nullable<!db.decimal<7, 2>>
      %25 = tuples.getcol %arg0 @aggr_rw_u_2::@rw1 : i64
      %26 = db.cast %25 : i64 -> !db.decimal<19, 0>
      %27 = db.div %24 : !db.nullable<!db.decimal<7, 2>>, %26 : !db.decimal<19, 0>
      tuples.return %27 : !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 1.000000e+00 : f64}
    %16 = dbq.map %15 computes : [@map_u_10::@tmp_attr_u_4({type = !db.nullable<!db.decimal<29, 23>>})] (%arg0: !tuples.tuple){
      %24 = db.constant("0.05") : !db.decimal<3, 2>
      %25 = tuples.getcol %arg0 @tmp_attr_u_3::@avg_3 : !db.nullable<!db.decimal<26, 21>>
      %26 = db.mul %24 : !db.decimal<3, 2>, %25 : !db.nullable<!db.decimal<26, 21>>
      tuples.return %26 : !db.nullable<!db.decimal<29, 23>>
    } attributes {rows = 1.000000e+00 : f64}
    %17 = dbq.filter %16 (%arg0: !tuples.tuple){
      %24 = tuples.getcol %arg0 @map_u_10::@tmp_attr_u_4 : !db.nullable<!db.decimal<29, 23>>
      %25 = db.isnull %24 : <!db.decimal<29, 23>>
      %26 = db.not %25 : i1
      tuples.return %26 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.000000e+00 : f64}
    %18 = dbq.map %17 computes : [@map_u_10::@tmp_attr_u_4__notnullsel({type = !db.decimal<29, 23>})] (%arg0: !tuples.tuple){
      %24 = tuples.getcol %arg0 @map_u_10::@tmp_attr_u_4 : !db.nullable<!db.decimal<29, 23>>
      %25 = db.nullable_get_val %24 : <!db.decimal<29, 23>>
      tuples.return %25 : !db.decimal<29, 23>
    }
    %19 = dbq.filter %12#1 (%arg0: !tuples.tuple){
      %24 = db.constant("chocolate") : !db.string
      %25 = tuples.getcol %arg0 @item::@i_color : !db.nullable<!db.char<20>>
      %26 = db.cast %25 : !db.nullable<!db.char<20>> -> !db.nullable<!db.string>
      %27 = db.compare eq %26 : !db.nullable<!db.string>, %24 : !db.string
      tuples.return %27 : !db.nullable<i1>
    } attributes {evaluationCost = 1.100000e+01 : f64, rows = 1241387446.4696212 : f64}
    %20 = dbq.rename %19 renamed : [@ssales_u_12::@c_last_name({type = !db.nullable<!db.char<30>>})=[@customer::@c_last_name],@ssales_u_13::@c_first_name({type = !db.nullable<!db.char<20>>})=[@customer::@c_first_name],@ssales_u_14::@s_store_name({type = !db.nullable<!db.string>})=[@store::@s_store_name],@ssales_u_15::@ca_state({type = !db.nullable<!db.char<2>>})=[@customer_address::@ca_state],@ssales_u_16::@s_state({type = !db.nullable<!db.char<2>>})=[@store::@s_state],@ssales_u_17::@i_color({type = !db.nullable<!db.char<20>>})=[@item::@i_color],@ssales_u_18::@i_current_price({type = !db.nullable<!db.decimal<7, 2>>})=[@item::@i_current_price],@ssales_u_19::@i_manager_id({type = !db.nullable<i32>})=[@item::@i_manager_id],@ssales_u_20::@i_units({type = !db.nullable<!db.char<10>>})=[@item::@i_units],@ssales_u_21::@i_size({type = !db.nullable<!db.char<20>>})=[@item::@i_size],@ssales_u_22::@sum_1({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_1::@sum_1]] attributes {rows = 1241387446.4696212 : f64}
    %21 = dbq.aggregate %20 [@ssales_u_12::@c_last_name,@ssales_u_13::@c_first_name,@ssales_u_14::@s_store_name] computes : [@tmp_attr_u_2::@sum_2({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %24 = relalg.aggrfn sum @ssales_u_22::@sum_1 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %24 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 1241387446.4696212 : f64}
    %22 = dbq.join inner %18, %21  (%arg0: !tuples.tuple){
      %24 = tuples.getcol %arg0 @tmp_attr_u_2::@sum_2 : !db.nullable<!db.decimal<7, 2>>
      %25 = db.cast %24 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<!db.decimal<29, 23>>
      %26 = tuples.getcol %arg0 @map_u_10::@tmp_attr_u_4__notnullsel : !db.decimal<29, 23>
      %27 = db.compare gt %25 : !db.nullable<!db.decimal<29, 23>>, %26 : !db.decimal<29, 23>
      tuples.return %27 : !db.nullable<i1>
    }  strategy = nested_loop build = left attributes {rows = 310346861.6174053 : f64}
    %23 = dbq.sort %22 [(@ssales_u_12::@c_last_name,asc),(@ssales_u_13::@c_first_name,asc),(@ssales_u_14::@s_store_name,asc)] {rows = 310346861.6174053 : f64}
    dbq.result %23 [@ssales_u_12::@c_last_name,@ssales_u_13::@c_first_name,@ssales_u_14::@s_store_name,@tmp_attr_u_2::@sum_2] => ["c_last_name", "c_first_name", "s_store_name", "paid"] : !subop.local_table<[c_last_name$0 : !db.nullable<!db.char<30>>, c_first_name$0 : !db.nullable<!db.char<20>>, s_store_name$0 : !db.nullable<!db.string>, sum_2$0 : !db.nullable<!db.decimal<7, 2>>], ["c_last_name", "c_first_name", "s_store_name", "paid"]> {result_id = 0 : i32}
    return
  }
}

