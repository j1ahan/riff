module {
  dbq.table @aka_name {columns = {name = !db.string, person_id = i32}, indexes = {aka_name.pk = ["id"]}}
  dbq.table @cast_info {columns = {movie_id = i32, person_id = i32, person_role_id = i32, role_id = i32}, indexes = {cast_info.pk = ["id"]}}
  dbq.table @char_name {columns = {id = i32, name = !db.string}, indexes = {char_name.pk = ["id"]}}
  dbq.table @company_name {columns = {id = i32}, indexes = {company_name.pk = ["id"]}}
  dbq.table @movie_companies {columns = {company_id = i32, movie_id = i32, note = !db.string}, indexes = {movie_companies.pk = ["id"]}}
  dbq.table @name {columns = {id = i32, name = !db.string}, indexes = {name.pk = ["id"]}}
  dbq.table @role_type {columns = {id = i32, role = !db.string}, indexes = {role_type.pk = ["id"]}}
  dbq.table @title {columns = {id = i32, title = !db.string}, indexes = {title.pk = ["id"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 9.013430e+05 : f64, table_identifier = "aka_name", total_rows = 9.013430e+05 : f64} strategy = full columns: {name => @an::@name({type = !db.string}), person_id => @an::@person_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {rows = 0x4147F57980000000 : f64, table_identifier = "char_name", total_rows = 0x4147F57980000000 : f64, virtual} strategy = full columns: {id => @chn::@id({type = i32}), name => @chn::@name({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.scan  {pushdown = ["note not null", "note in ('(voice)', '(voice: Japanese version)', '(voice) (uncredited)', '(voice: English version)')", "note not null", "person_role_id not null", "person_role_id not null", "note not null"], rows = 424738.40625 : f64, table_identifier = "cast_info", total_rows = 0x4181485BC0000000 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = i32}), person_id => @ci::@person_id({type = i32}), person_role_id => @ci::@person_role_id__notnull({type = i32}), role_id => @ci::@role_id({type = i32})} datasource: "0000FEFF00000600000000000000FEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F74650000010000000000000000000100020007020003000100000000000000030004000000000000000000040005000000000000000000050006000400000000000000070000000000000028766F69636529190000000000000028766F6963653A204A6170616E6573652076657273696F6E29140000000000000028766F696365292028756E637265646974656429180000000000000028766F6963653A20456E676C6973682076657273696F6E290600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E00000000000000706572736F6E5F726F6C655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E00000000000000706572736F6E5F726F6C655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.scan  {pushdown = ["country_code not null", "country_code == '[us]'", "country_code not null", "country_code not null"], rows = 80091.7509765625 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {id => @cn::@id({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200000200030000000000000000000300040004000000000000005B75735D0400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {pushdown = ["role == 'actress'"], rows = 1.000000e+00 : f64, table_identifier = "role_type", total_rows = 1.200000e+01 : f64} strategy = full columns: {id => @rt::@id({type = i32}), role => @rt::@role({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000726F6C650000010000000000000000000100020000020003000000000000000000030004000700000000000000616374726573730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.scan  {pushdown = ["gender not null", "gender == 'f'", "gender not null", "gender not null"], rows = 931987.7333984375 : f64, table_identifier = "name", total_rows = 0x414FCBA180000000 : f64} strategy = full columns: {id => @n::@id({type = i32}), name => @n::@name({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E6465720000010000000000000000000100020000020003000000000000000000030004000100000000000000660400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.filter %5 (%arg0: !tuples.tuple){
      %18 = db.constant("%Ang%") : !db.string
      %19 = tuples.getcol %arg0 @n::@name : !db.string
      %20 = db.runtime_call "Like"(%19, %18) : (!db.string, !db.string) -> i1
      tuples.return %20 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 4069.8154296875 : f64, selectivity = 0.0029296875 : f64}
    %7 = dbq.join inner %6, %2  on [@n::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 414.78359985351568 : f64}
    %8 = dbq.join inner %4, %7  on [@rt::@id] = [@ci::@role_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 34.565299987792969 : f64}
    %9 = dbq.scan  {pushdown = ["production_year not null", "production_year >= 2005", "production_year <= 2015", "production_year not null", "production_year not null"], rows = 1098729.3359375 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF00000500000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000502000300010000000000000003000400D5070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000302000300010000000000000003000400DF070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %10 = dbq.join inner %8, %9  on [@ci::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 15.021053217351437 : f64}
    %11 = dbq.join inner %1, %10  on [@chn::@id] = [@ci::@person_role_id__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "char_name.pk", nulls_equal = [0 : i8], rows = 15.021053217351438 : f64, table = "char_name"}
    %12 = dbq.scan  {pushdown = ["note not null"], rows = 1342784.1630859375 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc::@company_id({type = i32}), movie_id => @mc::@movie_id({type = i32}), note => @mc::@note__notnull({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %13 = dbq.filter %12 (%arg0: !tuples.tuple){
      %18 = db.constant("%(worldwide)%") : !db.string
      %19 = db.constant("%(USA)%") : !db.string
      %20 = tuples.getcol %arg0 @mc::@note__notnull : !db.string
      %21 = db.as_nullable %20 : !db.string -> <!db.string>
      %22 = db.as_nullable %20 : !db.string -> <!db.string>
      %23 = db.runtime_call "Like"(%21, %19) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      %24 = db.runtime_call "Like"(%22, %18) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      %25 = db.or %23, %24 : !db.nullable<i1>, !db.nullable<i1>
      tuples.return %25 : !db.nullable<i1>
    } attributes {evaluationCost = 2.002000e+03 : f64, rows = 657378.205078125 : f64}
    %14 = dbq.join inner %3, %13  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 224047.84528541562 : f64}
    %15 = dbq.join inner %11, %14  on [@ci::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 336543.46072651498 : f64}
    %16 = dbq.join inner %15, %0  on [@ci::@person_id] = [@an::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 30334109252.161922 : f64}
    %17 = dbq.aggregate %16 [] computes : [@tmp_attr_u_2::@min_0({type = !db.nullable<!db.string>}),@tmp_attr_u_1::@min_1({type = !db.nullable<!db.string>}),@tmp_attr::@min_2({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %18 = relalg.aggrfn min @an::@name %arg0 : !db.nullable<!db.string>
      %19 = relalg.aggrfn min @chn::@name %arg0 : !db.nullable<!db.string>
      %20 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %18, %19, %20 : !db.nullable<!db.string>, !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %17 [@tmp_attr_u_2::@min_0,@tmp_attr_u_1::@min_1,@tmp_attr::@min_2] => ["alternative_name", "character_name", "movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>, min_2$0 : !db.nullable<!db.string>], ["alternative_name", "character_name", "movie"]> {result_id = 0 : i32}
    return
  }
}

