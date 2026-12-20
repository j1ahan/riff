module {
  dbq.table @cast_info {columns = {movie_id = i32, person_id = i32}}
  dbq.table @char_name {columns = {name_pcode_nf = !db.string, surname_pcode = !db.string}}
  dbq.table @keyword {columns = {id = i32, keyword = !db.string}}
  dbq.table @movie_keyword {columns = {keyword_id = i32, movie_id = i32}}
  dbq.table @name {columns = {id = i32, name = !db.string, name_pcode_nf = !db.string, surname_pcode = !db.string}}
  dbq.table @title {columns = {id = i32, title = !db.string}}
  func.func @main() {
    %0 = dbq.scan  {rows = 0x4181485BC0000000 : f64, table_identifier = "cast_info", total_rows = 0x4181485BC0000000 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = i32}), person_id => @ci::@person_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["keyword in ('superhero', 'sequel', 'second-part', 'marvel-comics', 'based-on-comic', 'tv-special', 'fight', 'violence')"], rows = 131.025390625 : f64, table_identifier = "keyword", total_rows = 1.341700e+05 : f64} strategy = full columns: {id => @k::@id({type = i32}), keyword => @k::@keyword({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000007000000000000006B6579776F72640000010000000000000000000100020007020003000100000000000000030004000000000000000000040005000000000000000000050006000800000000000000090000000000000073757065726865726F060000000000000073657175656C0B000000000000007365636F6E642D706172740D000000000000006D617276656C2D636F6D6963730E0000000000000062617365642D6F6E2D636F6D69630A0000000000000074762D7370656369616C05000000000000006669676874080000000000000076696F6C656E63650600FFFF0000FFFF0000"
    %2 = dbq.scan  {rows = 4.523930e+06 : f64, table_identifier = "movie_keyword", total_rows = 4.523930e+06 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = i32}), movie_id => @mk::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.scan  {pushdown = ["name_pcode_nf not null", "surname_pcode not null", "name_pcode_nf not null", "surname_pcode not null"], rows = 3292480.6826171875 : f64, table_identifier = "name", total_rows = 0x414FCBA180000000 : f64} strategy = full columns: {id => @n::@id({type = i32}), name => @n::@name({type = !db.string}), name_pcode_nf => @n::@name_pcode_nf__notnull({type = !db.string}), surname_pcode => @n::@surname_pcode__notnull({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000007375726E616D655F70636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000007375726E616D655F70636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.filter %3 (%arg0: !tuples.tuple){
      %13 = db.constant("%Downey%Robert%") : !db.string
      %14 = tuples.getcol %arg0 @n::@name : !db.string
      %15 = db.runtime_call "Like"(%14, %13) : (!db.string, !db.string) -> i1
      tuples.return %15 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 4069.8154296875 : f64, selectivity = 9.765625E-4 : f64}
    %5 = dbq.join inner %1, %2  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4417.900390625 : f64}
    %6 = dbq.scan  {pushdown = ["production_year not null", "production_year > 2000", "production_year not null", "production_year not null"], rows = 1335758.5859375 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000402000300010000000000000003000400D0070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.join inner %5, %6  on [@mk::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2334.0665149688721 : f64}
    %8 = dbq.join inner %4, %0  on [@n::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 35394.8671875 : f64}
    %9 = dbq.join inner %7, %8  on [@mk::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8261397.4304114208 : f64}
    %10 = dbq.scan  {pushdown = ["name_pcode_nf not null", "surname_pcode not null", "name_pcode_nf not null", "surname_pcode not null"], rows = 2661927.98046875 : f64, table_identifier = "char_name", total_rows = 0x4147F57980000000 : f64} strategy = full columns: {name_pcode_nf => @cn::@name_pcode_nf__notnull({type = !db.string}), surname_pcode => @cn::@surname_pcode__notnull({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000007375726E616D655F70636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000007375726E616D655F70636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %11 = dbq.join inner %10, %9  on [@cn::@name_pcode_nf__notnull,@cn::@surname_pcode__notnull] = [@n::@name_pcode_nf__notnull,@n::@surname_pcode__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 219912449777.84796 : f64}
    %12 = dbq.aggregate %11 [] computes : [@tmp_attr_u_2::@min_0({type = !db.nullable<!db.string>}),@tmp_attr_u_1::@min_1({type = !db.nullable<!db.string>}),@tmp_attr::@min_2({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %13 = relalg.aggrfn min @k::@keyword %arg0 : !db.nullable<!db.string>
      %14 = relalg.aggrfn min @n::@name %arg0 : !db.nullable<!db.string>
      %15 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %13, %14, %15 : !db.nullable<!db.string>, !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %12 [@tmp_attr_u_2::@min_0,@tmp_attr_u_1::@min_1,@tmp_attr::@min_2] => ["movie_keyword", "actor_name", "hero_movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>, min_2$0 : !db.nullable<!db.string>], ["movie_keyword", "actor_name", "hero_movie"]> {result_id = 0 : i32}
    return
  }
}

