module {
  dbq.table @company_type {columns = {id = INTEGER, kind = VARCHAR}}
  dbq.table @info_type {columns = {id = INTEGER}}
  dbq.table @movie_companies {columns = {company_type_id = INTEGER, movie_id = INTEGER, note = VARCHAR}}
  dbq.table @movie_info {columns = {info = VARCHAR, info_type_id = INTEGER, movie_id = INTEGER}}
  dbq.table @title {columns = {id = INTEGER, production_year = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["kind = Utf8('production companies')"], rows = 1.0 : f64, table_identifier = "company_type", total_rows = 4.0 : f64} strategy = full columns: {id => @ct::@id({type = INTEGER}), kind => @ct::@kind({type = VARCHAR})}
    %1 = dbq.scan  {rows = 113.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it::@id({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(note NOT LIKE Utf8('%(TV)%')) AND (note LIKE Utf8('%(USA)%'))"], rows = 521826.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_type_id => @mc::@company_type_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER}), note => @mc::@note({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["info IN ([Utf8('Sweden'), Utf8('Norway'), Utf8('Germany'), Utf8('Denmark'), Utf8('Swedish'), Utf8('Denish'), Utf8('Norwegian'), Utf8('German'), Utf8('USA'), Utf8('American')])"], rows = 2967144.0 : f64, table_identifier = "movie_info", total_rows = 14835720.0 : f64} strategy = full columns: {info => @mi::@info({type = VARCHAR}), info_type_id => @mi::@info_type_id({type = INTEGER}), movie_id => @mi::@movie_id({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["production_year > Int32(1990)"], rows = 523722.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %5 = dbq.join inner %0, %2  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 260913.0 : f64}
    %6 = dbq.join inner %5, %3  on [@mc::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 306427.0 : f64}
    %7 = dbq.join inner %1, %6  on [@it::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 306427.0 : f64}
    %8 = dbq.join inner %7, %4  on [@mi::@movie_id,@mc::@movie_id] = [@t::@id,@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 306427.0 : f64}
    %9 = dbq.aggregate %8 [] computes : [@out::@american_movie({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection min(t.title) AS american_movie : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      duck.projection @t::@title : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %9 [@out::@american_movie] => ["american_movie"] {result_id = 0 : i32, workers = 8}
    return
  }
}
