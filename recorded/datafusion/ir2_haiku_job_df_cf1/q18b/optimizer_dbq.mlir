module {
  dbq.table @cast_info {columns = {movie_id = INTEGER, note = VARCHAR, person_id = INTEGER}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @movie_info {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER, note = VARCHAR}}
  dbq.table @movie_info_idx {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @name {columns = {gender = VARCHAR, id = INTEGER}}
  dbq.table @title {columns = {id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["note IN ([Utf8('(writer)'), Utf8('(head writer)'), Utf8('(written by)'), Utf8('(story)'), Utf8('(story editor)')])"], rows = 7248869.0 : f64, table_identifier = "cast_info", total_rows = 36244344.0 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), note => @ci::@note({type = VARCHAR}), person_id => @ci::@person_id({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["info = Utf8('genres')"], rows = 23.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it1::@id({type = INTEGER}), info => @it1::@info({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["info = Utf8('rating')"], rows = 23.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it2::@id({type = INTEGER}), info => @it2::@info({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["(info = Utf8('Horror') OR info = Utf8('Thriller')) AND (note IS NULL)"], rows = 2967144.0 : f64, table_identifier = "movie_info", total_rows = 14835720.0 : f64} strategy = full columns: {info => @mi::@info({type = VARCHAR}), info_type_id => @mi::@info_type_id({type = INTEGER}), movie_id => @mi::@movie_id({type = INTEGER}), note => @mi::@note({type = VARCHAR})}
    %4 = dbq.scan  {pushdown = ["info > Utf8('8.0')"], rows = 276007.0 : f64, table_identifier = "movie_info_idx", total_rows = 1380035.0 : f64} strategy = full columns: {info => @mi_idx::@info({type = VARCHAR}), info_type_id => @mi_idx::@info_type_id({type = INTEGER}), movie_id => @mi_idx::@movie_id({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(gender IS NOT NULL) AND (gender = Utf8('f'))"], rows = 833499.0 : f64, table_identifier = "name", total_rows = 4167491.0 : f64} strategy = full columns: {gender => @n::@gender({type = VARCHAR}), id => @n::@id({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["(production_year >= Int32(2008)) AND (production_year <= Int32(2014))"], rows = 126416.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %7 = dbq.join inner %0, %3  on [@ci::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8513371.0 : f64}
    %8 = dbq.join inner %1, %7  on [@it1::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1780068.0 : f64}
    %9 = dbq.join inner %4, %8  on [@mi_idx::@movie_id,@mi_idx::@movie_id] = [@ci::@movie_id,@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 276007.0 : f64}
    %10 = dbq.join inner %2, %9  on [@it2::@id] = [@mi_idx::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 276007.0 : f64}
    %11 = dbq.join inner %10, %5  on [@ci::@person_id] = [@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 276007.0 : f64}
    %12 = dbq.join inner %6, %11  on [@t::@id,@t::@id,@t::@id] = [@mi::@movie_id,@mi_idx::@movie_id,@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 126416.0 : f64}
    %13 = dbq.aggregate %12 [] computes : [@out::@movie_budget({type = VARCHAR}),@out::@movie_votes({type = VARCHAR}),@out::@movie_title({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection min(mi.info) AS movie_budget : VARCHAR
      duck.projection min(mi_idx.info) AS movie_votes : VARCHAR
      duck.projection min(t.title) AS movie_title : VARCHAR
      duck.aggregate min(@mi::@info) : VARCHAR
      duck.aggregate min(@mi_idx::@info) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      duck.projection @mi::@info : VARCHAR
      duck.projection @mi_idx::@info : VARCHAR
      duck.projection @t::@title : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %13 [@out::@movie_budget,@out::@movie_votes,@out::@movie_title] => ["movie_budget", "movie_votes", "movie_title"] {result_id = 0 : i32, workers = 8}
    return
  }
}
