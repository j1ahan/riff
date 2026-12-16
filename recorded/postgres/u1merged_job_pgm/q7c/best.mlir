module {
  dbq.table @aka_name {columns = {name = VARCHAR, person_id = INTEGER}}
  dbq.table @cast_info {columns = {movie_id = INTEGER, person_id = INTEGER}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @link_type {columns = {id = INTEGER, link = VARCHAR}}
  dbq.table @movie_link {columns = {link_type_id = INTEGER, linked_movie_id = INTEGER}}
  dbq.table @name {columns = {gender = VARCHAR, id = INTEGER, name = VARCHAR, name_pcode_cf = VARCHAR}}
  dbq.table @person_info {columns = {info = VARCHAR, info_type_id = INTEGER, note = VARCHAR, person_id = INTEGER}}
  dbq.table @title {columns = {id = INTEGER, production_year = INTEGER}}
  func.func @main() {
    %7 = dbq.scan  {pushdown = ["(production_year >= 1980) AND (production_year <= 2010)"], rows = 1556623.0 : f64, table_identifier = "title", total_rows = 2528685.0 : f64, pg_access = "index", pg_index = "title_pkey", pg_indexes = "kind_id_title on (kind_id); title_pkey on (id)"} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["link = ANY ('{references,'referenced in',features,'featured in'}')"], rows = 4.0 : f64, table_identifier = "link_type", total_rows = 18.0 : f64, pg_access = "seq", pg_indexes = "link_type_pkey on (id)"} strategy = full columns: {id => @lt::@id({type = INTEGER}), link => @lt::@link({type = VARCHAR})}
    %4 = dbq.scan  {rows = 29997.0 : f64, table_identifier = "movie_link", total_rows = 29997.0 : f64, pg_access = "index", pg_index = "linked_movie_id_movie_link", pg_indexes = "link_type_id_movie_link on (link_type_id); linked_movie_id_movie_link on (linked_movie_id); movie_id_movie_link on (movie_id); movie_link_pkey on (id)"} strategy = full columns: {link_type_id => @ml::@link_type_id({type = INTEGER}), linked_movie_id => @ml::@linked_movie_id({type = INTEGER})}
    %1 = dbq.scan  {rows = 36215432.0 : f64, table_identifier = "cast_info", total_rows = 36215432.0 : f64, pg_access = "index", pg_index = "person_id_cast_info", pg_indexes = "cast_info_pkey on (id); movie_id_cast_info on (movie_id); person_id_cast_info on (person_id); person_role_id_cast_info on (person_role_id); role_id_cast_info on (role_id)"} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), person_id => @ci::@person_id({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(name_pcode_cf >= 'A') AND (name_pcode_cf <= 'F') AND ((gender = 'm') OR ((gender = 'f') AND (name LIKE 'A%')))"], rows = 464313.0 : f64, table_identifier = "name", total_rows = 4167793.0 : f64, pg_access = "index", pg_index = "name_pkey", pg_indexes = "name_pkey on (id)"} strategy = full columns: {gender => @n::@gender({type = VARCHAR}), id => @n::@id({type = INTEGER}), name => @n::@name({type = VARCHAR}), name_pcode_cf => @n::@name_pcode_cf({type = VARCHAR})}
    %0 = dbq.scan  {pushdown = ["(name IS NOT NULL) AND ((name LIKE '%a%') OR (name LIKE 'A%'))"], rows = 768607.0 : f64, table_identifier = "aka_name", total_rows = 901343.0 : f64, pg_access = "index", pg_index = "person_id_aka_name", pg_indexes = "aka_name_pkey on (id); person_id_aka_name on (person_id)"} strategy = full columns: {name => @an::@name({type = VARCHAR}), person_id => @an::@person_id({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["note IS NOT NULL"], rows = 82139.0 : f64, table_identifier = "person_info", total_rows = 2958205.0 : f64, pg_access = "bitmap", pg_index = "info_type_id_person_info", pg_indexes = "info_type_id_person_info on (info_type_id); person_id_person_info on (person_id); person_info_pkey on (id)"} strategy = full columns: {info => @pi::@info({type = VARCHAR}), info_type_id => @pi::@info_type_id({type = INTEGER}), note => @pi::@note({type = VARCHAR}), person_id => @pi::@person_id({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["info = 'mini biography'"], rows = 1.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64, pg_access = "seq", pg_indexes = "info_type_pkey on (id)"} strategy = full columns: {id => @it::@id({type = INTEGER}), info => @it::@info({type = VARCHAR})}
    %8 = dbq.join inner %6, %2  on [@pi::@info_type_id] = [@it::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8], rows = 727.0 : f64, pg_method = "nested_loop"}
    %9 = dbq.join inner %0, %8  on [@an::@person_id] = [@pi::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1464.0 : f64, pg_method = "nested_loop"}
    %10 = dbq.join inner %5, %9  on [@n::@id] = [@an::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 15.0 : f64, pg_method = "nested_loop"}
    %11 = dbq.join inner %1, %10  on [@ci::@person_id] = [@an::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1417.0 : f64, pg_method = "nested_loop"}
    %12 = dbq.join inner %4, %11  on [@ml::@linked_movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 46.0 : f64, pg_method = "nested_loop"}
    %13 = dbq.join inner %3, %12  on [@lt::@id] = [@ml::@link_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 10.0 : f64, pg_method = "hash"}
    %14 = dbq.join inner %7, %13  on [@t::@id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6.0 : f64, pg_method = "nested_loop"}
    %15 = dbq.aggregate %14 [] computes : [@out::@cast_member_name({type = VARCHAR}),@out::@cast_member_info({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate min(@n::@name) : VARCHAR
      duck.aggregate min(@pi::@info) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %15 [@out::@cast_member_name,@out::@cast_member_info] => ["cast_member_name", "cast_member_info"] {result_id = 0 : i32, workers = 2}
    return
  }
}
