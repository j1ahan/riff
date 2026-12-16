module {
  dbq.table @company_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @movie_companies {columns = {company_type_id = INTEGER, movie_id = INTEGER, note = VARCHAR}}
  dbq.table @movie_info_idx {columns = {info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @title {columns = {id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["kind = Utf8('production companies')"], rows = 1.0 : f64, table_identifier = "company_type", total_rows = 4.0 : f64} strategy = full columns: {id => @ct::@id({type = INTEGER}), kind => @ct::@kind({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["info = Utf8('top 250 rank')"], rows = 23.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it::@id({type = INTEGER}), info => @it::@info({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["(note NOT LIKE Utf8('%(as Metro-Goldwyn-Mayer Pictures)%')) AND (note LIKE Utf8('%(co-production)%'))"], rows = 521826.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_type_id => @mc::@company_type_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER}), note => @mc::@note({type = VARCHAR})}
    %3 = dbq.scan  {rows = 1380035.0 : f64, table_identifier = "movie_info_idx", total_rows = 1380035.0 : f64} strategy = full columns: {info_type_id => @mi_idx::@info_type_id({type = INTEGER}), movie_id => @mi_idx::@movie_id({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["production_year > Int32(2010)"], rows = 162535.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %5 = dbq.join inner %0, %2  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 260913.0 : f64}
    %6 = dbq.join inner %5, %3  on [@mc::@movie_id] = [@mi_idx::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 260913.0 : f64}
    %7 = dbq.join inner %1, %6  on [@it::@id] = [@mi_idx::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 260913.0 : f64}
    %8 = dbq.join inner %4, %7  on [@t::@id,@t::@id] = [@mc::@movie_id,@mi_idx::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 162535.0 : f64}
    %9 = dbq.aggregate %8 [] computes : [@out::@production_note({type = VARCHAR}),@out::@movie_title({type = VARCHAR}),@out::@movie_year({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection min(mc.note) AS production_note : VARCHAR
      duck.projection min(t.title) AS movie_title : VARCHAR
      duck.projection min(t.production_year) AS movie_year : INTEGER
      duck.aggregate min(@mc::@note) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      duck.aggregate min(@t::@production_year) : INTEGER
      duck.projection @mc::@note : VARCHAR
      duck.projection @t::@title : VARCHAR
      duck.projection @t::@production_year : INTEGER
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %9 [@out::@production_note,@out::@movie_title,@out::@movie_year] => ["production_note", "movie_title", "movie_year"] {result_id = 0 : i32, workers = 8}
    return
  }
}
