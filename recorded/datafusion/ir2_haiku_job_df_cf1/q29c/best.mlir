module {
  dbq.table @aka_name {columns = {person_id = INTEGER}}
  dbq.table @cast_info {columns = {movie_id = INTEGER, note = VARCHAR, person_id = INTEGER, person_role_id = INTEGER, role_id = INTEGER}}
  dbq.table @char_name {columns = {id = INTEGER, name = VARCHAR}}
  dbq.table @comp_cast_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @company_name {columns = {country_code = VARCHAR, id = INTEGER}}
  dbq.table @complete_cast {columns = {movie_id = INTEGER, status_id = INTEGER, subject_id = INTEGER}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @keyword {columns = {id = INTEGER, keyword = VARCHAR}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_info {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @name {columns = {gender = VARCHAR, id = INTEGER, name = VARCHAR}}
  dbq.table @person_info {columns = {info_type_id = INTEGER, person_id = INTEGER}}
  dbq.table @role_type {columns = {id = INTEGER, role = VARCHAR}}
  dbq.table @title {columns = {id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %2 = dbq.scan  {pushdown = ["kind = Utf8('cast')"], rows = 1.0 : f64, table_identifier = "comp_cast_type", total_rows = 4.0 : f64} strategy = full columns: {id => @cct1::@id({type = INTEGER}), kind => @cct1::@kind({type = VARCHAR})}
    %1 = dbq.scan  {rows = 135086.0 : f64, table_identifier = "complete_cast", total_rows = 135086.0 : f64} strategy = full columns: {movie_id => @cc::@movie_id({type = INTEGER}), status_id => @cc::@status_id({type = INTEGER}), subject_id => @cc::@subject_id({type = INTEGER})}
    %210 = dbq.join inner %2, %1  on [@cct1::@id] = [@cc::@subject_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %3 = dbq.scan  {pushdown = ["kind = Utf8('complete+verified')"], rows = 1.0 : f64, table_identifier = "comp_cast_type", total_rows = 4.0 : f64} strategy = full columns: {id => @cct2::@id({type = INTEGER}), kind => @cct2::@kind({type = VARCHAR})}
    %211 = dbq.join inner %210, %3  on [@cc::@status_id] = [@cct2::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %16 = dbq.scan  {pushdown = ["(production_year >= Int32(2000)) AND (production_year <= Int32(2010))"], rows = 198654.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %217 = dbq.join inner %211, %16  on [@cc::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %5 = dbq.scan  {pushdown = ["note IN ([Utf8('(voice)'), Utf8('(voice: Japanese version)'), Utf8('(voice) (uncredited)'), Utf8('(voice: English version)')])"], rows = 7248869.0 : f64, table_identifier = "cast_info", total_rows = 36244344.0 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), note => @ci::@note({type = VARCHAR}), person_id => @ci::@person_id({type = INTEGER}), person_role_id => @ci::@person_role_id({type = INTEGER}), role_id => @ci::@role_id({type = INTEGER})}
    %218 = dbq.join inner %217, %5  on [@cc::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %15 = dbq.scan  {pushdown = ["role = Utf8('actress')"], rows = 3.0 : f64, table_identifier = "role_type", total_rows = 12.0 : f64} strategy = full columns: {id => @rt::@id({type = INTEGER}), role => @rt::@role({type = VARCHAR})}
    %219 = dbq.join inner %218, %15  on [@ci::@role_id] = [@rt::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %4 = dbq.scan  {rows = 3140339.0 : f64, table_identifier = "char_name", total_rows = 3140339.0 : f64} strategy = full columns: {id => @chn::@id({type = INTEGER}), name => @chn::@name({type = VARCHAR})}
    %220 = dbq.join inner %219, %4  on [@ci::@person_role_id] = [@chn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %13 = dbq.scan  {pushdown = ["(gender = Utf8('f')) AND (name LIKE Utf8('%An%'))"], rows = 833499.0 : f64, table_identifier = "name", total_rows = 4167491.0 : f64} strategy = full columns: {gender => @n::@gender({type = VARCHAR}), id => @n::@id({type = INTEGER}), name => @n::@name({type = VARCHAR})}
    %0 = dbq.scan  {rows = 901343.0 : f64, table_identifier = "aka_name", total_rows = 901343.0 : f64} strategy = full columns: {person_id => @an::@person_id({type = INTEGER})}
    %203 = dbq.join inner %13, %0  on [@n::@id] = [@an::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %14 = dbq.scan  {rows = 2963664.0 : f64, table_identifier = "person_info", total_rows = 2963664.0 : f64} strategy = full columns: {info_type_id => @pi::@info_type_id({type = INTEGER}), person_id => @pi::@person_id({type = INTEGER})}
    %204 = dbq.join inner %203, %14  on [@an::@person_id] = [@pi::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %8 = dbq.scan  {pushdown = ["info = Utf8('trivia')"], rows = 23.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it3::@id({type = INTEGER}), info => @it3::@info({type = VARCHAR})}
    %205 = dbq.join inner %204, %8  on [@pi::@info_type_id] = [@it3::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %221 = dbq.join inner %220, %205  on [@ci::@person_id] = [@an::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %9 = dbq.scan  {pushdown = ["keyword = Utf8('computer-animation')"], rows = 26834.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %12 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %207 = dbq.join inner %9, %12  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %222 = dbq.join inner %221, %207  on [@ci::@movie_id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %10 = dbq.scan  {rows = 2609129.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER})}
    %213 = dbq.join inner %222, %10  on [@cc::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %6 = dbq.scan  {pushdown = ["country_code = Utf8('[us]')"], rows = 47000.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER})}
    %214 = dbq.join inner %213, %6  on [@mc::@company_id] = [@cn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %11 = dbq.scan  {pushdown = ["info LIKE Utf8('Japan:%200%') OR info LIKE Utf8('USA:%200%')"], rows = 2967144.0 : f64, table_identifier = "movie_info", total_rows = 14835720.0 : f64} strategy = full columns: {info => @mi::@info({type = VARCHAR}), info_type_id => @mi::@info_type_id({type = INTEGER}), movie_id => @mi::@movie_id({type = INTEGER})}
    %215 = dbq.join inner %214, %11  on [@cc::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %7 = dbq.scan  {pushdown = ["info = Utf8('release dates')"], rows = 23.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it::@id({type = INTEGER}), info => @it::@info({type = VARCHAR})}
    %216 = dbq.join inner %215, %7  on [@mi::@info_type_id] = [@it::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %33 = dbq.aggregate %216 [] computes : [@out::@voiced_char({type = VARCHAR}),@out::@voicing_actress({type = VARCHAR}),@out::@voiced_animation({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection min(chn.name) AS voiced_char : VARCHAR
      duck.projection min(n.name) AS voicing_actress : VARCHAR
      duck.projection min(t.title) AS voiced_animation : VARCHAR
      duck.aggregate min(@chn::@name) : VARCHAR
      duck.aggregate min(@n::@name) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      duck.projection @chn::@name : VARCHAR
      duck.projection @n::@name : VARCHAR
      duck.projection @t::@title : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %33 [@out::@voiced_char,@out::@voicing_actress,@out::@voiced_animation] => ["voiced_char", "voicing_actress", "voiced_animation"] {result_id = 0 : i32, workers = 8}
    return
  }
}
