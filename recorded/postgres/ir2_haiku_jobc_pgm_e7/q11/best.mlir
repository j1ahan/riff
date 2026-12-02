module {
  dbq.table @aka_name {columns = {imdb_index = VARCHAR}}
  dbq.table @aka_title {columns = {imdb_index = VARCHAR}}
  dbq.table @cast_info {columns = {movie_id = INTEGER, nr_order = INTEGER, person_id = INTEGER, person_role_id = INTEGER}}
  dbq.table @char_name {columns = {id = INTEGER, name = VARCHAR}}
  dbq.table @comp_cast_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @complete_cast {columns = {movie_id = INTEGER, status_id = INTEGER, subject_id = INTEGER}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @keyword {columns = {id = INTEGER, keyword = VARCHAR}}
  dbq.table @kind_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @movie_info_idx {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @name {columns = {id = INTEGER}}
  dbq.table @title {columns = {id = INTEGER, imdb_index = VARCHAR, kind_id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %8 = dbq.scan  {pushdown = ["keyword = ANY ('{superhero,marvel-comics,based-on-comic,tv-special,fight,violence,magnet,web,claw,laser}')"], rows = 10.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64, pg_access = "index", pg_index = "keyword_pkey", pg_indexes = "keyword_pkey on (id)"} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %11 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64, pg_access = "index", pg_index = "movie_id_movie_keyword", pg_indexes = "keyword_id_movie_keyword on (keyword_id); movie_id_movie_keyword on (movie_id); movie_keyword_pkey on (id)"} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %28 = dbq.join inner %8, %11  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {method = "hash", nulls_equal = [0 : i8]}
    %2 = dbq.scan  {access_index = "movie_id_complete_cast", access = "index", rows = 135086.0 : f64, table_identifier = "complete_cast", total_rows = 135086.0 : f64, pg_access = "seq", pg_indexes = "complete_cast_pkey on (id); movie_id_complete_cast on (movie_id)"} strategy = full columns: {movie_id => @cc::@movie_id({type = INTEGER}), status_id => @cc::@status_id({type = INTEGER}), subject_id => @cc::@subject_id({type = INTEGER})}
    %41 = dbq.join inner %28, %2  on [@mk::@movie_id] = [@cc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "nested_loop", nulls_equal = [0 : i8]}
    %13 = dbq.scan  {pushdown = ["production_year > 2000"], rows = 1379575.0 : f64, table_identifier = "title", total_rows = 2528061.0 : f64, pg_access = "index", pg_index = "title_pkey", pg_indexes = "kind_id_title on (kind_id); title_pkey on (id)"} strategy = full columns: {id => @t::@id({type = INTEGER}), imdb_index => @t::@imdb_index({type = VARCHAR}), kind_id => @t::@kind_id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %42 = dbq.join inner %41, %13  on [@mk::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {method = "hash", nulls_equal = [0 : i8]}
    %10 = dbq.scan  {rows = 1380035.0 : f64, table_identifier = "movie_info_idx", total_rows = 1380035.0 : f64, pg_access = "index", pg_index = "movie_id_movie_info_idx", pg_indexes = "info_type_id_movie_info_idx on (info_type_id); movie_id_movie_info_idx on (movie_id); movie_info_idx_pkey on (id)"} strategy = full columns: {info => @mi_idx::@info({type = VARCHAR}), info_type_id => @mi_idx::@info_type_id({type = INTEGER}), movie_id => @mi_idx::@movie_id({type = INTEGER})}
    %43 = dbq.join inner %42, %10  on [@mk::@movie_id] = [@mi_idx::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {method = "hash", nulls_equal = [0 : i8]}
    %7 = dbq.scan  {pushdown = ["info = 'rating'"], rows = 1.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64, pg_access = "seq", pg_indexes = "info_type_pkey on (id)"} strategy = full columns: {id => @it2::@id({type = INTEGER}), info => @it2::@info({type = VARCHAR})}
    %44 = dbq.join inner %43, %7  on [@mi_idx::@info_type_id] = [@it2::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8]}
    %9 = dbq.scan  {pushdown = ["kind = 'movie'"], rows = 1.0 : f64, table_identifier = "kind_type", total_rows = 7.0 : f64, pg_access = "seq", pg_indexes = "kind_type_pkey on (id)"} strategy = full columns: {id => @kt::@id({type = INTEGER}), kind => @kt::@kind({type = VARCHAR})}
    %45 = dbq.join inner %44, %9  on [@t::@kind_id] = [@kt::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8]}
    %3 = dbq.scan  {pushdown = ["kind = 'cast'"], rows = 1.0 : f64, table_identifier = "comp_cast_type", total_rows = 4.0 : f64, pg_access = "seq", pg_indexes = "comp_cast_type_pkey on (id)"} strategy = full columns: {id => @cct1::@id({type = INTEGER}), kind => @cct1::@kind({type = VARCHAR})}
    %34 = dbq.join inner %45, %3  on [@cc::@subject_id] = [@cct1::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8]}
    %4 = dbq.scan  {pushdown = ["kind LIKE '%complete%'"], rows = 1.0 : f64, table_identifier = "comp_cast_type", total_rows = 4.0 : f64, pg_access = "seq", pg_indexes = "comp_cast_type_pkey on (id)"} strategy = full columns: {id => @cct2::@id({type = INTEGER}), kind => @cct2::@kind({type = VARCHAR})}
    %35 = dbq.join inner %34, %4  on [@cc::@status_id] = [@cct2::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8]}
    %6 = dbq.scan  {rows = 36208200.0 : f64, table_identifier = "cast_info", total_rows = 36208200.0 : f64, pg_access = "index", pg_index = "movie_id_cast_info", pg_indexes = "cast_info_pkey on (id); movie_id_cast_info on (movie_id); person_id_cast_info on (person_id); person_role_id_cast_info on (person_role_id); role_id_cast_info on (role_id)"} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), nr_order => @ci::@nr_order({type = INTEGER}), person_id => @ci::@person_id({type = INTEGER}), person_role_id => @ci::@person_role_id({type = INTEGER})}
    %36 = dbq.join inner %35, %6  on [@mi_idx::@movie_id,@cc::@status_id] = [@ci::@movie_id,@ci::@nr_order] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {method = "hash", nulls_equal = [0 : i8, 0 : i8]}
    %5 = dbq.scan  {pushdown = ["(name LIKE '%man%') OR (name LIKE '%Man%')"], rows = 220122.0 : f64, table_identifier = "char_name", total_rows = 3140350.0 : f64, pg_access = "index", pg_index = "char_name_pkey", pg_indexes = "char_name_pkey on (id)"} strategy = full columns: {id => @chn::@id({type = INTEGER}), name => @chn::@name({type = VARCHAR})}
    %37 = dbq.join inner %36, %5  on [@ci::@person_role_id] = [@chn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {method = "hash", nulls_equal = [0 : i8]}
    %12 = dbq.scan  {rows = 4167737.0 : f64, table_identifier = "name", total_rows = 4167737.0 : f64, pg_access = "index_only", pg_index = "name_pkey", pg_indexes = "name_pkey on (id)"} strategy = full columns: {id => @n::@id({type = INTEGER})}
    %38 = dbq.join inner %37, %12  on [@ci::@person_id] = [@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8]}
    %1 = dbq.scan  {rows = 361472.0 : f64, table_identifier = "aka_title", total_rows = 361472.0 : f64, pg_access = "seq", pg_indexes = "aka_title_pkey on (id); kind_id_aka_title on (kind_id); movie_id_aka_title on (movie_id)"} strategy = full columns: {imdb_index => @akt::@imdb_index({type = VARCHAR})}
    %39 = dbq.join inner %38, %1  on [@t::@imdb_index] = [@akt::@imdb_index] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {method = "hash", nulls_equal = [0 : i8]}
    %0 = dbq.scan  {rows = 901343.0 : f64, table_identifier = "aka_name", total_rows = 901343.0 : f64, pg_access = "seq", pg_indexes = "aka_name_pkey on (id); person_id_aka_name on (person_id)"} strategy = full columns: {imdb_index => @akn::@imdb_index({type = VARCHAR})}
    %40 = dbq.join inner %39, %0  on [@t::@imdb_index] = [@akn::@imdb_index] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8]}
    %27 = dbq.aggregate %40 [] computes : [@out::@character_name({type = VARCHAR}),@out::@rating({type = VARCHAR}),@out::@complete_hero_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate min(@chn::@name) : VARCHAR
      duck.aggregate min(@mi_idx::@info) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %27 [@out::@character_name,@out::@rating,@out::@complete_hero_movie] => ["character_name", "rating", "complete_hero_movie"] {result_id = 0 : i32, workers = 2}
    return
  }
}
