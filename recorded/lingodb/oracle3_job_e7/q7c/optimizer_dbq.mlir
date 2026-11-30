module {
  dbq.table @aka_name {columns = {name = !db.string, person_id = i32}, indexes = {aka_name.pk = ["id"]}}
  dbq.table @cast_info {columns = {movie_id = i32, person_id = i32}, indexes = {cast_info.pk = ["id"]}}
  dbq.table @info_type {columns = {id = i32, info = !db.string}, indexes = {info_type.pk = ["id"]}}
  dbq.table @link_type {columns = {id = i32, link = !db.string}, indexes = {link_type.pk = ["id"]}}
  dbq.table @movie_link {columns = {link_type_id = i32, linked_movie_id = i32}, indexes = {movie_link.pk = ["id"]}}
  dbq.table @name {columns = {gender = !db.nullable<!db.string>, id = i32, name = !db.string}, indexes = {name.pk = ["id"]}}
  dbq.table @person_info {columns = {info = !db.string, info_type_id = i32, person_id = i32}, indexes = {person_info.pk = ["id"]}}
  dbq.table @title {columns = {id = i32}, indexes = {title.pk = ["id"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 9.013430e+05 : f64, table_identifier = "aka_name", total_rows = 9.013430e+05 : f64} strategy = full columns: {name => @an::@name({type = !db.string}), person_id => @an::@person_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.filter %0 (%arg0: !tuples.tuple){
      %19 = db.constant("A%") : !db.string
      %20 = db.constant("%a%") : !db.string
      %21 = tuples.getcol %arg0 @an::@name : !db.string
      %22 = db.runtime_call "Like"(%21, %20) : (!db.string, !db.string) -> i1
      %23 = db.runtime_call "Like"(%21, %19) : (!db.string, !db.string) -> i1
      %24 = db.or %22, %23 : i1, i1
      tuples.return %24 : i1
    } attributes {evaluationCost = 2.002000e+03 : f64, rows = 717377.4853515625 : f64, selectivity = 0.7958984375 : f64}
    %2 = dbq.filter %1 (%arg0: !tuples.tuple){
      %19 = db.constant(true) : i1
      tuples.return %19 : i1
    } attributes {evaluationCost = 0.000000e+00 : f64, rows = 717377.4853515625 : f64, selectivity = 1.000000e+00 : f64}
    %3 = dbq.scan  {rows = 0x4181485BC0000000 : f64, table_identifier = "cast_info", total_rows = 0x4181485BC0000000 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = i32}), person_id => @ci::@person_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %4 = dbq.scan  {pushdown = ["info == 'mini biography'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it::@id({type = i32}), info => @it::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020000020003000000000000000000030004000E000000000000006D696E692062696F6772617068790400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.scan  {pushdown = ["note not null"], rows = 63672.46875 : f64, table_identifier = "person_info", total_rows = 0x41469C6800000000 : f64} strategy = full columns: {info => @pi::@info({type = !db.string}), info_type_id => @pi::@info_type_id({type = i32}), person_id => @pi::@person_id({type = i32})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.join inner %4, %5  on [@it::@id] = [@pi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 563.47317477876106 : f64}
    %7 = dbq.scan  {pushdown = ["name_pcode_cf not null", "name_pcode_cf >= 'A'", "name_pcode_cf <= 'F'", "name_pcode_cf not null", "name_pcode_cf not null"], rows = 1082570.904296875 : f64, table_identifier = "name", total_rows = 0x414FCBA180000000 : f64} strategy = full columns: {gender => @n::@gender({type = !db.nullable<!db.string>}), id => @n::@id({type = i32}), name => @n::@name({type = !db.string})} datasource: "0000FEFF00000500000000000000FEFF00000D000000000000006E616D655F70636F64655F636600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F63660000010000000000000000000100020005020003000000000000000000030004000100000000000000410400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F63660000010000000000000000000100020003020003000000000000000000030004000100000000000000460400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F636600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F636600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %8 = dbq.filter %7 (%arg0: !tuples.tuple){
      %19 = db.constant("A%") : !db.string
      %20 = db.constant("f") : !db.string
      %21 = db.constant("m") : !db.string
      %22 = tuples.getcol %arg0 @n::@gender : !db.nullable<!db.string>
      %23 = db.compare eq %22 : !db.nullable<!db.string>, %21 : !db.string
      %24 = db.compare eq %22 : !db.nullable<!db.string>, %20 : !db.string
      %25 = tuples.getcol %arg0 @n::@name : !db.string
      %26 = db.runtime_call "Like"(%25, %19) : (!db.string, !db.string) -> i1
      %27 = db.and %24, %26 : !db.nullable<i1>, i1
      %28 = db.or %23, %27 : !db.nullable<i1>, !db.nullable<i1>
      tuples.return %28 : !db.nullable<i1>
    } attributes {evaluationCost = 1.016000e+03 : f64, rows = 476168.4052734375 : f64, selectivity = 0.4326171875 : f64}
    %9 = dbq.join inner %6, %8  on [@pi::@person_id] = [@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 64.381212352651417 : f64}
    %10 = dbq.join inner %9, %3  on [@n::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 559.91837958295469 : f64}
    %11 = dbq.scan  {pushdown = ["production_year not null", "production_year >= 1980", "production_year <= 2010", "production_year not null", "production_year not null"], rows = 1572787.8359375 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32})} datasource: "0000FEFF00000500000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000502000300010000000000000003000400BC070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000302000300010000000000000003000400DA070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %12 = dbq.join inner %10, %11  on [@ci::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 348.30860136166223 : f64}
    %13 = dbq.scan  {pushdown = ["link in ('references', 'referenced in', 'features', 'featured in')"], rows = 4.000000e+00 : f64, table_identifier = "link_type", total_rows = 1.800000e+01 : f64} strategy = full columns: {id => @lt::@id({type = i32}), link => @lt::@link({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006C696E6B00000100000000000000000001000200070200030001000000000000000300040000000000000000000400050000000000000000000500060004000000000000000A000000000000007265666572656E6365730D000000000000007265666572656E63656420696E080000000000000066656174757265730B00000000000000666561747572656420696E0600FFFF0000FFFF0000"
    %14 = dbq.scan  {rows = 2.999700e+04 : f64, table_identifier = "movie_link", total_rows = 2.999700e+04 : f64} strategy = full columns: {link_type_id => @ml::@link_type_id({type = i32}), linked_movie_id => @ml::@linked_movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %15 = dbq.join inner %13, %14  on [@lt::@id] = [@ml::@link_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6.666000e+03 : f64}
    %16 = dbq.join inner %12, %15  on [@ci::@movie_id] = [@ml::@linked_movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 232182.51366768405 : f64}
    %17 = dbq.join inner %16, %2  on [@ci::@person_id] = [@an::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 16656250779.7528 : f64}
    %18 = dbq.aggregate %17 [] computes : [@tmp_attr_u_1::@min_0({type = !db.nullable<!db.string>}),@tmp_attr::@min_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %19 = relalg.aggrfn min @n::@name %arg0 : !db.nullable<!db.string>
      %20 = relalg.aggrfn min @pi::@info %arg0 : !db.nullable<!db.string>
      tuples.return %19, %20 : !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %18 [@tmp_attr_u_1::@min_0,@tmp_attr::@min_1] => ["cast_member_name", "cast_member_info"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>], ["cast_member_name", "cast_member_info"]> {result_id = 0 : i32}
    return
  }
}

