module {
  dbq.table @comp_cast_type {columns = {id = i32, kind = !db.string}}
  dbq.table @company_name {columns = {id = i32, name_pcode_nf = !db.string, name_pcode_sf = !db.string}}
  dbq.table @company_type {columns = {id = i32}}
  dbq.table @complete_cast {columns = {movie_id = i32, status_id = i32}}
  dbq.table @info_type {columns = {id = i32, info = !db.string}}
  dbq.table @keyword {columns = {id = i32}}
  dbq.table @kind_type {columns = {id = i32, kind = !db.string}}
  dbq.table @movie_companies {columns = {company_id = i32, company_type_id = i32, movie_id = i32}}
  dbq.table @movie_info {columns = {info = !db.string, info_type_id = i32, movie_id = i32, note = !db.nullable<!db.string>}}
  dbq.table @movie_keyword {columns = {keyword_id = i32, movie_id = i32}}
  dbq.table @title {columns = {id = i32, kind_id = i32, title = !db.string}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null"], rows = 1.350860e+05 : f64, table_identifier = "complete_cast", total_rows = 1.350860e+05 : f64} strategy = full columns: {movie_id => @cc::@movie_id__notnull({type = i32}), status_id => @cc::@status_id({type = i32})} datasource: "0000FEFF00000800000000000000FEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["kind == 'complete+verified'"], rows = 1.000000e+00 : f64, table_identifier = "comp_cast_type", total_rows = 4.000000e+00 : f64} strategy = full columns: {id => @cct1::@id({type = i32}), kind => @cct1::@kind({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006B696E640000010000000000000000000100020000020003000000000000000000030004001100000000000000636F6D706C6574652B76657269666965640400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.filter %0 (%arg0: !tuples.tuple){
      %26 = db.constant(true) : i1
      tuples.return %26 : i1
    } attributes {evaluationCost = 0.000000e+00 : f64, rows = 1.350860e+05 : f64, selectivity = 1.000000e+00 : f64}
    %3 = dbq.scan  {pushdown = ["country_code not null", "country_code == '[us]'", "country_code not null", "name_pcode_nf not null", "name_pcode_sf not null", "country_code not null", "name_pcode_nf not null", "name_pcode_sf not null"], rows = 80091.7509765625 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {id => @cn::@id({type = i32}), name_pcode_nf => @cn::@name_pcode_nf__notnull({type = !db.string}), name_pcode_sf => @cn::@name_pcode_sf__notnull({type = !db.string})} datasource: "0000FEFF00000800000000000000FEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200000200030000000000000000000300040004000000000000005B75735D0400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F736600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F736600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.join inner %1, %2  on [@cct1::@id] = [@cc::@status_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3.377150e+04 : f64}
    %5 = dbq.filter %3 (%arg0: !tuples.tuple){
      %26 = tuples.getcol %arg0 @cn::@name_pcode_nf__notnull : !db.string
      %27 = tuples.getcol %arg0 @cn::@name_pcode_sf__notnull : !db.string
      %28 = db.compare eq %26 : !db.string, %27 : !db.string
      tuples.return %28 : i1
    } attributes {evaluationCost = 1.800000e+01 : f64, rows = 76190.43359375 : f64, selectivity = 0.8212890625 : f64}
    %6 = dbq.scan  {rows = 4.000000e+00 : f64, table_identifier = "company_type", total_rows = 4.000000e+00 : f64} strategy = full columns: {id => @ct::@id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %7 = dbq.scan  {pushdown = ["info == 'release dates'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it1::@id({type = i32}), info => @it1::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020000020003000000000000000000030004000D0000000000000072656C656173652064617465730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %8 = dbq.scan  {rows = 1.341700e+05 : f64, table_identifier = "keyword", total_rows = 1.341700e+05 : f64} strategy = full columns: {id => @k::@id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %9 = dbq.scan  {pushdown = ["kind in ('movie')"], rows = 1.000000e+00 : f64, table_identifier = "kind_type", total_rows = 7.000000e+00 : f64} strategy = full columns: {id => @kt::@id({type = i32}), kind => @kt::@kind({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006B696E64000001000000000000000000010002000702000300010000000000000003000400000000000000000004000500000000000000000005000600010000000000000005000000000000006D6F7669650600FFFF0000FFFF0000"
    %10 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc::@company_id({type = i32}), company_type_id => @mc::@company_type_id({type = i32}), movie_id => @mc::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %11 = dbq.scan  {rows = 0x416C4C0100000000 : f64, table_identifier = "movie_info", total_rows = 0x416C4C0100000000 : f64} strategy = full columns: {info => @mi::@info({type = !db.string}), info_type_id => @mi::@info_type_id({type = i32}), movie_id => @mi::@movie_id({type = i32}), note => @mi::@note({type = !db.nullable<!db.string>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %12 = dbq.filter %11 (%arg0: !tuples.tuple){
      %26 = db.constant("%internet%") : !db.string
      %27 = tuples.getcol %arg0 @mi::@note : !db.nullable<!db.string>
      %28 = db.runtime_call "Like"(%27, %26) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      tuples.return %28 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 14488.0078125 : f64, selectivity = 9.765625E-4 : f64}
    %13 = dbq.filter %12 (%arg0: !tuples.tuple){
      %26 = db.constant("USA:% 200%") : !db.string
      %27 = db.constant("USA:% 199%") : !db.string
      %28 = tuples.getcol %arg0 @mi::@info : !db.string
      %29 = db.runtime_call "Like"(%28, %27) : (!db.string, !db.string) -> i1
      %30 = db.runtime_call "Like"(%28, %26) : (!db.string, !db.string) -> i1
      %31 = db.or %29, %30 : i1, i1
      tuples.return %31 : i1
    } attributes {evaluationCost = 2.002000e+03 : f64, rows = 14488.0078125 : f64, selectivity = 0.03515625 : f64}
    %14 = dbq.scan  {pushdown = ["production_year not null", "production_year > 1999", "production_year not null", "production_year not null"], rows = 1439458.8828125 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32}), kind_id => @t::@kind_id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000402000300010000000000000003000400CF070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %15 = dbq.join inner %9, %14  on [@kt::@id] = [@t::@kind_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 205636.98325892855 : f64}
    %16 = dbq.join inner %15, %10  on [@t::@id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 212210.12932477676 : f64}
    %17 = dbq.join inner %5, %16  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 68802.502867017465 : f64}
    %18 = dbq.join inner %6, %17  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 68802.502867017465 : f64}
    %19 = dbq.join inner %4, %18  on [@cc::@movie_id__notnull] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 232356372.55734801 : f64}
    %20 = dbq.scan  {rows = 4.523930e+06 : f64, table_identifier = "movie_keyword", total_rows = 4.523930e+06 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = i32}), movie_id => @mk::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %21 = dbq.join inner %7, %13  on [@it1::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 128.2124585176991 : f64}
    %22 = dbq.join inner %8, %20  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4.523930e+06 : f64}
    %23 = dbq.join inner %21, %22  on [@mi::@movie_id] = [@mk::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 58002418.746197455 : f64}
    %24 = dbq.join inner %23, %19  on [@mi::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1347723161941876.3 : f64}
    %25 = dbq.aggregate %24 [] computes : [@tmp_attr_u_1::@min_0({type = !db.nullable<!db.string>}),@tmp_attr::@min_1({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %26 = relalg.aggrfn min @kt::@kind %arg0 : !db.nullable<!db.string>
      %27 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %26, %27 : !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %25 [@tmp_attr_u_1::@min_0,@tmp_attr::@min_1] => ["movie_kind", "complete_us_internet_movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>], ["movie_kind", "complete_us_internet_movie"]> {result_id = 0 : i32}
    return
  }
}

