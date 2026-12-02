module {
  dbq.table @aka_name {columns = {person_id = INTEGER}}
  dbq.table @cast_info {columns = {movie_id = INTEGER, note = VARCHAR, person_id = INTEGER, person_role_id = INTEGER, role_id = INTEGER}}
  dbq.table @char_name {columns = {id = INTEGER}}
  dbq.table @company_name {columns = {country_code = VARCHAR, id = INTEGER}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_info {columns = {info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @name {columns = {gender = VARCHAR, id = INTEGER, name = VARCHAR}}
  dbq.table @role_type {columns = {id = INTEGER, role = VARCHAR}}
  dbq.table @title {columns = {id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %8 = dbq.scan  {pushdown = ["role = 'actress'"], rows = 1.0 : f64, table_identifier = "role_type", total_rows = 12.0 : f64, pg_access = "seq", pg_indexes = "role_type_pkey on (id)"} strategy = full columns: {id => @rt::@id({type = INTEGER}), role => @rt::@role({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["note = ANY ('{(voice),'(voice: Japanese version)','(voice) (uncredited)','(voice: English version)'}')"], rows = 910033.0 : f64, table_identifier = "cast_info", total_rows = 36208200.0 : f64, pg_access = "index", pg_index = "role_id_cast_info", pg_indexes = "cast_info_pkey on (id); movie_id_cast_info on (movie_id); person_id_cast_info on (person_id); person_role_id_cast_info on (person_role_id); role_id_cast_info on (role_id)"} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), note => @ci::@note({type = VARCHAR}), person_id => @ci::@person_id({type = INTEGER}), person_role_id => @ci::@person_role_id({type = INTEGER}), role_id => @ci::@role_id({type = INTEGER})}
    %20 = dbq.join inner %8, %2  on [@rt::@id] = [@ci::@role_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %1 = dbq.scan  {rows = 3140350.0 : f64, table_identifier = "char_name", total_rows = 3140350.0 : f64, pg_access = "index_only", pg_index = "char_name_pkey", pg_indexes = "char_name_pkey on (id)"} strategy = full columns: {id => @chn::@id({type = INTEGER})}
    %21 = dbq.join inner %20, %1  on [@ci::@person_role_id] = [@chn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "nested_loop", nulls_equal = [0 : i8]}
    %7 = dbq.scan  {pushdown = ["gender = 'f'"], rows = 968582.0 : f64, table_identifier = "name", total_rows = 4167737.0 : f64, pg_access = "index", pg_index = "name_pkey", pg_indexes = "name_pkey on (id)"} strategy = full columns: {gender => @n::@gender({type = VARCHAR}), id => @n::@id({type = INTEGER}), name => @n::@name({type = VARCHAR})}
    %22 = dbq.join inner %21, %7  on [@ci::@person_id] = [@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8]}
    %0 = dbq.scan  {rows = 901343.0 : f64, table_identifier = "aka_name", total_rows = 901343.0 : f64, pg_access = "index_only", pg_index = "person_id_aka_name", pg_indexes = "aka_name_pkey on (id); person_id_aka_name on (person_id)"} strategy = full columns: {person_id => @an::@person_id({type = INTEGER})}
    %23 = dbq.join inner %22, %0  on [@n::@id] = [@an::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8]}
    %9 = dbq.scan  {pushdown = ["production_year > 2000"], rows = 1379575.0 : f64, table_identifier = "title", total_rows = 2528061.0 : f64, pg_access = "index", pg_index = "title_pkey", pg_indexes = "kind_id_title on (kind_id); title_pkey on (id)"} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %5 = dbq.scan  {rows = 2609129.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64, pg_access = "index", pg_index = "movie_id_movie_companies", pg_indexes = "company_id_movie_companies on (company_id); company_type_id_movie_companies on (company_type_id); movie_companies_pkey on (id); movie_id_movie_companies on (movie_id)"} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER})}
    %29 = dbq.join inner %9, %5  on [@t::@id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %3 = dbq.scan  {pushdown = ["country_code = '[us]'"], rows = 84850.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64, pg_access = "index", pg_index = "company_name_pkey", pg_indexes = "company_name_pkey on (id)"} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER})}
    %30 = dbq.join inner %29, %3  on [@mc::@company_id] = [@cn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8]}
    %31 = dbq.join inner %23, %30  on [@ci::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %6 = dbq.scan  {rows = 14898788.0 : f64, table_identifier = "movie_info", total_rows = 14898788.0 : f64, pg_access = "index", pg_index = "movie_id_movie_info", pg_indexes = "info_type_id_movie_info on (info_type_id); movie_id_movie_info on (movie_id); movie_info_pkey on (id)"} strategy = full columns: {info_type_id => @mi::@info_type_id({type = INTEGER}), movie_id => @mi::@movie_id({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["info = 'release dates'"], rows = 1.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64, pg_access = "seq", pg_indexes = "info_type_pkey on (id)"} strategy = full columns: {id => @it::@id({type = INTEGER}), info => @it::@info({type = VARCHAR})}
    %32 = dbq.join inner %6, %4  on [@mi::@info_type_id] = [@it::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8]}
    %33 = dbq.join inner %31, %32  on [@ci::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %19 = dbq.aggregate %33 [] computes : [@out::@voicing_actress({type = VARCHAR}),@out::@jap_engl_voiced_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate min(@n::@name) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %19 [@out::@voicing_actress,@out::@jap_engl_voiced_movie] => ["voicing_actress", "jap_engl_voiced_movie"] {result_id = 0 : i32, workers = 2}
    return
  }
}
