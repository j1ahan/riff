module {
  dbq.table @company_name {columns = {id = i32, name = !db.string}, indexes = {company_name.pk = ["id"]}}
  dbq.table @info_type {columns = {id = i32, info = !db.string}, indexes = {info_type.pk = ["id"]}}
  dbq.table @kind_type {columns = {id = i32, kind = !db.string}, indexes = {kind_type.pk = ["id"]}}
  dbq.table @link_type {columns = {id = i32, link = !db.string}, indexes = {link_type.pk = ["id"]}}
  dbq.table @movie_companies {columns = {company_id = i32, movie_id = i32}, indexes = {movie_companies.pk = ["id"]}}
  dbq.table @movie_info_idx {columns = {info = !db.string, info_type_id = i32, movie_id = i32}, indexes = {movie_info_idx.pk = ["id"]}}
  dbq.table @movie_link {columns = {link_type_id = i32, linked_movie_id = i32, movie_id = i32}, indexes = {movie_link.pk = ["id"]}}
  dbq.table @title {columns = {id = i32, kind_id = i32, title = !db.string}, indexes = {title.pk = ["id"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 2.349970e+05 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64, virtual} strategy = full columns: {id => @cn2::@id({type = i32}), name => @cn2::@name({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["kind in ('tv series', 'episode')"], rows = 2.000000e+00 : f64, table_identifier = "kind_type", total_rows = 7.000000e+00 : f64} strategy = full columns: {id => @kt1::@id({type = i32}), kind => @kt1::@kind({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006B696E64000001000000000000000000010002000702000300010000000000000003000400000000000000000004000500000000000000000005000600020000000000000009000000000000007476207365726965730700000000000000657069736F64650600FFFF0000FFFF0000"
    %2 = dbq.scan  {rows = 0x41434A1C00000000 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64, virtual} strategy = full columns: {id => @t1::@id({type = i32}), kind_id => @t1::@kind_id({type = i32}), title => @t1::@title({type = !db.string})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.scan  {pushdown = ["info == 'rating'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it1::@id({type = i32}), info => @it1::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020000020003000000000000000000030004000600000000000000726174696E670400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.scan  {pushdown = ["kind in ('tv series', 'episode')"], rows = 2.000000e+00 : f64, table_identifier = "kind_type", total_rows = 7.000000e+00 : f64} strategy = full columns: {id => @kt2::@id({type = i32}), kind => @kt2::@kind({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006B696E64000001000000000000000000010002000702000300010000000000000003000400000000000000000004000500000000000000000005000600020000000000000009000000000000007476207365726965730700000000000000657069736F64650600FFFF0000FFFF0000"
    %5 = dbq.scan  {pushdown = ["info == 'rating'"], rows = 1.000000e+00 : f64, table_identifier = "info_type", total_rows = 1.130000e+02 : f64} strategy = full columns: {id => @it2::@id({type = i32}), info => @it2::@info({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020000020003000000000000000000030004000600000000000000726174696E670400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %6 = dbq.scan  {pushdown = ["link in ('sequel', 'follows', 'followed by')"], rows = 2.000000e+00 : f64, table_identifier = "link_type", total_rows = 1.800000e+01 : f64} strategy = full columns: {id => @lt::@id({type = i32}), link => @lt::@link({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000004000000000000006C696E6B0000010000000000000000000100020007020003000100000000000000030004000000000000000000040005000000000000000000050006000300000000000000060000000000000073657175656C0700000000000000666F6C6C6F77730B00000000000000666F6C6C6F7765642062790600FFFF0000FFFF0000"
    %7 = dbq.scan  {rows = 2.999700e+04 : f64, table_identifier = "movie_link", total_rows = 2.999700e+04 : f64} strategy = full columns: {link_type_id => @ml::@link_type_id({type = i32}), linked_movie_id => @ml::@linked_movie_id({type = i32}), movie_id => @ml::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %8 = dbq.join inner %6, %7  on [@lt::@id] = [@ml::@link_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2.315000e+03 : f64}
    %9 = dbq.scan  {pushdown = ["production_year not null", "production_year >= 2000", "production_year <= 2010", "production_year not null", "production_year not null"], rows = 1037002.96875 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t2::@id({type = i32}), kind_id => @t2::@kind_id({type = i32}), title => @t2::@title({type = !db.string})} datasource: "0000FEFF00000500000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000502000300010000000000000003000400D0070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000302000300010000000000000003000400DA070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %10 = dbq.join inner %8, %9  on [@ml::@linked_movie_id] = [@t2::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 9.460000e+02 : f64}
    %11 = dbq.scan  {pushdown = ["info < '3.5'"], rows = 692712.880859375 : f64, table_identifier = "movie_info_idx", total_rows = 0x41350EC300000000 : f64} strategy = full columns: {info => @mi_idx2::@info({type = !db.string}), info_type_id => @mi_idx2::@info_type_id({type = i32}), movie_id => @mi_idx2::@movie_id({type = i32})} datasource: "0000FEFF00000100000000000000FEFF00000400000000000000696E666F0000010000000000000000000100020002020003000000000000000000030004000300000000000000332E350400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %12 = dbq.join inner %10, %11  on [@ml::@linked_movie_id] = [@mi_idx2::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.271000e+03 : f64}
    %13 = dbq.join inner %5, %12  on [@it2::@id] = [@mi_idx2::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2.900000e+01 : f64}
    %14 = dbq.join inner %4, %13  on [@kt2::@id] = [@t2::@kind_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2.100000e+01 : f64}
    %15 = dbq.scan  {rows = 0x41350EC300000000 : f64, table_identifier = "movie_info_idx", total_rows = 0x41350EC300000000 : f64} strategy = full columns: {info => @mi_idx1::@info({type = !db.string}), info_type_id => @mi_idx1::@info_type_id({type = i32}), movie_id => @mi_idx1::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %16 = dbq.join inner %14, %15  on [@ml::@movie_id] = [@mi_idx1::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5.700000e+01 : f64}
    %17 = dbq.join inner %3, %16  on [@it1::@id] = [@mi_idx1::@info_type_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.900000e+01 : f64}
    %18 = dbq.join inner %2, %17  on [@t1::@id] = [@ml::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "title.pk", nulls_equal = [0 : i8], rows = 1.900000e+01 : f64, table = "title"}
    %19 = dbq.join inner %1, %18  on [@kt1::@id] = [@t1::@kind_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.900000e+01 : f64}
    %20 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc1::@company_id({type = i32}), movie_id => @mc1::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %21 = dbq.join inner %19, %20  on [@mi_idx1::@movie_id] = [@mc1::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5.100000e+01 : f64}
    %22 = dbq.scan  {pushdown = ["country_code not null", "country_code != '[us]'", "country_code not null", "country_code not null"], rows = 130579.3876953125 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {id => @cn1::@id({type = i32}), name => @cn1::@name({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200010200030000000000000000000300040004000000000000005B75735D0400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000C00000000000000636F756E7472795F636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %23 = dbq.join inner %21, %22  on [@mc1::@company_id] = [@cn1::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4.600000e+01 : f64}
    %24 = dbq.scan  {rows = 0x4143E7F480000000 : f64, table_identifier = "movie_companies", total_rows = 0x4143E7F480000000 : f64} strategy = full columns: {company_id => @mc2::@company_id({type = i32}), movie_id => @mc2::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %25 = dbq.join inner %23, %24  on [@mi_idx2::@movie_id] = [@mc2::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.140000e+02 : f64}
    %26 = dbq.join inner %0, %25  on [@cn2::@id] = [@mc2::@company_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = index_nl build = left attributes {index = "company_name.pk", nulls_equal = [0 : i8], rows = 1.140000e+02 : f64, table = "company_name"}
    %27 = dbq.aggregate %26 [] computes : [@tmp_attr_u_5::@min_0({type = !db.nullable<!db.string>}),@tmp_attr_u_4::@min_1({type = !db.nullable<!db.string>}),@tmp_attr_u_3::@min_2({type = !db.nullable<!db.string>}),@tmp_attr_u_2::@min_3({type = !db.nullable<!db.string>}),@tmp_attr_u_1::@min_4({type = !db.nullable<!db.string>}),@tmp_attr::@min_5({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %28 = relalg.aggrfn min @cn1::@name %arg0 : !db.nullable<!db.string>
      %29 = relalg.aggrfn min @cn2::@name %arg0 : !db.nullable<!db.string>
      %30 = relalg.aggrfn min @mi_idx1::@info %arg0 : !db.nullable<!db.string>
      %31 = relalg.aggrfn min @mi_idx2::@info %arg0 : !db.nullable<!db.string>
      %32 = relalg.aggrfn min @t1::@title %arg0 : !db.nullable<!db.string>
      %33 = relalg.aggrfn min @t2::@title %arg0 : !db.nullable<!db.string>
      tuples.return %28, %29, %30, %31, %32, %33 : !db.nullable<!db.string>, !db.nullable<!db.string>, !db.nullable<!db.string>, !db.nullable<!db.string>, !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %27 [@tmp_attr_u_5::@min_0,@tmp_attr_u_4::@min_1,@tmp_attr_u_3::@min_2,@tmp_attr_u_2::@min_3,@tmp_attr_u_1::@min_4,@tmp_attr::@min_5] => ["first_company", "second_company", "first_rating", "second_rating", "first_movie", "second_movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>, min_2$0 : !db.nullable<!db.string>, min_3$0 : !db.nullable<!db.string>, min_4$0 : !db.nullable<!db.string>, min_5$0 : !db.nullable<!db.string>], ["first_company", "second_company", "first_rating", "second_rating", "first_movie", "second_movie"]> {result_id = 0 : i32, workers = 8 : i64}
    return
  }
}

