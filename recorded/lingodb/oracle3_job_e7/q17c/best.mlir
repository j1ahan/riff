module {
  dbq.table @cast_info {columns = {movie_id = i32, person_id = i32}, indexes = {cast_info.pk = ["id"]}}
  dbq.table @company_name {columns = {id = i32}, indexes = {company_name.pk = ["id"]}}
  dbq.table @keyword {columns = {id = i32, keyword = !db.string}, indexes = {keyword.pk = ["id"]}}
  dbq.table @movie_companies {columns = {company_id = i32, movie_id = i32}, indexes = {movie_companies.pk = ["id"]}}
  dbq.table @movie_keyword {columns = {keyword_id = i32, movie_id = i32}, indexes = {movie_keyword.pk = ["id"]}}
  dbq.table @name {columns = {id = i32, name = !db.string}, indexes = {name.pk = ["id"]}}
  dbq.table @title {columns = {id = i32}, indexes = {title.pk = ["id"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 0x4181485BC0000000 : f64, table_identifier = "cast_info", total_rows = 0x4181485BC0000000 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = i32}), person_id => @ci::@person_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {rows = 2.349970e+05 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64, virtual} strategy = full columns: {id => @cn::@id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.scan  {pushdown = ["keyword == 'character-name-in-title'"], rows = 131.025390625 : f64, table_identifier = "keyword", total_rows = 1.341700e+05 : f64} strategy = full columns: {id => @k::@id({type = i32}), keyword => @k::@keyword({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000007000000000000006B6579776F726400000100000000000000000001000200000200030000000000000000000300040017000000000000006368617261637465722D6E616D652D696E2D7469746C650400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc::@company_id({type = i32}), movie_id => @mc::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %4 = dbq.scan  {rows = 4.523930e+06 : f64, table_identifier = "movie_keyword", total_rows = 4.523930e+06 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = i32}), movie_id => @mk::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.scan  {rows = 0x414FCBA180000000 : f64, table_identifier = "name", total_rows = 0x414FCBA180000000 : f64} strategy = full columns: {id => @n::@id({type = i32}), name => @n::@name({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %6 = dbq.filter %5 (%arg0: !tuples.tuple){
      %15 = db.constant("X%") : !db.string
      %16 = tuples.getcol %arg0 @n::@name : !db.string
      %17 = db.runtime_call "Like"(%16, %15) : (!db.string, !db.string) -> i1
      tuples.return %17 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 2.664000e+03 : f64, selectivity = 9.765625E-4 : f64}
    %7 = dbq.join inner %6, %0  on [@n::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.250000e+04 : f64}
    %8 = dbq.join inner %2, %4  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4.184000e+04 : f64}
    %9 = dbq.join inner %7, %8  on [@ci::@movie_id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2.500000e+02 : f64}
    %10 = dbq.scan  {rows = 0x41434A1C00000000 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64, virtual} strategy = full columns: {id => @t::@id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %11 = dbq.join inner %10, %9  on [@t::@id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "title.pk", nulls_equal = [0 : i8], rows = 2.500000e+02 : f64, table = "title"}
    %12 = dbq.join inner %11, %3  on [@ci::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.918000e+03 : f64}
    %13 = dbq.join inner %1, %12  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "company_name.pk", nulls_equal = [0 : i8], rows = 1.918000e+03 : f64, table = "company_name"}
    %14 = dbq.aggregate %13 [] computes : [@tmp_attr::@min_0({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %15 = relalg.aggrfn min @n::@name %arg0 : !db.nullable<!db.string>
      tuples.return %15 : !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %14 [@tmp_attr::@min_0,@tmp_attr::@min_0] => ["a1", "a1"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_0$1 : !db.nullable<!db.string>], ["a1", "a1"]> {result_id = 0 : i32}
    return
  }
}

