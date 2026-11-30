module {
  dbq.table @num {columns = {adsh = !db.string, tag = !db.string, uom = !db.string, value = !db.decimal<28, 4>}}
  dbq.table @sub {columns = {adsh = !db.string, name = !db.string}, indexes = {sub.pk = ["adsh"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["uom == 'shares'"], rows = 3039784.2958984375 : f64, table_identifier = "num", total_rows = 0x4182C9C908000000 : f64} strategy = full columns: {adsh => @n::@adsh({type = !db.string}), tag => @n::@tag({type = !db.string}), uom => @n::@uom({type = !db.string}), value => @n::@value({type = !db.decimal<28, 4>})} datasource: "0000FEFF00000100000000000000FEFF00000300000000000000756F6D00000100000000000000000001000200000200030000000000000000000300040006000000000000007368617265730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["fy not null", "fy == 2024", "fy not null", "fy not null"], rows = 19346.728515625 : f64, table_identifier = "sub", total_rows = 8.613500e+04 : f64} strategy = full columns: {adsh => @s::@adsh({type = !db.string}), name => @s::@name({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000200000000000000667900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000002000000000000006679000001000000000000000000010002000002000300010000000000000003000400E8070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000200000000000000667900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000200000000000000667900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.filter %0 (%arg0: !tuples.tuple){
      %9 = db.constant(true) : i1
      tuples.return %9 : i1
    } attributes {evaluationCost = 0.000000e+00 : f64, rows = 0x414796B900000000 : f64, selectivity = 1.000000e+00 : f64}
    %3 = dbq.scan  {pushdown = ["uom == 'shares'"], rows = 3039784.2958984375 : f64, table_identifier = "num", total_rows = 0x4182C9C908000000 : f64} strategy = full columns: {adsh => @num::@adsh({type = !db.string}), tag => @num::@tag({type = !db.string}), uom => @num::@uom({type = !db.string}), value => @num::@value({type = !db.decimal<28, 4>})} datasource: "0000FEFF00000100000000000000FEFF00000300000000000000756F6D00000100000000000000000001000200000200030000000000000000000300040006000000000000007368617265730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.filter %3 (%arg0: !tuples.tuple){
      %9 = db.constant(true) : i1
      tuples.return %9 : i1
    } attributes {evaluationCost = 0.000000e+00 : f64, rows = 3039784.2958984375 : f64, selectivity = 1.000000e+00 : f64}
    %5 = dbq.aggregate %4 [@num::@adsh,@num::@tag] computes : [@tmp_attr::@max_0({type = !db.decimal<28, 4>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %9 = relalg.aggrfn max @num::@value %arg0 : !db.decimal<28, 4>
      tuples.return %9 : !db.decimal<28, 4>
    } strategy = hash attributes {rows = 3039784.2958984375 : f64}
    %6 = dbq.join inner %5, %2  on [@num::@tag,@num::@adsh,@tmp_attr::@max_0] = [@n::@tag,@n::@adsh,@n::@value] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 1.5364234068737265E-13 : f64}
    %7 = dbq.join inner %6, %1  on [@n::@adsh] = [@s::@adsh] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8.3908936138558265E-22 : f64}
    %8 = dbq.topk 100 %7 [(@n::@value,desc),(@s::@name,asc),(@n::@tag,asc)] strategy = heap
    dbq.result %8 [@s::@name,@n::@tag,@n::@value] => ["name", "tag", "value"] : !subop.local_table<[name$0 : !db.string, tag$0 : !db.string, value$0 : !db.decimal<28, 4>], ["name", "tag", "value"]> {result_id = 0 : i32}
    return
  }
}

