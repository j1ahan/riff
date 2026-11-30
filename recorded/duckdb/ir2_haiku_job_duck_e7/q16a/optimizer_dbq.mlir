module {
  dbq.table @aka_name {columns = {name = VARCHAR, person_id = INTEGER}}
  dbq.table @cast_info {columns = {movie_id = INTEGER, person_id = INTEGER}}
  dbq.table @company_name {columns = {country_code = VARCHAR, id = INTEGER}}
  dbq.table @keyword {columns = {id = INTEGER, keyword = VARCHAR}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @name {columns = {id = INTEGER}}
  dbq.table @title {columns = {episode_nr = INTEGER, id = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {rows = 901343.0 : f64, table_identifier = "aka_name", total_rows = 901343.0 : f64} strategy = full columns: {name => @an::@name({type = VARCHAR}), person_id => @an::@person_id({type = INTEGER})}
    %1 = dbq.scan  {rows = 36244344.0 : f64, table_identifier = "cast_info", total_rows = 36244344.0 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), person_id => @ci::@person_id({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["country_code = '[us]'"], rows = 1391.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["keyword = 'character-name-in-title'"], rows = 2.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %4 = dbq.scan  {rows = 2609129.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER})}
    %5 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %6 = dbq.scan  {rows = 4167491.0 : f64, table_identifier = "name", total_rows = 4167491.0 : f64} strategy = full columns: {id => @n::@id({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["(episode_nr >= CAST(50 AS INTEGER)) AND (episode_nr < CAST(100 AS INTEGER))"], rows = 505662.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {episode_nr => @t::@episode_nr({type = INTEGER}), id => @t::@id({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %8 = dbq.join inner %3, %5  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 67.0 : f64}
    %9 = dbq.join inner %8, %7  on [@mk::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 15.0 : f64}
    %10 = dbq.join inner %9, %4  on [@mk::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 18.0 : f64}
    %11 = dbq.join inner %2, %10  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %12 = dbq.join inner %11, %1  on [@mk::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %13 = dbq.join inner %12, %0  on [@ci::@person_id] = [@an::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %14 = dbq.join inner %13, %6  on [@an::@person_id] = [@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %15 = dbq.aggregate %14 [] computes : [@out::@cool_actor_pseudonym({type = VARCHAR}),@out::@series_named_after_char({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection cool_actor_pseudonym : VARCHAR
      duck.projection series_named_after_char : VARCHAR
      duck.aggregate min(@an::@name) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %15 [@out::@cool_actor_pseudonym,@out::@series_named_after_char] => ["cool_actor_pseudonym", "series_named_after_char"] {result_id = 0 : i32, workers = 12}
    return
  }
}
