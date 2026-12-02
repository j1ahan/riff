module {
  dbq.table @company_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @info_type {columns = {id = INTEGER}}
  dbq.table @movie_companies {columns = {company_type_id = INTEGER, movie_id = INTEGER, note = VARCHAR}}
  dbq.table @movie_info {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @title {columns = {id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["kind = 'production companies'"], rows = 1.0 : f64, table_identifier = "company_type", total_rows = 4.0 : f64} strategy = full columns: {id => @ct::@id({type = INTEGER}), kind => @ct::@kind({type = VARCHAR})}
    %1 = dbq.scan  {rows = 113.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it::@id({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(note LIKE '%(theatrical)%') AND (note LIKE '%(France)%')"], rows = 2685.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_type_id => @mc::@company_type_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER}), note => @mc::@note({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["info = ANY ('{Sweden,Norway,Germany,Denmark,Swedish,Denish,Norwegian,German}')"], rows = 136009.0 : f64, table_identifier = "movie_info", total_rows = 14898788.0 : f64} strategy = full columns: {info => @mi::@info({type = VARCHAR}), info_type_id => @mi::@info_type_id({type = INTEGER}), movie_id => @mi::@movie_id({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["production_year > 2005"], rows = 1015881.0 : f64, table_identifier = "title", total_rows = 2528061.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %5 = dbq.join inner %0, %2  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 671.0 : f64}
    %6 = dbq.join inner %4, %5  on [@t::@id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 270.0 : f64}
    %7 = dbq.join inner %3, %6  on [@mi::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 73.0 : f64}
    %8 = dbq.join inner %1, %7  on [@it::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 73.0 : f64}
    %9 = dbq.aggregate %8 [] computes : [@out::@typical_european_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %9 [@out::@typical_european_movie] => ["typical_european_movie"] {result_id = 0 : i32, workers = 2}
    return
  }
}
