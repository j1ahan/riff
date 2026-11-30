module {
  dbq.table @date_dim {columns = {d_date_sk = i32}, indexes = {date_dim.pk = ["d_date_sk"]}}
  dbq.table @store {columns = {s_city = !db.nullable<!db.string>, s_company_id = !db.nullable<i32>, s_county = !db.nullable<!db.string>, s_state = !db.nullable<!db.char<2>>, s_store_name = !db.nullable<!db.string>, s_store_sk = i32, s_street_name = !db.nullable<!db.string>, s_street_number = !db.nullable<!db.string>, s_street_type = !db.nullable<!db.char<15>>, s_suite_number = !db.nullable<!db.char<10>>, s_zip = !db.nullable<!db.char<10>>}, indexes = {store.pk = ["s_store_sk"]}}
  dbq.table @store_returns {columns = {sr_customer_sk = i32, sr_item_sk = i32, sr_returned_date_sk = i32, sr_ticket_number = i32}, indexes = {store_returns.pk = ["sr_item_sk", "sr_ticket_number"]}}
  dbq.table @store_sales {columns = {ss_customer_sk = i32, ss_item_sk = i32, ss_sold_date_sk = i32, ss_store_sk = i32, ss_ticket_number = i32}, indexes = {store_sales.pk = ["ss_item_sk", "ss_ticket_number"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["ss_sold_date_sk not null", "ss_customer_sk not null", "ss_store_sk not null", "ss_sold_date_sk not null", "ss_customer_sk not null", "ss_store_sk not null"], rows = 26888425.19140625 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk__notnull({type = i32}), ss_item_sk => @store_sales::@ss_item_sk({type = i32}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk__notnull({type = i32}), ss_store_sk => @store_sales::@ss_store_sk__notnull({type = i32}), ss_ticket_number => @store_sales::@ss_ticket_number({type = i32})} datasource: "0000FEFF00000600000000000000FEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000073735F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000073735F736F6C645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000073735F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F73746F72655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["sr_returned_date_sk not null", "sr_customer_sk not null", "sr_returned_date_sk not null", "sr_customer_sk not null"], rows = 2723797.890625 : f64, table_identifier = "store_returns", total_rows = 0x4145F01400000000 : f64} strategy = full columns: {sr_customer_sk => @store_returns::@sr_customer_sk__notnull({type = i32}), sr_item_sk => @store_returns::@sr_item_sk({type = i32}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk__notnull({type = i32}), sr_ticket_number => @store_returns::@sr_ticket_number({type = i32})} datasource: "0000FEFF00000400000000000000FEFF0000130000000000000073725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000073725F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000130000000000000073725F72657475726E65645F646174655F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E0000000000000073725F637573746F6D65725F736B00000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {rows = 1.020000e+02 : f64, table_identifier = "store", total_rows = 1.020000e+02 : f64} strategy = full columns: {s_city => @store::@s_city({type = !db.nullable<!db.string>}), s_company_id => @store::@s_company_id({type = !db.nullable<i32>}), s_county => @store::@s_county({type = !db.nullable<!db.string>}), s_state => @store::@s_state({type = !db.nullable<!db.char<2>>}), s_store_name => @store::@s_store_name({type = !db.nullable<!db.string>}), s_store_sk => @store::@s_store_sk({type = i32}), s_street_name => @store::@s_street_name({type = !db.nullable<!db.string>}), s_street_number => @store::@s_street_number({type = !db.nullable<!db.string>}), s_street_type => @store::@s_street_type({type = !db.nullable<!db.char<15>>}), s_suite_number => @store::@s_suite_number({type = !db.nullable<!db.char<10>>}), s_zip => @store::@s_zip({type = !db.nullable<!db.char<10>>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.scan  {pushdown = ["d_year not null", "d_year == 1999", "d_year not null", "d_moy not null", "d_moy == 9", "d_moy not null", "d_year not null", "d_moy not null"], rows = 71.3369140625 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @d2::@d_date_sk({type = i32})} datasource: "0000FEFF00000800000000000000FEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F79656172000001000000000000000000010002000002000300010000000000000003000400CF070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200000200030001000000000000000300040009000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000645F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000500000000000000645F6D6F7900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.join inner %3, %1  on [@d2::@d_date_sk] = [@store_returns::@sr_returned_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2659.9588775634766 : f64}
    %5 = dbq.scan  {rows = 7.304900e+04 : f64, table_identifier = "date_dim", total_rows = 7.304900e+04 : f64} strategy = full columns: {d_date_sk => @d1::@d_date_sk({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %6 = dbq.join inner %2, %0  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 26888425.19140625 : f64}
    %7 = dbq.join inner %5, %6  on [@d1::@d_date_sk] = [@store_sales::@ss_sold_date_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 26888425.19140625 : f64}
    %8 = dbq.join inner %4, %7  on [@store_returns::@sr_item_sk,@store_returns::@sr_ticket_number,@store_returns::@sr_customer_sk__notnull] = [@store_sales::@ss_item_sk,@store_sales::@ss_ticket_number,@store_sales::@ss_customer_sk__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 71522105.291582495 : f64}
    %9 = dbq.map %8 computes : [@aggMap::@tmp_attr_u_5({type = i32}),@aggMap::@tmp_attr_u_6({type = i32}),@aggMap::@tmp_attr_u_7({type = i32}),@aggMap::@tmp_attr_u_8({type = i32}),@aggMap::@tmp_attr_u_9({type = i32})] (%arg0: !tuples.tuple){
      %12 = db.constant(120 : i32) : i32
      %13 = db.constant(90 : i32) : i32
      %14 = db.constant(60 : i32) : i32
      %15 = db.constant(30 : i32) : i32
      %16 = tuples.getcol %arg0 @store_returns::@sr_returned_date_sk__notnull : i32
      %17 = db.as_nullable %16 : i32 -> <i32>
      %18 = tuples.getcol %arg0 @store_sales::@ss_sold_date_sk__notnull : i32
      %19 = db.as_nullable %18 : i32 -> <i32>
      %20 = db.sub %17 : !db.nullable<i32>, %19 : !db.nullable<i32>
      %21 = db.compare lte %20 : !db.nullable<i32>, %15 : i32
      %22 = db.derive_truth %21 : !db.nullable<i1>
      %23 = arith.extui %22 : i1 to i32
      %24 = db.between %20 : !db.nullable<i32> between %15 : i32, %14 : i32, lowerInclusive : false, upperInclusive : true
      %25 = db.derive_truth %24 : !db.nullable<i1>
      %26 = arith.extui %25 : i1 to i32
      %27 = db.between %20 : !db.nullable<i32> between %14 : i32, %13 : i32, lowerInclusive : false, upperInclusive : true
      %28 = db.derive_truth %27 : !db.nullable<i1>
      %29 = arith.extui %28 : i1 to i32
      %30 = db.between %20 : !db.nullable<i32> between %13 : i32, %12 : i32, lowerInclusive : false, upperInclusive : true
      %31 = db.derive_truth %30 : !db.nullable<i1>
      %32 = arith.extui %31 : i1 to i32
      %33 = db.compare gt %20 : !db.nullable<i32>, %12 : i32
      %34 = db.derive_truth %33 : !db.nullable<i1>
      %35 = arith.extui %34 : i1 to i32
      tuples.return %23, %26, %29, %32, %35 : i32, i32, i32, i32, i32
    } attributes {rows = 71522105.291582495 : f64}
    %10 = dbq.aggregate %9 [@store::@s_store_name,@store::@s_company_id,@store::@s_street_number,@store::@s_street_name,@store::@s_street_type,@store::@s_suite_number,@store::@s_city,@store::@s_county,@store::@s_state,@store::@s_zip] computes : [@tmp_attr_u_4::@sum_0({type = i32}),@tmp_attr_u_3::@sum_1({type = i32}),@tmp_attr_u_2::@sum_2({type = i32}),@tmp_attr::@sum_3({type = i32}),@tmp_attr_u_1::@sum_4({type = i32})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %12 = relalg.aggrfn sum @aggMap::@tmp_attr_u_5 %arg0 : i32
      %13 = relalg.aggrfn sum @aggMap::@tmp_attr_u_6 %arg0 : i32
      %14 = relalg.aggrfn sum @aggMap::@tmp_attr_u_7 %arg0 : i32
      %15 = relalg.aggrfn sum @aggMap::@tmp_attr_u_8 %arg0 : i32
      %16 = relalg.aggrfn sum @aggMap::@tmp_attr_u_9 %arg0 : i32
      tuples.return %12, %13, %14, %15, %16 : i32, i32, i32, i32, i32
    } strategy = hash attributes {rows = 71522105.291582495 : f64}
    %11 = dbq.topk 100 %10 [(@store::@s_store_name,asc),(@store::@s_company_id,asc),(@store::@s_street_number,asc),(@store::@s_street_name,asc),(@store::@s_street_type,asc),(@store::@s_suite_number,asc),(@store::@s_city,asc),(@store::@s_county,asc),(@store::@s_state,asc),(@store::@s_zip,asc)] strategy = heap
    dbq.result %11 [@store::@s_store_name,@store::@s_company_id,@store::@s_street_number,@store::@s_street_name,@store::@s_street_type,@store::@s_suite_number,@store::@s_city,@store::@s_county,@store::@s_state,@store::@s_zip,@tmp_attr_u_4::@sum_0,@tmp_attr_u_3::@sum_1,@tmp_attr_u_2::@sum_2,@tmp_attr::@sum_3,@tmp_attr_u_1::@sum_4] => ["s_store_name", "s_company_id", "s_street_number", "s_street_name", "s_street_type", "s_suite_number", "s_city", "s_county", "s_state", "s_zip", "30 days", "31-60 days", "61-90 days", "91-120 days", ">120 days"] : !subop.local_table<[s_store_name$0 : !db.nullable<!db.string>, s_company_id$0 : !db.nullable<i32>, s_street_number$0 : !db.nullable<!db.string>, s_street_name$0 : !db.nullable<!db.string>, s_street_type$0 : !db.nullable<!db.char<15>>, s_suite_number$0 : !db.nullable<!db.char<10>>, s_city$0 : !db.nullable<!db.string>, s_county$0 : !db.nullable<!db.string>, s_state$0 : !db.nullable<!db.char<2>>, s_zip$0 : !db.nullable<!db.char<10>>, sum_0$0 : i32, sum_1$0 : i32, sum_2$0 : i32, sum_3$0 : i32, sum_4$0 : i32], ["s_store_name", "s_company_id", "s_street_number", "s_street_name", "s_street_type", "s_suite_number", "s_city", "s_county", "s_state", "s_zip", "30 days", "31-60 days", "61-90 days", "91-120 days", ">120 days"]> {result_id = 0 : i32}
    return
  }
}

