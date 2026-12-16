module {
  dbq.table @keyword {columns = {id = INTEGER, keyword = VARCHAR}}
  dbq.table @link_type {columns = {id = INTEGER, link = VARCHAR}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_link {columns = {link_type_id = INTEGER, linked_movie_id = INTEGER, movie_id = INTEGER}}
  dbq.table @title {columns = {id = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["keyword = Utf8('character-name-in-title')"], rows = 26834.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %1 = dbq.scan  {rows = 18.0 : f64, table_identifier = "link_type", total_rows = 18.0 : f64} strategy = full columns: {id => @lt::@id({type = INTEGER}), link => @lt::@link({type = VARCHAR})}
    %2 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %3 = dbq.scan  {rows = 29997.0 : f64, table_identifier = "movie_link", total_rows = 29997.0 : f64} strategy = full columns: {link_type_id => @ml::@link_type_id({type = INTEGER}), linked_movie_id => @ml::@linked_movie_id({type = INTEGER}), movie_id => @ml::@movie_id({type = INTEGER})}
    %4 = dbq.scan  {rows = 2528312.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t1::@id({type = INTEGER}), title => @t1::@title({type = VARCHAR})}
    %5 = dbq.scan  {rows = 2528312.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t2::@id({type = INTEGER}), title => @t2::@title({type = VARCHAR})}
    %6 = dbq.join inner %0, %2  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 904786.0 : f64}
    %7 = dbq.join inner %6, %4  on [@mk::@movie_id] = [@t1::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 904786.0 : f64}
    %8 = dbq.join inner %3, %7  on [@ml::@movie_id] = [@t1::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 29997.0 : f64}
    %9 = dbq.join inner %1, %8  on [@lt::@id] = [@ml::@link_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 29997.0 : f64}
    %10 = dbq.join inner %9, %5  on [@ml::@linked_movie_id] = [@t2::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 29997.0 : f64}
    %11 = dbq.aggregate %10 [] computes : [@out::@link_type({type = VARCHAR}),@out::@first_movie({type = VARCHAR}),@out::@second_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection min(lt.link) AS link_type : VARCHAR
      duck.projection min(t1.title) AS first_movie : VARCHAR
      duck.projection min(t2.title) AS second_movie : VARCHAR
      duck.aggregate min(@lt::@link) : VARCHAR
      duck.aggregate min(@t1::@title) : VARCHAR
      duck.aggregate min(@t2::@title) : VARCHAR
      duck.projection @lt::@link : VARCHAR
      duck.projection @t1::@title : VARCHAR
      duck.projection @t2::@title : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %11 [@out::@link_type,@out::@first_movie,@out::@second_movie] => ["link_type", "first_movie", "second_movie"] {result_id = 0 : i32, workers = 8}
    return
  }
}
