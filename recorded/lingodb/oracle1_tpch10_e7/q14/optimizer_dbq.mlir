module {
  dbq.table @lineitem {columns = {l_discount = !db.decimal<12, 2>, l_extendedprice = !db.decimal<12, 2>, l_partkey = i32, l_shipdate = !db.date<day>}, indexes = {lineitem.pk = ["l_orderkey", "l_linenumber"]}}
  dbq.table @part {columns = {p_partkey = i32, p_type = !db.string}, indexes = {part.pk = ["p_partkey"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["l_shipdate >= '1995-09-01'", "l_shipdate < '1995-10-01'"], rows = 702961.546875 : f64, table_identifier = "lineitem", total_rows = 0x418C9A8420000000 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = !db.decimal<12, 2>}), l_extendedprice => @lineitem::@l_extendedprice({type = !db.decimal<12, 2>}), l_partkey => @lineitem::@l_partkey({type = i32}), l_shipdate => @lineitem::@l_shipdate({type = !db.date<day>})} datasource: "0000FEFF00000200000000000000FEFF00000A000000000000006C5F73686970646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000313939352D30392D30310400050000000000000000000500060000000000000000000600FFFFFEFF00000A000000000000006C5F73686970646174650000010000000000000000000100020002020003000000000000000000030004000A00000000000000313939352D31302D30310400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {rows = 2.000000e+06 : f64, table_identifier = "part", total_rows = 2.000000e+06 : f64} strategy = full columns: {p_partkey => @part::@p_partkey({type = i32}), p_type => @part::@p_type({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.join inner %0, %1  on [@lineitem::@l_partkey] = [@part::@p_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 702961.546875 : f64}
    %3 = dbq.map %2 computes : [@aggMap::@tmp_attr_u_2({type = !db.decimal<33, 4>}),@aggMap::@tmp_attr_u_3({type = !db.decimal<33, 4>})] (%arg0: !tuples.tuple){
      %6 = db.constant(0 : i32) : !db.decimal<33, 4>
      %7 = db.constant(1 : i32) : !db.decimal<21, 2>
      %8 = db.constant("PROMO%") : !db.string
      %9 = tuples.getcol %arg0 @part::@p_type : !db.string
      %10 = db.runtime_call "Like"(%9, %8) : (!db.string, !db.string) -> i1
      %11 = db.derive_truth %10 : i1
      %12 = scf.if %11 -> (!db.decimal<33, 4>) {
        %18 = tuples.getcol %arg0 @lineitem::@l_extendedprice : !db.decimal<12, 2>
        %19 = tuples.getcol %arg0 @lineitem::@l_discount : !db.decimal<12, 2>
        %20 = db.cast %19 : !db.decimal<12, 2> -> !db.decimal<21, 2>
        %21 = db.sub %7 : !db.decimal<21, 2>, %20 : !db.decimal<21, 2>
        %22 = db.mul %18 : !db.decimal<12, 2>, %21 : !db.decimal<21, 2>
        scf.yield %22 : !db.decimal<33, 4>
      } else {
        scf.yield %6 : !db.decimal<33, 4>
      }
      %13 = tuples.getcol %arg0 @lineitem::@l_extendedprice : !db.decimal<12, 2>
      %14 = tuples.getcol %arg0 @lineitem::@l_discount : !db.decimal<12, 2>
      %15 = db.cast %14 : !db.decimal<12, 2> -> !db.decimal<21, 2>
      %16 = db.sub %7 : !db.decimal<21, 2>, %15 : !db.decimal<21, 2>
      %17 = db.mul %13 : !db.decimal<12, 2>, %16 : !db.decimal<21, 2>
      tuples.return %12, %17 : !db.decimal<33, 4>, !db.decimal<33, 4>
    } attributes {rows = 702961.546875 : f64}
    %4 = dbq.aggregate %3 [] computes : [@tmp_attr_u_1::@sum_0({type = !db.nullable<!db.decimal<33, 4>>}),@tmp_attr::@sum_1({type = !db.nullable<!db.decimal<33, 4>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %6 = relalg.aggrfn sum @aggMap::@tmp_attr_u_2 %arg0 : !db.nullable<!db.decimal<33, 4>>
      %7 = relalg.aggrfn sum @aggMap::@tmp_attr_u_3 %arg0 : !db.nullable<!db.decimal<33, 4>>
      tuples.return %6, %7 : !db.nullable<!db.decimal<33, 4>>, !db.nullable<!db.decimal<33, 4>>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %5 = dbq.map %4 computes : [@map_u_3::@tmp_attr_u_4({type = !db.nullable<!db.decimal<38, 6>>})] (%arg0: !tuples.tuple){
      %6 = db.constant("100.00") : !db.decimal<5, 2>
      %7 = tuples.getcol %arg0 @tmp_attr_u_1::@sum_0 : !db.nullable<!db.decimal<33, 4>>
      %8 = db.mul %6 : !db.decimal<5, 2>, %7 : !db.nullable<!db.decimal<33, 4>>
      %9 = tuples.getcol %arg0 @tmp_attr::@sum_1 : !db.nullable<!db.decimal<33, 4>>
      %10 = db.div %8 : !db.nullable<!db.decimal<38, 6>>, %9 : !db.nullable<!db.decimal<33, 4>>
      tuples.return %10 : !db.nullable<!db.decimal<38, 6>>
    } attributes {rows = 1.000000e+00 : f64}
    dbq.result %5 [@map_u_3::@tmp_attr_u_4] => ["promo_revenue"] : !subop.local_table<[tmp_attr_u_4$0 : !db.nullable<!db.decimal<38, 6>>], ["promo_revenue"]> {result_id = 0 : i32}
    return
  }
}

