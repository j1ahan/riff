module {
  dbq.table @company_name {columns = {country_code = VARCHAR, id = INTEGER, name = VARCHAR, name_pcode_nf = VARCHAR, name_pcode_sf = VARCHAR}}
  dbq.table @company_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @keyword {columns = {id = INTEGER, keyword = VARCHAR}}
  dbq.table @link_type {columns = {id = INTEGER, link = VARCHAR}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, company_type_id = INTEGER, movie_id = INTEGER, note = VARCHAR}}
  dbq.table @movie_info {columns = {info = VARCHAR, movie_id = INTEGER}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_link {columns = {link_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @title {columns = {id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %2 = dbq.scan  {pushdown = ["keyword = 'sequel'"], rows = 1.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64, pg_access = "seq", pg_indexes = "keyword_pkey on (id)"} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %6 = dbq.scan  {access_index = "keyword_id_movie_keyword", access = "index", rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64, pg_access = "bitmap", pg_index = "keyword_id_movie_keyword", pg_indexes = "keyword_id_movie_keyword on (keyword_id); movie_id_movie_keyword on (movie_id); movie_keyword_pkey on (id)"} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %18 = dbq.join inner %2, %6  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "nested_loop", nulls_equal = [0 : i8]}
    %7 = dbq.scan  {access_index = "movie_id_movie_link", access = "index", rows = 29997.0 : f64, table_identifier = "movie_link", total_rows = 29997.0 : f64, pg_access = "index", pg_index = "movie_id_movie_link", pg_indexes = "link_type_id_movie_link on (link_type_id); linked_movie_id_movie_link on (linked_movie_id); movie_id_movie_link on (movie_id); movie_link_pkey on (id)"} strategy = full columns: {link_type_id => @ml::@link_type_id({type = INTEGER}), movie_id => @ml::@movie_id({type = INTEGER})}
    %19 = dbq.join inner %18, %7  on [@mk::@movie_id] = [@ml::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "nested_loop", nulls_equal = [0 : i8]}
    %3 = dbq.scan  {pushdown = ["link LIKE '%follow%'"], rows = 1.0 : f64, table_identifier = "link_type", total_rows = 18.0 : f64, pg_access = "seq", pg_indexes = "link_type_pkey on (id)"} strategy = full columns: {id => @lt::@id({type = INTEGER}), link => @lt::@link({type = VARCHAR})}
    %11 = dbq.join inner %19, %3  on [@ml::@link_type_id] = [@lt::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "nested_loop", nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %4 = dbq.scan  {access_index = "movie_id_movie_companies", access = "index", pushdown = ["note IS NULL"], rows = 1275777.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64, pg_access = "index", pg_index = "movie_id_movie_companies", pg_indexes = "company_id_movie_companies on (company_id); company_type_id_movie_companies on (company_type_id); movie_companies_pkey on (id); movie_id_movie_companies on (movie_id)"} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), company_type_id => @mc::@company_type_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER}), note => @mc::@note({type = VARCHAR})}
    %20 = dbq.join inner %11, %4  on [@ml::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "nested_loop", nulls_equal = [0 : i8]}
    %0 = dbq.scan  {access_index = "company_name_pkey", access = "index", pushdown = ["(country_code <> '[pl]') AND (name_pcode_sf = name_pcode_nf) AND ((name LIKE '%Film%') OR (name LIKE '%Warner%'))"], rows = 244.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64, pg_access = "index", pg_index = "company_name_pkey", pg_indexes = "company_name_pkey on (id)"} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER}), name => @cn::@name({type = VARCHAR}), name_pcode_nf => @cn::@name_pcode_nf({type = VARCHAR}), name_pcode_sf => @cn::@name_pcode_sf({type = VARCHAR})}
    %21 = dbq.join inner %20, %0  on [@mc::@company_id] = [@cn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "nested_loop", nulls_equal = [0 : i8]}
    %1 = dbq.scan  {pushdown = ["kind = 'production companies'"], rows = 1.0 : f64, table_identifier = "company_type", total_rows = 4.0 : f64, pg_access = "seq", pg_indexes = "company_type_pkey on (id)"} strategy = full columns: {id => @ct::@id({type = INTEGER}), kind => @ct::@kind({type = VARCHAR})}
    %22 = dbq.join inner %21, %1  on [@mc::@company_type_id] = [@ct::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "nested_loop", nulls_equal = [0 : i8]}
    %5 = dbq.scan  {access_index = "movie_id_movie_info", access = "index", pushdown = ["info = ANY ('{Sweden,Norway,Germany,Denmark,Swedish,Denish,Norwegian,German}')"], rows = 148472.0 : f64, table_identifier = "movie_info", total_rows = 14842650.0 : f64, pg_access = "index", pg_index = "movie_id_movie_info", pg_indexes = "info_type_id_movie_info on (info_type_id); movie_id_movie_info on (movie_id); movie_info_pkey on (id)"} strategy = full columns: {info => @mi::@info({type = VARCHAR}), movie_id => @mi::@movie_id({type = INTEGER})}
    %23 = dbq.join inner %22, %5  on [@ml::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "nested_loop", nulls_equal = [0 : i8]}
    %8 = dbq.scan  {access_index = "title_pkey", access = "index", pushdown = ["(production_year >= 1950) AND (production_year <= 2000)"], rows = 918933.0 : f64, table_identifier = "title", total_rows = 2528685.0 : f64, pg_access = "index", pg_index = "title_pkey", pg_indexes = "kind_id_title on (kind_id); title_pkey on (id)"} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %24 = dbq.join inner %23, %8  on [@ml::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "nested_loop", nulls_equal = [0 : i8]}
    %17 = dbq.aggregate %24 [] computes : [@out::@company_name({type = VARCHAR}),@out::@link_type({type = VARCHAR}),@out::@western_follow_up({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate min(@cn::@name) : VARCHAR
      duck.aggregate min(@lt::@link) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %17 [@out::@company_name,@out::@link_type,@out::@western_follow_up] => ["company_name", "link_type", "western_follow_up"] {result_id = 0 : i32, workers = 2}
    return
  }
}
