module {
  dbq.table @aka_name {columns = {imdb_index = !db.string}}
  dbq.table @aka_title {columns = {imdb_index = !db.string}}
  dbq.table @cast_info {columns = {movie_id = i32, nr_order = i32, person_id = i32, person_role_id = i32}}
  dbq.table @char_name {columns = {id = i32, name = !db.string}}
  dbq.table @comp_cast_type {columns = {id = i32, kind = !db.string}}
  dbq.table @complete_cast {columns = {movie_id = i32, status_id = i32, subject_id = i32}}
  dbq.table @info_type {columns = {id = i32, info = !db.string}}
  dbq.table @keyword {columns = {id = i32, keyword = !db.string}}
  dbq.table @kind_type {columns = {id = i32, kind = !db.string}}
  dbq.table @movie_info_idx {columns = {info = !db.string, info_type_id = i32, movie_id = i32}}
  dbq.table @movie_keyword {columns = {keyword_id = i32, movie_id = i32}}
  dbq.table @name {columns = {id = i32}}
  dbq.table @title {columns = {id = i32, imdb_index = !db.string, kind_id = i32, title = !db.string}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["keyword in ('superhero', 'marvel-comics', 'based-on-comic', 'tv-special', 'fight', 'violence', 'magnet', 'web', 'claw', 'laser')"], rows = 131.025390625 : f64, table_identifier = "keyword", total_rows = 1.341700e+05 : f64} strategy = full columns: {id => @k::@id({type = i32}), keyword => @k::@keyword({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000007000000000000006B6579776F72640000010000000000000000000100020007020003000100000000000000030004000000000000000000040005000000000000000000050006000A00000000000000090000000000000073757065726865726F0D000000000000006D617276656C2D636F6D6963730E0000000000000062617365642D6F6E2D636F6D69630A0000000000000074762D7370656369616C05000000000000006669676874080000000000000076696F6C656E636506000000000000006D61676E657403000000000000007765620400000000000000636C617705000000000000006C617365720600FFFF0000FFFF0000"
    %1 = dbq.scan  {rows = 4.523930e+06 : f64, table_identifier = "movie_keyword", total_rows = 4.523930e+06 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = i32}), movie_id => @mk::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.join inner %0, %1  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4417.900390625 : f64}
    %3 = dbq.scan  {pushdown = ["info == 'rating'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it2::@id({type = i32}), info => @it2::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020000020003000000000000000000030004000600000000000000726174696E670400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {rows = 0x41350EC300000000 : f64, table_identifier = "movie_info_idx", total_rows = 0x41350EC300000000 : f64} strategy = full columns: {info => @mi_idx::@info({type = !db.string}), info_type_id => @mi_idx::@info_type_id({type = i32}), movie_id => @mi_idx::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.join inner %3, %4  on [@it2::@id] = [@mi_idx::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12212.699115044248 : f64}
    %6 = dbq.join inner %2, %5  on [@mk::@movie_id] = [@mi_idx::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5395448.8190939575 : f64}
    %7 = dbq.scan  {rows = 4.000000e+00 : f64, table_identifier = "comp_cast_type", total_rows = 4.000000e+00 : f64} strategy = full columns: {id => @cct2::@id({type = i32}), kind => @cct2::@kind({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %8 = dbq.filter %7 (%arg0: !tuples.tuple){
      %31 = db.constant("%complete%") : !db.string
      %32 = tuples.getcol %arg0 @cct2::@kind : !db.string
      %33 = db.runtime_call "Like"(%32, %31) : (!db.string, !db.string) -> i1
      tuples.return %33 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 2.000000e+00 : f64, selectivity = 5.000000e-01 : f64}
    %9 = dbq.scan  {pushdown = ["kind == 'cast'"], rows = 1.000000e+00 : f64, table_identifier = "comp_cast_type", total_rows = 4.000000e+00 : f64} strategy = full columns: {id => @cct1::@id({type = i32}), kind => @cct1::@kind({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006B696E640000010000000000000000000100020000020003000000000000000000030004000400000000000000636173740400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %10 = dbq.scan  {pushdown = ["kind == 'movie'"], rows = 1.000000e+00 : f64, table_identifier = "kind_type", total_rows = 7.000000e+00 : f64} strategy = full columns: {id => @kt::@id({type = i32}), kind => @kt::@kind({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006B696E6400000100000000000000000001000200000200030000000000000000000300040005000000000000006D6F7669650400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %11 = dbq.scan  {pushdown = ["imdb_index not null", "imdb_index not null", "production_year > 2000", "production_year not null", "production_year not null", "production_year not null"], rows = 17283.3828125 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32}), imdb_index => @t::@imdb_index__notnull({type = !db.string}), kind_id => @t::@kind_id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF00000600000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000402000300010000000000000003000400D0070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000696D64625F696E64657800000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000696D64625F696E64657800000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %12 = dbq.scan  {pushdown = ["movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null"], rows = 1.350860e+05 : f64, table_identifier = "complete_cast", total_rows = 1.350860e+05 : f64} strategy = full columns: {movie_id => @cc::@movie_id__notnull({type = i32}), status_id => @cc::@status_id({type = i32}), subject_id => @cc::@subject_id({type = i32})} datasource: "0000FEFF00000800000000000000FEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %13 = dbq.filter %12 (%arg0: !tuples.tuple){
      %31 = db.constant(true) : i1
      tuples.return %31 : i1
    } attributes {evaluationCost = 0.000000e+00 : f64, rows = 1.350860e+05 : f64, selectivity = 1.000000e+00 : f64}
    %14 = dbq.join inner %11, %13  on [@t::@id] = [@cc::@movie_id__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 923.439453125 : f64}
    %15 = dbq.join inner %10, %14  on [@kt::@id] = [@t::@kind_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 131.919921875 : f64}
    %16 = dbq.join inner %9, %15  on [@cct1::@id] = [@cc::@subject_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 32.97998046875 : f64}
    %17 = dbq.join inner %8, %16  on [@cct2::@id] = [@cc::@status_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 16.489990234375 : f64}
    %18 = dbq.scan  {pushdown = ["imdb_index not null", "imdb_index not null"], rows = 880.2177734375 : f64, table_identifier = "aka_name", total_rows = 9.013430e+05 : f64} strategy = full columns: {imdb_index => @akn::@imdb_index__notnull({type = !db.string})} datasource: "0000FEFF00000200000000000000FEFF00000A00000000000000696D64625F696E64657800000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000696D64625F696E64657800000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %19 = dbq.join inner %17, %18  on [@t::@imdb_index__notnull] = [@akn::@imdb_index__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 1451.4782488107683 : f64}
    %20 = dbq.scan  {pushdown = ["imdb_index not null", "imdb_index not null", "imdb_index not null", "imdb_index not null"], rows = 2.118000e+03 : f64, table_identifier = "aka_title", total_rows = 3.614720e+05 : f64} strategy = full columns: {imdb_index => @akt::@imdb_index__notnull({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000A00000000000000696D64625F696E64657800000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000696D64625F696E64657800000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000696D64625F696E64657800000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000696D64625F696E64657800000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %21 = dbq.join inner %19, %20  on [@akn::@imdb_index__notnull] = [@akt::@imdb_index__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 307423.09309812071 : f64}
    %22 = dbq.scan  {rows = 0x4147F57980000000 : f64, table_identifier = "char_name", total_rows = 0x4147F57980000000 : f64} strategy = full columns: {id => @chn::@id({type = i32}), name => @chn::@name({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %23 = dbq.filter %22 (%arg0: !tuples.tuple){
      %31 = db.constant("%Man%") : !db.string
      %32 = db.constant("%man%") : !db.string
      %33 = tuples.getcol %arg0 @chn::@name : !db.string
      %34 = db.runtime_call "Like"(%33, %32) : (!db.string, !db.string) -> i1
      %35 = db.runtime_call "Like"(%33, %31) : (!db.string, !db.string) -> i1
      %36 = db.or %34, %35 : i1, i1
      tuples.return %36 : i1
    } attributes {evaluationCost = 2.002000e+03 : f64, rows = 190137.712890625 : f64, selectivity = 0.060546875 : f64}
    %24 = dbq.scan  {pushdown = ["nr_order not null", "nr_order not null", "person_role_id not null", "person_role_id not null"], rows = 8070029.71875 : f64, table_identifier = "cast_info", total_rows = 0x4181485BC0000000 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = i32}), nr_order => @ci::@nr_order__notnull({type = i32}), person_id => @ci::@person_id({type = i32}), person_role_id => @ci::@person_role_id__notnull({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000E00000000000000706572736F6E5F726F6C655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006E725F6F7264657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000E00000000000000706572736F6E5F726F6C655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006E725F6F7264657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %25 = dbq.join inner %23, %24  on [@chn::@id] = [@ci::@person_role_id__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 488615.08062744146 : f64}
    %26 = dbq.scan  {rows = 0x414FCBA180000000 : f64, table_identifier = "name", total_rows = 0x414FCBA180000000 : f64} strategy = full columns: {id => @n::@id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %27 = dbq.join inner %25, %26  on [@ci::@person_id] = [@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 488615.08062744152 : f64}
    %28 = dbq.join inner %21, %27  on [@cc::@movie_id__notnull,@cc::@status_id] = [@ci::@movie_id,@ci::@nr_order__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8, 0 : i8], rows = 1502115594.2087574 : f64}
    %29 = dbq.join inner %6, %28  on [@mi_idx::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 810458780891625.88 : f64}
    %30 = dbq.aggregate %29 [] computes : [@tmp_attr_u_2::@min_0({type = !db.nullable<!db.string>}),@tmp_attr_u_1::@min_1({type = !db.nullable<!db.string>}),@tmp_attr::@min_2({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %31 = relalg.aggrfn min @chn::@name %arg0 : !db.nullable<!db.string>
      %32 = relalg.aggrfn min @mi_idx::@info %arg0 : !db.nullable<!db.string>
      %33 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %31, %32, %33 : !db.nullable<!db.string>, !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %30 [@tmp_attr_u_2::@min_0,@tmp_attr_u_1::@min_1,@tmp_attr::@min_2] => ["character_name", "rating", "complete_hero_movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>, min_2$0 : !db.nullable<!db.string>], ["character_name", "rating", "complete_hero_movie"]> {result_id = 0 : i32}
    return
  }
}

