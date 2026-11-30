module {
  dbq.table @aka_name {columns = {person_id = i32}, indexes = {aka_name.pk = ["id"]}}
  dbq.table @cast_info {columns = {movie_id = i32, person_id = i32, person_role_id = i32, role_id = i32}, indexes = {cast_info.pk = ["id"]}}
  dbq.table @char_name {columns = {id = i32}, indexes = {char_name.pk = ["id"]}}
  dbq.table @company_name {columns = {id = i32}, indexes = {company_name.pk = ["id"]}}
  dbq.table @info_type {columns = {id = i32, info = !db.string}, indexes = {info_type.pk = ["id"]}}
  dbq.table @movie_companies {columns = {company_id = i32, movie_id = i32, note = !db.string}, indexes = {movie_companies.pk = ["id"]}}
  dbq.table @movie_info {columns = {info = !db.string, info_type_id = i32, movie_id = i32}, indexes = {movie_info.pk = ["id"]}}
  dbq.table @name {columns = {id = i32, name = !db.string}, indexes = {name.pk = ["id"]}}
  dbq.table @role_type {columns = {id = i32, role = !db.string}, indexes = {role_type.pk = ["id"]}}
  dbq.table @title {columns = {id = i32, title = !db.string}, indexes = {title.pk = ["id"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 9.013430e+05 : f64, table_identifier = "aka_name", total_rows = 9.013430e+05 : f64} strategy = full columns: {person_id => @an::@person_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {rows = 0x4147F57980000000 : f64, table_identifier = "char_name", total_rows = 0x4147F57980000000 : f64, virtual} strategy = full columns: {id => @chn::@id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.filter %0 (%arg0: !tuples.tuple){
      %24 = db.constant(true) : i1
      tuples.return %24 : i1
    } attributes {evaluationCost = 0.000000e+00 : f64, rows = 9.013430e+05 : f64, selectivity = 1.000000e+00 : f64}
    %3 = dbq.scan  {pushdown = ["note not null", "note in ('(voice)', '(voice: Japanese version)', '(voice) (uncredited)', '(voice: English version)')", "note not null", "person_role_id not null", "person_role_id not null", "note not null"], rows = 424738.40625 : f64, table_identifier = "cast_info", total_rows = 0x4181485BC0000000 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = i32}), person_id => @ci::@person_id({type = i32}), person_role_id => @ci::@person_role_id__notnull({type = i32}), role_id => @ci::@role_id({type = i32})} datasource: "0000FEFF00000600000000000000FEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F74650000010000000000000000000100020007020003000100000000000000030004000000000000000000040005000000000000000000050006000400000000000000070000000000000028766F69636529190000000000000028766F6963653A204A6170616E6573652076657273696F6E29140000000000000028766F696365292028756E637265646974656429180000000000000028766F6963653A20456E676C6973682076657273696F6E290600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E00000000000000706572736F6E5F726F6C655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E00000000000000706572736F6E5F726F6C655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {pushdown = ["country_code not null", "country_code == '[us]'", "country_code not null", "country_code not null"], rows = 80091.7509765625 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {id => @cn::@id({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200000200030000000000000000000300040004000000000000005B75735D0400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.scan  {pushdown = ["role == 'actress'"], rows = 1.000000e+00 : f64, table_identifier = "role_type", total_rows = 1.200000e+01 : f64} strategy = full columns: {id => @rt::@id({type = i32}), role => @rt::@role({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000726F6C650000010000000000000000000100020000020003000000000000000000030004000700000000000000616374726573730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.scan  {pushdown = ["gender not null", "gender == 'f'", "gender not null", "gender not null"], rows = 931987.7333984375 : f64, table_identifier = "name", total_rows = 0x414FCBA180000000 : f64} strategy = full columns: {id => @n::@id({type = i32}), name => @n::@name({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E6465720000010000000000000000000100020000020003000000000000000000030004000100000000000000660400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.filter %6 (%arg0: !tuples.tuple){
      %24 = db.constant("%Ang%") : !db.string
      %25 = tuples.getcol %arg0 @n::@name : !db.string
      %26 = db.runtime_call "Like"(%25, %24) : (!db.string, !db.string) -> i1
      tuples.return %26 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 4069.8154296875 : f64, selectivity = 0.0029296875 : f64}
    %8 = dbq.join inner %7, %3  on [@n::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 414.78359985351568 : f64}
    %9 = dbq.join inner %5, %8  on [@rt::@id] = [@ci::@role_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 34.565299987792969 : f64}
    %10 = dbq.join inner %1, %9  on [@chn::@id] = [@ci::@person_role_id__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "char_name.pk", nulls_equal = [0 : i8], rows = 34.565299987792969 : f64, table = "char_name"}
    %11 = dbq.join inner %10, %2  on [@ci::@person_id] = [@an::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3115519.118689728 : f64}
    %12 = dbq.scan  {pushdown = ["info == 'release dates'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it::@id({type = i32}), info => @it::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020000020003000000000000000000030004000D0000000000000072656C656173652064617465730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %13 = dbq.scan  {pushdown = ["note not null"], rows = 1342784.1630859375 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc::@company_id({type = i32}), movie_id => @mc::@movie_id({type = i32}), note => @mc::@note__notnull({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %14 = dbq.filter %13 (%arg0: !tuples.tuple){
      %24 = db.constant("%(worldwide)%") : !db.string
      %25 = db.constant("%(USA)%") : !db.string
      %26 = tuples.getcol %arg0 @mc::@note__notnull : !db.string
      %27 = db.as_nullable %26 : !db.string -> <!db.string>
      %28 = db.as_nullable %26 : !db.string -> <!db.string>
      %29 = db.runtime_call "Like"(%27, %25) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      %30 = db.runtime_call "Like"(%28, %24) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      %31 = db.or %29, %30 : !db.nullable<i1>, !db.nullable<i1>
      tuples.return %31 : !db.nullable<i1>
    } attributes {evaluationCost = 2.002000e+03 : f64, rows = 657378.205078125 : f64}
    %15 = dbq.scan  {rows = 0x416C4C0100000000 : f64, table_identifier = "movie_info", total_rows = 0x416C4C0100000000 : f64} strategy = full columns: {info => @mi::@info({type = !db.string}), info_type_id => @mi::@info_type_id({type = i32}), movie_id => @mi::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %16 = dbq.filter %15 (%arg0: !tuples.tuple){
      %24 = db.constant("USA:%200%") : !db.string
      %25 = db.constant("Japan:%200%") : !db.string
      %26 = tuples.getcol %arg0 @mi::@info : !db.string
      %27 = db.runtime_call "Like"(%26, %25) : (!db.string, !db.string) -> i1
      %28 = db.runtime_call "Like"(%26, %24) : (!db.string, !db.string) -> i1
      %29 = db.or %27, %28 : i1, i1
      tuples.return %29 : i1
    } attributes {evaluationCost = 2.002000e+03 : f64, rows = 507080.2734375 : f64, selectivity = 0.0341796875 : f64}
    %17 = dbq.join inner %12, %16  on [@it::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4487.436048119469 : f64}
    %18 = dbq.scan  {pushdown = ["production_year not null", "production_year >= 2005", "production_year <= 2009", "production_year not null", "production_year not null"], rows = 525908.6484375 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF00000500000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000502000300010000000000000003000400D5070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000302000300010000000000000003000400D9070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %19 = dbq.join inner %18, %14  on [@t::@id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 136739.80242347717 : f64}
    %20 = dbq.join inner %4, %19  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 46603.702193157747 : f64}
    %21 = dbq.join inner %17, %20  on [@mi::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 20913113.319740042 : f64}
    %22 = dbq.join inner %11, %21  on [@ci::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6515520437897.4912 : f64}
    %23 = dbq.aggregate %22 [] computes : [@tmp_attr_u_1::@min_0({type = !db.nullable<!db.string>}),@tmp_attr::@min_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %24 = relalg.aggrfn min @n::@name %arg0 : !db.nullable<!db.string>
      %25 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %24, %25 : !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %23 [@tmp_attr_u_1::@min_0,@tmp_attr::@min_1] => ["voicing_actress", "voiced_movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>], ["voicing_actress", "voiced_movie"]> {result_id = 0 : i32}
    return
  }
}

