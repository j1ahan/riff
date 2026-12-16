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
    %7 = dbq.scan  {pushdown = ["(episode_nr >= Int32(50)) AND (episode_nr < Int32(100))"], rows = 1377.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {episode_nr => @t::@episode_nr({type = INTEGER}), id => @t::@id({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %5 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %16 = dbq.join inner %7, %5  on [@t::@id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %3 = dbq.scan  {pushdown = ["keyword = Utf8('character-name-in-title')"], rows = 26834.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %17 = dbq.join inner %16, %3  on [@mk::@keyword_id] = [@k::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %4 = dbq.scan  {rows = 2609129.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER})}
    %18 = dbq.join inner %17, %4  on [@mk::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %2 = dbq.scan  {pushdown = ["country_code = Utf8('[us]')"], rows = 47000.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER})}
    %19 = dbq.join inner %18, %2  on [@mc::@company_id] = [@cn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %1 = dbq.scan  {rows = 36244344.0 : f64, table_identifier = "cast_info", total_rows = 36244344.0 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), person_id => @ci::@person_id({type = INTEGER})}
    %20 = dbq.join inner %19, %1  on [@mc::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %0 = dbq.scan  {rows = 901343.0 : f64, table_identifier = "aka_name", total_rows = 901343.0 : f64} strategy = full columns: {name => @an::@name({type = VARCHAR}), person_id => @an::@person_id({type = INTEGER})}
    %21 = dbq.join inner %20, %0  on [@ci::@person_id] = [@an::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %6 = dbq.scan  {rows = 4167491.0 : f64, table_identifier = "name", total_rows = 4167491.0 : f64} strategy = full columns: {id => @n::@id({type = INTEGER})}
    %22 = dbq.join inner %21, %6  on [@an::@person_id] = [@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %15 = dbq.aggregate %22 [] computes : [@out::@cool_actor_pseudonym({type = VARCHAR}),@out::@series_named_after_char({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection min(an.name) AS cool_actor_pseudonym : VARCHAR
      duck.projection min(t.title) AS series_named_after_char : VARCHAR
      duck.aggregate min(@an::@name) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      duck.projection @an::@name : VARCHAR
      duck.projection @t::@title : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %15 [@out::@cool_actor_pseudonym,@out::@series_named_after_char] => ["cool_actor_pseudonym", "series_named_after_char"] {result_id = 0 : i32, workers = 8}
    return
  }
}
