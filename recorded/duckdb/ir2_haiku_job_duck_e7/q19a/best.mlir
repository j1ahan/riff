module {
  dbq.table @aka_name {columns = {person_id = INTEGER}}
  dbq.table @cast_info {columns = {movie_id = INTEGER, note = VARCHAR, person_id = INTEGER, person_role_id = INTEGER, role_id = INTEGER}}
  dbq.table @char_name {columns = {id = INTEGER}}
  dbq.table @company_name {columns = {country_code = VARCHAR, id = INTEGER}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, movie_id = INTEGER, note = VARCHAR}}
  dbq.table @movie_info {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @name {columns = {gender = VARCHAR, id = INTEGER, name = VARCHAR}}
  dbq.table @role_type {columns = {id = INTEGER, role = VARCHAR}}
  dbq.table @title {columns = {id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {rows = 901343.0 : f64, table_identifier = "aka_name", total_rows = 901343.0 : f64} strategy = full columns: {person_id => @an::@person_id({type = INTEGER})}
    %1 = dbq.scan  {rows = 3140339.0 : f64, table_identifier = "char_name", total_rows = 3140339.0 : f64} strategy = full columns: {id => @chn::@id({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["note IN ('(voice)', '(voice: Japanese version)', '(voice) (uncredited)', '(voice: English version)')"], rows = 7248868.0 : f64, table_identifier = "cast_info", total_rows = 36244344.0 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), note => @ci::@note({type = VARCHAR}), person_id => @ci::@person_id({type = INTEGER}), person_role_id => @ci::@person_role_id({type = INTEGER}), role_id => @ci::@role_id({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["country_code = '[us]'"], rows = 1391.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["info = 'release dates'"], rows = 2.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it::@id({type = INTEGER}), info => @it::@info({type = VARCHAR})}
    %5 = dbq.scan  {pushdown = ["(note IS NOT NULL) AND ((note LIKE '%(USA)%') OR (note LIKE '%(worldwide)%'))"], rows = 521825.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER}), note => @mc::@note({type = VARCHAR})}
    %6 = dbq.scan  {pushdown = ["(info IS NOT NULL) AND ((info LIKE 'Japan:%200%') OR (info LIKE 'USA:%200%'))"], rows = 2967144.0 : f64, table_identifier = "movie_info", total_rows = 14835720.0 : f64} strategy = full columns: {info => @mi::@info({type = VARCHAR}), info_type_id => @mi::@info_type_id({type = INTEGER}), movie_id => @mi::@movie_id({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["(gender = 'f') AND (name LIKE '%Ang%')"], rows = 2083746.0 : f64, table_identifier = "name", total_rows = 4167491.0 : f64} strategy = full columns: {gender => @n::@gender({type = VARCHAR}), id => @n::@id({type = INTEGER}), name => @n::@name({type = VARCHAR})}
    %8 = dbq.scan  {pushdown = ["role = 'actress'"], rows = 1.0 : f64, table_identifier = "role_type", total_rows = 12.0 : f64} strategy = full columns: {id => @rt::@id({type = INTEGER}), role => @rt::@role({type = VARCHAR})}
    %9 = dbq.scan  {pushdown = ["(production_year >= CAST(2005 AS INTEGER)) AND (production_year <= CAST(2009 AS INTEGER))"], rows = 505662.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %10 = dbq.join inner %3, %5  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3113.0 : f64}
    %11 = dbq.join inner %10, %9  on [@mc::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 724.0 : f64}
    %12 = dbq.join inner %11, %6  on [@t::@id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 988.0 : f64}
    %13 = dbq.join inner %4, %12  on [@it::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 17.0 : f64}
    %14 = dbq.join inner %13, %2  on [@mi::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 58.0 : f64}
    %15 = dbq.join inner %8, %14  on [@rt::@id] = [@ci::@role_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4.0 : f64}
    %16 = dbq.join inner %15, %0  on [@ci::@person_id] = [@an::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %17 = dbq.join inner %16, %7  on [@an::@person_id] = [@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %18 = dbq.join inner %17, %1  on [@ci::@person_role_id] = [@chn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %19 = dbq.aggregate %18 [] computes : [@out::@voicing_actress({type = VARCHAR}),@out::@voiced_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection voicing_actress : VARCHAR
      duck.projection voiced_movie : VARCHAR
      duck.aggregate min(@n::@name) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %19 [@out::@voicing_actress,@out::@voiced_movie] => ["voicing_actress", "voiced_movie"] {result_id = 0 : i32, workers = 12}
    return
  }
}
