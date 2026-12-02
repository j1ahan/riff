module {
  dbq.table @aka_title {columns = {movie_id = INTEGER}}
  dbq.table @company_name {columns = {country_code = VARCHAR, id = INTEGER, name = VARCHAR}}
  dbq.table @company_type {columns = {id = INTEGER}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @keyword {columns = {id = INTEGER}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, company_type_id = INTEGER, movie_id = INTEGER, note = VARCHAR}}
  dbq.table @movie_info {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER, note = VARCHAR}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @title {columns = {id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {rows = 361472.0 : f64, table_identifier = "aka_title", total_rows = 361472.0 : f64} strategy = full columns: {movie_id => @at_::@movie_id({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(country_code = '[us]') AND (name = 'YouTube')"], rows = 1.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER}), name => @cn::@name({type = VARCHAR})}
    %2 = dbq.scan  {rows = 4.0 : f64, table_identifier = "company_type", total_rows = 4.0 : f64} strategy = full columns: {id => @ct::@id({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["info = 'release dates'"], rows = 1.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it1::@id({type = INTEGER}), info => @it1::@info({type = VARCHAR})}
    %4 = dbq.scan  {rows = 134170.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64} strategy = full columns: {id => @k::@id({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(note LIKE '%(200%)%') AND (note LIKE '%(worldwide)%')"], rows = 14533.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), company_type_id => @mc::@company_type_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER}), note => @mc::@note({type = VARCHAR})}
    %6 = dbq.scan  {pushdown = ["(note LIKE '%internet%') AND (info LIKE 'USA:% 200%')"], rows = 392.0 : f64, table_identifier = "movie_info", total_rows = 14898788.0 : f64} strategy = full columns: {info => @mi::@info({type = VARCHAR}), info_type_id => @mi::@info_type_id({type = INTEGER}), movie_id => @mi::@movie_id({type = INTEGER}), note => @mi::@note({type = VARCHAR})}
    %7 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %8 = dbq.scan  {pushdown = ["(production_year >= 2005) AND (production_year <= 2010)"], rows = 722194.0 : f64, table_identifier = "title", total_rows = 2528061.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %9 = dbq.join inner %5, %1  on [@mc::@company_id] = [@cn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %10 = dbq.join inner %0, %9  on [@at_::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %11 = dbq.join inner %2, %10  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %12 = dbq.join inner %8, %11  on [@t::@id] = [@at_::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %13 = dbq.join inner %6, %12  on [@mi::@movie_id] = [@at_::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %14 = dbq.join inner %3, %13  on [@it1::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %15 = dbq.join inner %7, %14  on [@mk::@movie_id] = [@at_::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 9.0 : f64}
    %16 = dbq.join inner %4, %15  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 9.0 : f64}
    %17 = dbq.aggregate %16 [] computes : [@out::@release_date({type = VARCHAR}),@out::@youtube_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate min(@mi::@info) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %17 [@out::@release_date,@out::@youtube_movie] => ["release_date", "youtube_movie"] {result_id = 0 : i32, workers = 2}
    return
  }
}
