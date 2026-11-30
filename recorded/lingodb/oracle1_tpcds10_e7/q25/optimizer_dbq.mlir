module {
  dbq.table @catalog_sales {columns = {cs_bill_customer_sk = i32, cs_item_sk = i32, cs_net_profit = !db.nullable<!db.decimal<7, 2>>, cs_sold_date_sk = i32}, indexes = {catalog_sales.pk = ["cs_item_sk", "cs_order_number"]}}
  dbq.table @date_dim {columns = {d_date_sk = i32}, indexes = {date_dim.pk = ["d_date_sk"]}}
  dbq.table @item {columns = {i_item_desc = !db.nullable<!db.string>, i_item_id = !db.char<16>, i_item_sk = i32}, indexes = {item.pk = ["i_item_sk"]}}
  dbq.table @store {columns = {s_store_id = !db.char<16>, s_store_name = !db.nullable<!db.string>, s_store_sk = i32}, indexes = {store.pk = ["s_store_sk"]}}
  dbq.table @store_returns {columns = {sr_customer_sk = i32, sr_item_sk = i32, sr_net_loss = !db.nullable<!db.decimal<7, 2>>, sr_returned_date_sk = i32, sr_ticket_number = i32}, indexes = {store_returns.pk = ["sr_item_sk", "sr_ticket_number"]}}
  dbq.table @store_sales {columns = {ss_customer_sk = i32, ss_item_sk = i32, ss_net_profit = !db.nullable<!db.decimal<7, 2>>, ss_sold_date_sk = i32, ss_store_sk = i32, ss_ticket_number = i32}, indexes = {store_sales.pk = ["ss_item_sk", "ss_ticket_number"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_store_sk not null", "ss_customer_sk not null", "ss_sold_date_sk not null", "ss_store_sk not null", "ss_customer_sk not null"], rows = 26888425.19140625 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk__notnull({type = i32}), ss_item_sk => @store_sales::@ss_item_sk({type = i32}), ss_net_profit => @store_sales::@ss_net_profit({type = !db.nullable<!db.decimal<7, 2>>}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32}), ss_store_sk => @store_sales::@ss_store_sk__notnull({type = i32}), ss_ticket_number => @store_sales::@ss_ticket_number({type = i32})} datasource: "0000FEFF00000600000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000073735F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000073735F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["sr_customer_sk not null", "sr_returned_date_sk not null", "sr_customer_sk not null", "sr_customer_sk not null", "sr_returned_date_sk not null", "sr_customer_sk not null"], rows = 2723797.890625 : f64, table_identifier = "store_returns", total_rows = 0x4145F01400000000 : f64} strategy = full columns: {sr_customer_sk => @store_returns::@sr_customer_sk__notnull({type = i32}), sr_item_sk => @store_returns::@sr_item_sk({type = i32}), sr_net_loss => @store_returns::@sr_net_loss({type = !db.nullable<!db.decimal<7, 2>>}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk__notnull({type = i32}), sr_ticket_number => @store_returns::@sr_ticket_number({type = i32})} datasource: "0000FEFF00000600000000000000FEFF00000E0000000000000073725F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000073725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000073725F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000073725F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000073725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000073725F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["cs_bill_customer_sk not null", "cs_sold_date_sk not null", "cs_bill_customer_sk not null", "cs_sold_date_sk not null"], rows = 14246559.954101563 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk__notnull({type = i32}), cs_item_sk => @catalog_sales::@cs_item_sk({type = i32}), cs_net_profit => @catalog_sales::@cs_net_profit({type = !db.nullable<!db.decimal<7, 2>>}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF0000130000000000000063735F62696C6C5F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000063735F62696C6C5F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.scan  {pushdown = ["d_moy not null", "d_moy >= 4", "d_moy <= 10", "d_moy not null", "d_year not null", "d_year == 2002", "d_year not null", "d_year not null", "d_moy not null"], rows = 285.34765625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @d2::@d_date_sk({type = i32})} datasource: "0000FEFF00000900000000000000FEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200050200030001000000000000000300040004000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F790000010000000000000000000100020003020003000100000000000000030004000A000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400D2070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.join inner %3, %1  on [@d2::@d_date_sk] = [@store_returns::@sr_returned_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 10639.835510253906 : f64}
    %5 = dbq.scan  {rows = 1.020000e+02 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_store_id => @store::@s_store_id({type = !db.char<16>}), s_store_name => @store::@s_store_name({type = !db.nullable<!db.string>}), s_store_sk => @store::@s_store_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %6 = dbq.scan  {pushdown = ["d_moy not null", "d_moy == 4", "d_moy not null", "d_year not null", "d_year == 2002", "d_year not null", "d_moy not null", "d_year not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @d1::@d_date_sk({type = i32})} datasource: "0000FEFF00000800000000000000FEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200000200030001000000000000000300040004000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400D2070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.join inner %6, %0  on [@d1::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 26258.227725982666 : f64}
    %8 = dbq.join inner %5, %7  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 26258.227725982666 : f64}
    %9 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_item_desc => @item::@i_item_desc({type = !db.nullable<!db.string>}), i_item_id => @item::@i_item_id({type = !db.char<16>}), i_item_sk => @item::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %10 = dbq.join inner %8, %9  on [@store_sales::@ss_item_sk] = [@item::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 26258.227725982666 : f64}
    %11 = dbq.join inner %4, %10  on [@store_returns::@sr_item_sk,@store_returns::@sr_customer_sk__notnull,@store_returns::@sr_ticket_number] = [@store_sales::@ss_item_sk,@store_sales::@ss_customer_sk__notnull,@store_sales::@ss_ticket_number] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 279383.22379524412 : f64}
    %12 = dbq.scan  {pushdown = ["d_moy not null", "d_moy >= 4", "d_moy <= 10", "d_moy not null", "d_year not null", "d_year == 2002", "d_year not null", "d_year not null", "d_moy not null"], rows = 285.34765625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @d3::@d_date_sk({type = i32})} datasource: "0000FEFF00000900000000000000FEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200050200030001000000000000000300040004000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F790000010000000000000000000100020003020003000100000000000000030004000A000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400D2070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %13 = dbq.join inner %12, %2  on [@d3::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 55650.624820709229 : f64}
    %14 = dbq.join inner %13, %11  on [@catalog_sales::@cs_bill_customer_sk__notnull,@catalog_sales::@cs_item_sk] = [@store_returns::@sr_customer_sk__notnull,@store_returns::@sr_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 155478509.68629375 : f64}
    %15 = dbq.map %14 computes : [@var_samp_u_5::@x2({type = !db.nullable<f64>}),@var_samp_u_4::@asDouble({type = !db.nullable<f64>})] (%arg0: !tuples.tuple){
      %21 = tuples.getcol %arg0 @store_sales::@ss_net_profit : !db.nullable<!db.decimal<7, 2>>
      %22 = db.cast %21 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<f64>
      %23 = db.mul %22 : !db.nullable<f64>, %22 : !db.nullable<f64>
      tuples.return %23, %22 : !db.nullable<f64>, !db.nullable<f64>
    } attributes {rows = 155478509.68629375 : f64}
    %16 = dbq.map %15 computes : [@var_samp_u_3::@x2({type = !db.nullable<f64>}),@var_samp_u_2::@asDouble({type = !db.nullable<f64>})] (%arg0: !tuples.tuple){
      %21 = tuples.getcol %arg0 @store_returns::@sr_net_loss : !db.nullable<!db.decimal<7, 2>>
      %22 = db.cast %21 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<f64>
      %23 = db.mul %22 : !db.nullable<f64>, %22 : !db.nullable<f64>
      tuples.return %23, %22 : !db.nullable<f64>, !db.nullable<f64>
    } attributes {rows = 155478509.68629375 : f64}
    %17 = dbq.map %16 computes : [@var_samp_u_1::@x2({type = !db.nullable<f64>}),@var_samp::@asDouble({type = !db.nullable<f64>})] (%arg0: !tuples.tuple){
      %21 = tuples.getcol %arg0 @catalog_sales::@cs_net_profit : !db.nullable<!db.decimal<7, 2>>
      %22 = db.cast %21 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<f64>
      %23 = db.mul %22 : !db.nullable<f64>, %22 : !db.nullable<f64>
      tuples.return %23, %22 : !db.nullable<f64>, !db.nullable<f64>
    } attributes {rows = 155478509.68629375 : f64}
    %18 = dbq.aggregate %17 [@item::@i_item_id,@item::@i_item_desc,@store::@s_store_id,@store::@s_store_name] computes : [@aggr_rw::@rw0({type = !db.nullable<f64>}),@aggr_rw::@rw1({type = !db.nullable<f64>}),@aggr_rw::@rw2({type = i64}),@aggr_rw::@rw3({type = !db.nullable<f64>}),@aggr_rw::@rw4({type = !db.nullable<f64>}),@aggr_rw::@rw5({type = i64}),@aggr_rw::@rw6({type = !db.nullable<f64>}),@aggr_rw::@rw7({type = !db.nullable<f64>}),@aggr_rw::@rw8({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %21 = db.constant(0 : i64) : f64
      %22 = db.constant(1 : i64) : f64
      %23 = relalg.aggrfn sum @var_samp_u_5::@x2 %arg0 : !db.nullable<f64>
      %24 = relalg.aggrfn sum @var_samp_u_4::@asDouble %arg0 : !db.nullable<f64>
      %25 = relalg.aggrfn count @var_samp_u_4::@asDouble %arg0 : i64
      %26 = db.mul %24 : !db.nullable<f64>, %24 : !db.nullable<f64>
      %27 = db.cast %25 : i64 -> f64
      %28 = db.sub %27 : f64, %22 : f64
      %29 = db.div %26 : !db.nullable<f64>, %27 : f64
      %30 = db.sub %23 : !db.nullable<f64>, %29 : !db.nullable<f64>
      %31 = db.compare eq %28 : f64, %21 : f64
      %32 = scf.if %31 -> (!db.nullable<f64>) {
        %56 = db.null : <f64>
        scf.yield %56 : !db.nullable<f64>
      } else {
        %56 = db.div %30 : !db.nullable<f64>, %28 : f64
        scf.yield %56 : !db.nullable<f64>
      }
      %33 = db.runtime_call "Sqrt"(%32) : (!db.nullable<f64>) -> !db.nullable<f64>
      %34 = relalg.aggrfn sum @var_samp_u_3::@x2 %arg0 : !db.nullable<f64>
      %35 = relalg.aggrfn sum @var_samp_u_2::@asDouble %arg0 : !db.nullable<f64>
      %36 = relalg.aggrfn count @var_samp_u_2::@asDouble %arg0 : i64
      %37 = db.mul %35 : !db.nullable<f64>, %35 : !db.nullable<f64>
      %38 = db.cast %36 : i64 -> f64
      %39 = db.sub %38 : f64, %22 : f64
      %40 = db.div %37 : !db.nullable<f64>, %38 : f64
      %41 = db.sub %34 : !db.nullable<f64>, %40 : !db.nullable<f64>
      %42 = db.compare eq %39 : f64, %21 : f64
      %43 = scf.if %42 -> (!db.nullable<f64>) {
        %56 = db.null : <f64>
        scf.yield %56 : !db.nullable<f64>
      } else {
        %56 = db.div %41 : !db.nullable<f64>, %39 : f64
        scf.yield %56 : !db.nullable<f64>
      }
      %44 = db.runtime_call "Sqrt"(%43) : (!db.nullable<f64>) -> !db.nullable<f64>
      %45 = relalg.aggrfn sum @var_samp_u_1::@x2 %arg0 : !db.nullable<f64>
      %46 = relalg.aggrfn sum @var_samp::@asDouble %arg0 : !db.nullable<f64>
      %47 = relalg.aggrfn count @var_samp::@asDouble %arg0 : i64
      %48 = db.mul %46 : !db.nullable<f64>, %46 : !db.nullable<f64>
      %49 = db.cast %47 : i64 -> f64
      %50 = db.sub %49 : f64, %22 : f64
      %51 = db.div %48 : !db.nullable<f64>, %49 : f64
      %52 = db.sub %45 : !db.nullable<f64>, %51 : !db.nullable<f64>
      %53 = db.compare eq %50 : f64, %21 : f64
      %54 = scf.if %53 -> (!db.nullable<f64>) {
        %56 = db.null : <f64>
        scf.yield %56 : !db.nullable<f64>
      } else {
        %56 = db.div %52 : !db.nullable<f64>, %50 : f64
        scf.yield %56 : !db.nullable<f64>
      }
      %55 = db.runtime_call "Sqrt"(%54) : (!db.nullable<f64>) -> !db.nullable<f64>
      tuples.return %23, %24, %25, %34, %35, %36, %45, %46, %47 : !db.nullable<f64>, !db.nullable<f64>, i64, !db.nullable<f64>, !db.nullable<f64>, i64, !db.nullable<f64>, !db.nullable<f64>, i64
    } strategy = hash attributes {rows = 155478509.68629375 : f64}
    %19 = dbq.map %18 computes : [@tmp_attr_u_2::@stddev_samp_0({type = !db.nullable<f64>}),@tmp_attr_u_1::@stddev_samp_1({type = !db.nullable<f64>}),@tmp_attr::@stddev_samp_2({type = !db.nullable<f64>})] (%arg0: !tuples.tuple){
      %21 = db.constant(0 : i64) : f64
      %22 = db.constant(1 : i64) : f64
      %23 = tuples.getcol %arg0 @aggr_rw::@rw8 : i64
      %24 = tuples.getcol %arg0 @aggr_rw::@rw6 : !db.nullable<f64>
      %25 = tuples.getcol %arg0 @aggr_rw::@rw0 : !db.nullable<f64>
      %26 = tuples.getcol %arg0 @aggr_rw::@rw2 : i64
      %27 = tuples.getcol %arg0 @aggr_rw::@rw4 : !db.nullable<f64>
      %28 = tuples.getcol %arg0 @aggr_rw::@rw3 : !db.nullable<f64>
      %29 = tuples.getcol %arg0 @aggr_rw::@rw5 : i64
      %30 = tuples.getcol %arg0 @aggr_rw::@rw1 : !db.nullable<f64>
      %31 = tuples.getcol %arg0 @aggr_rw::@rw7 : !db.nullable<f64>
      %32 = db.cast %26 : i64 -> f64
      %33 = db.sub %32 : f64, %22 : f64
      %34 = db.compare eq %33 : f64, %21 : f64
      %35 = db.mul %30 : !db.nullable<f64>, %30 : !db.nullable<f64>
      %36 = db.div %35 : !db.nullable<f64>, %32 : f64
      %37 = db.sub %25 : !db.nullable<f64>, %36 : !db.nullable<f64>
      %38 = scf.if %34 -> (!db.nullable<f64>) {
        %56 = db.null : <f64>
        scf.yield %56 : !db.nullable<f64>
      } else {
        %56 = db.div %37 : !db.nullable<f64>, %33 : f64
        scf.yield %56 : !db.nullable<f64>
      }
      %39 = db.runtime_call "Sqrt"(%38) : (!db.nullable<f64>) -> !db.nullable<f64>
      %40 = db.cast %29 : i64 -> f64
      %41 = db.sub %40 : f64, %22 : f64
      %42 = db.compare eq %41 : f64, %21 : f64
      %43 = db.mul %27 : !db.nullable<f64>, %27 : !db.nullable<f64>
      %44 = db.div %43 : !db.nullable<f64>, %40 : f64
      %45 = db.sub %28 : !db.nullable<f64>, %44 : !db.nullable<f64>
      %46 = scf.if %42 -> (!db.nullable<f64>) {
        %56 = db.null : <f64>
        scf.yield %56 : !db.nullable<f64>
      } else {
        %56 = db.div %45 : !db.nullable<f64>, %41 : f64
        scf.yield %56 : !db.nullable<f64>
      }
      %47 = db.runtime_call "Sqrt"(%46) : (!db.nullable<f64>) -> !db.nullable<f64>
      %48 = db.cast %23 : i64 -> f64
      %49 = db.sub %48 : f64, %22 : f64
      %50 = db.compare eq %49 : f64, %21 : f64
      %51 = db.mul %31 : !db.nullable<f64>, %31 : !db.nullable<f64>
      %52 = db.div %51 : !db.nullable<f64>, %48 : f64
      %53 = db.sub %24 : !db.nullable<f64>, %52 : !db.nullable<f64>
      %54 = scf.if %50 -> (!db.nullable<f64>) {
        %56 = db.null : <f64>
        scf.yield %56 : !db.nullable<f64>
      } else {
        %56 = db.div %53 : !db.nullable<f64>, %49 : f64
        scf.yield %56 : !db.nullable<f64>
      }
      %55 = db.runtime_call "Sqrt"(%54) : (!db.nullable<f64>) -> !db.nullable<f64>
      tuples.return %39, %47, %55 : !db.nullable<f64>, !db.nullable<f64>, !db.nullable<f64>
    } attributes {rows = 155478509.68629375 : f64}
    %20 = dbq.topk 100 %19 [(@item::@i_item_id,asc),(@item::@i_item_desc,asc),(@store::@s_store_id,asc),(@store::@s_store_name,asc)] strategy = heap
    dbq.result %20 [@item::@i_item_id,@item::@i_item_desc,@store::@s_store_id,@store::@s_store_name,@tmp_attr_u_2::@stddev_samp_0,@tmp_attr_u_1::@stddev_samp_1,@tmp_attr::@stddev_samp_2] => ["i_item_id", "i_item_desc", "s_store_id", "s_store_name", "store_sales_profit", "store_returns_loss", "catalog_sales_profit"] : !subop.local_table<[i_item_id$0 : !db.char<16>, i_item_desc$0 : !db.nullable<!db.string>, s_store_id$0 : !db.char<16>, s_store_name$0 : !db.nullable<!db.string>, stddev_samp_0$0 : !db.nullable<f64>, stddev_samp_1$0 : !db.nullable<f64>, stddev_samp_2$0 : !db.nullable<f64>], ["i_item_id", "i_item_desc", "s_store_id", "s_store_name", "store_sales_profit", "store_returns_loss", "catalog_sales_profit"]> {result_id = 0 : i32}
    return
  }
}

