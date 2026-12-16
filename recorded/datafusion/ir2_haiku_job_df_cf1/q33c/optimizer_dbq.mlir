module {
  dbq.table @company_name {columns = {country_code = VARCHAR, id = INTEGER, name = VARCHAR}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @kind_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @link_type {columns = {id = INTEGER, link = VARCHAR}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_info_idx {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_link {columns = {link_type_id = INTEGER, linked_movie_id = INTEGER, movie_id = INTEGER}}
  dbq.table @title {columns = {id = INTEGER, kind_id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["country_code != Utf8('[us]')"], rows = 47000.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {country_code => @cn1::@country_code({type = VARCHAR}), id => @cn1::@id({type = INTEGER}), name => @cn1::@name({type = VARCHAR})}
    %1 = dbq.scan  {rows = 234997.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {id => @cn2::@id({type = INTEGER}), name => @cn2::@name({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["info = Utf8('rating')"], rows = 23.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it1::@id({type = INTEGER}), info => @it1::@info({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["info = Utf8('rating')"], rows = 23.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it2::@id({type = INTEGER}), info => @it2::@info({type = VARCHAR})}
    %4 = dbq.scan  {pushdown = ["kind = Utf8('tv series') OR kind = Utf8('episode')"], rows = 2.0 : f64, table_identifier = "kind_type", total_rows = 7.0 : f64} strategy = full columns: {id => @kt1::@id({type = INTEGER}), kind => @kt1::@kind({type = VARCHAR})}
    %5 = dbq.scan  {pushdown = ["kind = Utf8('tv series') OR kind = Utf8('episode')"], rows = 2.0 : f64, table_identifier = "kind_type", total_rows = 7.0 : f64} strategy = full columns: {id => @kt2::@id({type = INTEGER}), kind => @kt2::@kind({type = VARCHAR})}
    %6 = dbq.scan  {pushdown = ["link = Utf8('sequel') OR link = Utf8('follows') OR link = Utf8('followed by')"], rows = 4.0 : f64, table_identifier = "link_type", total_rows = 18.0 : f64} strategy = full columns: {id => @lt::@id({type = INTEGER}), link => @lt::@link({type = VARCHAR})}
    %7 = dbq.scan  {rows = 2609129.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_id => @mc1::@company_id({type = INTEGER}), movie_id => @mc1::@movie_id({type = INTEGER})}
    %8 = dbq.scan  {rows = 2609129.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_id => @mc2::@company_id({type = INTEGER}), movie_id => @mc2::@movie_id({type = INTEGER})}
    %9 = dbq.scan  {rows = 1380035.0 : f64, table_identifier = "movie_info_idx", total_rows = 1380035.0 : f64} strategy = full columns: {info => @mi_idx1::@info({type = VARCHAR}), info_type_id => @mi_idx1::@info_type_id({type = INTEGER}), movie_id => @mi_idx1::@movie_id({type = INTEGER})}
    %10 = dbq.scan  {pushdown = ["info < Utf8('3.5')"], rows = 276007.0 : f64, table_identifier = "movie_info_idx", total_rows = 1380035.0 : f64} strategy = full columns: {info => @mi_idx2::@info({type = VARCHAR}), info_type_id => @mi_idx2::@info_type_id({type = INTEGER}), movie_id => @mi_idx2::@movie_id({type = INTEGER})}
    %11 = dbq.scan  {rows = 29997.0 : f64, table_identifier = "movie_link", total_rows = 29997.0 : f64} strategy = full columns: {link_type_id => @ml::@link_type_id({type = INTEGER}), linked_movie_id => @ml::@linked_movie_id({type = INTEGER}), movie_id => @ml::@movie_id({type = INTEGER})}
    %12 = dbq.scan  {rows = 2528312.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t1::@id({type = INTEGER}), kind_id => @t1::@kind_id({type = INTEGER}), title => @t1::@title({type = VARCHAR})}
    %13 = dbq.scan  {pushdown = ["(production_year >= Int32(2000)) AND (production_year <= Int32(2010))"], rows = 198654.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t2::@id({type = INTEGER}), kind_id => @t2::@kind_id({type = INTEGER}), production_year => @t2::@production_year({type = INTEGER}), title => @t2::@title({type = VARCHAR})}
    %14 = dbq.join inner %0, %7  on [@cn1::@id] = [@mc1::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 521832.0 : f64}
    %15 = dbq.join inner %14, %9  on [@mc1::@movie_id] = [@mi_idx1::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 521832.0 : f64}
    %16 = dbq.join inner %2, %15  on [@it1::@id] = [@mi_idx1::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 521832.0 : f64}
    %17 = dbq.join inner %11, %16  on [@ml::@movie_id,@ml::@movie_id] = [@mi_idx1::@movie_id,@mc1::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 29997.0 : f64}
    %18 = dbq.join inner %6, %17  on [@lt::@id] = [@ml::@link_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7058.0 : f64}
    %19 = dbq.join inner %18, %8  on [@ml::@linked_movie_id] = [@mc2::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7291.0 : f64}
    %20 = dbq.join inner %19, %1  on [@mc2::@company_id] = [@cn2::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7291.0 : f64}
    %21 = dbq.join inner %20, %10  on [@ml::@linked_movie_id,@mc2::@movie_id] = [@mi_idx2::@movie_id,@mi_idx2::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 7291.0 : f64}
    %22 = dbq.join inner %3, %21  on [@it2::@id] = [@mi_idx2::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7291.0 : f64}
    %23 = dbq.join inner %22, %12  on [@ml::@movie_id,@mi_idx1::@movie_id,@mc1::@movie_id] = [@t1::@id,@t1::@id,@t1::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 7291.0 : f64}
    %24 = dbq.join inner %4, %23  on [@kt1::@id] = [@t1::@kind_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2083.0 : f64}
    %25 = dbq.join inner %24, %13  on [@ml::@linked_movie_id,@mi_idx2::@movie_id,@mc2::@movie_id] = [@t2::@id,@t2::@id,@t2::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 2083.0 : f64}
    %26 = dbq.join inner %5, %25  on [@kt2::@id] = [@t2::@kind_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 595.0 : f64}
    %27 = dbq.aggregate %26 [] computes : [@out::@first_company({type = VARCHAR}),@out::@second_company({type = VARCHAR}),@out::@first_rating({type = VARCHAR}),@out::@second_rating({type = VARCHAR}),@out::@first_movie({type = VARCHAR}),@out::@second_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection min(cn1.name) AS first_company : VARCHAR
      duck.projection min(cn2.name) AS second_company : VARCHAR
      duck.projection min(mi_idx1.info) AS first_rating : VARCHAR
      duck.projection min(mi_idx2.info) AS second_rating : VARCHAR
      duck.projection min(t1.title) AS first_movie : VARCHAR
      duck.projection min(t2.title) AS second_movie : VARCHAR
      duck.aggregate min(@cn1::@name) : VARCHAR
      duck.aggregate min(@cn2::@name) : VARCHAR
      duck.aggregate min(@mi_idx1::@info) : VARCHAR
      duck.aggregate min(@mi_idx2::@info) : VARCHAR
      duck.aggregate min(@t1::@title) : VARCHAR
      duck.aggregate min(@t2::@title) : VARCHAR
      duck.projection @cn1::@name : VARCHAR
      duck.projection @cn2::@name : VARCHAR
      duck.projection @mi_idx1::@info : VARCHAR
      duck.projection @mi_idx2::@info : VARCHAR
      duck.projection @t1::@title : VARCHAR
      duck.projection @t2::@title : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %27 [@out::@first_company,@out::@second_company,@out::@first_rating,@out::@second_rating,@out::@first_movie,@out::@second_movie] => ["first_company", "second_company", "first_rating", "second_rating", "first_movie", "second_movie"] {result_id = 0 : i32, workers = 8}
    return
  }
}
