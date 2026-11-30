module {
  dbq.table @company_name {columns = {id = i32, name = !db.string}, indexes = {company_name.pk = ["id"]}}
  dbq.table @company_type {columns = {id = i32, kind = !db.string}, indexes = {company_type.pk = ["id"]}}
  dbq.table @keyword {columns = {id = i32, keyword = !db.string}, indexes = {keyword.pk = ["id"]}}
  dbq.table @link_type {columns = {id = i32, link = !db.string}, indexes = {link_type.pk = ["id"]}}
  dbq.table @movie_companies {columns = {company_id = i32, company_type_id = i32, movie_id = i32, note = !db.nullable<!db.string>}, indexes = {movie_companies.pk = ["id"]}}
  dbq.table @movie_keyword {columns = {keyword_id = i32, movie_id = i32}, indexes = {movie_keyword.pk = ["id"]}}
  dbq.table @movie_link {columns = {link_type_id = i32, movie_id = i32}, indexes = {movie_link.pk = ["id"]}}
  dbq.table @title {columns = {id = i32, title = !db.string}, indexes = {title.pk = ["id"]}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["country_code not null", "country_code != '[pl]'", "country_code not null", "country_code not null"], rows = 209982.6708984375 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {id => @cn::@id({type = i32}), name => @cn::@name({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200010200030000000000000000000300040004000000000000005B706C5D0400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["kind == 'production companies'"], rows = 1.000000e+00 : f64, table_identifier = "company_type", total_rows = 4.000000e+00 : f64} strategy = full columns: {id => @ct::@id({type = i32}), kind => @ct::@kind({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006B696E64000001000000000000000000010002000002000300000000000000000003000400140000000000000070726F64756374696F6E20636F6D70616E6965730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.filter %0 (%arg0: !tuples.tuple){
      %19 = db.constant("%Warner%") : !db.string
      %20 = db.constant("%Film%") : !db.string
      %21 = tuples.getcol %arg0 @cn::@name : !db.string
      %22 = db.runtime_call "Like"(%21, %20) : (!db.string, !db.string) -> i1
      %23 = db.runtime_call "Like"(%21, %19) : (!db.string, !db.string) -> i1
      %24 = db.or %22, %23 : i1, i1
      tuples.return %24 : i1
    } attributes {evaluationCost = 2.002000e+03 : f64, rows = 4.830200e+04 : f64, selectivity = 0.236328125 : f64}
    %3 = dbq.scan  {pushdown = ["keyword == 'sequel'"], rows = 131.025390625 : f64, table_identifier = "keyword", total_rows = 1.341700e+05 : f64} strategy = full columns: {id => @k::@id({type = i32}), keyword => @k::@keyword({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000007000000000000006B6579776F7264000001000000000000000000010002000002000300000000000000000003000400060000000000000073657175656C0400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {rows = 1.800000e+01 : f64, table_identifier = "link_type", total_rows = 1.800000e+01 : f64} strategy = full columns: {id => @lt::@id({type = i32}), link => @lt::@link({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %5 = dbq.filter %4 (%arg0: !tuples.tuple){
      %19 = db.constant("%follow%") : !db.string
      %20 = tuples.getcol %arg0 @lt::@link : !db.string
      %21 = db.runtime_call "Like"(%20, %19) : (!db.string, !db.string) -> i1
      tuples.return %21 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 2.000000e+00 : f64, selectivity = 0.1111111111111111 : f64}
    %6 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc::@company_id({type = i32}), company_type_id => @mc::@company_type_id({type = i32}), movie_id => @mc::@movie_id({type = i32}), note => @mc::@note({type = !db.nullable<!db.string>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %7 = dbq.filter %6 (%arg0: !tuples.tuple){
      %19 = tuples.getcol %arg0 @mc::@note : !db.nullable<!db.string>
      %20 = db.isnull %19 : <!db.string>
      tuples.return %20 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 0x413368B500000000 : f64, selectivity = 0.4853515625 : f64}
    %8 = dbq.scan  {rows = 4.523930e+06 : f64, table_identifier = "movie_keyword", total_rows = 4.523930e+06 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = i32}), movie_id => @mk::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %9 = dbq.join inner %2, %7  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 261448.49797231454 : f64}
    %10 = dbq.join inner %1, %9  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 65362.124493078634 : f64}
    %11 = dbq.scan  {rows = 2.999700e+04 : f64, table_identifier = "movie_link", total_rows = 2.999700e+04 : f64} strategy = full columns: {link_type_id => @ml::@link_type_id({type = i32}), movie_id => @ml::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %12 = dbq.join inner %3, %8  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 33.717895207572482 : f64}
    %13 = dbq.scan  {pushdown = ["production_year not null", "production_year >= 1950", "production_year <= 2000", "production_year not null", "production_year not null"], rows = 901204.9609375 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF00000500000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F796561720000010000000000000000000100020005020003000100000000000000030004009E070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000302000300010000000000000003000400D0070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %14 = dbq.join inner %12, %13  on [@mk::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12.143625761380145 : f64}
    %15 = dbq.join inner %5, %11  on [@lt::@id] = [@ml::@link_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3.333000e+03 : f64}
    %16 = dbq.join inner %14, %15  on [@mk::@movie_id] = [@ml::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4047.4704662680024 : f64}
    %17 = dbq.join inner %16, %10  on [@mk::@movie_id] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 26455126.84982682 : f64}
    %18 = dbq.aggregate %17 [] computes : [@tmp_attr_u_2::@min_0({type = !db.nullable<!db.string>}),@tmp_attr_u_1::@min_1({type = !db.nullable<!db.string>}),@tmp_attr::@min_2({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %19 = relalg.aggrfn min @cn::@name %arg0 : !db.nullable<!db.string>
      %20 = relalg.aggrfn min @lt::@link %arg0 : !db.nullable<!db.string>
      %21 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %19, %20, %21 : !db.nullable<!db.string>, !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %18 [@tmp_attr_u_2::@min_0,@tmp_attr_u_1::@min_1,@tmp_attr::@min_2] => ["from_company", "movie_link_type", "non_polish_sequel_movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>, min_2$0 : !db.nullable<!db.string>], ["from_company", "movie_link_type", "non_polish_sequel_movie"]> {result_id = 0 : i32}
    return
  }
}

