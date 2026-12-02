module {
  dbq.table @cast_info {columns = {movie_id = i32, person_id = i32}}
  dbq.table @company_name {columns = {name_pcode_nf = !db.string, name_pcode_sf = !db.string}}
  dbq.table @info_type {columns = {id = i32, info = !db.string}}
  dbq.table @movie_info {columns = {info = !db.string, info_type_id = i32, movie_id = i32}}
  dbq.table @movie_info_idx {columns = {info = !db.string, info_type_id = i32, movie_id = i32}}
  dbq.table @name {columns = {id = i32, name = !db.string, surname_pcode = !db.string}}
  dbq.table @title {columns = {id = i32, title = !db.string}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["note not null", "note in ('(producer)', '(executive producer)')", "note not null", "note not null"], rows = 2654615.0390625 : f64, table_identifier = "cast_info", total_rows = 0x4181485BC0000000 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = i32}), person_id => @ci::@person_id({type = i32})} datasource: "0000FEFF00000400000000000000FEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200070200030001000000000000000300040000000000000000000400050000000000000000000500060002000000000000000A000000000000002870726F6475636572291400000000000000286578656375746976652070726F6475636572290600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["info == 'budget'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it1::@id({type = i32}), info => @it1::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F00000100000000000000000001000200000200030000000000000000000300040006000000000000006275646765740400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["info == 'votes'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it2::@id({type = i32}), info => @it2::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020000020003000000000000000000030004000500000000000000766F7465730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.scan  {rows = 0x416C4C0100000000 : f64, table_identifier = "movie_info", total_rows = 0x416C4C0100000000 : f64} strategy = full columns: {info => @mi::@info({type = !db.string}), info_type_id => @mi::@info_type_id({type = i32}), movie_id => @mi::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %4 = dbq.scan  {rows = 0x41350EC300000000 : f64, table_identifier = "movie_info_idx", total_rows = 0x41350EC300000000 : f64} strategy = full columns: {info => @mi_idx::@info({type = !db.string}), info_type_id => @mi_idx::@info_type_id({type = i32}), movie_id => @mi_idx::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.scan  {pushdown = ["gender not null", "gender == 'm'", "gender not null", "surname_pcode not null", "surname_pcode not null", "gender not null", "surname_pcode not null", "surname_pcode not null"], rows = 1371527.7998046875 : f64, table_identifier = "name", total_rows = 0x414FCBA180000000 : f64} strategy = full columns: {id => @n::@id({type = i32}), name => @n::@name({type = !db.string}), surname_pcode => @n::@surname_pcode__notnull({type = !db.string})} datasource: "0000FEFF00000800000000000000FEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E64657200000100000000000000000001000200000200030000000000000000000300040001000000000000006D0400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000007375726E616D655F70636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000007375726E616D655F70636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000007375726E616D655F70636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000007375726E616D655F70636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.filter %5 (%arg0: !tuples.tuple){
      %18 = db.constant("%Tim%") : !db.string
      %19 = tuples.getcol %arg0 @n::@name : !db.string
      %20 = db.runtime_call "Like"(%19, %18) : (!db.string, !db.string) -> i1
      tuples.return %20 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 16279.26171875 : f64, selectivity = 0.0048828125 : f64}
    %7 = dbq.join inner %6, %0  on [@n::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 10369.589996337892 : f64}
    %8 = dbq.scan  {rows = 0x41434A1C00000000 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64, virtual} strategy = full columns: {id => @t::@id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %9 = dbq.join inner %8, %7  on [@t::@id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "title.pk", nulls_equal = [0 : i8], rows = 10369.589996337892 : f64, table = "title"}
    %10 = dbq.scan  {pushdown = ["name_pcode_nf not null", "name_pcode_sf not null", "name_pcode_nf not null", "name_pcode_sf not null"], rows = 210671.138671875 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {name_pcode_nf => @cn::@name_pcode_nf__notnull({type = !db.string}), name_pcode_sf => @cn::@name_pcode_sf__notnull({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F736600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F736600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %11 = dbq.filter %10 (%arg0: !tuples.tuple){
      %18 = tuples.getcol %arg0 @cn::@name_pcode_nf__notnull : !db.string
      %19 = tuples.getcol %arg0 @cn::@name_pcode_sf__notnull : !db.string
      %20 = db.compare eq %18 : !db.string, %19 : !db.string
      tuples.return %20 : i1
    } attributes {evaluationCost = 1.800000e+01 : f64, rows = 193000.4658203125 : f64, selectivity = 0.8212890625 : f64}
    %12 = dbq.join inner %9, %11  on [@n::@surname_pcode__notnull,@n::@surname_pcode__notnull] = [@cn::@name_pcode_nf__notnull,@cn::@name_pcode_sf__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 20013356.996588662 : f64}
    %13 = dbq.join inner %2, %4  on [@it2::@id] = [@mi_idx::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12212.699115044248 : f64}
    %14 = dbq.join inner %1, %3  on [@it1::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 131289.55752212388 : f64}
    %15 = dbq.join inner %13, %14  on [@mi_idx::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 160339986.29649934 : f64}
    %16 = dbq.join inner %12, %15  on [@ci::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 320894138657997.56 : f64}
    %17 = dbq.aggregate %16 [] computes : [@tmp_attr_u_2::@min_0({type = !db.nullable<!db.string>}),@tmp_attr_u_1::@min_1({type = !db.nullable<!db.string>}),@tmp_attr::@min_2({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %18 = relalg.aggrfn min @mi::@info %arg0 : !db.nullable<!db.string>
      %19 = relalg.aggrfn min @mi_idx::@info %arg0 : !db.nullable<!db.string>
      %20 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %18, %19, %20 : !db.nullable<!db.string>, !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %17 [@tmp_attr_u_2::@min_0,@tmp_attr_u_1::@min_1,@tmp_attr::@min_2] => ["movie_budget", "movie_votes", "movie_title"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>, min_2$0 : !db.nullable<!db.string>], ["movie_budget", "movie_votes", "movie_title"]> {result_id = 0 : i32}
    return
  }
}

