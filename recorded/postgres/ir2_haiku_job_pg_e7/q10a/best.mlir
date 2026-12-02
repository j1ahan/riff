module {
  dbq.table @cast_info {columns = {movie_id = INTEGER, note = VARCHAR, person_role_id = INTEGER, role_id = INTEGER}}
  dbq.table @char_name {columns = {id = INTEGER, name = VARCHAR}}
  dbq.table @company_name {columns = {country_code = VARCHAR, id = INTEGER}}
  dbq.table @company_type {columns = {id = INTEGER}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, company_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @role_type {columns = {id = INTEGER, role = VARCHAR}}
  dbq.table @title {columns = {id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %2 = dbq.scan  {pushdown = ["country_code = '[ru]'"], rows = 1394.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER})}
    %4 = dbq.scan  {rows = 2609129.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), company_type_id => @mc::@company_type_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER})}
    %7 = dbq.join inner %2, %4  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 15477.0 : f64}
    %3 = dbq.scan  {rows = 4.0 : f64, table_identifier = "company_type", total_rows = 4.0 : f64} strategy = full columns: {id => @ct::@id({type = INTEGER})}
    %14 = dbq.join inner %7, %3  on [@mc::@company_type_id] = [@ct::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %6 = dbq.scan  {pushdown = ["production_year > 2005"], rows = 1015881.0 : f64, table_identifier = "title", total_rows = 2528061.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %15 = dbq.join inner %14, %6  on [@mc::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %1 = dbq.scan  {pushdown = ["(note LIKE '%(voice)%') AND (note LIKE '%(uncredited)%')"], rows = 19019.0 : f64, table_identifier = "cast_info", total_rows = 36208200.0 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), note => @ci::@note({type = VARCHAR}), person_role_id => @ci::@person_role_id({type = INTEGER}), role_id => @ci::@role_id({type = INTEGER})}
    %16 = dbq.join inner %15, %1  on [@t::@id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %5 = dbq.scan  {pushdown = ["role = 'actor'"], rows = 1.0 : f64, table_identifier = "role_type", total_rows = 12.0 : f64} strategy = full columns: {id => @rt::@id({type = INTEGER}), role => @rt::@role({type = VARCHAR})}
    %17 = dbq.join inner %16, %5  on [@ci::@role_id] = [@rt::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %0 = dbq.scan  {rows = 3140350.0 : f64, table_identifier = "char_name", total_rows = 3140350.0 : f64} strategy = full columns: {id => @chn::@id({type = INTEGER}), name => @chn::@name({type = VARCHAR})}
    %18 = dbq.join inner %17, %0  on [@ci::@person_role_id] = [@chn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %13 = dbq.aggregate %18 [] computes : [@out::@uncredited_voiced_character({type = VARCHAR}),@out::@russian_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate min(@chn::@name) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %13 [@out::@uncredited_voiced_character,@out::@russian_movie] => ["uncredited_voiced_character", "russian_movie"] {result_id = 0 : i32, workers = 2}
    return
  }
}
