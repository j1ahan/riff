module {
  dbq.table @aka_title {columns = {movie_id = INTEGER, title = VARCHAR}}
  dbq.table @company_name {columns = {country_code = VARCHAR, id = INTEGER, name_pcode_nf = VARCHAR, name_pcode_sf = VARCHAR}}
  dbq.table @company_type {columns = {id = INTEGER}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @keyword {columns = {id = INTEGER, phonetic_code = VARCHAR}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, company_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_info {columns = {info_type_id = INTEGER, movie_id = INTEGER, note = VARCHAR}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @title {columns = {id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {rows = 361472.0 : f64, table_identifier = "aka_title", total_rows = 361472.0 : f64} strategy = full columns: {movie_id => @at_::@movie_id({type = INTEGER}), title => @at_::@title({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["(country_code = Utf8('[us]')) AND (name_pcode_nf = name_pcode_sf)"], rows = 47000.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER}), name_pcode_nf => @cn::@name_pcode_nf({type = VARCHAR}), name_pcode_sf => @cn::@name_pcode_sf({type = VARCHAR})}
    %2 = dbq.scan  {rows = 4.0 : f64, table_identifier = "company_type", total_rows = 4.0 : f64} strategy = full columns: {id => @ct::@id({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["info = Utf8('release dates')"], rows = 23.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it1::@id({type = INTEGER}), info => @it1::@info({type = VARCHAR})}
    %4 = dbq.scan  {rows = 134170.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64} strategy = full columns: {id => @k::@id({type = INTEGER}), phonetic_code => @k::@phonetic_code({type = VARCHAR})}
    %5 = dbq.scan  {rows = 2609129.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), company_type_id => @mc::@company_type_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["note LIKE Utf8('%internet%')"], rows = 2967144.0 : f64, table_identifier = "movie_info", total_rows = 14835720.0 : f64} strategy = full columns: {info_type_id => @mi::@info_type_id({type = INTEGER}), movie_id => @mi::@movie_id({type = INTEGER}), note => @mi::@note({type = VARCHAR})}
    %7 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %8 = dbq.scan  {pushdown = ["production_year > Int32(1990)"], rows = 523722.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %9 = dbq.join inner %0, %5  on [@at_::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 373405.0 : f64}
    %10 = dbq.join inner %1, %9  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 74681.0 : f64}
    %11 = dbq.join inner %2, %10  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 74681.0 : f64}
    %12 = dbq.join inner %11, %4  on [@cn::@name_pcode_nf] = [@k::@phonetic_code] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 74702.0 : f64}
    %13 = dbq.join inner %12, %6  on [@mc::@movie_id,@at_::@movie_id] = [@mi::@movie_id,@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 87733.0 : f64}
    %14 = dbq.join inner %3, %13  on [@it1::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 18344.0 : f64}
    %15 = dbq.join inner %14, %7  on [@mi::@movie_id,@mc::@movie_id,@at_::@movie_id,@k::@id] = [@mk::@movie_id,@mk::@movie_id,@mk::@movie_id,@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8, 0 : i8], rows = 618521.0 : f64}
    %16 = dbq.join inner %8, %15  on [@t::@id,@t::@id,@t::@id,@t::@id] = [@at_::@movie_id,@mi::@movie_id,@mk::@movie_id,@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8, 0 : i8], rows = 523722.0 : f64}
    %17 = dbq.aggregate %16 [] computes : [@out::@aka_title({type = VARCHAR}),@out::@internet_movie_title({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection min(at_.title) AS aka_title : VARCHAR
      duck.projection min(t.title) AS internet_movie_title : VARCHAR
      duck.aggregate min(@at_::@title) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      duck.projection @at_::@title : VARCHAR
      duck.projection @t::@title : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %17 [@out::@aka_title,@out::@internet_movie_title] => ["aka_title", "internet_movie_title"] {result_id = 0 : i32, workers = 8}
    return
  }
}
