module {
  dbq.table @aka_name {columns = {name = VARCHAR, person_id = INTEGER}}
  dbq.table @cast_info {columns = {movie_id = INTEGER, person_id = INTEGER}}
  dbq.table @info_type {columns = {id = INTEGER, info = VARCHAR}}
  dbq.table @link_type {columns = {id = INTEGER, link = VARCHAR}}
  dbq.table @movie_link {columns = {link_type_id = INTEGER, linked_movie_id = INTEGER}}
  dbq.table @name {columns = {gender = VARCHAR, id = INTEGER, name = VARCHAR, name_pcode_cf = VARCHAR}}
  dbq.table @person_info {columns = {info = VARCHAR, info_type_id = INTEGER, note = VARCHAR, person_id = INTEGER}}
  dbq.table @title {columns = {id = INTEGER, production_year = INTEGER}}
  func.func @main() {
    %3 = dbq.scan  {pushdown = ["link IN ([Utf8('references'), Utf8('referenced in'), Utf8('features'), Utf8('featured in')])"], rows = 4.0 : f64, table_identifier = "link_type", total_rows = 18.0 : f64} strategy = full columns: {id => @lt::@id({type = INTEGER}), link => @lt::@link({type = VARCHAR})}
    %4 = dbq.scan  {rows = 29997.0 : f64, table_identifier = "movie_link", total_rows = 29997.0 : f64} strategy = full columns: {link_type_id => @ml::@link_type_id({type = INTEGER}), linked_movie_id => @ml::@linked_movie_id({type = INTEGER})}
    %16 = dbq.join inner %3, %4  on [@lt::@id] = [@ml::@link_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %7 = dbq.scan  {pushdown = ["(production_year >= Int32(1980)) AND (production_year <= Int32(2010))"], rows = 559841.0 : f64, table_identifier = "title", total_rows = 2528312.0 : f64} strategy = full columns: {id => @t::@id({type = INTEGER}), production_year => @t::@production_year({type = INTEGER})}
    %17 = dbq.join inner %16, %7  on [@ml::@linked_movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %1 = dbq.scan  {rows = 36244344.0 : f64, table_identifier = "cast_info", total_rows = 36244344.0 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = INTEGER}), person_id => @ci::@person_id({type = INTEGER})}
    %18 = dbq.join inner %17, %1  on [@ml::@linked_movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %0 = dbq.scan  {pushdown = ["name LIKE Utf8('%a%') OR name LIKE Utf8('A%')"], rows = 180269.0 : f64, table_identifier = "aka_name", total_rows = 901343.0 : f64} strategy = full columns: {name => @an::@name({type = VARCHAR}), person_id => @an::@person_id({type = INTEGER})}
    %19 = dbq.join inner %18, %0  on [@ci::@person_id] = [@an::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %5 = dbq.scan  {pushdown = ["(name_pcode_cf >= Utf8('A')) AND (name_pcode_cf <= Utf8('F')) AND (gender = Utf8('m') OR gender = Utf8('f') AND name LIKE Utf8('A%'))"], rows = 833499.0 : f64, table_identifier = "name", total_rows = 4167491.0 : f64} strategy = full columns: {gender => @n::@gender({type = VARCHAR}), id => @n::@id({type = INTEGER}), name => @n::@name({type = VARCHAR}), name_pcode_cf => @n::@name_pcode_cf({type = VARCHAR})}
    %20 = dbq.join inner %19, %5  on [@an::@person_id] = [@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %6 = dbq.scan  {pushdown = ["note IS NOT NULL"], rows = 592733.0 : f64, table_identifier = "person_info", total_rows = 2963664.0 : f64} strategy = full columns: {info => @pi::@info({type = VARCHAR}), info_type_id => @pi::@info_type_id({type = INTEGER}), note => @pi::@note({type = VARCHAR}), person_id => @pi::@person_id({type = INTEGER})}
    %21 = dbq.join inner %20, %6  on [@an::@person_id] = [@pi::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %2 = dbq.scan  {pushdown = ["info = Utf8('mini biography')"], rows = 23.0 : f64, table_identifier = "info_type", total_rows = 113.0 : f64} strategy = full columns: {id => @it::@id({type = INTEGER}), info => @it::@info({type = VARCHAR})}
    %22 = dbq.join inner %21, %2  on [@pi::@info_type_id] = [@it::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %15 = dbq.aggregate %22 [] computes : [@out::@cast_member_name({type = VARCHAR}),@out::@cast_member_info({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection min(n.name) AS cast_member_name : VARCHAR
      duck.projection min(pi.info) AS cast_member_info : VARCHAR
      duck.aggregate min(@n::@name) : VARCHAR
      duck.aggregate min(@pi::@info) : VARCHAR
      duck.projection @n::@name : VARCHAR
      duck.projection @pi::@info : VARCHAR
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %15 [@out::@cast_member_name,@out::@cast_member_info] => ["cast_member_name", "cast_member_info"] {result_id = 0 : i32, workers = 8}
    return
  }
}
