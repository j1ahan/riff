module {
  dbq.table @aka_name {columns = {name = VARCHAR, person_id = INTEGER}}
  dbq.table @cast_info {columns = {movie_id = INTEGER, person_id = INTEGER, role_id = INTEGER}}
  dbq.table @company_name {columns = {country_code = VARCHAR, id = INTEGER}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, movie_id = INTEGER}}
  dbq.table @name {columns = {id = INTEGER}}
  dbq.table @role_type {columns = {id = INTEGER, role = VARCHAR}}
  dbq.table @title {columns = {id = INTEGER, title = VARCHAR}}
  func.func @main() {
    %4 = dbq.scan  {rows = 4167737.0 : f64, table_identifier = "name", total_rows = 4167737.0 : f64, pg_access = "index_only", pg_index = "name_pkey", pg_indexes = "name_pkey on (id)"} strategy = full columns: {id => @n1::@id({type = INTEGER})}
    %1 = dbq.scan  {rows = 36208200.0 : f64, table_identifier = "cast_info", total_rows = 36208200.0 : f64, pg_access = "index", pg_index = "role_id_cast_info", pg_indexes = "cast_info_pkey on (id); movie_id_cast_info on (movie_id); person_id_cast_info on (person_id); person_role_id_cast_info on (person_role_id); role_id_cast_info on (role_id)"} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), person_id => @ci::@person_id({type = INTEGER}), role_id => @ci::@role_id({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["role = 'costume designer'"], rows = 1.0 : f64, table_identifier = "role_type", total_rows = 12.0 : f64, pg_access = "seq", pg_indexes = "role_type_pkey on (id)"} strategy = full columns: {id => @rt::@id({type = INTEGER}), role => @rt::@role({type = VARCHAR})}
    %7 = dbq.join inner %1, %5  on [@ci::@role_id] = [@rt::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3017350.0 : f64, pg_method = "nested_loop"}
    %2 = dbq.scan  {pushdown = ["country_code = '[us]'"], rows = 84850.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64, pg_access = "seq", pg_indexes = "company_name_pkey on (id)"} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER})}
    %3 = dbq.scan  {rows = 2609129.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64, pg_access = "seq", pg_indexes = "company_id_movie_companies on (company_id); company_type_id_movie_companies on (company_type_id); movie_companies_pkey on (id); movie_id_movie_companies on (movie_id)"} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER})}
    %8 = dbq.join inner %2, %3  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 942074.0 : f64, pg_method = "hash"}
    %6 = dbq.scan  {rows = 2528061.0 : f64, table_identifier = "title", total_rows = 2528061.0 : f64, pg_access = "seq", pg_indexes = "kind_id_title on (kind_id); title_pkey on (id)"} strategy = full columns: {id => @t::@id({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %9 = dbq.join inner %8, %6  on [@mc::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 942074.0 : f64, pg_method = "hash"}
    %10 = dbq.join inner %7, %9  on [@ci::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2850163.0 : f64, pg_method = "hash"}
    %11 = dbq.join inner %4, %10  on [@n1::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2850163.0 : f64, pg_method = "nested_loop_memoize"}
    %0 = dbq.scan  {rows = 901343.0 : f64, table_identifier = "aka_name", total_rows = 901343.0 : f64, pg_access = "seq", pg_indexes = "aka_name_pkey on (id); person_id_aka_name on (person_id)"} strategy = full columns: {name => @an1::@name({type = VARCHAR}), person_id => @an1::@person_id({type = INTEGER})}
    %12 = dbq.join inner %11, %0  on [@ci::@person_id] = [@an1::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 6836256.0 : f64, pg_method = "hash"}
    %13 = dbq.aggregate %12 [] computes : [@out::@costume_designer_pseudo({type = VARCHAR}),@out::@movie_with_costumes({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate min(@an1::@name) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %13 [@out::@costume_designer_pseudo,@out::@movie_with_costumes] => ["costume_designer_pseudo", "movie_with_costumes"] {result_id = 0 : i32, workers = 2}
    return
  }
}
