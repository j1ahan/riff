module {
  dbq.table @catalog_sales {columns = {cs_ext_list_price = !db.nullable<!db.decimal<7, 2>>, cs_net_paid_inc_ship = !db.nullable<!db.decimal<7, 2>>, cs_quantity = !db.nullable<i32>, cs_ship_mode_sk = i32, cs_sold_date_sk = i32, cs_sold_time_sk = i32, cs_warehouse_sk = i32}}
  dbq.table @date_dim {columns = {d_date_sk = i32, d_moy = !db.nullable<i32>, d_year = i32}}
  dbq.table @ship_mode {columns = {sm_ship_mode_sk = i32}}
  dbq.table @time_dim {columns = {t_time_sk = i32}}
  dbq.table @warehouse {columns = {w_city = !db.nullable<!db.string>, w_country = !db.nullable<!db.string>, w_county = !db.nullable<!db.string>, w_state = !db.nullable<!db.char<2>>, w_warehouse_name = !db.nullable<!db.string>, w_warehouse_sk = i32, w_warehouse_sq_ft = !db.nullable<i32>}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, ws_net_paid_inc_tax = !db.nullable<!db.decimal<7, 2>>, ws_quantity = !db.nullable<i32>, ws_ship_mode_sk = i32, ws_sold_date_sk = i32, ws_sold_time_sk = i32, ws_warehouse_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["ws_warehouse_sk not null", "ws_sold_date_sk not null", "ws_sold_time_sk not null", "ws_ship_mode_sk not null", "ws_warehouse_sk not null", "ws_sold_date_sk not null", "ws_sold_time_sk not null", "ws_ship_mode_sk not null"], rows = 7190537.126953125 : f64, table_identifier = "web_sales", total_rows = 0x415B74DF80000000 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ws_net_paid_inc_tax => @web_sales::@ws_net_paid_inc_tax({type = !db.nullable<!db.decimal<7, 2>>}), ws_quantity => @web_sales::@ws_quantity({type = !db.nullable<i32>}), ws_ship_mode_sk => @web_sales::@ws_ship_mode_sk__notnull({type = i32}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk__notnull({type = i32}), ws_sold_time_sk => @web_sales::@ws_sold_time_sk__notnull({type = i32}), ws_warehouse_sk => @web_sales::@ws_warehouse_sk__notnull({type = i32})} datasource: "0000FEFF00000800000000000000FEFF00000F0000000000000077735F77617265686F7573655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736F6C645F74696D655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736869705F6D6F64655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F77617265686F7573655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736F6C645F74696D655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736869705F6D6F64655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {rows = 1.000000e+01 : f64, table_identifier = "warehouse", total_rows = 1.000000e+01 : f64} strategy = full columns: {w_city => @warehouse::@w_city({type = !db.nullable<!db.string>}), w_country => @warehouse::@w_country({type = !db.nullable<!db.string>}), w_county => @warehouse::@w_county({type = !db.nullable<!db.string>}), w_state => @warehouse::@w_state({type = !db.nullable<!db.char<2>>}), w_warehouse_name => @warehouse::@w_warehouse_name({type = !db.nullable<!db.string>}), w_warehouse_sk => @warehouse::@w_warehouse_sk({type = i32}), w_warehouse_sq_ft => @warehouse::@w_warehouse_sq_ft({type = !db.nullable<i32>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.scan  {pushdown = ["d_year not null", "d_year == 2002", "d_year not null", "d_year not null"], rows = 428.021484375 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32}), d_moy => @date_dim::@d_moy({type = !db.nullable<i32>}), d_year => @date_dim::@d_year__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400D2070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.scan  {pushdown = ["sm_carrier not null", "sm_carrier in ('DHL', 'TBS')"], rows = 2.000000e+00 : f64, table_identifier = "ship_mode", total_rows = 2.000000e+01 : f64} strategy = full columns: {sm_ship_mode_sk => @ship_mode::@sm_ship_mode_sk({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000A00000000000000736D5F6361727269657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000736D5F636172726965720000010000000000000000000100020007020003000100000000000000030004000000000000000000040005000000000000000000050006000200000000000000030000000000000044484C03000000000000005442530600FFFF0000FFFF0000"
    %4 = dbq.join inner %2, %0  on [@date_dim::@d_date_sk] = [@web_sales::@ws_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 42132.053478240967 : f64}
    %5 = dbq.join inner %3, %4  on [@ship_mode::@sm_ship_mode_sk] = [@web_sales::@ws_ship_mode_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4213.2053478240969 : f64}
    %6 = dbq.scan  {pushdown = ["t_time not null", "t_time >= 51277", "t_time <= 80077", "t_time not null", "t_time not null"], rows = 29278.125 : f64, table_identifier = "time_dim", total_rows = 8.640000e+04 : f64} strategy = full columns: {t_time_sk => @time_dim::@t_time_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000745F74696D6500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000745F74696D650000010000000000000000000100020005020003000100000000000000030004004DC80000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000745F74696D65000001000000000000000000010002000302000300010000000000000003000400CD380100000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000745F74696D6500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000745F74696D6500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.join inner %5, %6  on [@web_sales::@ws_sold_time_sk__notnull] = [@time_dim::@t_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1427.7170465771108 : f64}
    %8 = dbq.join inner %1, %7  on [@warehouse::@w_warehouse_sk] = [@web_sales::@ws_warehouse_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1427.7170465771108 : f64}
    %9 = dbq.map %8 computes : [@aggMap::@tmp_attr_u_24({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_25({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_26({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_27({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_28({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_29({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_30({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_31({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_32({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_33({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_34({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_35({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_36({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_37({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_38({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_39({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_40({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_41({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_42({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_43({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_44({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_45({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_46({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap::@tmp_attr_u_47({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuple){
      %30 = db.constant("0.00") : !db.decimal<26, 2>
      %31 = db.constant(12 : i32) : i32
      %32 = db.constant(11 : i32) : i32
      %33 = db.constant(10 : i32) : i32
      %34 = db.constant(9 : i32) : i32
      %35 = db.constant(8 : i32) : i32
      %36 = db.constant(7 : i32) : i32
      %37 = db.constant(6 : i32) : i32
      %38 = db.constant(5 : i32) : i32
      %39 = db.constant(4 : i32) : i32
      %40 = db.constant(3 : i32) : i32
      %41 = db.constant(2 : i32) : i32
      %42 = db.constant(1 : i32) : i32
      %43 = tuples.getcol %arg0 @date_dim::@d_moy : !db.nullable<i32>
      %44 = db.compare eq %43 : !db.nullable<i32>, %42 : i32
      %45 = db.derive_truth %44 : !db.nullable<i1>
      %46 = scf.if %45 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %47 = db.compare eq %43 : !db.nullable<i32>, %41 : i32
      %48 = db.derive_truth %47 : !db.nullable<i1>
      %49 = scf.if %48 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %50 = db.compare eq %43 : !db.nullable<i32>, %40 : i32
      %51 = db.derive_truth %50 : !db.nullable<i1>
      %52 = scf.if %51 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %53 = db.compare eq %43 : !db.nullable<i32>, %39 : i32
      %54 = db.derive_truth %53 : !db.nullable<i1>
      %55 = scf.if %54 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %56 = db.compare eq %43 : !db.nullable<i32>, %38 : i32
      %57 = db.derive_truth %56 : !db.nullable<i1>
      %58 = scf.if %57 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %59 = db.compare eq %43 : !db.nullable<i32>, %37 : i32
      %60 = db.derive_truth %59 : !db.nullable<i1>
      %61 = scf.if %60 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %62 = db.compare eq %43 : !db.nullable<i32>, %36 : i32
      %63 = db.derive_truth %62 : !db.nullable<i1>
      %64 = scf.if %63 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %65 = db.compare eq %43 : !db.nullable<i32>, %35 : i32
      %66 = db.derive_truth %65 : !db.nullable<i1>
      %67 = scf.if %66 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %68 = db.compare eq %43 : !db.nullable<i32>, %34 : i32
      %69 = db.derive_truth %68 : !db.nullable<i1>
      %70 = scf.if %69 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %71 = db.compare eq %43 : !db.nullable<i32>, %33 : i32
      %72 = db.derive_truth %71 : !db.nullable<i1>
      %73 = scf.if %72 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %74 = db.compare eq %43 : !db.nullable<i32>, %32 : i32
      %75 = db.derive_truth %74 : !db.nullable<i1>
      %76 = scf.if %75 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %77 = db.compare eq %43 : !db.nullable<i32>, %31 : i32
      %78 = db.derive_truth %77 : !db.nullable<i1>
      %79 = scf.if %78 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_ext_sales_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %80 = scf.if %45 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_net_paid_inc_tax : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %81 = scf.if %48 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_net_paid_inc_tax : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %82 = scf.if %51 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_net_paid_inc_tax : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %83 = scf.if %54 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_net_paid_inc_tax : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %84 = scf.if %57 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_net_paid_inc_tax : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %85 = scf.if %60 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_net_paid_inc_tax : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %86 = scf.if %63 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_net_paid_inc_tax : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %87 = scf.if %66 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_net_paid_inc_tax : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %88 = scf.if %69 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_net_paid_inc_tax : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %89 = scf.if %72 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_net_paid_inc_tax : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %90 = scf.if %75 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_net_paid_inc_tax : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %91 = scf.if %78 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @web_sales::@ws_net_paid_inc_tax : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @web_sales::@ws_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      tuples.return %46, %49, %52, %55, %58, %61, %64, %67, %70, %73, %76, %79, %80, %81, %82, %83, %84, %85, %86, %87, %88, %89, %90, %91 : !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>
    } attributes {rows = 1427.7170465771108 : f64}
    %10 = dbq.aggregate %9 [@warehouse::@w_warehouse_name,@warehouse::@w_warehouse_sq_ft,@warehouse::@w_city,@warehouse::@w_county,@warehouse::@w_state,@warehouse::@w_country,@date_dim::@d_year__notnull] computes : [@tmp_attr_u_8::@sum_1({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_9::@sum_2({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_12::@sum_3({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_17::@sum_4({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_13::@sum_5({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_14::@sum_6({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_11::@sum_7({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_15::@sum_8({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_18::@sum_9({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_7::@sum_10({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_22::@sum_11({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_21::@sum_12({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_23::@sum_13({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_5::@sum_14({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_4::@sum_15({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_3::@sum_16({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_16::@sum_17({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_6::@sum_18({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_2::@sum_19({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_20::@sum_20({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_10::@sum_21({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_19::@sum_22({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_1::@sum_23({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr::@sum_24({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %30 = relalg.aggrfn sum @aggMap::@tmp_attr_u_24 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %31 = relalg.aggrfn sum @aggMap::@tmp_attr_u_25 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %32 = relalg.aggrfn sum @aggMap::@tmp_attr_u_26 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %33 = relalg.aggrfn sum @aggMap::@tmp_attr_u_27 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %34 = relalg.aggrfn sum @aggMap::@tmp_attr_u_28 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %35 = relalg.aggrfn sum @aggMap::@tmp_attr_u_29 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %36 = relalg.aggrfn sum @aggMap::@tmp_attr_u_30 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %37 = relalg.aggrfn sum @aggMap::@tmp_attr_u_31 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %38 = relalg.aggrfn sum @aggMap::@tmp_attr_u_32 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %39 = relalg.aggrfn sum @aggMap::@tmp_attr_u_33 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %40 = relalg.aggrfn sum @aggMap::@tmp_attr_u_34 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %41 = relalg.aggrfn sum @aggMap::@tmp_attr_u_35 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %42 = relalg.aggrfn sum @aggMap::@tmp_attr_u_36 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %43 = relalg.aggrfn sum @aggMap::@tmp_attr_u_37 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %44 = relalg.aggrfn sum @aggMap::@tmp_attr_u_38 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %45 = relalg.aggrfn sum @aggMap::@tmp_attr_u_39 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %46 = relalg.aggrfn sum @aggMap::@tmp_attr_u_40 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %47 = relalg.aggrfn sum @aggMap::@tmp_attr_u_41 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %48 = relalg.aggrfn sum @aggMap::@tmp_attr_u_42 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %49 = relalg.aggrfn sum @aggMap::@tmp_attr_u_43 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %50 = relalg.aggrfn sum @aggMap::@tmp_attr_u_44 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %51 = relalg.aggrfn sum @aggMap::@tmp_attr_u_45 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %52 = relalg.aggrfn sum @aggMap::@tmp_attr_u_46 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %53 = relalg.aggrfn sum @aggMap::@tmp_attr_u_47 %arg0 : !db.nullable<!db.decimal<26, 2>>
      tuples.return %30, %31, %32, %33, %34, %35, %36, %37, %38, %39, %40, %41, %42, %43, %44, %45, %46, %47, %48, %49, %50, %51, %52, %53 : !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>
    } strategy = hash attributes {rows = 1427.7170465771108 : f64}
    %11 = dbq.map %10 computes : [@map_u_3::@tmp_attr_u_48({type = !db.string})] (%arg0: !tuples.tuple){
      %30 = db.constant("DHL") : !db.string
      %31 = db.constant(",") : !db.string
      %32 = db.constant("TBS") : !db.string
      %33 = db.runtime_call "Concatenate"(%31, %32) : (!db.string, !db.string) -> !db.string
      %34 = db.runtime_call "Concatenate"(%30, %33) : (!db.string, !db.string) -> !db.string
      tuples.return %34 : !db.string
    } attributes {rows = 1427.7170465771108 : f64}
    %12 = dbq.scan  {pushdown = ["cs_warehouse_sk not null", "cs_sold_date_sk not null", "cs_sold_time_sk not null", "cs_ship_mode_sk not null", "cs_warehouse_sk not null", "cs_sold_date_sk not null", "cs_sold_time_sk not null", "cs_ship_mode_sk not null"], rows = 14218432.491210938 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_ext_list_price => @catalog_sales::@cs_ext_list_price({type = !db.nullable<!db.decimal<7, 2>>}), cs_net_paid_inc_ship => @catalog_sales::@cs_net_paid_inc_ship({type = !db.nullable<!db.decimal<7, 2>>}), cs_quantity => @catalog_sales::@cs_quantity({type = !db.nullable<i32>}), cs_ship_mode_sk => @catalog_sales::@cs_ship_mode_sk__notnull({type = i32}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk__notnull({type = i32}), cs_sold_time_sk => @catalog_sales::@cs_sold_time_sk__notnull({type = i32}), cs_warehouse_sk => @catalog_sales::@cs_warehouse_sk__notnull({type = i32})} datasource: "0000FEFF00000800000000000000FEFF00000F0000000000000063735F77617265686F7573655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F74696D655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736869705F6D6F64655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F77617265686F7573655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F74696D655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736869705F6D6F64655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %13 = dbq.scan  {rows = 1.000000e+01 : f64, table_identifier = "warehouse", total_rows = 1.000000e+01 : f64} strategy = full columns: {w_city => @warehouse_u_1::@w_city({type = !db.nullable<!db.string>}), w_country => @warehouse_u_1::@w_country({type = !db.nullable<!db.string>}), w_county => @warehouse_u_1::@w_county({type = !db.nullable<!db.string>}), w_state => @warehouse_u_1::@w_state({type = !db.nullable<!db.char<2>>}), w_warehouse_name => @warehouse_u_1::@w_warehouse_name({type = !db.nullable<!db.string>}), w_warehouse_sk => @warehouse_u_1::@w_warehouse_sk({type = i32}), w_warehouse_sq_ft => @warehouse_u_1::@w_warehouse_sq_ft({type = !db.nullable<i32>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %14 = dbq.scan  {pushdown = ["d_year not null", "d_year == 2002", "d_year not null", "d_year not null"], rows = 428.021484375 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_1::@d_date_sk({type = i32}), d_moy => @date_dim_u_1::@d_moy({type = !db.nullable<i32>}), d_year => @date_dim_u_1::@d_year__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400D2070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %15 = dbq.scan  {pushdown = ["sm_carrier not null", "sm_carrier in ('DHL', 'TBS')"], rows = 2.000000e+00 : f64, table_identifier = "ship_mode", total_rows = 2.000000e+01 : f64} strategy = full columns: {sm_ship_mode_sk => @ship_mode_u_1::@sm_ship_mode_sk({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000A00000000000000736D5F6361727269657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000736D5F636172726965720000010000000000000000000100020007020003000100000000000000030004000000000000000000040005000000000000000000050006000200000000000000030000000000000044484C03000000000000005442530600FFFF0000FFFF0000"
    %16 = dbq.join inner %14, %12  on [@date_dim_u_1::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 83311.127878189087 : f64}
    %17 = dbq.join inner %15, %16  on [@ship_mode_u_1::@sm_ship_mode_sk] = [@catalog_sales::@cs_ship_mode_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8331.1127878189091 : f64}
    %18 = dbq.scan  {pushdown = ["t_time not null", "t_time >= 51277", "t_time <= 80077", "t_time not null", "t_time not null"], rows = 29278.125 : f64, table_identifier = "time_dim", total_rows = 8.640000e+04 : f64} strategy = full columns: {t_time_sk => @time_dim_u_1::@t_time_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000745F74696D6500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000745F74696D650000010000000000000000000100020005020003000100000000000000030004004DC80000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000745F74696D65000001000000000000000000010002000302000300010000000000000003000400CD380100000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000745F74696D6500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000745F74696D6500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %19 = dbq.join inner %17, %18  on [@catalog_sales::@cs_sold_time_sk__notnull] = [@time_dim_u_1::@t_time_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2823.1407591534776 : f64}
    %20 = dbq.join inner %13, %19  on [@warehouse_u_1::@w_warehouse_sk] = [@catalog_sales::@cs_warehouse_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2823.1407591534776 : f64}
    %21 = dbq.map %20 computes : [@aggMap_u_1::@tmp_attr_u_73({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_74({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_75({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_76({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_77({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_78({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_79({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_80({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_81({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_82({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_83({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_84({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_85({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_86({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_87({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_88({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_89({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_90({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_91({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_92({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_93({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_94({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_95({type = !db.nullable<!db.decimal<26, 2>>}),@aggMap_u_1::@tmp_attr_u_96({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuple){
      %30 = db.constant("0.00") : !db.decimal<26, 2>
      %31 = db.constant(12 : i32) : i32
      %32 = db.constant(11 : i32) : i32
      %33 = db.constant(10 : i32) : i32
      %34 = db.constant(9 : i32) : i32
      %35 = db.constant(8 : i32) : i32
      %36 = db.constant(7 : i32) : i32
      %37 = db.constant(6 : i32) : i32
      %38 = db.constant(5 : i32) : i32
      %39 = db.constant(4 : i32) : i32
      %40 = db.constant(3 : i32) : i32
      %41 = db.constant(2 : i32) : i32
      %42 = db.constant(1 : i32) : i32
      %43 = tuples.getcol %arg0 @date_dim_u_1::@d_moy : !db.nullable<i32>
      %44 = db.compare eq %43 : !db.nullable<i32>, %42 : i32
      %45 = db.derive_truth %44 : !db.nullable<i1>
      %46 = scf.if %45 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_ext_list_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %47 = db.compare eq %43 : !db.nullable<i32>, %41 : i32
      %48 = db.derive_truth %47 : !db.nullable<i1>
      %49 = scf.if %48 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_ext_list_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %50 = db.compare eq %43 : !db.nullable<i32>, %40 : i32
      %51 = db.derive_truth %50 : !db.nullable<i1>
      %52 = scf.if %51 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_ext_list_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %53 = db.compare eq %43 : !db.nullable<i32>, %39 : i32
      %54 = db.derive_truth %53 : !db.nullable<i1>
      %55 = scf.if %54 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_ext_list_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %56 = db.compare eq %43 : !db.nullable<i32>, %38 : i32
      %57 = db.derive_truth %56 : !db.nullable<i1>
      %58 = scf.if %57 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_ext_list_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %59 = db.compare eq %43 : !db.nullable<i32>, %37 : i32
      %60 = db.derive_truth %59 : !db.nullable<i1>
      %61 = scf.if %60 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_ext_list_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %62 = db.compare eq %43 : !db.nullable<i32>, %36 : i32
      %63 = db.derive_truth %62 : !db.nullable<i1>
      %64 = scf.if %63 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_ext_list_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %65 = db.compare eq %43 : !db.nullable<i32>, %35 : i32
      %66 = db.derive_truth %65 : !db.nullable<i1>
      %67 = scf.if %66 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_ext_list_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %68 = db.compare eq %43 : !db.nullable<i32>, %34 : i32
      %69 = db.derive_truth %68 : !db.nullable<i1>
      %70 = scf.if %69 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_ext_list_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %71 = db.compare eq %43 : !db.nullable<i32>, %33 : i32
      %72 = db.derive_truth %71 : !db.nullable<i1>
      %73 = scf.if %72 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_ext_list_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %74 = db.compare eq %43 : !db.nullable<i32>, %32 : i32
      %75 = db.derive_truth %74 : !db.nullable<i1>
      %76 = scf.if %75 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_ext_list_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %77 = db.compare eq %43 : !db.nullable<i32>, %31 : i32
      %78 = db.derive_truth %77 : !db.nullable<i1>
      %79 = scf.if %78 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_ext_list_price : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %80 = scf.if %45 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_net_paid_inc_ship : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %81 = scf.if %48 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_net_paid_inc_ship : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %82 = scf.if %51 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_net_paid_inc_ship : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %83 = scf.if %54 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_net_paid_inc_ship : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %84 = scf.if %57 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_net_paid_inc_ship : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %85 = scf.if %60 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_net_paid_inc_ship : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %86 = scf.if %63 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_net_paid_inc_ship : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %87 = scf.if %66 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_net_paid_inc_ship : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %88 = scf.if %69 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_net_paid_inc_ship : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %89 = scf.if %72 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_net_paid_inc_ship : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %90 = scf.if %75 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_net_paid_inc_ship : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      %91 = scf.if %78 -> (!db.nullable<!db.decimal<26, 2>>) {
        %92 = tuples.getcol %arg0 @catalog_sales::@cs_net_paid_inc_ship : !db.nullable<!db.decimal<7, 2>>
        %93 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
        %94 = db.cast %93 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
        %95 = db.mul %92 : !db.nullable<!db.decimal<7, 2>>, %94 : !db.nullable<!db.decimal<19, 0>>
        scf.yield %95 : !db.nullable<!db.decimal<26, 2>>
      } else {
        %92 = db.as_nullable %30 : !db.decimal<26, 2> -> <!db.decimal<26, 2>>
        scf.yield %92 : !db.nullable<!db.decimal<26, 2>>
      }
      tuples.return %46, %49, %52, %55, %58, %61, %64, %67, %70, %73, %76, %79, %80, %81, %82, %83, %84, %85, %86, %87, %88, %89, %90, %91 : !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>
    } attributes {rows = 2823.1407591534776 : f64}
    %22 = dbq.aggregate %21 [@warehouse_u_1::@w_warehouse_name,@warehouse_u_1::@w_warehouse_sq_ft,@warehouse_u_1::@w_city,@warehouse_u_1::@w_county,@warehouse_u_1::@w_state,@warehouse_u_1::@w_country,@date_dim_u_1::@d_year__notnull] computes : [@tmp_attr_u_55::@sum_26({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_57::@sum_27({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_62::@sum_28({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_60::@sum_29({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_63::@sum_30({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_71::@sum_31({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_65::@sum_32({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_66::@sum_33({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_69::@sum_34({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_58::@sum_35({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_72::@sum_36({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_59::@sum_37({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_67::@sum_38({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_68::@sum_39({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_53::@sum_40({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_70::@sum_41({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_54::@sum_42({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_64::@sum_43({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_52::@sum_44({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_51::@sum_45({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_50::@sum_46({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_49::@sum_47({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_56::@sum_48({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_61::@sum_49({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %30 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_73 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %31 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_74 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %32 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_75 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %33 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_76 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %34 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_77 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %35 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_78 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %36 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_79 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %37 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_80 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %38 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_81 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %39 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_82 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %40 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_83 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %41 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_84 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %42 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_85 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %43 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_86 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %44 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_87 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %45 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_88 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %46 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_89 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %47 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_90 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %48 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_91 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %49 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_92 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %50 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_93 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %51 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_94 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %52 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_95 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %53 = relalg.aggrfn sum @aggMap_u_1::@tmp_attr_u_96 %arg0 : !db.nullable<!db.decimal<26, 2>>
      tuples.return %30, %31, %32, %33, %34, %35, %36, %37, %38, %39, %40, %41, %42, %43, %44, %45, %46, %47, %48, %49, %50, %51, %52, %53 : !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>
    } strategy = hash attributes {rows = 2823.1407591534776 : f64}
    %23 = dbq.map %22 computes : [@map_u_7::@tmp_attr_u_97({type = !db.string})] (%arg0: !tuples.tuple){
      %30 = db.constant("DHL") : !db.string
      %31 = db.constant(",") : !db.string
      %32 = db.constant("TBS") : !db.string
      %33 = db.runtime_call "Concatenate"(%31, %32) : (!db.string, !db.string) -> !db.string
      %34 = db.runtime_call "Concatenate"(%30, %33) : (!db.string, !db.string) -> !db.string
      tuples.return %34 : !db.string
    } attributes {rows = 2823.1407591534776 : f64}
    %24 = dbq.map %11 computes : [@date_dim::@d_year({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %30 = tuples.getcol %arg0 @date_dim::@d_year__notnull : i32
      %31 = db.as_nullable %30 : i32 -> <i32>
      tuples.return %31 : !db.nullable<i32>
    }
    %25 = dbq.map %23 computes : [@date_dim_u_1::@d_year({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %30 = tuples.getcol %arg0 @date_dim_u_1::@d_year__notnull : i32
      %31 = db.as_nullable %30 : i32 -> <i32>
      tuples.return %31 : !db.nullable<i32>
    }
    %26 = dbq.fence %24, %25 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %30 = relalg.union all %arg0, %arg1  mapping: {@setop::@w_warehouse_name({type = !db.nullable<!db.string>})=[@warehouse::@w_warehouse_name,@warehouse_u_1::@w_warehouse_name], @setop::@w_warehouse_sq_ft({type = !db.nullable<i32>})=[@warehouse::@w_warehouse_sq_ft,@warehouse_u_1::@w_warehouse_sq_ft], @setop::@w_city({type = !db.nullable<!db.string>})=[@warehouse::@w_city,@warehouse_u_1::@w_city], @setop::@w_county({type = !db.nullable<!db.string>})=[@warehouse::@w_county,@warehouse_u_1::@w_county], @setop::@w_state({type = !db.nullable<!db.char<2>>})=[@warehouse::@w_state,@warehouse_u_1::@w_state], @setop::@w_country({type = !db.nullable<!db.string>})=[@warehouse::@w_country,@warehouse_u_1::@w_country], @setop::@tmp_attr_u_48({type = !db.string})=[@map_u_3::@tmp_attr_u_48,@map_u_7::@tmp_attr_u_97], @setop::@d_year({type = !db.nullable<i32>})=[@date_dim::@d_year,@date_dim_u_1::@d_year], @setop::@sum_1({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_8::@sum_1,@tmp_attr_u_55::@sum_26], @setop::@sum_2({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_9::@sum_2,@tmp_attr_u_57::@sum_27], @setop::@sum_3({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_12::@sum_3,@tmp_attr_u_62::@sum_28], @setop::@sum_4({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_17::@sum_4,@tmp_attr_u_60::@sum_29], @setop::@sum_5({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_13::@sum_5,@tmp_attr_u_63::@sum_30], @setop::@sum_6({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_14::@sum_6,@tmp_attr_u_71::@sum_31], @setop::@sum_7({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_11::@sum_7,@tmp_attr_u_65::@sum_32], @setop::@sum_8({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_15::@sum_8,@tmp_attr_u_66::@sum_33], @setop::@sum_9({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_18::@sum_9,@tmp_attr_u_69::@sum_34], @setop::@sum_10({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_7::@sum_10,@tmp_attr_u_58::@sum_35], @setop::@sum_11({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_22::@sum_11,@tmp_attr_u_72::@sum_36], @setop::@sum_12({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_21::@sum_12,@tmp_attr_u_59::@sum_37], @setop::@sum_13({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_23::@sum_13,@tmp_attr_u_67::@sum_38], @setop::@sum_14({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_5::@sum_14,@tmp_attr_u_68::@sum_39], @setop::@sum_15({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_4::@sum_15,@tmp_attr_u_53::@sum_40], @setop::@sum_16({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_3::@sum_16,@tmp_attr_u_70::@sum_41], @setop::@sum_17({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_16::@sum_17,@tmp_attr_u_54::@sum_42], @setop::@sum_18({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_6::@sum_18,@tmp_attr_u_64::@sum_43], @setop::@sum_19({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_2::@sum_19,@tmp_attr_u_52::@sum_44], @setop::@sum_20({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_20::@sum_20,@tmp_attr_u_51::@sum_45], @setop::@sum_21({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_10::@sum_21,@tmp_attr_u_50::@sum_46], @setop::@sum_22({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_19::@sum_22,@tmp_attr_u_49::@sum_47], @setop::@sum_23({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr_u_1::@sum_23,@tmp_attr_u_56::@sum_48], @setop::@sum_24({type = !db.nullable<!db.decimal<26, 2>>})=[@tmp_attr::@sum_24,@tmp_attr_u_61::@sum_49]}
      tuples.return %30 : !tuples.tuplestream
    } attributes {rows = 4250.8578057305886 : f64}
    %27 = dbq.map %26 computes : [@aggMap_u_2::@tmp_attr_u_134({type = !db.nullable<!db.decimal<38, 14>>}),@aggMap_u_2::@tmp_attr_u_135({type = !db.nullable<!db.decimal<38, 14>>}),@aggMap_u_2::@tmp_attr_u_136({type = !db.nullable<!db.decimal<38, 14>>}),@aggMap_u_2::@tmp_attr_u_137({type = !db.nullable<!db.decimal<38, 14>>}),@aggMap_u_2::@tmp_attr_u_138({type = !db.nullable<!db.decimal<38, 14>>}),@aggMap_u_2::@tmp_attr_u_139({type = !db.nullable<!db.decimal<38, 14>>}),@aggMap_u_2::@tmp_attr_u_140({type = !db.nullable<!db.decimal<38, 14>>}),@aggMap_u_2::@tmp_attr_u_141({type = !db.nullable<!db.decimal<38, 14>>}),@aggMap_u_2::@tmp_attr_u_142({type = !db.nullable<!db.decimal<38, 14>>}),@aggMap_u_2::@tmp_attr_u_143({type = !db.nullable<!db.decimal<38, 14>>}),@aggMap_u_2::@tmp_attr_u_144({type = !db.nullable<!db.decimal<38, 14>>}),@aggMap_u_2::@tmp_attr_u_145({type = !db.nullable<!db.decimal<38, 14>>})] (%arg0: !tuples.tuple){
      %30 = tuples.getcol %arg0 @setop::@sum_1 : !db.nullable<!db.decimal<26, 2>>
      %31 = tuples.getcol %arg0 @setop::@w_warehouse_sq_ft : !db.nullable<i32>
      %32 = db.cast %31 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %33 = db.div %30 : !db.nullable<!db.decimal<26, 2>>, %32 : !db.nullable<!db.decimal<19, 0>>
      %34 = tuples.getcol %arg0 @setop::@sum_2 : !db.nullable<!db.decimal<26, 2>>
      %35 = db.div %34 : !db.nullable<!db.decimal<26, 2>>, %32 : !db.nullable<!db.decimal<19, 0>>
      %36 = tuples.getcol %arg0 @setop::@sum_3 : !db.nullable<!db.decimal<26, 2>>
      %37 = db.div %36 : !db.nullable<!db.decimal<26, 2>>, %32 : !db.nullable<!db.decimal<19, 0>>
      %38 = tuples.getcol %arg0 @setop::@sum_4 : !db.nullable<!db.decimal<26, 2>>
      %39 = db.div %38 : !db.nullable<!db.decimal<26, 2>>, %32 : !db.nullable<!db.decimal<19, 0>>
      %40 = tuples.getcol %arg0 @setop::@sum_5 : !db.nullable<!db.decimal<26, 2>>
      %41 = db.div %40 : !db.nullable<!db.decimal<26, 2>>, %32 : !db.nullable<!db.decimal<19, 0>>
      %42 = tuples.getcol %arg0 @setop::@sum_6 : !db.nullable<!db.decimal<26, 2>>
      %43 = db.div %42 : !db.nullable<!db.decimal<26, 2>>, %32 : !db.nullable<!db.decimal<19, 0>>
      %44 = tuples.getcol %arg0 @setop::@sum_7 : !db.nullable<!db.decimal<26, 2>>
      %45 = db.div %44 : !db.nullable<!db.decimal<26, 2>>, %32 : !db.nullable<!db.decimal<19, 0>>
      %46 = tuples.getcol %arg0 @setop::@sum_8 : !db.nullable<!db.decimal<26, 2>>
      %47 = db.div %46 : !db.nullable<!db.decimal<26, 2>>, %32 : !db.nullable<!db.decimal<19, 0>>
      %48 = tuples.getcol %arg0 @setop::@sum_9 : !db.nullable<!db.decimal<26, 2>>
      %49 = db.div %48 : !db.nullable<!db.decimal<26, 2>>, %32 : !db.nullable<!db.decimal<19, 0>>
      %50 = tuples.getcol %arg0 @setop::@sum_10 : !db.nullable<!db.decimal<26, 2>>
      %51 = db.div %50 : !db.nullable<!db.decimal<26, 2>>, %32 : !db.nullable<!db.decimal<19, 0>>
      %52 = tuples.getcol %arg0 @setop::@sum_11 : !db.nullable<!db.decimal<26, 2>>
      %53 = db.div %52 : !db.nullable<!db.decimal<26, 2>>, %32 : !db.nullable<!db.decimal<19, 0>>
      %54 = tuples.getcol %arg0 @setop::@sum_12 : !db.nullable<!db.decimal<26, 2>>
      %55 = db.div %54 : !db.nullable<!db.decimal<26, 2>>, %32 : !db.nullable<!db.decimal<19, 0>>
      tuples.return %33, %35, %37, %39, %41, %43, %45, %47, %49, %51, %53, %55 : !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>
    } attributes {rows = 4250.8578057305886 : f64}
    %28 = dbq.aggregate %27 [@setop::@w_warehouse_name,@setop::@w_warehouse_sq_ft,@setop::@w_city,@setop::@w_county,@setop::@w_state,@setop::@w_country,@setop::@tmp_attr_u_48,@setop::@d_year] computes : [@tmp_attr_u_118::@sum_50({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_112::@sum_51({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_115::@sum_52({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_110::@sum_53({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_108::@sum_54({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_106::@sum_55({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_105::@sum_56({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_109::@sum_57({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_120::@sum_58({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_125::@sum_59({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_104::@sum_60({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_103::@sum_61({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_111::@sum_62({type = !db.nullable<!db.decimal<38, 14>>}),@tmp_attr_u_117::@sum_63({type = !db.nullable<!db.decimal<38, 14>>}),@tmp_attr_u_131::@sum_64({type = !db.nullable<!db.decimal<38, 14>>}),@tmp_attr_u_122::@sum_65({type = !db.nullable<!db.decimal<38, 14>>}),@tmp_attr_u_114::@sum_66({type = !db.nullable<!db.decimal<38, 14>>}),@tmp_attr_u_123::@sum_67({type = !db.nullable<!db.decimal<38, 14>>}),@tmp_attr_u_124::@sum_68({type = !db.nullable<!db.decimal<38, 14>>}),@tmp_attr_u_127::@sum_69({type = !db.nullable<!db.decimal<38, 14>>}),@tmp_attr_u_119::@sum_70({type = !db.nullable<!db.decimal<38, 14>>}),@tmp_attr_u_126::@sum_71({type = !db.nullable<!db.decimal<38, 14>>}),@tmp_attr_u_129::@sum_72({type = !db.nullable<!db.decimal<38, 14>>}),@tmp_attr_u_116::@sum_73({type = !db.nullable<!db.decimal<38, 14>>}),@tmp_attr_u_107::@sum_74({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_130::@sum_75({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_132::@sum_76({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_133::@sum_77({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_121::@sum_78({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_102::@sum_79({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_101::@sum_80({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_100::@sum_81({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_99::@sum_82({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_128::@sum_83({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_98::@sum_84({type = !db.nullable<!db.decimal<26, 2>>}),@tmp_attr_u_113::@sum_85({type = !db.nullable<!db.decimal<26, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %30 = relalg.aggrfn sum @setop::@sum_1 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %31 = relalg.aggrfn sum @setop::@sum_2 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %32 = relalg.aggrfn sum @setop::@sum_3 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %33 = relalg.aggrfn sum @setop::@sum_4 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %34 = relalg.aggrfn sum @setop::@sum_5 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %35 = relalg.aggrfn sum @setop::@sum_6 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %36 = relalg.aggrfn sum @setop::@sum_7 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %37 = relalg.aggrfn sum @setop::@sum_8 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %38 = relalg.aggrfn sum @setop::@sum_9 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %39 = relalg.aggrfn sum @setop::@sum_10 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %40 = relalg.aggrfn sum @setop::@sum_11 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %41 = relalg.aggrfn sum @setop::@sum_12 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %42 = relalg.aggrfn sum @aggMap_u_2::@tmp_attr_u_134 %arg0 : !db.nullable<!db.decimal<38, 14>>
      %43 = relalg.aggrfn sum @aggMap_u_2::@tmp_attr_u_135 %arg0 : !db.nullable<!db.decimal<38, 14>>
      %44 = relalg.aggrfn sum @aggMap_u_2::@tmp_attr_u_136 %arg0 : !db.nullable<!db.decimal<38, 14>>
      %45 = relalg.aggrfn sum @aggMap_u_2::@tmp_attr_u_137 %arg0 : !db.nullable<!db.decimal<38, 14>>
      %46 = relalg.aggrfn sum @aggMap_u_2::@tmp_attr_u_138 %arg0 : !db.nullable<!db.decimal<38, 14>>
      %47 = relalg.aggrfn sum @aggMap_u_2::@tmp_attr_u_139 %arg0 : !db.nullable<!db.decimal<38, 14>>
      %48 = relalg.aggrfn sum @aggMap_u_2::@tmp_attr_u_140 %arg0 : !db.nullable<!db.decimal<38, 14>>
      %49 = relalg.aggrfn sum @aggMap_u_2::@tmp_attr_u_141 %arg0 : !db.nullable<!db.decimal<38, 14>>
      %50 = relalg.aggrfn sum @aggMap_u_2::@tmp_attr_u_142 %arg0 : !db.nullable<!db.decimal<38, 14>>
      %51 = relalg.aggrfn sum @aggMap_u_2::@tmp_attr_u_143 %arg0 : !db.nullable<!db.decimal<38, 14>>
      %52 = relalg.aggrfn sum @aggMap_u_2::@tmp_attr_u_144 %arg0 : !db.nullable<!db.decimal<38, 14>>
      %53 = relalg.aggrfn sum @aggMap_u_2::@tmp_attr_u_145 %arg0 : !db.nullable<!db.decimal<38, 14>>
      %54 = relalg.aggrfn sum @setop::@sum_13 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %55 = relalg.aggrfn sum @setop::@sum_14 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %56 = relalg.aggrfn sum @setop::@sum_15 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %57 = relalg.aggrfn sum @setop::@sum_16 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %58 = relalg.aggrfn sum @setop::@sum_17 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %59 = relalg.aggrfn sum @setop::@sum_18 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %60 = relalg.aggrfn sum @setop::@sum_19 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %61 = relalg.aggrfn sum @setop::@sum_20 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %62 = relalg.aggrfn sum @setop::@sum_21 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %63 = relalg.aggrfn sum @setop::@sum_22 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %64 = relalg.aggrfn sum @setop::@sum_23 %arg0 : !db.nullable<!db.decimal<26, 2>>
      %65 = relalg.aggrfn sum @setop::@sum_24 %arg0 : !db.nullable<!db.decimal<26, 2>>
      tuples.return %30, %31, %32, %33, %34, %35, %36, %37, %38, %39, %40, %41, %42, %43, %44, %45, %46, %47, %48, %49, %50, %51, %52, %53, %54, %55, %56, %57, %58, %59, %60, %61, %62, %63, %64, %65 : !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<38, 14>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>, !db.nullable<!db.decimal<26, 2>>
    } strategy = hash attributes {rows = 4250.8578057305886 : f64}
    %29 = dbq.topk 100 %28 [(@setop::@w_warehouse_name,asc)] strategy = heap
    dbq.result %29 [@setop::@w_warehouse_name,@setop::@w_warehouse_sq_ft,@setop::@w_city,@setop::@w_county,@setop::@w_state,@setop::@w_country,@setop::@tmp_attr_u_48,@setop::@d_year,@tmp_attr_u_118::@sum_50,@tmp_attr_u_112::@sum_51,@tmp_attr_u_115::@sum_52,@tmp_attr_u_110::@sum_53,@tmp_attr_u_108::@sum_54,@tmp_attr_u_106::@sum_55,@tmp_attr_u_105::@sum_56,@tmp_attr_u_109::@sum_57,@tmp_attr_u_120::@sum_58,@tmp_attr_u_125::@sum_59,@tmp_attr_u_104::@sum_60,@tmp_attr_u_103::@sum_61,@tmp_attr_u_111::@sum_62,@tmp_attr_u_117::@sum_63,@tmp_attr_u_131::@sum_64,@tmp_attr_u_122::@sum_65,@tmp_attr_u_114::@sum_66,@tmp_attr_u_123::@sum_67,@tmp_attr_u_124::@sum_68,@tmp_attr_u_127::@sum_69,@tmp_attr_u_119::@sum_70,@tmp_attr_u_126::@sum_71,@tmp_attr_u_129::@sum_72,@tmp_attr_u_116::@sum_73,@tmp_attr_u_107::@sum_74,@tmp_attr_u_130::@sum_75,@tmp_attr_u_132::@sum_76,@tmp_attr_u_133::@sum_77,@tmp_attr_u_121::@sum_78,@tmp_attr_u_102::@sum_79,@tmp_attr_u_101::@sum_80,@tmp_attr_u_100::@sum_81,@tmp_attr_u_99::@sum_82,@tmp_attr_u_128::@sum_83,@tmp_attr_u_98::@sum_84,@tmp_attr_u_113::@sum_85] => ["w_warehouse_name", "w_warehouse_sq_ft", "w_city", "w_county", "w_state", "w_country", "ship_carriers", "year", "jan_sales", "feb_sales", "mar_sales", "apr_sales", "may_sales", "jun_sales", "jul_sales", "aug_sales", "sep_sales", "oct_sales", "nov_sales", "dec_sales", "jan_sales_per_sq_foot", "feb_sales_per_sq_foot", "mar_sales_per_sq_foot", "apr_sales_per_sq_foot", "may_sales_per_sq_foot", "jun_sales_per_sq_foot", "jul_sales_per_sq_foot", "aug_sales_per_sq_foot", "sep_sales_per_sq_foot", "oct_sales_per_sq_foot", "nov_sales_per_sq_foot", "dec_sales_per_sq_foot", "jan_net", "feb_net", "mar_net", "apr_net", "may_net", "jun_net", "jul_net", "aug_net", "sep_net", "oct_net", "nov_net", "dec_net"] : !subop.local_table<[w_warehouse_name$0 : !db.nullable<!db.string>, w_warehouse_sq_ft$0 : !db.nullable<i32>, w_city$0 : !db.nullable<!db.string>, w_county$0 : !db.nullable<!db.string>, w_state$0 : !db.nullable<!db.char<2>>, w_country$0 : !db.nullable<!db.string>, tmp_attr_u_48$0 : !db.string, d_year$0 : !db.nullable<i32>, sum_50$0 : !db.nullable<!db.decimal<26, 2>>, sum_51$0 : !db.nullable<!db.decimal<26, 2>>, sum_52$0 : !db.nullable<!db.decimal<26, 2>>, sum_53$0 : !db.nullable<!db.decimal<26, 2>>, sum_54$0 : !db.nullable<!db.decimal<26, 2>>, sum_55$0 : !db.nullable<!db.decimal<26, 2>>, sum_56$0 : !db.nullable<!db.decimal<26, 2>>, sum_57$0 : !db.nullable<!db.decimal<26, 2>>, sum_58$0 : !db.nullable<!db.decimal<26, 2>>, sum_59$0 : !db.nullable<!db.decimal<26, 2>>, sum_60$0 : !db.nullable<!db.decimal<26, 2>>, sum_61$0 : !db.nullable<!db.decimal<26, 2>>, sum_62$0 : !db.nullable<!db.decimal<38, 14>>, sum_63$0 : !db.nullable<!db.decimal<38, 14>>, sum_64$0 : !db.nullable<!db.decimal<38, 14>>, sum_65$0 : !db.nullable<!db.decimal<38, 14>>, sum_66$0 : !db.nullable<!db.decimal<38, 14>>, sum_67$0 : !db.nullable<!db.decimal<38, 14>>, sum_68$0 : !db.nullable<!db.decimal<38, 14>>, sum_69$0 : !db.nullable<!db.decimal<38, 14>>, sum_70$0 : !db.nullable<!db.decimal<38, 14>>, sum_71$0 : !db.nullable<!db.decimal<38, 14>>, sum_72$0 : !db.nullable<!db.decimal<38, 14>>, sum_73$0 : !db.nullable<!db.decimal<38, 14>>, sum_74$0 : !db.nullable<!db.decimal<26, 2>>, sum_75$0 : !db.nullable<!db.decimal<26, 2>>, sum_76$0 : !db.nullable<!db.decimal<26, 2>>, sum_77$0 : !db.nullable<!db.decimal<26, 2>>, sum_78$0 : !db.nullable<!db.decimal<26, 2>>, sum_79$0 : !db.nullable<!db.decimal<26, 2>>, sum_80$0 : !db.nullable<!db.decimal<26, 2>>, sum_81$0 : !db.nullable<!db.decimal<26, 2>>, sum_82$0 : !db.nullable<!db.decimal<26, 2>>, sum_83$0 : !db.nullable<!db.decimal<26, 2>>, sum_84$0 : !db.nullable<!db.decimal<26, 2>>, sum_85$0 : !db.nullable<!db.decimal<26, 2>>], ["w_warehouse_name", "w_warehouse_sq_ft", "w_city", "w_county", "w_state", "w_country", "ship_carriers", "year", "jan_sales", "feb_sales", "mar_sales", "apr_sales", "may_sales", "jun_sales", "jul_sales", "aug_sales", "sep_sales", "oct_sales", "nov_sales", "dec_sales", "jan_sales_per_sq_foot", "feb_sales_per_sq_foot", "mar_sales_per_sq_foot", "apr_sales_per_sq_foot", "may_sales_per_sq_foot", "jun_sales_per_sq_foot", "jul_sales_per_sq_foot", "aug_sales_per_sq_foot", "sep_sales_per_sq_foot", "oct_sales_per_sq_foot", "nov_sales_per_sq_foot", "dec_sales_per_sq_foot", "jan_net", "feb_net", "mar_net", "apr_net", "may_net", "jun_net", "jul_net", "aug_net", "sep_net", "oct_net", "nov_net", "dec_net"]> {result_id = 0 : i32}
    return
  }
}

