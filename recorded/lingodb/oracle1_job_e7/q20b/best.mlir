module {
  dbq.table @cast_info {columns = {movie_id = i32, person_id = i32, person_role_id = i32}, indexes = {cast_info.pk = ["id"]}}
  dbq.table @char_name {columns = {id = i32, name = !db.string}, indexes = {char_name.pk = ["id"]}}
  dbq.table @comp_cast_type {columns = {id = i32, kind = !db.string}, indexes = {comp_cast_type.pk = ["id"]}}
  dbq.table @complete_cast {columns = {movie_id = i32, status_id = i32, subject_id = i32}, indexes = {complete_cast.pk = ["id"]}}
  dbq.table @keyword {columns = {id = i32, keyword = !db.string}, indexes = {keyword.pk = ["id"]}}
  dbq.table @kind_type {columns = {id = i32, kind = !db.string}, indexes = {kind_type.pk = ["id"]}}
  dbq.table @movie_keyword {columns = {keyword_id = i32, movie_id = i32}, indexes = {movie_keyword.pk = ["id"]}}
  dbq.table @name {columns = {id = i32, name = !db.string}, indexes = {name.pk = ["id"]}}
  dbq.table @title {columns = {id = i32, kind_id = i32, title = !db.string}, indexes = {title.pk = ["id"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null"], rows = 1.350860e+05 : f64, table_identifier = "complete_cast", total_rows = 1.350860e+05 : f64} strategy = full columns: {movie_id => @cc::@movie_id__notnull({type = i32}), status_id => @cc::@status_id({type = i32}), subject_id => @cc::@subject_id({type = i32})} datasource: "0000FEFF00000600000000000000FEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["kind == 'cast'"], rows = 1.000000e+00 : f64, table_identifier = "comp_cast_type", total_rows = 4.000000e+00 : f64} strategy = full columns: {id => @cct1::@id({type = i32}), kind => @cct1::@kind({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006B696E640000010000000000000000000100020000020003000000000000000000030004000400000000000000636173740400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {rows = 4.000000e+00 : f64, table_identifier = "comp_cast_type", total_rows = 4.000000e+00 : f64} strategy = full columns: {id => @cct2::@id({type = i32}), kind => @cct2::@kind({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.filter %2 (%arg0: !tuples.tuple){
      %24 = db.constant("%complete%") : !db.string
      %25 = tuples.getcol %arg0 @cct2::@kind : !db.string
      %26 = db.runtime_call "Like"(%25, %24) : (!db.string, !db.string) -> i1
      tuples.return %26 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 2.000000e+00 : f64, selectivity = 5.000000e-01 : f64}
    %4 = dbq.scan  {rows = 0x414FCBA180000000 : f64, table_identifier = "name", total_rows = 0x414FCBA180000000 : f64} strategy = full columns: {id => @n::@id({type = i32}), name => @n::@name({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.filter %4 (%arg0: !tuples.tuple){
      %24 = db.constant("%Downey%Robert%") : !db.string
      %25 = tuples.getcol %arg0 @n::@name : !db.string
      %26 = db.runtime_call "Like"(%25, %24) : (!db.string, !db.string) -> i1
      tuples.return %26 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 2.000000e+00 : f64, selectivity = 9.765625E-4 : f64}
    %6 = dbq.scan  {pushdown = ["person_role_id not null", "person_role_id not null"], rows = 15502951.828125 : f64, table_identifier = "cast_info", total_rows = 0x4181485BC0000000 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = i32}), person_id => @ci::@person_id({type = i32}), person_role_id => @ci::@person_role_id__notnull({type = i32})} datasource: "0000FEFF00000200000000000000FEFF00000E00000000000000706572736F6E5F726F6C655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E00000000000000706572736F6E5F726F6C655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.join inner %5, %6  on [@n::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8.4326608023868558 : f64}
    %8 = dbq.scan  {rows = 0x4147F57980000000 : f64, table_identifier = "char_name", total_rows = 0x4147F57980000000 : f64} strategy = full columns: {id => @chn::@id({type = i32}), name => @chn::@name({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %9 = dbq.filter %8 (%arg0: !tuples.tuple){
      %24 = db.constant("%Iron%Man%") : !db.string
      %25 = db.constant("%Tony%Stark%") : !db.string
      %26 = tuples.getcol %arg0 @chn::@name : !db.string
      %27 = db.runtime_call "Like"(%26, %25) : (!db.string, !db.string) -> i1
      %28 = db.runtime_call "Like"(%26, %24) : (!db.string, !db.string) -> i1
      %29 = db.or %27, %28 : i1, i1
      tuples.return %29 : i1
    } attributes {evaluationCost = 2.002000e+03 : f64, rows = 3.000000e+01 : f64, selectivity = 9.765625E-4 : f64}
    %10 = dbq.filter %9 (%arg0: !tuples.tuple){
      %24 = db.constant("%Sherlock%") : !db.string
      %25 = tuples.getcol %arg0 @chn::@name : !db.string
      %26 = db.runtime_call "Like"(%25, %24) : (!db.string, !db.string) -> i1
      %27 = db.not %26 : i1
      tuples.return %27 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 3.000000e+01 : f64, selectivity = 1.000000e+00 : f64}
    %11 = dbq.join inner %7, %10  on [@ci::@person_role_id__notnull] = [@chn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8.0558125753813745E-5 : f64}
    %12 = dbq.scan  {pushdown = ["production_year not null", "production_year > 2000", "production_year not null", "production_year not null"], rows = 1390077.7890625 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32}), kind_id => @t::@kind_id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000402000300010000000000000003000400D0070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %13 = dbq.join inner %11, %12  on [@ci::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4.4016428548764258E-5 : f64}
    %14 = dbq.scan  {pushdown = ["kind == 'movie'"], rows = 1.000000e+00 : f64, table_identifier = "kind_type", total_rows = 7.000000e+00 : f64} strategy = full columns: {id => @kt::@id({type = i32}), kind => @kt::@kind({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006B696E6400000100000000000000000001000200000200030000000000000000000300040005000000000000006D6F7669650400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %15 = dbq.join inner %13, %14  on [@t::@kind_id] = [@kt::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6.2880612212520362E-6 : f64}
    %16 = dbq.scan  {rows = 4.523930e+06 : f64, table_identifier = "movie_keyword", total_rows = 4.523930e+06 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = i32}), movie_id => @mk::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %17 = dbq.join inner %15, %16  on [@ci::@movie_id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2.8446748800658725 : f64}
    %18 = dbq.scan  {pushdown = ["keyword in ('superhero', 'sequel', 'second-part', 'marvel-comics', 'based-on-comic', 'tv-special', 'fight', 'violence')"], rows = 131.025390625 : f64, table_identifier = "keyword", total_rows = 1.341700e+05 : f64} strategy = full columns: {id => @k::@id({type = i32}), keyword => @k::@keyword({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000007000000000000006B6579776F72640000010000000000000000000100020007020003000100000000000000030004000000000000000000040005000000000000000000050006000800000000000000090000000000000073757065726865726F060000000000000073657175656C0B000000000000007365636F6E642D706172740D000000000000006D617276656C2D636F6D6963730E0000000000000062617365642D6F6E2D636F6D69630A0000000000000074762D7370656369616C05000000000000006669676874080000000000000076696F6C656E63650600FFFF0000FFFF0000"
    %19 = dbq.join inner %17, %18  on [@mk::@keyword_id] = [@k::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.6961615145358113E-4 : f64}
    %20 = dbq.join inner %19, %0  on [@ci::@movie_id] = [@cc::@movie_id__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2.2912767435258461 : f64}
    %21 = dbq.join inner %1, %20  on [@cct1::@id] = [@cc::@subject_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0.57281918588146152 : f64}
    %22 = dbq.join inner %21, %3  on [@cc::@status_id] = [@cct2::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0.28640959294073076 : f64}
    %23 = dbq.aggregate %22 [] computes : [@tmp_attr::@min_0({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %24 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %24 : !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %23 [@tmp_attr::@min_0] => ["complete_downey_ironman_movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>], ["complete_downey_ironman_movie"]> {result_id = 0 : i32}
    return
  }
}

