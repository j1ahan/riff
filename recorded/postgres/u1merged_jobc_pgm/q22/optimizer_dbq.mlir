module {
  dbq.table @cast_info {columns = {movie_id = INTEGER, person_id = INTEGER}}
  dbq.table @char_name {columns = {name_pcode_nf = VARCHAR, surname_pcode = VARCHAR}}
  dbq.table @keyword {columns = {id = INTEGER, keyword = VARCHAR}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @name {columns = {id = INTEGER, name = VARCHAR, name_pcode_nf = VARCHAR, surname_pcode = VARCHAR}}
  dbq.table @title {columns = {id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {rows = 36215432.0 : f64, table_identifier = "cast_info", total_rows = 36215432.0 : f64, pg_access = "index", pg_index = "movie_id_cast_info", pg_indexes = "cast_info_pkey on (id); movie_id_cast_info on (movie_id); person_id_cast_info on (person_id); person_role_id_cast_info on (person_role_id); role_id_cast_info on (role_id)"} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), person_id => @ci::@person_id({type = INTEGER})}
    %1 = dbq.scan  {rows = 3140317.0 : f64, table_identifier = "char_name", total_rows = 3140317.0 : f64, pg_access = "seq", pg_indexes = "char_name_pkey on (id)"} strategy = full columns: {name_pcode_nf => @cn::@name_pcode_nf({type = VARCHAR}), surname_pcode => @cn::@surname_pcode({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["keyword = ANY ('{superhero,sequel,second-part,marvel-comics,based-on-comic,tv-special,fight,violence}')"], rows = 8.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64, pg_access = "seq", pg_indexes = "keyword_pkey on (id)"} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %3 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64, pg_access = "bitmap", pg_index = "keyword_id_movie_keyword", pg_indexes = "keyword_id_movie_keyword on (keyword_id); movie_id_movie_keyword on (movie_id); movie_keyword_pkey on (id)"} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["name LIKE '%Downey%Robert%'"], rows = 417.0 : f64, table_identifier = "name", total_rows = 4167793.0 : f64, pg_access = "index", pg_index = "name_pkey", pg_indexes = "name_pkey on (id)"} strategy = full columns: {id => @n::@id({type = INTEGER}), name => @n::@name({type = VARCHAR}), name_pcode_nf => @n::@name_pcode_nf({type = VARCHAR}), surname_pcode => @n::@surname_pcode({type = VARCHAR})}
    %5 = dbq.scan  {pushdown = ["production_year > 2000"], rows = 1372160.0 : f64, table_identifier = "title", total_rows = 2528685.0 : f64, pg_access = "index", pg_index = "title_pkey", pg_indexes = "kind_id_title on (kind_id); title_pkey on (id)"} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %6 = dbq.join inner %3, %2  on [@mk::@keyword_id] = [@k::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 270.0 : f64, pg_method = "nested_loop"}
    %7 = dbq.join inner %5, %6  on [@t::@id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 147.0 : f64, pg_method = "nested_loop"}
    %8 = dbq.join inner %0, %7  on [@ci::@movie_id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5685.0 : f64, pg_method = "nested_loop"}
    %9 = dbq.join inner %4, %8  on [@n::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %10 = dbq.join inner %9, %1  on [@n::@name_pcode_nf,@n::@surname_pcode] = [@cn::@name_pcode_nf,@cn::@surname_pcode] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 1.0 : f64, pg_method = "hash"}
    %11 = dbq.aggregate %10 [] computes : [@out::@movie_keyword({type = VARCHAR}),@out::@actor_name({type = VARCHAR}),@out::@hero_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate min(@k::@keyword) : VARCHAR
      duck.aggregate min(@n::@name) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %11 [@out::@movie_keyword,@out::@actor_name,@out::@hero_movie] => ["movie_keyword", "actor_name", "hero_movie"] {result_id = 0 : i32, workers = 2}
    return
  }
}
