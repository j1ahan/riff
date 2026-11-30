module {
  dbq.table @catalog_returns {columns = {cr_return_amt_inc_tax = !db.nullable<!db.decimal<7, 2>>, cr_returned_date_sk = i32, cr_returning_addr_sk = i32, cr_returning_customer_sk = !db.nullable<i32>}}
  dbq.table @customer {columns = {c_current_addr_sk = i32, c_customer_id = !db.char<16>, c_customer_sk = i32, c_first_name = !db.nullable<!db.char<20>>, c_last_name = !db.nullable<!db.char<30>>, c_salutation = !db.nullable<!db.char<10>>}}
  dbq.table @customer_address {columns = {ca_address_sk = i32, ca_city = !db.nullable<!db.string>, ca_country = !db.nullable<!db.string>, ca_county = !db.nullable<!db.string>, ca_gmt_offset = !db.nullable<!db.decimal<5, 2>>, ca_location_type = !db.nullable<!db.char<20>>, ca_state = !db.nullable<!db.char<2>>, ca_street_name = !db.nullable<!db.string>, ca_street_number = !db.nullable<!db.char<10>>, ca_street_type = !db.nullable<!db.char<15>>, ca_suite_number = !db.nullable<!db.char<10>>, ca_zip = !db.nullable<!db.char<10>>}}
  dbq.table @date_dim {columns = {d_date_sk = i32}}
  func.func @main() {
    %0 = dbq.scan  {rows = 2.500000e+05 : f64, table_identifier = "customer_address", total_rows = 2.500000e+05 : f64, virtual} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = i32}), ca_state => @customer_address::@ca_state({type = !db.nullable<!db.char<2>>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["d_year not null", "d_year == 1999", "d_year not null", "d_year not null"], rows = 214.0107421875 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400CF070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["cr_returned_date_sk not null", "cr_returning_addr_sk not null", "cr_returned_date_sk not null", "cr_returning_addr_sk not null"], rows = 1411628.90234375 : f64, table_identifier = "catalog_returns", total_rows = 0x4135F80500000000 : f64} strategy = full columns: {cr_return_amt_inc_tax => @catalog_returns::@cr_return_amt_inc_tax({type = !db.nullable<!db.decimal<7, 2>>}), cr_returned_date_sk => @catalog_returns::@cr_returned_date_sk__notnull({type = i32}), cr_returning_addr_sk => @catalog_returns::@cr_returning_addr_sk__notnull({type = i32}), cr_returning_customer_sk => @catalog_returns::@cr_returning_customer_sk({type = !db.nullable<i32>})} datasource: "0000FEFF00000400000000000000FEFF0000130000000000000063725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000140000000000000063725F72657475726E696E675F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000063725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000140000000000000063725F72657475726E696E675F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.join inner %1, %2  on [@date_dim::@d_date_sk] = [@catalog_returns::@cr_returned_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4135.6315498352051 : f64}
    %4 = dbq.join inner %0, %3  on [@customer_address::@ca_address_sk] = [@catalog_returns::@cr_returning_addr_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "customer_address.pk", nulls_equal = [0 : i8], rows = 4135.6315498352051 : f64, table = "customer_address"}
    %5 = dbq.aggregate %4 [@catalog_returns::@cr_returning_customer_sk,@customer_address::@ca_state] computes : [@tmp_attr::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %25 = relalg.aggrfn sum @catalog_returns::@cr_return_amt_inc_tax %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %25 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 4135.6315498352051 : f64}
    %6:2 = dbq.tmp %5 [@tmp_attr::@sum_0,@catalog_returns::@cr_returning_customer_sk,@customer_address::@ca_state] -> !tuples.tuplestream, !tuples.tuplestream
    %7 = dbq.filter %6#1 (%arg0: !tuples.tuple){
      %25 = tuples.getcol %arg0 @catalog_returns::@cr_returning_customer_sk : !db.nullable<i32>
      %26 = db.isnull %25 : <i32>
      %27 = db.not %26 : i1
      tuples.return %27 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 4135.6315498352051 : f64}
    %8 = dbq.map %7 computes : [@catalog_returns::@cr_returning_customer_sk__notnullsel({type = i32})] (%arg0: !tuples.tuple){
      %25 = tuples.getcol %arg0 @catalog_returns::@cr_returning_customer_sk : !db.nullable<i32>
      %26 = db.nullable_get_val %25 : <i32>
      tuples.return %26 : i32
    }
    %9 = dbq.rename %8 renamed : [@customer_total_return_u_3::@cr_returning_customer_sk__notnull({type = i32})=[@catalog_returns::@cr_returning_customer_sk__notnullsel],@customer_total_return_u_4::@ca_state({type = !db.nullable<!db.char<2>>})=[@customer_address::@ca_state],@customer_total_return_u_5::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr::@sum_0]] attributes {rows = 4135.6315498352051 : f64}
    %10 = dbq.scan  {pushdown = ["c_current_addr_sk not null", "c_current_addr_sk not null"], rows = 5.000000e+05 : f64, table_identifier = "customer", total_rows = 5.000000e+05 : f64} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk__notnull({type = i32}), c_customer_id => @customer::@c_customer_id({type = !db.char<16>}), c_customer_sk => @customer::@c_customer_sk({type = i32}), c_first_name => @customer::@c_first_name({type = !db.nullable<!db.char<20>>}), c_last_name => @customer::@c_last_name({type = !db.nullable<!db.char<30>>}), c_salutation => @customer::@c_salutation({type = !db.nullable<!db.char<10>>})} datasource: "0000FEFF00000200000000000000FEFF00001100000000000000635F63757272656E745F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001100000000000000635F63757272656E745F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %11 = dbq.join inner %9, %10  on [@customer_total_return_u_3::@cr_returning_customer_sk__notnull] = [@customer::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4135.6315498352051 : f64}
    %12 = dbq.scan  {pushdown = ["ca_state not null", "ca_state == 'CO'", "ca_state not null", "ca_state not null"], rows = 6835.9375 : f64, table_identifier = "customer_address", total_rows = 2.500000e+05 : f64} strategy = full columns: {ca_address_sk => @customer_address_u_1::@ca_address_sk({type = i32}), ca_city => @customer_address_u_1::@ca_city({type = !db.nullable<!db.string>}), ca_country => @customer_address_u_1::@ca_country({type = !db.nullable<!db.string>}), ca_county => @customer_address_u_1::@ca_county({type = !db.nullable<!db.string>}), ca_gmt_offset => @customer_address_u_1::@ca_gmt_offset({type = !db.nullable<!db.decimal<5, 2>>}), ca_location_type => @customer_address_u_1::@ca_location_type({type = !db.nullable<!db.char<20>>}), ca_state => @customer_address_u_1::@ca_state__notnull({type = !db.char<2>}), ca_street_name => @customer_address_u_1::@ca_street_name({type = !db.nullable<!db.string>}), ca_street_number => @customer_address_u_1::@ca_street_number({type = !db.nullable<!db.char<10>>}), ca_street_type => @customer_address_u_1::@ca_street_type({type = !db.nullable<!db.char<15>>}), ca_suite_number => @customer_address_u_1::@ca_suite_number({type = !db.nullable<!db.char<10>>}), ca_zip => @customer_address_u_1::@ca_zip({type = !db.nullable<!db.char<10>>})} datasource: "0000FEFF00000400000000000000FEFF0000080000000000000063615F737461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000080000000000000063615F73746174650000010000000000000000000100020000020003000000000000000000030004000200000000000000434F0400050000000000000000000500060000000000000000000600FFFFFEFF0000080000000000000063615F737461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000080000000000000063615F737461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %13 = dbq.join inner %11, %12  on [@customer::@c_current_addr_sk__notnull] = [@customer_address_u_1::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 113.08367519080639 : f64}
    %14 = dbq.filter %6#0 (%arg0: !tuples.tuple){
      %25 = tuples.getcol %arg0 @customer_address::@ca_state : !db.nullable<!db.char<2>>
      %26 = db.isnull %25 : <!db.char<2>>
      %27 = db.not %26 : i1
      tuples.return %27 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 4135.6315498352051 : f64}
    %15 = dbq.map %14 computes : [@customer_address::@ca_state__notnullsel({type = !db.char<2>})] (%arg0: !tuples.tuple){
      %25 = tuples.getcol %arg0 @customer_address::@ca_state : !db.nullable<!db.char<2>>
      %26 = db.nullable_get_val %25 : <!db.char<2>>
      tuples.return %26 : !db.char<2>
    }
    %16 = dbq.rename %15 renamed : [@customer_total_return_u_6::@cr_returning_customer_sk({type = !db.nullable<i32>})=[@catalog_returns::@cr_returning_customer_sk],@customer_total_return_u_7::@ca_state__notnull({type = !db.char<2>})=[@customer_address::@ca_state__notnullsel],@customer_total_return_u_8::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr::@sum_0]] attributes {rows = 4135.6315498352051 : f64}
    %17 = dbq.aggregate %16 [@customer_total_return_u_7::@ca_state__notnull] computes : [@aggr_rw_u_1::@rw0({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw_u_1::@rw1({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %25 = relalg.aggrfn sum @customer_total_return_u_8::@sum_0 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %26 = relalg.aggrfn count @customer_total_return_u_8::@sum_0 %arg0 : i64
      tuples.return %25, %26 : !db.nullable<!db.decimal<7, 2>>, i64
    } strategy = hash attributes {rows = 4135.6315498352051 : f64}
    %18 = dbq.map %17 computes : [@tmp_attr_u_1::@avg_1({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %25 = tuples.getcol %arg0 @aggr_rw_u_1::@rw0 : !db.nullable<!db.decimal<7, 2>>
      %26 = tuples.getcol %arg0 @aggr_rw_u_1::@rw1 : i64
      %27 = db.cast %26 : i64 -> !db.decimal<19, 0>
      %28 = db.div %25 : !db.nullable<!db.decimal<7, 2>>, %27 : !db.decimal<19, 0>
      tuples.return %28 : !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 4135.6315498352051 : f64}
    %19 = dbq.map %18 computes : [@map_u_7::@tmp_attr_u_2({type = !db.nullable<!db.decimal<28, 22>>})] (%arg0: !tuples.tuple){
      %25 = db.constant("1.2") : !db.decimal<2, 1>
      %26 = tuples.getcol %arg0 @tmp_attr_u_1::@avg_1 : !db.nullable<!db.decimal<26, 21>>
      %27 = db.mul %26 : !db.nullable<!db.decimal<26, 21>>, %25 : !db.decimal<2, 1>
      tuples.return %27 : !db.nullable<!db.decimal<28, 22>>
    } attributes {rows = 4135.6315498352051 : f64}
    %20 = dbq.filter %19 (%arg0: !tuples.tuple){
      %25 = tuples.getcol %arg0 @map_u_7::@tmp_attr_u_2 : !db.nullable<!db.decimal<28, 22>>
      %26 = db.isnull %25 : <!db.decimal<28, 22>>
      %27 = db.not %26 : i1
      tuples.return %27 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 4135.6315498352051 : f64}
    %21 = dbq.map %20 computes : [@map_u_7::@tmp_attr_u_2__notnullsel({type = !db.decimal<28, 22>})] (%arg0: !tuples.tuple){
      %25 = tuples.getcol %arg0 @map_u_7::@tmp_attr_u_2 : !db.nullable<!db.decimal<28, 22>>
      %26 = db.nullable_get_val %25 : <!db.decimal<28, 22>>
      tuples.return %26 : !db.decimal<28, 22>
    }
    %22 = dbq.join inner %13, %21  on [@customer_total_return_u_4::@ca_state] = [@customer_total_return_u_7::@ca_state__notnull] (%arg0: !tuples.tuple){
      %25 = tuples.getcol %arg0 @customer_total_return_u_5::@sum_0 : !db.nullable<!db.decimal<7, 2>>
      %26 = db.cast %25 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<!db.decimal<28, 22>>
      %27 = tuples.getcol %arg0 @map_u_7::@tmp_attr_u_2__notnullsel : !db.decimal<28, 22>
      %28 = db.compare gt %26 : !db.nullable<!db.decimal<28, 22>>, %27 : !db.decimal<28, 22>
      tuples.return %28 : !db.nullable<i1>
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 11691.81037226039 : f64}
    %23 = dbq.topk 100 %22 [(@customer::@c_customer_id,asc),(@customer::@c_salutation,asc),(@customer::@c_first_name,asc),(@customer::@c_last_name,asc),(@customer_address_u_1::@ca_street_number,asc),(@customer_address_u_1::@ca_street_name,asc),(@customer_address_u_1::@ca_street_type,asc),(@customer_address_u_1::@ca_suite_number,asc),(@customer_address_u_1::@ca_city,asc),(@customer_address_u_1::@ca_county,asc),(@customer_address_u_1::@ca_state__notnull,asc),(@customer_address_u_1::@ca_zip,asc),(@customer_address_u_1::@ca_country,asc),(@customer_address_u_1::@ca_gmt_offset,asc),(@customer_address_u_1::@ca_location_type,asc),(@customer_total_return_u_5::@sum_0,asc)] strategy = heap
    %24 = dbq.map %23 computes : [@customer_address_u_1::@ca_state({type = !db.nullable<!db.char<2>>})] (%arg0: !tuples.tuple){
      %25 = tuples.getcol %arg0 @customer_address_u_1::@ca_state__notnull : !db.char<2>
      %26 = db.as_nullable %25 : !db.char<2> -> <!db.char<2>>
      tuples.return %26 : !db.nullable<!db.char<2>>
    }
    dbq.result %24 [@customer::@c_customer_id,@customer::@c_salutation,@customer::@c_first_name,@customer::@c_last_name,@customer_address_u_1::@ca_street_number,@customer_address_u_1::@ca_street_name,@customer_address_u_1::@ca_street_type,@customer_address_u_1::@ca_suite_number,@customer_address_u_1::@ca_city,@customer_address_u_1::@ca_county,@customer_address_u_1::@ca_state,@customer_address_u_1::@ca_zip,@customer_address_u_1::@ca_country,@customer_address_u_1::@ca_gmt_offset,@customer_address_u_1::@ca_location_type,@customer_total_return_u_5::@sum_0] => ["c_customer_id", "c_salutation", "c_first_name", "c_last_name", "ca_street_number", "ca_street_name", "ca_street_type", "ca_suite_number", "ca_city", "ca_county", "ca_state", "ca_zip", "ca_country", "ca_gmt_offset", "ca_location_type", "ctr_total_return"] : !subop.local_table<[c_customer_id$0 : !db.char<16>, c_salutation$0 : !db.nullable<!db.char<10>>, c_first_name$0 : !db.nullable<!db.char<20>>, c_last_name$0 : !db.nullable<!db.char<30>>, ca_street_number$0 : !db.nullable<!db.char<10>>, ca_street_name$0 : !db.nullable<!db.string>, ca_street_type$0 : !db.nullable<!db.char<15>>, ca_suite_number$0 : !db.nullable<!db.char<10>>, ca_city$0 : !db.nullable<!db.string>, ca_county$0 : !db.nullable<!db.string>, ca_state$0 : !db.nullable<!db.char<2>>, ca_zip$0 : !db.nullable<!db.char<10>>, ca_country$0 : !db.nullable<!db.string>, ca_gmt_offset$0 : !db.nullable<!db.decimal<5, 2>>, ca_location_type$0 : !db.nullable<!db.char<20>>, sum_0$0 : !db.nullable<!db.decimal<7, 2>>], ["c_customer_id", "c_salutation", "c_first_name", "c_last_name", "ca_street_number", "ca_street_name", "ca_street_type", "ca_suite_number", "ca_city", "ca_county", "ca_state", "ca_zip", "ca_country", "ca_gmt_offset", "ca_location_type", "ctr_total_return"]> {result_id = 0 : i32}
    return
  }
}

