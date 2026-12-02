module {
  dbq.table @cast_info {columns = {movie_id = INTEGER, person_id = INTEGER}}
  dbq.table @company_name {columns = {id = INTEGER}}
  dbq.table @keyword {columns = {id = INTEGER, keyword = VARCHAR}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @name {columns = {id = INTEGER, name = VARCHAR}}
  dbq.table @title {columns = {id = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 36208200.0 : f64, table_identifier = "cast_info", total_rows = 36208200.0 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), person_id => @ci::@person_id({type = INTEGER})}
    %1 = dbq.scan  {rows = 234997.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {id => @cn::@id({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["keyword = 'character-name-in-title'"], rows = 1.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %3 = dbq.scan  {rows = 2609129.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER})}
    %4 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["name LIKE 'Z%'"], rows = 42098.0 : f64, table_identifier = "name", total_rows = 4167737.0 : f64} strategy = full columns: {id => @n::@id({type = INTEGER}), name => @n::@name({type = VARCHAR})}
    %6 = dbq.scan  {rows = 2528061.0 : f64, table_identifier = "title", total_rows = 2528061.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER})}
    %7 = dbq.join inner %4, %2  on [@mk::@keyword_id] = [@k::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 34.0 : f64}
    %8 = dbq.join inner %0, %7  on [@ci::@movie_id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1224.0 : f64}
    %9 = dbq.join inner %5, %8  on [@n::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12.0 : f64}
    %10 = dbq.join inner %6, %9  on [@t::@id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12.0 : f64}
    %11 = dbq.join inner %3, %10  on [@mc::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 32.0 : f64}
    %12 = dbq.join inner %1, %11  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 32.0 : f64}
    %13 = dbq.aggregate %12 [] computes : [@out::@member_in_charnamed_movie({type = VARCHAR}),@out::@a1({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate min(@n::@name) : VARCHAR
      duck.aggregate min(@n::@name) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %13 [@out::@member_in_charnamed_movie,@out::@a1] => ["member_in_charnamed_movie", "a1"] {result_id = 0 : i32, workers = 2}
    return
  }
}
