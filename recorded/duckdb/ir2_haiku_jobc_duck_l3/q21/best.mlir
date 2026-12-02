module {
  dbq.table @cast_info {columns = {movie_id = INTEGER, note = VARCHAR, person_id = INTEGER}}
  dbq.table @char_name {columns = {name_pcode_nf = VARCHAR, surname_pcode = VARCHAR}}
  dbq.table @company_name {columns = {id = INTEGER, name = VARCHAR}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @keyword {columns = {id = INTEGER, keyword = VARCHAR}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_info {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_info_idx {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @name {columns = {gender = VARCHAR, id = INTEGER, name = VARCHAR, name_pcode_cf = VARCHAR, name_pcode_nf = VARCHAR}}
  dbq.table @title {columns = {id = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["note IN ('(writer)', '(head writer)', '(written by)', '(story)', '(story editor)')"], rows = 7248868.0 : f64, table_identifier = "cast_info", total_rows = 36244344.0 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), note => @ci::@note({type = VARCHAR}), person_id => @ci::@person_id({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["name LIKE 'Lionsgate%'"], rows = 46999.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {id => @cn::@id({type = INTEGER}), name => @cn::@name({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["info = 'genres'"], rows = 2.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it1::@id({type = INTEGER}), info => @it1::@info({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["info = 'votes'"], rows = 2.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it2::@id({type = INTEGER}), info => @it2::@info({type = VARCHAR})}
    %4 = dbq.scan  {pushdown = ["keyword IN ('murder', 'violence', 'blood', 'gore', 'death', 'female-nudity', 'hospital')"], rows = 26834.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %5 = dbq.scan  {rows = 2609129.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["info IN ('Horror', 'Thriller')"], rows = 14835720.0 : f64, table_identifier = "movie_info", total_rows = 14835720.0 : f64} strategy = full columns: {info => @mi::@info({type = VARCHAR}), info_type_id => @mi::@info_type_id({type = INTEGER}), movie_id => @mi::@movie_id({type = INTEGER})}
    %7 = dbq.scan  {rows = 1380035.0 : f64, table_identifier = "movie_info_idx", total_rows = 1380035.0 : f64} strategy = full columns: {info => @mi_idx::@info({type = VARCHAR}), info_type_id => @mi_idx::@info_type_id({type = INTEGER}), movie_id => @mi_idx::@movie_id({type = INTEGER})}
    %8 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %9 = dbq.scan  {pushdown = ["gender = 'm'"], rows = 2083746.0 : f64, table_identifier = "name", total_rows = 4167491.0 : f64} strategy = full columns: {gender => @n::@gender({type = VARCHAR}), id => @n::@id({type = INTEGER}), name => @n::@name({type = VARCHAR}), name_pcode_cf => @n::@name_pcode_cf({type = VARCHAR}), name_pcode_nf => @n::@name_pcode_nf({type = VARCHAR})}
    %10 = dbq.scan  {rows = 2528312.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %11 = dbq.scan  {rows = 3140339.0 : f64, table_identifier = "char_name", total_rows = 3140339.0 : f64} strategy = full columns: {name_pcode_nf => @c::@name_pcode_nf({type = VARCHAR}), surname_pcode => @c::@surname_pcode({type = VARCHAR})}
    %12 = dbq.join inner %3, %7  on [@it2::@id] = [@mi_idx::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 24425.0 : f64}
    %13 = dbq.join inner %12, %10  on [@mi_idx::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28413.0 : f64}
    %14 = dbq.join inner %13, %5  on [@t::@id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 34109.0 : f64}
    %15 = dbq.join inner %1, %14  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6875.0 : f64}
    %16 = dbq.join inner %15, %8  on [@mc::@movie_id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 14311.0 : f64}
    %17 = dbq.join inner %4, %16  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2862.0 : f64}
    %18 = dbq.join inner %17, %0  on [@mk::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 9546.0 : f64}
    %19 = dbq.join inner %18, %9  on [@ci::@person_id] = [@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4810.0 : f64}
    %20 = dbq.join inner %2, %6  on [@it1::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 52515.0 : f64}
    %21 = dbq.join inner %19, %20  on [@ci::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 116.0 : f64}
    %22 = dbq.join inner %21, %11  on [@n::@name_pcode_nf,@n::@name_pcode_cf] = [@c::@name_pcode_nf,@c::@surname_pcode] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 19345.0 : f64}
    %23 = dbq.aggregate %22 [] computes : [@out::@movie_budget({type = VARCHAR}),@out::@movie_votes({type = VARCHAR}),@out::@writer({type = VARCHAR}),@out::@violent_liongate_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection movie_budget : VARCHAR
      duck.projection movie_votes : VARCHAR
      duck.projection writer : VARCHAR
      duck.projection violent_liongate_movie : VARCHAR
      duck.aggregate min(@mi::@info) : VARCHAR
      duck.aggregate min(@mi_idx::@info) : VARCHAR
      duck.aggregate min(@n::@name) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %23 [@out::@movie_budget,@out::@movie_votes,@out::@writer,@out::@violent_liongate_movie] => ["movie_budget", "movie_votes", "writer", "violent_liongate_movie"] {result_id = 0 : i32, workers = 12}
    return
  }
}
