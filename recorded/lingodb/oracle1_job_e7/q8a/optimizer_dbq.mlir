module {
  dbq.table @aka_name {columns = {name = !db.string, person_id = i32}, indexes = {aka_name.pk = ["id"]}}
  dbq.table @cast_info {columns = {movie_id = i32, person_id = i32, role_id = i32}, indexes = {cast_info.pk = ["id"]}}
  dbq.table @company_name {columns = {id = i32}, indexes = {company_name.pk = ["id"]}}
  dbq.table @movie_companies {columns = {company_id = i32, movie_id = i32, note = !db.nullable<!db.string>}, indexes = {movie_companies.pk = ["id"]}}
  dbq.table @name {columns = {id = i32, name = !db.string}, indexes = {name.pk = ["id"]}}
  dbq.table @role_type {columns = {id = i32, role = !db.string}, indexes = {role_type.pk = ["id"]}}
  dbq.table @title {columns = {id = i32, title = !db.string}, indexes = {title.pk = ["id"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 9.013430e+05 : f64, table_identifier = "aka_name", total_rows = 9.013430e+05 : f64} strategy = full columns: {name => @an1::@name({type = !db.string}), person_id => @an1::@person_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["note not null", "note == '(voice: English version)'", "note not null", "note not null"], rows = 70789.734375 : f64, table_identifier = "cast_info", total_rows = 0x4181485BC0000000 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = i32}), person_id => @ci::@person_id({type = i32}), role_id => @ci::@role_id({type = i32})} datasource: "0000FEFF00000400000000000000FEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F7465000001000000000000000000010002000002000300000000000000000003000400180000000000000028766F6963653A20456E676C6973682076657273696F6E290400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["country_code not null", "country_code == '[jp]'", "country_code not null", "country_code not null"], rows = 7573.1455078125 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {id => @cn::@id({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200000200030000000000000000000300040004000000000000005B6A705D0400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.scan  {pushdown = ["role == 'actress'"], rows = 1.000000e+00 : f64, table_identifier = "role_type", total_rows = 1.200000e+01 : f64} strategy = full columns: {id => @rt::@id({type = i32}), role => @rt::@role({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000726F6C650000010000000000000000000100020000020003000000000000000000030004000700000000000000616374726573730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {rows = 0x414FCBA180000000 : f64, table_identifier = "name", total_rows = 0x414FCBA180000000 : f64} strategy = full columns: {id => @n1::@id({type = i32}), name => @n1::@name({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.filter %4 (%arg0: !tuples.tuple){
      %18 = db.constant("%Yo%") : !db.string
      %19 = tuples.getcol %arg0 @n1::@name : !db.string
      %20 = db.runtime_call "Like"(%19, %18) : (!db.string, !db.string) -> i1
      tuples.return %20 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 20349.0771484375 : f64, selectivity = 0.0048828125 : f64}
    %6 = dbq.filter %5 (%arg0: !tuples.tuple){
      %18 = db.constant("%Yu%") : !db.string
      %19 = tuples.getcol %arg0 @n1::@name : !db.string
      %20 = db.runtime_call "Like"(%19, %18) : (!db.string, !db.string) -> i1
      %21 = db.not %20 : i1
      tuples.return %21 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 20349.0771484375 : f64, selectivity = 0.9951171875 : f64}
    %7 = dbq.join inner %6, %1  on [@n1::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 345.65299987792974 : f64}
    %8 = dbq.join inner %3, %7  on [@rt::@id] = [@ci::@role_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28.804416656494144 : f64}
    %9 = dbq.scan  {rows = 0x41434A1C00000000 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64, virtual} strategy = full columns: {id => @t::@id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %10 = dbq.join inner %9, %8  on [@t::@id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "title.pk", nulls_equal = [0 : i8], rows = 28.804416656494144 : f64, table = "title"}
    %11 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc::@company_id({type = i32}), movie_id => @mc::@movie_id({type = i32}), note => @mc::@note({type = !db.nullable<!db.string>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %12 = dbq.filter %11 (%arg0: !tuples.tuple){
      %18 = db.constant("%(Japan)%") : !db.string
      %19 = tuples.getcol %arg0 @mc::@note : !db.nullable<!db.string>
      %20 = db.runtime_call "Like"(%19, %18) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      tuples.return %20 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 35671.685546875 : f64, selectivity = 0.013671875 : f64}
    %13 = dbq.filter %12 (%arg0: !tuples.tuple){
      %18 = db.constant("%(USA)%") : !db.string
      %19 = tuples.getcol %arg0 @mc::@note : !db.nullable<!db.string>
      %20 = db.runtime_call "Like"(%19, %18) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      %21 = db.not %20 : !db.nullable<i1>
      tuples.return %21 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 35671.685546875 : f64, selectivity = 0.3017578125 : f64}
    %14 = dbq.join inner %2, %13  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1149.5758037567139 : f64}
    %15 = dbq.join inner %10, %14  on [@ci::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3311.2860429632537 : f64}
    %16 = dbq.join inner %15, %0  on [@ci::@person_id] = [@an1::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 298460449.58226281 : f64}
    %17 = dbq.aggregate %16 [] computes : [@tmp_attr_u_1::@min_0({type = !db.nullable<!db.string>}),@tmp_attr::@min_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %18 = relalg.aggrfn min @an1::@name %arg0 : !db.nullable<!db.string>
      %19 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %18, %19 : !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %17 [@tmp_attr_u_1::@min_0,@tmp_attr::@min_1] => ["actress_pseudonym", "japanese_movie_dubbed"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>], ["actress_pseudonym", "japanese_movie_dubbed"]> {result_id = 0 : i32}
    return
  }
}

