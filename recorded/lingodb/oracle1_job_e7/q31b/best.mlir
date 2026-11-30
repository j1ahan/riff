module {
  dbq.table @cast_info {columns = {movie_id = i32, person_id = i32}, indexes = {cast_info.pk = ["id"]}}
  dbq.table @company_name {columns = {id = i32, name = !db.string}, indexes = {company_name.pk = ["id"]}}
  dbq.table @info_type {columns = {id = i32, info = !db.string}, indexes = {info_type.pk = ["id"]}}
  dbq.table @keyword {columns = {id = i32, keyword = !db.string}, indexes = {keyword.pk = ["id"]}}
  dbq.table @movie_companies {columns = {company_id = i32, movie_id = i32, note = !db.nullable<!db.string>}, indexes = {movie_companies.pk = ["id"]}}
  dbq.table @movie_info {columns = {info = !db.string, info_type_id = i32, movie_id = i32}, indexes = {movie_info.pk = ["id"]}}
  dbq.table @movie_info_idx {columns = {info = !db.string, info_type_id = i32, movie_id = i32}, indexes = {movie_info_idx.pk = ["id"]}}
  dbq.table @movie_keyword {columns = {keyword_id = i32, movie_id = i32}, indexes = {movie_keyword.pk = ["id"]}}
  dbq.table @name {columns = {id = i32, name = !db.string}, indexes = {name.pk = ["id"]}}
  dbq.table @title {columns = {id = i32, title = !db.string}, indexes = {title.pk = ["id"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["note not null", "note in ('(writer)', '(head writer)', '(written by)', '(story)', '(story editor)')", "note not null", "note not null"], rows = 1521979.2890625 : f64, table_identifier = "cast_info", total_rows = 0x4181485BC0000000 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = i32}), person_id => @ci::@person_id({type = i32})} datasource: "0000FEFF00000400000000000000FEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F74650000010000000000000000000100020007020003000100000000000000030004000000000000000000040005000000000000000000050006000500000000000000080000000000000028777269746572290D00000000000000286865616420777269746572290C00000000000000287772697474656E2062792907000000000000002873746F7279290E000000000000002873746F727920656469746F72290600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {rows = 2.349970e+05 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {id => @cn::@id({type = i32}), name => @cn::@name({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.filter %1 (%arg0: !tuples.tuple){
      %25 = db.constant("Lionsgate%") : !db.string
      %26 = tuples.getcol %arg0 @cn::@name : !db.string
      %27 = db.runtime_call "Like"(%26, %25) : (!db.string, !db.string) -> i1
      tuples.return %27 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.000000e+01 : f64, selectivity = 9.765625E-4 : f64}
    %3 = dbq.scan  {pushdown = ["info == 'genres'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it1::@id({type = i32}), info => @it1::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F000001000000000000000000010002000002000300000000000000000003000400060000000000000067656E7265730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {pushdown = ["info == 'votes'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it2::@id({type = i32}), info => @it2::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020000020003000000000000000000030004000500000000000000766F7465730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.scan  {pushdown = ["keyword in ('murder', 'violence', 'blood', 'gore', 'death', 'female-nudity', 'hospital')"], rows = 131.025390625 : f64, table_identifier = "keyword", total_rows = 1.341700e+05 : f64} strategy = full columns: {id => @k::@id({type = i32}), keyword => @k::@keyword({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000007000000000000006B6579776F7264000001000000000000000000010002000702000300010000000000000003000400000000000000000004000500000000000000000005000600070000000000000006000000000000006D7572646572080000000000000076696F6C656E63650500000000000000626C6F6F640400000000000000676F7265050000000000000064656174680D0000000000000066656D616C652D6E75646974790800000000000000686F73706974616C0600FFFF0000FFFF0000"
    %6 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc::@company_id({type = i32}), movie_id => @mc::@movie_id({type = i32}), note => @mc::@note({type = !db.nullable<!db.string>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %7 = dbq.filter %6 (%arg0: !tuples.tuple){
      %25 = db.constant("%(Blu-ray)%") : !db.string
      %26 = tuples.getcol %arg0 @mc::@note : !db.nullable<!db.string>
      %27 = db.runtime_call "Like"(%26, %25) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      tuples.return %27 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 7.963000e+03 : f64, selectivity = 3.906250e-03 : f64}
    %8 = dbq.scan  {pushdown = ["info in ('Horror', 'Thriller')"], rows = 57952.03125 : f64, table_identifier = "movie_info", total_rows = 0x416C4C0100000000 : f64} strategy = full columns: {info => @mi::@info({type = !db.string}), info_type_id => @mi::@info_type_id({type = i32}), movie_id => @mi::@movie_id({type = i32})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F00000100000000000000000001000200070200030001000000000000000300040000000000000000000400050000000000000000000500060002000000000000000600000000000000486F72726F720800000000000000546872696C6C65720600FFFF0000FFFF0000"
    %9 = dbq.join inner %2, %7  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0.338855389643272 : f64}
    %10 = dbq.scan  {pushdown = ["production_year not null", "production_year > 2000", "production_year not null", "production_year not null"], rows = 1390077.7890625 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000402000300010000000000000003000400D0070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %11 = dbq.filter %10 (%arg0: !tuples.tuple){
      %25 = db.constant("Saw%") : !db.string
      %26 = db.constant("%Jason%") : !db.string
      %27 = db.constant("%Freddy%") : !db.string
      %28 = tuples.getcol %arg0 @t::@title : !db.string
      %29 = db.runtime_call "Like"(%28, %27) : (!db.string, !db.string) -> i1
      %30 = db.runtime_call "Like"(%28, %26) : (!db.string, !db.string) -> i1
      %31 = db.runtime_call "Like"(%28, %25) : (!db.string, !db.string) -> i1
      %32 = db.or %29, %30, %31 : i1, i1, i1
      tuples.return %32 : i1
    } attributes {evaluationCost = 3.003000e+03 : f64, rows = 5.330000e+02 : f64, selectivity = 9.765625E-4 : f64}
    %12 = dbq.join inner %9, %11  on [@mc::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7.1434982185689097E-5 : f64}
    %13 = dbq.scan  {rows = 4.523930e+06 : f64, table_identifier = "movie_keyword", total_rows = 4.523930e+06 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = i32}), movie_id => @mk::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %14 = dbq.join inner %12, %13  on [@mc::@movie_id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 32.316685895930448 : f64}
    %15 = dbq.join inner %5, %14  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0.0016860460704443104 : f64}
    %16 = dbq.join inner %15, %0  on [@mc::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 209.86485206191603 : f64}
    %17 = dbq.scan  {rows = 0x41350EC300000000 : f64, table_identifier = "movie_info_idx", total_rows = 0x41350EC300000000 : f64} strategy = full columns: {info => @mi_idx::@info({type = !db.string}), info_type_id => @mi_idx::@info_type_id({type = i32}), movie_id => @mi_idx::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %18 = dbq.scan  {pushdown = ["gender not null", "gender == 'm'", "gender not null", "gender not null"], rows = 1770369.7119140625 : f64, table_identifier = "name", total_rows = 0x414FCBA180000000 : f64} strategy = full columns: {id => @n::@id({type = i32}), name => @n::@name({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E64657200000100000000000000000001000200000200030000000000000000000300040001000000000000006D0400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %19 = dbq.join inner %16, %18  on [@ci::@person_id] = [@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 87.60102648932316 : f64}
    %20 = dbq.join inner %3, %8  on [@it1::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 646.43362831858406 : f64}
    %21 = dbq.join inner %19, %20  on [@ci::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5662.8249397925574 : f64}
    %22 = dbq.join inner %4, %17  on [@it2::@id] = [@mi_idx::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12212.699115044248 : f64}
    %23 = dbq.join inner %21, %22  on [@ci::@movie_id] = [@mi_idx::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6915837.713085507 : f64}
    %24 = dbq.aggregate %23 [] computes : [@tmp_attr_u_3::@min_0({type = !db.nullable<!db.string>}),@tmp_attr_u_2::@min_1({type = !db.nullable<!db.string>}),@tmp_attr_u_1::@min_2({type = !db.nullable<!db.string>}),@tmp_attr::@min_3({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %25 = relalg.aggrfn min @mi::@info %arg0 : !db.nullable<!db.string>
      %26 = relalg.aggrfn min @mi_idx::@info %arg0 : !db.nullable<!db.string>
      %27 = relalg.aggrfn min @n::@name %arg0 : !db.nullable<!db.string>
      %28 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %25, %26, %27, %28 : !db.nullable<!db.string>, !db.nullable<!db.string>, !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %24 [@tmp_attr_u_3::@min_0,@tmp_attr_u_2::@min_1,@tmp_attr_u_1::@min_2,@tmp_attr::@min_3] => ["movie_budget", "movie_votes", "writer", "violent_liongate_movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>, min_2$0 : !db.nullable<!db.string>, min_3$0 : !db.nullable<!db.string>], ["movie_budget", "movie_votes", "writer", "violent_liongate_movie"]> {result_id = 0 : i32}
    return
  }
}

