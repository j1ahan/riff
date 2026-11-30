module {
  dbq.table @cast_info {columns = {movie_id = i32, note = !db.nullable<!db.string>, person_role_id = i32, role_id = i32}, indexes = {cast_info.pk = ["id"]}}
  dbq.table @char_name {columns = {id = i32, name = !db.string}, indexes = {char_name.pk = ["id"]}}
  dbq.table @company_name {columns = {id = i32}, indexes = {company_name.pk = ["id"]}}
  dbq.table @company_type {columns = {id = i32}, indexes = {company_type.pk = ["id"]}}
  dbq.table @movie_companies {columns = {company_id = i32, company_type_id = i32, movie_id = i32}, indexes = {movie_companies.pk = ["id"]}}
  dbq.table @role_type {columns = {id = i32, role = !db.string}, indexes = {role_type.pk = ["id"]}}
  dbq.table @title {columns = {id = i32, title = !db.string}, indexes = {title.pk = ["id"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 0x4147F57980000000 : f64, table_identifier = "char_name", total_rows = 0x4147F57980000000 : f64, virtual} strategy = full columns: {id => @chn::@id({type = i32}), name => @chn::@name({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["person_role_id not null", "person_role_id not null"], rows = 15502951.828125 : f64, table_identifier = "cast_info", total_rows = 0x4181485BC0000000 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = i32}), note => @ci::@note({type = !db.nullable<!db.string>}), person_role_id => @ci::@person_role_id__notnull({type = i32}), role_id => @ci::@role_id({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000E00000000000000706572736F6E5F726F6C655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E00000000000000706572736F6E5F726F6C655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.filter %1 (%arg0: !tuples.tuple){
      %16 = db.constant("%(voice)%") : !db.string
      %17 = tuples.getcol %arg0 @ci::@note : !db.nullable<!db.string>
      %18 = db.runtime_call "Like"(%17, %16) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      tuples.return %18 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 3.169000e+04 : f64, selectivity = 0.013671875 : f64}
    %3 = dbq.filter %2 (%arg0: !tuples.tuple){
      %16 = db.constant("%(uncredited)%") : !db.string
      %17 = tuples.getcol %arg0 @ci::@note : !db.nullable<!db.string>
      %18 = db.runtime_call "Like"(%17, %16) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      tuples.return %18 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 3.169000e+04 : f64, selectivity = 0.01953125 : f64}
    %4 = dbq.scan  {pushdown = ["country_code not null", "country_code == '[ru]'", "country_code not null", "country_code not null"], rows = 917.95703125 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {id => @cn::@id({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200000200030000000000000000000300040004000000000000005B72755D0400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.scan  {pushdown = ["role == 'actor'"], rows = 1.000000e+00 : f64, table_identifier = "role_type", total_rows = 1.200000e+01 : f64} strategy = full columns: {id => @rt::@id({type = i32}), role => @rt::@role({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000726F6C6500000100000000000000000001000200000200030000000000000000000300040005000000000000006163746F720400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.join inner %5, %3  on [@rt::@id] = [@ci::@role_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2640.833333333333 : f64}
    %7 = dbq.join inner %0, %6  on [@chn::@id] = [@ci::@person_role_id__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "char_name.pk", nulls_equal = [0 : i8], rows = 2640.8333333333335 : f64, table = "char_name"}
    %8 = dbq.scan  {rows = 4.000000e+00 : f64, table_identifier = "company_type", total_rows = 4.000000e+00 : f64} strategy = full columns: {id => @ct::@id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %9 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc::@company_id({type = i32}), company_type_id => @mc::@company_type_id({type = i32}), movie_id => @mc::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %10 = dbq.join inner %4, %9  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 15110.935752371306 : f64}
    %11 = dbq.scan  {pushdown = ["production_year not null", "production_year > 2005", "production_year not null", "production_year not null"], rows = 1019719.5859375 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000402000300010000000000000003000400D5070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %12 = dbq.join inner %10, %11  on [@mc::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6053.9083160195187 : f64}
    %13 = dbq.join inner %8, %12  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6053.9083160195187 : f64}
    %14 = dbq.join inner %7, %13  on [@ci::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1598736.2877888214 : f64}
    %15 = dbq.aggregate %14 [] computes : [@tmp_attr_u_1::@min_0({type = !db.nullable<!db.string>}),@tmp_attr::@min_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %16 = relalg.aggrfn min @chn::@name %arg0 : !db.nullable<!db.string>
      %17 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %16, %17 : !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %15 [@tmp_attr_u_1::@min_0,@tmp_attr::@min_1] => ["uncredited_voiced_character", "russian_movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>], ["uncredited_voiced_character", "russian_movie"]> {result_id = 0 : i32}
    return
  }
}

