module {
  dbq.table @aka_name {columns = {name_pcode_cf = !db.string, name_pcode_nf = !db.string, surname_pcode = !db.string}}
  dbq.table @cast_info {columns = {movie_id = i32, person_id = i32}}
  dbq.table @company_name {columns = {name_pcode_nf = !db.string, name_pcode_sf = !db.string}}
  dbq.table @keyword {columns = {id = i32, keyword = !db.string}}
  dbq.table @movie_keyword {columns = {keyword_id = i32, movie_id = i32}}
  dbq.table @name {columns = {id = i32, name = !db.string, name_pcode_cf = !db.string, surname_pcode = !db.string}}
  dbq.table @title {columns = {id = i32, title = !db.string}}
  func.func @main() {
    %0 = dbq.scan  {rows = 0x4181485BC0000000 : f64, table_identifier = "cast_info", total_rows = 0x4181485BC0000000 : f64} strategy = full columns: {movie_id => @ci::@movie_id({type = i32}), person_id => @ci::@person_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["keyword == 'marvel-cinematic-universe'"], rows = 131.025390625 : f64, table_identifier = "keyword", total_rows = 1.341700e+05 : f64} strategy = full columns: {id => @k::@id({type = i32}), keyword => @k::@keyword({type = !db.string})} datasource: "0000FEFF00000100000000000000FEFF000007000000000000006B6579776F726400000100000000000000000001000200000200030000000000000000000300040019000000000000006D617276656C2D63696E656D617469632D756E6976657273650400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %2 = dbq.scan  {rows = 4.523930e+06 : f64, table_identifier = "movie_keyword", total_rows = 4.523930e+06 : f64} strategy = full columns: {keyword_id => @mk::@keyword_id({type = i32}), movie_id => @mk::@movie_id({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %3 = dbq.scan  {pushdown = ["name_pcode_cf not null", "surname_pcode not null", "name_pcode_cf not null", "surname_pcode not null"], rows = 3227363.6357421875 : f64, table_identifier = "name", total_rows = 0x414FCBA180000000 : f64} strategy = full columns: {id => @n::@id({type = i32}), name => @n::@name({type = !db.string}), name_pcode_cf => @n::@name_pcode_cf__notnull({type = !db.string}), surname_pcode => @n::@surname_pcode__notnull({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000D000000000000006E616D655F70636F64655F636600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000007375726E616D655F70636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F636600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000007375726E616D655F70636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %4 = dbq.filter %3 (%arg0: !tuples.tuple){
      %16 = db.constant("%Downey%") : !db.string
      %17 = tuples.getcol %arg0 @n::@name : !db.string
      %18 = db.runtime_call "Like"(%17, %16) : (!db.string, !db.string) -> i1
      tuples.return %18 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 4069.8154296875 : f64, selectivity = 9.765625E-4 : f64}
    %5 = dbq.join inner %1, %2  on [@k::@id] = [@mk::@keyword_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4417.900390625 : f64}
    %6 = dbq.scan  {pushdown = ["production_year not null", "production_year > 2000", "production_year not null", "production_year not null"], rows = 1390077.7890625 : f64, table_identifier = "title", total_rows = 0x41434A1C00000000 : f64} strategy = full columns: {id => @t::@id({type = i32}), title => @t::@title({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F79656172000001000000000000000000010002000402000300010000000000000003000400D0070000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000F0000000000000070726F64756374696F6E5F7965617200000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %7 = dbq.join inner %5, %6  on [@mk::@movie_id] = [@t::@id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2428.9823436737061 : f64}
    %8 = dbq.join inner %4, %0  on [@n::@id] = [@ci::@person_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 35394.8671875 : f64}
    %9 = dbq.join inner %7, %8  on [@mk::@movie_id] = [@ci::@movie_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8597350.7455113307 : f64}
    %10 = dbq.scan  {pushdown = ["name_pcode_cf not null", "name_pcode_nf not null", "name_pcode_nf not null", "surname_pcode not null", "name_pcode_cf not null", "name_pcode_nf not null", "name_pcode_nf not null", "surname_pcode not null"], rows = 637277.66796875 : f64, table_identifier = "aka_name", total_rows = 9.013430e+05 : f64} strategy = full columns: {name_pcode_cf => @ak::@name_pcode_cf__notnull({type = !db.string}), name_pcode_nf => @ak::@name_pcode_nf__notnull({type = !db.string}), surname_pcode => @ak::@surname_pcode__notnull({type = !db.string})} datasource: "0000FEFF00000800000000000000FEFF00000D000000000000006E616D655F70636F64655F636600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000007375726E616D655F70636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F636600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000007375726E616D655F70636F646500000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %11 = dbq.scan  {pushdown = ["name_pcode_nf not null", "name_pcode_sf not null", "name_pcode_nf not null", "name_pcode_sf not null"], rows = 210671.138671875 : f64, table_identifier = "company_name", total_rows = 2.349970e+05 : f64} strategy = full columns: {name_pcode_nf => @cn::@name_pcode_nf__notnull({type = !db.string}), name_pcode_sf => @cn::@name_pcode_sf__notnull({type = !db.string})} datasource: "0000FEFF00000400000000000000FEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F736600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F6E6600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFFFEFF00000D000000000000006E616D655F70636F64655F736600000100000000000000000001000200060200030001000000000000000300040000000000000000000400050000000000000000000500060000000000000000000600FFFF0000FFFF0000"
    %12 = dbq.filter %11 (%arg0: !tuples.tuple){
      %16 = tuples.getcol %arg0 @cn::@name_pcode_nf__notnull : !db.string
      %17 = tuples.getcol %arg0 @cn::@name_pcode_sf__notnull : !db.string
      %18 = db.compare eq %16 : !db.string, %17 : !db.string
      tuples.return %18 : i1
    } attributes {evaluationCost = 1.800000e+01 : f64, rows = 193000.4658203125 : f64, selectivity = 0.8212890625 : f64}
    %13 = dbq.join inner %12, %10  on [@cn::@name_pcode_nf__notnull,@cn::@name_pcode_sf__notnull] = [@ak::@name_pcode_nf__notnull,@ak::@name_pcode_nf__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 1229948867.7485123 : f64}
    %14 = dbq.join inner %9, %13  on [@n::@name_pcode_cf__notnull,@n::@surname_pcode__notnull] = [@ak::@name_pcode_cf__notnull,@ak::@surname_pcode__notnull] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 105743018150784.91 : f64}
    %15 = dbq.aggregate %14 [] computes : [@tmp_attr_u_2::@min_0({type = !db.nullable<!db.string>}),@tmp_attr_u_1::@min_1({type = !db.nullable<!db.string>}),@tmp_attr::@min_2({type = !db.nullable<!db.string>})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %16 = relalg.aggrfn min @k::@keyword %arg0 : !db.nullable<!db.string>
      %17 = relalg.aggrfn min @n::@name %arg0 : !db.nullable<!db.string>
      %18 = relalg.aggrfn min @t::@title %arg0 : !db.nullable<!db.string>
      tuples.return %16, %17, %18 : !db.nullable<!db.string>, !db.nullable<!db.string>, !db.nullable<!db.string>
    } strategy = hash attributes {rows = 1.000000e+00 : f64}
    dbq.result %15 [@tmp_attr_u_2::@min_0,@tmp_attr_u_1::@min_1,@tmp_attr::@min_2] => ["movie_keyword", "actor_name", "marvel_movie"] : !subop.local_table<[min_0$0 : !db.nullable<!db.string>, min_1$0 : !db.nullable<!db.string>, min_2$0 : !db.nullable<!db.string>], ["movie_keyword", "actor_name", "marvel_movie"]> {result_id = 0 : i32}
    return
  }
}

