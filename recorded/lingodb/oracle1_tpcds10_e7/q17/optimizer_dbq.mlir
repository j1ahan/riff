module {
  dbq.table @catalog_sales {columns = {cs_bill_customer_sk = i32, cs_item_sk = i32, cs_quantity = !db.nullable<i32>, cs_sold_date_sk = i32}, indexes = {catalog_sales.pk = ["cs_item_sk", "cs_order_number"]}}
  dbq.table @date_dim {columns = {d_date_sk = i32}, indexes = {date_dim.pk = ["d_date_sk"]}}
  dbq.table @item {columns = {i_item_desc = !db.nullable<!db.string>, i_item_id = !db.char<16>, i_item_sk = i32}, indexes = {item.pk = ["i_item_sk"]}}
  dbq.table @store {columns = {s_state = !db.nullable<!db.char<2>>, s_store_sk = i32}, indexes = {store.pk = ["s_store_sk"]}}
  dbq.table @store_returns {columns = {sr_customer_sk = i32, sr_item_sk = i32, sr_return_quantity = !db.nullable<i32>, sr_returned_date_sk = i32, sr_ticket_number = i32}, indexes = {store_returns.pk = ["sr_item_sk", "sr_ticket_number"]}}
  dbq.table @store_sales {columns = {ss_customer_sk = i32, ss_item_sk = i32, ss_quantity = !db.nullable<i32>, ss_sold_date_sk = i32, ss_store_sk = i32, ss_ticket_number = i32}, indexes = {store_sales.pk = ["ss_item_sk", "ss_ticket_number"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_store_sk not null", "ss_customer_sk not null", "ss_sold_date_sk not null", "ss_store_sk not null", "ss_customer_sk not null"], rows = 26888425.19140625 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk__notnull({type = i32}), ss_item_sk => @store_sales::@ss_item_sk({type = i32}), ss_quantity => @store_sales::@ss_quantity({type = !db.nullable<i32>}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32}), ss_store_sk => @store_sales::@ss_store_sk__notnull({type = i32}), ss_ticket_number => @store_sales::@ss_ticket_number({type = i32})} datasource: "0000FEFF00000600000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000073735F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000073735F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["sr_customer_sk not null", "sr_returned_date_sk not null", "sr_customer_sk not null", "sr_customer_sk not null", "sr_returned_date_sk not null", "sr_customer_sk not null"], rows = 2723797.890625 : f64, table_identifier = "store_returns", total_rows = 0x4145F01400000000 : f64} strategy = full columns: {sr_customer_sk => @store_returns::@sr_customer_sk__notnull({type = i32}), sr_item_sk => @store_returns::@sr_item_sk({type = i32}), sr_return_quantity => @store_returns::@sr_return_quantity({type = !db.nullable<i32>}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk__notnull({type = i32}), sr_ticket_number => @store_returns::@sr_ticket_number({type = i32})} datasource: "0000FEFF00000600000000000000FEFF00000E0000000000000073725F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000073725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000073725F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000073725F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000073725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000073725F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["cs_bill_customer_sk not null", "cs_sold_date_sk not null", "cs_bill_customer_sk not null", "cs_sold_date_sk not null"], rows = 14246559.954101563 : f64, table_identifier = "catalog_sales", total_rows = 0x416B77DDA0000000 : f64} strategy = full columns: {cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk__notnull({type = i32}), cs_item_sk => @catalog_sales::@cs_item_sk({type = i32}), cs_quantity => @catalog_sales::@cs_quantity({type = !db.nullable<i32>}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF0000130000000000000063735F62696C6C5F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000063735F62696C6C5F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000063735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.scan  {pushdown = ["d_quarter_name not null", "d_quarter_name in ('2000Q1', '2000Q2', '2000Q3')", "d_quarter_name not null", "d_quarter_name not null"], rows = 214.0107421875 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @d2::@d_date_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000E00000000000000645F717561727465725F6E616D6500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E00000000000000645F717561727465725F6E616D6500000100000000000000000001000200070200030001000000000000000300040000000000000000000400050000000000000000000500060003000000000000000600000000000000323030305131060000000000000032303030513206000000000000003230303051330600FFFFFEFF00000E00000000000000645F717561727465725F6E616D6500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E00000000000000645F717561727465725F6E616D6500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.join inner %3, %1  on [@d2::@d_date_sk] = [@store_returns::@sr_returned_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7979.8766326904296 : f64}
    %5 = dbq.scan  {rows = 1.020000e+02 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_state => @store::@s_state({type = !db.nullable<!db.char<2>>}), s_store_sk => @store::@s_store_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %6 = dbq.scan  {pushdown = ["d_quarter_name not null", "d_quarter_name == '2000Q1'", "d_quarter_name not null", "d_quarter_name not null"], rows = 142.673828125 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @d1::@d_date_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000E00000000000000645F717561727465725F6E616D6500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E00000000000000645F717561727465725F6E616D6500000100000000000000000001000200000200030000000000000000000300040006000000000000003230303051310400050000000000000000000500060000000000000000000600FFFFFEFF00000E00000000000000645F717561727465725F6E616D6500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E00000000000000645F717561727465725F6E616D6500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.join inner %6, %0  on [@d1::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 52516.455451965332 : f64}
    %8 = dbq.join inner %5, %7  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 52516.455451965332 : f64}
    %9 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_item_desc => @item::@i_item_desc({type = !db.nullable<!db.string>}), i_item_id => @item::@i_item_id({type = !db.char<16>}), i_item_sk => @item::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %10 = dbq.join inner %8, %9  on [@store_sales::@ss_item_sk] = [@item::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 52516.455451965332 : f64}
    %11 = dbq.join inner %4, %10  on [@store_returns::@sr_item_sk,@store_returns::@sr_customer_sk__notnull,@store_returns::@sr_ticket_number] = [@store_sales::@ss_item_sk,@store_sales::@ss_customer_sk__notnull,@store_sales::@ss_ticket_number] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 419074.83569286618 : f64}
    %12 = dbq.scan  {pushdown = ["d_quarter_name not null", "d_quarter_name in ('2000Q1', '2000Q2', '2000Q3')", "d_quarter_name not null", "d_quarter_name not null"], rows = 214.0107421875 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @d3::@d_date_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000E00000000000000645F717561727465725F6E616D6500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E00000000000000645F717561727465725F6E616D6500000100000000000000000001000200070200030001000000000000000300040000000000000000000400050000000000000000000500060003000000000000000600000000000000323030305131060000000000000032303030513206000000000000003230303051330600FFFFFEFF00000E00000000000000645F717561727465725F6E616D6500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E00000000000000645F717561727465725F6E616D6500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %13 = dbq.join inner %12, %2  on [@d3::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 41737.968615531921 : f64}
    %14 = dbq.join inner %13, %11  on [@catalog_sales::@cs_bill_customer_sk__notnull,@catalog_sales::@cs_item_sk] = [@store_returns::@sr_customer_sk__notnull,@store_returns::@sr_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 174913323.39708048 : f64}
    %15 = dbq.map %14 computes : [@var_samp_u_5::@x2({type = !db.nullable<f64>}),@var_samp_u_4::@asDouble({type = !db.nullable<f64>})] (%arg0: !tuples.tuple){
      %22 = tuples.getcol %arg0 @store_sales::@ss_quantity : !db.nullable<i32>
      %23 = db.cast %22 : !db.nullable<i32> -> !db.nullable<f64>
      %24 = db.mul %23 : !db.nullable<f64>, %23 : !db.nullable<f64>
      tuples.return %24, %23 : !db.nullable<f64>, !db.nullable<f64>
    } attributes {rows = 174913323.39708048 : f64}
    %16 = dbq.map %15 computes : [@var_samp_u_3::@x2({type = !db.nullable<f64>}),@var_samp_u_2::@asDouble({type = !db.nullable<f64>})] (%arg0: !tuples.tuple){
      %22 = tuples.getcol %arg0 @store_returns::@sr_return_quantity : !db.nullable<i32>
      %23 = db.cast %22 : !db.nullable<i32> -> !db.nullable<f64>
      %24 = db.mul %23 : !db.nullable<f64>, %23 : !db.nullable<f64>
      tuples.return %24, %23 : !db.nullable<f64>, !db.nullable<f64>
    } attributes {rows = 174913323.39708048 : f64}
    %17 = dbq.map %16 computes : [@var_samp_u_1::@x2({type = !db.nullable<f64>}),@var_samp::@asDouble({type = !db.nullable<f64>})] (%arg0: !tuples.tuple){
      %22 = tuples.getcol %arg0 @catalog_sales::@cs_quantity : !db.nullable<i32>
      %23 = db.cast %22 : !db.nullable<i32> -> !db.nullable<f64>
      %24 = db.mul %23 : !db.nullable<f64>, %23 : !db.nullable<f64>
      tuples.return %24, %23 : !db.nullable<f64>, !db.nullable<f64>
    } attributes {rows = 174913323.39708048 : f64}
    %18 = dbq.aggregate %17 [@item::@i_item_id,@item::@i_item_desc,@store::@s_state] computes : [@tmp_attr_u_8::@count_0({type = i64}),@tmp_attr_u_3::@count_6({type = i64}),@tmp_attr_u_5::@count_12({type = i64}),@aggr_rw::@rw0({type = !db.nullable<i32>}),@aggr_rw::@rw1({type = i64}),@aggr_rw::@rw2({type = !db.nullable<f64>}),@aggr_rw::@rw3({type = !db.nullable<f64>}),@aggr_rw::@rw4({type = i64}),@aggr_rw::@rw5({type = !db.nullable<i32>}),@aggr_rw::@rw6({type = i64}),@aggr_rw::@rw7({type = !db.nullable<f64>}),@aggr_rw::@rw8({type = !db.nullable<f64>}),@aggr_rw::@rw9({type = i64}),@aggr_rw::@rw10({type = !db.nullable<i32>}),@aggr_rw::@rw11({type = i64}),@aggr_rw::@rw12({type = !db.nullable<f64>}),@aggr_rw::@rw13({type = !db.nullable<f64>}),@aggr_rw::@rw14({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %22 = db.constant(0 : i64) : f64
      %23 = db.constant(1 : i64) : f64
      %24 = relalg.aggrfn count @store_sales::@ss_quantity %arg0 : i64
      %25 = relalg.aggrfn sum @store_sales::@ss_quantity %arg0 : !db.nullable<i32>
      %26 = relalg.aggrfn sum @var_samp_u_5::@x2 %arg0 : !db.nullable<f64>
      %27 = relalg.aggrfn sum @var_samp_u_4::@asDouble %arg0 : !db.nullable<f64>
      %28 = relalg.aggrfn count @var_samp_u_4::@asDouble %arg0 : i64
      %29 = db.mul %27 : !db.nullable<f64>, %27 : !db.nullable<f64>
      %30 = db.cast %28 : i64 -> f64
      %31 = db.sub %30 : f64, %23 : f64
      %32 = db.div %29 : !db.nullable<f64>, %30 : f64
      %33 = db.sub %26 : !db.nullable<f64>, %32 : !db.nullable<f64>
      %34 = db.compare eq %31 : f64, %22 : f64
      %35 = scf.if %34 -> (!db.nullable<f64>) {
        %63 = db.null : <f64>
        scf.yield %63 : !db.nullable<f64>
      } else {
        %63 = db.div %33 : !db.nullable<f64>, %31 : f64
        scf.yield %63 : !db.nullable<f64>
      }
      %36 = db.runtime_call "Sqrt"(%35) : (!db.nullable<f64>) -> !db.nullable<f64>
      %37 = relalg.aggrfn count @store_returns::@sr_return_quantity %arg0 : i64
      %38 = relalg.aggrfn sum @store_returns::@sr_return_quantity %arg0 : !db.nullable<i32>
      %39 = relalg.aggrfn sum @var_samp_u_3::@x2 %arg0 : !db.nullable<f64>
      %40 = relalg.aggrfn sum @var_samp_u_2::@asDouble %arg0 : !db.nullable<f64>
      %41 = relalg.aggrfn count @var_samp_u_2::@asDouble %arg0 : i64
      %42 = db.mul %40 : !db.nullable<f64>, %40 : !db.nullable<f64>
      %43 = db.cast %41 : i64 -> f64
      %44 = db.sub %43 : f64, %23 : f64
      %45 = db.div %42 : !db.nullable<f64>, %43 : f64
      %46 = db.sub %39 : !db.nullable<f64>, %45 : !db.nullable<f64>
      %47 = db.compare eq %44 : f64, %22 : f64
      %48 = scf.if %47 -> (!db.nullable<f64>) {
        %63 = db.null : <f64>
        scf.yield %63 : !db.nullable<f64>
      } else {
        %63 = db.div %46 : !db.nullable<f64>, %44 : f64
        scf.yield %63 : !db.nullable<f64>
      }
      %49 = db.runtime_call "Sqrt"(%48) : (!db.nullable<f64>) -> !db.nullable<f64>
      %50 = relalg.aggrfn count @catalog_sales::@cs_quantity %arg0 : i64
      %51 = relalg.aggrfn sum @catalog_sales::@cs_quantity %arg0 : !db.nullable<i32>
      %52 = relalg.aggrfn sum @var_samp_u_1::@x2 %arg0 : !db.nullable<f64>
      %53 = relalg.aggrfn sum @var_samp::@asDouble %arg0 : !db.nullable<f64>
      %54 = relalg.aggrfn count @var_samp::@asDouble %arg0 : i64
      %55 = db.mul %53 : !db.nullable<f64>, %53 : !db.nullable<f64>
      %56 = db.cast %54 : i64 -> f64
      %57 = db.sub %56 : f64, %23 : f64
      %58 = db.div %55 : !db.nullable<f64>, %56 : f64
      %59 = db.sub %52 : !db.nullable<f64>, %58 : !db.nullable<f64>
      %60 = db.compare eq %57 : f64, %22 : f64
      %61 = scf.if %60 -> (!db.nullable<f64>) {
        %63 = db.null : <f64>
        scf.yield %63 : !db.nullable<f64>
      } else {
        %63 = db.div %59 : !db.nullable<f64>, %57 : f64
        scf.yield %63 : !db.nullable<f64>
      }
      %62 = db.runtime_call "Sqrt"(%61) : (!db.nullable<f64>) -> !db.nullable<f64>
      tuples.return %24, %37, %50, %25, %24, %26, %27, %28, %38, %37, %39, %40, %41, %51, %50, %52, %53, %54 : i64, i64, i64, !db.nullable<i32>, i64, !db.nullable<f64>, !db.nullable<f64>, i64, !db.nullable<i32>, i64, !db.nullable<f64>, !db.nullable<f64>, i64, !db.nullable<i32>, i64, !db.nullable<f64>, !db.nullable<f64>, i64
    } strategy = hash attributes {rows = 174913323.39708048 : f64}
    %19 = dbq.map %18 computes : [@tmp_attr_u_6::@avg_1({type = !db.nullable<!db.decimal<38, 19>>}),@tmp_attr_u_4::@stddev_samp_2({type = !db.nullable<f64>}),@tmp_attr_u_2::@avg_7({type = !db.nullable<!db.decimal<38, 19>>}),@tmp_attr_u_1::@stddev_samp_8({type = !db.nullable<f64>}),@tmp_attr::@avg_13({type = !db.nullable<!db.decimal<38, 19>>}),@tmp_attr_u_7::@stddev_samp_14({type = !db.nullable<f64>})] (%arg0: !tuples.tuple){
      %22 = db.constant(0 : i64) : f64
      %23 = db.constant(1 : i64) : f64
      %24 = tuples.getcol %arg0 @aggr_rw::@rw3 : !db.nullable<f64>
      %25 = tuples.getcol %arg0 @aggr_rw::@rw7 : !db.nullable<f64>
      %26 = tuples.getcol %arg0 @aggr_rw::@rw14 : i64
      %27 = tuples.getcol %arg0 @aggr_rw::@rw6 : i64
      %28 = tuples.getcol %arg0 @aggr_rw::@rw9 : i64
      %29 = tuples.getcol %arg0 @aggr_rw::@rw10 : !db.nullable<i32>
      %30 = tuples.getcol %arg0 @aggr_rw::@rw4 : i64
      %31 = tuples.getcol %arg0 @aggr_rw::@rw11 : i64
      %32 = tuples.getcol %arg0 @aggr_rw::@rw5 : !db.nullable<i32>
      %33 = tuples.getcol %arg0 @aggr_rw::@rw1 : i64
      %34 = tuples.getcol %arg0 @aggr_rw::@rw0 : !db.nullable<i32>
      %35 = tuples.getcol %arg0 @aggr_rw::@rw12 : !db.nullable<f64>
      %36 = tuples.getcol %arg0 @aggr_rw::@rw13 : !db.nullable<f64>
      %37 = tuples.getcol %arg0 @aggr_rw::@rw8 : !db.nullable<f64>
      %38 = tuples.getcol %arg0 @aggr_rw::@rw2 : !db.nullable<f64>
      %39 = db.cast %34 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %40 = db.cast %33 : i64 -> !db.decimal<19, 0>
      %41 = db.div %39 : !db.nullable<!db.decimal<19, 0>>, %40 : !db.decimal<19, 0>
      %42 = db.cast %30 : i64 -> f64
      %43 = db.sub %42 : f64, %23 : f64
      %44 = db.compare eq %43 : f64, %22 : f64
      %45 = db.mul %24 : !db.nullable<f64>, %24 : !db.nullable<f64>
      %46 = db.div %45 : !db.nullable<f64>, %42 : f64
      %47 = db.sub %38 : !db.nullable<f64>, %46 : !db.nullable<f64>
      %48 = scf.if %44 -> (!db.nullable<f64>) {
        %72 = db.null : <f64>
        scf.yield %72 : !db.nullable<f64>
      } else {
        %72 = db.div %47 : !db.nullable<f64>, %43 : f64
        scf.yield %72 : !db.nullable<f64>
      }
      %49 = db.runtime_call "Sqrt"(%48) : (!db.nullable<f64>) -> !db.nullable<f64>
      %50 = db.cast %32 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %51 = db.cast %27 : i64 -> !db.decimal<19, 0>
      %52 = db.div %50 : !db.nullable<!db.decimal<19, 0>>, %51 : !db.decimal<19, 0>
      %53 = db.cast %28 : i64 -> f64
      %54 = db.sub %53 : f64, %23 : f64
      %55 = db.compare eq %54 : f64, %22 : f64
      %56 = db.mul %37 : !db.nullable<f64>, %37 : !db.nullable<f64>
      %57 = db.div %56 : !db.nullable<f64>, %53 : f64
      %58 = db.sub %25 : !db.nullable<f64>, %57 : !db.nullable<f64>
      %59 = scf.if %55 -> (!db.nullable<f64>) {
        %72 = db.null : <f64>
        scf.yield %72 : !db.nullable<f64>
      } else {
        %72 = db.div %58 : !db.nullable<f64>, %54 : f64
        scf.yield %72 : !db.nullable<f64>
      }
      %60 = db.runtime_call "Sqrt"(%59) : (!db.nullable<f64>) -> !db.nullable<f64>
      %61 = db.cast %29 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %62 = db.cast %31 : i64 -> !db.decimal<19, 0>
      %63 = db.div %61 : !db.nullable<!db.decimal<19, 0>>, %62 : !db.decimal<19, 0>
      %64 = db.cast %26 : i64 -> f64
      %65 = db.sub %64 : f64, %23 : f64
      %66 = db.compare eq %65 : f64, %22 : f64
      %67 = db.mul %36 : !db.nullable<f64>, %36 : !db.nullable<f64>
      %68 = db.div %67 : !db.nullable<f64>, %64 : f64
      %69 = db.sub %35 : !db.nullable<f64>, %68 : !db.nullable<f64>
      %70 = scf.if %66 -> (!db.nullable<f64>) {
        %72 = db.null : <f64>
        scf.yield %72 : !db.nullable<f64>
      } else {
        %72 = db.div %69 : !db.nullable<f64>, %65 : f64
        scf.yield %72 : !db.nullable<f64>
      }
      %71 = db.runtime_call "Sqrt"(%70) : (!db.nullable<f64>) -> !db.nullable<f64>
      tuples.return %41, %49, %52, %60, %63, %71 : !db.nullable<!db.decimal<38, 19>>, !db.nullable<f64>, !db.nullable<!db.decimal<38, 19>>, !db.nullable<f64>, !db.nullable<!db.decimal<38, 19>>, !db.nullable<f64>
    } attributes {rows = 174913323.39708048 : f64}
    %20 = dbq.map %19 computes : [@map_u_3::@tmp_attr_u_9({type = !db.nullable<f64>}),@map_u_3::@tmp_attr_u_10({type = !db.nullable<f64>}),@map_u_3::@tmp_attr_u_11({type = !db.nullable<f64>})] (%arg0: !tuples.tuple){
      %22 = tuples.getcol %arg0 @tmp_attr_u_4::@stddev_samp_2 : !db.nullable<f64>
      %23 = tuples.getcol %arg0 @tmp_attr_u_6::@avg_1 : !db.nullable<!db.decimal<38, 19>>
      %24 = db.cast %23 : !db.nullable<!db.decimal<38, 19>> -> !db.nullable<f64>
      %25 = db.div %22 : !db.nullable<f64>, %24 : !db.nullable<f64>
      %26 = tuples.getcol %arg0 @tmp_attr_u_1::@stddev_samp_8 : !db.nullable<f64>
      %27 = tuples.getcol %arg0 @tmp_attr_u_2::@avg_7 : !db.nullable<!db.decimal<38, 19>>
      %28 = db.cast %27 : !db.nullable<!db.decimal<38, 19>> -> !db.nullable<f64>
      %29 = db.div %26 : !db.nullable<f64>, %28 : !db.nullable<f64>
      %30 = tuples.getcol %arg0 @tmp_attr_u_7::@stddev_samp_14 : !db.nullable<f64>
      %31 = tuples.getcol %arg0 @tmp_attr::@avg_13 : !db.nullable<!db.decimal<38, 19>>
      %32 = db.cast %31 : !db.nullable<!db.decimal<38, 19>> -> !db.nullable<f64>
      %33 = db.div %30 : !db.nullable<f64>, %32 : !db.nullable<f64>
      tuples.return %25, %29, %33 : !db.nullable<f64>, !db.nullable<f64>, !db.nullable<f64>
    } attributes {rows = 174913323.39708048 : f64}
    %21 = dbq.topk 100 %20 [(@item::@i_item_id,asc),(@item::@i_item_desc,asc),(@store::@s_state,asc)] strategy = heap
    dbq.result %21 [@item::@i_item_id,@item::@i_item_desc,@store::@s_state,@tmp_attr_u_8::@count_0,@tmp_attr_u_6::@avg_1,@tmp_attr_u_4::@stddev_samp_2,@map_u_3::@tmp_attr_u_9,@tmp_attr_u_3::@count_6,@tmp_attr_u_2::@avg_7,@tmp_attr_u_1::@stddev_samp_8,@map_u_3::@tmp_attr_u_10,@tmp_attr_u_5::@count_12,@tmp_attr::@avg_13,@tmp_attr_u_7::@stddev_samp_14,@map_u_3::@tmp_attr_u_11] => ["i_item_id", "i_item_desc", "s_state", "store_sales_quantitycount", "store_sales_quantityave", "store_sales_quantitystdev", "store_sales_quantitycov", "store_returns_quantitycount", "store_returns_quantityave", "store_returns_quantitystdev", "store_returns_quantitycov", "catalog_sales_quantitycount", "catalog_sales_quantityave", "catalog_sales_quantitystdev", "catalog_sales_quantitycov"] : !subop.local_table<[i_item_id$0 : !db.char<16>, i_item_desc$0 : !db.nullable<!db.string>, s_state$0 : !db.nullable<!db.char<2>>, count_0$0 : i64, avg_1$0 : !db.nullable<!db.decimal<38, 19>>, stddev_samp_2$0 : !db.nullable<f64>, tmp_attr_u_9$0 : !db.nullable<f64>, count_6$0 : i64, avg_7$0 : !db.nullable<!db.decimal<38, 19>>, stddev_samp_8$0 : !db.nullable<f64>, tmp_attr_u_10$0 : !db.nullable<f64>, count_12$0 : i64, avg_13$0 : !db.nullable<!db.decimal<38, 19>>, stddev_samp_14$0 : !db.nullable<f64>, tmp_attr_u_11$0 : !db.nullable<f64>], ["i_item_id", "i_item_desc", "s_state", "store_sales_quantitycount", "store_sales_quantityave", "store_sales_quantitystdev", "store_sales_quantitycov", "store_returns_quantitycount", "store_returns_quantityave", "store_returns_quantitystdev", "store_returns_quantitycov", "catalog_sales_quantitycount", "catalog_sales_quantityave", "catalog_sales_quantitystdev", "catalog_sales_quantitycov"]> {result_id = 0 : i32}
    return
  }
}

