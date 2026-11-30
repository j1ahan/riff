module {
  dbq.table @aka_title {columns = {movie_id = i32}, indexes = {aka_title.pk = ["id"]}}
  dbq.table @company_name {columns = {id = i32, name = !db.string}, indexes = {company_name.pk = ["id"]}}
  dbq.table @company_type {columns = {id = i32}, indexes = {company_type.pk = ["id"]}}
  dbq.table @info_type {columns = {id = i32, info = !db.string}, indexes = {info_type.pk = ["id"]}}
  dbq.table @keyword {columns = {id = i32}, indexes = {keyword.pk = ["id"]}}
  dbq.table @movie_companies {columns = {company_id = i32, company_type_id = i32, movie_id = i32, note = !db.nullable<!db.string>}, indexes = {movie_companies.pk = ["id"]}}
  dbq.table @movie_info {columns = {info = !db.string, info_type_id = i32, movie_id = i32, note = !db.nullable<!db.string>}, indexes = {movie_info.pk = ["id"]}}
  dbq.table @movie_keyword {columns = {keyword_id = i32, movie_id = i32}, indexes = {movie_keyword.pk = ["id"]}}
  dbq.table @title {columns = {id = i32, title = !db.string}, indexes = {title.pk = ["id"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 3.614720e+05 : f64, table_identifier = "aka_title", total_rows = 3.614720e+05 : f64} strategy = full columns: {movie_id => @at::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["country_code not null", "country_code == '[us]'", "country_code not null", "name == 'YouTube'", "country_code not null"], rows = 229.4892578125 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {id => @cn::@id({type = i32}), name => @cn::@name({type = !db.string})} datasource: "0000FEFF00000500000000000000FEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200000200030000000000000000000300040004000000000000005B75735D0400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000004000000000000006E616D650000010000000000000000000100020000020003000000000000000000030004000700000000000000596F75547562650400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {rows = 4.000000e+00 : f64, table_identifier = "company_type", total_rows = 4.000000e+00 : f64, virtual} strategy = full columns: {id => @ct::@id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.scan  {pushdown = ["info == 'release dates'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it1::@id({type = i32}), info => @it1::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020000020003000000000000000000030004000D0000000000000072656C656173652064617465730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {rows = 1.341700e+05 : f64, table_identifier = "keyword", total_rows = 1.341700e+05 : f64} strategy = full columns: {id => @k::@id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc::@company_id({type = i32}), company_type_id => @mc::@company_type_id({type = i32}), movie_id => @mc::@movie_id({type = i32}), note => @mc::@note({type = !db.nullable<!db.string>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %6 = dbq.filter %5 (%arg0: !tuples.tuple){
      %22 = db.constant("%(worldwide)%") : !db.string
      %23 = tuples.getcol %arg0 @mc::@note : !db.nullable<!db.string>
      %24 = db.runtime_call "Like"(%23, %22) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      tuples.return %24 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 6.166400e+04 : f64, selectivity = 3.906250e-02 : f64}
    %7 = dbq.filter %6 (%arg0: !tuples.tuple){
      %22 = db.constant("%(200%)%") : !db.string
      %23 = tuples.getcol %arg0 @mc::@note : !db.nullable<!db.string>
      %24 = db.runtime_call "Like"(%23, %22) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      tuples.return %24 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 6.166400e+04 : f64, selectivity = 0.16796875 : f64}
    %8 = dbq.scan  {rows = 0x416C4C0100000000 : f64, table_identifier = "movie_info", total_rows = 0x416C4C0100000000 : f64} strategy = full columns: {info => @mi::@info({type = !db.string}), info_type_id => @mi::@info_type_id({type = i32}), movie_id => @mi::@movie_id({type = i32}), note => @mi::@note({type = !db.nullable<!db.string>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %9 = dbq.filter %8 (%arg0: !tuples.tuple){
      %22 = db.constant("%internet%") : !db.string
      %23 = tuples.getcol %arg0 @mi::@note : !db.nullable<!db.string>
      %24 = db.runtime_call "Like"(%23, %22) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      tuples.return %24 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.771000e+03 : f64, selectivity = 9.765625E-4 : f64}
    %10 = dbq.filter %9 (%arg0: !tuples.tuple){
      %22 = db.constant("USA:% 200%") : !db.string
      %23 = tuples.getcol %arg0 @mi::@info : !db.string
      %24 = db.runtime_call "Like"(%23, %22) : (!db.string, !db.string) -> i1
      tuples.return %24 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.771000e+03 : f64, selectivity = 0.0283203125 : f64}
    %11 = dbq.join inner %1, %7  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0.2624033498299978 : f64}
    %12 = dbq.scan  {pushdown = ["production_year not null", "production_year >= 2005", "production_year <= 2010", "production_year not null", "production_year not null"], rows = 696273.421875 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF00000500000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000502000300010000000000000003000400D5070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000302000300010000000000000003000400DA070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %13 = dbq.join inner %11, %12  on [@mc::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0.074337645411596501 : f64}
    %14 = dbq.join inner %2, %13  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "company_type.pk", nulls_equal = [0 : i8], rows = 0.074337645411596501 : f64, table = "company_type"}
    %15 = dbq.join inner %14, %10  on [@mc::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 13.165197002393739 : f64}
    %16 = dbq.join inner %3, %15  on [@it1::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0.11650616816277645 : f64}
    %17 = dbq.scan  {rows = 4.523930e+06 : f64, table_identifier = "movie_keyword", total_rows = 4.523930e+06 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = i32}), movie_id => @mk::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %18 = dbq.join inner %16, %17  on [@mi::@movie_id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 52706.574933662931 : f64}
    %19 = dbq.join inner %18, %4  on [@mk::@keyword_id] = [@k::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 52706.574933662931 : f64}
    %20 = dbq.join inner %19, %0  on [@mc::@movie_id] = [@at::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1905195105.4421005 : f64}
    %21 = dbq.aggregate %20 [] computes : [@tmp_attr_u_1::@min_0({type = !db.nullable<!db.string>}),@tmp_attr::@min_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %22 = relalg.aggrfn min @mi::@info %arg0 : !db.nullable<!db.string>
      %23 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %22, %23 : !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %21 [@tmp_attr_u_1::@min_0,@tmp_attr::@min_1] => ["release_date", "youtube_movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>], ["release_date", "youtube_movie"]> {result_id = 0 : i32}
    return
  }
}

