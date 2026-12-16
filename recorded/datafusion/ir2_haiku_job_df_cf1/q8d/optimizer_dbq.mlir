module {
  dbq.table @aka_name {columns = {name = VARCHAR, person_id = INTEGER}}
  dbq.table @cast_info {columns = {movie_id = INTEGER, person_id = INTEGER, role_id = INTEGER}}
  dbq.table @company_name {columns = {country_code = VARCHAR, id = INTEGER}}
  dbq.table @movie_companies {columns = {company_id = INTEGER, movie_id = INTEGER}}
  dbq.table @name {columns = {id = INTEGER}}
  dbq.table @role_type {columns = {id = INTEGER, role = VARCHAR}}
  dbq.table @title {columns = {id = INTEGER, title = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {rows = 901343.0 : f64, table_identifier = "aka_name", total_rows = 901343.0 : f64} strategy = full columns: {name => @an1::@name({type = VARCHAR}), person_id => @an1::@person_id({type = INTEGER})}
    %1 = dbq.scan  {rows = 36244344.0 : f64, table_identifier = "cast_info", total_rows = 36244344.0 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), person_id => @ci::@person_id({type = INTEGER}), role_id => @ci::@role_id({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["country_code = Utf8('[us]')"], rows = 47000.0 : f64, table_identifier = "company_name", total_rows = 234997.0 : f64} strategy = full columns: {country_code => @cn::@country_code({type = VARCHAR}), id => @cn::@id({type = INTEGER})}
    %3 = dbq.scan  {rows = 2609129.0 : f64, table_identifier = "movie_companies", total_rows = 2609129.0 : f64} strategy = full columns: {company_id => @mc::@company_id({type = INTEGER}), movie_id => @mc::@movie_id({type = INTEGER})}
    %4 = dbq.scan  {rows = 4167491.0 : f64, table_identifier = "name", total_rows = 4167491.0 : f64} strategy = full columns: {id => @n1::@id({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["role = Utf8('costume designer')"], rows = 3.0 : f64, table_identifier = "role_type", total_rows = 12.0 : f64} strategy = full columns: {id => @rt::@id({type = INTEGER}), role => @rt::@role({type = VARCHAR})}
    %6 = dbq.scan  {rows = 2528312.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), title => @t::@title({type = VARCHAR})}
    %7 = dbq.join inner %0, %1  on [@an1::@person_id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8042634.0 : f64}
    %8 = dbq.join inner %3, %7  on [@mc::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8307394.0 : f64}
    %9 = dbq.join inner %2, %8  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1661500.0 : f64}
    %10 = dbq.join inner %9, %4  on [@an1::@person_id,@ci::@person_id] = [@n1::@id,@n1::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 1661500.0 : f64}
    %11 = dbq.join inner %5, %10  on [@rt::@id] = [@ci::@role_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 453136.0 : f64}
    %12 = dbq.join inner %11, %6  on [@ci::@movie_id,@mc::@movie_id] = [@t::@id,@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 453136.0 : f64}
    %13 = dbq.aggregate %12 [] computes : [@out::@costume_designer_pseudo({type = VARCHAR}),@out::@movie_with_costumes({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection min(an1.name) AS costume_designer_pseudo : VARCHAR
      duck.projection min(t.title) AS movie_with_costumes : VARCHAR
      duck.aggregate min(@an1::@name) : VARCHAR
      duck.aggregate min(@t::@title) : VARCHAR
      duck.projection @an1::@name : VARCHAR
      duck.projection @t::@title : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %13 [@out::@costume_designer_pseudo,@out::@movie_with_costumes] => ["costume_designer_pseudo", "movie_with_costumes"] {result_id = 0 : i32, workers = 8}
    return
  }
}
