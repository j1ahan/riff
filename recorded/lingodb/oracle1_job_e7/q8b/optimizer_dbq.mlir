module {
  dbq.table @aka_name {columns = {name = !db.string, person_id = i32}, indexes = {aka_name.pk = ["id"]}}
  dbq.table @cast_info {columns = {movie_id = i32, person_id = i32, role_id = i32}, indexes = {cast_info.pk = ["id"]}}
  dbq.table @company_name {columns = {id = i32}, indexes = {company_name.pk = ["id"]}}
  dbq.table @movie_companies {columns = {company_id = i32, movie_id = i32, note = !db.nullable<!db.string>}, indexes = {movie_companies.pk = ["id"]}}
  dbq.table @name {columns = {id = i32, name = !db.string}, indexes = {name.pk = ["id"]}}
  dbq.table @role_type {columns = {id = i32, role = !db.string}, indexes = {role_type.pk = ["id"]}}
  dbq.table @title {columns = {id = i32, title = !db.string}, indexes = {title.pk = ["id"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 9.013430e+05 : f64, table_identifier = "aka_name", total_rows = 9.013430e+05 : f64} strategy = full columns: {name => @an::@name({type = !db.string}), person_id => @an::@person_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["note not null", "note == '(voice: English version)'", "note not null", "note not null"], rows = 70789.734375 : f64, table_identifier = "cast_info", total_rows = 0x4181485BC0000000 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = i32}), person_id => @ci::@person_id({type = i32}), role_id => @ci::@role_id({type = i32})} datasource: "0000FEFF00000400000000000000FEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F7465000001000000000000000000010002000002000300000000000000000003000400180000000000000028766F6963653A20456E676C6973682076657273696F6E290400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["country_code not null", "country_code == '[jp]'", "country_code not null", "country_code not null"], rows = 7573.1455078125 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {id => @cn::@id({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200000200030000000000000000000300040004000000000000005B6A705D0400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.scan  {pushdown = ["production_year not null", "production_year >= 2006", "production_year <= 2007", "production_year not null", "production_year not null"], rows = 182710.046875 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF00000500000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000502000300010000000000000003000400D6070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000302000300010000000000000003000400D7070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.filter %3 (%arg0: !tuples.tuple){
      %20 = db.constant("Dragon Ball Z%") : !db.string
      %21 = db.constant("One Piece%") : !db.string
      %22 = tuples.getcol %arg0 @t::@title : !db.string
      %23 = db.runtime_call "Like"(%22, %21) : (!db.string, !db.string) -> i1
      %24 = db.runtime_call "Like"(%22, %20) : (!db.string, !db.string) -> i1
      %25 = db.or %23, %24 : i1, i1
      tuples.return %25 : i1
    } attributes {evaluationCost = 2.002000e+03 : f64, rows = 2469.0546875 : f64, selectivity = 9.765625E-4 : f64}
    %5 = dbq.join inner %4, %1  on [@t::@id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 69.130599975585938 : f64}
    %6 = dbq.scan  {rows = 0x414FCBA180000000 : f64, table_identifier = "name", total_rows = 0x414FCBA180000000 : f64, virtual} strategy = full columns: {id => @n::@id({type = i32}), name => @n::@name({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %7 = dbq.join inner %6, %5  on [@n::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "name.pk", nulls_equal = [0 : i8], rows = 0.33755175769329077 : f64, table = "name"}
    %8 = dbq.filter %7 (%arg0: !tuples.tuple){
      %20 = db.constant("%Yo%") : !db.string
      %21 = tuples.getcol %arg0 @n::@name : !db.string
      %22 = db.runtime_call "Like"(%21, %20) : (!db.string, !db.string) -> i1
      tuples.return %22 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 20349.0771484375 : f64, selectivity = 0.0048828125 : f64}
    %9 = dbq.filter %8 (%arg0: !tuples.tuple){
      %20 = db.constant("%Yu%") : !db.string
      %21 = tuples.getcol %arg0 @n::@name : !db.string
      %22 = db.runtime_call "Like"(%21, %20) : (!db.string, !db.string) -> i1
      %23 = db.not %22 : i1
      tuples.return %23 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 20349.0771484375 : f64, selectivity = 0.9951171875 : f64}
    %10 = dbq.scan  {pushdown = ["role == 'actress'"], rows = 1.000000e+00 : f64, table_identifier = "role_type", total_rows = 1.200000e+01 : f64} strategy = full columns: {id => @rt::@id({type = i32}), role => @rt::@role({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000726F6C650000010000000000000000000100020000020003000000000000000000030004000700000000000000616374726573730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %11 = dbq.join inner %9, %10  (%arg0: !tuples.tuple){
      %20 = tuples.getcol %arg0 @ci::@role_id : i32
      %21 = tuples.getcol %arg0 @rt::@id : i32
      %22 = db.compare eq %20 : i32, %21 : i32
      tuples.return %22 : i1
    }  strategy = nested_loop build = left attributes {rows = 0.028129313141107563 : f64}
    %12 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc::@company_id({type = i32}), movie_id => @mc::@movie_id({type = i32}), note => @mc::@note({type = !db.nullable<!db.string>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %13 = dbq.filter %12 (%arg0: !tuples.tuple){
      %20 = db.constant("%(Japan)%") : !db.string
      %21 = tuples.getcol %arg0 @mc::@note : !db.nullable<!db.string>
      %22 = db.runtime_call "Like"(%21, %20) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      tuples.return %22 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 12739.8876953125 : f64, selectivity = 0.013671875 : f64}
    %14 = dbq.filter %13 (%arg0: !tuples.tuple){
      %20 = db.constant("%(USA)%") : !db.string
      %21 = tuples.getcol %arg0 @mc::@note : !db.nullable<!db.string>
      %22 = db.runtime_call "Like"(%21, %20) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      %23 = db.not %22 : !db.nullable<i1>
      tuples.return %23 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 12739.8876953125 : f64, selectivity = 0.3017578125 : f64}
    %15 = dbq.filter %14 (%arg0: !tuples.tuple){
      %20 = db.constant("%(2007)%") : !db.string
      %21 = db.constant("%(2006)%") : !db.string
      %22 = tuples.getcol %arg0 @mc::@note : !db.nullable<!db.string>
      %23 = db.runtime_call "Like"(%22, %21) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      %24 = db.runtime_call "Like"(%22, %20) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      %25 = db.or %23, %24 : !db.nullable<i1>, !db.nullable<i1>
      tuples.return %25 : !db.nullable<i1>
    } attributes {evaluationCost = 2.002000e+03 : f64, rows = 12739.8876953125 : f64, selectivity = 0.0439453125 : f64}
    %16 = dbq.join inner %11, %15  (%arg0: !tuples.tuple){
      %20 = tuples.getcol %arg0 @ci::@movie_id : i32
      %21 = tuples.getcol %arg0 @mc::@movie_id : i32
      %22 = db.compare eq %20 : i32, %21 : i32
      tuples.return %22 : i1
    }  strategy = nested_loop build = left attributes {rows = 35.836429036398847 : f64}
    %17 = dbq.join inner %16, %2  on [@mc::@company_id] = [@cn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.1548849201183222 : f64}
    %18 = dbq.join inner %17, %0  (%arg0: !tuples.tuple){
      %20 = tuples.getcol %arg0 @an::@person_id : i32
      %21 = tuples.getcol %arg0 @ci::@person_id : i32
      %22 = db.compare eq %20 : i32, %21 : i32
      tuples.return %22 : i1
    }  strategy = nested_loop build = left attributes {rows = 104094.74385542091 : f64}
    %19 = dbq.aggregate %18 [] computes : [@tmp_attr_u_1::@min_0({type = !db.nullable<!db.string>}),@tmp_attr::@min_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %20 = relalg.aggrfn min @an::@name %arg0 : !db.nullable<!db.string>
      %21 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %20, %21 : !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %19 [@tmp_attr_u_1::@min_0,@tmp_attr::@min_1] => ["acress_pseudonym", "japanese_anime_movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>], ["acress_pseudonym", "japanese_anime_movie"]> {result_id = 0 : i32}
    return
  }
}

