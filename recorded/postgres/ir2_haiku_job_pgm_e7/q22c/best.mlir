module {
  dbq.table @company_name {columns = {country_code = VARCHAR, id = INTEGER, name = VARCHAR}}
  dbq.table @company_type {columns = {id = INTEGER}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @keyword {columns = {id = INTEGER, keyword = VARCHAR}}
  dbq.table @kind_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, company_type_id = INTEGER, movie_id = INTEGER, note = VARCHAR}}
  dbq.table @movie_info {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_info_idx {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @title {columns = {id = INTEGER, kind_id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %2 = dbq.scan  {pushdown = ["info = 'countries'"], rows = 1.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64, pg_access = "seq", pg_indexes = "info_type_pkey on (id)"} strategy = full columns: {id => @it1::@id({type = INTEGER}), info => @it1::@info({type = VARCHAR})}
    %7 = dbq.scan  {pushdown = ["info = ANY ('{Sweden,Norway,Germany,Denmark,Swedish,Danish,Norwegian,German,USA,American}')"], rows = 713970.0 : f64, table_identifier = "movie_info", total_rows = 14898788.0 : f64, pg_access = "index", pg_index = "movie_id_movie_info", pg_indexes = "info_type_id_movie_info on (info_type_id); movie_id_movie_info on (movie_id); movie_info_pkey on (id)"} strategy = full columns: {info => @mi::@info({type = VARCHAR}), info_type_id => @mi::@info_type_id({type = INTEGER}), movie_id => @mi::@movie_id({type = INTEGER})}
    %1 = dbq.scan  {rows = 4.0 : f64, table_identifier = "company_type", total_rows = 4.0 : f64, pg_access = "seq", pg_indexes = "company_type_pkey on (id)"} strategy = full columns: {id => @ct::@id({type = INTEGER})}
    %0 = dbq.scan  {pushdown = ["country_code <> '[us]'"], rows = 126287.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64, pg_access = "index", pg_index = "company_name_pkey", pg_indexes = "company_name_pkey on (id)"} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER}), name => @cn::@name({type = VARCHAR})}
    %6 = dbq.scan  {pushdown = ["(note NOT LIKE '%(USA)%') AND (note LIKE '%(200%)%')"], rows = 149204.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64, pg_access = "index", pg_index = "movie_id_movie_companies", pg_indexes = "company_id_movie_companies on (company_id); company_type_id_movie_companies on (company_type_id); movie_companies_pkey on (id); movie_id_movie_companies on (movie_id)"} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), company_type_id => @mc::@company_type_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER}), note => @mc::@note({type = VARCHAR})}
    %8 = dbq.scan  {pushdown = ["info < '8.5'"], rows = 1339052.0 : f64, table_identifier = "movie_info_idx", total_rows = 1380035.0 : f64, pg_access = "index", pg_index = "movie_id_movie_info_idx", pg_indexes = "info_type_id_movie_info_idx on (info_type_id); movie_id_movie_info_idx on (movie_id); movie_info_idx_pkey on (id)"} strategy = full columns: {info => @mi_idx::@info({type = VARCHAR}), info_type_id => @mi_idx::@info_type_id({type = INTEGER}), movie_id => @mi_idx::@movie_id({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["kind = ANY ('{movie,episode}')"], rows = 2.0 : f64, table_identifier = "kind_type", total_rows = 7.0 : f64, pg_access = "seq", pg_indexes = "kind_type_pkey on (id)"} strategy = full columns: {id => @kt::@id({type = INTEGER}), kind => @kt::@kind({type = VARCHAR})}
    %10 = dbq.scan  {pushdown = ["production_year > 2005"], rows = 1015881.0 : f64, table_identifier = "title", total_rows = 2528061.0 : f64, pg_access = "index", pg_index = "title_pkey", pg_indexes = "kind_id_title on (kind_id); title_pkey on (id)"} strategy = full columns: {id => @t::@id({type = INTEGER}), kind_id => @t::@kind_id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %9 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64, pg_access = "bitmap", pg_index = "keyword_id_movie_keyword", pg_indexes = "keyword_id_movie_keyword on (keyword_id); movie_id_movie_keyword on (movie_id); movie_keyword_pkey on (id)"} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["keyword = ANY ('{murder,murder-in-title,blood,violence}')"], rows = 4.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64, pg_access = "seq", pg_indexes = "keyword_pkey on (id)"} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %11 = dbq.join inner %9, %4  on [@mk::@keyword_id] = [@k::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 135.0 : f64, pg_method = "nested_loop"}
    %12 = dbq.join inner %10, %11  on [@t::@id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 54.0 : f64, pg_method = "nested_loop"}
    %13 = dbq.join inner %5, %12  on [@kt::@id] = [@t::@kind_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 15.0 : f64, pg_method = "nested_loop_materialize"}
    %14 = dbq.join inner %8, %13  on [@mi_idx::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 45.0 : f64, pg_method = "nested_loop"}
    %3 = dbq.scan  {pushdown = ["info = 'rating'"], rows = 1.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64, pg_access = "seq", pg_indexes = "info_type_pkey on (id)"} strategy = full columns: {id => @it2::@id({type = INTEGER}), info => @it2::@info({type = VARCHAR})}
    %15 = dbq.join inner %14, %3  on [@mi_idx::@info_type_id] = [@it2::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %16 = dbq.join inner %6, %15  on [@mc::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %17 = dbq.join inner %0, %16  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %18 = dbq.join inner %1, %17  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %19 = dbq.join inner %7, %18  on [@mi::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %20 = dbq.join inner %2, %19  on [@it1::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %21 = dbq.aggregate %20 [] computes : [@out::@movie_company({type = VARCHAR}),@out::@rating({type = VARCHAR}),@out::@western_violent_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate min(@cn::@name) : VARCHAR
      duck.aggregate min(@mi_idx::@info) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %21 [@out::@movie_company,@out::@rating,@out::@western_violent_movie] => ["movie_company", "rating", "western_violent_movie"] {result_id = 0 : i32, workers = 2}
    return
  }
}
