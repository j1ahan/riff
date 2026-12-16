module {
  dbq.table @company_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @info_type {columns = {id = INTEGER}}
  dbq.table @movie_companies {columns = {company_type_id = INTEGER, movie_id = INTEGER, note = VARCHAR}}
  dbq.table @movie_info {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @title {columns = {id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["kind = 'production companies'"], rows = 1.0 : f64, table_identifier = "company_type", total_rows = 4.0 : f64} strategy = full columns: {id => @ct::@id({type = INTEGER}), kind => @ct::@kind({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["(note LIKE '%(theatrical)%') AND (note LIKE '%(France)%')"], rows = 521825.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_type_id => @mc::@company_type_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER}), note => @mc::@note({type = VARCHAR})}
    %10 = dbq.join inner %0, %2  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %4 = dbq.scan  {pushdown = ["production_year > CAST(2005 AS INTEGER)"], rows = 505662.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %11 = dbq.join inner %10, %4  on [@mc::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %3 = dbq.scan  {pushdown = ["info IN ('Sweden', 'Norway', 'Germany', 'Denmark', 'Swedish', 'Denish', 'Norwegian', 'German')"], rows = 2967144.0 : f64, table_identifier = "movie_info", total_rows = 14835720.0 : f64} strategy = full columns: {info => @mi::@info({type = VARCHAR}), info_type_id => @mi::@info_type_id({type = INTEGER}), movie_id => @mi::@movie_id({type = INTEGER})}
    %7 = dbq.join inner %11, %3  on [@mc::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 40919.0 : f64}
    %1 = dbq.scan  {rows = 113.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it::@id({type = INTEGER})}
    %12 = dbq.join inner %7, %1  on [@mi::@info_type_id] = [@it::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %9 = dbq.aggregate %12 [] computes : [@out::@typical_european_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection typical_european_movie : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %9 [@out::@typical_european_movie] => ["typical_european_movie"] {result_id = 0 : i32, workers = 8}
    return
  }
}
