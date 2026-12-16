module {
  dbq.table @aka_name {columns = {name_pcode_cf = VARCHAR, name_pcode_nf = VARCHAR}}
  dbq.table @cast_info {columns = {movie_id = INTEGER, person_id = INTEGER}}
  dbq.table @char_name {columns = {name_pcode_nf = VARCHAR, surname_pcode = VARCHAR}}
  dbq.table @company_name {columns = {id = INTEGER, name_pcode_sf = VARCHAR}}
  dbq.table @keyword {columns = {id = INTEGER, keyword = VARCHAR}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @name {columns = {id = INTEGER, name = VARCHAR, name_pcode_cf = VARCHAR}}
  dbq.table @title {columns = {id = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 901343.0 : f64, table_identifier = "aka_name", total_rows = 901343.0 : f64, pg_access = "seq", pg_indexes = "aka_name_pkey on (id); person_id_aka_name on (person_id)"} strategy = full columns: {name_pcode_cf => @ak::@name_pcode_cf({type = VARCHAR}), name_pcode_nf => @ak::@name_pcode_nf({type = VARCHAR})}
    %1 = dbq.scan  {rows = 36215432.0 : f64, table_identifier = "cast_info", total_rows = 36215432.0 : f64, pg_access = "index", pg_index = "movie_id_cast_info", pg_indexes = "cast_info_pkey on (id); movie_id_cast_info on (movie_id); person_id_cast_info on (person_id); person_role_id_cast_info on (person_role_id); role_id_cast_info on (role_id)"} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), person_id => @ci::@person_id({type = INTEGER})}
    %2 = dbq.scan  {rows = 234997.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64, pg_access = "index", pg_index = "company_name_pkey", pg_indexes = "company_name_pkey on (id)"} strategy = full columns: {id => @cn::@id({type = INTEGER}), name_pcode_sf => @cn::@name_pcode_sf({type = VARCHAR})}
    %3 = dbq.scan  {rows = 3140317.0 : f64, table_identifier = "char_name", total_rows = 3140317.0 : f64, pg_access = "seq", pg_indexes = "char_name_pkey on (id)"} strategy = full columns: {name_pcode_nf => @cn2::@name_pcode_nf({type = VARCHAR}), surname_pcode => @cn2::@surname_pcode({type = VARCHAR})}
    %4 = dbq.scan  {pushdown = ["keyword = 'character-name-in-title'"], rows = 1.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64, pg_access = "seq", pg_indexes = "keyword_pkey on (id)"} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %5 = dbq.scan  {rows = 2609129.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64, pg_access = "index", pg_index = "movie_id_movie_companies", pg_indexes = "company_id_movie_companies on (company_id); company_type_id_movie_companies on (company_type_id); movie_companies_pkey on (id); movie_id_movie_companies on (movie_id)"} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER})}
    %6 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64, pg_access = "bitmap", pg_index = "keyword_id_movie_keyword", pg_indexes = "keyword_id_movie_keyword on (keyword_id); movie_id_movie_keyword on (movie_id); movie_keyword_pkey on (id)"} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["name LIKE '%Bert%'"], rows = 417.0 : f64, table_identifier = "name", total_rows = 4167793.0 : f64, pg_access = "index", pg_index = "name_pkey", pg_indexes = "name_pkey on (id)"} strategy = full columns: {id => @n::@id({type = INTEGER}), name => @n::@name({type = VARCHAR}), name_pcode_cf => @n::@name_pcode_cf({type = VARCHAR})}
    %8 = dbq.scan  {rows = 2528685.0 : f64, table_identifier = "title", total_rows = 2528685.0 : f64, pg_access = "index_only", pg_index = "title_pkey", pg_indexes = "kind_id_title on (kind_id); title_pkey on (id)"} strategy = full columns: {id => @t::@id({type = INTEGER})}
    %9 = dbq.join inner %6, %4  on [@mk::@keyword_id] = [@k::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 34.0 : f64, pg_method = "nested_loop"}
    %10 = dbq.join inner %1, %9  on [@ci::@movie_id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1310.0 : f64, pg_method = "nested_loop"}
    %11 = dbq.join inner %7, %10  on [@n::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %12 = dbq.join inner %5, %11  on [@mc::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %13 = dbq.join inner %12, %3  on [@n::@name_pcode_cf] = [@cn2::@surname_pcode] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 250.0 : f64, pg_method = "hash"}
    %14 = dbq.join inner %2, %13  on [@cn::@name_pcode_sf,@cn::@id] = [@cn2::@name_pcode_nf,@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %15 = dbq.join inner %14, %0  on [@cn::@name_pcode_sf,@cn2::@surname_pcode] = [@ak::@name_pcode_cf,@ak::@name_pcode_nf] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 1.0 : f64, pg_method = "hash"}
    %16 = dbq.join inner %8, %15  on [@t::@id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %17 = dbq.aggregate %16 [] computes : [@out::@member_in_charnamed_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate min(@n::@name) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %17 [@out::@member_in_charnamed_movie] => ["member_in_charnamed_movie"] {result_id = 0 : i32, workers = 2}
    return
  }
}
