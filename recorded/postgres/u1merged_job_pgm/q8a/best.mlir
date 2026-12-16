module {
  dbq.table @aka_name {columns = {name = VARCHAR, person_id = INTEGER}}
  dbq.table @cast_info {columns = {movie_id = INTEGER, note = VARCHAR, person_id = INTEGER, role_id = INTEGER}}
  dbq.table @company_name {columns = {country_code = VARCHAR, id = INTEGER}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, movie_id = INTEGER, note = VARCHAR}}
  dbq.table @name {columns = {id = INTEGER, name = VARCHAR}}
  dbq.table @role_type {columns = {id = INTEGER, role = VARCHAR}}
  dbq.table @title {columns = {id = INTEGER, title = VARCHAR}}
  func.func @main() {
    %4 = dbq.scan  {pushdown = ["(name LIKE '%Yo%') AND (name NOT LIKE '%Yu%')"], rows = 84189.0 : f64, table_identifier = "name", total_rows = 4167793.0 : f64, pg_access = "index", pg_index = "name_pkey", pg_indexes = "name_pkey on (id)"} strategy = full columns: {id => @n1::@id({type = INTEGER}), name => @n1::@name({type = VARCHAR})}
    %0 = dbq.scan  {rows = 901343.0 : f64, table_identifier = "aka_name", total_rows = 901343.0 : f64, pg_access = "index", pg_index = "person_id_aka_name", pg_indexes = "aka_name_pkey on (id); person_id_aka_name on (person_id)"} strategy = full columns: {name => @an1::@name({type = VARCHAR}), person_id => @an1::@person_id({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["role = 'actress'"], rows = 1.0 : f64, table_identifier = "role_type", total_rows = 12.0 : f64, pg_access = "seq", pg_indexes = "role_type_pkey on (id)"} strategy = full columns: {id => @rt::@id({type = INTEGER}), role => @rt::@role({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["note = '(voice: English version)'"], rows = 80881.0 : f64, table_identifier = "cast_info", total_rows = 36215432.0 : f64, pg_access = "index", pg_index = "movie_id_cast_info", pg_indexes = "cast_info_pkey on (id); movie_id_cast_info on (movie_id); person_id_cast_info on (person_id); person_role_id_cast_info on (person_role_id); role_id_cast_info on (role_id)"} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), note => @ci::@note({type = VARCHAR}), person_id => @ci::@person_id({type = INTEGER}), role_id => @ci::@role_id({type = INTEGER})}
    %6 = dbq.scan  {rows = 2528685.0 : f64, table_identifier = "title", total_rows = 2528685.0 : f64, pg_access = "index", pg_index = "title_pkey", pg_indexes = "kind_id_title on (kind_id); title_pkey on (id)"} strategy = full columns: {id => @t::@id({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["country_code = '[jp]'"], rows = 6603.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64, pg_access = "seq", pg_indexes = "company_name_pkey on (id)"} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(note LIKE '%(Japan)%') AND (note NOT LIKE '%(USA)%')"], rows = 15757.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64, pg_access = "seq", pg_indexes = "company_id_movie_companies on (company_id); company_type_id_movie_companies on (company_type_id); movie_companies_pkey on (id); movie_id_movie_companies on (movie_id)"} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER}), note => @mc::@note({type = VARCHAR})}
    %7 = dbq.join inner %2, %3  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 443.0 : f64, pg_method = "hash"}
    %8 = dbq.join inner %6, %7  on [@t::@id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 443.0 : f64, pg_method = "nested_loop"}
    %9 = dbq.join inner %1, %8  on [@ci::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {method = "nested_loop_memoize", nulls_equal = [0 : i8], rows = 38.0 : f64, pg_method = "nested_loop"}
    %10 = dbq.join inner %5, %9  on [@rt::@id] = [@ci::@role_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3.0 : f64, pg_method = "hash"}
    %11 = dbq.join inner %0, %10  on [@an1::@person_id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8.0 : f64, pg_method = "nested_loop"}
    %12 = dbq.join inner %4, %11  on [@n1::@id] = [@an1::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %13 = dbq.aggregate %12 [] computes : [@out::@actress_pseudonym({type = VARCHAR}),@out::@japanese_movie_dubbed({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate min(@an1::@name) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %13 [@out::@actress_pseudonym,@out::@japanese_movie_dubbed] => ["actress_pseudonym", "japanese_movie_dubbed"] {result_id = 0 : i32, workers = 2}
    return
  }
}
