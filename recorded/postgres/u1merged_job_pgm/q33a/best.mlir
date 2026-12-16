module {
  dbq.table @company_name {columns = {country_code = VARCHAR, id = INTEGER, name = VARCHAR}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @kind_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @link_type {columns = {id = INTEGER, link = VARCHAR}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_info_idx {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_link {columns = {link_type_id = INTEGER, linked_movie_id = INTEGER, movie_id = INTEGER}}
  dbq.table @title {columns = {id = INTEGER, kind_id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %6 = dbq.scan  {pushdown = ["link = ANY ('{sequel,follows,'followed by'}')"], rows = 3.0 : f64, table_identifier = "link_type", total_rows = 18.0 : f64, pg_access = "seq", pg_indexes = "link_type_pkey on (id)"} strategy = full columns: {id => @lt::@id({type = INTEGER}), link => @lt::@link({type = VARCHAR})}
    %11 = dbq.scan  {rows = 29997.0 : f64, table_identifier = "movie_link", total_rows = 29997.0 : f64, pg_access = "seq", pg_indexes = "link_type_id_movie_link on (link_type_id); linked_movie_id_movie_link on (linked_movie_id); movie_id_movie_link on (movie_id); movie_link_pkey on (id)"} strategy = full columns: {link_type_id => @ml::@link_type_id({type = INTEGER}), linked_movie_id => @ml::@linked_movie_id({type = INTEGER}), movie_id => @ml::@movie_id({type = INTEGER})}
    %14 = dbq.join inner %6, %11  on [@lt::@id] = [@ml::@link_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5000.0 : f64, pg_method = "hash"}
    %13 = dbq.scan  {pushdown = ["(production_year >= 2005) AND (production_year <= 2008)"], rows = 444914.0 : f64, table_identifier = "title", total_rows = 2528685.0 : f64, pg_access = "index", pg_index = "title_pkey", pg_indexes = "kind_id_title on (kind_id); title_pkey on (id)"} strategy = full columns: {id => @t2::@id({type = INTEGER}), kind_id => @t2::@kind_id({type = INTEGER}), production_year => @t2::@production_year({type = INTEGER}), title => @t2::@title({type = VARCHAR})}
    %28 = dbq.join inner %14, %13  on [@ml::@linked_movie_id] = [@t2::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %5 = dbq.scan  {pushdown = ["kind = 'tv series'"], rows = 1.0 : f64, table_identifier = "kind_type", total_rows = 7.0 : f64, pg_access = "index", pg_index = "kind_type_pkey", pg_indexes = "kind_type_pkey on (id)"} strategy = full columns: {id => @kt2::@id({type = INTEGER}), kind => @kt2::@kind({type = VARCHAR})}
    %29 = dbq.join inner %28, %5  on [@t2::@kind_id] = [@kt2::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %10 = dbq.scan  {pushdown = ["info < '3.0'"], rows = 673470.0 : f64, table_identifier = "movie_info_idx", total_rows = 1380035.0 : f64, pg_access = "index", pg_index = "movie_id_movie_info_idx", pg_indexes = "info_type_id_movie_info_idx on (info_type_id); movie_id_movie_info_idx on (movie_id); movie_info_idx_pkey on (id)"} strategy = full columns: {info => @mi_idx2::@info({type = VARCHAR}), info_type_id => @mi_idx2::@info_type_id({type = INTEGER}), movie_id => @mi_idx2::@movie_id({type = INTEGER})}
    %30 = dbq.join inner %29, %10  on [@ml::@linked_movie_id] = [@mi_idx2::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %3 = dbq.scan  {pushdown = ["info = 'rating'"], rows = 1.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64, pg_access = "index", pg_index = "info_type_pkey", pg_indexes = "info_type_pkey on (id)"} strategy = full columns: {id => @it2::@id({type = INTEGER}), info => @it2::@info({type = VARCHAR})}
    %31 = dbq.join inner %30, %3  on [@mi_idx2::@info_type_id] = [@it2::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %8 = dbq.scan  {access_index = "movie_id_movie_companies", access = "index", rows = 2609129.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64, pg_access = "index", pg_index = "movie_id_movie_companies", pg_indexes = "company_id_movie_companies on (company_id); company_type_id_movie_companies on (company_type_id); movie_companies_pkey on (id); movie_id_movie_companies on (movie_id)"} strategy = full columns: {company_id => @mc2::@company_id({type = INTEGER}), movie_id => @mc2::@movie_id({type = INTEGER})}
    %32 = dbq.join inner %31, %8  on [@mi_idx2::@movie_id] = [@mc2::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "nested_loop", nulls_equal = [0 : i8]}
    %1 = dbq.scan  {rows = 234997.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64, pg_access = "index", pg_index = "company_name_pkey", pg_indexes = "company_name_pkey on (id)"} strategy = full columns: {id => @cn2::@id({type = INTEGER}), name => @cn2::@name({type = VARCHAR})}
    %33 = dbq.join inner %32, %1  on [@mc2::@company_id] = [@cn2::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %12 = dbq.scan  {rows = 2528685.0 : f64, table_identifier = "title", total_rows = 2528685.0 : f64, pg_access = "index", pg_index = "title_pkey", pg_indexes = "kind_id_title on (kind_id); title_pkey on (id)"} strategy = full columns: {id => @t1::@id({type = INTEGER}), kind_id => @t1::@kind_id({type = INTEGER}), title => @t1::@title({type = VARCHAR})}
    %34 = dbq.join inner %33, %12  on [@ml::@movie_id] = [@t1::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %4 = dbq.scan  {pushdown = ["kind = 'tv series'"], rows = 1.0 : f64, table_identifier = "kind_type", total_rows = 7.0 : f64, pg_access = "seq", pg_indexes = "kind_type_pkey on (id)"} strategy = full columns: {id => @kt1::@id({type = INTEGER}), kind => @kt1::@kind({type = VARCHAR})}
    %35 = dbq.join inner %34, %4  on [@t1::@kind_id] = [@kt1::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %9 = dbq.scan  {rows = 1380035.0 : f64, table_identifier = "movie_info_idx", total_rows = 1380035.0 : f64, pg_access = "index", pg_index = "movie_id_movie_info_idx", pg_indexes = "info_type_id_movie_info_idx on (info_type_id); movie_id_movie_info_idx on (movie_id); movie_info_idx_pkey on (id)"} strategy = full columns: {info => @mi_idx1::@info({type = VARCHAR}), info_type_id => @mi_idx1::@info_type_id({type = INTEGER}), movie_id => @mi_idx1::@movie_id({type = INTEGER})}
    %36 = dbq.join inner %35, %9  on [@ml::@movie_id] = [@mi_idx1::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %2 = dbq.scan  {pushdown = ["info = 'rating'"], rows = 1.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64, pg_access = "seq", pg_indexes = "info_type_pkey on (id)"} strategy = full columns: {id => @it1::@id({type = INTEGER}), info => @it1::@info({type = VARCHAR})}
    %37 = dbq.join inner %36, %2  on [@mi_idx1::@info_type_id] = [@it1::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %7 = dbq.scan  {rows = 2609129.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64, pg_access = "index", pg_index = "movie_id_movie_companies", pg_indexes = "company_id_movie_companies on (company_id); company_type_id_movie_companies on (company_type_id); movie_companies_pkey on (id); movie_id_movie_companies on (movie_id)"} strategy = full columns: {company_id => @mc1::@company_id({type = INTEGER}), movie_id => @mc1::@movie_id({type = INTEGER})}
    %38 = dbq.join inner %37, %7  on [@ml::@movie_id] = [@mc1::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %0 = dbq.scan  {pushdown = ["country_code = '[us]'"], rows = 84427.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64, pg_access = "index", pg_index = "company_name_pkey", pg_indexes = "company_name_pkey on (id)"} strategy = full columns: {country_code => @cn1::@country_code({type = VARCHAR}), id => @cn1::@id({type = INTEGER}), name => @cn1::@name({type = VARCHAR})}
    %39 = dbq.join inner %38, %0  on [@mc1::@company_id] = [@cn1::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %27 = dbq.aggregate %39 [] computes : [@out::@first_company({type = VARCHAR}),@out::@second_company({type = VARCHAR}),@out::@first_rating({type = VARCHAR}),@out::@second_rating({type = VARCHAR}),@out::@first_movie({type = VARCHAR}),@out::@second_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate min(@cn1::@name) : VARCHAR
      duck.aggregate min(@cn2::@name) : VARCHAR
      duck.aggregate min(@mi_idx1::@info) : VARCHAR
      duck.aggregate min(@mi_idx2::@info) : VARCHAR
      duck.aggregate min(@t1::@title) : VARCHAR
      duck.aggregate min(@t2::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %27 [@out::@first_company,@out::@second_company,@out::@first_rating,@out::@second_rating,@out::@first_movie,@out::@second_movie] => ["first_company", "second_company", "first_rating", "second_rating", "first_movie", "second_movie"] {result_id = 0 : i32, workers = 2}
    return
  }
}
