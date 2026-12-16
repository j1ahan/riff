module {
  dbq.table @catalog_returns {columns = {cr_call_center_sk = !db.nullable<i32>, cr_net_loss = !db.nullable<!db.decimal<7, 2>>, cr_return_amount = !db.nullable<!db.decimal<7, 2>>, cr_returned_date_sk = i32}}
  dbq.table @catalog_sales {columns = {cs_call_center_sk = !db.nullable<i32>, cs_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, cs_net_profit = !db.nullable<!db.decimal<7, 2>>, cs_sold_date_sk = i32}}
  dbq.table @date_dim {columns = {d_date_sk = i32}}
  dbq.table @store {columns = {s_store_sk = i32}}
  dbq.table @store_returns {columns = {sr_net_loss = !db.nullable<!db.decimal<7, 2>>, sr_return_amt = !db.nullable<!db.decimal<7, 2>>, sr_returned_date_sk = i32, sr_store_sk = i32}}
  dbq.table @store_sales {columns = {ss_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, ss_net_profit = !db.nullable<!db.decimal<7, 2>>, ss_sold_date_sk = i32, ss_store_sk = i32}}
  dbq.table @web_page {columns = {wp_web_page_sk = i32}}
  dbq.table @web_returns {columns = {wr_net_loss = !db.nullable<!db.decimal<7, 2>>, wr_return_amt = !db.nullable<!db.decimal<7, 2>>, wr_returned_date_sk = i32, wr_web_page_sk = i32}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = !db.nullable<!db.decimal<7, 2>>, ws_net_profit = !db.nullable<!db.decimal<7, 2>>, ws_sold_date_sk = i32, ws_web_page_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["wr_returned_date_sk not null", "wr_web_page_sk not null", "wr_returned_date_sk not null", "wr_web_page_sk not null"], rows = 673563.5771484375 : f64, table_identifier = "web_returns", total_rows = 7.192170e+05 : f64} strategy = full columns: {wr_net_loss => @web_returns::@wr_net_loss({type = !db.nullable<!db.decimal<7, 2>>}), wr_return_amt => @web_returns::@wr_return_amt({type = !db.nullable<!db.decimal<7, 2>>}), wr_returned_date_sk => @web_returns::@wr_returned_date_sk__notnull({type = i32}), wr_web_page_sk => @web_returns::@wr_web_page_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF0000130000000000000077725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000077725F7765625F706167655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000077725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000077725F7765625F706167655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["d_date not null", "d_date >= '2001-08-29'", "d_date <= '2001-09-28'", "d_date not null", "d_date not null"], rows = 142.673828125 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_5::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000323030312D30382D32390400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020003020003000000000000000000030004000A00000000000000323030312D30392D32380400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {rows = 2.000000e+02 : f64, table_identifier = "web_page", total_rows = 2.000000e+02 : f64} strategy = full columns: {wp_web_page_sk => @web_page_u_1::@wp_web_page_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.join inner %1, %0  on [@date_dim_u_5::@d_date_sk] = [@web_returns::@wr_returned_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1315.553861618042 : f64}
    %4 = dbq.groupjoin %2, %3 behavior = inner [@web_page_u_1::@wp_web_page_sk] = [@web_returns::@wr_web_page_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    } mapped : [] (){
      tuples.return
    } computes : [@tmp_attr_u_11::@sum_10({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_10::@sum_11({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %60 = relalg.aggrfn sum @web_returns::@wr_return_amt %arg0 : !db.nullable<!db.decimal<7, 2>>
      %61 = relalg.aggrfn sum @web_returns::@wr_net_loss %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %60, %61 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    }
    %5 = dbq.scan  {pushdown = ["ws_sold_date_sk not null", "ws_web_page_sk not null", "ws_sold_date_sk not null", "ws_web_page_sk not null"], rows = 0x415B74DF80000000 : f64, table_identifier = "web_sales", total_rows = 0x415B74DF80000000 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ws_net_profit => @web_sales::@ws_net_profit({type = !db.nullable<!db.decimal<7, 2>>}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk__notnull({type = i32}), ws_web_page_sk => @web_sales::@ws_web_page_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000077735F7765625F706167655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000077735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000077735F7765625F706167655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.scan  {pushdown = ["d_date not null", "d_date >= '2001-08-29'", "d_date <= '2001-09-28'", "d_date not null", "d_date not null"], rows = 142.673828125 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_4::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000323030312D30382D32390400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020003020003000000000000000000030004000A00000000000000323030312D30392D32380400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.scan  {rows = 2.000000e+02 : f64, table_identifier = "web_page", total_rows = 2.000000e+02 : f64} strategy = full columns: {wp_web_page_sk => @web_page::@wp_web_page_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %8 = dbq.join inner %6, %5  on [@date_dim_u_4::@d_date_sk] = [@web_sales::@ws_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 14057.74609375 : f64}
    %9 = dbq.groupjoin %7, %8 behavior = inner [@web_page::@wp_web_page_sk] = [@web_sales::@ws_web_page_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    } mapped : [] (){
      tuples.return
    } computes : [@tmp_attr_u_9::@sum_8({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_8::@sum_9({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %60 = relalg.aggrfn sum @web_sales::@ws_ext_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      %61 = relalg.aggrfn sum @web_sales::@ws_net_profit %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %60, %61 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    }
    %10 = dbq.scan  {pushdown = ["cr_returned_date_sk not null", "cr_returned_date_sk not null"], rows = 0x4135F80500000000 : f64, table_identifier = "catalog_returns", total_rows = 0x4135F80500000000 : f64} strategy = full columns: {cr_call_center_sk => @catalog_returns::@cr_call_center_sk({type = !db.nullable<i32>}), cr_net_loss => @catalog_returns::@cr_net_loss({type = !db.nullable<!db.decimal<7, 2>>}), cr_return_amount => @catalog_returns::@cr_return_amount({type = !db.nullable<!db.decimal<7, 2>>}), cr_returned_date_sk => @catalog_returns::@cr_returned_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF0000130000000000000063725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000063725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %11 = dbq.scan  {pushdown = ["d_date not null", "d_date >= '2001-08-29'", "d_date <= '2001-09-28'", "d_date not null", "d_date not null"], rows = 142.673828125 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_3::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000323030312D30382D32390400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020003020003000000000000000000030004000A00000000000000323030312D30392D32380400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %12 = dbq.join inner %11, %10  on [@date_dim_u_3::@d_date_sk] = [@catalog_returns::@cr_returned_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2812.009765625 : f64}
    %13 = dbq.aggregate %12 [@catalog_returns::@cr_call_center_sk] computes : [@tmp_attr_u_7::@sum_6({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_6::@sum_7({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %60 = relalg.aggrfn sum @catalog_returns::@cr_return_amount %arg0 : !db.nullable<!db.decimal<7, 2>>
      %61 = relalg.aggrfn sum @catalog_returns::@cr_net_loss %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %60, %61 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 2812.009765625 : f64}
    %14 = dbq.scan  {pushdown = ["cs_sold_date_sk not null", "cs_sold_date_sk not null"], rows = 14330942.342773438 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_call_center_sk => @catalog_sales::@cs_call_center_sk({type = !db.nullable<i32>}), cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), cs_net_profit => @catalog_sales::@cs_net_profit({type = !db.nullable<!db.decimal<7, 2>>}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %15 = dbq.scan  {pushdown = ["d_date not null", "d_date >= '2001-08-29'", "d_date <= '2001-09-28'", "d_date not null", "d_date not null"], rows = 142.673828125 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_2::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000323030312D30382D32390400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020003020003000000000000000000030004000A00000000000000323030312D30392D32380400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %16 = dbq.join inner %15, %14  on [@date_dim_u_2::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 27990.12176322937 : f64}
    %17 = dbq.aggregate %16 [@catalog_sales::@cs_call_center_sk] computes : [@tmp_attr_u_5::@sum_4({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_4::@sum_5({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %60 = relalg.aggrfn sum @catalog_sales::@cs_ext_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      %61 = relalg.aggrfn sum @catalog_sales::@cs_net_profit %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %60, %61 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 27990.12176322937 : f64}
    %18 = dbq.scan  {pushdown = ["sr_returned_date_sk not null", "sr_store_sk not null", "sr_returned_date_sk not null", "sr_store_sk not null"], rows = 2684485.34375 : f64, table_identifier = "store_returns", total_rows = 0x4145F01400000000 : f64} strategy = full columns: {sr_net_loss => @store_returns::@sr_net_loss({type = !db.nullable<!db.decimal<7, 2>>}), sr_return_amt => @store_returns::@sr_return_amt({type = !db.nullable<!db.decimal<7, 2>>}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk__notnull({type = i32}), sr_store_sk => @store_returns::@sr_store_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF0000130000000000000073725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073725F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000073725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073725F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %19 = dbq.scan  {pushdown = ["d_date not null", "d_date >= '2001-08-29'", "d_date <= '2001-09-28'", "d_date not null", "d_date not null"], rows = 142.673828125 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim_u_1::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000323030312D30382D32390400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020003020003000000000000000000030004000A00000000000000323030312D30392D32380400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %20 = dbq.scan  {rows = 1.020000e+02 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_store_sk => @store_u_1::@s_store_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %21 = dbq.join inner %19, %18  on [@date_dim_u_1::@d_date_sk] = [@store_returns::@sr_returned_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5243.1354370117188 : f64}
    %22 = dbq.groupjoin %20, %21 behavior = inner [@store_u_1::@s_store_sk] = [@store_returns::@sr_store_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    } mapped : [] (){
      tuples.return
    } computes : [@tmp_attr_u_3::@sum_2({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr_u_2::@sum_3({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %60 = relalg.aggrfn sum @store_returns::@sr_return_amt %arg0 : !db.nullable<!db.decimal<7, 2>>
      %61 = relalg.aggrfn sum @store_returns::@sr_net_loss %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %60, %61 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    }
    %23 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_store_sk not null", "ss_sold_date_sk not null", "ss_store_sk not null"], rows = 27254062.772460938 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_net_profit => @store_sales::@ss_net_profit({type = !db.nullable<!db.decimal<7, 2>>}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32}), ss_store_sk => @store_sales::@ss_store_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %24 = dbq.scan  {pushdown = ["d_date not null", "d_date >= '2001-08-29'", "d_date <= '2001-09-28'", "d_date not null", "d_date not null"], rows = 142.673828125 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000323030312D30382D32390400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F646174650000010000000000000000000100020003020003000000000000000000030004000A00000000000000323030312D30392D32380400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F6461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %25 = dbq.scan  {rows = 1.020000e+02 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_store_sk => @store::@s_store_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %26 = dbq.join inner %24, %23  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 53230.591352462769 : f64}
    %27 = dbq.groupjoin %25, %26 behavior = inner [@store::@s_store_sk] = [@store_sales::@ss_store_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    } mapped : [] (){
      tuples.return
    } computes : [@tmp_attr_u_1::@sum_0({type = !db.nullable<!db.decimal<7, 2>>}),@tmp_attr::@sum_1({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %60 = relalg.aggrfn sum @store_sales::@ss_ext_sales_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      %61 = relalg.aggrfn sum @store_sales::@ss_net_profit %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %60, %61 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    }
    %28 = dbq.rename %27 renamed : [@ss_u_4::@s_store_sk({type = i32})=[@store::@s_store_sk],@ss_u_5::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_1::@sum_0],@ss_u_6::@sum_1({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr::@sum_1]] attributes {rows = 53230.591352462769 : f64}
    %29 = dbq.rename %22 renamed : [@sr_u_4::@s_store_sk({type = i32})=[@store_u_1::@s_store_sk],@sr_u_5::@sum_2({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_3::@sum_2],@sr_u_6::@sum_3({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_2::@sum_3]] attributes {rows = 5243.1354370117188 : f64}
    %30 = dbq.join outer %28, %29  on [@ss_u_4::@s_store_sk] = [@sr_u_4::@s_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  mapping: {@oj0::@sum_2({type = !db.nullable<!db.decimal<7, 2>>})=[@sr_u_5::@sum_2], @oj0::@sum_3({type = !db.nullable<!db.decimal<7, 2>>})=[@sr_u_6::@sum_3]} strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 53230.591352462769 : f64}
    %31 = dbq.map %30 computes : [@map_u_27::@tmp_attr_u_12({type = !db.char<13>}),@tmp_attr_u_13::@returns({type = !db.decimal<7, 2>}),@map_u_27::@tmp_attr_u_15({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %60 = db.constant(0 : i32) : !db.decimal<7, 2>
      %61 = db.constant("store channel") : !db.char<13>
      %62 = tuples.getcol %arg0 @oj0::@sum_2 : !db.nullable<!db.decimal<7, 2>>
      %63 = db.isnull %62 : <!db.decimal<7, 2>>
      %64 = db.not %63 : i1
      %65 = scf.if %64 -> (!db.decimal<7, 2>) {
        %73 = db.nullable_get_val %62 : <!db.decimal<7, 2>>
        scf.yield %73 : !db.decimal<7, 2>
      } else {
        scf.yield %60 : !db.decimal<7, 2>
      }
      %66 = tuples.getcol %arg0 @ss_u_6::@sum_1 : !db.nullable<!db.decimal<7, 2>>
      %67 = tuples.getcol %arg0 @oj0::@sum_3 : !db.nullable<!db.decimal<7, 2>>
      %68 = db.isnull %67 : <!db.decimal<7, 2>>
      %69 = db.not %68 : i1
      %70 = scf.if %69 -> (!db.decimal<7, 2>) {
        %73 = db.nullable_get_val %67 : <!db.decimal<7, 2>>
        scf.yield %73 : !db.decimal<7, 2>
      } else {
        scf.yield %60 : !db.decimal<7, 2>
      }
      %71 = db.as_nullable %70 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      %72 = db.sub %66 : !db.nullable<!db.decimal<7, 2>>, %71 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %61, %65, %72 : !db.char<13>, !db.decimal<7, 2>, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 53230.591352462769 : f64}
    %32 = dbq.rename %17 renamed : [@cs_u_4::@cs_call_center_sk({type = !db.nullable<i32>})=[@catalog_sales::@cs_call_center_sk],@cs_u_5::@sum_4({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_5::@sum_4],@cs_u_6::@sum_5({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_4::@sum_5]] attributes {rows = 27990.12176322937 : f64}
    %33 = dbq.rename %13 renamed : [@cr_u_4::@cr_call_center_sk({type = !db.nullable<i32>})=[@catalog_returns::@cr_call_center_sk],@cr_u_5::@sum_6({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_7::@sum_6],@cr_u_6::@sum_7({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_6::@sum_7]] attributes {rows = 2812.009765625 : f64}
    %34 = dbq.crossproduct %32, %33
    %35 = dbq.map %34 computes : [@map_u_31::@tmp_attr_u_16({type = !db.char<15>}),@map_u_31::@tmp_attr_u_17({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %60 = db.constant("catalog channel") : !db.char<15>
      %61 = tuples.getcol %arg0 @cs_u_6::@sum_5 : !db.nullable<!db.decimal<7, 2>>
      %62 = tuples.getcol %arg0 @cr_u_6::@sum_7 : !db.nullable<!db.decimal<7, 2>>
      %63 = db.sub %61 : !db.nullable<!db.decimal<7, 2>>, %62 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %60, %63 : !db.char<15>, !db.nullable<!db.decimal<7, 2>>
    }
    %36 = dbq.map %31 computes : [@setMap::@set_op0({type = !db.string}),@setMap::@set_op1({type = !db.nullable<i32>}),@setMap::@set_op3({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %60 = tuples.getcol %arg0 @map_u_27::@tmp_attr_u_12 : !db.char<13>
      %61 = db.cast %60 : !db.char<13> -> !db.string
      %62 = tuples.getcol %arg0 @ss_u_4::@s_store_sk : i32
      %63 = db.as_nullable %62 : i32 -> <i32>
      %64 = tuples.getcol %arg0 @tmp_attr_u_13::@returns : !db.decimal<7, 2>
      %65 = db.as_nullable %64 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      tuples.return %61, %63, %65 : !db.string, !db.nullable<i32>, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 53230.591352462769 : f64}
    %37 = dbq.map %35 computes : [@setMap_u_1::@set_op0({type = !db.string})] (%arg0: !tuples.tuple){
      %60 = tuples.getcol %arg0 @map_u_31::@tmp_attr_u_16 : !db.char<15>
      %61 = db.cast %60 : !db.char<15> -> !db.string
      tuples.return %61 : !db.string
    }
    %38 = dbq.fence %36, %37 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %60 = relalg.union all %arg0, %arg1  mapping: {@setop::@tmp_attr_u_12({type = !db.string})=[@setMap::@set_op0,@setMap_u_1::@set_op0], @setop::@s_store_sk({type = !db.nullable<i32>})=[@setMap::@set_op1,@cs_u_4::@cs_call_center_sk], @setop::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})=[@ss_u_5::@sum_0,@cs_u_5::@sum_4], @setop::@returns({type = !db.nullable<!db.decimal<7, 2>>})=[@setMap::@set_op3,@cr_u_5::@sum_6], @setop::@tmp_attr_u_15({type = !db.nullable<!db.decimal<7, 2>>})=[@map_u_27::@tmp_attr_u_15,@map_u_31::@tmp_attr_u_17]}
      tuples.return %60 : !tuples.tuplestream
    } attributes {rows = 53230.591352462769 : f64}
    %39 = dbq.rename %9 renamed : [@ws_u_4::@wp_web_page_sk({type = i32})=[@web_page::@wp_web_page_sk],@ws_u_5::@sum_8({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_9::@sum_8],@ws_u_6::@sum_9({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_8::@sum_9]] attributes {rows = 14057.74609375 : f64}
    %40 = dbq.rename %4 renamed : [@wr_u_4::@wp_web_page_sk({type = i32})=[@web_page_u_1::@wp_web_page_sk],@wr_u_5::@sum_10({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_11::@sum_10],@wr_u_6::@sum_11({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr_u_10::@sum_11]] attributes {rows = 1315.553861618042 : f64}
    %41 = dbq.join outer %39, %40  on [@ws_u_4::@wp_web_page_sk] = [@wr_u_4::@wp_web_page_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  mapping: {@oj1::@sum_10({type = !db.nullable<!db.decimal<7, 2>>})=[@wr_u_5::@sum_10], @oj1::@sum_11({type = !db.nullable<!db.decimal<7, 2>>})=[@wr_u_6::@sum_11]} strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 14057.74609375 : f64}
    %42 = dbq.map %41 computes : [@map_u_35::@tmp_attr_u_18({type = !db.char<11>}),@tmp_attr_u_19::@returns({type = !db.decimal<7, 2>}),@map_u_35::@tmp_attr_u_21({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %60 = db.constant(0 : i32) : !db.decimal<7, 2>
      %61 = db.constant("web channel") : !db.char<11>
      %62 = tuples.getcol %arg0 @oj1::@sum_10 : !db.nullable<!db.decimal<7, 2>>
      %63 = db.isnull %62 : <!db.decimal<7, 2>>
      %64 = db.not %63 : i1
      %65 = scf.if %64 -> (!db.decimal<7, 2>) {
        %73 = db.nullable_get_val %62 : <!db.decimal<7, 2>>
        scf.yield %73 : !db.decimal<7, 2>
      } else {
        scf.yield %60 : !db.decimal<7, 2>
      }
      %66 = tuples.getcol %arg0 @ws_u_6::@sum_9 : !db.nullable<!db.decimal<7, 2>>
      %67 = tuples.getcol %arg0 @oj1::@sum_11 : !db.nullable<!db.decimal<7, 2>>
      %68 = db.isnull %67 : <!db.decimal<7, 2>>
      %69 = db.not %68 : i1
      %70 = scf.if %69 -> (!db.decimal<7, 2>) {
        %73 = db.nullable_get_val %67 : <!db.decimal<7, 2>>
        scf.yield %73 : !db.decimal<7, 2>
      } else {
        scf.yield %60 : !db.decimal<7, 2>
      }
      %71 = db.as_nullable %70 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      %72 = db.sub %66 : !db.nullable<!db.decimal<7, 2>>, %71 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %61, %65, %72 : !db.char<11>, !db.decimal<7, 2>, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 14057.74609375 : f64}
    %43 = dbq.map %42 computes : [@setMap_u_3::@set_op0({type = !db.string}),@setMap_u_3::@set_op1({type = !db.nullable<i32>}),@setMap_u_3::@set_op3({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuple){
      %60 = tuples.getcol %arg0 @map_u_35::@tmp_attr_u_18 : !db.char<11>
      %61 = db.cast %60 : !db.char<11> -> !db.string
      %62 = tuples.getcol %arg0 @ws_u_4::@wp_web_page_sk : i32
      %63 = db.as_nullable %62 : i32 -> <i32>
      %64 = tuples.getcol %arg0 @tmp_attr_u_19::@returns : !db.decimal<7, 2>
      %65 = db.as_nullable %64 : !db.decimal<7, 2> -> <!db.decimal<7, 2>>
      tuples.return %61, %63, %65 : !db.string, !db.nullable<i32>, !db.nullable<!db.decimal<7, 2>>
    } attributes {rows = 14057.74609375 : f64}
    %44 = dbq.fence %38, %43 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %60 = relalg.union all %arg0, %arg1  mapping: {@setop_u_1::@tmp_attr_u_12({type = !db.string})=[@setop::@tmp_attr_u_12,@setMap_u_3::@set_op0], @setop_u_1::@s_store_sk({type = !db.nullable<i32>})=[@setop::@s_store_sk,@setMap_u_3::@set_op1], @setop_u_1::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})=[@setop::@sum_0,@ws_u_5::@sum_8], @setop_u_1::@returns({type = !db.nullable<!db.decimal<7, 2>>})=[@setop::@returns,@setMap_u_3::@set_op3], @setop_u_1::@tmp_attr_u_15({type = !db.nullable<!db.decimal<7, 2>>})=[@setop::@tmp_attr_u_15,@map_u_35::@tmp_attr_u_21]}
      tuples.return %60 : !tuples.tuplestream
    } attributes {rows = 67288.337446212769 : f64}
    %45 = dbq.aggregate %44 [@setop_u_1::@tmp_attr_u_12,@setop_u_1::@s_store_sk] computes : [@groupingSetAgg_0::@sum_22({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_0::@sum_23({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_0::@sum_24({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %60 = relalg.aggrfn sum @setop_u_1::@sum_0 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %61 = relalg.aggrfn sum @setop_u_1::@returns %arg0 : !db.nullable<!db.decimal<7, 2>>
      %62 = relalg.aggrfn sum @setop_u_1::@tmp_attr_u_15 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %60, %61, %62 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 67288.337446212769 : f64}
    %46:2 = dbq.tmp %45 [@groupingSetAgg_0::@sum_22,@groupingSetAgg_0::@sum_23,@setop_u_1::@tmp_attr_u_12,@groupingSetAgg_0::@sum_24,@setop_u_1::@s_store_sk] -> !tuples.tuplestream, !tuples.tuplestream
    %47 = dbq.map %46#1 computes : [@groupingSetMapToNull_0::@tmp_0({type = !db.nullable<!db.string>}),@groupingSetMapToNull_0::@tmp_1({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %60 = tuples.getcol %arg0 @setop_u_1::@tmp_attr_u_12 : !db.string
      %61 = db.as_nullable %60 : !db.string -> <!db.string>
      %62 = tuples.getcol %arg0 @setop_u_1::@s_store_sk : !db.nullable<i32>
      tuples.return %61, %62 : !db.nullable<!db.string>, !db.nullable<i32>
    } attributes {rows = 67288.337446212769 : f64}
    %48 = dbq.map %47 computes : [@aggMap_u_9::@intval0({type = i64})] (%arg0: !tuples.tuple){
      %c0_i64 = arith.constant 0 : i64
      tuples.return %c0_i64 : i64
    } attributes {rows = 67288.337446212769 : f64}
    %49 = dbq.aggregate %46#0 [@setop_u_1::@tmp_attr_u_12] computes : [@groupingSetAgg_1::@sum_22({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_1::@sum_23({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_1::@sum_24({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %60 = relalg.aggrfn sum @groupingSetAgg_0::@sum_22 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %61 = relalg.aggrfn sum @groupingSetAgg_0::@sum_23 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %62 = relalg.aggrfn sum @groupingSetAgg_0::@sum_24 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %60, %61, %62 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 67288.337446212769 : f64}
    %50:2 = dbq.tmp %49 [@groupingSetAgg_1::@sum_24,@setop_u_1::@tmp_attr_u_12,@groupingSetAgg_1::@sum_22,@groupingSetAgg_1::@sum_23] -> !tuples.tuplestream, !tuples.tuplestream
    %51 = dbq.map %50#1 computes : [@groupingSet_1::@tmp_1({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %60 = db.null : <i32>
      tuples.return %60 : !db.nullable<i32>
    } attributes {rows = 67288.337446212769 : f64}
    %52 = dbq.map %51 computes : [@groupingSetMapToNull_1::@tmp_0({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %60 = tuples.getcol %arg0 @setop_u_1::@tmp_attr_u_12 : !db.string
      %61 = db.as_nullable %60 : !db.string -> <!db.string>
      tuples.return %61 : !db.nullable<!db.string>
    } attributes {rows = 67288.337446212769 : f64}
    %53 = dbq.map %52 computes : [@aggMap_u_9::@intval2({type = i64})] (%arg0: !tuples.tuple){
      %c2_i64 = arith.constant 2 : i64
      tuples.return %c2_i64 : i64
    } attributes {rows = 67288.337446212769 : f64}
    %54 = dbq.aggregate %50#0 [] computes : [@groupingSetAgg_2::@sum_22({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_2::@sum_23({type = !db.nullable<!db.decimal<7, 2>>}),@groupingSetAgg_2::@sum_24({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %60 = relalg.aggrfn sum @groupingSetAgg_1::@sum_22 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %61 = relalg.aggrfn sum @groupingSetAgg_1::@sum_23 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %62 = relalg.aggrfn sum @groupingSetAgg_1::@sum_24 %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %60, %61, %62 : !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>, !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %55 = dbq.map %54 computes : [@groupingSet_2::@tmp_0({type = !db.nullable<!db.string>}),@groupingSet_2::@tmp_1({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %60 = db.null : <!db.string>
      %61 = db.null : <i32>
      tuples.return %60, %61 : !db.nullable<!db.string>, !db.nullable<i32>
    } attributes {rows = 1.000000e+00 : f64}
    %56 = dbq.map %55 computes : [@aggMap_u_9::@intval3({type = i64})] (%arg0: !tuples.tuple){
      %c3_i64 = arith.constant 3 : i64
      tuples.return %c3_i64 : i64
    } attributes {rows = 1.000000e+00 : f64}
    %57 = dbq.fence %48, %53 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %60 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion1::@tmp_0({type = !db.nullable<!db.string>})=[@groupingSetMapToNull_0::@tmp_0,@groupingSetMapToNull_1::@tmp_0], @rollupUnion1::@tmp_1({type = !db.nullable<i32>})=[@groupingSetMapToNull_0::@tmp_1,@groupingSet_1::@tmp_1], @rollupUnion1::@sum_22({type = !db.nullable<!db.decimal<7, 2>>})=[@groupingSetAgg_0::@sum_22,@groupingSetAgg_1::@sum_22], @rollupUnion1::@sum_23({type = !db.nullable<!db.decimal<7, 2>>})=[@groupingSetAgg_0::@sum_23,@groupingSetAgg_1::@sum_23], @rollupUnion1::@sum_24({type = !db.nullable<!db.decimal<7, 2>>})=[@groupingSetAgg_0::@sum_24,@groupingSetAgg_1::@sum_24], @rollupUnion1::@intval0({type = i64})=[@aggMap_u_9::@intval0,@aggMap_u_9::@intval2]}
      tuples.return %60 : !tuples.tuplestream
    } attributes {rows = 134576.67489242554 : f64}
    %58 = dbq.fence %57, %56 (%arg0: !tuples.tuplestream,%arg1: !tuples.tuplestream){
      %60 = relalg.union all %arg0, %arg1  mapping: {@rollupUnion_u_12::@tmp_0({type = !db.nullable<!db.string>})=[@rollupUnion1::@tmp_0,@groupingSet_2::@tmp_0], @rollupUnion_u_12::@tmp_1({type = !db.nullable<i32>})=[@rollupUnion1::@tmp_1,@groupingSet_2::@tmp_1], @rollupUnion_u_12::@sum_22({type = !db.nullable<!db.decimal<7, 2>>})=[@rollupUnion1::@sum_22,@groupingSetAgg_2::@sum_22], @rollupUnion_u_12::@sum_23({type = !db.nullable<!db.decimal<7, 2>>})=[@rollupUnion1::@sum_23,@groupingSetAgg_2::@sum_23], @rollupUnion_u_12::@sum_24({type = !db.nullable<!db.decimal<7, 2>>})=[@rollupUnion1::@sum_24,@groupingSetAgg_2::@sum_24], @rollupUnion_u_12::@intval0({type = i64})=[@rollupUnion1::@intval0,@aggMap_u_9::@intval3]}
      tuples.return %60 : !tuples.tuplestream
    } attributes {rows = 134577.67489242554 : f64}
    %59 = dbq.topk 100 %58 [(@rollupUnion_u_12::@tmp_0,asc),(@rollupUnion_u_12::@tmp_1,asc)] strategy = heap
    dbq.result %59 [@rollupUnion_u_12::@tmp_0,@rollupUnion_u_12::@tmp_1,@rollupUnion_u_12::@sum_22,@rollupUnion_u_12::@sum_23,@rollupUnion_u_12::@sum_24] => ["channel", "id", "sales", "returns", "profit"] : !subop.local_table<[tmp_0$0 : !db.nullable<!db.string>, tmp_1$0 : !db.nullable<i32>, sum_22$0 : !db.nullable<!db.decimal<7, 2>>, sum_23$0 : !db.nullable<!db.decimal<7, 2>>, sum_24$0 : !db.nullable<!db.decimal<7, 2>>], ["channel", "id", "sales", "returns", "profit"]> {result_id = 0 : i32}
    return
  }
}

