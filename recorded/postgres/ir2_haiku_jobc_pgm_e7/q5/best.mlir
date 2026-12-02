module {
  dbq.table @aka_title {columns = {imdb_index = VARCHAR}}
  dbq.table @cast_info {columns = {movie_id = INTEGER, nr_order = INTEGER}}
  dbq.table @comp_cast_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @company_name {columns = {country_code = VARCHAR, id = INTEGER, name = VARCHAR}}
  dbq.table @company_type {columns = {id = INTEGER}}
  dbq.table @complete_cast {columns = {movie_id = INTEGER, status_id = INTEGER, subject_id = INTEGER}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @keyword {columns = {id = INTEGER, keyword = VARCHAR}}
  dbq.table @kind_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, company_type_id = INTEGER, movie_id = INTEGER, note = VARCHAR}}
  dbq.table @movie_info {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_info_idx {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @title {columns = {id = INTEGER, imdb_index = VARCHAR, kind_id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %9 = dbq.scan  {pushdown = ["keyword = ANY ('{murder,murder-in-title,blood,violence}')"], rows = 4.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64, pg_access = "seq", pg_indexes = "keyword_pkey on (id)"} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %14 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64, pg_access = "bitmap", pg_index = "keyword_id_movie_keyword", pg_indexes = "keyword_id_movie_keyword on (keyword_id); movie_id_movie_keyword on (movie_id); movie_keyword_pkey on (id)"} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %32 = dbq.join inner %9, %14  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %13 = dbq.scan  {pushdown = ["info >= '6.5'"], rows = 316002.0 : f64, table_identifier = "movie_info_idx", total_rows = 1380035.0 : f64, pg_access = "index", pg_index = "movie_id_movie_info_idx", pg_indexes = "info_type_id_movie_info_idx on (info_type_id); movie_id_movie_info_idx on (movie_id); movie_info_idx_pkey on (id)"} strategy = full columns: {info => @mi_idx::@info({type = VARCHAR}), info_type_id => @mi_idx::@info_type_id({type = INTEGER}), movie_id => @mi_idx::@movie_id({type = INTEGER})}
    %33 = dbq.join inner %32, %13  on [@mk::@movie_id] = [@mi_idx::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8]}
    %8 = dbq.scan  {pushdown = ["info = 'rating'"], rows = 1.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64, pg_access = "seq", pg_indexes = "info_type_pkey on (id)"} strategy = full columns: {id => @it2::@id({type = INTEGER}), info => @it2::@info({type = VARCHAR})}
    %18 = dbq.join inner %33, %8  on [@mi_idx::@info_type_id] = [@it2::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %12 = dbq.scan  {pushdown = ["info = ANY ('{Sweden,Germany,Swedish}')"], rows = 50431.0 : f64, table_identifier = "movie_info", total_rows = 14898788.0 : f64, pg_access = "index", pg_index = "movie_id_movie_info", pg_indexes = "info_type_id_movie_info on (info_type_id); movie_id_movie_info on (movie_id); movie_info_pkey on (id)"} strategy = full columns: {info => @mi::@info({type = VARCHAR}), info_type_id => @mi::@info_type_id({type = INTEGER}), movie_id => @mi::@movie_id({type = INTEGER})}
    %34 = dbq.join inner %18, %12  on [@mi_idx::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8]}
    %7 = dbq.scan  {pushdown = ["info = 'countries'"], rows = 1.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64, pg_access = "index", pg_index = "info_type_pkey", pg_indexes = "info_type_pkey on (id)"} strategy = full columns: {id => @it1::@id({type = INTEGER}), info => @it1::@info({type = VARCHAR})}
    %35 = dbq.join inner %34, %7  on [@mi::@info_type_id] = [@it1::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8]}
    %11 = dbq.scan  {pushdown = ["(note NOT LIKE '%(USA)%') AND (note LIKE '%(200%)%')"], rows = 149204.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64, pg_access = "index", pg_index = "movie_id_movie_companies", pg_indexes = "company_id_movie_companies on (company_id); company_type_id_movie_companies on (company_type_id); movie_companies_pkey on (id); movie_id_movie_companies on (movie_id)"} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), company_type_id => @mc::@company_type_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER}), note => @mc::@note({type = VARCHAR})}
    %36 = dbq.join inner %35, %11  on [@mi_idx::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8]}
    %5 = dbq.scan  {pushdown = ["country_code <> '[us]'"], rows = 126287.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64, pg_access = "index", pg_index = "company_name_pkey", pg_indexes = "company_name_pkey on (id)"} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER}), name => @cn::@name({type = VARCHAR})}
    %37 = dbq.join inner %36, %5  on [@mc::@company_id] = [@cn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8]}
    %6 = dbq.scan  {rows = 4.0 : f64, table_identifier = "company_type", total_rows = 4.0 : f64, pg_access = "index_only", pg_index = "company_type_pkey", pg_indexes = "company_type_pkey on (id)"} strategy = full columns: {id => @ct::@id({type = INTEGER})}
    %38 = dbq.join inner %37, %6  on [@mc::@company_type_id] = [@ct::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8]}
    %1 = dbq.scan  {rows = 135086.0 : f64, table_identifier = "complete_cast", total_rows = 135086.0 : f64, pg_access = "index", pg_index = "movie_id_complete_cast", pg_indexes = "complete_cast_pkey on (id); movie_id_complete_cast on (movie_id)"} strategy = full columns: {movie_id => @cc::@movie_id({type = INTEGER}), status_id => @cc::@status_id({type = INTEGER}), subject_id => @cc::@subject_id({type = INTEGER})}
    %39 = dbq.join inner %38, %1  on [@mi_idx::@movie_id] = [@cc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8]}
    %4 = dbq.scan  {rows = 36208200.0 : f64, table_identifier = "cast_info", total_rows = 36208200.0 : f64, pg_access = "index", pg_index = "movie_id_cast_info", pg_indexes = "cast_info_pkey on (id); movie_id_cast_info on (movie_id); person_id_cast_info on (person_id); person_role_id_cast_info on (person_role_id); role_id_cast_info on (role_id)"} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), nr_order => @ci::@nr_order({type = INTEGER})}
    %40 = dbq.join inner %39, %4  on [@cc::@movie_id,@cc::@status_id] = [@ci::@movie_id,@ci::@nr_order] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "nested_loop", nulls_equal = [0 : i8, 0 : i8]}
    %2 = dbq.scan  {pushdown = ["kind = 'crew'"], rows = 1.0 : f64, table_identifier = "comp_cast_type", total_rows = 4.0 : f64, pg_access = "index", pg_index = "comp_cast_type_pkey", pg_indexes = "comp_cast_type_pkey on (id)"} strategy = full columns: {id => @cct1::@id({type = INTEGER}), kind => @cct1::@kind({type = VARCHAR})}
    %41 = dbq.join inner %40, %2  on [@cc::@subject_id] = [@cct1::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8]}
    %3 = dbq.scan  {pushdown = ["kind <> 'complete+verified'"], rows = 3.0 : f64, table_identifier = "comp_cast_type", total_rows = 4.0 : f64, pg_access = "index", pg_index = "comp_cast_type_pkey", pg_indexes = "comp_cast_type_pkey on (id)"} strategy = full columns: {id => @cct2::@id({type = INTEGER}), kind => @cct2::@kind({type = VARCHAR})}
    %42 = dbq.join inner %41, %3  on [@cc::@status_id] = [@cct2::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8]}
    %15 = dbq.scan  {pushdown = ["production_year > 2005"], rows = 1015881.0 : f64, table_identifier = "title", total_rows = 2528061.0 : f64, pg_access = "index", pg_index = "title_pkey", pg_indexes = "kind_id_title on (kind_id); title_pkey on (id)"} strategy = full columns: {id => @t::@id({type = INTEGER}), imdb_index => @t::@imdb_index({type = VARCHAR}), kind_id => @t::@kind_id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %43 = dbq.join inner %42, %15  on [@mi_idx::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "nested_loop", nulls_equal = [0 : i8]}
    %10 = dbq.scan  {pushdown = ["kind = ANY ('{movie,episode}')"], rows = 2.0 : f64, table_identifier = "kind_type", total_rows = 7.0 : f64, pg_access = "index", pg_index = "kind_type_pkey", pg_indexes = "kind_type_pkey on (id)"} strategy = full columns: {id => @kt::@id({type = INTEGER}), kind => @kt::@kind({type = VARCHAR})}
    %44 = dbq.join inner %43, %10  on [@t::@kind_id] = [@kt::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8]}
    %0 = dbq.scan  {rows = 361472.0 : f64, table_identifier = "aka_title", total_rows = 361472.0 : f64, pg_access = "seq", pg_indexes = "aka_title_pkey on (id); kind_id_aka_title on (kind_id); movie_id_aka_title on (movie_id)"} strategy = full columns: {imdb_index => @at_::@imdb_index({type = VARCHAR})}
    %45 = dbq.join inner %44, %0  on [@t::@imdb_index] = [@at_::@imdb_index] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "hash", nulls_equal = [0 : i8]}
    %31 = dbq.aggregate %45 [] computes : [@out::@movie_company({type = VARCHAR}),@out::@rating({type = VARCHAR}),@out::@complete_euro_dark_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate min(@cn::@name) : VARCHAR
      duck.aggregate min(@mi_idx::@info) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %31 [@out::@movie_company,@out::@rating,@out::@complete_euro_dark_movie] => ["movie_company", "rating", "complete_euro_dark_movie"] {result_id = 0 : i32, workers = 2}
    return
  }
}
