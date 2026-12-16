module {
  dbq.table @aka_name {columns = {name_pcode_cf = !db.string, name_pcode_nf = !db.string}}
  dbq.table @cast_info {columns = {movie_id = i32, person_id = i32}}
  dbq.table @char_name {columns = {name_pcode_nf = !db.string}}
  dbq.table @company_name {columns = {id = i32, name = !db.string, name_pcode_nf = !db.string}}
  dbq.table @info_type {columns = {id = i32, info = !db.string}}
  dbq.table @keyword {columns = {id = i32, keyword = !db.string}}
  dbq.table @movie_companies {columns = {company_id = i32, movie_id = i32}}
  dbq.table @movie_info {columns = {info = !db.string, info_type_id = i32, movie_id = i32}}
  dbq.table @movie_info_idx {columns = {info = !db.string, info_type_id = i32, movie_id = i32}}
  dbq.table @movie_keyword {columns = {keyword_id = i32, movie_id = i32}}
  dbq.table @name {columns = {id = i32, name = !db.string, name_pcode_cf = !db.string}}
  dbq.table @title {columns = {id = i32, title = !db.string}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["note not null", "note in ('(writer)', '(head writer)', '(written by)', '(story)', '(story editor)')", "note not null", "note not null"], rows = 1486584.421875 : f64, table_identifier = "cast_info", total_rows = 0x4181485BC0000000 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = i32}), person_id => @ci::@person_id({type = i32})} datasource: "0000FEFF00000400000000000000FEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F74650000010000000000000000000100020007020003000100000000000000030004000000000000000000040005000000000000000000050006000500000000000000080000000000000028777269746572290D00000000000000286865616420777269746572290C00000000000000287772697474656E2062792907000000000000002873746F7279290E000000000000002873746F727920656469746F72290600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E6F746500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["name_pcode_nf not null", "name_pcode_nf not null"], rows = 2.349970e+05 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {id => @cn::@id({type = i32}), name => @cn::@name({type = !db.string}), name_pcode_nf => @cn::@name_pcode_nf__notnull({type = !db.string})} datasource: "0000FEFF00000200000000000000FEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.filter %1 (%arg0: !tuples.tuple){
      %27 = db.constant("Lionsgate%") : !db.string
      %28 = tuples.getcol %arg0 @cn::@name : !db.string
      %29 = db.runtime_call "Like"(%28, %27) : (!db.string, !db.string) -> i1
      tuples.return %29 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 229.4892578125 : f64, selectivity = 9.765625E-4 : f64}
    %3 = dbq.scan  {pushdown = ["info == 'genres'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it1::@id({type = i32}), info => @it1::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F000001000000000000000000010002000002000300000000000000000003000400060000000000000067656E7265730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {pushdown = ["info == 'votes'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it2::@id({type = i32}), info => @it2::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020000020003000000000000000000030004000500000000000000766F7465730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.scan  {pushdown = ["keyword in ('murder', 'violence', 'blood', 'gore', 'death', 'female-nudity', 'hospital')"], rows = 131.025390625 : f64, table_identifier = "keyword", total_rows = 1.341700e+05 : f64} strategy = full columns: {id => @k::@id({type = i32}), keyword => @k::@keyword({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000007000000000000006B6579776F7264000001000000000000000000010002000702000300010000000000000003000400000000000000000004000500000000000000000005000600070000000000000006000000000000006D7572646572080000000000000076696F6C656E63650500000000000000626C6F6F640400000000000000676F7265050000000000000064656174680D0000000000000066656D616C652D6E75646974790800000000000000686F73706974616C0600FFFF0000FFFF0000"
    %6 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc::@company_id({type = i32}), movie_id => @mc::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %7 = dbq.scan  {pushdown = ["info in ('Horror', 'Thriller')"], rows = 86928.046875 : f64, table_identifier = "movie_info", total_rows = 0x416C4C0100000000 : f64} strategy = full columns: {info => @mi::@info({type = !db.string}), info_type_id => @mi::@info_type_id({type = i32}), movie_id => @mi::@movie_id({type = i32})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F00000100000000000000000001000200070200030001000000000000000300040000000000000000000400050000000000000000000500060002000000000000000600000000000000486F72726F720800000000000000546872696C6C65720600FFFF0000FFFF0000"
    %8 = dbq.join inner %3, %7  on [@it1::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 769.27475110619469 : f64}
    %9 = dbq.scan  {rows = 0x41434A1C00000000 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64, virtual} strategy = full columns: {id => @t::@id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %10 = dbq.join inner %9, %8  on [@t::@id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "title.pk", nulls_equal = [0 : i8], rows = 769.27475110619469 : f64, table = "title"}
    %11 = dbq.join inner %2, %6  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2547.9775390625 : f64}
    %12 = dbq.join inner %10, %11  on [@mi::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 196009.47871864794 : f64}
    %13 = dbq.scan  {pushdown = ["gender not null", "gender == 'm'", "gender not null", "name_pcode_cf not null", "gender not null", "name_pcode_cf not null"], rows = 1745950.8193359375 : f64, table_identifier = "name", total_rows = 0x414FCBA180000000 : f64} strategy = full columns: {id => @n::@id({type = i32}), name => @n::@name({type = !db.string}), name_pcode_cf => @n::@name_pcode_cf__notnull({type = !db.string})} datasource: "0000FEFF00000600000000000000FEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E64657200000100000000000000000001000200000200030000000000000000000300040001000000000000006D0400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F636600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF0000060000000000000067656E64657200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F636600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %14 = dbq.join inner %0, %13  on [@ci::@person_id] = [@n::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 622797.57518005383 : f64}
    %15 = dbq.join inner %12, %14  on [@mc::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12207422805.828032 : f64}
    %16 = dbq.scan  {rows = 0x41350EC300000000 : f64, table_identifier = "movie_info_idx", total_rows = 0x41350EC300000000 : f64} strategy = full columns: {info => @mi_idx::@info({type = !db.string}), info_type_id => @mi_idx::@info_type_id({type = i32}), movie_id => @mi_idx::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %17 = dbq.scan  {rows = 4.523930e+06 : f64, table_identifier = "movie_keyword", total_rows = 4.523930e+06 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = i32}), movie_id => @mk::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %18 = dbq.join inner %5, %17  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4417.900390625 : f64}
    %19 = dbq.join inner %4, %16  on [@it2::@id] = [@mi_idx::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12212.699115044248 : f64}
    %20 = dbq.join inner %18, %19  on [@mk::@movie_id] = [@mi_idx::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5395448.8190939575 : f64}
    %21 = dbq.join inner %20, %15  on [@mi_idx::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0x43376657F95D8486 : f64}
    %22 = dbq.scan  {pushdown = ["name_pcode_nf not null", "name_pcode_nf not null"], rows = 3137272.2626953125 : f64, table_identifier = "char_name", total_rows = 0x4147F57980000000 : f64} strategy = full columns: {name_pcode_nf => @c::@name_pcode_nf__notnull({type = !db.string})} datasource: "0000FEFF00000200000000000000FEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %23 = dbq.scan  {pushdown = ["name_pcode_nf not null", "name_pcode_cf not null", "name_pcode_nf not null", "name_pcode_nf not null", "name_pcode_cf not null", "name_pcode_nf not null"], rows = 791315.7783203125 : f64, table_identifier = "aka_name", total_rows = 9.013430e+05 : f64} strategy = full columns: {name_pcode_cf => @ak::@name_pcode_cf__notnull({type = !db.string}), name_pcode_nf => @ak::@name_pcode_nf__notnull({type = !db.string})} datasource: "0000FEFF00000600000000000000FEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F636600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F636600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %24 = dbq.join inner %23, %22  on [@ak::@name_pcode_nf__notnull] = [@c::@name_pcode_nf__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 248257304235.74695 : f64}
    %25 = dbq.join inner %24, %21  on [@ak::@name_pcode_nf__notnull,@ak::@name_pcode_cf__notnull] = [@cn::@name_pcode_nf__notnull,@n::@name_pcode_cf__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 1.6351349411805759E+25 : f64}
    %26 = dbq.aggregate %25 [] computes : [@tmp_attr_u_3::@min_0({type = !db.nullable<!db.string>}),@tmp_attr_u_2::@min_1({type = !db.nullable<!db.string>}),@tmp_attr_u_1::@min_2({type = !db.nullable<!db.string>}),@tmp_attr::@min_3({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %27 = relalg.aggrfn min @mi::@info %arg0 : !db.nullable<!db.string>
      %28 = relalg.aggrfn min @mi_idx::@info %arg0 : !db.nullable<!db.string>
      %29 = relalg.aggrfn min @n::@name %arg0 : !db.nullable<!db.string>
      %30 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %27, %28, %29, %30 : !db.nullable<!db.string>, !db.nullable<!db.string>, !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %26 [@tmp_attr_u_3::@min_0,@tmp_attr_u_2::@min_1,@tmp_attr_u_1::@min_2,@tmp_attr::@min_3] => ["movie_budget", "movie_votes", "writer", "violent_liongate_movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>, min_2$0 : !db.nullable<!db.string>, min_3$0 : !db.nullable<!db.string>], ["movie_budget", "movie_votes", "writer", "violent_liongate_movie"]> {result_id = 0 : i32}
    return
  }
}

