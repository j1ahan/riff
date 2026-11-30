module {
  dbq.table @company_type {columns = {id = i32, kind = !db.string}, indexes = {company_type.pk = ["id"]}}
  dbq.table @info_type {columns = {id = i32, info = !db.string}, indexes = {info_type.pk = ["id"]}}
  dbq.table @movie_companies {columns = {company_type_id = i32, movie_id = i32, note = !db.nullable<!db.string>}, indexes = {movie_companies.pk = ["id"]}}
  dbq.table @movie_info_idx {columns = {info_type_id = i32, movie_id = i32}, indexes = {movie_info_idx.pk = ["id"]}}
  dbq.table @title {columns = {id = i32, production_year = i32, title = !db.string}, indexes = {title.pk = ["id"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["kind == 'production companies'"], rows = 1.000000e+00 : f64, table_identifier = "company_type", total_rows = 4.000000e+00 : f64} strategy = full columns: {id => @ct::@id({type = i32}), kind => @ct::@kind({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006B696E64000001000000000000000000010002000002000300000000000000000003000400140000000000000070726F64756374696F6E20636F6D70616E6965730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["info == 'top 250 rank'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it::@id({type = i32}), info => @it::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020000020003000000000000000000030004000C00000000000000746F70203235302072616E6B0400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_type_id => @mc::@company_type_id({type = i32}), movie_id => @mc::@movie_id({type = i32}), note => @mc::@note({type = !db.nullable<!db.string>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.filter %2 (%arg0: !tuples.tuple){
      %12 = db.constant("%(co-production)%") : !db.string
      %13 = tuples.getcol %arg0 @mc::@note : !db.nullable<!db.string>
      %14 = db.runtime_call "Like"(%13, %12) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      tuples.return %14 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 20383.8203125 : f64, selectivity = 7.812500e-03 : f64}
    %4 = dbq.filter %3 (%arg0: !tuples.tuple){
      %12 = db.constant("%(as Metro-Goldwyn-Mayer Pictures)%") : !db.string
      %13 = tuples.getcol %arg0 @mc::@note : !db.nullable<!db.string>
      %14 = db.runtime_call "Like"(%13, %12) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      %15 = db.not %14 : !db.nullable<i1>
      tuples.return %15 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 20383.8203125 : f64, selectivity = 0.5146484375 : f64}
    %5 = dbq.scan  {rows = 0x41350EC300000000 : f64, table_identifier = "movie_info_idx", total_rows = 0x41350EC300000000 : f64} strategy = full columns: {info_type_id => @mi_idx::@info_type_id({type = i32}), movie_id => @mi_idx::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %6 = dbq.scan  {pushdown = ["production_year not null", "production_year > 2010", "production_year not null", "production_year not null"], rows = 402455.9140625 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32}), production_year => @t::@production_year__notnull({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000402000300010000000000000003000400DA070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.join inner %4, %6  on [@mc::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3244.6901473999023 : f64}
    %8 = dbq.join inner %0, %7  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 811.17253684997559 : f64}
    %9 = dbq.join inner %1, %5  on [@it::@id] = [@mi_idx::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12212.699115044248 : f64}
    %10 = dbq.join inner %8, %9  on [@mc::@movie_id] = [@mi_idx::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 990660.61229358951 : f64}
    %11 = dbq.aggregate %10 [] computes : [@tmp_attr_u_2::@min_0({type = !db.nullable<!db.string>}),@tmp_attr_u_1::@min_1({type = !db.nullable<!db.string>}),@tmp_attr::@min_2({type = !db.nullable<i32>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %12 = relalg.aggrfn min @mc::@note %arg0 : !db.nullable<!db.string>
      %13 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      %14 = relalg.aggrfn min @t::@production_year__notnull %arg0 : !db.nullable<i32>
      tuples.return %12, %13, %14 : !db.nullable<!db.string>, !db.nullable<!db.string>, !db.nullable<i32>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %11 [@tmp_attr_u_2::@min_0,@tmp_attr_u_1::@min_1,@tmp_attr::@min_2] => ["production_note", "movie_title", "movie_year"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>, min_2$0 : !db.nullable<i32>], ["production_note", "movie_title", "movie_year"]> {result_id = 0 : i32}
    return
  }
}

