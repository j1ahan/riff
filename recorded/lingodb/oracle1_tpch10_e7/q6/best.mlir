module {
  dbq.table @lineitem {columns = {l_discount = !db.decimal<12, 2>, l_extendedprice = !db.decimal<12, 2>, l_quantity = !db.decimal<12, 2>, l_shipdate = !db.date<day>}, indexes = {lineitem.pk = ["l_orderkey", "l_linenumber"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["l_discount >= '0.05'", "l_discount <= '0.07'", "l_quantity < 24", "l_shipdate >= '1994-01-01'", "l_shipdate < '1995-01-01'"], rows = 702961.546875 : f64, table_identifier = "lineitem", total_rows = 0x418C9A8420000000 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = !db.decimal<12, 2>}), l_extendedprice => @lineitem::@l_extendedprice({type = !db.decimal<12, 2>}), l_quantity => @lineitem::@l_quantity({type = !db.decimal<12, 2>}), l_shipdate => @lineitem::@l_shipdate({type = !db.date<day>})} datasource: "0000FEFF00000500000000000000FEFF00000A000000000000006C5F646973636F756E740000010000000000000000000100020005020003000000000000000000030004000400000000000000302E30350400050000000000000000000500060000000000000000000600FFFFFEFF00000A000000000000006C5F646973636F756E740000010000000000000000000100020003020003000000000000000000030004000400000000000000302E30370400050000000000000000000500060000000000000000000600FFFFFEFF00000A000000000000006C5F7175616E7469747900000100000000000000000001000200020200030001000000000000000300040018000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A000000000000006C5F73686970646174650000010000000000000000000100020005020003000000000000000000030004000A00000000000000313939342D30312D30310400050000000000000000000500060000000000000000000600FFFFFEFF00000A000000000000006C5F73686970646174650000010000000000000000000100020002020003000000000000000000030004000A00000000000000313939352D30312D30310400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.map %0 computes : [@aggMap::@tmp_attr_u_1({type = !db.decimal<24, 4>})] (%arg0: !tuples.tuple){
      %3 = tuples.getcol %arg0 @lineitem::@l_extendedprice : !db.decimal<12, 2>
      %4 = tuples.getcol %arg0 @lineitem::@l_discount : !db.decimal<12, 2>
      %5 = db.mul %3 : !db.decimal<12, 2>, %4 : !db.decimal<12, 2>
      tuples.return %5 : !db.decimal<24, 4>
    } attributes {rows = 702961.546875 : f64}
    %2 = dbq.aggregate %1 [] computes : [@tmp_attr::@sum_0({type = !db.nullable<!db.decimal<24, 4>>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %3 = relalg.aggrfn sum @aggMap::@tmp_attr_u_1 %arg0 : !db.nullable<!db.decimal<24, 4>>
      tuples.return %3 : !db.nullable<!db.decimal<24, 4>>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %2 [@tmp_attr::@sum_0] => ["revenue"] : !subop.local_table<[sum_0$0 : !db.nullable<!db.decimal<24, 4>>], ["revenue"]> {result_id = 0 : i32}
    return
  }
}

