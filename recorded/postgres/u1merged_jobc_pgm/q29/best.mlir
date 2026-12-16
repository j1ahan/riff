module {
  dbq.table @aka_name {columns = {name_pcode_cf = VARCHAR, name_pcode_nf = VARCHAR, surname_pcode = VARCHAR}}
  dbq.table @cast_info {columns = {movie_id = INTEGER, person_id = INTEGER, person_role_id = INTEGER}}
  dbq.table @char_name {columns = {id = INTEGER, name = VARCHAR, name_pcode_nf = VARCHAR, surname_pcode = VARCHAR}}
  dbq.table @comp_cast_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @complete_cast {columns = {movie_id = INTEGER, status_id = INTEGER, subject_id = INTEGER}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @keyword {columns = {id = INTEGER, keyword = VARCHAR}}
  dbq.table @kind_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @movie_info_idx {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @name {columns = {id = INTEGER, name = VARCHAR, name_pcode_cf = VARCHAR, name_pcode_nf = VARCHAR}}
  dbq.table @title {columns = {id = INTEGER, kind_id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %7 = dbq.scan  {pushdown = ["keyword = ANY ('{superhero,marvel-comics,based-on-comic,tv-special,fight,violence,magnet,web,claw,laser}')"], rows = 10.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64, pg_access = "index", pg_index = "keyword_pkey", pg_indexes = "keyword_pkey on (id)"} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %10 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64, pg_access = "index", pg_index = "movie_id_movie_keyword", pg_indexes = "keyword_id_movie_keyword on (keyword_id); movie_id_movie_keyword on (movie_id); movie_keyword_pkey on (id)"} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %26 = dbq.join inner %7, %10  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %12 = dbq.scan  {pushdown = ["production_year > 2000"], rows = 1372160.0 : f64, table_identifier = "title", total_rows = 2528685.0 : f64, pg_access = "index", pg_index = "title_pkey", pg_indexes = "kind_id_title on (kind_id); title_pkey on (id)"} strategy = full columns: {id => @t::@id({type = INTEGER}), kind_id => @t::@kind_id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %27 = dbq.join inner %26, %12  on [@mk::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %8 = dbq.scan  {pushdown = ["kind = 'movie'"], rows = 1.0 : f64, table_identifier = "kind_type", total_rows = 7.0 : f64, pg_access = "seq", pg_indexes = "kind_type_pkey on (id)"} strategy = full columns: {id => @kt::@id({type = INTEGER}), kind => @kt::@kind({type = VARCHAR})}
    %28 = dbq.join inner %27, %8  on [@t::@kind_id] = [@kt::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %1 = dbq.scan  {rows = 135086.0 : f64, table_identifier = "complete_cast", total_rows = 135086.0 : f64, pg_access = "seq", pg_indexes = "complete_cast_pkey on (id); movie_id_complete_cast on (movie_id)"} strategy = full columns: {movie_id => @cc::@movie_id({type = INTEGER}), status_id => @cc::@status_id({type = INTEGER}), subject_id => @cc::@subject_id({type = INTEGER})}
    %29 = dbq.join inner %28, %1  on [@mk::@movie_id] = [@cc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %2 = dbq.scan  {pushdown = ["kind = 'cast'"], rows = 1.0 : f64, table_identifier = "comp_cast_type", total_rows = 4.0 : f64, pg_access = "seq", pg_indexes = "comp_cast_type_pkey on (id)"} strategy = full columns: {id => @cct1::@id({type = INTEGER}), kind => @cct1::@kind({type = VARCHAR})}
    %30 = dbq.join inner %29, %2  on [@cc::@subject_id] = [@cct1::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %3 = dbq.scan  {pushdown = ["kind LIKE '%complete%'"], rows = 1.0 : f64, table_identifier = "comp_cast_type", total_rows = 4.0 : f64, pg_access = "seq", pg_indexes = "comp_cast_type_pkey on (id)"} strategy = full columns: {id => @cct2::@id({type = INTEGER}), kind => @cct2::@kind({type = VARCHAR})}
    %31 = dbq.join inner %30, %3  on [@cc::@status_id] = [@cct2::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %9 = dbq.scan  {pushdown = ["info > '5.0'"], rows = 517793.0 : f64, table_identifier = "movie_info_idx", total_rows = 1380035.0 : f64, pg_access = "index", pg_index = "movie_id_movie_info_idx", pg_indexes = "info_type_id_movie_info_idx on (info_type_id); movie_id_movie_info_idx on (movie_id); movie_info_idx_pkey on (id)"} strategy = full columns: {info => @mi_idx::@info({type = VARCHAR}), info_type_id => @mi_idx::@info_type_id({type = INTEGER}), movie_id => @mi_idx::@movie_id({type = INTEGER})}
    %32 = dbq.join inner %31, %9  on [@cc::@movie_id] = [@mi_idx::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %6 = dbq.scan  {pushdown = ["info = 'rating'"], rows = 1.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64, pg_access = "seq", pg_indexes = "info_type_pkey on (id)"} strategy = full columns: {id => @it2::@id({type = INTEGER}), info => @it2::@info({type = VARCHAR})}
    %33 = dbq.join inner %32, %6  on [@mi_idx::@info_type_id] = [@it2::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %5 = dbq.scan  {rows = 36215432.0 : f64, table_identifier = "cast_info", total_rows = 36215432.0 : f64, pg_access = "index", pg_index = "movie_id_cast_info", pg_indexes = "cast_info_pkey on (id); movie_id_cast_info on (movie_id); person_id_cast_info on (person_id); person_role_id_cast_info on (person_role_id); role_id_cast_info on (role_id)"} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), person_id => @ci::@person_id({type = INTEGER}), person_role_id => @ci::@person_role_id({type = INTEGER})}
    %34 = dbq.join inner %33, %5  on [@mi_idx::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %4 = dbq.scan  {pushdown = ["(name LIKE '%man%') OR (name LIKE '%Man%')"], rows = 218839.0 : f64, table_identifier = "char_name", total_rows = 3140317.0 : f64, pg_access = "index", pg_index = "char_name_pkey", pg_indexes = "char_name_pkey on (id)"} strategy = full columns: {id => @chn::@id({type = INTEGER}), name => @chn::@name({type = VARCHAR}), name_pcode_nf => @chn::@name_pcode_nf({type = VARCHAR}), surname_pcode => @chn::@surname_pcode({type = VARCHAR})}
    %35 = dbq.join inner %34, %4  on [@ci::@person_role_id] = [@chn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %0 = dbq.scan  {rows = 901343.0 : f64, table_identifier = "aka_name", total_rows = 901343.0 : f64, pg_access = "seq", pg_indexes = "aka_name_pkey on (id); person_id_aka_name on (person_id)"} strategy = full columns: {name_pcode_cf => @ak::@name_pcode_cf({type = VARCHAR}), name_pcode_nf => @ak::@name_pcode_nf({type = VARCHAR}), surname_pcode => @ak::@surname_pcode({type = VARCHAR})}
    %36 = dbq.join inner %35, %0  on [@chn::@name_pcode_nf,@chn::@surname_pcode] = [@ak::@name_pcode_nf,@ak::@surname_pcode] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8, 0 : i8]}
    %11 = dbq.scan  {rows = 4167793.0 : f64, table_identifier = "name", total_rows = 4167793.0 : f64, pg_access = "index", pg_index = "name_pkey", pg_indexes = "name_pkey on (id)"} strategy = full columns: {id => @n::@id({type = INTEGER}), name => @n::@name({type = VARCHAR}), name_pcode_cf => @n::@name_pcode_cf({type = VARCHAR}), name_pcode_nf => @n::@name_pcode_nf({type = VARCHAR})}
    %37 = dbq.join inner %36, %11  on [@ak::@name_pcode_cf,@ak::@name_pcode_nf,@ci::@person_id] = [@n::@name_pcode_cf,@n::@name_pcode_nf,@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8]}
    %25 = dbq.aggregate %37 [] computes : [@out::@character_name({type = VARCHAR}),@out::@rating({type = VARCHAR}),@out::@playing_actor({type = VARCHAR}),@out::@complete_hero_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate min(@chn::@name) : VARCHAR
      duck.aggregate min(@mi_idx::@info) : VARCHAR
      duck.aggregate min(@n::@name) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %25 [@out::@character_name,@out::@rating,@out::@playing_actor,@out::@complete_hero_movie] => ["character_name", "rating", "playing_actor", "complete_hero_movie"] {result_id = 0 : i32, workers = 2}
    return
  }
}
