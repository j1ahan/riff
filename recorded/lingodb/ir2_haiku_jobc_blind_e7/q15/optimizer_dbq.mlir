module {
  dbq.table @aka_title {columns = {movie_id = i32, title = !db.string}}
  dbq.table @company_name {columns = {id = i32, name_pcode_nf = !db.string, name_pcode_sf = !db.string}}
  dbq.table @company_type {columns = {id = i32}}
  dbq.table @info_type {columns = {id = i32, info = !db.string}}
  dbq.table @keyword {columns = {id = i32, phonetic_code = !db.string}}
  dbq.table @movie_companies {columns = {company_id = i32, company_type_id = i32, movie_id = i32}}
  dbq.table @movie_info {columns = {info_type_id = i32, movie_id = i32, note = !db.nullable<!db.string>}}
  dbq.table @movie_keyword {columns = {keyword_id = i32, movie_id = i32}}
  dbq.table @title {columns = {id = i32, title = !db.string}}
  func.func @main() {
    %0 = dbq.scan  {rows = 3.614720e+05 : f64, table_identifier = "aka_title", total_rows = 3.614720e+05 : f64} strategy = full columns: {movie_id => @at::@movie_id({type = i32}), title => @at::@title({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["country_code not null", "country_code == '[us]'", "country_code not null", "name_pcode_nf not null", "name_pcode_sf not null", "country_code not null", "name_pcode_nf not null", "name_pcode_sf not null"], rows = 80091.7509765625 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {id => @cn::@id({type = i32}), name_pcode_nf => @cn::@name_pcode_nf__notnull({type = !db.string}), name_pcode_sf => @cn::@name_pcode_sf__notnull({type = !db.string})} datasource: "0000FEFF00000800000000000000FEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200000200030000000000000000000300040004000000000000005B75735D0400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F736600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F736600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {rows = 4.000000e+00 : f64, table_identifier = "company_type", total_rows = 4.000000e+00 : f64} strategy = full columns: {id => @ct::@id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.scan  {pushdown = ["info == 'release dates'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it1::@id({type = i32}), info => @it1::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020000020003000000000000000000030004000D0000000000000072656C656173652064617465730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {pushdown = ["phonetic_code not null", "phonetic_code not null", "phonetic_code not null", "phonetic_code not null"], rows = 1.341700e+05 : f64, table_identifier = "keyword", total_rows = 1.341700e+05 : f64} strategy = full columns: {id => @k::@id({type = i32}), phonetic_code => @k::@phonetic_code__notnull({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000D0000000000000070686F6E657469635F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D0000000000000070686F6E657469635F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D0000000000000070686F6E657469635F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D0000000000000070686F6E657469635F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc::@company_id({type = i32}), company_type_id => @mc::@company_type_id({type = i32}), movie_id => @mc::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %6 = dbq.filter %1 (%arg0: !tuples.tuple){
      %20 = tuples.getcol %arg0 @cn::@name_pcode_sf__notnull : !db.string
      %21 = tuples.getcol %arg0 @cn::@name_pcode_nf__notnull : !db.string
      %22 = db.compare eq %20 : !db.string, %21 : !db.string
      tuples.return %22 : i1
    } attributes {evaluationCost = 1.800000e+01 : f64, rows = 76190.43359375 : f64, selectivity = 0.8212890625 : f64}
    %7 = dbq.join inner %6, %5  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 845928.54296875 : f64}
    %8 = dbq.scan  {pushdown = ["production_year not null", "production_year > 1990", "production_year not null", "production_year not null"], rows = 1740683.5546875 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000402000300010000000000000003000400C6070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %9 = dbq.join inner %7, %8  on [@mc::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 582401.97538375854 : f64}
    %10 = dbq.join inner %2, %9  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 582401.97538375854 : f64}
    %11 = dbq.scan  {rows = 4.523930e+06 : f64, table_identifier = "movie_keyword", total_rows = 4.523930e+06 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = i32}), movie_id => @mk::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %12 = dbq.join inner %4, %11  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4.523930e+06 : f64}
    %13 = dbq.join inner %10, %12  on [@cn::@name_pcode_sf__notnull,@cn::@name_pcode_nf__notnull,@mc::@movie_id] = [@k::@phonetic_code__notnull,@k::@phonetic_code__notnull,@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 2634745768.4978471 : f64}
    %14 = dbq.scan  {rows = 0x416C4C0100000000 : f64, table_identifier = "movie_info", total_rows = 0x416C4C0100000000 : f64} strategy = full columns: {info_type_id => @mi::@info_type_id({type = i32}), movie_id => @mi::@movie_id({type = i32}), note => @mi::@note({type = !db.nullable<!db.string>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %15 = dbq.filter %14 (%arg0: !tuples.tuple){
      %20 = db.constant("%internet%") : !db.string
      %21 = tuples.getcol %arg0 @mi::@note : !db.nullable<!db.string>
      %22 = db.runtime_call "Like"(%21, %20) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      tuples.return %22 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 14488.0078125 : f64, selectivity = 9.765625E-4 : f64}
    %16 = dbq.join inner %3, %15  on [@it1::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 128.2124585176991 : f64}
    %17 = dbq.join inner %16, %0  on [@mi::@movie_id] = [@at::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4634521.380530973 : f64}
    %18 = dbq.join inner %17, %13  on [@at::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1221078559636678.3 : f64}
    %19 = dbq.aggregate %18 [] computes : [@tmp_attr_u_1::@min_0({type = !db.nullable<!db.string>}),@tmp_attr::@min_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %20 = relalg.aggrfn min @at::@title %arg0 : !db.nullable<!db.string>
      %21 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %20, %21 : !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %19 [@tmp_attr_u_1::@min_0,@tmp_attr::@min_1] => ["aka_title", "internet_movie_title"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>], ["aka_title", "internet_movie_title"]> {result_id = 0 : i32}
    return
  }
}

