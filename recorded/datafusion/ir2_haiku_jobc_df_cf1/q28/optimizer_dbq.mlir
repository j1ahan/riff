module {
  dbq.table @comp_cast_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @company_name {columns = {country_code = VARCHAR, id = INTEGER, name_pcode_nf = VARCHAR, name_pcode_sf = VARCHAR}}
  dbq.table @company_type {columns = {id = INTEGER}}
  dbq.table @complete_cast {columns = {movie_id = INTEGER, status_id = INTEGER}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @keyword {columns = {id = INTEGER}}
  dbq.table @kind_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, company_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_info {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER, note = VARCHAR}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @title {columns = {id = INTEGER, kind_id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {rows = 135086.0 : f64, table_identifier = "complete_cast", total_rows = 135086.0 : f64} strategy = full columns: {movie_id => @cc::@movie_id({type = INTEGER}), status_id => @cc::@status_id({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["kind = Utf8('complete+verified')"], rows = 1.0 : f64, table_identifier = "comp_cast_type", total_rows = 4.0 : f64} strategy = full columns: {id => @cct1::@id({type = INTEGER}), kind => @cct1::@kind({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["(country_code = Utf8('[us]')) AND (name_pcode_sf = name_pcode_nf)"], rows = 47000.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER}), name_pcode_nf => @cn::@name_pcode_nf({type = VARCHAR}), name_pcode_sf => @cn::@name_pcode_sf({type = VARCHAR})}
    %3 = dbq.scan  {rows = 4.0 : f64, table_identifier = "company_type", total_rows = 4.0 : f64} strategy = full columns: {id => @ct::@id({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["info = Utf8('release dates')"], rows = 23.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it1::@id({type = INTEGER}), info => @it1::@info({type = VARCHAR})}
    %5 = dbq.scan  {rows = 134170.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64} strategy = full columns: {id => @k::@id({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["kind = Utf8('movie')"], rows = 2.0 : f64, table_identifier = "kind_type", total_rows = 7.0 : f64} strategy = full columns: {id => @kt::@id({type = INTEGER}), kind => @kt::@kind({type = VARCHAR})}
    %7 = dbq.scan  {rows = 2609129.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), company_type_id => @mc::@company_type_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER})}
    %8 = dbq.scan  {pushdown = ["(note LIKE Utf8('%internet%')) AND (info LIKE Utf8('USA:% 199%') OR info LIKE Utf8('USA:% 200%'))"], rows = 2967144.0 : f64, table_identifier = "movie_info", total_rows = 14835720.0 : f64} strategy = full columns: {info => @mi::@info({type = VARCHAR}), info_type_id => @mi::@info_type_id({type = INTEGER}), movie_id => @mi::@movie_id({type = INTEGER}), note => @mi::@note({type = VARCHAR})}
    %9 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %10 = dbq.scan  {pushdown = ["production_year > Int32(1999)"], rows = 361188.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), kind_id => @t::@kind_id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %11 = dbq.join inner %1, %0  on [@cct1::@id] = [@cc::@status_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 67543.0 : f64}
    %12 = dbq.join inner %11, %7  on [@cc::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 69772.0 : f64}
    %13 = dbq.join inner %2, %12  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 47000.0 : f64}
    %14 = dbq.join inner %3, %13  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 47000.0 : f64}
    %15 = dbq.join inner %14, %8  on [@mc::@movie_id,@cc::@movie_id] = [@mi::@movie_id,@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 55198.0 : f64}
    %16 = dbq.join inner %4, %15  on [@it1::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 11541.0 : f64}
    %17 = dbq.join inner %16, %9  on [@mi::@movie_id,@mc::@movie_id,@cc::@movie_id] = [@mk::@movie_id,@mk::@movie_id,@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 20669.0 : f64}
    %18 = dbq.join inner %17, %5  on [@mk::@keyword_id] = [@k::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 20669.0 : f64}
    %19 = dbq.join inner %18, %10  on [@mi::@movie_id,@mk::@movie_id,@mc::@movie_id,@cc::@movie_id] = [@t::@id,@t::@id,@t::@id,@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8, 0 : i8], rows = 20669.0 : f64}
    %20 = dbq.join inner %6, %19  on [@kt::@id] = [@t::@kind_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5905.0 : f64}
    %21 = dbq.aggregate %20 [] computes : [@out::@movie_kind({type = VARCHAR}),@out::@complete_us_internet_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection min(kt.kind) AS movie_kind : VARCHAR
      duck.projection min(t.title) AS complete_us_internet_movie : VARCHAR
      duck.aggregate min(@kt::@kind) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      duck.projection @kt::@kind : VARCHAR
      duck.projection @t::@title : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %21 [@out::@movie_kind,@out::@complete_us_internet_movie] => ["movie_kind", "complete_us_internet_movie"] {result_id = 0 : i32, workers = 8}
    return
  }
}
