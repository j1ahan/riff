module {
  dbq.table @comp_cast_type {columns = {id = i32, kind = !db.string}}
  dbq.table @company_name {columns = {id = i32, name = !db.string, name_pcode_nf = !db.string, name_pcode_sf = !db.string}}
  dbq.table @company_type {columns = {id = i32}}
  dbq.table @complete_cast {columns = {movie_id = i32, status_id = i32, subject_id = i32}}
  dbq.table @info_type {columns = {id = i32, info = !db.string}}
  dbq.table @keyword {columns = {id = i32, keyword = !db.string}}
  dbq.table @kind_type {columns = {id = i32, kind = !db.string}}
  dbq.table @movie_companies {columns = {company_id = i32, company_type_id = i32, movie_id = i32, note = !db.nullable<!db.string>}}
  dbq.table @movie_info {columns = {info = !db.string, info_type_id = i32, movie_id = i32}}
  dbq.table @movie_info_idx {columns = {info = !db.string, info_type_id = i32, movie_id = i32}}
  dbq.table @movie_keyword {columns = {keyword_id = i32, movie_id = i32}}
  dbq.table @title {columns = {id = i32, kind_id = i32, title = !db.string}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["info == 'rating'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it2::@id({type = i32}), info => @it2::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020000020003000000000000000000030004000600000000000000726174696E670400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %1 = dbq.scan  {pushdown = ["info < '8.5'"], rows = 1338256.5966796875 : f64, table_identifier = "movie_info_idx", total_rows = 0x41350EC300000000 : f64} strategy = full columns: {info => @mi_idx::@info({type = !db.string}), info_type_id => @mi_idx::@info_type_id({type = i32}), movie_id => @mi_idx::@movie_id({type = i32})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020002020003000000000000000000030004000300000000000000382E350400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.join inner %0, %1  on [@it2::@id] = [@mi_idx::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 11842.97873167865 : f64}
    %3 = dbq.scan  {pushdown = ["kind != 'complete+verified'"], rows = 3.000000e+00 : f64, table_identifier = "comp_cast_type", total_rows = 4.000000e+00 : f64} strategy = full columns: {id => @cct2::@id({type = i32}), kind => @cct2::@kind({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006B696E640000010000000000000000000100020001020003000000000000000000030004001100000000000000636F6D706C6574652B76657269666965640400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {pushdown = ["kind == 'crew'"], rows = 1.000000e+00 : f64, table_identifier = "comp_cast_type", total_rows = 4.000000e+00 : f64} strategy = full columns: {id => @cct1::@id({type = i32}), kind => @cct1::@kind({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006B696E640000010000000000000000000100020000020003000000000000000000030004000400000000000000637265770400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %5 = dbq.scan  {pushdown = ["movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null", "movie_id not null"], rows = 1.350860e+05 : f64, table_identifier = "complete_cast", total_rows = 1.350860e+05 : f64} strategy = full columns: {movie_id => @cc::@movie_id__notnull({type = i32}), status_id => @cc::@status_id({type = i32}), subject_id => @cc::@subject_id({type = i32})} datasource: "0000FEFF00000A00000000000000FEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF000008000000000000006D6F7669655F696400000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.join inner %4, %5  on [@cct1::@id] = [@cc::@subject_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3.377150e+04 : f64}
    %7 = dbq.join inner %3, %6  on [@cct2::@id] = [@cc::@status_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 25328.625 : f64}
    %8 = dbq.join inner %2, %7  on [@mi_idx::@movie_id] = [@cc::@movie_id__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 29996636.717766419 : f64}
    %9 = dbq.scan  {rows = 4.000000e+00 : f64, table_identifier = "company_type", total_rows = 4.000000e+00 : f64} strategy = full columns: {id => @ct::@id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %10 = dbq.scan  {pushdown = ["country_code not null", "country_code not null", "name_pcode_sf not null", "country_code not null", "name_pcode_sf not null", "country_code != '[us]'", "name_pcode_nf not null", "name_pcode_nf not null"], rows = 130579.3876953125 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {id => @cn::@id({type = i32}), name => @cn::@name({type = !db.string}), name_pcode_nf => @cn::@name_pcode_nf__notnull({type = !db.string}), name_pcode_sf => @cn::@name_pcode_sf__notnull({type = !db.string})} datasource: "0000FEFF00000800000000000000FEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200010200030000000000000000000300040004000000000000005B75735D0400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F736600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F736600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %11 = dbq.filter %10 (%arg0: !tuples.tuple){
      %31 = tuples.getcol %arg0 @cn::@name_pcode_sf__notnull : !db.string
      %32 = tuples.getcol %arg0 @cn::@name_pcode_nf__notnull : !db.string
      %33 = db.compare eq %31 : !db.string, %32 : !db.string
      tuples.return %33 : i1
    } attributes {evaluationCost = 1.800000e+01 : f64, rows = 116810.0322265625 : f64, selectivity = 0.8212890625 : f64}
    %12 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc::@company_id({type = i32}), company_type_id => @mc::@company_type_id({type = i32}), movie_id => @mc::@movie_id({type = i32}), note => @mc::@note({type = !db.nullable<!db.string>})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %13 = dbq.filter %12 (%arg0: !tuples.tuple){
      %31 = db.constant("%(200%)%") : !db.string
      %32 = tuples.getcol %arg0 @mc::@note : !db.nullable<!db.string>
      %33 = db.runtime_call "Like"(%32, %31) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      tuples.return %33 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 287921.4619140625 : f64, selectivity = 0.16796875 : f64}
    %14 = dbq.filter %13 (%arg0: !tuples.tuple){
      %31 = db.constant("%(USA)%") : !db.string
      %32 = tuples.getcol %arg0 @mc::@note : !db.nullable<!db.string>
      %33 = db.runtime_call "Like"(%32, %31) : (!db.nullable<!db.string>, !db.string) -> !db.nullable<i1>
      %34 = db.not %33 : !db.nullable<i1>
      tuples.return %34 : !db.nullable<i1>
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 287921.4619140625 : f64, selectivity = 0.3017578125 : f64}
    %15 = dbq.join inner %11, %14  on [@cn::@id] = [@mc::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 143117.2110490799 : f64}
    %16 = dbq.join inner %9, %15  on [@ct::@id] = [@mc::@company_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 143117.2110490799 : f64}
    %17 = dbq.scan  {pushdown = ["kind in ('movie', 'episode')"], rows = 2.000000e+00 : f64, table_identifier = "kind_type", total_rows = 7.000000e+00 : f64} strategy = full columns: {id => @kt::@id({type = i32}), kind => @kt::@kind({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006B696E64000001000000000000000000010002000702000300010000000000000003000400000000000000000004000500000000000000000005000600020000000000000005000000000000006D6F7669650700000000000000657069736F64650600FFFF0000FFFF0000"
    %18 = dbq.scan  {pushdown = ["keyword in ('murder', 'murder-in-title', 'blood', 'violence')"], rows = 131.025390625 : f64, table_identifier = "keyword", total_rows = 1.341700e+05 : f64} strategy = full columns: {id => @k::@id({type = i32}), keyword => @k::@keyword({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000007000000000000006B6579776F7264000001000000000000000000010002000702000300010000000000000003000400000000000000000004000500000000000000000005000600040000000000000006000000000000006D75726465720F000000000000006D75726465722D696E2D7469746C650500000000000000626C6F6F64080000000000000076696F6C656E63650600FFFF0000FFFF0000"
    %19 = dbq.scan  {rows = 4.523930e+06 : f64, table_identifier = "movie_keyword", total_rows = 4.523930e+06 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = i32}), movie_id => @mk::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %20 = dbq.join inner %18, %19  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4417.900390625 : f64}
    %21 = dbq.scan  {pushdown = ["production_year > 2000", "production_year not null", "production_year not null", "production_year not null"], rows = 1390077.7890625 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32}), kind_id => @t::@kind_id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000402000300010000000000000003000400D0070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %22 = dbq.join inner %20, %21  on [@mk::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2428.9823436737061 : f64}
    %23 = dbq.join inner %17, %22  on [@kt::@id] = [@t::@kind_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 693.99495533534457 : f64}
    %24 = dbq.scan  {pushdown = ["info == 'countries'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it1::@id({type = i32}), info => @it1::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020000020003000000000000000000030004000900000000000000636F756E74726965730400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %25 = dbq.scan  {pushdown = ["info in ('Sweden', 'Norway', 'Germany', 'Denmark', 'Swedish', 'Danish', 'Norwegian', 'German', 'USA', 'American')"], rows = 738888.3984375 : f64, table_identifier = "movie_info", total_rows = 0x416C4C0100000000 : f64} strategy = full columns: {info => @mi::@info({type = !db.string}), info_type_id => @mi::@info_type_id({type = i32}), movie_id => @mi::@movie_id({type = i32})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020007020003000100000000000000030004000000000000000000040005000000000000000000050006000A00000000000000060000000000000053776564656E06000000000000004E6F7277617907000000000000004765726D616E79070000000000000044656E6D61726B070000000000000053776564697368060000000000000044616E69736809000000000000004E6F7277656769616E06000000000000004765726D616E03000000000000005553410800000000000000416D65726963616E0600FFFF0000FFFF0000"
    %26 = dbq.join inner %24, %25  on [@it1::@id] = [@mi::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6538.8353844026551 : f64}
    %27 = dbq.join inner %23, %26  on [@mk::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 453791.87705436919 : f64}
    %28 = dbq.join inner %16, %27  on [@mc::@movie_id] = [@mi::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 6494542784.0748281 : f64}
    %29 = dbq.join inner %8, %28  on [@cc::@movie_id__notnull] = [@mc::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0x43514D914A23F05B : f64}
    %30 = dbq.aggregate %29 [] computes : [@tmp_attr_u_2::@min_0({type = !db.nullable<!db.string>}),@tmp_attr_u_1::@min_1({type = !db.nullable<!db.string>}),@tmp_attr::@min_2({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %31 = relalg.aggrfn min @cn::@name %arg0 : !db.nullable<!db.string>
      %32 = relalg.aggrfn min @mi_idx::@info %arg0 : !db.nullable<!db.string>
      %33 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %31, %32, %33 : !db.nullable<!db.string>, !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %30 [@tmp_attr_u_2::@min_0,@tmp_attr_u_1::@min_1,@tmp_attr::@min_2] => ["movie_company", "rating", "complete_euro_dark_movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>, min_2$0 : !db.nullable<!db.string>], ["movie_company", "rating", "complete_euro_dark_movie"]> {result_id = 0 : i32}
    return
  }
}

