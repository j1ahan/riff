module {
  dbq.table @aka_name {columns = {name = !db.string, person_id = i32}, indexes = {aka_name.pk = ["id"]}}
  dbq.table @cast_info {columns = {movie_id = i32, person_id = i32}, indexes = {cast_info.pk = ["id"]}}
  dbq.table @info_type {columns = {id = i32, info = !db.string}, indexes = {info_type.pk = ["id"]}}
  dbq.table @link_type {columns = {id = i32, link = !db.string}, indexes = {link_type.pk = ["id"]}}
  dbq.table @movie_link {columns = {link_type_id = i32, linked_movie_id = i32}, indexes = {movie_link.pk = ["id"]}}
  dbq.table @name {columns = {gender = !db.nullable<!db.string>, id = i32, name = !db.string}, indexes = {name.pk = ["id"]}}
  dbq.table @person_info {columns = {info_type_id = i32, person_id = i32}, indexes = {person_info.pk = ["id"]}}
  dbq.table @title {columns = {id = i32, title = !db.string}, indexes = {title.pk = ["id"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 9.013430e+05 : f64, table_identifier = "aka_name", total_rows = 9.013430e+05 : f64} strategy = full columns: {name => @an::@name({type = !db.string}), person_id => @an::@person_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {rows = 0x4181485BC0000000 : f64, table_identifier = "cast_info", total_rows = 0x4181485BC0000000 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = i32}), person_id => @ci::@person_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.filter %0 (%arg0: !tuples.tuple){
      %18 = db.constant("%a%") : !db.string
      %19 = tuples.getcol %arg0 @an::@name : !db.string
      %20 = db.runtime_call "Like"(%19, %18) : (!db.string, !db.string) -> i1
      tuples.return %20 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 6.746920e+05 : f64, selectivity = 0.77734375 : f64}
    %3 = dbq.scan  {pushdown = ["info == 'mini biography'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it::@id({type = i32}), info => @it::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020000020003000000000000000000030004000E000000000000006D696E692062696F6772617068790400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {pushdown = ["link == 'features'"], rows = 1.000000e+00 : f64, table_identifier = "link_type", total_rows = 1.800000e+01 : f64} strategy = full columns: {id => @lt::@id({type = i32}), link => @lt::@link({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006C696E6B000001000000000000000000010002000002000300000000000000000003000400080000000000000066656174757265730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.scan  {pushdown = ["note not null", "note == 'Volker Boehm'", "note not null", "note not null"], rows = 2894.203125 : f64, table_identifier = "person_info", total_rows = 0x41469C6800000000 : f64} strategy = full columns: {info_type_id => @pi::@info_type_id({type = i32}), person_id => @pi::@person_id({type = i32})} datasource: "0000FEFF00000400000000000000FEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F74650000010000000000000000000100020000020003000000000000000000030004000C00000000000000566F6C6B657220426F65686D0400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.join inner %3, %5  on [@it::@id] = [@pi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0.5663716814159292 : f64}
    %7 = dbq.scan  {pushdown = ["name_pcode_cf not null", "name_pcode_cf >= 'A'", "name_pcode_cf <= 'F'", "name_pcode_cf not null", "name_pcode_cf not null"], rows = 1082570.904296875 : f64, table_identifier = "name", total_rows = 0x414FCBA180000000 : f64} strategy = full columns: {gender => @n::@gender({type = !db.nullable<!db.string>}), id => @n::@id({type = i32}), name => @n::@name({type = !db.string})} datasource: "0000FEFF00000500000000000000FEFF00000D000000000000006E616D655F70636F64655F636600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F63660000010000000000000000000100020005020003000000000000000000030004000100000000000000410400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F63660000010000000000000000000100020003020003000000000000000000030004000100000000000000460400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F636600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F636600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %8 = dbq.filter %7 (%arg0: !tuples.tuple){
      %18 = db.constant("B%") : !db.string
      %19 = db.constant("f") : !db.string
      %20 = db.constant("m") : !db.string
      %21 = tuples.getcol %arg0 @n::@gender : !db.nullable<!db.string>
      %22 = db.compare eq %21 : !db.nullable<!db.string>, %20 : !db.string
      %23 = db.compare eq %21 : !db.nullable<!db.string>, %19 : !db.string
      %24 = tuples.getcol %arg0 @n::@name : !db.string
      %25 = db.runtime_call "Like"(%24, %18) : (!db.string, !db.string) -> i1
      %26 = db.and %23, %25 : !db.nullable<i1>, i1
      %27 = db.or %22, %26 : !db.nullable<i1>, !db.nullable<i1>
      tuples.return %27 : !db.nullable<i1>
    } attributes {evaluationCost = 1.016000e+03 : f64, rows = 5.432910e+05 : f64, selectivity = 0.44140625 : f64}
    %9 = dbq.join inner %6, %8  on [@pi::@person_id] = [@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0.073834505501785525 : f64}
    %10 = dbq.join inner %9, %1  on [@n::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0.64213293237504465 : f64}
    %11 = dbq.scan  {pushdown = ["production_year not null", "production_year >= 1980", "production_year <= 1995", "production_year not null", "production_year not null"], rows = 382703.4765625 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF00000500000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000502000300010000000000000003000400BC070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000302000300010000000000000003000400CB070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %12 = dbq.join inner %10, %11  on [@ci::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0.086399397595287655 : f64}
    %13 = dbq.scan  {rows = 2.999700e+04 : f64, table_identifier = "movie_link", total_rows = 2.999700e+04 : f64} strategy = full columns: {link_type_id => @ml::@link_type_id({type = i32}), linked_movie_id => @ml::@linked_movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %14 = dbq.join inner %12, %13  on [@ci::@movie_id] = [@ml::@linked_movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 259.17227296658439 : f64}
    %15 = dbq.join inner %4, %14  on [@lt::@id] = [@ml::@link_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 14.398459609254687 : f64}
    %16 = dbq.join inner %15, %2  on [@ci::@person_id] = [@an::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 971452.55106872646 : f64}
    %17 = dbq.aggregate %16 [] computes : [@tmp_attr_u_1::@min_0({type = !db.nullable<!db.string>}),@tmp_attr::@min_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %18 = relalg.aggrfn min @n::@name %arg0 : !db.nullable<!db.string>
      %19 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %18, %19 : !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %17 [@tmp_attr_u_1::@min_0,@tmp_attr::@min_1] => ["of_person", "biography_movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>], ["of_person", "biography_movie"]> {result_id = 0 : i32}
    return
  }
}

