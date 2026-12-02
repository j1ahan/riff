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
    %0 = dbq.scan  {pushdown = ["(country_code != '[pl]') AND ((name LIKE '%Film%') OR (name LIKE '%Warner%')) AND (name_pcode_nf = name_pcode_sf)"], rows = 9399.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER}), name => @cn::@name({type = VARCHAR}), name_pcode_nf => @cn::@name_pcode_nf({type = VARCHAR}), name_pcode_sf => @cn::@name_pcode_sf({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["kind = 'production companies'"], rows = 1.0 : f64, table_identifier = "company_type", total_rows = 4.0 : f64} strategy = full columns: {id => @ct::@id({type = INTEGER}), kind => @ct::@kind({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["keyword = 'sequel'"], rows = 2.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["link LIKE '%follow%'"], rows = 3.0 : f64, table_identifier = "link_type", total_rows = 18.0 : f64} strategy = full columns: {id => @lt::@id({type = INTEGER}), link => @lt::@link({type = VARCHAR})}
    %4 = dbq.scan  {pushdown = ["note IS NULL"], rows = 521825.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), company_type_id => @mc::@company_type_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER}), note => @mc::@note({type = VARCHAR})}
    %5 = dbq.scan  {pushdown = ["info IN ('Sweden', 'Norway', 'Germany', 'Denmark', 'Swedish', 'Denish', 'Norwegian', 'German')"], rows = 2967144.0 : f64, table_identifier = "movie_info", total_rows = 14835720.0 : f64} strategy = full columns: {info => @mi::@info({type = VARCHAR}), movie_id => @mi::@movie_id({type = INTEGER})}
    %6 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %7 = dbq.scan  {rows = 29997.0 : f64, table_identifier = "movie_link", total_rows = 29997.0 : f64} strategy = full columns: {link_type_id => @ml::@link_type_id({type = INTEGER}), movie_id => @ml::@movie_id({type = INTEGER})}
    %8 = dbq.scan  {pushdown = ["(production_year >= CAST(1950 AS INTEGER)) AND (production_year <= CAST(2000 AS INTEGER))"], rows = 505662.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %9 = dbq.join inner %2, %6  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 67.0 : f64}
    %10 = dbq.join inner %9, %7  on [@mk::@movie_id] = [@ml::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %11 = dbq.join inner %10, %3  on [@ml::@link_type_id] = [@lt::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %12 = dbq.join inner %11, %4  on [@mk::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %13 = dbq.join inner %12, %0  on [@mc::@company_id] = [@cn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %14 = dbq.join inner %13, %8  on [@mk::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %15 = dbq.join inner %1, %14  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %16 = dbq.join inner %15, %5  on [@mk::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %17 = dbq.aggregate %16 [] computes : [@out::@company_name({type = VARCHAR}),@out::@link_type({type = VARCHAR}),@out::@western_follow_up({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection company_name : VARCHAR
      duck.projection link_type : VARCHAR
      duck.projection western_follow_up : VARCHAR
      duck.aggregate min(@cn::@name) : VARCHAR
      duck.aggregate min(@lt::@link) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %17 [@out::@company_name,@out::@link_type,@out::@western_follow_up] => ["company_name", "link_type", "western_follow_up"] {result_id = 0 : i32, workers = 12}
    return
  }
}
