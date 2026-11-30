module {
  dbq.table @customer {columns = {c_birth_country = !db.nullable<!db.string>, c_birth_day = !db.nullable<i32>, c_birth_month = !db.nullable<i32>, c_birth_year = !db.nullable<i32>, c_current_addr_sk = i32, c_customer_id = !db.char<16>, c_customer_sk = i32, c_email_address = !db.nullable<!db.char<50>>, c_first_name = !db.nullable<!db.char<20>>, c_last_name = !db.nullable<!db.char<30>>, c_last_review_date_sk = !db.nullable<i32>, c_login = !db.nullable<!db.char<13>>, c_preferred_cust_flag = !db.nullable<!db.char<1>>, c_salutation = !db.nullable<!db.char<10>>}}
  dbq.table @customer_address {columns = {ca_address_sk = i32, ca_state = !db.nullable<!db.char<2>>}}
  dbq.table @date_dim {columns = {d_date_sk = i32}}
  dbq.table @web_returns {columns = {wr_return_amt = !db.nullable<!db.decimal<7, 2>>, wr_returned_date_sk = i32, wr_returning_addr_sk = i32, wr_returning_customer_sk = !db.nullable<i32>}}
  func.func @main() {
    %0 = dbq.scan  {rows = 2.500000e+05 : f64, table_identifier = "customer_address", total_rows = 2.500000e+05 : f64, virtual} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = i32}), ca_state => @customer_address::@ca_state({type = !db.nullable<!db.char<2>>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["d_year == 2001", "d_year not null", "d_year not null", "d_year not null"], rows = 285.34765625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400D1070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["wr_returned_date_sk not null", "wr_returned_date_sk not null", "wr_returning_addr_sk not null", "wr_returning_addr_sk not null"], rows = 669349.4150390625 : f64, table_identifier = "web_returns", total_rows = 7.192170e+05 : f64} strategy = full columns: {wr_return_amt => @web_returns::@wr_return_amt({type = !db.nullable<!db.decimal<7, 2>>}), wr_returned_date_sk => @web_returns::@wr_returned_date_sk__notnull({type = i32}), wr_returning_addr_sk => @web_returns::@wr_returning_addr_sk__notnull({type = i32}), wr_returning_customer_sk => @web_returns::@wr_returning_customer_sk({type = !db.nullable<i32>})} datasource: "0000FEFF00000400000000000000FEFF0000130000000000000077725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000140000000000000077725F72657475726E696E675F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000077725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000140000000000000077725F72657475726E696E675F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.join inner %1, %2  on [@date_dim::@d_date_sk] = [@web_returns::@wr_returned_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2614.6461524963379 : f64}
    %4 = dbq.join inner %0, %3  on [@customer_address::@ca_address_sk] = [@web_returns::@wr_returning_addr_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "customer_address.pk", nulls_equal = [0 : i8], rows = 2614.6461524963379 : f64, table = "customer_address"}
    %5 = dbq.aggregate %4 [@web_returns::@wr_returning_customer_sk,@customer_address::@ca_state] computes : [@tmp_attr::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %24 = relalg.aggrfn sum @web_returns::@wr_return_amt %arg0 : !db.nullable<!db.decimal<7, 2>>
      tuples.return %24 : !db.nullable<!db.decimal<7, 2>>
    } strategy = hash attributes {rows = 2614.6461524963379 : f64}
    %6:2 = dbq.tmp %5 [@web_returns::@wr_returning_customer_sk,@tmp_attr::@sum_0,@customer_address::@ca_state] -> !tuples.tuplestream, !tuples.tuplestream
    %7 = dbq.filter %6#1 (%arg0: !tuples.tuple){
      %24 = tuples.getcol %arg0 @web_returns::@wr_returning_customer_sk : !db.nullable<i32>
      %25 = db.isnull %24 : <i32>
      %26 = db.not %25 : i1
      tuples.return %26 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 2614.6461524963379 : f64}
    %8 = dbq.map %7 computes : [@web_returns::@wr_returning_customer_sk__notnullsel({type = i32})] (%arg0: !tuples.tuple){
      %24 = tuples.getcol %arg0 @web_returns::@wr_returning_customer_sk : !db.nullable<i32>
      %25 = db.nullable_get_val %24 : <i32>
      tuples.return %25 : i32
    }
    %9 = dbq.rename %8 renamed : [@customer_total_return_u_3::@wr_returning_customer_sk__notnull({type = i32})=[@web_returns::@wr_returning_customer_sk__notnullsel],@customer_total_return_u_4::@ca_state({type = !db.nullable<!db.char<2>>})=[@customer_address::@ca_state],@customer_total_return_u_5::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr::@sum_0]] attributes {rows = 2614.6461524963379 : f64}
    %10 = dbq.scan  {pushdown = ["c_current_addr_sk not null", "c_current_addr_sk not null"], rows = 5.000000e+05 : f64, table_identifier = "customer", total_rows = 5.000000e+05 : f64} strategy = full columns: {c_birth_country => @customer::@c_birth_country({type = !db.nullable<!db.string>}), c_birth_day => @customer::@c_birth_day({type = !db.nullable<i32>}), c_birth_month => @customer::@c_birth_month({type = !db.nullable<i32>}), c_birth_year => @customer::@c_birth_year({type = !db.nullable<i32>}), c_current_addr_sk => @customer::@c_current_addr_sk__notnull({type = i32}), c_customer_id => @customer::@c_customer_id({type = !db.char<16>}), c_customer_sk => @customer::@c_customer_sk({type = i32}), c_email_address => @customer::@c_email_address({type = !db.nullable<!db.char<50>>}), c_first_name => @customer::@c_first_name({type = !db.nullable<!db.char<20>>}), c_last_name => @customer::@c_last_name({type = !db.nullable<!db.char<30>>}), c_last_review_date_sk => @customer::@c_last_review_date_sk({type = !db.nullable<i32>}), c_login => @customer::@c_login({type = !db.nullable<!db.char<13>>}), c_preferred_cust_flag => @customer::@c_preferred_cust_flag({type = !db.nullable<!db.char<1>>}), c_salutation => @customer::@c_salutation({type = !db.nullable<!db.char<10>>})} datasource: "0000FEFF00000200000000000000FEFF00001100000000000000635F63757272656E745F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00001100000000000000635F63757272656E745F616464725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %11 = dbq.join inner %9, %10  on [@customer_total_return_u_3::@wr_returning_customer_sk__notnull] = [@customer::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2614.6461524963379 : f64}
    %12 = dbq.scan  {pushdown = ["ca_state == 'GA'", "ca_state not null", "ca_state not null", "ca_state not null"], rows = 7.812500e+03 : f64, table_identifier = "customer_address", total_rows = 2.500000e+05 : f64} strategy = full columns: {ca_address_sk => @customer_address_u_1::@ca_address_sk({type = i32})} datasource: "0000FEFF00000400000000000000FEFF0000080000000000000063615F737461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000080000000000000063615F7374617465000001000000000000000000010002000002000300000000000000000003000400020000000000000047410400050000000000000000000500060000000000000000000600FFFFFEFF0000080000000000000063615F737461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000080000000000000063615F737461746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %13 = dbq.join inner %11, %12  on [@customer::@c_current_addr_sk__notnull] = [@customer_address_u_1::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 81.707692265510559 : f64}
    %14 = dbq.filter %6#0 (%arg0: !tuples.tuple){
      %24 = tuples.getcol %arg0 @customer_address::@ca_state : !db.nullable<!db.char<2>>
      %25 = db.isnull %24 : <!db.char<2>>
      %26 = db.not %25 : i1
      tuples.return %26 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 2614.6461524963379 : f64}
    %15 = dbq.map %14 computes : [@customer_address::@ca_state__notnullsel({type = !db.char<2>})] (%arg0: !tuples.tuple){
      %24 = tuples.getcol %arg0 @customer_address::@ca_state : !db.nullable<!db.char<2>>
      %25 = db.nullable_get_val %24 : <!db.char<2>>
      tuples.return %25 : !db.char<2>
    }
    %16 = dbq.rename %15 renamed : [@customer_total_return_u_6::@wr_returning_customer_sk({type = !db.nullable<i32>})=[@web_returns::@wr_returning_customer_sk],@customer_total_return_u_7::@ca_state__notnull({type = !db.char<2>})=[@customer_address::@ca_state__notnullsel],@customer_total_return_u_8::@sum_0({type = !db.nullable<!db.decimal<7, 2>>})=[@tmp_attr::@sum_0]] attributes {rows = 2614.6461524963379 : f64}
    %17 = dbq.aggregate %16 [@customer_total_return_u_7::@ca_state__notnull] computes : [@aggr_rw_u_1::@rw0({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw_u_1::@rw1({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %24 = relalg.aggrfn sum @customer_total_return_u_8::@sum_0 %arg0 : !db.nullable<!db.decimal<7, 2>>
      %25 = relalg.aggrfn count @customer_total_return_u_8::@sum_0 %arg0 : i64
      tuples.return %24, %25 : !db.nullable<!db.decimal<7, 2>>, i64
    } strategy = hash attributes {rows = 2614.6461524963379 : f64}
    %18 = dbq.map %17 computes : [@tmp_attr_u_1::@avg_1({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %24 = tuples.getcol %arg0 @aggr_rw_u_1::@rw1 : i64
      %25 = tuples.getcol %arg0 @aggr_rw_u_1::@rw0 : !db.nullable<!db.decimal<7, 2>>
      %26 = db.cast %24 : i64 -> !db.decimal<19, 0>
      %27 = db.div %25 : !db.nullable<!db.decimal<7, 2>>, %26 : !db.decimal<19, 0>
      tuples.return %27 : !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 2614.6461524963379 : f64}
    %19 = dbq.map %18 computes : [@map_u_7::@tmp_attr_u_2({type = !db.nullable<!db.decimal<28, 22>>})] (%arg0: !tuples.tuple){
      %24 = db.constant("1.2") : !db.decimal<2, 1>
      %25 = tuples.getcol %arg0 @tmp_attr_u_1::@avg_1 : !db.nullable<!db.decimal<26, 21>>
      %26 = db.mul %25 : !db.nullable<!db.decimal<26, 21>>, %24 : !db.decimal<2, 1>
      tuples.return %26 : !db.nullable<!db.decimal<28, 22>>
    } attributes {rows = 2614.6461524963379 : f64}
    %20 = dbq.filter %19 (%arg0: !tuples.tuple){
      %24 = tuples.getcol %arg0 @map_u_7::@tmp_attr_u_2 : !db.nullable<!db.decimal<28, 22>>
      %25 = db.isnull %24 : <!db.decimal<28, 22>>
      %26 = db.not %25 : i1
      tuples.return %26 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 2614.6461524963379 : f64}
    %21 = dbq.map %20 computes : [@map_u_7::@tmp_attr_u_2__notnullsel({type = !db.decimal<28, 22>})] (%arg0: !tuples.tuple){
      %24 = tuples.getcol %arg0 @map_u_7::@tmp_attr_u_2 : !db.nullable<!db.decimal<28, 22>>
      %25 = db.nullable_get_val %24 : <!db.decimal<28, 22>>
      tuples.return %25 : !db.decimal<28, 22>
    }
    %22 = dbq.join inner %13, %21  on [@customer_total_return_u_4::@ca_state] = [@customer_total_return_u_7::@ca_state__notnull] (%arg0: !tuples.tuple){
      %24 = tuples.getcol %arg0 @customer_total_return_u_5::@sum_0 : !db.nullable<!db.decimal<7, 2>>
      %25 = db.cast %24 : !db.nullable<!db.decimal<7, 2>> -> !db.nullable<!db.decimal<28, 22>>
      %26 = tuples.getcol %arg0 @map_u_7::@tmp_attr_u_2__notnullsel : !db.decimal<28, 22>
      %27 = db.compare gt %25 : !db.nullable<!db.decimal<28, 22>>, %26 : !db.decimal<28, 22>
      tuples.return %27 : !db.nullable<i1>
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 5340.9175802842992 : f64}
    %23 = dbq.topk 100 %22 [(@customer::@c_customer_id,asc),(@customer::@c_salutation,asc),(@customer::@c_first_name,asc),(@customer::@c_last_name,asc),(@customer::@c_preferred_cust_flag,asc),(@customer::@c_birth_day,asc),(@customer::@c_birth_month,asc),(@customer::@c_birth_year,asc),(@customer::@c_birth_country,asc),(@customer::@c_login,asc),(@customer::@c_email_address,asc),(@customer::@c_last_review_date_sk,asc),(@customer_total_return_u_5::@sum_0,asc)] strategy = heap
    dbq.result %23 [@customer::@c_customer_id,@customer::@c_salutation,@customer::@c_first_name,@customer::@c_last_name,@customer::@c_preferred_cust_flag,@customer::@c_birth_day,@customer::@c_birth_month,@customer::@c_birth_year,@customer::@c_birth_country,@customer::@c_login,@customer::@c_email_address,@customer::@c_last_review_date_sk,@customer_total_return_u_5::@sum_0] => ["c_customer_id", "c_salutation", "c_first_name", "c_last_name", "c_preferred_cust_flag", "c_birth_day", "c_birth_month", "c_birth_year", "c_birth_country", "c_login", "c_email_address", "c_last_review_date_sk", "ctr_total_return"] : !subop.local_table<[c_customer_id$0 : !db.char<16>, c_salutation$0 : !db.nullable<!db.char<10>>, c_first_name$0 : !db.nullable<!db.char<20>>, c_last_name$0 : !db.nullable<!db.char<30>>, c_preferred_cust_flag$0 : !db.nullable<!db.char<1>>, c_birth_day$0 : !db.nullable<i32>, c_birth_month$0 : !db.nullable<i32>, c_birth_year$0 : !db.nullable<i32>, c_birth_country$0 : !db.nullable<!db.string>, c_login$0 : !db.nullable<!db.char<13>>, c_email_address$0 : !db.nullable<!db.char<50>>, c_last_review_date_sk$0 : !db.nullable<i32>, sum_0$0 : !db.nullable<!db.decimal<7, 2>>], ["c_customer_id", "c_salutation", "c_first_name", "c_last_name", "c_preferred_cust_flag", "c_birth_day", "c_birth_month", "c_birth_year", "c_birth_country", "c_login", "c_email_address", "c_last_review_date_sk", "ctr_total_return"]> {result_id = 0 : i32}
    return
  }
}

