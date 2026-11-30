module {
  dbq.table @store_sales {columns = {ss_coupon_amt = !db.nullable<!db.decimal<7, 2>>, ss_list_price = !db.nullable<!db.decimal<7, 2>>, ss_wholesale_cost = !db.nullable<!db.decimal<7, 2>>}, indexes = {store_sales.pk = ["ss_item_sk", "ss_ticket_number"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["ss_quantity not null", "ss_quantity >= 0", "ss_quantity <= 5", "ss_quantity not null", "ss_quantity not null"], rows = 1321920.4853515625 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_coupon_amt => @store_sales::@ss_coupon_amt({type = !db.nullable<!db.decimal<7, 2>>}), ss_list_price => @store_sales::@ss_list_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_wholesale_cost => @store_sales::@ss_wholesale_cost({type = !db.nullable<!db.decimal<7, 2>>})} datasource: "0000FEFF00000500000000000000FEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200050200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200030200030001000000000000000300040005000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.filter %0 (%arg0: !tuples.tuple){
      %30 = db.constant("20.00") : !db.decimal<7, 2>
      %31 = db.constant(0 : i32) : !db.decimal<7, 2>
      %32 = db.constant("5429.00") : !db.decimal<7, 2>
      %33 = db.constant(4429 : i32) : !db.decimal<7, 2>
      %34 = db.constant("42.00") : !db.decimal<7, 2>
      %35 = db.constant(32 : i32) : !db.decimal<7, 2>
      %36 = tuples.getcol %arg0 @store_sales::@ss_list_price : !db.nullable<!db.decimal<7, 2>>
      %37 = db.between %36 : !db.nullable<!db.decimal<7, 2>> between %35 : !db.decimal<7, 2>, %34 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %38 = tuples.getcol %arg0 @store_sales::@ss_coupon_amt : !db.nullable<!db.decimal<7, 2>>
      %39 = db.between %38 : !db.nullable<!db.decimal<7, 2>> between %33 : !db.decimal<7, 2>, %32 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %40 = tuples.getcol %arg0 @store_sales::@ss_wholesale_cost : !db.nullable<!db.decimal<7, 2>>
      %41 = db.between %40 : !db.nullable<!db.decimal<7, 2>> between %31 : !db.decimal<7, 2>, %30 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %42 = db.or %37, %39, %41 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %42 : !db.nullable<i1>
    } attributes {evaluationCost = 1.500000e+01 : f64, rows = 450015.484375 : f64, selectivity = 0.259765625 : f64}
    %2 = dbq.aggregate %1 [] computes : [@tmp_attr_u_1::@count_1({type = i64}),@tmp_attr::@count_2({type = i64}),@aggr_rw::@rw0({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw::@rw1({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %30 = relalg.aggrfn sum @store_sales::@ss_list_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      %31 = relalg.aggrfn count @store_sales::@ss_list_price %arg0 : i64
      %32 = dbq.project distinct [@store_sales::@ss_list_price] %arg0
      %33 = relalg.aggrfn count @store_sales::@ss_list_price %32 : i64
      tuples.return %31, %33, %30, %31 : i64, i64, !db.nullable<!db.decimal<7, 2>>, i64
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %3 = dbq.map %2 computes : [@tmp_attr_u_2::@avg_0({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %30 = tuples.getcol %arg0 @aggr_rw::@rw0 : !db.nullable<!db.decimal<7, 2>>
      %31 = tuples.getcol %arg0 @aggr_rw::@rw1 : i64
      %32 = db.cast %31 : i64 -> !db.decimal<19, 0>
      %33 = db.div %30 : !db.nullable<!db.decimal<7, 2>>, %32 : !db.decimal<19, 0>
      tuples.return %33 : !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 1.000000e+00 : f64}
    %4 = dbq.scan  {pushdown = ["ss_quantity not null", "ss_quantity >= 6", "ss_quantity <= 10", "ss_quantity not null", "ss_quantity not null"], rows = 1181290.646484375 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_coupon_amt => @store_sales_u_1::@ss_coupon_amt({type = !db.nullable<!db.decimal<7, 2>>}), ss_list_price => @store_sales_u_1::@ss_list_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_wholesale_cost => @store_sales_u_1::@ss_wholesale_cost({type = !db.nullable<!db.decimal<7, 2>>})} datasource: "0000FEFF00000500000000000000FEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200050200030001000000000000000300040006000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E746974790000010000000000000000000100020003020003000100000000000000030004000A000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.filter %4 (%arg0: !tuples.tuple){
      %30 = db.constant("28.00") : !db.decimal<7, 2>
      %31 = db.constant(8 : i32) : !db.decimal<7, 2>
      %32 = db.constant("5727.00") : !db.decimal<7, 2>
      %33 = db.constant(4727 : i32) : !db.decimal<7, 2>
      %34 = db.constant("180.00") : !db.decimal<7, 2>
      %35 = db.constant(170 : i32) : !db.decimal<7, 2>
      %36 = tuples.getcol %arg0 @store_sales_u_1::@ss_list_price : !db.nullable<!db.decimal<7, 2>>
      %37 = db.between %36 : !db.nullable<!db.decimal<7, 2>> between %35 : !db.decimal<7, 2>, %34 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %38 = tuples.getcol %arg0 @store_sales_u_1::@ss_coupon_amt : !db.nullable<!db.decimal<7, 2>>
      %39 = db.between %38 : !db.nullable<!db.decimal<7, 2>> between %33 : !db.decimal<7, 2>, %32 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %40 = tuples.getcol %arg0 @store_sales_u_1::@ss_wholesale_cost : !db.nullable<!db.decimal<7, 2>>
      %41 = db.between %40 : !db.nullable<!db.decimal<7, 2>> between %31 : !db.decimal<7, 2>, %30 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %42 = db.or %37, %39, %41 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %42 : !db.nullable<i1>
    } attributes {evaluationCost = 1.500000e+01 : f64, rows = 309385.6455078125 : f64, selectivity = 0.23046875 : f64}
    %6 = dbq.aggregate %5 [] computes : [@tmp_attr_u_4::@count_4({type = i64}),@tmp_attr_u_3::@count_5({type = i64}),@aggr_rw_u_1::@rw0({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw_u_1::@rw1({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %30 = relalg.aggrfn sum @store_sales_u_1::@ss_list_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      %31 = relalg.aggrfn count @store_sales_u_1::@ss_list_price %arg0 : i64
      %32 = dbq.project distinct [@store_sales_u_1::@ss_list_price] %arg0
      %33 = relalg.aggrfn count @store_sales_u_1::@ss_list_price %32 : i64
      tuples.return %31, %33, %30, %31 : i64, i64, !db.nullable<!db.decimal<7, 2>>, i64
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %7 = dbq.map %6 computes : [@tmp_attr_u_5::@avg_3({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %30 = tuples.getcol %arg0 @aggr_rw_u_1::@rw0 : !db.nullable<!db.decimal<7, 2>>
      %31 = tuples.getcol %arg0 @aggr_rw_u_1::@rw1 : i64
      %32 = db.cast %31 : i64 -> !db.decimal<19, 0>
      %33 = db.div %30 : !db.nullable<!db.decimal<7, 2>>, %32 : !db.decimal<19, 0>
      tuples.return %33 : !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 1.000000e+00 : f64}
    %8 = dbq.crossproduct %3, %7
    %9 = dbq.scan  {pushdown = ["ss_quantity not null", "ss_quantity >= 11", "ss_quantity <= 15", "ss_quantity not null", "ss_quantity not null"], rows = 1153164.6787109375 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_coupon_amt => @store_sales_u_2::@ss_coupon_amt({type = !db.nullable<!db.decimal<7, 2>>}), ss_list_price => @store_sales_u_2::@ss_list_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_wholesale_cost => @store_sales_u_2::@ss_wholesale_cost({type = !db.nullable<!db.decimal<7, 2>>})} datasource: "0000FEFF00000500000000000000FEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E746974790000010000000000000000000100020005020003000100000000000000030004000B000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E746974790000010000000000000000000100020003020003000100000000000000030004000F000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %10 = dbq.filter %9 (%arg0: !tuples.tuple){
      %30 = db.constant("63.00") : !db.decimal<7, 2>
      %31 = db.constant(43 : i32) : !db.decimal<7, 2>
      %32 = db.constant("10657.00") : !db.decimal<7, 2>
      %33 = db.constant(9657 : i32) : !db.decimal<7, 2>
      %34 = db.constant("134.00") : !db.decimal<7, 2>
      %35 = db.constant(124 : i32) : !db.decimal<7, 2>
      %36 = tuples.getcol %arg0 @store_sales_u_2::@ss_list_price : !db.nullable<!db.decimal<7, 2>>
      %37 = db.between %36 : !db.nullable<!db.decimal<7, 2>> between %35 : !db.decimal<7, 2>, %34 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %38 = tuples.getcol %arg0 @store_sales_u_2::@ss_coupon_amt : !db.nullable<!db.decimal<7, 2>>
      %39 = db.between %38 : !db.nullable<!db.decimal<7, 2>> between %33 : !db.decimal<7, 2>, %32 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %40 = tuples.getcol %arg0 @store_sales_u_2::@ss_wholesale_cost : !db.nullable<!db.decimal<7, 2>>
      %41 = db.between %40 : !db.nullable<!db.decimal<7, 2>> between %31 : !db.decimal<7, 2>, %30 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %42 = db.or %37, %39, %41 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %42 : !db.nullable<i1>
    } attributes {evaluationCost = 1.500000e+01 : f64, rows = 140629.8388671875 : f64, selectivity = 0.244140625 : f64}
    %11 = dbq.aggregate %10 [] computes : [@tmp_attr_u_7::@count_7({type = i64}),@tmp_attr_u_6::@count_8({type = i64}),@aggr_rw_u_2::@rw0({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw_u_2::@rw1({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %30 = relalg.aggrfn sum @store_sales_u_2::@ss_list_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      %31 = relalg.aggrfn count @store_sales_u_2::@ss_list_price %arg0 : i64
      %32 = dbq.project distinct [@store_sales_u_2::@ss_list_price] %arg0
      %33 = relalg.aggrfn count @store_sales_u_2::@ss_list_price %32 : i64
      tuples.return %31, %33, %30, %31 : i64, i64, !db.nullable<!db.decimal<7, 2>>, i64
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %12 = dbq.map %11 computes : [@tmp_attr_u_8::@avg_6({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %30 = tuples.getcol %arg0 @aggr_rw_u_2::@rw0 : !db.nullable<!db.decimal<7, 2>>
      %31 = tuples.getcol %arg0 @aggr_rw_u_2::@rw1 : i64
      %32 = db.cast %31 : i64 -> !db.decimal<19, 0>
      %33 = db.div %30 : !db.nullable<!db.decimal<7, 2>>, %32 : !db.decimal<19, 0>
      tuples.return %33 : !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 1.000000e+00 : f64}
    %13 = dbq.crossproduct %8, %12
    %14 = dbq.scan  {pushdown = ["ss_quantity not null", "ss_quantity >= 16", "ss_quantity <= 20", "ss_quantity not null", "ss_quantity not null"], rows = 1490676.2919921875 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_coupon_amt => @store_sales_u_3::@ss_coupon_amt({type = !db.nullable<!db.decimal<7, 2>>}), ss_list_price => @store_sales_u_3::@ss_list_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_wholesale_cost => @store_sales_u_3::@ss_wholesale_cost({type = !db.nullable<!db.decimal<7, 2>>})} datasource: "0000FEFF00000500000000000000FEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200050200030001000000000000000300040010000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200030200030001000000000000000300040014000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %15 = dbq.filter %14 (%arg0: !tuples.tuple){
      %30 = db.constant("54.00") : !db.decimal<7, 2>
      %31 = db.constant(34 : i32) : !db.decimal<7, 2>
      %32 = db.constant("18161.00") : !db.decimal<7, 2>
      %33 = db.constant(17161 : i32) : !db.decimal<7, 2>
      %34 = db.constant("114.00") : !db.decimal<7, 2>
      %35 = db.constant(104 : i32) : !db.decimal<7, 2>
      %36 = tuples.getcol %arg0 @store_sales_u_3::@ss_list_price : !db.nullable<!db.decimal<7, 2>>
      %37 = db.between %36 : !db.nullable<!db.decimal<7, 2>> between %35 : !db.decimal<7, 2>, %34 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %38 = tuples.getcol %arg0 @store_sales_u_3::@ss_coupon_amt : !db.nullable<!db.decimal<7, 2>>
      %39 = db.between %38 : !db.nullable<!db.decimal<7, 2>> between %33 : !db.decimal<7, 2>, %32 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %40 = tuples.getcol %arg0 @store_sales_u_3::@ss_wholesale_cost : !db.nullable<!db.decimal<7, 2>>
      %41 = db.between %40 : !db.nullable<!db.decimal<7, 2>> between %31 : !db.decimal<7, 2>, %30 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %42 = db.or %37, %39, %41 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %42 : !db.nullable<i1>
    } attributes {evaluationCost = 1.500000e+01 : f64, rows = 478141.4521484375 : f64, selectivity = 0.2646484375 : f64}
    %16 = dbq.aggregate %15 [] computes : [@tmp_attr_u_10::@count_10({type = i64}),@tmp_attr_u_9::@count_11({type = i64}),@aggr_rw_u_3::@rw0({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw_u_3::@rw1({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %30 = relalg.aggrfn sum @store_sales_u_3::@ss_list_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      %31 = relalg.aggrfn count @store_sales_u_3::@ss_list_price %arg0 : i64
      %32 = dbq.project distinct [@store_sales_u_3::@ss_list_price] %arg0
      %33 = relalg.aggrfn count @store_sales_u_3::@ss_list_price %32 : i64
      tuples.return %31, %33, %30, %31 : i64, i64, !db.nullable<!db.decimal<7, 2>>, i64
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %17 = dbq.map %16 computes : [@tmp_attr_u_11::@avg_9({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %30 = tuples.getcol %arg0 @aggr_rw_u_3::@rw1 : i64
      %31 = tuples.getcol %arg0 @aggr_rw_u_3::@rw0 : !db.nullable<!db.decimal<7, 2>>
      %32 = db.cast %30 : i64 -> !db.decimal<19, 0>
      %33 = db.div %31 : !db.nullable<!db.decimal<7, 2>>, %32 : !db.decimal<19, 0>
      tuples.return %33 : !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 1.000000e+00 : f64}
    %18 = dbq.crossproduct %13, %17
    %19 = dbq.scan  {pushdown = ["ss_quantity not null", "ss_quantity >= 21", "ss_quantity <= 25", "ss_quantity not null", "ss_quantity not null"], rows = 1490676.2919921875 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_coupon_amt => @store_sales_u_4::@ss_coupon_amt({type = !db.nullable<!db.decimal<7, 2>>}), ss_list_price => @store_sales_u_4::@ss_list_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_wholesale_cost => @store_sales_u_4::@ss_wholesale_cost({type = !db.nullable<!db.decimal<7, 2>>})} datasource: "0000FEFF00000500000000000000FEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200050200030001000000000000000300040015000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200030200030001000000000000000300040019000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %20 = dbq.filter %19 (%arg0: !tuples.tuple){
      %30 = db.constant("76.00") : !db.decimal<7, 2>
      %31 = db.constant(56 : i32) : !db.decimal<7, 2>
      %32 = db.constant("18064.00") : !db.decimal<7, 2>
      %33 = db.constant(17064 : i32) : !db.decimal<7, 2>
      %34 = db.constant("83.00") : !db.decimal<7, 2>
      %35 = db.constant(73 : i32) : !db.decimal<7, 2>
      %36 = tuples.getcol %arg0 @store_sales_u_4::@ss_list_price : !db.nullable<!db.decimal<7, 2>>
      %37 = db.between %36 : !db.nullable<!db.decimal<7, 2>> between %35 : !db.decimal<7, 2>, %34 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %38 = tuples.getcol %arg0 @store_sales_u_4::@ss_coupon_amt : !db.nullable<!db.decimal<7, 2>>
      %39 = db.between %38 : !db.nullable<!db.decimal<7, 2>> between %33 : !db.decimal<7, 2>, %32 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %40 = tuples.getcol %arg0 @store_sales_u_4::@ss_wholesale_cost : !db.nullable<!db.decimal<7, 2>>
      %41 = db.between %40 : !db.nullable<!db.decimal<7, 2>> between %31 : !db.decimal<7, 2>, %30 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %42 = db.or %37, %39, %41 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %42 : !db.nullable<i1>
    } attributes {evaluationCost = 1.500000e+01 : f64, rows = 196881.7744140625 : f64, selectivity = 0.2255859375 : f64}
    %21 = dbq.aggregate %20 [] computes : [@tmp_attr_u_13::@count_13({type = i64}),@tmp_attr_u_12::@count_14({type = i64}),@aggr_rw_u_4::@rw0({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw_u_4::@rw1({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %30 = relalg.aggrfn sum @store_sales_u_4::@ss_list_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      %31 = relalg.aggrfn count @store_sales_u_4::@ss_list_price %arg0 : i64
      %32 = dbq.project distinct [@store_sales_u_4::@ss_list_price] %arg0
      %33 = relalg.aggrfn count @store_sales_u_4::@ss_list_price %32 : i64
      tuples.return %31, %33, %30, %31 : i64, i64, !db.nullable<!db.decimal<7, 2>>, i64
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %22 = dbq.map %21 computes : [@tmp_attr_u_14::@avg_12({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %30 = tuples.getcol %arg0 @aggr_rw_u_4::@rw0 : !db.nullable<!db.decimal<7, 2>>
      %31 = tuples.getcol %arg0 @aggr_rw_u_4::@rw1 : i64
      %32 = db.cast %31 : i64 -> !db.decimal<19, 0>
      %33 = db.div %30 : !db.nullable<!db.decimal<7, 2>>, %32 : !db.decimal<19, 0>
      tuples.return %33 : !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 1.000000e+00 : f64}
    %23 = dbq.crossproduct %18, %22
    %24 = dbq.scan  {pushdown = ["ss_quantity not null", "ss_quantity >= 26", "ss_quantity <= 30", "ss_quantity not null", "ss_quantity not null"], rows = 1434424.3564453125 : f64, table_identifier = "store_sales", total_rows = 0x417B777DF0000000 : f64} strategy = full columns: {ss_coupon_amt => @store_sales_u_5::@ss_coupon_amt({type = !db.nullable<!db.decimal<7, 2>>}), ss_list_price => @store_sales_u_5::@ss_list_price({type = !db.nullable<!db.decimal<7, 2>>}), ss_wholesale_cost => @store_sales_u_5::@ss_wholesale_cost({type = !db.nullable<!db.decimal<7, 2>>})} datasource: "0000FEFF00000500000000000000FEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E746974790000010000000000000000000100020005020003000100000000000000030004001A000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E746974790000010000000000000000000100020003020003000100000000000000030004001E000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000B0000000000000073735F7175616E7469747900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %25 = dbq.filter %24 (%arg0: !tuples.tuple){
      %30 = db.constant("74.00") : !db.decimal<7, 2>
      %31 = db.constant(54 : i32) : !db.decimal<7, 2>
      %32 = db.constant("11899.00") : !db.decimal<7, 2>
      %33 = db.constant(10899 : i32) : !db.decimal<7, 2>
      %34 = db.constant("75.00") : !db.decimal<7, 2>
      %35 = db.constant(65 : i32) : !db.decimal<7, 2>
      %36 = tuples.getcol %arg0 @store_sales_u_5::@ss_list_price : !db.nullable<!db.decimal<7, 2>>
      %37 = db.between %36 : !db.nullable<!db.decimal<7, 2>> between %35 : !db.decimal<7, 2>, %34 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %38 = tuples.getcol %arg0 @store_sales_u_5::@ss_coupon_amt : !db.nullable<!db.decimal<7, 2>>
      %39 = db.between %38 : !db.nullable<!db.decimal<7, 2>> between %33 : !db.decimal<7, 2>, %32 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %40 = tuples.getcol %arg0 @store_sales_u_5::@ss_wholesale_cost : !db.nullable<!db.decimal<7, 2>>
      %41 = db.between %40 : !db.nullable<!db.decimal<7, 2>> between %31 : !db.decimal<7, 2>, %30 : !db.decimal<7, 2>, lowerInclusive : true, upperInclusive : true
      %42 = db.or %37, %39, %41 : !db.nullable<i1>, !db.nullable<i1>, !db.nullable<i1>
      tuples.return %42 : !db.nullable<i1>
    } attributes {evaluationCost = 1.500000e+01 : f64, rows = 281259.677734375 : f64, selectivity = 2.187500e-01 : f64}
    %26 = dbq.aggregate %25 [] computes : [@tmp_attr_u_16::@count_16({type = i64}),@tmp_attr_u_15::@count_17({type = i64}),@aggr_rw_u_5::@rw0({type = !db.nullable<!db.decimal<7, 2>>}),@aggr_rw_u_5::@rw1({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %30 = relalg.aggrfn sum @store_sales_u_5::@ss_list_price %arg0 : !db.nullable<!db.decimal<7, 2>>
      %31 = relalg.aggrfn count @store_sales_u_5::@ss_list_price %arg0 : i64
      %32 = dbq.project distinct [@store_sales_u_5::@ss_list_price] %arg0
      %33 = relalg.aggrfn count @store_sales_u_5::@ss_list_price %32 : i64
      tuples.return %31, %33, %30, %31 : i64, i64, !db.nullable<!db.decimal<7, 2>>, i64
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %27 = dbq.map %26 computes : [@tmp_attr_u_17::@avg_15({type = !db.nullable<!db.decimal<26, 21>>})] (%arg0: !tuples.tuple){
      %30 = tuples.getcol %arg0 @aggr_rw_u_5::@rw1 : i64
      %31 = tuples.getcol %arg0 @aggr_rw_u_5::@rw0 : !db.nullable<!db.decimal<7, 2>>
      %32 = db.cast %30 : i64 -> !db.decimal<19, 0>
      %33 = db.div %31 : !db.nullable<!db.decimal<7, 2>>, %32 : !db.decimal<19, 0>
      tuples.return %33 : !db.nullable<!db.decimal<26, 21>>
    } attributes {rows = 1.000000e+00 : f64}
    %28 = dbq.crossproduct %23, %27
    %29 = dbq.limit 100 %28
    dbq.result %29 [@tmp_attr_u_2::@avg_0,@tmp_attr_u_1::@count_1,@tmp_attr::@count_2,@tmp_attr_u_5::@avg_3,@tmp_attr_u_4::@count_4,@tmp_attr_u_3::@count_5,@tmp_attr_u_8::@avg_6,@tmp_attr_u_7::@count_7,@tmp_attr_u_6::@count_8,@tmp_attr_u_11::@avg_9,@tmp_attr_u_10::@count_10,@tmp_attr_u_9::@count_11,@tmp_attr_u_14::@avg_12,@tmp_attr_u_13::@count_13,@tmp_attr_u_12::@count_14,@tmp_attr_u_17::@avg_15,@tmp_attr_u_16::@count_16,@tmp_attr_u_15::@count_17] => ["b1_lp", "b1_cnt", "b1_cntd", "b2_lp", "b2_cnt", "b2_cntd", "b3_lp", "b3_cnt", "b3_cntd", "b4_lp", "b4_cnt", "b4_cntd", "b5_lp", "b5_cnt", "b5_cntd", "b6_lp", "b6_cnt", "b6_cntd"] : !subop.local_table<[avg_0$0 : !db.nullable<!db.decimal<26, 21>>, count_1$0 : i64, count_2$0 : i64, avg_3$0 : !db.nullable<!db.decimal<26, 21>>, count_4$0 : i64, count_5$0 : i64, avg_6$0 : !db.nullable<!db.decimal<26, 21>>, count_7$0 : i64, count_8$0 : i64, avg_9$0 : !db.nullable<!db.decimal<26, 21>>, count_10$0 : i64, count_11$0 : i64, avg_12$0 : !db.nullable<!db.decimal<26, 21>>, count_13$0 : i64, count_14$0 : i64, avg_15$0 : !db.nullable<!db.decimal<26, 21>>, count_16$0 : i64, count_17$0 : i64], ["b1_lp", "b1_cnt", "b1_cntd", "b2_lp", "b2_cnt", "b2_cntd", "b3_lp", "b3_cnt", "b3_cntd", "b4_lp", "b4_cnt", "b4_cntd", "b5_lp", "b5_cnt", "b5_cntd", "b6_lp", "b6_cnt", "b6_cntd"]> {result_id = 0 : i32}
    return
  }
}

