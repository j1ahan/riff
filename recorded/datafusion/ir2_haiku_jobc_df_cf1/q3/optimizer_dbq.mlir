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
    %0 = dbq.scan  {pushdown = ["(country_code != Utf8('[pl]')) AND (name LIKE Utf8('%Film%') OR name LIKE Utf8('%Warner%')) AND (name_pcode_sf = name_pcode_nf)"], rows = 47000.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER}), name => @cn::@name({type = VARCHAR}), name_pcode_nf => @cn::@name_pcode_nf({type = VARCHAR}), name_pcode_sf => @cn::@name_pcode_sf({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["kind = Utf8('production companies')"], rows = 1.0 : f64, table_identifier = "company_type", total_rows = 4.0 : f64} strategy = full columns: {id => @ct::@id({type = INTEGER}), kind => @ct::@kind({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["keyword = Utf8('sequel')"], rows = 26834.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["link LIKE Utf8('%follow%')"], rows = 4.0 : f64, table_identifier = "link_type", total_rows = 18.0 : f64} strategy = full columns: {id => @lt::@id({type = INTEGER}), link => @lt::@link({type = VARCHAR})}
    %4 = dbq.scan  {pushdown = ["note IS NULL"], rows = 521826.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), company_type_id => @mc::@company_type_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER}), note => @mc::@note({type = VARCHAR})}
    %5 = dbq.scan  {pushdown = ["info IN ([Utf8('Sweden'), Utf8('Norway'), Utf8('Germany'), Utf8('Denmark'), Utf8('Swedish'), Utf8('Denish'), Utf8('Norwegian'), Utf8('German')])"], rows = 2967144.0 : f64, table_identifier = "movie_info", total_rows = 14835720.0 : f64} strategy = full columns: {info => @mi::@info({type = VARCHAR}), movie_id => @mi::@movie_id({type = INTEGER})}
    %6 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %7 = dbq.scan  {rows = 29997.0 : f64, table_identifier = "movie_link", total_rows = 29997.0 : f64} strategy = full columns: {link_type_id => @ml::@link_type_id({type = INTEGER}), movie_id => @ml::@movie_id({type = INTEGER})}
    %8 = dbq.scan  {pushdown = ["(production_year >= Int32(1950)) AND (production_year <= Int32(2000))"], rows = 921028.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %9 = dbq.join inner %0, %4  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 104366.0 : f64}
    %10 = dbq.join inner %1, %9  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 52183.0 : f64}
    %11 = dbq.join inner %10, %5  on [@mc::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 61285.0 : f64}
    %12 = dbq.join inner %11, %6  on [@mi::@movie_id,@mc::@movie_id] = [@mk::@movie_id,@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 109759.0 : f64}
    %13 = dbq.join inner %2, %12  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 26834.0 : f64}
    %14 = dbq.join inner %13, %7  on [@mk::@movie_id,@mc::@movie_id,@mi::@movie_id] = [@ml::@movie_id,@ml::@movie_id,@ml::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 26834.0 : f64}
    %15 = dbq.join inner %3, %14  on [@lt::@id] = [@ml::@link_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6313.0 : f64}
    %16 = dbq.join inner %15, %8  on [@ml::@movie_id,@mk::@movie_id,@mc::@movie_id,@mi::@movie_id] = [@t::@id,@t::@id,@t::@id,@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8, 0 : i8], rows = 6313.0 : f64}
    %17 = dbq.aggregate %16 [] computes : [@out::@company_name({type = VARCHAR}),@out::@link_type({type = VARCHAR}),@out::@western_follow_up({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection min(cn.name) AS company_name : VARCHAR
      duck.projection min(lt.link) AS link_type : VARCHAR
      duck.projection min(t.title) AS western_follow_up : VARCHAR
      duck.aggregate min(@cn::@name) : VARCHAR
      duck.aggregate min(@lt::@link) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      duck.projection @cn::@name : VARCHAR
      duck.projection @lt::@link : VARCHAR
      duck.projection @t::@title : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %17 [@out::@company_name,@out::@link_type,@out::@western_follow_up] => ["company_name", "link_type", "western_follow_up"] {result_id = 0 : i32, workers = 8}
    return
  }
}
