module {
  dbq.table @comp_cast_type {columns = {id = i32, kind = !db.string}, indexes = {comp_cast_type.pk = ["id"]}}
  dbq.table @company_name {columns = {id = i32}, indexes = {company_name.pk = ["id"]}}
  dbq.table @company_type {columns = {id = i32}, indexes = {company_type.pk = ["id"]}}
  dbq.table @complete_cast {columns = {movie_id = i32, status_id = i32}, indexes = {complete_cast.pk = ["id"]}}
  dbq.table @info_type {columns = {id = i32, info = !db.string}, indexes = {info_type.pk = ["id"]}}
  dbq.table @keyword {columns = {id = i32}, indexes = {keyword.pk = ["id"]}}
  dbq.table @kind_type {columns = {id = i32, kind = !db.string}, indexes = {kind_type.pk = ["id"]}}
  dbq.table @movie_companies {columns = {company_id = i32, company_type_id = i32, movie_id = i32}, indexes = {movie_companies.pk = ["id"]}}
  dbq.table @movie_info {columns = {info = !db.string, info_type_id = i32, movie_id = i32, note = !db.nullable<!db.string>}, indexes = {movie_info.pk = ["id"]}}
  dbq.table @movie_keyword {columns = {keyword_id = i32, movie_id = i32}, indexes = {movie_keyword.pk = ["id"]}}
  dbq.table @title {columns = {id = i32, kind_id = i32, title = !db.string}, indexes = {title.pk = ["id"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1.341700e+05 : f64, table_identifier = "keyword", total_rows = 1.341700e+05 : f64, virtual} strategy = full columns: {id => @k::@id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {rows = 4.000000e+00 : f64, table_identifier = "company_type", total_rows = 4.000000e+00 : f64} strategy = full columns: {id => @ct::@id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.scan  {pushdown = ["kind in ('movie', 'tv movie', 'video movie', 'video game')"], rows = 4.000000e+00 : f64, table_identifier = "kind_type", total_rows = 7.000000e+00 : f64} strategy = full columns: {id => @kt::@id({type = i32}), kind => @kt::@kind({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006B696E64000001000000000000000000010002000702000300010000000000000003000400000000000000000004000500000000000000000005000600040000000000000005000000000000006D6F76696508000000000000007476206D6F7669650B00000000000000766964656F206D6F7669650A00000000000000766964656F2067616D650600FFFF0000FFFF0000"
    %3 = dbq.scan  {pushdown = ["info == 'release dates'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it1::@id({type = i32}), info => @it1::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020000020003000000000000000000030004000D0000000000000072656C656173652064617465730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {pushdown = ["kind == 'complete+verified'"], rows = 1.000000e+00 : f64, table_identifier = "comp_cast_type", total_rows = 4.000000e+00 : f64} strategy = full columns: {id => @cct1::@id({type = i32}), kind => @cct1::@kind({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006B696E640000010000000000000000000100020000020003000000000000000000030004001100000000000000636F6D706C6574652B76657269666965640400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.scan  {rows = 0x416C4C0100000000 : f64, table_identifier = "movie_info", total_rows = 0x416C4C0100000000 : f64} strategy = full columns: {info => @mi::@info({type = !db.string}), info_type_id => @mi::@info_type_id({type = i32}), movie_id => @mi::@movie_id({type = i32}), note => @mi::@note({type = !db.nullable<!db.string>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %6 = dbq.filter %5 (%arg0: !tuples.tuple){
      %25 = db.constant("%internet%") : !db.string
      %26 = tuples.getcol %arg0 @mi::@note : !db.nullable<!db.string>
      %27 = db.runtime_call "Like"(%26, %25) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      tuples.return %27 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.783000e+03 : f64, selectivity = 9.765625E-4 : f64}
    %7 = dbq.filter %6 (%arg0: !tuples.tuple){
      %25 = db.constant("USA:% 200%") : !db.string
      %26 = db.constant("USA:% 199%") : !db.string
      %27 = tuples.getcol %arg0 @mi::@info : !db.string
      %28 = db.runtime_call "Like"(%27, %26) : (!db.string, !db.string) -> i1
      %29 = db.runtime_call "Like"(%27, %25) : (!db.string, !db.string) -> i1
      %30 = db.or %28, %29 : i1, i1
      tuples.return %30 : i1
    } attributes {evaluationCost = 2.002000e+03 : f64, rows = 1.783000e+03 : f64, selectivity = 0.03515625 : f64}
    %8 = dbq.scan  {pushdown = ["movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null"], rows = 1.350860e+05 : f64, table_identifier = "complete_cast", total_rows = 1.350860e+05 : f64} strategy = full columns: {movie_id => @cc::@movie_id__notnull({type = i32}), status_id => @cc::@status_id({type = i32})} datasource: "0000FEFF00000800000000000000FEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %9 = dbq.filter %8 (%arg0: !tuples.tuple){
      %25 = db.constant(true) : i1
      tuples.return %25 : i1
    } attributes {evaluationCost = 0.000000e+00 : f64, rows = 1.350860e+05 : f64, selectivity = 1.000000e+00 : f64}
    %10 = dbq.join inner %7, %9  on [@mi::@movie_id] = [@cc::@movie_id__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4.000000e+01 : f64}
    %11 = dbq.join inner %4, %10  on [@cct1::@id] = [@cc::@status_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6.000000e+00 : f64}
    %12 = dbq.scan  {pushdown = ["production_year not null", "production_year > 1990", "production_year not null", "production_year not null"], rows = 1740683.5546875 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32}), kind_id => @t::@kind_id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000402000300010000000000000003000400C6070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %13 = dbq.join inner %11, %12  on [@mi::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6.000000e+00 : f64}
    %14 = dbq.join inner %3, %13  on [@it1::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6.000000e+00 : f64}
    %15 = dbq.join inner %2, %14  on [@kt::@id] = [@t::@kind_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6.000000e+00 : f64}
    %16 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc::@company_id({type = i32}), company_type_id => @mc::@company_type_id({type = i32}), movie_id => @mc::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %17 = dbq.join inner %15, %16  on [@cc::@movie_id__notnull] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7.000000e+00 : f64}
    %18 = dbq.scan  {pushdown = ["country_code not null", "country_code == '[us]'", "country_code not null", "country_code not null"], rows = 80091.7509765625 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {id => @cn::@id({type = i32})} datasource: "0000FEFF00000400000000000000FEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200000200030000000000000000000300040004000000000000005B75735D0400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %19 = dbq.join inner %17, %18  on [@mc::@company_id] = [@cn::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7.000000e+00 : f64}
    %20 = dbq.join inner %1, %19  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "company_type.pk", nulls_equal = [0 : i8], rows = 7.000000e+00 : f64, table = "company_type"}
    %21 = dbq.scan  {rows = 4.523930e+06 : f64, table_identifier = "movie_keyword", total_rows = 4.523930e+06 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = i32}), movie_id => @mk::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %22 = dbq.join inner %20, %21  on [@mi::@movie_id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6.280000e+02 : f64}
    %23 = dbq.join inner %0, %22  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "keyword.pk", nulls_equal = [0 : i8], rows = 6.280000e+02 : f64, table = "keyword"}
    %24 = dbq.aggregate %23 [] computes : [@tmp_attr_u_1::@min_0({type = !db.nullable<!db.string>}),@tmp_attr::@min_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %25 = relalg.aggrfn min @kt::@kind %arg0 : !db.nullable<!db.string>
      %26 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %25, %26 : !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %24 [@tmp_attr_u_1::@min_0,@tmp_attr::@min_1] => ["movie_kind", "complete_us_internet_movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>], ["movie_kind", "complete_us_internet_movie"]> {result_id = 0 : i32}
    return
  }
}

