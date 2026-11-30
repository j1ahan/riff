module {
  dbq.table @cast_info {columns = {movie_id = i32, person_id = i32}, indexes = {cast_info.pk = ["id"]}}
  dbq.table @comp_cast_type {columns = {id = i32, kind = !db.string}, indexes = {comp_cast_type.pk = ["id"]}}
  dbq.table @complete_cast {columns = {movie_id = i32, status_id = i32, subject_id = i32}, indexes = {complete_cast.pk = ["id"]}}
  dbq.table @info_type {columns = {id = i32, info = !db.string}, indexes = {info_type.pk = ["id"]}}
  dbq.table @keyword {columns = {id = i32, keyword = !db.string}, indexes = {keyword.pk = ["id"]}}
  dbq.table @movie_info {columns = {info = !db.string, info_type_id = i32, movie_id = i32}, indexes = {movie_info.pk = ["id"]}}
  dbq.table @movie_info_idx {columns = {info = !db.string, info_type_id = i32, movie_id = i32}, indexes = {movie_info_idx.pk = ["id"]}}
  dbq.table @movie_keyword {columns = {keyword_id = i32, movie_id = i32}, indexes = {movie_keyword.pk = ["id"]}}
  dbq.table @name {columns = {id = i32, name = !db.string}, indexes = {name.pk = ["id"]}}
  dbq.table @title {columns = {id = i32, title = !db.string}, indexes = {title.pk = ["id"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null"], rows = 1.350860e+05 : f64, table_identifier = "complete_cast", total_rows = 1.350860e+05 : f64} strategy = full columns: {movie_id => @cc::@movie_id__notnull({type = i32}), status_id => @cc::@status_id({type = i32}), subject_id => @cc::@subject_id({type = i32})} datasource: "0000FEFF00000A00000000000000FEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["kind in ('cast', 'crew')"], rows = 2.000000e+00 : f64, table_identifier = "comp_cast_type", total_rows = 4.000000e+00 : f64} strategy = full columns: {id => @cct1::@id({type = i32}), kind => @cct1::@kind({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006B696E6400000100000000000000000001000200070200030001000000000000000300040000000000000000000400050000000000000000000500060002000000000000000400000000000000636173740400000000000000637265770600FFFF0000FFFF0000"
    %2 = dbq.scan  {pushdown = ["kind == 'complete+verified'"], rows = 1.000000e+00 : f64, table_identifier = "comp_cast_type", total_rows = 4.000000e+00 : f64} strategy = full columns: {id => @cct2::@id({type = i32}), kind => @cct2::@kind({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006B696E640000010000000000000000000100020000020003000000000000000000030004001100000000000000636F6D706C6574652B76657269666965640400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %3 = dbq.join inner %2, %0  on [@cct2::@id] = [@cc::@status_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3.377150e+04 : f64}
    %4 = dbq.join inner %1, %3  on [@cct1::@id] = [@cc::@subject_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 16885.75 : f64}
    %5 = dbq.scan  {pushdown = ["note not null", "note in ('(writer)', '(head writer)', '(written by)', '(story)', '(story editor)')", "note not null", "note not null"], rows = 1521979.2890625 : f64, table_identifier = "cast_info", total_rows = 0x4181485BC0000000 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = i32}), person_id => @ci::@person_id({type = i32})} datasource: "0000FEFF00000400000000000000FEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F74650000010000000000000000000100020007020003000100000000000000030004000000000000000000040005000000000000000000050006000500000000000000080000000000000028777269746572290D00000000000000286865616420777269746572290C00000000000000287772697474656E2062792907000000000000002873746F7279290E000000000000002873746F727920656469746F72290600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.scan  {pushdown = ["info == 'genres'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it1::@id({type = i32}), info => @it1::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F000001000000000000000000010002000002000300000000000000000003000400060000000000000067656E7265730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.scan  {pushdown = ["info in ('Horror', 'Thriller')"], rows = 57952.03125 : f64, table_identifier = "movie_info", total_rows = 0x416C4C0100000000 : f64} strategy = full columns: {info => @mi::@info({type = !db.string}), info_type_id => @mi::@info_type_id({type = i32}), movie_id => @mi::@movie_id({type = i32})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F00000100000000000000000001000200070200030001000000000000000300040000000000000000000400050000000000000000000500060002000000000000000600000000000000486F72726F720800000000000000546872696C6C65720600FFFF0000FFFF0000"
    %8 = dbq.join inner %6, %7  on [@it1::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 646.43362831858406 : f64}
    %9 = dbq.join inner %8, %4  on [@mi::@movie_id] = [@cc::@movie_id__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1091551.6639380532 : f64}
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
    %12 = dbq.join inner %11, %5  on [@t::@id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 262.40180325845859 : f64}
    %13 = dbq.scan  {pushdown = ["gender not null", "gender == 'm'", "gender not null", "gender not null"], rows = 1770369.7119140625 : f64, table_identifier = "name", total_rows = 0x414FCBA180000000 : f64} strategy = full columns: {id => @n::@id({type = i32}), name => @n::@name({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E64657200000100000000000000000001000200000200030000000000000000000300040001000000000000006D0400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %14 = dbq.join inner %12, %13  on [@ci::@person_id] = [@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 109.53081038700412 : f64}
    %15 = dbq.scan  {pushdown = ["keyword in ('murder', 'violence', 'blood', 'gore', 'death', 'female-nudity', 'hospital')"], rows = 131.025390625 : f64, table_identifier = "keyword", total_rows = 1.341700e+05 : f64} strategy = full columns: {id => @k::@id({type = i32}), keyword => @k::@keyword({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000007000000000000006B6579776F7264000001000000000000000000010002000702000300010000000000000003000400000000000000000004000500000000000000000005000600070000000000000006000000000000006D7572646572080000000000000076696F6C656E63650500000000000000626C6F6F640400000000000000676F7265050000000000000064656174680D0000000000000066656D616C652D6E75646974790800000000000000686F73706974616C0600FFFF0000FFFF0000"
    %16 = dbq.scan  {rows = 4.523930e+06 : f64, table_identifier = "movie_keyword", total_rows = 4.523930e+06 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = i32}), movie_id => @mk::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %17 = dbq.join inner %15, %16  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 236.02526645300739 : f64}
    %18 = dbq.join inner %14, %17  on [@ci::@movie_id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2585.2038706406479 : f64}
    %19 = dbq.scan  {pushdown = ["info == 'votes'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it2::@id({type = i32}), info => @it2::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020000020003000000000000000000030004000500000000000000766F7465730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %20 = dbq.scan  {rows = 0x41350EC300000000 : f64, table_identifier = "movie_info_idx", total_rows = 0x41350EC300000000 : f64} strategy = full columns: {info => @mi_idx::@info({type = !db.string}), info_type_id => @mi_idx::@info_type_id({type = i32}), movie_id => @mi_idx::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %21 = dbq.join inner %19, %20  on [@it2::@id] = [@mi_idx::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12212.699115044248 : f64}
    %22 = dbq.join inner %18, %21  on [@ci::@movie_id] = [@mi_idx::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3157231.7023182008 : f64}
    %23 = dbq.join inner %9, %22  on [@cc::@movie_id__notnull] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 344628151810.34045 : f64}
    %24 = dbq.aggregate %23 [] computes : [@tmp_attr_u_3::@min_0({type = !db.nullable<!db.string>}),@tmp_attr_u_2::@min_1({type = !db.nullable<!db.string>}),@tmp_attr_u_1::@min_2({type = !db.nullable<!db.string>}),@tmp_attr::@min_3({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %25 = relalg.aggrfn min @mi::@info %arg0 : !db.nullable<!db.string>
      %26 = relalg.aggrfn min @mi_idx::@info %arg0 : !db.nullable<!db.string>
      %27 = relalg.aggrfn min @n::@name %arg0 : !db.nullable<!db.string>
      %28 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %25, %26, %27, %28 : !db.nullable<!db.string>, !db.nullable<!db.string>, !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %24 [@tmp_attr_u_3::@min_0,@tmp_attr_u_2::@min_1,@tmp_attr_u_1::@min_2,@tmp_attr::@min_3] => ["movie_budget", "movie_votes", "writer", "complete_gore_movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>, min_2$0 : !db.nullable<!db.string>, min_3$0 : !db.nullable<!db.string>], ["movie_budget", "movie_votes", "writer", "complete_gore_movie"]> {result_id = 0 : i32}
    return
  }
}

