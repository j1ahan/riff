module {
  dbq.table @num {columns = {adsh = !db.string, tag = !db.string, uom = !db.string, value = !db.decimal<28, 4>, version = !db.string}}
  dbq.table @pre {columns = {adsh = !db.string, plabel = !db.nullable<!db.string>, stmt = !db.string, tag = !db.string, version = !db.string}, indexes = {pre.pk = ["adsh", "report", "line"]}}
  dbq.table @sub {columns = {adsh = !db.string, name = !db.string}, indexes = {sub.pk = ["adsh"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["uom == 'USD'"], rows = 33360670.690429688 : f64, table_identifier = "num", total_rows = 0x4182C9C908000000 : f64} strategy = full columns: {adsh => @n::@adsh({type = !db.string}), tag => @n::@tag({type = !db.string}), uom => @n::@uom({type = !db.string}), value => @n::@value({type = !db.decimal<28, 4>}), version => @n::@version({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000300000000000000756F6D00000100000000000000000001000200000200030000000000000000000300040003000000000000005553440400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["fy not null", "fy == 2024", "fy not null", "fy not null"], rows = 19346.728515625 : f64, table_identifier = "sub", total_rows = 8.613500e+04 : f64} strategy = full columns: {adsh => @s::@adsh({type = !db.string}), name => @s::@name({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000200000000000000667900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000002000000000000006679000001000000000000000000010002000002000300010000000000000003000400E8070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000200000000000000667900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000200000000000000667900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.filter %0 (%arg0: !tuples.tuple){
      %9 = db.constant(true) : i1
      tuples.return %9 : i1
    } attributes {evaluationCost = 0.000000e+00 : f64, rows = 0x417FB1C560000000 : f64, selectivity = 1.000000e+00 : f64}
    %3 = dbq.scan  {pushdown = ["stmt not null", "stmt == 'CF'", "stmt not null", "stmt not null"], rows = 3047128.5888671875 : f64, table_identifier = "pre", total_rows = 0x41624FE3E0000000 : f64} strategy = full columns: {adsh => @p::@adsh({type = !db.string}), plabel => @p::@plabel({type = !db.nullable<!db.string>}), stmt => @p::@stmt__notnull({type = !db.string}), tag => @p::@tag({type = !db.string}), version => @p::@version({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF0000040000000000000073746D7400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000040000000000000073746D74000001000000000000000000010002000002000300000000000000000003000400020000000000000043460400050000000000000000000500060000000000000000000600FFFFFEFF0000040000000000000073746D7400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000040000000000000073746D7400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.join inner %3, %2  on [@p::@tag,@p::@adsh,@p::@version] = [@n::@tag,@n::@adsh,@n::@version] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 1.5943570921385433E-12 : f64}
    %5 = dbq.join inner %4, %1  on [@n::@adsh] = [@s::@adsh] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8.7072877715735995E-21 : f64}
    %6 = dbq.aggregate %5 [@s::@name,@p::@stmt__notnull,@n::@tag,@p::@plabel] computes : [@tmp_attr_u_1::@sum_0({type = !db.decimal<28, 4>}),@tmp_attr::@count_1({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %9 = relalg.aggrfn sum @n::@value %arg0 : !db.decimal<28, 4>
      %10 = relalg.count %arg0
      tuples.return %9, %10 : !db.decimal<28, 4>, i64
    } strategy = hash attributes {rows = 8.7072877715735995E-21 : f64}
    %7 = dbq.topk 200 %6 [(@tmp_attr_u_1::@sum_0,desc),(@s::@name,asc),(@n::@tag,asc),(@p::@plabel,asc)] strategy = heap
    %8 = dbq.map %7 computes : [@p::@stmt({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %9 = tuples.getcol %arg0 @p::@stmt__notnull : !db.string
      %10 = db.as_nullable %9 : !db.string -> <!db.string>
      tuples.return %10 : !db.nullable<!db.string>
    }
    dbq.result %8 [@s::@name,@p::@stmt,@n::@tag,@p::@plabel,@tmp_attr_u_1::@sum_0,@tmp_attr::@count_1] => ["name", "stmt", "tag", "plabel", "total_value", "cnt"] : !subop.local_table<[name$0 : !db.string, stmt$0 : !db.nullable<!db.string>, tag$0 : !db.string, plabel$0 : !db.nullable<!db.string>, sum_0$0 : !db.decimal<28, 4>, count_1$0 : i64], ["name", "stmt", "tag", "plabel", "total_value", "cnt"]> {result_id = 0 : i32}
    return
  }
}

