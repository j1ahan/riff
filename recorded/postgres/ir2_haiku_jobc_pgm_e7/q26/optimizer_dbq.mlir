module {
  dbq.table @company_name {columns = {country_code = VARCHAR, id = INTEGER, name_pcode_nf = VARCHAR, name_pcode_sf = VARCHAR}}
  dbq.table @company_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @kind_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, company_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_info {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_info_idx {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @title {columns = {id = INTEGER, kind_id = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(country_code = '[de]') AND (name_pcode_nf = name_pcode_sf)"], rows = 48.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64, pg_access = "seq", pg_indexes = "company_name_pkey on (id)"} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER}), name_pcode_nf => @cn::@name_pcode_nf({type = VARCHAR}), name_pcode_sf => @cn::@name_pcode_sf({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["kind = 'production companies'"], rows = 1.0 : f64, table_identifier = "company_type", total_rows = 4.0 : f64, pg_access = "seq", pg_indexes = "company_type_pkey on (id)"} strategy = full columns: {id => @ct::@id({type = INTEGER}), kind => @ct::@kind({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["info = 'rating'"], rows = 1.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64, pg_access = "seq", pg_indexes = "info_type_pkey on (id)"} strategy = full columns: {id => @it::@id({type = INTEGER}), info => @it::@info({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["info = 'release dates'"], rows = 1.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64, pg_access = "index", pg_index = "info_type_pkey", pg_indexes = "info_type_pkey on (id)"} strategy = full columns: {id => @it2::@id({type = INTEGER}), info => @it2::@info({type = VARCHAR})}
    %4 = dbq.scan  {pushdown = ["kind = 'movie'"], rows = 1.0 : f64, table_identifier = "kind_type", total_rows = 7.0 : f64, pg_access = "index", pg_index = "kind_type_pkey", pg_indexes = "kind_type_pkey on (id)"} strategy = full columns: {id => @kt::@id({type = INTEGER}), kind => @kt::@kind({type = VARCHAR})}
    %5 = dbq.scan  {rows = 2609129.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64, pg_access = "index", pg_index = "company_id_movie_companies", pg_indexes = "company_id_movie_companies on (company_id); company_type_id_movie_companies on (company_type_id); movie_companies_pkey on (id); movie_id_movie_companies on (movie_id)"} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), company_type_id => @mc::@company_type_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER})}
    %6 = dbq.scan  {rows = 14898788.0 : f64, table_identifier = "movie_info", total_rows = 14898788.0 : f64, pg_access = "index", pg_index = "movie_id_movie_info", pg_indexes = "info_type_id_movie_info on (info_type_id); movie_id_movie_info on (movie_id); movie_info_pkey on (id)"} strategy = full columns: {info => @mi::@info({type = VARCHAR}), info_type_id => @mi::@info_type_id({type = INTEGER}), movie_id => @mi::@movie_id({type = INTEGER})}
    %7 = dbq.scan  {rows = 1380035.0 : f64, table_identifier = "movie_info_idx", total_rows = 1380035.0 : f64, pg_access = "index", pg_index = "movie_id_movie_info_idx", pg_indexes = "info_type_id_movie_info_idx on (info_type_id); movie_id_movie_info_idx on (movie_id); movie_info_idx_pkey on (id)"} strategy = full columns: {info => @miidx::@info({type = VARCHAR}), info_type_id => @miidx::@info_type_id({type = INTEGER}), movie_id => @miidx::@movie_id({type = INTEGER})}
    %8 = dbq.scan  {rows = 2528061.0 : f64, table_identifier = "title", total_rows = 2528061.0 : f64, pg_access = "index", pg_index = "title_pkey", pg_indexes = "kind_id_title on (kind_id); title_pkey on (id)"} strategy = full columns: {id => @t::@id({type = INTEGER}), kind_id => @t::@kind_id({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %9 = dbq.join inner %5, %0  on [@mc::@company_id] = [@cn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 533.0 : f64, pg_method = "nested_loop"}
    %10 = dbq.join inner %1, %9  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 133.0 : f64, pg_method = "nested_loop_materialize"}
    %11 = dbq.join inner %7, %10  on [@miidx::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 366.0 : f64, pg_method = "nested_loop"}
    %12 = dbq.join inner %2, %11  on [@it::@id] = [@miidx::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3.0 : f64, pg_method = "nested_loop_materialize"}
    %13 = dbq.join inner %8, %12  on [@t::@id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3.0 : f64, pg_method = "nested_loop"}
    %14 = dbq.join inner %4, %13  on [@kt::@id] = [@t::@kind_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %15 = dbq.join inner %6, %14  on [@mi::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 15.0 : f64, pg_method = "nested_loop"}
    %16 = dbq.join inner %3, %15  on [@it2::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %17 = dbq.aggregate %16 [] computes : [@out::@release_date({type = VARCHAR}),@out::@rating({type = VARCHAR}),@out::@german_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate min(@mi::@info) : VARCHAR
      duck.aggregate min(@miidx::@info) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %17 [@out::@release_date,@out::@rating,@out::@german_movie] => ["release_date", "rating", "german_movie"] {result_id = 0 : i32, workers = 2}
    return
  }
}
