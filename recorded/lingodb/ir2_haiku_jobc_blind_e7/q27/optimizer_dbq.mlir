module {
  dbq.table @cast_info {columns = {movie_id = i32, person_id = i32}}
  dbq.table @company_name {columns = {id = i32, name_pcode_nf = !db.string, name_pcode_sf = !db.string}}
  dbq.table @keyword {columns = {id = i32, keyword = !db.string}}
  dbq.table @movie_companies {columns = {company_id = i32, movie_id = i32}}
  dbq.table @movie_keyword {columns = {keyword_id = i32, movie_id = i32}}
  dbq.table @name {columns = {id = i32, name = !db.string, name_pcode_nf = !db.string}}
  dbq.table @title {columns = {id = i32}}
  func.func @main() {
    %0 = dbq.scan  {rows = 0x4181485BC0000000 : f64, table_identifier = "cast_info", total_rows = 0x4181485BC0000000 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = i32}), person_id => @ci::@person_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["country_code not null", "country_code == '[us]'", "country_code not null", "name_pcode_sf not null", "name_pcode_nf not null", "country_code not null", "name_pcode_sf not null", "name_pcode_nf not null"], rows = 80091.7509765625 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {id => @cn::@id({type = i32}), name_pcode_nf => @cn::@name_pcode_nf__notnull({type = !db.string}), name_pcode_sf => @cn::@name_pcode_sf__notnull({type = !db.string})} datasource: "0000FEFF00000800000000000000FEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200000200030000000000000000000300040004000000000000005B75735D0400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F736600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F736600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["keyword == 'character-name-in-title'"], rows = 131.025390625 : f64, table_identifier = "keyword", total_rows = 1.341700e+05 : f64} strategy = full columns: {id => @k::@id({type = i32}), keyword => @k::@keyword({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000007000000000000006B6579776F726400000100000000000000000001000200000200030000000000000000000300040017000000000000006368617261637465722D6E616D652D696E2D7469746C650400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc::@company_id({type = i32}), movie_id => @mc::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %4 = dbq.scan  {rows = 4.523930e+06 : f64, table_identifier = "movie_keyword", total_rows = 4.523930e+06 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = i32}), movie_id => @mk::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.filter %1 (%arg0: !tuples.tuple){
      %16 = tuples.getcol %arg0 @cn::@name_pcode_nf__notnull : !db.string
      %17 = tuples.getcol %arg0 @cn::@name_pcode_sf__notnull : !db.string
      %18 = db.compare eq %16 : !db.string, %17 : !db.string
      tuples.return %18 : i1
    } attributes {evaluationCost = 1.800000e+01 : f64, rows = 76190.43359375 : f64, selectivity = 0.8212890625 : f64}
    %6 = dbq.join inner %5, %3  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 845928.54296875 : f64}
    %7 = dbq.scan  {pushdown = ["name_pcode_nf not null", "name_pcode_nf not null", "name_pcode_nf not null", "name_pcode_nf not null"], rows = 4037256.90625 : f64, table_identifier = "name", total_rows = 0x414FCBA180000000 : f64} strategy = full columns: {id => @n::@id({type = i32}), name => @n::@name({type = !db.string}), name_pcode_nf => @n::@name_pcode_nf__notnull({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %8 = dbq.filter %7 (%arg0: !tuples.tuple){
      %16 = db.constant("B%") : !db.string
      %17 = tuples.getcol %arg0 @n::@name : !db.string
      %18 = db.runtime_call "Like"(%17, %16) : (!db.string, !db.string) -> i1
      tuples.return %18 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 374423.01953125 : f64, selectivity = 0.091796875 : f64}
    %9 = dbq.join inner %8, %0  on [@n::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3256327.7812500005 : f64}
    %10 = dbq.join inner %2, %4  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4417.900390625 : f64}
    %11 = dbq.scan  {rows = 0x41434A1C00000000 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64, virtual} strategy = full columns: {id => @t::@id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %12 = dbq.join inner %11, %10  on [@t::@id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "title.pk", nulls_equal = [0 : i8], rows = 4417.900390625 : f64, table = "title"}
    %13 = dbq.join inner %12, %6  on [@mk::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 373722804.04224777 : f64}
    %14 = dbq.join inner %9, %13  on [@n::@name_pcode_nf__notnull,@ci::@movie_id,@n::@name_pcode_nf__notnull] = [@cn::@name_pcode_nf__notnull,@mc::@movie_id,@cn::@name_pcode_sf__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 1216963949289.4219 : f64}
    %15 = dbq.aggregate %14 [] computes : [@tmp_attr::@min_0({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %16 = relalg.aggrfn min @n::@name %arg0 : !db.nullable<!db.string>
      tuples.return %16 : !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %15 [@tmp_attr::@min_0,@tmp_attr::@min_0] => ["a1", "a1"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_0$1 : !db.nullable<!db.string>], ["a1", "a1"]> {result_id = 0 : i32}
    return
  }
}

