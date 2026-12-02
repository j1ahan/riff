module {
  dbq.table @aka_name {columns = {name_pcode_cf = VARCHAR, name_pcode_nf = VARCHAR, surname_pcode = VARCHAR}}
  dbq.table @cast_info {columns = {movie_id = INTEGER, person_id = INTEGER}}
  dbq.table @company_name {columns = {name_pcode_nf = VARCHAR, name_pcode_sf = VARCHAR}}
  dbq.table @keyword {columns = {id = INTEGER, keyword = VARCHAR}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @name {columns = {id = INTEGER, name = VARCHAR, name_pcode_cf = VARCHAR, surname_pcode = VARCHAR}}
  dbq.table @title {columns = {id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %3 = dbq.scan  {pushdown = ["keyword = 'marvel-cinematic-universe'"], rows = 1.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64, pg_access = "seq", pg_indexes = "keyword_pkey on (id)"} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %4 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64, pg_access = "bitmap", pg_index = "keyword_id_movie_keyword", pg_indexes = "keyword_id_movie_keyword on (keyword_id); movie_id_movie_keyword on (movie_id); movie_keyword_pkey on (id)"} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %14 = dbq.join inner %3, %4  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %1 = dbq.scan  {rows = 36208200.0 : f64, table_identifier = "cast_info", total_rows = 36208200.0 : f64, pg_access = "index", pg_index = "movie_id_cast_info", pg_indexes = "cast_info_pkey on (id); movie_id_cast_info on (movie_id); person_id_cast_info on (person_id); person_role_id_cast_info on (person_role_id); role_id_cast_info on (role_id)"} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), person_id => @ci::@person_id({type = INTEGER})}
    %15 = dbq.join inner %14, %1  on [@mk::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %5 = dbq.scan  {pushdown = ["name LIKE '%Downey%'"], rows = 417.0 : f64, table_identifier = "name", total_rows = 4167737.0 : f64, pg_access = "index", pg_index = "name_pkey", pg_indexes = "name_pkey on (id)"} strategy = full columns: {id => @n::@id({type = INTEGER}), name => @n::@name({type = VARCHAR}), name_pcode_cf => @n::@name_pcode_cf({type = VARCHAR}), surname_pcode => @n::@surname_pcode({type = VARCHAR})}
    %16 = dbq.join inner %15, %5  on [@ci::@person_id] = [@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %6 = dbq.scan  {pushdown = ["production_year > 2000"], rows = 1379575.0 : f64, table_identifier = "title", total_rows = 2528061.0 : f64, pg_access = "index", pg_index = "title_pkey", pg_indexes = "kind_id_title on (kind_id); title_pkey on (id)"} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %17 = dbq.join inner %16, %6  on [@mk::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %0 = dbq.scan  {rows = 901343.0 : f64, table_identifier = "aka_name", total_rows = 901343.0 : f64, pg_access = "seq", pg_indexes = "aka_name_pkey on (id); person_id_aka_name on (person_id)"} strategy = full columns: {name_pcode_cf => @ak::@name_pcode_cf({type = VARCHAR}), name_pcode_nf => @ak::@name_pcode_nf({type = VARCHAR}), surname_pcode => @ak::@surname_pcode({type = VARCHAR})}
    %11 = dbq.join inner %17, %0  on [@n::@name_pcode_cf,@n::@surname_pcode] = [@ak::@name_pcode_cf,@ak::@surname_pcode] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 1.0 : f64, pg_method = "hash"}
    %2 = dbq.scan  {pushdown = ["name_pcode_nf = name_pcode_sf"], rows = 1175.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64, pg_access = "seq", pg_indexes = "company_name_pkey on (id)"} strategy = full columns: {name_pcode_nf => @cn::@name_pcode_nf({type = VARCHAR}), name_pcode_sf => @cn::@name_pcode_sf({type = VARCHAR})}
    %18 = dbq.join inner %11, %2  on [@ak::@name_pcode_nf] = [@cn::@name_pcode_nf] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %13 = dbq.aggregate %18 [] computes : [@out::@movie_keyword({type = VARCHAR}),@out::@actor_name({type = VARCHAR}),@out::@marvel_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate min(@k::@keyword) : VARCHAR
      duck.aggregate min(@n::@name) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %13 [@out::@movie_keyword,@out::@actor_name,@out::@marvel_movie] => ["movie_keyword", "actor_name", "marvel_movie"] {result_id = 0 : i32, workers = 2}
    return
  }
}
