module {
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
  dbq.table @title {columns = {episode_nr = INTEGER, id = INTEGER, kind_id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %1 = dbq.scan  {pushdown = ["kind = Utf8('cast')"], rows = 1.0 : f64, table_identifier = "comp_cast_type", total_rows = 4.0 : f64} strategy = full columns: {id => @cct1::@id({type = INTEGER}), kind => @cct1::@kind({type = VARCHAR})}
    %0 = dbq.scan  {rows = 135086.0 : f64, table_identifier = "complete_cast", total_rows = 135086.0 : f64} strategy = full columns: {movie_id => @cc::@movie_id({type = INTEGER}), status_id => @cc::@status_id({type = INTEGER}), subject_id => @cc::@subject_id({type = INTEGER})}
    %15 = dbq.join inner %1, %0  on [@cct1::@id] = [@cc::@subject_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 67543.0 : f64}
    %2 = dbq.scan  {pushdown = ["kind = Utf8('complete')"], rows = 1.0 : f64, table_identifier = "comp_cast_type", total_rows = 4.0 : f64} strategy = full columns: {id => @cct2::@id({type = INTEGER}), kind => @cct2::@kind({type = VARCHAR})}
    %30 = dbq.join inner %15, %2  on [@cc::@status_id] = [@cct2::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %10 = dbq.scan  {pushdown = ["(note NOT LIKE Utf8('%(USA)%')) AND (note LIKE Utf8('%(200%)%'))"], rows = 521826.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), company_type_id => @mc::@company_type_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER}), note => @mc::@note({type = VARCHAR})}
    %17 = dbq.join inner %30, %10  on [@cc::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 33771.0 : f64}
    %5 = dbq.scan  {rows = 4.0 : f64, table_identifier = "company_type", total_rows = 4.0 : f64} strategy = full columns: {id => @ct::@id({type = INTEGER})}
    %31 = dbq.join inner %17, %5  on [@mc::@company_type_id] = [@ct::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %4 = dbq.scan  {pushdown = ["country_code != Utf8('[us]')"], rows = 47000.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER}), name => @cn::@name({type = VARCHAR})}
    %32 = dbq.join inner %31, %4  on [@mc::@company_id] = [@cn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %14 = dbq.scan  {pushdown = ["production_year > Int32(2005)"], rows = 252832.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {episode_nr => @t::@episode_nr({type = INTEGER}), id => @t::@id({type = INTEGER}), kind_id => @t::@kind_id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %9 = dbq.scan  {pushdown = ["kind = Utf8('movie') OR kind = Utf8('episode')"], rows = 2.0 : f64, table_identifier = "kind_type", total_rows = 7.0 : f64} strategy = full columns: {id => @kt::@id({type = INTEGER}), kind => @kt::@kind({type = VARCHAR})}
    %33 = dbq.join inner %14, %9  on [@t::@kind_id] = [@kt::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %12 = dbq.scan  {pushdown = ["info < Utf8('8.5')"], rows = 276007.0 : f64, table_identifier = "movie_info_idx", total_rows = 1380035.0 : f64} strategy = full columns: {info => @mi_idx::@info({type = VARCHAR}), info_type_id => @mi_idx::@info_type_id({type = INTEGER}), movie_id => @mi_idx::@movie_id({type = INTEGER})}
    %34 = dbq.join inner %33, %12  on [@t::@id] = [@mi_idx::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %7 = dbq.scan  {pushdown = ["info = Utf8('rating')"], rows = 23.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it2::@id({type = INTEGER}), info => @it2::@info({type = VARCHAR})}
    %35 = dbq.join inner %34, %7  on [@mi_idx::@info_type_id] = [@it2::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %11 = dbq.scan  {pushdown = ["info IN ([Utf8('Sweden'), Utf8('Norway'), Utf8('Germany'), Utf8('Denmark'), Utf8('Swedish'), Utf8('Danish'), Utf8('Norwegian'), Utf8('German')])"], rows = 2967144.0 : f64, table_identifier = "movie_info", total_rows = 14835720.0 : f64} strategy = full columns: {info => @mi::@info({type = VARCHAR}), info_type_id => @mi::@info_type_id({type = INTEGER}), movie_id => @mi::@movie_id({type = INTEGER})}
    %36 = dbq.join inner %35, %11  on [@mi_idx::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %6 = dbq.scan  {pushdown = ["info = Utf8('countries')"], rows = 23.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it1::@id({type = INTEGER}), info => @it1::@info({type = VARCHAR})}
    %37 = dbq.join inner %36, %6  on [@mi::@info_type_id] = [@it1::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %13 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %38 = dbq.join inner %37, %13  on [@mi::@movie_id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %8 = dbq.scan  {pushdown = ["keyword IN ([Utf8('murder'), Utf8('murder-in-title'), Utf8('blood'), Utf8('violence')])"], rows = 26834.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %39 = dbq.join inner %38, %8  on [@mk::@keyword_id] = [@k::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %40 = dbq.join inner %32, %39  on [@cc::@movie_id,@cc::@subject_id] = [@t::@id,@t::@episode_nr] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8]}
    %3 = dbq.scan  {rows = 36244344.0 : f64, table_identifier = "cast_info", total_rows = 36244344.0 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), nr_order => @ci::@nr_order({type = INTEGER})}
    %41 = dbq.join inner %40, %3  on [@mi::@movie_id,@cc::@subject_id] = [@ci::@movie_id,@ci::@nr_order] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8]}
    %29 = dbq.aggregate %41 [] computes : [@out::@movie_company({type = VARCHAR}),@out::@rating({type = VARCHAR}),@out::@complete_euro_dark_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection min(cn.name) AS movie_company : VARCHAR
      duck.projection min(mi_idx.info) AS rating : VARCHAR
      duck.projection min(t.title) AS complete_euro_dark_movie : VARCHAR
      duck.aggregate min(@cn::@name) : VARCHAR
      duck.aggregate min(@mi_idx::@info) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      duck.projection @cn::@name : VARCHAR
      duck.projection @mi_idx::@info : VARCHAR
      duck.projection @t::@title : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %29 [@out::@movie_company,@out::@rating,@out::@complete_euro_dark_movie] => ["movie_company", "rating", "complete_euro_dark_movie"] {result_id = 0 : i32, workers = 8}
    return
  }
}
