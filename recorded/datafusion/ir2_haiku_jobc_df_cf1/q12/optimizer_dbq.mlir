module {
  dbq.table @aka_name {columns = {name_pcode_cf = VARCHAR, name_pcode_nf = VARCHAR}}
  dbq.table @cast_info {columns = {movie_id = INTEGER, person_id = INTEGER, person_role_id = INTEGER}}
  dbq.table @char_name {columns = {id = INTEGER, name = VARCHAR, name_pcode_nf = VARCHAR}}
  dbq.table @comp_cast_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @company_name {columns = {name_pcode_nf = VARCHAR, name_pcode_sf = VARCHAR}}
  dbq.table @complete_cast {columns = {movie_id = INTEGER, status_id = INTEGER, subject_id = INTEGER}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @keyword {columns = {id = INTEGER, keyword = VARCHAR}}
  dbq.table @kind_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @movie_info_idx {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @name {columns = {id = INTEGER, name_pcode_cf = VARCHAR, name_pcode_nf = VARCHAR}}
  dbq.table @title {columns = {id = INTEGER, kind_id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {rows = 901343.0 : f64, table_identifier = "aka_name", total_rows = 901343.0 : f64} strategy = full columns: {name_pcode_cf => @ak::@name_pcode_cf({type = VARCHAR}), name_pcode_nf => @ak::@name_pcode_nf({type = VARCHAR})}
    %1 = dbq.scan  {rows = 135086.0 : f64, table_identifier = "complete_cast", total_rows = 135086.0 : f64} strategy = full columns: {movie_id => @cc::@movie_id({type = INTEGER}), status_id => @cc::@status_id({type = INTEGER}), subject_id => @cc::@subject_id({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["kind = Utf8('cast')"], rows = 1.0 : f64, table_identifier = "comp_cast_type", total_rows = 4.0 : f64} strategy = full columns: {id => @cct1::@id({type = INTEGER}), kind => @cct1::@kind({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["kind LIKE Utf8('%complete%')"], rows = 1.0 : f64, table_identifier = "comp_cast_type", total_rows = 4.0 : f64} strategy = full columns: {id => @cct2::@id({type = INTEGER}), kind => @cct2::@kind({type = VARCHAR})}
    %4 = dbq.scan  {pushdown = ["name LIKE Utf8('%man%') OR name LIKE Utf8('%Man%')"], rows = 628068.0 : f64, table_identifier = "char_name", total_rows = 3140339.0 : f64} strategy = full columns: {id => @chn::@id({type = INTEGER}), name => @chn::@name({type = VARCHAR}), name_pcode_nf => @chn::@name_pcode_nf({type = VARCHAR})}
    %5 = dbq.scan  {rows = 36244344.0 : f64, table_identifier = "cast_info", total_rows = 36244344.0 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), person_id => @ci::@person_id({type = INTEGER}), person_role_id => @ci::@person_role_id({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["name_pcode_nf = name_pcode_sf"], rows = 234997.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {name_pcode_nf => @cn::@name_pcode_nf({type = VARCHAR}), name_pcode_sf => @cn::@name_pcode_sf({type = VARCHAR})}
    %7 = dbq.scan  {pushdown = ["info = Utf8('rating')"], rows = 23.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it2::@id({type = INTEGER}), info => @it2::@info({type = VARCHAR})}
    %8 = dbq.scan  {pushdown = ["keyword IN ([Utf8('superhero'), Utf8('marvel-comics'), Utf8('based-on-comic'), Utf8('tv-special'), Utf8('fight'), Utf8('violence'), Utf8('magnet'), Utf8('web'), Utf8('claw'), Utf8('laser')])"], rows = 26834.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %9 = dbq.scan  {pushdown = ["kind = Utf8('movie')"], rows = 2.0 : f64, table_identifier = "kind_type", total_rows = 7.0 : f64} strategy = full columns: {id => @kt::@id({type = INTEGER}), kind => @kt::@kind({type = VARCHAR})}
    %10 = dbq.scan  {rows = 1380035.0 : f64, table_identifier = "movie_info_idx", total_rows = 1380035.0 : f64} strategy = full columns: {info => @mi_idx::@info({type = VARCHAR}), info_type_id => @mi_idx::@info_type_id({type = INTEGER}), movie_id => @mi_idx::@movie_id({type = INTEGER})}
    %11 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %12 = dbq.scan  {rows = 4167491.0 : f64, table_identifier = "name", total_rows = 4167491.0 : f64} strategy = full columns: {id => @n::@id({type = INTEGER}), name_pcode_cf => @n::@name_pcode_cf({type = VARCHAR}), name_pcode_nf => @n::@name_pcode_nf({type = VARCHAR})}
    %13 = dbq.scan  {pushdown = ["production_year >= Int32(2000)"], rows = 361188.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), kind_id => @t::@kind_id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %14 = dbq.join inner %2, %1  on [@cct1::@id] = [@cc::@subject_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 67543.0 : f64}
    %15 = dbq.join inner %3, %14  on [@cct2::@id] = [@cc::@status_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 33771.0 : f64}
    %16 = dbq.join inner %15, %5  on [@cc::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 484568.0 : f64}
    %17 = dbq.join inner %16, %4  on [@ci::@person_role_id] = [@chn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 484568.0 : f64}
    %18 = dbq.join inner %17, %10  on [@ci::@movie_id,@cc::@movie_id] = [@mi_idx::@movie_id,@mi_idx::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 484568.0 : f64}
    %19 = dbq.join inner %7, %18  on [@it2::@id] = [@mi_idx::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 484568.0 : f64}
    %20 = dbq.join inner %19, %11  on [@ci::@movie_id,@cc::@movie_id,@mi_idx::@movie_id] = [@mk::@movie_id,@mk::@movie_id,@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 867845.0 : f64}
    %21 = dbq.join inner %8, %20  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 173569.0 : f64}
    %22 = dbq.join inner %21, %12  on [@ci::@person_id] = [@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 173569.0 : f64}
    %23 = dbq.join inner %22, %13  on [@mk::@movie_id,@ci::@movie_id,@cc::@movie_id,@mi_idx::@movie_id] = [@t::@id,@t::@id,@t::@id,@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8, 0 : i8], rows = 173569.0 : f64}
    %24 = dbq.join inner %9, %23  on [@kt::@id] = [@t::@kind_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 49591.0 : f64}
    %25 = dbq.join inner %24, %0  on [@n::@name_pcode_cf,@chn::@name_pcode_nf] = [@ak::@name_pcode_cf,@ak::@name_pcode_nf] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 56432.0 : f64}
    %26 = dbq.join inner %25, %6  on [@n::@name_pcode_nf] = [@cn::@name_pcode_nf] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 56440.0 : f64}
    %27 = dbq.aggregate %26 [] computes : [@out::@character_name({type = VARCHAR}),@out::@rating({type = VARCHAR}),@out::@complete_hero_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection min(chn.name) AS character_name : VARCHAR
      duck.projection min(mi_idx.info) AS rating : VARCHAR
      duck.projection min(t.title) AS complete_hero_movie : VARCHAR
      duck.aggregate min(@chn::@name) : VARCHAR
      duck.aggregate min(@mi_idx::@info) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      duck.projection @chn::@name : VARCHAR
      duck.projection @mi_idx::@info : VARCHAR
      duck.projection @t::@title : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %27 [@out::@character_name,@out::@rating,@out::@complete_hero_movie] => ["character_name", "rating", "complete_hero_movie"] {result_id = 0 : i32, workers = 8}
    return
  }
}
