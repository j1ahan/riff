module {
  dbq.table @num {columns = {adsh = !db.string, uom = !db.string, value = !db.decimal<28, 4>}}
  dbq.table @sub {columns = {adsh = !db.string, cik = i32, name = !db.string}, indexes = {sub.pk = ["adsh"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["uom == 'shares'"], rows = 3039784.2958984375 : f64, table_identifier = "num", total_rows = 0x4182C9C908000000 : f64} strategy = full columns: {adsh => @n::@adsh({type = !db.string}), uom => @n::@uom({type = !db.string}), value => @n::@value({type = !db.decimal<28, 4>})} datasource: "0000FEFF00000100000000000000FEFF00000300000000000000756F6D00000100000000000000000001000200000200030000000000000000000300040006000000000000007368617265730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["fy not null", "fy == 2022", "fy not null", "fy not null"], rows = 26076.025390625 : f64, table_identifier = "sub", total_rows = 8.613500e+04 : f64} strategy = full columns: {adsh => @s::@adsh({type = !db.string}), cik => @s::@cik({type = i32}), name => @s::@name({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000200000000000000667900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000002000000000000006679000001000000000000000000010002000002000300010000000000000003000400E6070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000200000000000000667900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000200000000000000667900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.filter %0 (%arg0: !tuples.tuple){
      %16 = db.constant(true) : i1
      tuples.return %16 : i1
    } attributes {evaluationCost = 0.000000e+00 : f64, rows = 0x414796B900000000 : f64, selectivity = 1.000000e+00 : f64}
    %3 = dbq.join inner %1, %2  on [@s::@adsh] = [@n::@adsh] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0.024900441982956417 : f64}
    %4 = dbq.aggregate %3 [@s::@name,@s::@cik] computes : [@tmp_attr::@sum_0({type = !db.decimal<28, 4>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %16 = relalg.aggrfn sum @n::@value %arg0 : !db.decimal<28, 4>
      tuples.return %16 : !db.decimal<28, 4>
    } strategy = hash attributes {rows = 0.024900441982956417 : f64}
    %5 = dbq.scan  {pushdown = ["uom == 'shares'"], rows = 3039784.2958984375 : f64, table_identifier = "num", total_rows = 0x4182C9C908000000 : f64} strategy = full columns: {adsh => @n2::@adsh({type = !db.string}), uom => @n2::@uom({type = !db.string}), value => @n2::@value({type = !db.decimal<28, 4>})} datasource: "0000FEFF00000100000000000000FEFF00000300000000000000756F6D00000100000000000000000001000200000200030000000000000000000300040006000000000000007368617265730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.scan  {pushdown = ["fy not null", "fy == 2022", "fy not null", "fy not null"], rows = 26076.025390625 : f64, table_identifier = "sub", total_rows = 8.613500e+04 : f64} strategy = full columns: {adsh => @s2::@adsh({type = !db.string}), cik => @s2::@cik({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000200000000000000667900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000002000000000000006679000001000000000000000000010002000002000300010000000000000003000400E6070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000200000000000000667900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000200000000000000667900000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.filter %5 (%arg0: !tuples.tuple){
      %16 = db.constant(true) : i1
      tuples.return %16 : i1
    } attributes {evaluationCost = 0.000000e+00 : f64, rows = 3039784.2958984375 : f64, selectivity = 1.000000e+00 : f64}
    %8 = dbq.join inner %6, %7  on [@s2::@adsh] = [@n2::@adsh] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0.023355484008789059 : f64}
    %9 = dbq.aggregate %8 [@s2::@cik] computes : [@tmp_attr_u_1::@sum_1({type = !db.decimal<28, 4>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %16 = relalg.aggrfn sum @n2::@value %arg0 : !db.decimal<28, 4>
      tuples.return %16 : !db.decimal<28, 4>
    } strategy = hash attributes {rows = 0.023355484008789059 : f64}
    %10 = dbq.aggregate %9 [] computes : [@aggr_rw_u_2::@rw0({type = !db.nullable<!db.decimal<28, 4>>}),@aggr_rw_u_2::@rw1({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %16 = relalg.aggrfn sum @tmp_attr_u_1::@sum_1 %arg0 : !db.nullable<!db.decimal<28, 4>>
      %17 = relalg.aggrfn count @tmp_attr_u_1::@sum_1 %arg0 : i64
      tuples.return %16, %17 : !db.nullable<!db.decimal<28, 4>>, i64
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    %11 = dbq.map %10 computes : [@tmp_attr_u_2::@avg_2({type = !db.nullable<!db.decimal<38, 14>>})] (%arg0: !tuples.tuple){
      %16 = tuples.getcol %arg0 @aggr_rw_u_2::@rw0 : !db.nullable<!db.decimal<28, 4>>
      %17 = tuples.getcol %arg0 @aggr_rw_u_2::@rw1 : i64
      %18 = db.cast %17 : i64 -> !db.decimal<19, 0>
      %19 = db.div %16 : !db.nullable<!db.decimal<28, 4>>, %18 : !db.decimal<19, 0>
      tuples.return %19 : !db.nullable<!db.decimal<38, 14>>
    } attributes {rows = 1.000000e+00 : f64}
    %12 = dbq.filter %11 (%arg0: !tuples.tuple){
      %16 = tuples.getcol %arg0 @tmp_attr_u_2::@avg_2 : !db.nullable<!db.decimal<38, 14>>
      %17 = db.isnull %16 : <!db.decimal<38, 14>>
      %18 = db.not %17 : i1
      tuples.return %18 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.000000e+00 : f64}
    %13 = dbq.map %12 computes : [@tmp_attr_u_2::@avg_2__notnullsel({type = !db.decimal<38, 14>})] (%arg0: !tuples.tuple){
      %16 = tuples.getcol %arg0 @tmp_attr_u_2::@avg_2 : !db.nullable<!db.decimal<38, 14>>
      %17 = db.nullable_get_val %16 : <!db.decimal<38, 14>>
      tuples.return %17 : !db.decimal<38, 14>
    }
    %14 = dbq.join inner %4, %13  (%arg0: !tuples.tuple){
      %16 = tuples.getcol %arg0 @tmp_attr::@sum_0 : !db.decimal<28, 4>
      %17 = db.cast %16 : !db.decimal<28, 4> -> !db.decimal<38, 14>
      %18 = tuples.getcol %arg0 @tmp_attr_u_2::@avg_2__notnullsel : !db.decimal<38, 14>
      %19 = db.compare gt %17 : !db.decimal<38, 14>, %18 : !db.decimal<38, 14>
      tuples.return %19 : i1
    }  strategy = nested_loop build = left attributes {rows = 0.0062251104957391041 : f64}
    %15 = dbq.topk 100 %14 [(@tmp_attr::@sum_0,desc),(@s::@cik,asc)] strategy = heap
    dbq.result %15 [@s::@name,@s::@cik,@tmp_attr::@sum_0] => ["name", "cik", "total_value"] : !subop.local_table<[name$0 : !db.string, cik$0 : i32, sum_0$0 : !db.decimal<28, 4>], ["name", "cik", "total_value"]> {result_id = 0 : i32}
    return
  }
}

