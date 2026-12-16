module {
  dbq.table @cast_info {columns = {movie_id = INTEGER, note = VARCHAR, person_id = INTEGER}}
  dbq.table @company_name {columns = {name_pcode_nf = VARCHAR, name_pcode_sf = VARCHAR}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @movie_info {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @movie_info_idx {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @name {columns = {gender = VARCHAR, id = INTEGER, name = VARCHAR, surname_pcode = VARCHAR}}
  dbq.table @title {columns = {id = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["note = Utf8('(producer)') OR note = Utf8('(executive producer)')"], rows = 7248869.0 : f64, table_identifier = "cast_info", total_rows = 36244344.0 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), note => @ci::@note({type = VARCHAR}), person_id => @ci::@person_id({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["name_pcode_nf = name_pcode_sf"], rows = 234997.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {name_pcode_nf => @cn::@name_pcode_nf({type = VARCHAR}), name_pcode_sf => @cn::@name_pcode_sf({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["info = Utf8('budget')"], rows = 23.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it1::@id({type = INTEGER}), info => @it1::@info({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["info = Utf8('votes')"], rows = 23.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it2::@id({type = INTEGER}), info => @it2::@info({type = VARCHAR})}
    %4 = dbq.scan  {rows = 14835720.0 : f64, table_identifier = "movie_info", total_rows = 14835720.0 : f64} strategy = full columns: {info => @mi::@info({type = VARCHAR}), info_type_id => @mi::@info_type_id({type = INTEGER}), movie_id => @mi::@movie_id({type = INTEGER})}
    %5 = dbq.scan  {rows = 1380035.0 : f64, table_identifier = "movie_info_idx", total_rows = 1380035.0 : f64} strategy = full columns: {info => @mi_idx::@info({type = VARCHAR}), info_type_id => @mi_idx::@info_type_id({type = INTEGER}), movie_id => @mi_idx::@movie_id({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["(gender = Utf8('m')) AND (name LIKE Utf8('%Tim%'))"], rows = 833499.0 : f64, table_identifier = "name", total_rows = 4167491.0 : f64} strategy = full columns: {gender => @n::@gender({type = VARCHAR}), id => @n::@id({type = INTEGER}), name => @n::@name({type = VARCHAR}), surname_pcode => @n::@surname_pcode({type = VARCHAR})}
    %7 = dbq.scan  {rows = 2528312.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %8 = dbq.join inner %0, %4  on [@ci::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 42566859.0 : f64}
    %9 = dbq.join inner %2, %8  on [@it1::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8900343.0 : f64}
    %10 = dbq.join inner %5, %9  on [@mi_idx::@movie_id,@mi_idx::@movie_id] = [@ci::@movie_id,@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 4861715.0 : f64}
    %11 = dbq.join inner %3, %10  on [@it2::@id] = [@mi_idx::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4861715.0 : f64}
    %12 = dbq.join inner %6, %11  on [@n::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 997614.0 : f64}
    %13 = dbq.join inner %12, %7  on [@mi::@movie_id,@mi_idx::@movie_id,@ci::@movie_id] = [@t::@id,@t::@id,@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 997614.0 : f64}
    %14 = dbq.join inner %1, %13  on [@cn::@name_pcode_nf] = [@n::@surname_pcode] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1110688.0 : f64}
    %15 = dbq.aggregate %14 [] computes : [@out::@movie_budget({type = VARCHAR}),@out::@movie_votes({type = VARCHAR}),@out::@movie_title({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection min(mi.info) AS movie_budget : VARCHAR
      duck.projection min(mi_idx.info) AS movie_votes : VARCHAR
      duck.projection min(t.title) AS movie_title : VARCHAR
      duck.aggregate min(@mi::@info) : VARCHAR
      duck.aggregate min(@mi_idx::@info) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      duck.projection @mi::@info : VARCHAR
      duck.projection @mi_idx::@info : VARCHAR
      duck.projection @t::@title : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %15 [@out::@movie_budget,@out::@movie_votes,@out::@movie_title] => ["movie_budget", "movie_votes", "movie_title"] {result_id = 0 : i32, workers = 8}
    return
  }
}
