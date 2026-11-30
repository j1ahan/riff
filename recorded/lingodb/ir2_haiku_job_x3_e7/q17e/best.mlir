module {
  dbq.table @cast_info {columns = {movie_id = i32, person_id = i32}, indexes = {cast_info.pk = ["id"]}}
  dbq.table @company_name {columns = {id = i32}, indexes = {company_name.pk = ["id"]}}
  dbq.table @keyword {columns = {id = i32, keyword = !db.string}, indexes = {keyword.pk = ["id"]}}
  dbq.table @movie_companies {columns = {company_id = i32, movie_id = i32}, indexes = {movie_companies.pk = ["id"]}}
  dbq.table @movie_keyword {columns = {keyword_id = i32, movie_id = i32}, indexes = {movie_keyword.pk = ["id"]}}
  dbq.table @name {columns = {id = i32, name = !db.string}, indexes = {name.pk = ["id"]}}
  dbq.table @title {columns = {id = i32}, indexes = {title.pk = ["id"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 0x414FCBA180000000 : f64, table_identifier = "name", total_rows = 0x414FCBA180000000 : f64} strategy = full columns: {id => @n::@id({type = i32}), name => @n::@name({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["country_code not null", "country_code == '[us]'", "country_code not null", "country_code not null"], rows = 80091.7509765625 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {id => @cn::@id({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200000200030000000000000000000300040004000000000000005B75735D0400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {rows = 0x41434A1C00000000 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64, virtual} strategy = full columns: {id => @t::@id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.scan  {pushdown = ["keyword == 'character-name-in-title'"], rows = 131.025390625 : f64, table_identifier = "keyword", total_rows = 1.341700e+05 : f64} strategy = full columns: {id => @k::@id({type = i32}), keyword => @k::@keyword({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000007000000000000006B6579776F726400000100000000000000000001000200000200030000000000000000000300040017000000000000006368617261637465722D6E616D652D696E2D7469746C650400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {rows = 4.523930e+06 : f64, table_identifier = "movie_keyword", total_rows = 4.523930e+06 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = i32}), movie_id => @mk::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.join inner %3, %4  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4.184000e+04 : f64}
    %6 = dbq.join inner %2, %5  on [@t::@id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "title.pk", nulls_equal = [0 : i8], rows = 4.184000e+04 : f64, table = "title"}
    %7 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc::@company_id({type = i32}), movie_id => @mc::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %8 = dbq.join inner %6, %7  on [@mk::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.485520e+05 : f64}
    %9 = dbq.join inner %1, %8  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6.831600e+04 : f64}
    %10 = dbq.scan  {rows = 0x4181485BC0000000 : f64, table_identifier = "cast_info", total_rows = 0x4181485BC0000000 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = i32}), person_id => @ci::@person_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %11 = dbq.join inner %9, %10  on [@mc::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0x41459C5580000000 : f64}
    %12 = dbq.join inner %0, %11  on [@n::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "name.pk", nulls_equal = [0 : i8], table = "name"}
    %13 = dbq.aggregate %12 [] computes : [@tmp_attr::@min_0({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %14 = relalg.aggrfn min @n::@name %arg0 : !db.nullable<!db.string>
      tuples.return %14 : !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %13 [@tmp_attr::@min_0] => ["member_in_charnamed_movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>], ["member_in_charnamed_movie"]> {result_id = 0 : i32, workers = 12 : i64}
    return
  }
}

