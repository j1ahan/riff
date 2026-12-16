module {
  dbq.table @aka_name {columns = {name = VARCHAR, person_id = INTEGER}}
  dbq.table @cast_info {columns = {movie_id = INTEGER, note = VARCHAR, person_id = INTEGER, person_role_id = INTEGER, role_id = INTEGER}}
  dbq.table @char_name {columns = {id = INTEGER, name = VARCHAR}}
  dbq.table @company_name {columns = {country_code = VARCHAR, id = INTEGER}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, movie_id = INTEGER}}
  dbq.table @name {columns = {gender = VARCHAR, id = INTEGER, name = VARCHAR}}
  dbq.table @role_type {columns = {id = INTEGER, role = VARCHAR}}
  dbq.table @title {columns = {id = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {rows = 901343.0 : f64, table_identifier = "aka_name", total_rows = 901343.0 : f64} strategy = full columns: {name => @an::@name({type = VARCHAR}), person_id => @an::@person_id({type = INTEGER})}
    %1 = dbq.scan  {rows = 3140339.0 : f64, table_identifier = "char_name", total_rows = 3140339.0 : f64} strategy = full columns: {id => @chn::@id({type = INTEGER}), name => @chn::@name({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["note IN ([Utf8('(voice)'), Utf8('(voice: Japanese version)'), Utf8('(voice) (uncredited)'), Utf8('(voice: English version)')])"], rows = 7248869.0 : f64, table_identifier = "cast_info", total_rows = 36244344.0 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), note => @ci::@note({type = VARCHAR}), person_id => @ci::@person_id({type = INTEGER}), person_role_id => @ci::@person_role_id({type = INTEGER}), role_id => @ci::@role_id({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["country_code = Utf8('[us]')"], rows = 47000.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER})}
    %4 = dbq.scan  {rows = 2609129.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(gender = Utf8('f')) AND (name LIKE Utf8('%An%'))"], rows = 833499.0 : f64, table_identifier = "name", total_rows = 4167491.0 : f64} strategy = full columns: {gender => @n::@gender({type = VARCHAR}), id => @n::@id({type = INTEGER}), name => @n::@name({type = VARCHAR})}
    %6 = dbq.scan  {pushdown = ["role = Utf8('actress')"], rows = 3.0 : f64, table_identifier = "role_type", total_rows = 12.0 : f64} strategy = full columns: {id => @rt::@id({type = INTEGER}), role => @rt::@role({type = VARCHAR})}
    %7 = dbq.scan  {rows = 2528312.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %8 = dbq.join inner %0, %2  on [@an::@person_id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1608526.0 : f64}
    %9 = dbq.join inner %8, %1  on [@ci::@person_role_id] = [@chn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1608526.0 : f64}
    %10 = dbq.join inner %9, %4  on [@ci::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1661629.0 : f64}
    %11 = dbq.join inner %3, %10  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 332330.0 : f64}
    %12 = dbq.join inner %11, %5  on [@ci::@person_id,@an::@person_id] = [@n::@id,@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 332330.0 : f64}
    %13 = dbq.join inner %6, %12  on [@rt::@id] = [@ci::@role_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 90635.0 : f64}
    %14 = dbq.join inner %13, %7  on [@ci::@movie_id,@mc::@movie_id] = [@t::@id,@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 90635.0 : f64}
    %15 = dbq.aggregate %14 [] computes : [@out::@alternative_name({type = VARCHAR}),@out::@voiced_character_name({type = VARCHAR}),@out::@voicing_actress({type = VARCHAR}),@out::@american_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection min(an.name) AS alternative_name : VARCHAR
      duck.projection min(chn.name) AS voiced_character_name : VARCHAR
      duck.projection min(n.name) AS voicing_actress : VARCHAR
      duck.projection min(t.title) AS american_movie : VARCHAR
      duck.aggregate min(@an::@name) : VARCHAR
      duck.aggregate min(@chn::@name) : VARCHAR
      duck.aggregate min(@n::@name) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      duck.projection @an::@name : VARCHAR
      duck.projection @chn::@name : VARCHAR
      duck.projection @n::@name : VARCHAR
      duck.projection @t::@title : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %15 [@out::@alternative_name,@out::@voiced_character_name,@out::@voicing_actress,@out::@american_movie] => ["alternative_name", "voiced_character_name", "voicing_actress", "american_movie"] {result_id = 0 : i32, workers = 8}
    return
  }
}
