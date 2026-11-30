module {
  dbq.table @aka_name {columns = {person_id = i32}, indexes = {aka_name.pk = ["id"]}}
  dbq.table @cast_info {columns = {movie_id = i32, person_id = i32, person_role_id = i32, role_id = i32}, indexes = {cast_info.pk = ["id"]}}
  dbq.table @char_name {columns = {id = i32, name = !db.string}, indexes = {char_name.pk = ["id"]}}
  dbq.table @company_name {columns = {id = i32}, indexes = {company_name.pk = ["id"]}}
  dbq.table @info_type {columns = {id = i32, info = !db.string}, indexes = {info_type.pk = ["id"]}}
  dbq.table @keyword {columns = {id = i32, keyword = !db.string}, indexes = {keyword.pk = ["id"]}}
  dbq.table @movie_companies {columns = {company_id = i32, movie_id = i32}, indexes = {movie_companies.pk = ["id"]}}
  dbq.table @movie_info {columns = {info = !db.string, info_type_id = i32, movie_id = i32}, indexes = {movie_info.pk = ["id"]}}
  dbq.table @movie_keyword {columns = {keyword_id = i32, movie_id = i32}, indexes = {movie_keyword.pk = ["id"]}}
  dbq.table @name {columns = {id = i32, name = !db.string}, indexes = {name.pk = ["id"]}}
  dbq.table @role_type {columns = {id = i32, role = !db.string}, indexes = {role_type.pk = ["id"]}}
  dbq.table @title {columns = {id = i32, title = !db.string}, indexes = {title.pk = ["id"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 9.013430e+05 : f64, table_identifier = "aka_name", total_rows = 9.013430e+05 : f64} strategy = full columns: {person_id => @an::@person_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {rows = 0x4147F57980000000 : f64, table_identifier = "char_name", total_rows = 0x4147F57980000000 : f64, virtual} strategy = full columns: {id => @chn::@id({type = i32}), name => @chn::@name({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.filter %0 (%arg0: !tuples.tuple){
      %27 = db.constant(true) : i1
      tuples.return %27 : i1
    } attributes {evaluationCost = 0.000000e+00 : f64, rows = 9.013430e+05 : f64, selectivity = 1.000000e+00 : f64}
    %3 = dbq.scan  {pushdown = ["note not null", "note in ('(voice)', '(voice: Japanese version)', '(voice) (uncredited)', '(voice: English version)')", "note not null", "person_role_id not null", "person_role_id not null", "note not null"], rows = 424738.40625 : f64, table_identifier = "cast_info", total_rows = 0x4181485BC0000000 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = i32}), person_id => @ci::@person_id({type = i32}), person_role_id => @ci::@person_role_id__notnull({type = i32}), role_id => @ci::@role_id({type = i32})} datasource: "0000FEFF00000600000000000000FEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F74650000010000000000000000000100020007020003000100000000000000030004000000000000000000040005000000000000000000050006000400000000000000070000000000000028766F69636529190000000000000028766F6963653A204A6170616E6573652076657273696F6E29140000000000000028766F696365292028756E637265646974656429180000000000000028766F6963653A20456E676C6973682076657273696F6E290600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E00000000000000706572736F6E5F726F6C655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E00000000000000706572736F6E5F726F6C655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {pushdown = ["country_code not null", "country_code == '[us]'", "country_code not null", "country_code not null"], rows = 80091.7509765625 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {id => @cn::@id({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200000200030000000000000000000300040004000000000000005B75735D0400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.scan  {pushdown = ["role == 'actress'"], rows = 1.000000e+00 : f64, table_identifier = "role_type", total_rows = 1.200000e+01 : f64} strategy = full columns: {id => @rt::@id({type = i32}), role => @rt::@role({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000726F6C650000010000000000000000000100020000020003000000000000000000030004000700000000000000616374726573730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.scan  {pushdown = ["gender not null", "gender == 'f'", "gender not null", "gender not null"], rows = 931987.7333984375 : f64, table_identifier = "name", total_rows = 0x414FCBA180000000 : f64} strategy = full columns: {id => @n::@id({type = i32}), name => @n::@name({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E6465720000010000000000000000000100020000020003000000000000000000030004000100000000000000660400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.filter %6 (%arg0: !tuples.tuple){
      %27 = db.constant("%An%") : !db.string
      %28 = tuples.getcol %arg0 @n::@name : !db.string
      %29 = db.runtime_call "Like"(%28, %27) : (!db.string, !db.string) -> i1
      tuples.return %29 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 36628.3388671875 : f64, selectivity = 0.0478515625 : f64}
    %8 = dbq.join inner %7, %3  on [@n::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3733.0523986816411 : f64}
    %9 = dbq.join inner %5, %8  on [@rt::@id] = [@ci::@role_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 311.08769989013672 : f64}
    %10 = dbq.scan  {pushdown = ["production_year not null", "production_year > 2010", "production_year not null", "production_year not null"], rows = 402455.9140625 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000402000300010000000000000003000400DA070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %11 = dbq.join inner %9, %10  on [@ci::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 49.518842853605747 : f64}
    %12 = dbq.join inner %1, %11  on [@chn::@id] = [@ci::@person_role_id__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "char_name.pk", nulls_equal = [0 : i8], rows = 49.518842853605754 : f64, table = "char_name"}
    %13 = dbq.scan  {pushdown = ["info == 'release dates'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it::@id({type = i32}), info => @it::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020000020003000000000000000000030004000D0000000000000072656C656173652064617465730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %14 = dbq.scan  {rows = 0x416C4C0100000000 : f64, table_identifier = "movie_info", total_rows = 0x416C4C0100000000 : f64} strategy = full columns: {info => @mi::@info({type = !db.string}), info_type_id => @mi::@info_type_id({type = i32}), movie_id => @mi::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %15 = dbq.filter %14 (%arg0: !tuples.tuple){
      %27 = db.constant("USA:%201%") : !db.string
      %28 = db.constant("Japan:%201%") : !db.string
      %29 = tuples.getcol %arg0 @mi::@info : !db.string
      %30 = db.runtime_call "Like"(%29, %28) : (!db.string, !db.string) -> i1
      %31 = db.runtime_call "Like"(%29, %27) : (!db.string, !db.string) -> i1
      %32 = db.or %30, %31 : i1, i1
      tuples.return %32 : i1
    } attributes {evaluationCost = 2.002000e+03 : f64, rows = 492592.265625 : f64, selectivity = 0.033203125 : f64}
    %16 = dbq.join inner %13, %15  on [@it::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4359.2235896017701 : f64}
    %17 = dbq.join inner %12, %16  on [@ci::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 21586.370789722125 : f64}
    %18 = dbq.join inner %17, %2  on [@ci::@person_id] = [@an::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1945672420.672051 : f64}
    %19 = dbq.scan  {pushdown = ["keyword in ('hero', 'martial-arts', 'hand-to-hand-combat')"], rows = 131.025390625 : f64, table_identifier = "keyword", total_rows = 1.341700e+05 : f64} strategy = full columns: {id => @k::@id({type = i32}), keyword => @k::@keyword({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000007000000000000006B6579776F7264000001000000000000000000010002000702000300010000000000000003000400000000000000000004000500000000000000000005000600030000000000000004000000000000006865726F0C000000000000006D61727469616C2D61727473130000000000000068616E642D746F2D68616E642D636F6D6261740600FFFF0000FFFF0000"
    %20 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc::@company_id({type = i32}), movie_id => @mc::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %21 = dbq.scan  {rows = 4.523930e+06 : f64, table_identifier = "movie_keyword", total_rows = 4.523930e+06 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = i32}), movie_id => @mk::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %22 = dbq.join inner %19, %21  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4417.900390625 : f64}
    %23 = dbq.join inner %4, %20  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 889244.1611328125 : f64}
    %24 = dbq.join inner %22, %23  on [@mk::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 392859212.68296528 : f64}
    %25 = dbq.join inner %24, %18  on [@mc::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0x4370F8F8821B4F04 : f64}
    %26 = dbq.aggregate %25 [] computes : [@tmp_attr_u_2::@min_0({type = !db.nullable<!db.string>}),@tmp_attr_u_1::@min_1({type = !db.nullable<!db.string>}),@tmp_attr::@min_2({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %27 = relalg.aggrfn min @chn::@name %arg0 : !db.nullable<!db.string>
      %28 = relalg.aggrfn min @n::@name %arg0 : !db.nullable<!db.string>
      %29 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %27, %28, %29 : !db.nullable<!db.string>, !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %26 [@tmp_attr_u_2::@min_0,@tmp_attr_u_1::@min_1,@tmp_attr::@min_2] => ["voiced_char_name", "voicing_actress_name", "voiced_action_movie_jap_eng"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>, min_2$0 : !db.nullable<!db.string>], ["voiced_char_name", "voicing_actress_name", "voiced_action_movie_jap_eng"]> {result_id = 0 : i32}
    return
  }
}

