module {
  dbq.table @date_dim {columns = {d_date_sk = i32, d_moy = i32}, indexes = {date_dim.pk = ["d_date_sk"]}}
  dbq.table @inventory {columns = {inv_date_sk = i32, inv_item_sk = i32, inv_quantity_on_hand = !db.nullable<i32>, inv_warehouse_sk = i32}, indexes = {inventory.pk = ["inv_date_sk", "inv_item_sk", "inv_warehouse_sk"]}}
  dbq.table @item {columns = {i_item_sk = i32}, indexes = {item.pk = ["i_item_sk"]}}
  dbq.table @warehouse {columns = {w_warehouse_name = !db.nullable<!db.string>, w_warehouse_sk = i32}, indexes = {warehouse.pk = ["w_warehouse_sk"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1.331100e+08 : f64, table_identifier = "inventory", total_rows = 1.331100e+08 : f64} strategy = full columns: {inv_date_sk => @inventory::@inv_date_sk({type = i32}), inv_item_sk => @inventory::@inv_item_sk({type = i32}), inv_quantity_on_hand => @inventory::@inv_quantity_on_hand({type = !db.nullable<i32>}), inv_warehouse_sk => @inventory::@inv_warehouse_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {rows = 1.020000e+05 : f64, table_identifier = "item", total_rows = 1.020000e+05 : f64} strategy = full columns: {i_item_sk => @item::@i_item_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.scan  {rows = 1.000000e+01 : f64, table_identifier = "warehouse", total_rows = 1.000000e+01 : f64} strategy = full columns: {w_warehouse_name => @warehouse::@w_warehouse_name({type = !db.nullable<!db.string>}), w_warehouse_sk => @warehouse::@w_warehouse_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.scan  {pushdown = ["d_year not null", "d_year == 1998", "d_year not null", "d_year not null", "d_moy not null"], rows = 356.6845703125 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32}), d_moy => @date_dim::@d_moy__notnull({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400CE070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.join inner %3, %0  on [@date_dim::@d_date_sk] = [@inventory::@inv_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 665103.56062369095 : f64}
    %5 = dbq.join inner %1, %4  on [@item::@i_item_sk] = [@inventory::@inv_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 665103.56062369095 : f64}
    %6 = dbq.join inner %2, %5  on [@warehouse::@w_warehouse_sk] = [@inventory::@inv_warehouse_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 665103.56062369095 : f64}
    %7 = dbq.map %6 computes : [@var_samp_u_1::@x2({type = !db.nullable<f64>}),@var_samp::@asDouble({type = !db.nullable<f64>})] (%arg0: !tuples.tuple){
      %21 = tuples.getcol %arg0 @inventory::@inv_quantity_on_hand : !db.nullable<i32>
      %22 = db.cast %21 : !db.nullable<i32> -> !db.nullable<f64>
      %23 = db.mul %22 : !db.nullable<f64>, %22 : !db.nullable<f64>
      tuples.return %23, %22 : !db.nullable<f64>, !db.nullable<f64>
    } attributes {rows = 665103.56062369095 : f64}
    %8 = dbq.aggregate %7 [@date_dim::@d_moy__notnull,@warehouse::@w_warehouse_sk,@item::@i_item_sk] computes : [@aggr_rw::@rw0({type = !db.nullable<f64>}),@aggr_rw::@rw1({type = !db.nullable<f64>}),@aggr_rw::@rw2({type = i64}),@aggr_rw::@rw3({type = !db.nullable<i32>}),@aggr_rw::@rw4({type = i64}),@aggr::@w_warehouse_name({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %21 = db.constant(0 : i64) : f64
      %22 = db.constant(1 : i64) : f64
      %23 = relalg.aggrfn sum @var_samp_u_1::@x2 %arg0 : !db.nullable<f64>
      %24 = relalg.aggrfn sum @var_samp::@asDouble %arg0 : !db.nullable<f64>
      %25 = relalg.aggrfn count @var_samp::@asDouble %arg0 : i64
      %26 = db.mul %24 : !db.nullable<f64>, %24 : !db.nullable<f64>
      %27 = db.cast %25 : i64 -> f64
      %28 = db.sub %27 : f64, %22 : f64
      %29 = db.div %26 : !db.nullable<f64>, %27 : f64
      %30 = db.sub %23 : !db.nullable<f64>, %29 : !db.nullable<f64>
      %31 = db.compare eq %28 : f64, %21 : f64
      %32 = scf.if %31 -> (!db.nullable<f64>) {
        %37 = db.null : <f64>
        scf.yield %37 : !db.nullable<f64>
      } else {
        %37 = db.div %30 : !db.nullable<f64>, %28 : f64
        scf.yield %37 : !db.nullable<f64>
      }
      %33 = db.runtime_call "Sqrt"(%32) : (!db.nullable<f64>) -> !db.nullable<f64>
      %34 = relalg.aggrfn sum @inventory::@inv_quantity_on_hand %arg0 : !db.nullable<i32>
      %35 = relalg.aggrfn count @inventory::@inv_quantity_on_hand %arg0 : i64
      %36 = relalg.aggrfn any @warehouse::@w_warehouse_name %arg0 : !db.nullable<!db.string>
      tuples.return %23, %24, %25, %34, %35, %36 : !db.nullable<f64>, !db.nullable<f64>, i64, !db.nullable<i32>, i64, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 665103.56062369095 : f64}
    %9 = dbq.map %8 computes : [@tmp_attr_u_1::@stddev_samp_0({type = !db.nullable<f64>}),@tmp_attr::@avg_1({type = !db.nullable<!db.decimal<38, 19>>})] (%arg0: !tuples.tuple){
      %21 = db.constant(0 : i64) : f64
      %22 = db.constant(1 : i64) : f64
      %23 = tuples.getcol %arg0 @aggr_rw::@rw1 : !db.nullable<f64>
      %24 = tuples.getcol %arg0 @aggr_rw::@rw0 : !db.nullable<f64>
      %25 = tuples.getcol %arg0 @aggr_rw::@rw2 : i64
      %26 = tuples.getcol %arg0 @aggr_rw::@rw3 : !db.nullable<i32>
      %27 = tuples.getcol %arg0 @aggr_rw::@rw4 : i64
      %28 = db.cast %25 : i64 -> f64
      %29 = db.sub %28 : f64, %22 : f64
      %30 = db.compare eq %29 : f64, %21 : f64
      %31 = db.mul %23 : !db.nullable<f64>, %23 : !db.nullable<f64>
      %32 = db.div %31 : !db.nullable<f64>, %28 : f64
      %33 = db.sub %24 : !db.nullable<f64>, %32 : !db.nullable<f64>
      %34 = scf.if %30 -> (!db.nullable<f64>) {
        %39 = db.null : <f64>
        scf.yield %39 : !db.nullable<f64>
      } else {
        %39 = db.div %33 : !db.nullable<f64>, %29 : f64
        scf.yield %39 : !db.nullable<f64>
      }
      %35 = db.runtime_call "Sqrt"(%34) : (!db.nullable<f64>) -> !db.nullable<f64>
      %36 = db.cast %26 : !db.nullable<i32> -> !db.nullable<!db.decimal<19, 0>>
      %37 = db.cast %27 : i64 -> !db.decimal<19, 0>
      %38 = db.div %36 : !db.nullable<!db.decimal<19, 0>>, %37 : !db.decimal<19, 0>
      tuples.return %35, %38 : !db.nullable<f64>, !db.nullable<!db.decimal<38, 19>>
    } attributes {rows = 665103.56062369095 : f64}
    %10 = dbq.filter %9 (%arg0: !tuples.tuple){
      %21 = db.constant(0.000000e+00 : f64) : f64
      %22 = db.constant(1 : i32) : f64
      %23 = db.constant(0 : i32) : !db.decimal<38, 19>
      %24 = tuples.getcol %arg0 @tmp_attr::@avg_1 : !db.nullable<!db.decimal<38, 19>>
      %25 = db.compare eq %23 : !db.decimal<38, 19>, %24 : !db.nullable<!db.decimal<38, 19>>
      %26 = db.derive_truth %25 : !db.nullable<i1>
      %27 = scf.if %26 -> (!db.nullable<f64>) {
        %29 = db.as_nullable %21 : f64 -> <f64>
        scf.yield %29 : !db.nullable<f64>
      } else {
        %29 = tuples.getcol %arg0 @tmp_attr_u_1::@stddev_samp_0 : !db.nullable<f64>
        %30 = db.cast %24 : !db.nullable<!db.decimal<38, 19>> -> !db.nullable<f64>
        %31 = db.div %29 : !db.nullable<f64>, %30 : !db.nullable<f64>
        scf.yield %31 : !db.nullable<f64>
      }
      %28 = db.compare gt %27 : !db.nullable<f64>, %22 : f64
      tuples.return %28 : !db.nullable<i1>
    } attributes {evaluationCost = 1.001000e+03 : f64, rows = 166275.89015592274 : f64}
    %11 = dbq.map %10 computes : [@map_u_7::@tmp_attr_u_2({type = !db.nullable<f64>})] (%arg0: !tuples.tuple){
      %21 = db.constant(0 : i32) : !db.decimal<38, 19>
      %22 = tuples.getcol %arg0 @tmp_attr::@avg_1 : !db.nullable<!db.decimal<38, 19>>
      %23 = db.compare eq %21 : !db.decimal<38, 19>, %22 : !db.nullable<!db.decimal<38, 19>>
      %24 = db.derive_truth %23 : !db.nullable<i1>
      %25 = scf.if %24 -> (!db.nullable<f64>) {
        %26 = db.null : <f64>
        scf.yield %26 : !db.nullable<f64>
      } else {
        %26 = tuples.getcol %arg0 @tmp_attr_u_1::@stddev_samp_0 : !db.nullable<f64>
        %27 = db.cast %22 : !db.nullable<!db.decimal<38, 19>> -> !db.nullable<f64>
        %28 = db.div %26 : !db.nullable<f64>, %27 : !db.nullable<f64>
        scf.yield %28 : !db.nullable<f64>
      }
      tuples.return %25 : !db.nullable<f64>
    } attributes {rows = 166275.89015592274 : f64}
    %12:2 = dbq.tmp %11 [@item::@i_item_sk,@aggr::@w_warehouse_name,@tmp_attr_u_1::@stddev_samp_0,@warehouse::@w_warehouse_sk,@date_dim::@d_moy__notnull,@tmp_attr::@avg_1,@map_u_7::@tmp_attr_u_2] -> !tuples.tuplestream, !tuples.tuplestream
    %13 = dbq.filter %12#1 (%arg0: !tuples.tuple){
      %21 = db.constant(4 : i32) : i32
      %22 = tuples.getcol %arg0 @date_dim::@d_moy__notnull : i32
      %23 = db.compare eq %22 : i32, %21 : i32
      tuples.return %23 : i1
    } attributes {evaluationCost = 2.000000e+00 : f64, rows = 166275.89015592274 : f64}
    %14 = dbq.rename %13 renamed : [@inv_u_7::@w_warehouse_name({type = !db.nullable<!db.string>})=[@aggr::@w_warehouse_name],@inv_u_8::@w_warehouse_sk({type = i32})=[@warehouse::@w_warehouse_sk],@inv_u_9::@i_item_sk({type = i32})=[@item::@i_item_sk],@inv_u_10::@d_moy__notnull({type = i32})=[@date_dim::@d_moy__notnull],@inv_u_11::@stddev_samp_0({type = !db.nullable<f64>})=[@tmp_attr_u_1::@stddev_samp_0],@inv_u_12::@avg_1({type = !db.nullable<!db.decimal<38, 19>>})=[@tmp_attr::@avg_1],@inv_u_13::@tmp_attr_u_2({type = !db.nullable<f64>})=[@map_u_7::@tmp_attr_u_2]] attributes {rows = 166275.89015592274 : f64}
    %15 = dbq.filter %12#0 (%arg0: !tuples.tuple){
      %21 = db.constant(5 : i32) : i32
      %22 = tuples.getcol %arg0 @date_dim::@d_moy__notnull : i32
      %23 = db.compare eq %22 : i32, %21 : i32
      tuples.return %23 : i1
    } attributes {evaluationCost = 2.000000e+00 : f64, rows = 166275.89015592274 : f64}
    %16 = dbq.rename %15 renamed : [@inv_u_14::@w_warehouse_name({type = !db.nullable<!db.string>})=[@aggr::@w_warehouse_name],@inv_u_15::@w_warehouse_sk({type = i32})=[@warehouse::@w_warehouse_sk],@inv_u_16::@i_item_sk({type = i32})=[@item::@i_item_sk],@inv_u_17::@d_moy__notnull({type = i32})=[@date_dim::@d_moy__notnull],@inv_u_18::@stddev_samp_0({type = !db.nullable<f64>})=[@tmp_attr_u_1::@stddev_samp_0],@inv_u_19::@avg_1({type = !db.nullable<!db.decimal<38, 19>>})=[@tmp_attr::@avg_1],@inv_u_20::@tmp_attr_u_2({type = !db.nullable<f64>})=[@map_u_7::@tmp_attr_u_2]] attributes {rows = 166275.89015592274 : f64}
    %17 = dbq.join inner %14, %16  on [@inv_u_9::@i_item_sk,@inv_u_8::@w_warehouse_sk] = [@inv_u_16::@i_item_sk,@inv_u_15::@w_warehouse_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 276476716.4714449 : f64}
    %18 = dbq.sort %17 [(@inv_u_8::@w_warehouse_sk,asc),(@inv_u_9::@i_item_sk,asc),(@inv_u_10::@d_moy__notnull,asc),(@inv_u_12::@avg_1,asc),(@inv_u_13::@tmp_attr_u_2,asc),(@inv_u_17::@d_moy__notnull,asc),(@inv_u_19::@avg_1,asc),(@inv_u_20::@tmp_attr_u_2,asc)] {rows = 276476716.4714449 : f64}
    %19 = dbq.map %18 computes : [@inv_u_17::@d_moy({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %21 = tuples.getcol %arg0 @inv_u_17::@d_moy__notnull : i32
      %22 = db.as_nullable %21 : i32 -> <i32>
      tuples.return %22 : !db.nullable<i32>
    }
    %20 = dbq.map %19 computes : [@inv_u_10::@d_moy({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %21 = tuples.getcol %arg0 @inv_u_10::@d_moy__notnull : i32
      %22 = db.as_nullable %21 : i32 -> <i32>
      tuples.return %22 : !db.nullable<i32>
    }
    dbq.result %20 [@inv_u_8::@w_warehouse_sk,@inv_u_9::@i_item_sk,@inv_u_10::@d_moy,@inv_u_12::@avg_1,@inv_u_13::@tmp_attr_u_2,@inv_u_15::@w_warehouse_sk,@inv_u_16::@i_item_sk,@inv_u_17::@d_moy,@inv_u_19::@avg_1,@inv_u_20::@tmp_attr_u_2] => ["w_warehouse_sk", "i_item_sk", "d_moy", "mean", "cov", "w_warehouse_sk", "i_item_sk", "d_moy", "mean", "cov"] : !subop.local_table<[w_warehouse_sk$0 : i32, i_item_sk$0 : i32, d_moy$0 : !db.nullable<i32>, avg_1$0 : !db.nullable<!db.decimal<38, 19>>, tmp_attr_u_2$0 : !db.nullable<f64>, w_warehouse_sk$1 : i32, i_item_sk$1 : i32, d_moy$1 : !db.nullable<i32>, avg_1$1 : !db.nullable<!db.decimal<38, 19>>, tmp_attr_u_2$1 : !db.nullable<f64>], ["w_warehouse_sk", "i_item_sk", "d_moy", "mean", "cov", "w_warehouse_sk", "i_item_sk", "d_moy", "mean", "cov"]> {result_id = 0 : i32}
    return
  }
}

