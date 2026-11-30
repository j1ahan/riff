module {
  dbq.table @company_type {columns = {id = i32, kind = !db.string}, indexes = {company_type.pk = ["id"]}}
  dbq.table @info_type {columns = {id = i32}, indexes = {info_type.pk = ["id"]}}
  dbq.table @movie_companies {columns = {company_type_id = i32, movie_id = i32, note = !db.nullable<!db.string>}, indexes = {movie_companies.pk = ["id"]}}
  dbq.table @movie_info {columns = {info = !db.string, info_type_id = i32, movie_id = i32}, indexes = {movie_info.pk = ["id"]}}
  dbq.table @title {columns = {id = i32, title = !db.string}, indexes = {title.pk = ["id"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["kind == 'production companies'"], rows = 1.000000e+00 : f64, table_identifier = "company_type", total_rows = 4.000000e+00 : f64} strategy = full columns: {id => @ct::@id({type = i32}), kind => @ct::@kind({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006B696E64000001000000000000000000010002000002000300000000000000000003000400140000000000000070726F64756374696F6E20636F6D70616E6965730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {rows = 1.130000e+02 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64, virtual} strategy = full columns: {id => @it::@id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %2 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_type_id => @mc::@company_type_id({type = i32}), movie_id => @mc::@movie_id({type = i32}), note => @mc::@note({type = !db.nullable<!db.string>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.filter %2 (%arg0: !tuples.tuple){
      %13 = db.constant("%(1994)%") : !db.string
      %14 = tuples.getcol %arg0 @mc::@note : !db.nullable<!db.string>
      %15 = db.runtime_call "Like"(%14, %13) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      tuples.return %15 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.418000e+03 : f64, selectivity = 0.001953125 : f64}
    %4 = dbq.filter %3 (%arg0: !tuples.tuple){
      %13 = db.constant("%(VHS)%") : !db.string
      %14 = tuples.getcol %arg0 @mc::@note : !db.nullable<!db.string>
      %15 = db.runtime_call "Like"(%14, %13) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      tuples.return %15 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.418000e+03 : f64, selectivity = 1.562500e-02 : f64}
    %5 = dbq.filter %4 (%arg0: !tuples.tuple){
      %13 = db.constant("%(USA)%") : !db.string
      %14 = tuples.getcol %arg0 @mc::@note : !db.nullable<!db.string>
      %15 = db.runtime_call "Like"(%14, %13) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      tuples.return %15 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 1.418000e+03 : f64, selectivity = 0.212890625 : f64}
    %6 = dbq.scan  {pushdown = ["info in ('USA', 'America')"], rows = 651960.3515625 : f64, table_identifier = "movie_info", total_rows = 0x416C4C0100000000 : f64} strategy = full columns: {info => @mi::@info({type = !db.string}), info_type_id => @mi::@info_type_id({type = i32}), movie_id => @mi::@movie_id({type = i32})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F000001000000000000000000010002000702000300010000000000000003000400000000000000000004000500000000000000000005000600020000000000000003000000000000005553410700000000000000416D65726963610600FFFF0000FFFF0000"
    %7 = dbq.scan  {pushdown = ["production_year not null", "production_year > 2010", "production_year not null", "production_year not null"], rows = 402455.9140625 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000402000300010000000000000003000400DA070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %8 = dbq.join inner %5, %7  on [@mc::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0.000000e+00 : f64}
    %9 = dbq.join inner %8, %6  on [@mc::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0.000000e+00 : f64}
    %10 = dbq.join inner %1, %9  on [@it::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "info_type.pk", nulls_equal = [0 : i8], rows = 0.000000e+00 : f64, table = "info_type"}
    %11 = dbq.join inner %10, %0  on [@mc::@company_type_id] = [@ct::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0.000000e+00 : f64}
    %12 = dbq.aggregate %11 [] computes : [@tmp_attr::@min_0({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %13 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %13 : !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %12 [@tmp_attr::@min_0] => ["american_vhs_movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>], ["american_vhs_movie"]> {result_id = 0 : i32}
    return
  }
}

