module {
  dbq.table @cast_info {columns = {movie_id = INTEGER, note = VARCHAR, person_id = INTEGER}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @movie_info {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER, note = VARCHAR}}
  dbq.table @movie_info_idx {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @name {columns = {gender = VARCHAR, id = INTEGER}}
  dbq.table @title {columns = {id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["note IN ('(writer)', '(head writer)', '(written by)', '(story)', '(story editor)')"], rows = 7248868.0 : f64, table_identifier = "cast_info", total_rows = 36244344.0 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), note => @ci::@note({type = VARCHAR}), person_id => @ci::@person_id({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["info = 'genres'"], rows = 2.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it1::@id({type = INTEGER}), info => @it1::@info({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["info = 'rating'"], rows = 2.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it2::@id({type = INTEGER}), info => @it2::@info({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["(info IN ('Horror', 'Thriller')) AND (note IS NULL)"], rows = 2967144.0 : f64, table_identifier = "movie_info", total_rows = 14835720.0 : f64} strategy = full columns: {info => @mi::@info({type = VARCHAR}), info_type_id => @mi::@info_type_id({type = INTEGER}), movie_id => @mi::@movie_id({type = INTEGER}), note => @mi::@note({type = VARCHAR})}
    %4 = dbq.scan  {pushdown = ["info > '8.0'"], rows = 276007.0 : f64, table_identifier = "movie_info_idx", total_rows = 1380035.0 : f64} strategy = full columns: {info => @mi_idx::@info({type = VARCHAR}), info_type_id => @mi_idx::@info_type_id({type = INTEGER}), movie_id => @mi_idx::@movie_id({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(gender IS NOT NULL) AND (gender = 'f')"], rows = 2083746.0 : f64, table_identifier = "name", total_rows = 4167491.0 : f64} strategy = full columns: {gender => @n::@gender({type = VARCHAR}), id => @n::@id({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["(production_year >= CAST(2008 AS INTEGER)) AND (production_year <= CAST(2014 AS INTEGER))"], rows = 505662.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %7 = dbq.join inner %2, %4  on [@it2::@id] = [@mi_idx::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4885.0 : f64}
    %8 = dbq.join inner %7, %3  on [@mi_idx::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1333.0 : f64}
    %9 = dbq.join inner %1, %8  on [@it1::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 23.0 : f64}
    %10 = dbq.join inner %9, %6  on [@mi_idx::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5.0 : f64}
    %11 = dbq.join inner %10, %0  on [@mi_idx::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 18.0 : f64}
    %12 = dbq.join inner %11, %5  on [@ci::@person_id] = [@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 9.0 : f64}
    %13 = dbq.aggregate %12 [] computes : [@out::@movie_budget({type = VARCHAR}),@out::@movie_votes({type = VARCHAR}),@out::@movie_title({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection movie_budget : VARCHAR
      duck.projection movie_votes : VARCHAR
      duck.projection movie_title : VARCHAR
      duck.aggregate min(@mi::@info) : VARCHAR
      duck.aggregate min(@mi_idx::@info) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %13 [@out::@movie_budget,@out::@movie_votes,@out::@movie_title] => ["movie_budget", "movie_votes", "movie_title"] {result_id = 0 : i32, workers = 12}
    return
  }
}
