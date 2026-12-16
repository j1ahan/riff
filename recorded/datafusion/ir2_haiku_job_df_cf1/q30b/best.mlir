module {
  dbq.table @cast_info {columns = {movie_id = INTEGER, note = VARCHAR, person_id = INTEGER}}
  dbq.table @comp_cast_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @complete_cast {columns = {movie_id = INTEGER, status_id = INTEGER, subject_id = INTEGER}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @keyword {columns = {id = INTEGER, keyword = VARCHAR}}
  dbq.table @movie_info {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_info_idx {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @name {columns = {gender = VARCHAR, id = INTEGER, name = VARCHAR}}
  dbq.table @title {columns = {id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {rows = 135086.0 : f64, table_identifier = "complete_cast", total_rows = 135086.0 : f64} strategy = full columns: {movie_id => @cc::@movie_id({type = INTEGER}), status_id => @cc::@status_id({type = INTEGER}), subject_id => @cc::@subject_id({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["kind = Utf8('cast') OR kind = Utf8('crew')"], rows = 1.0 : f64, table_identifier = "comp_cast_type", total_rows = 4.0 : f64} strategy = full columns: {id => @cct1::@id({type = INTEGER}), kind => @cct1::@kind({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["kind = Utf8('complete+verified')"], rows = 1.0 : f64, table_identifier = "comp_cast_type", total_rows = 4.0 : f64} strategy = full columns: {id => @cct2::@id({type = INTEGER}), kind => @cct2::@kind({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["note IN ([Utf8('(writer)'), Utf8('(head writer)'), Utf8('(written by)'), Utf8('(story)'), Utf8('(story editor)')])"], rows = 7248869.0 : f64, table_identifier = "cast_info", total_rows = 36244344.0 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), note => @ci::@note({type = VARCHAR}), person_id => @ci::@person_id({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["info = Utf8('genres')"], rows = 23.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it1::@id({type = INTEGER}), info => @it1::@info({type = VARCHAR})}
    %5 = dbq.scan  {pushdown = ["info = Utf8('votes')"], rows = 23.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it2::@id({type = INTEGER}), info => @it2::@info({type = VARCHAR})}
    %6 = dbq.scan  {pushdown = ["keyword IN ([Utf8('murder'), Utf8('violence'), Utf8('blood'), Utf8('gore'), Utf8('death'), Utf8('female-nudity'), Utf8('hospital')])"], rows = 26834.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %7 = dbq.scan  {pushdown = ["info = Utf8('Horror') OR info = Utf8('Thriller')"], rows = 2967144.0 : f64, table_identifier = "movie_info", total_rows = 14835720.0 : f64} strategy = full columns: {info => @mi::@info({type = VARCHAR}), info_type_id => @mi::@info_type_id({type = INTEGER}), movie_id => @mi::@movie_id({type = INTEGER})}
    %8 = dbq.scan  {rows = 1380035.0 : f64, table_identifier = "movie_info_idx", total_rows = 1380035.0 : f64} strategy = full columns: {info => @mi_idx::@info({type = VARCHAR}), info_type_id => @mi_idx::@info_type_id({type = INTEGER}), movie_id => @mi_idx::@movie_id({type = INTEGER})}
    %9 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %10 = dbq.scan  {pushdown = ["gender = Utf8('m')"], rows = 833499.0 : f64, table_identifier = "name", total_rows = 4167491.0 : f64} strategy = full columns: {gender => @n::@gender({type = VARCHAR}), id => @n::@id({type = INTEGER}), name => @n::@name({type = VARCHAR})}
    %11 = dbq.scan  {pushdown = ["(production_year > Int32(2000)) AND (title LIKE Utf8('%Freddy%') OR title LIKE Utf8('%Jason%') OR title LIKE Utf8('Saw%'))"], rows = 505663.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %12 = dbq.join inner %1, %0  on [@cct1::@id] = [@cc::@subject_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 67543.0 : f64}
    %13 = dbq.join inner %2, %12  on [@cct2::@id] = [@cc::@status_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 33771.0 : f64}
    %14 = dbq.join inner %13, %3  on [@cc::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 96913.0 : f64}
    %15 = dbq.join inner %14, %7  on [@ci::@movie_id,@cc::@movie_id] = [@mi::@movie_id,@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 113818.0 : f64}
    %16 = dbq.join inner %4, %15  on [@it1::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 23798.0 : f64}
    %17 = dbq.join inner %16, %8  on [@ci::@movie_id,@mi::@movie_id,@cc::@movie_id] = [@mi_idx::@movie_id,@mi_idx::@movie_id,@mi_idx::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 23798.0 : f64}
    %18 = dbq.join inner %5, %17  on [@it2::@id] = [@mi_idx::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 23798.0 : f64}
    %19 = dbq.join inner %18, %9  on [@ci::@movie_id,@mi::@movie_id,@mi_idx::@movie_id,@cc::@movie_id] = [@mk::@movie_id,@mk::@movie_id,@mk::@movie_id,@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8, 0 : i8], rows = 42621.0 : f64}
    %20 = dbq.join inner %6, %19  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 26834.0 : f64}
    %21 = dbq.join inner %20, %10  on [@ci::@person_id] = [@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 26834.0 : f64}
    %22 = dbq.join inner %21, %11  on [@mi::@movie_id,@mi_idx::@movie_id,@ci::@movie_id,@mk::@movie_id,@cc::@movie_id] = [@t::@id,@t::@id,@t::@id,@t::@id,@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8, 0 : i8, 0 : i8], rows = 26834.0 : f64}
    %23 = dbq.aggregate %22 [] computes : [@out::@movie_budget({type = VARCHAR}),@out::@movie_votes({type = VARCHAR}),@out::@writer({type = VARCHAR}),@out::@complete_gore_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection min(mi.info) AS movie_budget : VARCHAR
      duck.projection min(mi_idx.info) AS movie_votes : VARCHAR
      duck.projection min(n.name) AS writer : VARCHAR
      duck.projection min(t.title) AS complete_gore_movie : VARCHAR
      duck.aggregate min(@mi::@info) : VARCHAR
      duck.aggregate min(@mi_idx::@info) : VARCHAR
      duck.aggregate min(@n::@name) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      duck.projection @mi::@info : VARCHAR
      duck.projection @mi_idx::@info : VARCHAR
      duck.projection @n::@name : VARCHAR
      duck.projection @t::@title : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %23 [@out::@movie_budget,@out::@movie_votes,@out::@writer,@out::@complete_gore_movie] => ["movie_budget", "movie_votes", "writer", "complete_gore_movie"] {result_id = 0 : i32, workers = 8}
    return
  }
}
