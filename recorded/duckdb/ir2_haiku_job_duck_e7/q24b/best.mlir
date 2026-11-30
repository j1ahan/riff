module {
  dbq.table @aka_name {columns = {person_id = INTEGER}}
  dbq.table @cast_info {columns = {movie_id = INTEGER, note = VARCHAR, person_id = INTEGER, person_role_id = INTEGER, role_id = INTEGER}}
  dbq.table @char_name {columns = {id = INTEGER, name = VARCHAR}}
  dbq.table @company_name {columns = {country_code = VARCHAR, id = INTEGER, name = VARCHAR}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @keyword {columns = {id = INTEGER, keyword = VARCHAR}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_info {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @name {columns = {gender = VARCHAR, id = INTEGER, name = VARCHAR}}
  dbq.table @role_type {columns = {id = INTEGER, role = VARCHAR}}
  dbq.table @title {columns = {id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {rows = 901343.0 : f64, table_identifier = "aka_name", total_rows = 901343.0 : f64} strategy = full columns: {person_id => @an::@person_id({type = INTEGER})}
    %1 = dbq.scan  {rows = 3140339.0 : f64, table_identifier = "char_name", total_rows = 3140339.0 : f64} strategy = full columns: {id => @chn::@id({type = INTEGER}), name => @chn::@name({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["note IN ('(voice)', '(voice: Japanese version)', '(voice) (uncredited)', '(voice: English version)')"], rows = 7248868.0 : f64, table_identifier = "cast_info", total_rows = 36244344.0 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), note => @ci::@note({type = VARCHAR}), person_id => @ci::@person_id({type = INTEGER}), person_role_id => @ci::@person_role_id({type = INTEGER}), role_id => @ci::@role_id({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(country_code = '[us]') AND (name = 'DreamWorks Animation')"], rows = 2.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER}), name => @cn::@name({type = VARCHAR})}
    %4 = dbq.scan  {pushdown = ["info = 'release dates'"], rows = 2.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it::@id({type = INTEGER}), info => @it::@info({type = VARCHAR})}
    %5 = dbq.scan  {pushdown = ["keyword IN ('hero', 'martial-arts', 'hand-to-hand-combat', 'computer-animated-movie')"], rows = 26834.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %6 = dbq.scan  {rows = 2609129.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["(info IS NOT NULL) AND ((info LIKE 'Japan:%201%') OR (info LIKE 'USA:%201%'))"], rows = 2967144.0 : f64, table_identifier = "movie_info", total_rows = 14835720.0 : f64} strategy = full columns: {info => @mi::@info({type = VARCHAR}), info_type_id => @mi::@info_type_id({type = INTEGER}), movie_id => @mi::@movie_id({type = INTEGER})}
    %8 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %9 = dbq.scan  {pushdown = ["(gender = 'f') AND (name LIKE '%An%')"], rows = 2083746.0 : f64, table_identifier = "name", total_rows = 4167491.0 : f64} strategy = full columns: {gender => @n::@gender({type = VARCHAR}), id => @n::@id({type = INTEGER}), name => @n::@name({type = VARCHAR})}
    %10 = dbq.scan  {pushdown = ["role = 'actress'"], rows = 1.0 : f64, table_identifier = "role_type", total_rows = 12.0 : f64} strategy = full columns: {id => @rt::@id({type = INTEGER}), role => @rt::@role({type = VARCHAR})}
    %11 = dbq.scan  {pushdown = ["(production_year > CAST(2010 AS INTEGER)) AND (title LIKE 'Kung Fu Panda%')"], rows = 505662.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %12 = dbq.join inner %3, %6  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 22.0 : f64}
    %13 = dbq.join inner %12, %11  on [@mc::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5.0 : f64}
    %14 = dbq.join inner %13, %7  on [@t::@id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7.0 : f64}
    %15 = dbq.join inner %4, %14  on [@it::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %16 = dbq.join inner %15, %8  on [@mi::@movie_id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %17 = dbq.join inner %16, %5  on [@mk::@keyword_id] = [@k::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %18 = dbq.join inner %17, %2  on [@mk::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %19 = dbq.join inner %10, %18  on [@rt::@id] = [@ci::@role_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %20 = dbq.join inner %19, %0  on [@ci::@person_id] = [@an::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %21 = dbq.join inner %20, %9  on [@an::@person_id] = [@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %22 = dbq.join inner %21, %1  on [@ci::@person_role_id] = [@chn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %23 = dbq.aggregate %22 [] computes : [@out::@voiced_char_name({type = VARCHAR}),@out::@voicing_actress_name({type = VARCHAR}),@out::@kung_fu_panda({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection voiced_char_name : VARCHAR
      duck.projection voicing_actress_name : VARCHAR
      duck.projection kung_fu_panda : VARCHAR
      duck.aggregate min(@chn::@name) : VARCHAR
      duck.aggregate min(@n::@name) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %23 [@out::@voiced_char_name,@out::@voicing_actress_name,@out::@kung_fu_panda] => ["voiced_char_name", "voicing_actress_name", "kung_fu_panda"] {result_id = 0 : i32, workers = 12}
    return
  }
}
