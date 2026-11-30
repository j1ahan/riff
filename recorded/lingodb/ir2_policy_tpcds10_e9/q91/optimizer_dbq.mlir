module {
  dbq.table @call_center {columns = {cc_call_center_id = !db.char<16>, cc_call_center_sk = i32, cc_manager = !db.nullable<!db.string>, cc_name = !db.nullable<!db.string>}}
  dbq.table @catalog_returns {columns = {cr_call_center_sk = i32, cr_net_loss = !db.nullable<!db.decimal<7, 2>>, cr_returned_date_sk = i32, cr_returning_customer_sk = i32}}
  dbq.table @customer {columns = {c_current_addr_sk = i32, c_current_cdemo_sk = i32, c_current_hdemo_sk = i32, c_customer_sk = i32}}
  dbq.table @customer_address {columns = {ca_address_sk = i32}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = i32, cd_education_status = !db.nullable<!db.char<20>>, cd_marital_status = !db.nullable<!db.char<1>>}}
  dbq.table @date_dim {columns = {d_date_sk = i32}}
  dbq.table @household_demographics {columns = {hd_buy_potential = !db.nullable<!db.char<15>>, hd_demo_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {rows = 2.400000e+01 : f64, table_identifier = "call_center", total_rows = 2.400000e+01 : f64} strategy = full columns: {cc_call_center_id => @call_center::@cc_call_center_id({type = !db.char<16>}), cc_call_center_sk => @call_center::@cc_call_center_sk({type = i32}), cc_manager => @call_center::@cc_manager({type = !db.nullable<!db.string>}), cc_name => @call_center::@cc_name({type = !db.nullable<!db.string>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["cr_call_center_sk not null", "cr_returned_date_sk not null", "cr_returning_customer_sk not null", "cr_call_center_sk not null", "cr_returned_date_sk not null", "cr_returning_customer_sk not null"], rows = 1403192.873046875 : f64, table_identifier = "catalog_returns", total_rows = 0x4135F80500000000 : f64} strategy = full columns: {cr_call_center_sk => @catalog_returns::@cr_call_center_sk__notnull({type = i32}), cr_net_loss => @catalog_returns::@cr_net_loss({type = !db.nullable<!db.decimal<7, 2>>}), cr_returned_date_sk => @catalog_returns::@cr_returned_date_sk__notnull({type = i32}), cr_returning_customer_sk => @catalog_returns::@cr_returning_customer_sk__notnull({type = i32})} datasource: "0000FEFF00000600000000000000FEFF0000110000000000000063725F63616C6C5F63656E7465725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000063725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000180000000000000063725F72657475726E696E675F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000110000000000000063725F63616C6C5F63656E7465725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000063725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000180000000000000063725F72657475726E696E675F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["d_year not null", "d_year == 2000", "d_year not null", "d_moy not null", "d_moy == 12", "d_moy not null", "d_year not null", "d_moy not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000800000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400D0070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F790000010000000000000000000100020000020003000100000000000000030004000C000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.join inner %2, %1  on [@date_dim::@d_date_sk] = [@catalog_returns::@cr_returned_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1370.3055400848389 : f64}
    %4 = dbq.scan  {pushdown = ["c_current_cdemo_sk not null", "c_current_hdemo_sk not null", "c_current_addr_sk not null", "c_current_cdemo_sk not null", "c_current_hdemo_sk not null", "c_current_addr_sk not null"], rows = 470703.125 : f64, table_identifier = "customer", total_rows = 5.000000e+05 : f64} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk__notnull({type = i32}), c_current_cdemo_sk => @customer::@c_current_cdemo_sk__notnull({type = i32}), c_current_hdemo_sk => @customer::@c_current_hdemo_sk__notnull({type = i32}), c_customer_sk => @customer::@c_customer_sk({type = i32})} datasource: "0000FEFF00000600000000000000FEFF00001200000000000000635F63757272656E745F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001200000000000000635F63757272656E745F6864656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001100000000000000635F63757272656E745F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001200000000000000635F63757272656E745F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001200000000000000635F63757272656E745F6864656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001100000000000000635F63757272656E745F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.join inner %3, %4  on [@catalog_returns::@cr_returning_customer_sk__notnull] = [@customer::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1290.0141998454928 : f64}
    %6 = dbq.scan  {rows = 1.920800e+06 : f64, table_identifier = "customer_demographics", total_rows = 1.920800e+06 : f64, virtual} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = i32}), cd_education_status => @customer_demographics::@cd_education_status({type = !db.nullable<!db.char<20>>}), cd_marital_status => @customer_demographics::@cd_marital_status({type = !db.nullable<!db.char<1>>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %7 = dbq.join inner %6, %5  on [@customer_demographics::@cd_demo_sk] = [@customer::@c_current_cdemo_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "customer_demographics.pk", nulls_equal = [0 : i8], rows = 76.846549014233445 : f64, table = "customer_demographics"}
    %8 = dbq.filter %7 (%arg0: !tuples.tuple){
      %17 = db.constant("Advanced Degree") : !db.string
      %18 = db.constant("W") : !db.char<1>
      %19 = db.constant("Unknown") : !db.string
      %20 = db.constant("M") : !db.char<1>
      %21 = tuples.getcol %arg0 @customer_demographics::@cd_marital_status : !db.nullable<!db.char<1>>
      %22 = db.compare eq %21 : !db.nullable<!db.char<1>>, %20 : !db.char<1>
      %23 = tuples.getcol %arg0 @customer_demographics::@cd_education_status : !db.nullable<!db.char<20>>
      %24 = db.cast %23 : !db.nullable<!db.char<20>> -> !db.nullable<!db.string>
      %25 = db.compare eq %24 : !db.nullable<!db.string>, %19 : !db.string
      %26 = db.and %22, %25 : !db.nullable<i1>, !db.nullable<i1>
      %27 = db.compare eq %21 : !db.nullable<!db.char<1>>, %18 : !db.char<1>
      %28 = db.compare eq %24 : !db.nullable<!db.string>, %17 : !db.string
      %29 = db.and %27, %28 : !db.nullable<i1>, !db.nullable<i1>
      %30 = db.or %26, %29 : !db.nullable<i1>, !db.nullable<i1>
      tuples.return %30 : !db.nullable<i1>
    } attributes {evaluationCost = 2.002000e+03 : f64, rows = 114422.65625 : f64, selectivity = 0.0595703125 : f64}
    %9 = dbq.scan  {pushdown = ["ca_gmt_offset not null", "ca_gmt_offset == -7", "ca_gmt_offset not null", "ca_gmt_offset not null"], rows = 24658.203125 : f64, table_identifier = "customer_address", total_rows = 2.500000e+05 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000D0000000000000063615F676D745F6F666673657400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D0000000000000063615F676D745F6F6666736574000001000000000000000000010002000002000300010000000000000003000400F9FFFFFFFFFFFFFF0400050000000000000000000500060000000000000000000600FFFFFEFF00000D0000000000000063615F676D745F6F666673657400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D0000000000000063615F676D745F6F666673657400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %10 = dbq.join inner %8, %9  on [@customer::@c_current_addr_sk__notnull] = [@customer_address::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7.5795912601929469 : f64}
    %11 = dbq.scan  {rows = 7.200000e+03 : f64, table_identifier = "household_demographics", total_rows = 7.200000e+03 : f64, virtual} strategy = full columns: {hd_buy_potential => @household_demographics::@hd_buy_potential({type = !db.nullable<!db.char<15>>}), hd_demo_sk => @household_demographics::@hd_demo_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %12 = dbq.join inner %11, %10  on [@household_demographics::@hd_demo_sk] = [@customer::@c_current_hdemo_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "household_demographics.pk", nulls_equal = [0 : i8], rows = 1.1769091898151158 : f64, table = "household_demographics"}
    %13 = dbq.filter %12 (%arg0: !tuples.tuple){
      %17 = db.constant("501-1000%") : !db.string
      %18 = tuples.getcol %arg0 @household_demographics::@hd_buy_potential : !db.nullable<!db.char<15>>
      %19 = db.cast %18 : !db.nullable<!db.char<15>> -> !db.nullable<!db.string>
      %20 = db.runtime_call "Like"(%19, %17) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      tuples.return %20 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1117.96875 : f64, selectivity = 0.1552734375 : f64}
    %14 = dbq.join inner %13, %0  on [@catalog_returns::@cr_call_center_sk__notnull] = [@call_center::@cc_call_center_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.1769091898151158 : f64}
    %15 = dbq.aggregate %14 [@call_center::@cc_call_center_id,@call_center::@cc_name,@call_center::@cc_manager,@customer_demographics::@cd_marital_status,@customer_demographics::@cd_education_status] computes : [@tmp_attr::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %17 = relalg.aggrfn sum @catalog_returns::@cr_net_loss %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %17 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 1.1769091898151158 : f64}
    %16 = dbq.sort %15 [(@tmp_attr::@sum_0,desc)] {rows = 1.1769091898151158 : f64}
    dbq.result %16 [@call_center::@cc_call_center_id,@call_center::@cc_name,@call_center::@cc_manager,@tmp_attr::@sum_0] => ["call_center", "call_center_name", "manager", "sum"] : !subop.local_table<[cc_call_center_id$0 : !db.char<16>, cc_name$0 : !db.nullable<!db.string>, cc_manager$0 : !db.nullable<!db.string>, sum_0$0 : !db.nullable<!db.decimal<7, 2>>], ["call_center", "call_center_name", "manager", "sum"]> {result_id = 0 : i32}
    return
  }
}

