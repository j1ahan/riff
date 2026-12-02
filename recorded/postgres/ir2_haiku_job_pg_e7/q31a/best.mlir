module {
  dbq.table @cast_info {columns = {movie_id = INTEGER, note = VARCHAR, person_id = INTEGER}}
  dbq.table @company_name {columns = {id = INTEGER, name = VARCHAR}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @keyword {columns = {id = INTEGER, keyword = VARCHAR}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_info {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_info_idx {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_keyword {columns = {keyword_id = INTEGER, movie_id = INTEGER}}
  dbq.table @name {columns = {gender = VARCHAR, id = INTEGER, name = VARCHAR}}
  dbq.table @title {columns = {id = INTEGER, title = VARCHAR}}
  func.func @main() {
    %1 = dbq.scan  {pushdown = ["name LIKE 'Lionsgate%'"], rows = 23.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {id => @cn::@id({type = INTEGER}), name => @cn::@name({type = VARCHAR})}
    %5 = dbq.scan  {rows = 2609129.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER})}
    %22 = dbq.join inner %1, %5  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %7 = dbq.scan  {rows = 1380035.0 : f64, table_identifier = "movie_info_idx", total_rows = 1380035.0 : f64} strategy = full columns: {info => @mi_idx::@info({type = VARCHAR}), info_type_id => @mi_idx::@info_type_id({type = INTEGER}), movie_id => @mi_idx::@movie_id({type = INTEGER})}
    %23 = dbq.join inner %22, %7  on [@mc::@movie_id] = [@mi_idx::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %3 = dbq.scan  {pushdown = ["info = 'votes'"], rows = 1.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it2::@id({type = INTEGER}), info => @it2::@info({type = VARCHAR})}
    %24 = dbq.join inner %23, %3  on [@mi_idx::@info_type_id] = [@it2::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %6 = dbq.scan  {pushdown = ["info = ANY ('{Horror,Thriller}')"], rows = 78467.0 : f64, table_identifier = "movie_info", total_rows = 14898788.0 : f64} strategy = full columns: {info => @mi::@info({type = VARCHAR}), info_type_id => @mi::@info_type_id({type = INTEGER}), movie_id => @mi::@movie_id({type = INTEGER})}
    %25 = dbq.join inner %24, %6  on [@mi_idx::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %2 = dbq.scan  {pushdown = ["info = 'genres'"], rows = 1.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it1::@id({type = INTEGER}), info => @it1::@info({type = VARCHAR})}
    %26 = dbq.join inner %25, %2  on [@mi::@info_type_id] = [@it1::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %8 = dbq.scan  {rows = 4523930.0 : f64, table_identifier = "movie_keyword", total_rows = 4523930.0 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = INTEGER}), movie_id => @mk::@movie_id({type = INTEGER})}
    %27 = dbq.join inner %26, %8  on [@mi_idx::@movie_id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %4 = dbq.scan  {pushdown = ["keyword = ANY ('{murder,violence,blood,gore,death,female-nudity,hospital}')"], rows = 7.0 : f64, table_identifier = "keyword", total_rows = 134170.0 : f64} strategy = full columns: {id => @k::@id({type = INTEGER}), keyword => @k::@keyword({type = VARCHAR})}
    %28 = dbq.join inner %27, %4  on [@mk::@keyword_id] = [@k::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %10 = dbq.scan  {rows = 2528061.0 : f64, table_identifier = "title", total_rows = 2528061.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %29 = dbq.join inner %28, %10  on [@mi_idx::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %0 = dbq.scan  {pushdown = ["note = ANY ('{(writer),'(head writer)','(written by)',(story),'(story editor)'}')"], rows = 1193664.0 : f64, table_identifier = "cast_info", total_rows = 36208200.0 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), note => @ci::@note({type = VARCHAR}), person_id => @ci::@person_id({type = INTEGER})}
    %30 = dbq.join inner %29, %0  on [@mi_idx::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %9 = dbq.scan  {pushdown = ["gender = 'm'"], rows = 1752672.0 : f64, table_identifier = "name", total_rows = 4167737.0 : f64} strategy = full columns: {gender => @n::@gender({type = VARCHAR}), id => @n::@id({type = INTEGER}), name => @n::@name({type = VARCHAR})}
    %31 = dbq.join inner %30, %9  on [@ci::@person_id] = [@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %21 = dbq.aggregate %31 [] computes : [@out::@movie_budget({type = VARCHAR}),@out::@movie_votes({type = VARCHAR}),@out::@writer({type = VARCHAR}),@out::@violent_liongate_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate min(@mi::@info) : VARCHAR
      duck.aggregate min(@mi_idx::@info) : VARCHAR
      duck.aggregate min(@n::@name) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %21 [@out::@movie_budget,@out::@movie_votes,@out::@writer,@out::@violent_liongate_movie] => ["movie_budget", "movie_votes", "writer", "violent_liongate_movie"] {result_id = 0 : i32, workers = 2}
    return
  }
}
