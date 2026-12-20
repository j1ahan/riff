module {
  dbq.table @customer {columns = {c_customer_sk = i32, c_first_name = !db.nullable<!db.char<20>>, c_last_name = !db.nullable<!db.char<30>>}}
  dbq.table @date_dim {columns = {d_date_sk = i32}}
  dbq.table @household_demographics {columns = {hd_demo_sk = i32, hd_dep_count = !db.nullable<i32>, hd_vehicle_count = !db.nullable<i32>}}
  dbq.table @store {columns = {s_city = !db.nullable<!db.string>, s_store_sk = i32}}
  dbq.table @store_sales {columns = {ss_addr_sk = !db.nullable<i32>, ss_coupon_amt = !db.nullable<!db.decimal<7, 2>>, ss_customer_sk = i32, ss_hdemo_sk = i32, ss_net_profit = !db.nullable<!db.decimal<7, 2>>, ss_sold_date_sk = i32, ss_store_sk = i32, ss_ticket_number = i32}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_store_sk not null", "ss_hdemo_sk not null", "ss_sold_date_sk not null", "ss_store_sk not null", "ss_hdemo_sk not null", "ss_customer_sk not null", "ss_customer_sk not null"], rows = 26691543.416992188 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_addr_sk => @store_sales::@ss_addr_sk({type = !db.nullable<i32>}), ss_coupon_amt => @store_sales::@ss_coupon_amt({type = !db.nullable<!db.decimal<7, 2>>}), ss_customer_sk => @store_sales::@ss_customer_sk__notnull({type = i32}), ss_hdemo_sk => @store_sales::@ss_hdemo_sk__notnull({type = i32}), ss_net_profit => @store_sales::@ss_net_profit({type = !db.nullable<!db.decimal<7, 2>>}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32}), ss_store_sk => @store_sales::@ss_store_sk__notnull({type = i32}), ss_ticket_number => @store_sales::@ss_ticket_number({type = i32})} datasource: "0000FEFF00000800000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F6864656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F6864656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000073735F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000073735F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["d_dow not null", "d_dow == 1", "d_dow not null", "d_year not null", "d_year >= 1999", "d_year <= 2001", "d_year not null", "d_dow not null", "d_year not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000900000000000000FEFF00000500000000000000645F646F7700000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F646F7700000100000000000000000001000200000200030001000000000000000300040001000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F646F7700000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000502000300010000000000000003000400CF070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000302000300010000000000000003000400D1070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F646F7700000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["s_number_employees not null", "s_number_employees >= 200", "s_number_employees <= 295", "s_number_employees not null", "s_number_employees not null"], rows = 9.400000e+01 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_city => @store::@s_city({type = !db.nullable<!db.string>}), s_store_sk => @store::@s_store_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00001200000000000000735F6E756D6265725F656D706C6F7965657300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001200000000000000735F6E756D6265725F656D706C6F79656573000001000000000000000000010002000502000300010000000000000003000400C8000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001200000000000000735F6E756D6265725F656D706C6F7965657300000100000000000000000001000200030200030001000000000000000300040027010000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001200000000000000735F6E756D6265725F656D706C6F7965657300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001200000000000000735F6E756D6265725F656D706C6F7965657300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.join inner %1, %0  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 26065.960368156433 : f64}
    %4 = dbq.scan  {rows = 7.200000e+03 : f64, table_identifier = "household_demographics", total_rows = 7.200000e+03 : f64} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = i32}), hd_dep_count => @household_demographics::@hd_dep_count({type = !db.nullable<i32>}), hd_vehicle_count => @household_demographics::@hd_vehicle_count({type = !db.nullable<i32>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.filter %4 (%arg0: !tuples.tuple){
      %14 = db.constant(3 : i32) : i32
      %15 = db.constant(9 : i32) : i32
      %16 = tuples.getcol %arg0 @household_demographics::@hd_dep_count : !db.nullable<i32>
      %17 = db.compare eq %16 : !db.nullable<i32>, %15 : i32
      %18 = tuples.getcol %arg0 @household_demographics::@hd_vehicle_count : !db.nullable<i32>
      %19 = db.compare gt %18 : !db.nullable<i32>, %14 : i32
      %20 = db.or %17, %19 : !db.nullable<i1>, !db.nullable<i1>
      tuples.return %20 : !db.nullable<i1>
    } attributes {evaluationCost = 6.000000e+00 : f64, rows = 1849.21875 : f64, selectivity = 0.2568359375 : f64}
    %6 = dbq.join inner %5, %3  on [@household_demographics::@hd_demo_sk] = [@store_sales::@ss_hdemo_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6694.6753679933026 : f64}
    %7 = dbq.join inner %2, %6  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6169.6027901114749 : f64}
    %8 = dbq.aggregate %7 [@store_sales::@ss_ticket_number,@store_sales::@ss_customer_sk__notnull,@store_sales::@ss_addr_sk,@store::@s_city] computes : [@tmp_attr_u_1::@sum_0({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr::@sum_1({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %14 = relalg.aggrfn sum @store_sales::@ss_coupon_amt %arg0 : !db.nullable<!db.decimal<7, 2>>
      %15 = relalg.aggrfn sum @store_sales::@ss_net_profit %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %14, %15 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 6169.6027901114749 : f64}
    %9 = dbq.scan  {rows = 5.000000e+05 : f64, table_identifier = "customer", total_rows = 5.000000e+05 : f64, virtual} strategy = full columns: {c_customer_sk => @customer::@c_customer_sk({type = i32}), c_first_name => @customer::@c_first_name({type = !db.nullable<!db.char<20>>}), c_last_name => @customer::@c_last_name({type = !db.nullable<!db.char<30>>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %10 = dbq.join inner %9, %8  on [@customer::@c_customer_sk] = [@store_sales::@ss_customer_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "customer.pk", nulls_equal = [0 : i8], rows = 6169.6027901114749 : f64, table = "customer"}
    %11 = dbq.map %10 computes : [@tmp_attr_u_2::@substr_3({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %14 = db.constant(30 : i32) : i32
      %15 = db.constant(1 : i32) : i32
      %16 = tuples.getcol %arg0 @store::@s_city : !db.nullable<!db.string>
      %17 = db.runtime_call "Substring"(%16, %15, %14) : (!db.nullable<!db.string>, i32, i32) -> !db.nullable<!db.string>
      tuples.return %17 : !db.nullable<!db.string>
    } attributes {rows = 6169.6027901114749 : f64}
    %12 = dbq.map %11 computes : [@tmp_attr_u_3::@substr_4({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %14 = db.constant(30 : i32) : i32
      %15 = db.constant(1 : i32) : i32
      %16 = tuples.getcol %arg0 @store::@s_city : !db.nullable<!db.string>
      %17 = db.runtime_call "Substring"(%16, %15, %14) : (!db.nullable<!db.string>, i32, i32) -> !db.nullable<!db.string>
      tuples.return %17 : !db.nullable<!db.string>
    } attributes {rows = 6169.6027901114749 : f64}
    %13 = dbq.topk 100 %12 [(@customer::@c_last_name,asc),(@customer::@c_first_name,asc),(@tmp_attr_u_3::@substr_4,asc),(@tmp_attr::@sum_1,asc)] strategy = heap
    dbq.result %13 [@customer::@c_last_name,@customer::@c_first_name,@tmp_attr_u_2::@substr_3,@store_sales::@ss_ticket_number,@tmp_attr_u_1::@sum_0,@tmp_attr::@sum_1] => ["c_last_name", "c_first_name", "substr", "ss_ticket_number", "amt", "profit"] : !subop.local_table<[c_last_name$0 : !db.nullable<!db.char<30>>, c_first_name$0 : !db.nullable<!db.char<20>>, substr_3$0 : !db.nullable<!db.string>, ss_ticket_number$0 : i32, sum_0$0 : !db.nullable<!db.decimal<7, 2>>, sum_1$0 : !db.nullable<!db.decimal<7, 2>>], ["c_last_name", "c_first_name", "substr", "ss_ticket_number", "amt", "profit"]> {result_id = 0 : i32}
    return
  }
}

