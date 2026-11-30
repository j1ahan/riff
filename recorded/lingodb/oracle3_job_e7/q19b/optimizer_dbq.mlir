module {
  dbq.table @aka_name {columns = {person_id = i32}, indexes = {aka_name.pk = ["id"]}}
  dbq.table @cast_info {columns = {movie_id = i32, person_id = i32, person_role_id = i32, role_id = i32}, indexes = {cast_info.pk = ["id"]}}
  dbq.table @char_name {columns = {id = i32}, indexes = {char_name.pk = ["id"]}}
  dbq.table @company_name {columns = {id = i32}, indexes = {company_name.pk = ["id"]}}
  dbq.table @info_type {columns = {id = i32, info = !db.string}, indexes = {info_type.pk = ["id"]}}
  dbq.table @movie_companies {columns = {company_id = i32, movie_id = i32, note = !db.nullable<!db.string>}, indexes = {movie_companies.pk = ["id"]}}
  dbq.table @movie_info {columns = {info = !db.string, info_type_id = i32, movie_id = i32}, indexes = {movie_info.pk = ["id"]}}
  dbq.table @name {columns = {id = i32, name = !db.string}, indexes = {name.pk = ["id"]}}
  dbq.table @role_type {columns = {id = i32, role = !db.string}, indexes = {role_type.pk = ["id"]}}
  dbq.table @title {columns = {id = i32, title = !db.string}, indexes = {title.pk = ["id"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 9.013430e+05 : f64, table_identifier = "aka_name", total_rows = 9.013430e+05 : f64} strategy = full columns: {person_id => @an::@person_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {rows = 0x4147F57980000000 : f64, table_identifier = "char_name", total_rows = 0x4147F57980000000 : f64, virtual} strategy = full columns: {id => @chn::@id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.filter %0 (%arg0: !tuples.tuple){
      %26 = db.constant(true) : i1
      tuples.return %26 : i1
    } attributes {evaluationCost = 0.000000e+00 : f64, rows = 9.013430e+05 : f64, selectivity = 1.000000e+00 : f64}
    %3 = dbq.scan  {pushdown = ["note not null", "note == '(voice)'", "note not null", "person_role_id not null", "note not null", "person_role_id not null"], rows = 353948.671875 : f64, table_identifier = "cast_info", total_rows = 0x4181485BC0000000 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = i32}), person_id => @ci::@person_id({type = i32}), person_role_id => @ci::@person_role_id__notnull({type = i32}), role_id => @ci::@role_id({type = i32})} datasource: "0000FEFF00000600000000000000FEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F7465000001000000000000000000010002000002000300000000000000000003000400070000000000000028766F696365290400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E00000000000000706572736F6E5F726F6C655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E00000000000000706572736F6E5F726F6C655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {pushdown = ["country_code not null", "country_code == '[us]'", "country_code not null", "country_code not null"], rows = 80091.7509765625 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {id => @cn::@id({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200000200030000000000000000000300040004000000000000005B75735D0400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.scan  {pushdown = ["role == 'actress'"], rows = 1.000000e+00 : f64, table_identifier = "role_type", total_rows = 1.200000e+01 : f64} strategy = full columns: {id => @rt::@id({type = i32}), role => @rt::@role({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000726F6C650000010000000000000000000100020000020003000000000000000000030004000700000000000000616374726573730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.scan  {pushdown = ["gender not null", "gender == 'f'", "gender not null", "gender not null"], rows = 931987.7333984375 : f64, table_identifier = "name", total_rows = 0x414FCBA180000000 : f64} strategy = full columns: {id => @n::@id({type = i32}), name => @n::@name({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E6465720000010000000000000000000100020000020003000000000000000000030004000100000000000000660400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.filter %6 (%arg0: !tuples.tuple){
      %26 = db.constant("%Angel%") : !db.string
      %27 = tuples.getcol %arg0 @n::@name : !db.string
      %28 = db.runtime_call "Like"(%27, %26) : (!db.string, !db.string) -> i1
      tuples.return %28 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 4069.8154296875 : f64, selectivity = 0.001953125 : f64}
    %8 = dbq.join inner %7, %3  on [@n::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 345.65299987792974 : f64}
    %9 = dbq.join inner %5, %8  on [@rt::@id] = [@ci::@role_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28.804416656494144 : f64}
    %10 = dbq.join inner %1, %9  on [@chn::@id] = [@ci::@person_role_id__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "char_name.pk", nulls_equal = [0 : i8], rows = 28.804416656494148 : f64, table = "char_name"}
    %11 = dbq.scan  {pushdown = ["production_year not null", "production_year >= 2007", "production_year <= 2008", "production_year not null", "production_year not null"], rows = 217276.8125 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF00000500000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000502000300010000000000000003000400D7070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000302000300010000000000000003000400D8070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %12 = dbq.filter %11 (%arg0: !tuples.tuple){
      %26 = db.constant("%Kung%Fu%Panda%") : !db.string
      %27 = tuples.getcol %arg0 @t::@title : !db.string
      %28 = db.runtime_call "Like"(%27, %26) : (!db.string, !db.string) -> i1
      tuples.return %28 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 2469.0546875 : f64, selectivity = 9.765625E-4 : f64}
    %13 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc::@company_id({type = i32}), movie_id => @mc::@movie_id({type = i32}), note => @mc::@note({type = !db.nullable<!db.string>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %14 = dbq.filter %13 (%arg0: !tuples.tuple){
      %26 = db.constant("%(200%)%") : !db.string
      %27 = tuples.getcol %arg0 @mc::@note : !db.nullable<!db.string>
      %28 = db.runtime_call "Like"(%27, %26) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      tuples.return %28 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 216578.0908203125 : f64, selectivity = 0.16796875 : f64}
    %15 = dbq.filter %14 (%arg0: !tuples.tuple){
      %26 = db.constant("%(worldwide)%") : !db.string
      %27 = db.constant("%(USA)%") : !db.string
      %28 = tuples.getcol %arg0 @mc::@note : !db.nullable<!db.string>
      %29 = db.runtime_call "Like"(%28, %27) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      %30 = db.runtime_call "Like"(%28, %26) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      %31 = db.or %29, %30 : !db.nullable<i1>, !db.nullable<i1>
      tuples.return %31 : !db.nullable<i1>
    } attributes {evaluationCost = 2.002000e+03 : f64, rows = 216578.0908203125 : f64, selectivity = 0.251953125 : f64}
    %16 = dbq.join inner %12, %15  on [@t::@id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 211.50204181671143 : f64}
    %17 = dbq.join inner %16, %4  on [@mc::@company_id] = [@cn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 72.084191986359642 : f64}
    %18 = dbq.join inner %10, %17  on [@ci::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 207.63431003218199 : f64}
    %19 = dbq.scan  {pushdown = ["info == 'release dates'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it::@id({type = i32}), info => @it::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020000020003000000000000000000030004000D0000000000000072656C656173652064617465730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %20 = dbq.scan  {rows = 0x416C4C0100000000 : f64, table_identifier = "movie_info", total_rows = 0x416C4C0100000000 : f64} strategy = full columns: {info => @mi::@info({type = !db.string}), info_type_id => @mi::@info_type_id({type = i32}), movie_id => @mi::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %21 = dbq.filter %20 (%arg0: !tuples.tuple){
      %26 = db.constant("USA:%2008%") : !db.string
      %27 = db.constant("Japan:%2007%") : !db.string
      %28 = tuples.getcol %arg0 @mi::@info : !db.string
      %29 = db.runtime_call "Like"(%28, %27) : (!db.string, !db.string) -> i1
      %30 = db.runtime_call "Like"(%28, %26) : (!db.string, !db.string) -> i1
      %31 = db.or %29, %30 : i1, i1
      tuples.return %31 : i1
    } attributes {evaluationCost = 2.002000e+03 : f64, rows = 86928.046875 : f64, selectivity = 0.005859375 : f64}
    %22 = dbq.join inner %19, %21  on [@it::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 769.27475110619469 : f64}
    %23 = dbq.join inner %18, %22  on [@mc::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 15972.783217111326 : f64}
    %24 = dbq.join inner %23, %2  on [@ci::@person_id] = [@an::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1439695634.3260775 : f64}
    %25 = dbq.aggregate %24 [] computes : [@tmp_attr_u_1::@min_0({type = !db.nullable<!db.string>}),@tmp_attr::@min_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %26 = relalg.aggrfn min @n::@name %arg0 : !db.nullable<!db.string>
      %27 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %26, %27 : !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %25 [@tmp_attr_u_1::@min_0,@tmp_attr::@min_1] => ["voicing_actress", "kung_fu_panda"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>], ["voicing_actress", "kung_fu_panda"]> {result_id = 0 : i32}
    return
  }
}

