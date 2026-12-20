module {
  dbq.table @customer {columns = {c_current_addr_sk = i32, c_current_cdemo_sk = i32, c_current_hdemo_sk = i32, c_customer_id = !db.char<16>, c_first_name = !db.nullable<!db.char<20>>, c_last_name = !db.nullable<!db.char<30>>}}
  dbq.table @customer_address {columns = {ca_address_sk = i32}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = i32}}
  dbq.table @household_demographics {columns = {hd_demo_sk = i32, hd_income_band_sk = i32}}
  dbq.table @income_band {columns = {ib_income_band_sk = i32}}
  dbq.table @store_returns {columns = {sr_cdemo_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["c_current_addr_sk not null", "c_current_cdemo_sk not null", "c_current_hdemo_sk not null", "c_current_addr_sk not null", "c_current_cdemo_sk not null", "c_current_hdemo_sk not null"], rows = 472167.96875 : f64, table_identifier = "customer", total_rows = 5.000000e+05 : f64} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk__notnull({type = i32}), c_current_cdemo_sk => @customer::@c_current_cdemo_sk__notnull({type = i32}), c_current_hdemo_sk => @customer::@c_current_hdemo_sk__notnull({type = i32}), c_customer_id => @customer::@c_customer_id({type = !db.char<16>}), c_first_name => @customer::@c_first_name({type = !db.nullable<!db.char<20>>}), c_last_name => @customer::@c_last_name({type = !db.nullable<!db.char<30>>})} datasource: "0000FEFF00000600000000000000FEFF00001100000000000000635F63757272656E745F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001200000000000000635F63757272656E745F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001200000000000000635F63757272656E745F6864656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001100000000000000635F63757272656E745F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001200000000000000635F63757272656E745F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001200000000000000635F63757272656E745F6864656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["ca_city not null", "ca_city == 'Hamilton'", "ca_city not null", "ca_city not null"], rows = 1220.703125 : f64, table_identifier = "customer_address", total_rows = 2.500000e+05 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF0000070000000000000063615F6369747900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000070000000000000063615F63697479000001000000000000000000010002000002000300000000000000000003000400080000000000000048616D696C746F6E0400050000000000000000000500060000000000000000000600FFFFFEFF0000070000000000000063615F6369747900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000070000000000000063615F6369747900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {rows = 1.920800e+06 : f64, table_identifier = "customer_demographics", total_rows = 1.920800e+06 : f64, virtual} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.join inner %1, %0  on [@customer_address::@ca_address_sk] = [@customer::@c_current_addr_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2305.5076599121094 : f64}
    %4 = dbq.scan  {pushdown = ["hd_income_band_sk not null", "hd_income_band_sk not null"], rows = 7.200000e+03 : f64, table_identifier = "household_demographics", total_rows = 7.200000e+03 : f64} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = i32}), hd_income_band_sk => @household_demographics::@hd_income_band_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF0000110000000000000068645F696E636F6D655F62616E645F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000110000000000000068645F696E636F6D655F62616E645F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.scan  {pushdown = ["ib_lower_bound not null", "ib_lower_bound >= 51361", "ib_lower_bound not null", "ib_upper_bound not null", "ib_upper_bound <= 101361", "ib_upper_bound not null", "ib_lower_bound not null", "ib_upper_bound not null"], rows = 4.000000e+00 : f64, table_identifier = "income_band", total_rows = 2.000000e+01 : f64} strategy = full columns: {ib_income_band_sk => @income_band::@ib_income_band_sk({type = i32})} datasource: "0000FEFF00000800000000000000FEFF00000E0000000000000069625F6C6F7765725F626F756E6400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000069625F6C6F7765725F626F756E64000001000000000000000000010002000502000300010000000000000003000400A1C80000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000069625F6C6F7765725F626F756E6400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000069625F75707065725F626F756E6400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000069625F75707065725F626F756E64000001000000000000000000010002000302000300010000000000000003000400F18B0100000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000069625F75707065725F626F756E6400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000069625F6C6F7765725F626F756E6400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000069625F75707065725F626F756E6400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.join inner %5, %4  on [@income_band::@ib_income_band_sk] = [@household_demographics::@hd_income_band_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.440000e+03 : f64}
    %7 = dbq.join inner %6, %3  on [@household_demographics::@hd_demo_sk] = [@customer::@c_current_hdemo_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 461.10153198242188 : f64}
    %8 = dbq.join inner %2, %7  on [@customer_demographics::@cd_demo_sk] = [@customer::@c_current_cdemo_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "customer_demographics.pk", nulls_equal = [0 : i8], rows = 461.10153198242188 : f64, table = "customer_demographics"}
    %9 = dbq.scan  {pushdown = ["sr_cdemo_sk not null", "sr_cdemo_sk not null"], rows = 2779958.671875 : f64, table_identifier = "store_returns", total_rows = 0x4145F01400000000 : f64} strategy = full columns: {sr_cdemo_sk => @store_returns::@sr_cdemo_sk__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000B0000000000000073725F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073725F6364656D6F5F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %10 = dbq.join inner %8, %9  on [@customer_demographics::@cd_demo_sk] = [@store_returns::@sr_cdemo_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 667.34860602320975 : f64}
    %11 = dbq.map %10 computes : [@map_u_3::@tmp_attr_u_2({type = !db.string})] (%arg0: !tuples.tuple){
      %13 = db.constant(", ") : !db.string
      %14 = db.constant("") : !db.string
      %15 = tuples.getcol %arg0 @customer::@c_last_name : !db.nullable<!db.char<30>>
      %16 = db.isnull %15 : <!db.char<30>>
      %17 = db.not %16 : i1
      %18 = scf.if %17 -> (!db.string) {
        %25 = db.nullable_get_val %15 : <!db.char<30>>
        %26 = db.cast %25 : !db.char<30> -> !db.string
        scf.yield %26 : !db.string
      } else {
        scf.yield %14 : !db.string
      }
      %19 = tuples.getcol %arg0 @customer::@c_first_name : !db.nullable<!db.char<20>>
      %20 = db.isnull %19 : <!db.char<20>>
      %21 = db.not %20 : i1
      %22 = scf.if %21 -> (!db.string) {
        %25 = db.nullable_get_val %19 : <!db.char<20>>
        %26 = db.cast %25 : !db.char<20> -> !db.string
        scf.yield %26 : !db.string
      } else {
        scf.yield %14 : !db.string
      }
      %23 = db.runtime_call "Concatenate"(%13, %22) : (!db.string, !db.string) -> !db.string
      %24 = db.runtime_call "Concatenate"(%18, %23) : (!db.string, !db.string) -> !db.string
      tuples.return %24 : !db.string
    } attributes {rows = 667.34860602320975 : f64}
    %12 = dbq.topk 100 %11 [(@customer::@c_customer_id,asc)] strategy = heap
    dbq.result %12 [@customer::@c_customer_id,@map_u_3::@tmp_attr_u_2] => ["customer_id", "customername"] : !subop.local_table<[c_customer_id$0 : !db.char<16>, tmp_attr_u_2$0 : !db.string], ["customer_id", "customername"]> {result_id = 0 : i32}
    return
  }
}

