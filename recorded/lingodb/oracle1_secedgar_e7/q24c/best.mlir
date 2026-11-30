module {
  dbq.table @num {columns = {adsh = !db.string, ddate = i32, tag = !db.string, uom = !db.string, value = !db.decimal<28, 4>, version = !db.string}}
  dbq.table @pre {columns = {adsh = !db.string, inpth = i32, line = i32, negating = i32, plabel = !db.nullable<!db.string>, report = i32, rfile = !db.string, stmt = !db.nullable<!db.string>, tag = !db.string, version = !db.string}, indexes = {pre.pk = ["adsh", "report", "line"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["uom == 'USD'", "ddate >= 20230101", "ddate <= 20241231"], rows = 12736311.416992188 : f64, table_identifier = "num", total_rows = 0x4182C9C908000000 : f64} strategy = full columns: {adsh => @n::@adsh({type = !db.string}), ddate => @n::@ddate({type = i32}), tag => @n::@tag({type = !db.string}), uom => @n::@uom({type = !db.string}), value => @n::@value({type = !db.decimal<28, 4>}), version => @n::@version({type = !db.string})} datasource: "0000FEFF00000300000000000000FEFF00000300000000000000756F6D00000100000000000000000001000200000200030000000000000000000300040003000000000000005553440400050000000000000000000500060000000000000000000600FFFFFEFF000005000000000000006464617465000001000000000000000000010002000502000300010000000000000003000400D5AF3401000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000050000000000000064646174650000010000000000000000000100020003020003000100000000000000030004004FDB3401000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {rows = 0x41624FE3E0000000 : f64, table_identifier = "pre", total_rows = 0x41624FE3E0000000 : f64} strategy = full columns: {adsh => @p::@adsh({type = !db.string}), inpth => @p::@inpth({type = i32}), line => @p::@line({type = i32}), negating => @p::@negating({type = i32}), plabel => @p::@plabel({type = !db.nullable<!db.string>}), report => @p::@report({type = i32}), rfile => @p::@rfile({type = !db.string}), stmt => @p::@stmt({type = !db.nullable<!db.string>}), tag => @p::@tag({type = !db.string}), version => @p::@version({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.filter %0 (%arg0: !tuples.tuple){
      %7 = db.constant(true) : i1
      tuples.return %7 : i1
    } attributes {evaluationCost = 0.000000e+00 : f64, rows = 0x41685119E0000000 : f64, selectivity = 1.000000e+00 : f64}
    %3 = dbq.join anti %2, %1  on [@n::@tag,@n::@version,@n::@adsh] = [@p::@tag,@p::@version,@p::@adsh] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 12745900.523270277 : f64}
    %4 = dbq.aggregate %3 [@n::@tag,@n::@version] computes : [@tmp_attr_u_1::@count_0({type = i64}),@tmp_attr::@sum_2({type = !db.decimal<28, 4>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %7 = relalg.count %arg0
      %8 = relalg.aggrfn sum @n::@value %arg0 : !db.decimal<28, 4>
      tuples.return %7, %8 : i64, !db.decimal<28, 4>
    } strategy = hash attributes {rows = 12745900.523270277 : f64}
    %5 = dbq.filter %4 (%arg0: !tuples.tuple){
      %7 = db.constant(10 : i32) : i64
      %8 = tuples.getcol %arg0 @tmp_attr_u_1::@count_0 : i64
      %9 = db.compare gt %8 : i64, %7 : i64
      tuples.return %9 : i1
    } attributes {evaluationCost = 2.000000e+00 : f64, rows = 3186475.1308175693 : f64}
    %6 = dbq.topk 100 %5 [(@tmp_attr_u_1::@count_0,desc),(@n::@tag,asc),(@n::@version,asc)] strategy = heap
    dbq.result %6 [@n::@tag,@n::@version,@tmp_attr_u_1::@count_0,@tmp_attr::@sum_2] => ["tag", "version", "cnt", "total"] : !subop.local_table<[tag$0 : !db.string, version$0 : !db.string, count_0$0 : i64, sum_2$0 : !db.decimal<28, 4>], ["tag", "version", "cnt", "total"]> {result_id = 0 : i32}
    return
  }
}

