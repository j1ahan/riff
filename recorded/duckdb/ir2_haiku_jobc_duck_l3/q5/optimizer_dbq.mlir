module {
  dbq.table @aka_title {columns = {imdb_index = VARCHAR}}
  dbq.table @cast_info {columns = {movie_id = INTEGER, nr_order = INTEGER}}
  dbq.table @comp_cast_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @company_name {columns = {country_code = VARCHAR, id = INTEGER, name = VARCHAR}}
  dbq.table @company_type {columns = {id = INTEGER}}
  dbq.table @complete_cast {columns = {movie_id = INTEGER, status_id = INTEGER, subject_id = INTEGER}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @keyword {columns = {id = INTEGER, keyword = VARCHAR}}
  dbq.table @kind_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, company_type_id = INTEGER, movie_id = INTEGER, note = VARCHAR}}
  dbq.table @movie_info {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_info_idx {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @title {columns = {id = INTEGER, imdb_index = VARCHAR, kind_id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {rows = 135086.0 : f64, table_identifier = "complete_cast", total_rows = 135086.0 : f64} strategy = full columns: {movie_id => @cc::@movie_id({type = INTEGER}), status_id => @cc::@status_id({type = INTEGER}), subject_id => @cc::@subject_id({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["kind = 'crew'"], rows = 1.0 : f64, table_identifier = "comp_cast_type", total_rows = 4.0 : f64} strategy = full columns: {id => @cct1::@id({type = INTEGER}), kind => @cct1::@kind({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["kind != 'complete+verified'"], rows = 1.0 : f64, table_identifier = "comp_cast_type", total_rows = 4.0 : f64} strategy = full columns: {id => @cct2::@id({type = INTEGER}), kind => @cct2::@kind({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["country_code != '[us]'"], rows = 46999.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER}), name => @cn::@name({type = VARCHAR})}
    %4 = dbq.scan  {rows = 4.0 : f64, table_identifier = "company_type", total_rows = 4.0 : f64} strategy = full columns: {id => @ct::@id({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["info = 'countries'"], rows = 2.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it1::@id({type = INTEGER}), info => @it1::@info({type = VARCHAR})}
    %6 = dbq.scan  {pushdown = ["info = 'rating'"], rows = 2.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it2::@id({type = INTEGER}), info => @it2::@info({type = VARCHAR})}
    %7 = dbq.scan  {pushdown = ["keyword IN ('murder', 'murder-in-title', 'blood', 'violence')"], rows = 26834.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %8 = dbq.scan  {pushdown = ["kind IN ('movie', 'episode')"], rows = 1.0 : f64, table_identifier = "kind_type", total_rows = 7.0 : f64} strategy = full columns: {id => @kt::@id({type = INTEGER}), kind => @kt::@kind({type = VARCHAR})}
    %9 = dbq.scan  {pushdown = ["(note NOT LIKE '%(USA)%') AND (note LIKE '%(200%)%')"], rows = 521825.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), company_type_id => @mc::@company_type_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER}), note => @mc::@note({type = VARCHAR})}
    %10 = dbq.scan  {pushdown = ["info IN ('Sweden', 'Germany', 'Swedish')"], rows = 2967144.0 : f64, table_identifier = "movie_info", total_rows = 14835720.0 : f64} strategy = full columns: {info => @mi::@info({type = VARCHAR}), info_type_id => @mi::@info_type_id({type = INTEGER}), movie_id => @mi::@movie_id({type = INTEGER})}
    %11 = dbq.scan  {pushdown = ["info >= '6.5'"], rows = 276007.0 : f64, table_identifier = "movie_info_idx", total_rows = 1380035.0 : f64} strategy = full columns: {info => @mi_idx::@info({type = VARCHAR}), info_type_id => @mi_idx::@info_type_id({type = INTEGER}), movie_id => @mi_idx::@movie_id({type = INTEGER})}
    %12 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %13 = dbq.scan  {pushdown = ["production_year > CAST(2005 AS INTEGER)"], rows = 505662.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), imdb_index => @t::@imdb_index({type = VARCHAR}), kind_id => @t::@kind_id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %14 = dbq.scan  {rows = 361472.0 : f64, table_identifier = "aka_title", total_rows = 361472.0 : f64} strategy = full columns: {imdb_index => @at_::@imdb_index({type = VARCHAR})}
    %15 = dbq.scan  {rows = 36244344.0 : f64, table_identifier = "cast_info", total_rows = 36244344.0 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), nr_order => @ci::@nr_order({type = INTEGER})}
    %16 = dbq.join inner %2, %0  on [@cct2::@id] = [@cc::@status_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 202.0 : f64}
    %17 = dbq.join inner %16, %11  on [@cc::@movie_id] = [@mi_idx::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 25.0 : f64}
    %18 = dbq.join inner %6, %17  on [@it2::@id] = [@mi_idx::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %19 = dbq.join inner %18, %13  on [@mi_idx::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %20 = dbq.join inner %8, %19  on [@kt::@id] = [@t::@kind_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %21 = dbq.join inner %20, %9  on [@t::@id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %22 = dbq.join inner %21, %3  on [@mc::@company_id] = [@cn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %23 = dbq.join inner %1, %22  on [@cct1::@id] = [@cc::@subject_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %24 = dbq.join inner %4, %23  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %25 = dbq.join inner %24, %10  on [@mc::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %26 = dbq.join inner %5, %25  on [@it1::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %27 = dbq.join inner %26, %12  on [@mi::@movie_id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %28 = dbq.join inner %27, %7  on [@mk::@keyword_id] = [@k::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %29 = dbq.join inner %28, %15  on [@cc::@status_id,@mk::@movie_id] = [@ci::@nr_order,@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 1.0 : f64}
    %30 = dbq.join inner %29, %14  on [@t::@imdb_index] = [@at_::@imdb_index] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64}
    %31 = dbq.aggregate %30 [] computes : [@out::@movie_company({type = VARCHAR}),@out::@rating({type = VARCHAR}),@out::@complete_euro_dark_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection movie_company : VARCHAR
      duck.projection rating : VARCHAR
      duck.projection complete_euro_dark_movie : VARCHAR
      duck.aggregate min(@cn::@name) : VARCHAR
      duck.aggregate min(@mi_idx::@info) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %31 [@out::@movie_company,@out::@rating,@out::@complete_euro_dark_movie] => ["movie_company", "rating", "complete_euro_dark_movie"] {result_id = 0 : i32, workers = 12}
    return
  }
}
