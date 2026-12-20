module {
  dbq.table @catalog_sales {columns = {cs_ship_customer_sk = i32, cs_sold_date_sk = i32}}
  dbq.table @customer {columns = {c_current_addr_sk = i32, c_current_cdemo_sk = i32, c_customer_sk = i32}}
  dbq.table @customer_address {columns = {ca_address_sk = i32, ca_state = !db.nullable<!db.char<2>>}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = i32, cd_dep_college_count = !db.nullable<i32>, cd_dep_count = !db.nullable<i32>, cd_dep_employed_count = !db.nullable<i32>, cd_gender = !db.nullable<!db.char<1>>, cd_marital_status = !db.nullable<!db.char<1>>}}
  dbq.table @date_dim {columns = {d_date_sk = i32}}
  dbq.table @store_sales {columns = {ss_customer_sk = i32, ss_sold_date_sk = i32}}
  dbq.table @web_sales {columns = {ws_bill_customer_sk = i32, ws_sold_date_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["c_current_addr_sk not null", "c_current_cdemo_sk not null"], rows = 479003.90625 : f64, table_identifier = "customer", total_rows = 5.000000e+05 : f64} strategy = full columns: {c_current_addr_sk => @c::@c_current_addr_sk__notnull({type = i32}), c_current_cdemo_sk => @c::@c_current_cdemo_sk__notnull({type = i32}), c_customer_sk => @c::@c_customer_sk({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00001100000000000000635F63757272656E745F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001200000000000000635F63757272656E745F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.filter %0 (%arg0: !tuples.tuple){
      %26 = db.constant(true) : i1
      tuples.return %26 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 479003.90625 : f64}
    %2 = dbq.filter %1 (%arg0: !tuples.tuple){
      %26 = db.constant(true) : i1
      tuples.return %26 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 479003.90625 : f64}
    %3 = dbq.scan  {rows = 2.500000e+05 : f64, table_identifier = "customer_address", total_rows = 2.500000e+05 : f64} strategy = full columns: {ca_address_sk => @ca::@ca_address_sk({type = i32}), ca_state => @ca::@ca_state({type = !db.nullable<!db.char<2>>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %4 = dbq.scan  {rows = 1.920800e+06 : f64, table_identifier = "customer_demographics", total_rows = 1.920800e+06 : f64} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = i32}), cd_dep_college_count => @customer_demographics::@cd_dep_college_count({type = !db.nullable<i32>}), cd_dep_count => @customer_demographics::@cd_dep_count({type = !db.nullable<i32>}), cd_dep_employed_count => @customer_demographics::@cd_dep_employed_count({type = !db.nullable<i32>}), cd_gender => @customer_demographics::@cd_gender({type = !db.nullable<!db.char<1>>}), cd_marital_status => @customer_demographics::@cd_marital_status({type = !db.nullable<!db.char<1>>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.scan  {pushdown = ["d_year not null", "d_year == 1999", "d_year not null", "d_qoy not null", "d_qoy < 4", "d_qoy not null", "d_year not null", "d_qoy not null"], rows = 356.6845703125 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000800000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400CF070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F716F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F716F7900000100000000000000000001000200020200030001000000000000000300040004000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F716F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F716F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.scan  {pushdown = ["ss_customer_sk not null", "ss_sold_date_sk not null", "ss_customer_sk not null", "ss_sold_date_sk not null"], rows = 27113432.93359375 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk__notnull({type = i32}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000E0000000000000073735F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000073735F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.join inner %5, %6  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 132389.80924606323 : f64}
    %8 = dbq.join semi %2, %7  on [@c::@c_customer_sk] = [@store_sales::@ss_customer_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 126830.47155311331 : f64}
    %9 = dbq.join inner %8, %3  on [@c::@c_current_addr_sk__notnull] = [@ca::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 126830.47155311331 : f64}
    %10 = dbq.scan  {pushdown = ["ws_bill_customer_sk not null", "ws_sold_date_sk not null", "ws_bill_customer_sk not null", "ws_sold_date_sk not null"], rows = 0x415B74DF80000000 : f64, table_identifier = "web_sales", total_rows = 0x415B74DF80000000 : f64} strategy = full columns: {ws_bill_customer_sk => @web_sales::@ws_bill_customer_sk__notnull({type = i32}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF0000130000000000000077735F62696C6C5F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000077735F62696C6C5F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %11 = dbq.scan  {pushdown = ["d_year not null", "d_year == 1999", "d_year not null", "d_qoy not null", "d_qoy < 4", "d_qoy not null", "d_year not null", "d_qoy not null"], rows = 356.6845703125 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_1::@d_date_sk({type = i32})} datasource: "0000FEFF00000800000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400CF070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F716F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F716F7900000100000000000000000001000200020200030001000000000000000300040004000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F716F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F716F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %12 = dbq.join inner %11, %10  on [@date_dim_u_1::@d_date_sk] = [@web_sales::@ws_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 35144.365234375 : f64}
    %13 = dbq.scan  {pushdown = ["cs_ship_customer_sk not null", "cs_sold_date_sk not null", "cs_ship_customer_sk not null", "cs_sold_date_sk not null"], rows = 14274687.416992188 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_ship_customer_sk => @catalog_sales::@cs_ship_customer_sk__notnull({type = i32}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF0000130000000000000063735F736869705F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000063735F736869705F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %14 = dbq.scan  {pushdown = ["d_year not null", "d_year == 1999", "d_year not null", "d_qoy not null", "d_qoy < 4", "d_qoy not null", "d_year not null", "d_qoy not null"], rows = 356.6845703125 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_2::@d_date_sk({type = i32})} datasource: "0000FEFF00000800000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400CF070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F716F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F716F7900000100000000000000000001000200020200030001000000000000000300040004000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F716F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F716F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %15 = dbq.join inner %14, %13  on [@date_dim_u_2::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 69700.622153282166 : f64}
    %16 = dbq.join inner %9, %4  on [@c::@c_current_cdemo_sk__notnull] = [@customer_demographics::@cd_demo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 126830.47155311331 : f64}
    %17 = dbq.fence %16, %15 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %26 = relalg.markjoin @markjoin_u_1::@markattr({type = i1}) %arg0, %arg1 (%arg2: !tuples.tuple){
        tuples.return
      } {impl = "hash", leftHash = [#tuples.columnref<@c::@c_customer_sk>], nullsEqual = [0 : i8], rightHash = [#tuples.columnref<@catalog_sales::@cs_ship_customer_sk__notnull>], useHashJoin}
      tuples.return %26 : !tuples.tuplestream
    } attributes {rows = 126830.47155311331 : f64}
    %18 = dbq.fence %17, %12 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %26 = relalg.markjoin @markjoin::@markattr({type = i1}) %arg0, %arg1 (%arg2: !tuples.tuple){
        tuples.return
      } {impl = "hash", leftHash = [#tuples.columnref<@c::@c_customer_sk>], nullsEqual = [0 : i8], rightHash = [#tuples.columnref<@web_sales::@ws_bill_customer_sk__notnull>], useHashJoin}
      tuples.return %26 : !tuples.tuplestream
    } attributes {rows = 126830.47155311331 : f64}
    %19 = dbq.filter %18 (%arg0: !tuples.tuple){
      %26 = tuples.getcol %arg0 @markjoin::@markattr : i1
      %27 = tuples.getcol %arg0 @markjoin_u_1::@markattr : i1
      %28 = db.or %26, %27 : i1, i1
      tuples.return %28 : i1
    } attributes {evaluationCost = 4.000000e+00 : f64, rows = 126830.47155311331 : f64}
    %20 = dbq.map %19 computes : [@var_samp_u_5::@x2({type = !db.nullable<f64>}),@var_samp_u_4::@asDouble({type = !db.nullable<f64>})] (%arg0: !tuples.tuple){
      %26 = tuples.getcol %arg0 @customer_demographics::@cd_dep_count : !db.nullable<i32>
      %27 = db.cast %26 : !db.nullable<i32> -> !db.nullable<f64>
      %28 = db.mul %27 : !db.nullable<f64>, %27 : !db.nullable<f64>
      tuples.return %28, %27 : !db.nullable<f64>, !db.nullable<f64>
    } attributes {rows = 126830.47155311331 : f64}
    %21 = dbq.map %20 computes : [@var_samp_u_3::@x2({type = !db.nullable<f64>}),@var_samp_u_2::@asDouble({type = !db.nullable<f64>})] (%arg0: !tuples.tuple){
      %26 = tuples.getcol %arg0 @customer_demographics::@cd_dep_employed_count : !db.nullable<i32>
      %27 = db.cast %26 : !db.nullable<i32> -> !db.nullable<f64>
      %28 = db.mul %27 : !db.nullable<f64>, %27 : !db.nullable<f64>
      tuples.return %28, %27 : !db.nullable<f64>, !db.nullable<f64>
    } attributes {rows = 126830.47155311331 : f64}
    %22 = dbq.map %21 computes : [@var_samp_u_1::@x2({type = !db.nullable<f64>}),@var_samp::@asDouble({type = !db.nullable<f64>})] (%arg0: !tuples.tuple){
      %26 = tuples.getcol %arg0 @customer_demographics::@cd_dep_college_count : !db.nullable<i32>
      %27 = db.cast %26 : !db.nullable<i32> -> !db.nullable<f64>
      %28 = db.mul %27 : !db.nullable<f64>, %27 : !db.nullable<f64>
      tuples.return %28, %27 : !db.nullable<f64>, !db.nullable<f64>
    } attributes {rows = 126830.47155311331 : f64}
    %23 = dbq.aggregate %22 [@ca::@ca_state,@customer_demographics::@cd_gender,@customer_demographics::@cd_marital_status,@customer_demographics::@cd_dep_count,@customer_demographics::@cd_dep_employed_count,@customer_demographics::@cd_dep_college_count] computes : [@tmp_attr_u_9::@count_0({type = i64}),@tmp_attr_u_6::@sum_1({type = !db.nullable<i32>}),@tmp_attr_u_5::@min_2({type = !db.nullable<i32>}),@tmp_attr_u_3::@sum_5({type = !db.nullable<i32>}),@tmp_attr_u_8::@min_6({type = !db.nullable<i32>}),@tmp_attr_u_2::@sum_9({type = !db.nullable<i32>}),@tmp_attr_u_1::@min_10({type = !db.nullable<i32>}),@aggr_rw::@rw0({type = !db.nullable<f64>}),@aggr_rw::@rw1({type = !db.nullable<f64>}),@aggr_rw::@rw2({type = i64}),@aggr_rw::@rw3({type = !db.nullable<f64>}),@aggr_rw::@rw4({type = !db.nullable<f64>}),@aggr_rw::@rw5({type = i64}),@aggr_rw::@rw6({type = !db.nullable<f64>}),@aggr_rw::@rw7({type = !db.nullable<f64>}),@aggr_rw::@rw8({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %26 = db.constant(0 : i64) : f64
      %27 = db.constant(1 : i64) : f64
      %28 = relalg.count %arg0
      %29 = relalg.aggrfn sum @customer_demographics::@cd_dep_count %arg0 : !db.nullable<i32>
      %30 = relalg.aggrfn min @customer_demographics::@cd_dep_count %arg0 : !db.nullable<i32>
      %31 = relalg.aggrfn sum @var_samp_u_5::@x2 %arg0 : !db.nullable<f64>
      %32 = relalg.aggrfn sum @var_samp_u_4::@asDouble %arg0 : !db.nullable<f64>
      %33 = relalg.aggrfn count @var_samp_u_4::@asDouble %arg0 : i64
      %34 = db.mul %32 : !db.nullable<f64>, %32 : !db.nullable<f64>
      %35 = db.cast %33 : i64 -> f64
      %36 = db.sub %35 : f64, %27 : f64
      %37 = db.div %34 : !db.nullable<f64>, %35 : f64
      %38 = db.sub %31 : !db.nullable<f64>, %37 : !db.nullable<f64>
      %39 = db.compare eq %36 : f64, %26 : f64
      %40 = scf.if %39 -> (!db.nullable<f64>) {
        %68 = db.null : <f64>
        scf.yield %68 : !db.nullable<f64>
      } else {
        %68 = db.div %38 : !db.nullable<f64>, %36 : f64
        scf.yield %68 : !db.nullable<f64>
      }
      %41 = db.runtime_call "Sqrt"(%40) : (!db.nullable<f64>) -> !db.nullable<f64>
      %42 = relalg.aggrfn sum @customer_demographics::@cd_dep_employed_count %arg0 : !db.nullable<i32>
      %43 = relalg.aggrfn min @customer_demographics::@cd_dep_employed_count %arg0 : !db.nullable<i32>
      %44 = relalg.aggrfn sum @var_samp_u_3::@x2 %arg0 : !db.nullable<f64>
      %45 = relalg.aggrfn sum @var_samp_u_2::@asDouble %arg0 : !db.nullable<f64>
      %46 = relalg.aggrfn count @var_samp_u_2::@asDouble %arg0 : i64
      %47 = db.mul %45 : !db.nullable<f64>, %45 : !db.nullable<f64>
      %48 = db.cast %46 : i64 -> f64
      %49 = db.sub %48 : f64, %27 : f64
      %50 = db.div %47 : !db.nullable<f64>, %48 : f64
      %51 = db.sub %44 : !db.nullable<f64>, %50 : !db.nullable<f64>
      %52 = db.compare eq %49 : f64, %26 : f64
      %53 = scf.if %52 -> (!db.nullable<f64>) {
        %68 = db.null : <f64>
        scf.yield %68 : !db.nullable<f64>
      } else {
        %68 = db.div %51 : !db.nullable<f64>, %49 : f64
        scf.yield %68 : !db.nullable<f64>
      }
      %54 = db.runtime_call "Sqrt"(%53) : (!db.nullable<f64>) -> !db.nullable<f64>
      %55 = relalg.aggrfn sum @customer_demographics::@cd_dep_college_count %arg0 : !db.nullable<i32>
      %56 = relalg.aggrfn min @customer_demographics::@cd_dep_college_count %arg0 : !db.nullable<i32>
      %57 = relalg.aggrfn sum @var_samp_u_1::@x2 %arg0 : !db.nullable<f64>
      %58 = relalg.aggrfn sum @var_samp::@asDouble %arg0 : !db.nullable<f64>
      %59 = relalg.aggrfn count @var_samp::@asDouble %arg0 : i64
      %60 = db.mul %58 : !db.nullable<f64>, %58 : !db.nullable<f64>
      %61 = db.cast %59 : i64 -> f64
      %62 = db.sub %61 : f64, %27 : f64
      %63 = db.div %60 : !db.nullable<f64>, %61 : f64
      %64 = db.sub %57 : !db.nullable<f64>, %63 : !db.nullable<f64>
      %65 = db.compare eq %62 : f64, %26 : f64
      %66 = scf.if %65 -> (!db.nullable<f64>) {
        %68 = db.null : <f64>
        scf.yield %68 : !db.nullable<f64>
      } else {
        %68 = db.div %64 : !db.nullable<f64>, %62 : f64
        scf.yield %68 : !db.nullable<f64>
      }
      %67 = db.runtime_call "Sqrt"(%66) : (!db.nullable<f64>) -> !db.nullable<f64>
      tuples.return %28, %29, %30, %42, %43, %55, %56, %31, %32, %33, %44, %45, %46, %57, %58, %59 : i64, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<i32>, !db.nullable<f64>, !db.nullable<f64>, i64, !db.nullable<f64>, !db.nullable<f64>, i64, !db.nullable<f64>, !db.nullable<f64>, i64
    } strategy = hash attributes {rows = 126830.47155311331 : f64}
    %24 = dbq.map %23 computes : [@tmp_attr_u_4::@stddev_samp_3({type = !db.nullable<f64>}),@tmp_attr_u_7::@stddev_samp_7({type = !db.nullable<f64>}),@tmp_attr::@stddev_samp_11({type = !db.nullable<f64>})] (%arg0: !tuples.tuple){
      %26 = db.constant(0 : i64) : f64
      %27 = db.constant(1 : i64) : f64
      %28 = tuples.getcol %arg0 @aggr_rw::@rw0 : !db.nullable<f64>
      %29 = tuples.getcol %arg0 @aggr_rw::@rw6 : !db.nullable<f64>
      %30 = tuples.getcol %arg0 @aggr_rw::@rw4 : !db.nullable<f64>
      %31 = tuples.getcol %arg0 @aggr_rw::@rw2 : i64
      %32 = tuples.getcol %arg0 @aggr_rw::@rw1 : !db.nullable<f64>
      %33 = tuples.getcol %arg0 @aggr_rw::@rw7 : !db.nullable<f64>
      %34 = tuples.getcol %arg0 @aggr_rw::@rw5 : i64
      %35 = tuples.getcol %arg0 @aggr_rw::@rw8 : i64
      %36 = tuples.getcol %arg0 @aggr_rw::@rw3 : !db.nullable<f64>
      %37 = db.cast %31 : i64 -> f64
      %38 = db.sub %37 : f64, %27 : f64
      %39 = db.compare eq %38 : f64, %26 : f64
      %40 = db.mul %32 : !db.nullable<f64>, %32 : !db.nullable<f64>
      %41 = db.div %40 : !db.nullable<f64>, %37 : f64
      %42 = db.sub %28 : !db.nullable<f64>, %41 : !db.nullable<f64>
      %43 = scf.if %39 -> (!db.nullable<f64>) {
        %61 = db.null : <f64>
        scf.yield %61 : !db.nullable<f64>
      } else {
        %61 = db.div %42 : !db.nullable<f64>, %38 : f64
        scf.yield %61 : !db.nullable<f64>
      }
      %44 = db.runtime_call "Sqrt"(%43) : (!db.nullable<f64>) -> !db.nullable<f64>
      %45 = db.cast %34 : i64 -> f64
      %46 = db.sub %45 : f64, %27 : f64
      %47 = db.compare eq %46 : f64, %26 : f64
      %48 = db.mul %30 : !db.nullable<f64>, %30 : !db.nullable<f64>
      %49 = db.div %48 : !db.nullable<f64>, %45 : f64
      %50 = db.sub %36 : !db.nullable<f64>, %49 : !db.nullable<f64>
      %51 = scf.if %47 -> (!db.nullable<f64>) {
        %61 = db.null : <f64>
        scf.yield %61 : !db.nullable<f64>
      } else {
        %61 = db.div %50 : !db.nullable<f64>, %46 : f64
        scf.yield %61 : !db.nullable<f64>
      }
      %52 = db.runtime_call "Sqrt"(%51) : (!db.nullable<f64>) -> !db.nullable<f64>
      %53 = db.cast %35 : i64 -> f64
      %54 = db.sub %53 : f64, %27 : f64
      %55 = db.compare eq %54 : f64, %26 : f64
      %56 = db.mul %33 : !db.nullable<f64>, %33 : !db.nullable<f64>
      %57 = db.div %56 : !db.nullable<f64>, %53 : f64
      %58 = db.sub %29 : !db.nullable<f64>, %57 : !db.nullable<f64>
      %59 = scf.if %55 -> (!db.nullable<f64>) {
        %61 = db.null : <f64>
        scf.yield %61 : !db.nullable<f64>
      } else {
        %61 = db.div %58 : !db.nullable<f64>, %54 : f64
        scf.yield %61 : !db.nullable<f64>
      }
      %60 = db.runtime_call "Sqrt"(%59) : (!db.nullable<f64>) -> !db.nullable<f64>
      tuples.return %44, %52, %60 : !db.nullable<f64>, !db.nullable<f64>, !db.nullable<f64>
    } attributes {rows = 126830.47155311331 : f64}
    %25 = dbq.topk 100 %24 [(@ca::@ca_state,asc),(@customer_demographics::@cd_gender,asc),(@customer_demographics::@cd_marital_status,asc),(@customer_demographics::@cd_dep_count,asc),(@customer_demographics::@cd_dep_employed_count,asc),(@customer_demographics::@cd_dep_college_count,asc)] strategy = heap
    dbq.result %25 [@ca::@ca_state,@customer_demographics::@cd_gender,@customer_demographics::@cd_marital_status,@customer_demographics::@cd_dep_count,@tmp_attr_u_9::@count_0,@tmp_attr_u_6::@sum_1,@tmp_attr_u_5::@min_2,@tmp_attr_u_4::@stddev_samp_3,@customer_demographics::@cd_dep_employed_count,@tmp_attr_u_9::@count_0,@tmp_attr_u_3::@sum_5,@tmp_attr_u_8::@min_6,@tmp_attr_u_7::@stddev_samp_7,@customer_demographics::@cd_dep_college_count,@tmp_attr_u_9::@count_0,@tmp_attr_u_2::@sum_9,@tmp_attr_u_1::@min_10,@tmp_attr::@stddev_samp_11] => ["ca_state", "cd_gender", "cd_marital_status", "cd_dep_count", "cnt3", "sum", "min", "stddev_samp", "cd_dep_employed_count", "cnt3", "sum", "min", "stddev_samp", "cd_dep_college_count", "cnt3", "sum", "min", "stddev_samp"] : !subop.local_table<[ca_state$0 : !db.nullable<!db.char<2>>, cd_gender$0 : !db.nullable<!db.char<1>>, cd_marital_status$0 : !db.nullable<!db.char<1>>, cd_dep_count$0 : !db.nullable<i32>, count_0$0 : i64, sum_1$0 : !db.nullable<i32>, min_2$0 : !db.nullable<i32>, stddev_samp_3$0 : !db.nullable<f64>, cd_dep_employed_count$0 : !db.nullable<i32>, count_0$1 : i64, sum_5$0 : !db.nullable<i32>, min_6$0 : !db.nullable<i32>, stddev_samp_7$0 : !db.nullable<f64>, cd_dep_college_count$0 : !db.nullable<i32>, count_0$2 : i64, sum_9$0 : !db.nullable<i32>, min_10$0 : !db.nullable<i32>, stddev_samp_11$0 : !db.nullable<f64>], ["ca_state", "cd_gender", "cd_marital_status", "cd_dep_count", "cnt3", "sum", "min", "stddev_samp", "cd_dep_employed_count", "cnt3", "sum", "min", "stddev_samp", "cd_dep_college_count", "cnt3", "sum", "min", "stddev_samp"]> {result_id = 0 : i32}
    return
  }
}

