module {
  dbq.table @aka_name {columns = {name_pcode_cf = !db.string, name_pcode_nf = !db.string}}
  dbq.table @cast_info {columns = {movie_id = i32, person_id = i32}}
  dbq.table @char_name {columns = {name_pcode_nf = !db.string, surname_pcode = !db.string}}
  dbq.table @company_name {columns = {id = i32, name_pcode_sf = !db.string}}
  dbq.table @keyword {columns = {id = i32, keyword = !db.string}}
  dbq.table @movie_companies {columns = {company_id = i32, movie_id = i32}}
  dbq.table @movie_keyword {columns = {keyword_id = i32, movie_id = i32}}
  dbq.table @name {columns = {id = i32, name = !db.string, name_pcode_cf = !db.string}}
  dbq.table @title {columns = {id = i32}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["name_pcode_nf not null", "name_pcode_nf not null", "name_pcode_nf not null", "name_pcode_nf not null", "name_pcode_cf not null", "name_pcode_cf not null", "name_pcode_cf not null", "name_pcode_cf not null"], rows = 796597.0849609375 : f64, table_identifier = "aka_name", total_rows = 9.013430e+05 : f64} strategy = full columns: {name_pcode_cf => @ak::@name_pcode_cf__notnull({type = !db.string}), name_pcode_nf => @ak::@name_pcode_nf__notnull({type = !db.string})} datasource: "0000FEFF00000800000000000000FEFF00000D000000000000006E616D655F70636F64655F636600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F636600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F636600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F636600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["surname_pcode not null", "surname_pcode not null", "name_pcode_nf not null", "name_pcode_nf not null"], rows = 2612860.18359375 : f64, table_identifier = "char_name", total_rows = 0x4147F57980000000 : f64} strategy = full columns: {name_pcode_nf => @cn2::@name_pcode_nf__notnull({type = !db.string}), surname_pcode => @cn2::@surname_pcode__notnull({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000007375726E616D655F70636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000007375726E616D655F70636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.join inner %0, %1  on [@ak::@name_pcode_cf__notnull,@ak::@name_pcode_nf__notnull] = [@cn2::@name_pcode_nf__notnull,@cn2::@surname_pcode__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 20813968056.612816 : f64}
    %3 = dbq.scan  {pushdown = ["name_pcode_sf not null", "name_pcode_sf not null"], rows = 210671.138671875 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {id => @cn::@id({type = i32}), name_pcode_sf => @cn::@name_pcode_sf__notnull({type = !db.string})} datasource: "0000FEFF00000200000000000000FEFF00000D000000000000006E616D655F70636F64655F736600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F736600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc::@company_id({type = i32}), movie_id => @mc::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.join inner %3, %4  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2339043.380859375 : f64}
    %6 = dbq.scan  {rows = 0x41434A1C00000000 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64, virtual} strategy = full columns: {id => @t::@id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %7 = dbq.scan  {pushdown = ["keyword == 'character-name-in-title'"], rows = 131.025390625 : f64, table_identifier = "keyword", total_rows = 1.341700e+05 : f64} strategy = full columns: {id => @k::@id({type = i32}), keyword => @k::@keyword({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000007000000000000006B6579776F726400000100000000000000000001000200000200030000000000000000000300040017000000000000006368617261637465722D6E616D652D696E2D7469746C650400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %8 = dbq.scan  {rows = 4.523930e+06 : f64, table_identifier = "movie_keyword", total_rows = 4.523930e+06 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = i32}), movie_id => @mk::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %9 = dbq.join inner %7, %8  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4417.900390625 : f64}
    %10 = dbq.join inner %6, %9  on [@t::@id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "title.pk", nulls_equal = [0 : i8], rows = 4417.900390625 : f64, table = "title"}
    %11 = dbq.scan  {pushdown = ["name_pcode_cf not null", "name_pcode_cf not null"], rows = 0x414FCBA180000000 : f64, table_identifier = "name", total_rows = 0x414FCBA180000000 : f64} strategy = full columns: {id => @n::@id({type = i32}), name => @n::@name({type = !db.string}), name_pcode_cf => @n::@name_pcode_cf__notnull({type = !db.string})} datasource: "0000FEFF00000200000000000000FEFF00000D000000000000006E616D655F70636F64655F636600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F636600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %12 = dbq.filter %11 (%arg0: !tuples.tuple){
      %19 = db.constant("%Bert%") : !db.string
      %20 = tuples.getcol %arg0 @n::@name : !db.string
      %21 = db.runtime_call "Like"(%20, %19) : (!db.string, !db.string) -> i1
      tuples.return %21 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 4069.8154296875 : f64, selectivity = 9.765625E-4 : f64}
    %13 = dbq.scan  {rows = 0x4181485BC0000000 : f64, table_identifier = "cast_info", total_rows = 0x4181485BC0000000 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = i32}), person_id => @ci::@person_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %14 = dbq.join inner %12, %13  on [@n::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 35394.8671875 : f64}
    %15 = dbq.join inner %10, %14  on [@mk::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 15637099.757377625 : f64}
    %16 = dbq.join inner %5, %15  on [@mc::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 3657585468333.1875 : f64}
    %17 = dbq.join inner %2, %16  on [@ak::@name_pcode_nf__notnull,@ak::@name_pcode_cf__notnull] = [@n::@name_pcode_cf__notnull,@cn::@name_pcode_sf__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8, 0 : i8], rows = 7.6128867102218204E+20 : f64}
    %18 = dbq.aggregate %17 [] computes : [@tmp_attr::@min_0({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %19 = relalg.aggrfn min @n::@name %arg0 : !db.nullable<!db.string>
      tuples.return %19 : !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %18 [@tmp_attr::@min_0] => ["member_in_charnamed_movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>], ["member_in_charnamed_movie"]> {result_id = 0 : i32}
    return
  }
}

