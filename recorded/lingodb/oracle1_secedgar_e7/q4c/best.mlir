module {
  dbq.table @num {columns = {adsh = !db.string, tag = !db.string, uom = !db.string, value = !db.decimal<28, 4>, version = !db.string}}
  dbq.table @pre {columns = {adsh = !db.string, stmt = !db.string, tag = !db.string, version = !db.string}, indexes = {pre.pk = ["adsh", "report", "line"]}}
  dbq.table @sub {columns = {adsh = !db.string, cik = i32, sic = i32}, indexes = {sub.pk = ["adsh"]}}
  dbq.table @tag {columns = {abstract = i32, tag = !db.string, tlabel = !db.nullable<!db.string>, version = !db.string}, indexes = {tag.pk = ["tag", "version"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["uom == 'shares'"], rows = 3039784.2958984375 : f64, table_identifier = "num", total_rows = 0x4182C9C908000000 : f64} strategy = full columns: {adsh => @n::@adsh({type = !db.string}), tag => @n::@tag({type = !db.string}), uom => @n::@uom({type = !db.string}), value => @n::@value({type = !db.decimal<28, 4>}), version => @n::@version({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000300000000000000756F6D00000100000000000000000001000200000200030000000000000000000300040006000000000000007368617265730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["sic not null", "sic >= 6000", "sic <= 6999", "sic not null", "sic not null"], rows = 19851.42578125 : f64, table_identifier = "sub", total_rows = 8.613500e+04 : f64} strategy = full columns: {adsh => @s::@adsh({type = !db.string}), cik => @s::@cik({type = i32}), sic => @s::@sic__notnull({type = i32})} datasource: "0000FEFF00000500000000000000FEFF0000030000000000000073696300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000030000000000000073696300000100000000000000000001000200050200030001000000000000000300040070170000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000300000000000000736963000001000000000000000000010002000302000300010000000000000003000400571B0000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000030000000000000073696300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000030000000000000073696300000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.filter %0 (%arg0: !tuples.tuple){
      %14 = db.constant(true) : i1
      tuples.return %14 : i1
    } attributes {evaluationCost = 0.000000e+00 : f64, rows = 0x414796B900000000 : f64, selectivity = 1.000000e+00 : f64}
    %3 = dbq.scan  {pushdown = ["stmt not null", "stmt == 'EQ'", "stmt not null", "stmt not null"], rows = 1153220.9736328125 : f64, table_identifier = "pre", total_rows = 0x41624FE3E0000000 : f64} strategy = full columns: {adsh => @p::@adsh({type = !db.string}), stmt => @p::@stmt__notnull({type = !db.string}), tag => @p::@tag({type = !db.string}), version => @p::@version({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF0000040000000000000073746D7400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000040000000000000073746D74000001000000000000000000010002000002000300000000000000000003000400020000000000000045510400050000000000000000000500060000000000000000000600FFFFFEFF0000040000000000000073746D7400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000040000000000000073746D7400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.join inner %3, %2  on [@p::@tag,@p::@adsh,@p::@version] = [@n::@tag,@n::@adsh,@n::@version] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 6.2782108645074683E-14 : f64}
    %5 = dbq.join inner %4, %1  on [@n::@adsh] = [@s::@adsh] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3.8924910617272426E-22 : f64}
    %6 = dbq.scan  {pushdown = ["abstract == 0"], rows = 0x4130564600000000 : f64, table_identifier = "tag", total_rows = 0x4130564600000000 : f64} strategy = full columns: {abstract => @t::@abstract({type = i32}), tag => @t::@tag({type = !db.string}), tlabel => @t::@tlabel({type = !db.nullable<!db.string>}), version => @t::@version({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000800000000000000616273747261637400000100000000000000000001000200000200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.join inner %5, %6  on [@n::@tag,@n::@version] = [@t::@tag,@t::@version] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 2.6844093830724543E-33 : f64}
    %8 = dbq.aggregate %7 [@s::@sic__notnull,@t::@tlabel,@p::@stmt__notnull] computes : [@tmp_attr_u_2::@count_0({type = i64}),@tmp_attr_u_1::@sum_2({type = !db.decimal<28, 4>}),@aggr_rw::@rw0({type = !db.decimal<28, 4>}),@aggr_rw::@rw1({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %14 = dbq.project distinct [@s::@cik] %arg0
      %15 = relalg.aggrfn count @s::@cik %14 : i64
      %16 = relalg.aggrfn sum @n::@value %arg0 : !db.decimal<28, 4>
      %17 = relalg.aggrfn count @n::@value %arg0 : i64
      tuples.return %15, %16, %16, %17 : i64, !db.decimal<28, 4>, !db.decimal<28, 4>, i64
    } strategy = hash attributes {rows = 2.6844093830724543E-33 : f64}
    %9 = dbq.filter %8 (%arg0: !tuples.tuple){
      %14 = db.constant(2 : i32) : i64
      %15 = tuples.getcol %arg0 @tmp_attr_u_2::@count_0 : i64
      %16 = db.compare gte %15 : i64, %14 : i64
      tuples.return %16 : i1
    } attributes {evaluationCost = 2.000000e+00 : f64, rows = 6.7110234576811358E-34 : f64}
    %10 = dbq.map %9 computes : [@tmp_attr::@avg_3({type = !db.decimal<38, 14>})] (%arg0: !tuples.tuple){
      %14 = tuples.getcol %arg0 @aggr_rw::@rw0 : !db.decimal<28, 4>
      %15 = tuples.getcol %arg0 @aggr_rw::@rw1 : i64
      %16 = db.cast %15 : i64 -> !db.decimal<19, 0>
      %17 = db.div %14 : !db.decimal<28, 4>, %16 : !db.decimal<19, 0>
      tuples.return %17 : !db.decimal<38, 14>
    } attributes {rows = 6.7110234576811358E-34 : f64}
    %11 = dbq.topk 500 %10 [(@tmp_attr_u_1::@sum_2,desc),(@s::@sic__notnull,asc),(@t::@tlabel,asc)] strategy = heap
    %12 = dbq.map %11 computes : [@s::@sic({type = !db.nullable<i32>})] (%arg0: !tuples.tuple){
      %14 = tuples.getcol %arg0 @s::@sic__notnull : i32
      %15 = db.as_nullable %14 : i32 -> <i32>
      tuples.return %15 : !db.nullable<i32>
    }
    %13 = dbq.map %12 computes : [@p::@stmt({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuple){
      %14 = tuples.getcol %arg0 @p::@stmt__notnull : !db.string
      %15 = db.as_nullable %14 : !db.string -> <!db.string>
      tuples.return %15 : !db.nullable<!db.string>
    }
    dbq.result %13 [@s::@sic,@t::@tlabel,@p::@stmt,@tmp_attr_u_2::@count_0,@tmp_attr_u_1::@sum_2,@tmp_attr::@avg_3] => ["sic", "tlabel", "stmt", "num_companies", "total_value", "avg_value"] : !subop.local_table<[sic$0 : !db.nullable<i32>, tlabel$0 : !db.nullable<!db.string>, stmt$0 : !db.nullable<!db.string>, count_0$0 : i64, sum_2$0 : !db.decimal<28, 4>, avg_3$0 : !db.decimal<38, 14>], ["sic", "tlabel", "stmt", "num_companies", "total_value", "avg_value"]> {result_id = 0 : i32}
    return
  }
}

