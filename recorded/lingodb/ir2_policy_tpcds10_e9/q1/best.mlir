module {
  dbq.table @customer {columns = {c_customer_id = !db.char<16>, c_customer_sk = i32}}
  dbq.table @date_dim {columns = {d_date_sk = i32}}
  dbq.table @store {columns = {s_store_sk = i32}}
  dbq.table @store_returns {columns = {sr_customer_sk = !db.nullable<i32>, sr_fee = !db.nullable<!db.decimal<7, 2>>, sr_returned_date_sk = i32, sr_store_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {rows = 5.000000e+05 : f64, table_identifier = "customer", total_rows = 5.000000e+05 : f64, virtual} strategy = full columns: {c_customer_id => @customer::@c_customer_id({type = !db.char<16>}), c_customer_sk => @customer::@c_customer_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["s_state == 'SD'", "s_state not null", "s_state not null", "s_state not null"], rows = 3.500000e+01 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_store_sk => @store::@s_store_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000700000000000000735F737461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000700000000000000735F7374617465000001000000000000000000010002000002000300000000000000000003000400020000000000000053440400050000000000000000000500060000000000000000000600FFFFFEFF00000700000000000000735F737461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000700000000000000735F737461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["d_year == 2000", "d_year not null", "d_year not null", "d_year not null"], rows = 285.34765625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400D0070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.scan  {pushdown = ["sr_store_sk not null", "sr_returned_date_sk not null", "sr_returned_date_sk not null"], rows = 2732222.0078125 : f64, table_identifier = "store_returns", total_rows = 0x4145F01400000000 : f64} strategy = full columns: {sr_customer_sk => @store_returns::@sr_customer_sk({type = !db.nullable<i32>}), sr_fee => @store_returns::@sr_fee({type = !db.nullable<!db.decimal<7, 2>>}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk__notnull({type = i32}), sr_store_sk => @store_returns::@sr_store_sk__notnull({type = i32})} datasource: "0000FEFF00000300000000000000FEFF0000130000000000000073725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000073725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073725F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.join inner %2, %3  on [@date_dim::@d_date_sk] = [@store_returns::@sr_returned_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 10672.742218017578 : f64}
    %5 = dbq.aggregate %4 [@store_returns::@sr_customer_sk,@store_returns::@sr_store_sk__notnull] computes : [@tmp_attr::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %20 = relalg.aggrfn sum @store_returns::@sr_fee %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %20 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 10672.742218017578 : f64}
    %6:2 = dbq.tmp %5 [@tmp_attr::@sum_0,@store_returns::@sr_customer_sk,@store_returns::@sr_store_sk__notnull] -> !tuples.tuplestream, !tuples.tuplestream
    %7 = dbq.filter %6#1 (%arg0: !tuples.tuple){
      %20 = tuples.getcol %arg0 @store_returns::@sr_customer_sk : !db.nullable<i32>
      %21 = db.isnull %20 : <i32>
      %22 = db.not %21 : i1
      tuples.return %22 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 10672.742218017578 : f64}
    %8 = dbq.map %7 computes : [@store_returns::@sr_customer_sk__notnullsel({type = i32})] (%arg0: !tuples.tuple){
      %20 = tuples.getcol %arg0 @store_returns::@sr_customer_sk : !db.nullable<i32>
      %21 = db.nullable_get_val %20 : <i32>
      tuples.return %21 : i32
    }
    %9 = dbq.rename %8 renamed : [@customer_total_return_u_3::@sr_customer_sk__notnull({type = i32})=[@store_returns::@sr_customer_sk__notnullsel],@customer_total_return_u_4::@sr_store_sk__notnull({type = i32})=[@store_returns::@sr_store_sk__notnull],@customer_total_return_u_5::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr::@sum_0]] attributes {rows = 10672.742218017578 : f64}
    %10 = dbq.join inner %1, %9  on [@store::@s_store_sk] = [@customer_total_return_u_4::@sr_store_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3662.2154669668162 : f64}
    %11 = dbq.join inner %0, %10  on [@customer::@c_customer_sk] = [@customer_total_return_u_3::@sr_customer_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "customer.pk", nulls_equal = [0 : i8], rows = 3662.2154669668157 : f64, table = "customer"}
    %12 = dbq.rename %6#0 renamed : [@customer_total_return_u_6::@sr_customer_sk({type = !db.nullable<i32>})=[@store_returns::@sr_customer_sk],@customer_total_return_u_7::@sr_store_sk__notnull({type = i32})=[@store_returns::@sr_store_sk__notnull],@customer_total_return_u_8::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr::@sum_0]] attributes {rows = 10672.742218017578 : f64}
    %13 = dbq.aggregate %12 [@customer_total_return_u_7::@sr_store_sk__notnull] computes : [@aggr_rw_u_1::@rw0({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw_u_1::@rw1({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %20 = relalg.aggrfn sum @customer_total_return_u_8::@sum_0 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %21 = relalg.aggrfn count @customer_total_return_u_8::@sum_0 %arg0 : i64
      tuples.return %20, %21 : !db.nullable<!db.decimal<7, 2>>, i64
    } strategy = hash attributes {rows = 10672.742218017578 : f64}
    %14 = dbq.map %13 computes : [@tmp_attr_u_1::@avg_1({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %20 = tuples.getcol %arg0 @aggr_rw_u_1::@rw1 : i64
      %21 = tuples.getcol %arg0 @aggr_rw_u_1::@rw0 : !db.nullable<!db.decimal<7, 2>>
      %22 = db.cast %20 : i64 -> !db.decimal<19, 0>
      %23 = db.div %21 : !db.nullable<!db.decimal<7, 2>>, %22 : !db.decimal<19, 0>
      tuples.return %23 : !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 10672.742218017578 : f64}
    %15 = dbq.map %14 computes : [@map_u_7::@tmp_attr_u_2({type = !db.nullable<!db.decimal<28, 22>>})] (%arg0: !tuples.tuple){
      %20 = db.constant("1.2") : !db.decimal<2, 1>
      %21 = tuples.getcol %arg0 @tmp_attr_u_1::@avg_1 : !db.nullable<!db.decimal<26, 21>>
      %22 = db.mul %21 : !db.nullable<!db.decimal<26, 21>>, %20 : !db.decimal<2, 1>
      tuples.return %22 : !db.nullable<!db.decimal<28, 22>>
    } attributes {rows = 10672.742218017578 : f64}
    %16 = dbq.filter %15 (%arg0: !tuples.tuple){
      %20 = tuples.getcol %arg0 @map_u_7::@tmp_attr_u_2 : !db.nullable<!db.decimal<28, 22>>
      %21 = db.isnull %20 : <!db.decimal<28, 22>>
      %22 = db.not %21 : i1
      tuples.return %22 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 10672.742218017578 : f64}
    %17 = dbq.map %16 computes : [@map_u_7::@tmp_attr_u_2__notnullsel({type = !db.decimal<28, 22>})] (%arg0: !tuples.tuple){
      %20 = tuples.getcol %arg0 @map_u_7::@tmp_attr_u_2 : !db.nullable<!db.decimal<28, 22>>
      %21 = db.nullable_get_val %20 : <!db.decimal<28, 22>>
      tuples.return %21 : !db.decimal<28, 22>
    }
    %18 = dbq.join inner %11, %17  on [@customer_total_return_u_4::@sr_store_sk__notnull] = [@customer_total_return_u_7::@sr_store_sk__notnull] (%arg0: !tuples.tuple){
      %20 = tuples.getcol %arg0 @customer_total_return_u_5::@sum_0 : !db.nullable<!db.decimal<7, 2>>
      %21 = db.cast %20 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<!db.decimal<28, 22>>
      %22 = tuples.getcol %arg0 @map_u_7::@tmp_attr_u_2__notnullsel : !db.decimal<28, 22>
      %23 = db.compare gt %21 : !db.nullable<!db.decimal<28, 22>>, %22 : !db.decimal<28, 22>
      tuples.return %23 : !db.nullable<i1>
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 977147.04064434231 : f64}
    %19 = dbq.topk 100 %18 [(@customer::@c_customer_id,asc)] strategy = heap
    dbq.result %19 [@customer::@c_customer_id] => ["c_customer_id"] : !subop.local_table<[c_customer_id$0 : !db.char<16>], ["c_customer_id"]> {result_id = 0 : i32}
    return
  }
}

