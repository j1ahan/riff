module {
  dbq.table @pre {columns = {adsh = !db.string, line = i32, rfile = !db.string, stmt = !db.string}, indexes = {pre.pk = ["adsh", "report", "line"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["stmt not null"], rows = 0x41624FE3E0000000 : f64, table_identifier = "pre", total_rows = 0x41624FE3E0000000 : f64} strategy = full columns: {adsh => @pre::@adsh({type = !db.string}), line => @pre::@line({type = i32}), rfile => @pre::@rfile({type = !db.string}), stmt => @pre::@stmt__notnull({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF0000040000000000000073746D7400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.aggregate %0 [@pre::@stmt__notnull,@pre::@rfile] computes : [@tmp_attr_u_2::@count_0({type = i64}),@tmp_attr_u_1::@count_1({type = i64}),@aggr_rw::@rw0({type = i32}),@aggr_rw::@rw1({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %5 = relalg.count %arg0
      %6 = dbq.project distinct [@pre::@adsh] %arg0
      %7 = relalg.aggrfn count @pre::@adsh %6 : i64
      %8 = relalg.aggrfn sum @pre::@line %arg0 : i32
      %9 = relalg.aggrfn count @pre::@line %arg0 : i64
      tuples.return %5, %7, %8, %9 : i64, i64, i32, i64
    } strategy = hash attributes {rows = 0x41624FE3E0000000 : f64}
    %2 = dbq.map %1 computes : [@tmp_attr::@avg_2({type = !db.decimal<38, 19>})] (%arg0: !tuples.tuple){
      %5 = tuples.getcol %arg0 @aggr_rw::@rw0 : i32
      %6 = tuples.getcol %arg0 @aggr_rw::@rw1 : i64
      %7 = db.cast %5 : i32 -> !db.decimal<19, 0>
      %8 = db.cast %6 : i64 -> !db.decimal<19, 0>
      %9 = db.div %7 : !db.decimal<19, 0>, %8 : !db.decimal<19, 0>
      tuples.return %9 : !db.decimal<38, 19>
    } attributes {rows = 0x41624FE3E0000000 : f64}
    %3 = dbq.sort %2 [(@tmp_attr_u_2::@count_0,desc),(@pre::@stmt__notnull,asc),(@pre::@rfile,asc)] {rows = 0x41624FE3E0000000 : f64}
    %4 = dbq.map %3 computes : [@pre::@stmt({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %5 = tuples.getcol %arg0 @pre::@stmt__notnull : !db.string
      %6 = db.as_nullable %5 : !db.string -> <!db.string>
      tuples.return %6 : !db.nullable<!db.string>
    }
    dbq.result %4 [@pre::@stmt,@pre::@rfile,@tmp_attr_u_2::@count_0,@tmp_attr_u_1::@count_1,@tmp_attr::@avg_2] => ["stmt", "rfile", "cnt", "num_filings", "avg_line_num"] : !subop.local_table<[stmt$0 : !db.nullable<!db.string>, rfile$0 : !db.string, count_0$0 : i64, count_1$0 : i64, avg_2$0 : !db.decimal<38, 19>], ["stmt", "rfile", "cnt", "num_filings", "avg_line_num"]> {result_id = 0 : i32}
    return
  }
}

