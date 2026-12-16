module {
  dbq.table @company_name {columns = {country_code = VARCHAR, id = INTEGER, name = VARCHAR}}
  dbq.table @company_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @keyword {columns = {id = INTEGER, keyword = VARCHAR}}
  dbq.table @link_type {columns = {id = INTEGER}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, company_type_id = INTEGER, movie_id = INTEGER, note = VARCHAR}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_link {columns = {link_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @title {columns = {id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(country_code <> '[pl]') AND ((name LIKE '20th Century Fox%') OR (name LIKE 'Twentieth Century Fox%'))"], rows = 42.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64, pg_access = "index", pg_index = "company_name_pkey", pg_indexes = "company_name_pkey on (id)"} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER}), name => @cn::@name({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["(kind IS NOT NULL) AND (kind <> 'production companies')"], rows = 3.0 : f64, table_identifier = "company_type", total_rows = 4.0 : f64, pg_access = "index", pg_index = "company_type_pkey", pg_indexes = "company_type_pkey on (id)"} strategy = full columns: {id => @ct::@id({type = INTEGER}), kind => @ct::@kind({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["keyword = ANY ('{sequel,revenge,based-on-novel}')"], rows = 3.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64, pg_access = "index", pg_index = "keyword_pkey", pg_indexes = "keyword_pkey on (id)"} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %3 = dbq.scan  {rows = 18.0 : f64, table_identifier = "link_type", total_rows = 18.0 : f64, pg_access = "index_only", pg_index = "link_type_pkey", pg_indexes = "link_type_pkey on (id)"} strategy = full columns: {id => @lt::@id({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["note IS NOT NULL"], rows = 1333352.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64, pg_access = "index", pg_index = "movie_id_movie_companies", pg_indexes = "company_id_movie_companies on (company_id); company_type_id_movie_companies on (company_type_id); movie_companies_pkey on (id); movie_id_movie_companies on (movie_id)"} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), company_type_id => @mc::@company_type_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER}), note => @mc::@note({type = VARCHAR})}
    %5 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64, pg_access = "index", pg_index = "movie_id_movie_keyword", pg_indexes = "keyword_id_movie_keyword on (keyword_id); movie_id_movie_keyword on (movie_id); movie_keyword_pkey on (id)"} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %6 = dbq.scan  {rows = 29997.0 : f64, table_identifier = "movie_link", total_rows = 29997.0 : f64, pg_access = "index", pg_index = "movie_id_movie_link", pg_indexes = "link_type_id_movie_link on (link_type_id); linked_movie_id_movie_link on (linked_movie_id); movie_id_movie_link on (movie_id); movie_link_pkey on (id)"} strategy = full columns: {link_type_id => @ml::@link_type_id({type = INTEGER}), movie_id => @ml::@movie_id({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["production_year > 1950"], rows = 2284664.0 : f64, table_identifier = "title", total_rows = 2528685.0 : f64, pg_access = "index", pg_index = "title_pkey", pg_indexes = "kind_id_title on (kind_id); title_pkey on (id)"} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %8 = dbq.join inner %2, %5  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 101.0 : f64, pg_method = "nested_loop_memoize"}
    %9 = dbq.join inner %6, %8  on [@ml::@movie_id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 30.0 : f64, pg_method = "merge"}
    %10 = dbq.join inner %4, %9  on [@mc::@movie_id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 80.0 : f64, pg_method = "nested_loop"}
    %11 = dbq.join inner %1, %10  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 60.0 : f64, pg_method = "nested_loop_memoize"}
    %12 = dbq.join inner %0, %11  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %13 = dbq.join inner %3, %12  on [@lt::@id] = [@ml::@link_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %14 = dbq.join inner %7, %13  on [@t::@id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %15 = dbq.aggregate %14 [] computes : [@out::@from_company({type = VARCHAR}),@out::@production_note({type = VARCHAR}),@out::@movie_based_on_book({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate min(@cn::@name) : VARCHAR
      duck.aggregate min(@mc::@note) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %15 [@out::@from_company,@out::@production_note,@out::@movie_based_on_book] => ["from_company", "production_note", "movie_based_on_book"] {result_id = 0 : i32, workers = 2}
    return
  }
}
