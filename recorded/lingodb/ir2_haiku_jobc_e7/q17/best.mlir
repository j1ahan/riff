module {
  dbq.table @aka_name {columns = {imdb_index = !db.string}}
  dbq.table @char_name {columns = {name = !db.string}}
  dbq.table @company_name {columns = {id = i32, name = !db.string}}
  dbq.table @company_type {columns = {id = i32}}
  dbq.table @info_type {columns = {id = i32, info = !db.string}}
  dbq.table @keyword {columns = {id = i32, keyword = !db.string}}
  dbq.table @kind_type {columns = {id = i32, kind = !db.string}}
  dbq.table @movie_companies {columns = {company_id = i32, company_type_id = i32, movie_id = i32, note = !db.nullable<!db.string>}}
  dbq.table @movie_info {columns = {info = !db.string, info_type_id = i32, movie_id = i32}}
  dbq.table @movie_info_idx {columns = {info = !db.string, info_type_id = i32, movie_id = i32}}
  dbq.table @movie_keyword {columns = {keyword_id = i32, movie_id = i32}}
  dbq.table @name {columns = {imdb_index = !db.string, name = !db.string}}
  dbq.table @title {columns = {id = i32, imdb_index = !db.string, kind_id = i32, title = !db.string}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["imdb_index not null", "imdb_index not null", "imdb_index not null", "imdb_index not null"], rows = 952336.810546875 : f64, table_identifier = "name", total_rows = 0x414FCBA180000000 : f64} strategy = full columns: {imdb_index => @n::@imdb_index__notnull({type = !db.string}), name => @n::@name({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000A00000000000000696D64625F696E64657800000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000696D64625F696E64657800000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000696D64625F696E64657800000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000696D64625F696E64657800000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {rows = 0x4147F57980000000 : f64, table_identifier = "char_name", total_rows = 0x4147F57980000000 : f64} strategy = full columns: {name => @ch::@name({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.join inner %0, %1  on [@n::@name] = [@ch::@name] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 299066042729.59631 : f64}
    %3 = dbq.scan  {pushdown = ["keyword in ('murder', 'murder-in-title', 'blood', 'violence')"], rows = 131.025390625 : f64, table_identifier = "keyword", total_rows = 1.341700e+05 : f64} strategy = full columns: {id => @k::@id({type = i32}), keyword => @k::@keyword({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000007000000000000006B6579776F7264000001000000000000000000010002000702000300010000000000000003000400000000000000000004000500000000000000000005000600040000000000000006000000000000006D75726465720F000000000000006D75726465722D696E2D7469746C650500000000000000626C6F6F64080000000000000076696F6C656E63650600FFFF0000FFFF0000"
    %4 = dbq.scan  {rows = 4.523930e+06 : f64, table_identifier = "movie_keyword", total_rows = 4.523930e+06 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = i32}), movie_id => @mk::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.join inner %3, %4  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4417.900390625 : f64}
    %6 = dbq.scan  {pushdown = ["info == 'countries'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it1::@id({type = i32}), info => @it1::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020000020003000000000000000000030004000900000000000000636F756E74726965730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.scan  {pushdown = ["info in ('Germany', 'German', 'USA', 'American')"], rows = 695424.375 : f64, table_identifier = "movie_info", total_rows = 0x416C4C0100000000 : f64} strategy = full columns: {info => @mi::@info({type = !db.string}), info_type_id => @mi::@info_type_id({type = i32}), movie_id => @mi::@movie_id({type = i32})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F000001000000000000000000010002000702000300010000000000000003000400000000000000000004000500000000000000000005000600040000000000000007000000000000004765726D616E7906000000000000004765726D616E03000000000000005553410800000000000000416D65726963616E0600FFFF0000FFFF0000"
    %8 = dbq.join inner %6, %7  on [@it1::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6154.1980088495575 : f64}
    %9 = dbq.join inner %5, %8  on [@mk::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2718863.378728006 : f64}
    %10 = dbq.scan  {pushdown = ["info == 'rating'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it2::@id({type = i32}), info => @it2::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020000020003000000000000000000030004000600000000000000726174696E670400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %11 = dbq.scan  {pushdown = ["info < '7.0'"], rows = 1167099.912109375 : f64, table_identifier = "movie_info_idx", total_rows = 0x41350EC300000000 : f64} strategy = full columns: {info => @mi_idx::@info({type = !db.string}), info_type_id => @mi_idx::@info_type_id({type = i32}), movie_id => @mi_idx::@movie_id({type = i32})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020002020003000000000000000000030004000300000000000000372E300400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %12 = dbq.join inner %10, %11  on [@it2::@id] = [@mi_idx::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 10328.317806277655 : f64}
    %13 = dbq.scan  {rows = 4.000000e+00 : f64, table_identifier = "company_type", total_rows = 4.000000e+00 : f64} strategy = full columns: {id => @ct::@id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %14 = dbq.scan  {pushdown = ["kind in ('movie', 'episode')"], rows = 2.000000e+00 : f64, table_identifier = "kind_type", total_rows = 7.000000e+00 : f64} strategy = full columns: {id => @kt::@id({type = i32}), kind => @kt::@kind({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006B696E64000001000000000000000000010002000702000300010000000000000003000400000000000000000004000500000000000000000005000600020000000000000005000000000000006D6F7669650700000000000000657069736F64650600FFFF0000FFFF0000"
    %15 = dbq.scan  {pushdown = ["imdb_index not null", "imdb_index not null", "production_year > 2009", "production_year not null", "production_year not null", "production_year not null"], rows = 12345.2734375 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32}), imdb_index => @t::@imdb_index__notnull({type = !db.string}), kind_id => @t::@kind_id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF00000600000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000402000300010000000000000003000400D9070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000696D64625F696E64657800000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000696D64625F696E64657800000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %16 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc::@company_id({type = i32}), company_type_id => @mc::@company_type_id({type = i32}), movie_id => @mc::@movie_id({type = i32}), note => @mc::@note({type = !db.nullable<!db.string>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %17 = dbq.filter %16 (%arg0: !tuples.tuple){
      %30 = db.constant("%(200%)%") : !db.string
      %31 = tuples.getcol %arg0 @mc::@note : !db.nullable<!db.string>
      %32 = db.runtime_call "Like"(%31, %30) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      tuples.return %32 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 287921.4619140625 : f64, selectivity = 0.16796875 : f64}
    %18 = dbq.filter %17 (%arg0: !tuples.tuple){
      %30 = db.constant("%(USA)%") : !db.string
      %31 = tuples.getcol %arg0 @mc::@note : !db.nullable<!db.string>
      %32 = db.runtime_call "Like"(%31, %30) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      %33 = db.not %32 : !db.nullable<i1>
      tuples.return %33 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 287921.4619140625 : f64, selectivity = 0.3017578125 : f64}
    %19 = dbq.join inner %15, %18  on [@t::@id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1405.8665132522583 : f64}
    %20 = dbq.join inner %14, %19  on [@kt::@id] = [@t::@kind_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 401.67614664350236 : f64}
    %21 = dbq.scan  {pushdown = ["country_code not null", "country_code not null", "country_code not null", "country_code != '[us]'"], rows = 130579.3876953125 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {id => @cn::@id({type = i32}), name => @cn::@name({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200010200030000000000000000000300040004000000000000005B75735D0400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %22 = dbq.join inner %20, %21  on [@mc::@company_id] = [@cn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 223.19699945327426 : f64}
    %23 = dbq.join inner %13, %22  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 223.19699945327426 : f64}
    %24 = dbq.scan  {pushdown = ["imdb_index not null", "imdb_index not null"], rows = 880.2177734375 : f64, table_identifier = "aka_name", total_rows = 9.013430e+05 : f64} strategy = full columns: {imdb_index => @ak::@imdb_index__notnull({type = !db.string})} datasource: "0000FEFF00000200000000000000FEFF00000A00000000000000696D64625F696E64657800000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000A00000000000000696D64625F696E64657800000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %25 = dbq.join inner %23, %24  on [@t::@imdb_index__notnull] = [@ak::@imdb_index__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 19646.196589669198 : f64}
    %26 = dbq.join inner %12, %25  on [@mi_idx::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 20291216.206271172 : f64}
    %27 = dbq.join inner %9, %26  on [@mi::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 5516904465308.292 : f64}
    %28 = dbq.join inner %2, %27  on [@n::@imdb_index__notnull] = [@ak::@imdb_index__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 1.6499187865569904E+23 : f64}
    %29 = dbq.aggregate %28 [] computes : [@tmp_attr_u_2::@min_0({type = !db.nullable<!db.string>}),@tmp_attr_u_1::@min_1({type = !db.nullable<!db.string>}),@tmp_attr::@min_2({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %30 = relalg.aggrfn min @cn::@name %arg0 : !db.nullable<!db.string>
      %31 = relalg.aggrfn min @mi_idx::@info %arg0 : !db.nullable<!db.string>
      %32 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %30, %31, %32 : !db.nullable<!db.string>, !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %29 [@tmp_attr_u_2::@min_0,@tmp_attr_u_1::@min_1,@tmp_attr::@min_2] => ["movie_company", "rating", "western_violent_movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>, min_2$0 : !db.nullable<!db.string>], ["movie_company", "rating", "western_violent_movie"]> {result_id = 0 : i32}
    return
  }
}

