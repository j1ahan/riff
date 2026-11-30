module {
  dbq.table @lineitem {columns = {l_discount = !db.decimal<12, 2>, l_extendedprice = !db.decimal<12, 2>, l_linestatus = !db.char<1>, l_quantity = !db.decimal<12, 2>, l_returnflag = !db.char<1>, l_shipdate = !db.date<day>, l_tax = !db.decimal<12, 2>}, indexes = {lineitem.pk = ["l_orderkey", "l_linenumber"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["l_shipdate <= '1998-09-02'"], rows = 58814449.421875 : f64, table_identifier = "lineitem", total_rows = 0x418C9A8420000000 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = !db.decimal<12, 2>}), l_extendedprice => @lineitem::@l_extendedprice({type = !db.decimal<12, 2>}), l_linestatus => @lineitem::@l_linestatus({type = !db.char<1>}), l_quantity => @lineitem::@l_quantity({type = !db.decimal<12, 2>}), l_returnflag => @lineitem::@l_returnflag({type = !db.char<1>}), l_shipdate => @lineitem::@l_shipdate({type = !db.date<day>}), l_tax => @lineitem::@l_tax({type = !db.decimal<12, 2>})} datasource: "0000FEFF00000100000000000000FEFF00000A000000000000006C5F73686970646174650000010000000000000000000100020003020003000000000000000000030004000A00000000000000313939382D30392D30320400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.map %0 computes : [@aggMap::@tmp_attr_u_8({type = !db.decimal<33, 4>}),@aggMap::@tmp_attr_u_9({type = !db.decimal<38, 6>})] (%arg0: !tuples.tuple){
      %5 = db.constant(1 : i32) : !db.decimal<21, 2>
      %6 = tuples.getcol %arg0 @lineitem::@l_extendedprice : !db.decimal<12, 2>
      %7 = tuples.getcol %arg0 @lineitem::@l_discount : !db.decimal<12, 2>
      %8 = db.cast %7 : !db.decimal<12, 2> -> !db.decimal<21, 2>
      %9 = db.sub %5 : !db.decimal<21, 2>, %8 : !db.decimal<21, 2>
      %10 = db.mul %6 : !db.decimal<12, 2>, %9 : !db.decimal<21, 2>
      %11 = tuples.getcol %arg0 @lineitem::@l_tax : !db.decimal<12, 2>
      %12 = db.cast %11 : !db.decimal<12, 2> -> !db.decimal<21, 2>
      %13 = db.add %5 : !db.decimal<21, 2>, %12 : !db.decimal<21, 2>
      %14 = db.mul %10 : !db.decimal<33, 4>, %13 : !db.decimal<21, 2>
      tuples.return %10, %14 : !db.decimal<33, 4>, !db.decimal<38, 6>
    } attributes {rows = 58814449.421875 : f64}
    %2 = dbq.aggregate %1 [@lineitem::@l_returnflag,@lineitem::@l_linestatus] computes : [@tmp_attr_u_7::@sum_0({type = !db.decimal<12, 2>}),@tmp_attr_u_6::@sum_1({type = !db.decimal<12, 2>}),@tmp_attr_u_5::@sum_2({type = !db.decimal<33, 4>}),@tmp_attr_u_4::@sum_3({type = !db.decimal<38, 6>}),@tmp_attr::@count_7({type = i64}),@aggr_rw::@rw0({type = !db.decimal<12, 2>}),@aggr_rw::@rw1({type = i64}),@aggr_rw::@rw2({type = !db.decimal<12, 2>}),@aggr_rw::@rw3({type = i64}),@aggr_rw::@rw4({type = !db.decimal<12, 2>}),@aggr_rw::@rw5({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %5 = relalg.aggrfn sum @lineitem::@l_quantity %arg0 : !db.decimal<12, 2>
      %6 = relalg.aggrfn sum @lineitem::@l_extendedprice %arg0 : !db.decimal<12, 2>
      %7 = relalg.aggrfn sum @aggMap::@tmp_attr_u_8 %arg0 : !db.decimal<33, 4>
      %8 = relalg.aggrfn sum @aggMap::@tmp_attr_u_9 %arg0 : !db.decimal<38, 6>
      %9 = relalg.aggrfn count @lineitem::@l_quantity %arg0 : i64
      %10 = relalg.aggrfn count @lineitem::@l_extendedprice %arg0 : i64
      %11 = relalg.aggrfn sum @lineitem::@l_discount %arg0 : !db.decimal<12, 2>
      %12 = relalg.aggrfn count @lineitem::@l_discount %arg0 : i64
      %13 = relalg.count %arg0
      tuples.return %5, %6, %7, %8, %13, %5, %9, %6, %10, %11, %12 : !db.decimal<12, 2>, !db.decimal<12, 2>, !db.decimal<33, 4>, !db.decimal<38, 6>, i64, !db.decimal<12, 2>, i64, !db.decimal<12, 2>, i64, !db.decimal<12, 2>, i64
    } strategy = hash attributes {rows = 58814449.421875 : f64}
    %3 = dbq.map %2 computes : [@tmp_attr_u_3::@avg_4({type = !db.decimal<31, 21>}),@tmp_attr_u_2::@avg_5({type = !db.decimal<31, 21>}),@tmp_attr_u_1::@avg_6({type = !db.decimal<31, 21>})] (%arg0: !tuples.tuple){
      %5 = tuples.getcol %arg0 @aggr_rw::@rw0 : !db.decimal<12, 2>
      %6 = tuples.getcol %arg0 @aggr_rw::@rw5 : i64
      %7 = tuples.getcol %arg0 @aggr_rw::@rw1 : i64
      %8 = tuples.getcol %arg0 @aggr_rw::@rw2 : !db.decimal<12, 2>
      %9 = tuples.getcol %arg0 @aggr_rw::@rw3 : i64
      %10 = tuples.getcol %arg0 @aggr_rw::@rw4 : !db.decimal<12, 2>
      %11 = db.cast %7 : i64 -> !db.decimal<19, 0>
      %12 = db.div %5 : !db.decimal<12, 2>, %11 : !db.decimal<19, 0>
      %13 = db.cast %9 : i64 -> !db.decimal<19, 0>
      %14 = db.div %8 : !db.decimal<12, 2>, %13 : !db.decimal<19, 0>
      %15 = db.cast %6 : i64 -> !db.decimal<19, 0>
      %16 = db.div %10 : !db.decimal<12, 2>, %15 : !db.decimal<19, 0>
      tuples.return %12, %14, %16 : !db.decimal<31, 21>, !db.decimal<31, 21>, !db.decimal<31, 21>
    } attributes {rows = 58814449.421875 : f64}
    %4 = dbq.sort %3 [(@lineitem::@l_returnflag,asc),(@lineitem::@l_linestatus,asc)] {rows = 58814449.421875 : f64}
    dbq.result %4 [@lineitem::@l_returnflag,@lineitem::@l_linestatus,@tmp_attr_u_7::@sum_0,@tmp_attr_u_6::@sum_1,@tmp_attr_u_5::@sum_2,@tmp_attr_u_4::@sum_3,@tmp_attr_u_3::@avg_4,@tmp_attr_u_2::@avg_5,@tmp_attr_u_1::@avg_6,@tmp_attr::@count_7] => ["l_returnflag", "l_linestatus", "sum_qty", "sum_base_price", "sum_disc_price", "sum_charge", "avg_qty", "avg_price", "avg_disc", "count_order"] : !subop.local_table<[l_returnflag$0 : !db.char<1>, l_linestatus$0 : !db.char<1>, sum_0$0 : !db.decimal<12, 2>, sum_1$0 : !db.decimal<12, 2>, sum_2$0 : !db.decimal<33, 4>, sum_3$0 : !db.decimal<38, 6>, avg_4$0 : !db.decimal<31, 21>, avg_5$0 : !db.decimal<31, 21>, avg_6$0 : !db.decimal<31, 21>, count_7$0 : i64], ["l_returnflag", "l_linestatus", "sum_qty", "sum_base_price", "sum_disc_price", "sum_charge", "avg_qty", "avg_price", "avg_disc", "count_order"]> {result_id = 0 : i32}
    return
  }
}

