module {
  dbq.table @part {columns = {p_brand = !db.char<10>, p_partkey = i32, p_size = i32, p_type = !db.string}, indexes = {part.pk = ["p_partkey"]}}
  dbq.table @partsupp {columns = {ps_partkey = i32, ps_suppkey = i32}, indexes = {partsupp.pk = ["ps_partkey", "ps_suppkey"]}}
  dbq.table @supplier {columns = {s_comment = !db.string, s_suppkey = i32}, indexes = {supplier.pk = ["s_suppkey"]}}
  func.func @main() {
    %0 = dbq.scan  {rows = 8.000000e+06 : f64, table_identifier = "partsupp", total_rows = 8.000000e+06 : f64} strategy = full columns: {ps_partkey => @partsupp::@ps_partkey({type = i32}), ps_suppkey => @partsupp::@ps_suppkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %1 = dbq.scan  {pushdown = ["p_brand != 'Brand#45'", "p_size in (49, 14, 23, 45, 19, 3, 36, 9)"], rows = 2.968750e+05 : f64, table_identifier = "part", total_rows = 2.000000e+06 : f64} strategy = full columns: {p_brand => @part::@p_brand({type = !db.char<10>}), p_partkey => @part::@p_partkey({type = i32}), p_size => @part::@p_size({type = i32}), p_type => @part::@p_type({type = !db.string})} datasource: "0000FEFF00000200000000000000FEFF00000700000000000000705F6272616E6400000100000000000000000001000200010200030000000000000000000300040008000000000000004272616E642334350400050000000000000000000500060000000000000000000600FFFFFEFF00000600000000000000705F73697A65000001000000000000000000010002000702000300010000000000000003000400000000000000000004000500010000000000000005000600080000000000000031000000000000000E0000000000000017000000000000002D0000000000000013000000000000000300000000000000240000000000000009000000000000000600FFFF0000FFFF0000"
    %2 = dbq.filter %1 (%arg0: !tuples.tuple){
      %9 = db.constant("MEDIUM POLISHED%") : !db.string
      %10 = tuples.getcol %arg0 @part::@p_type : !db.string
      %11 = db.runtime_call "Like"(%10, %9) : (!db.string, !db.string) -> i1
      %12 = db.not %11 : i1
      tuples.return %12 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 2.968240e+05 : f64, selectivity = 0.9599609375 : f64}
    %3 = dbq.scan  {rows = 1.000000e+05 : f64, table_identifier = "supplier", total_rows = 1.000000e+05 : f64} strategy = full columns: {s_comment => @supplier::@s_comment({type = !db.string}), s_suppkey => @supplier::@s_suppkey({type = i32})} datasource: "0000FEFF000000000000000000000000FFFF0000"
    %4 = dbq.filter %3 (%arg0: !tuples.tuple){
      %9 = db.constant("%Customer%Complaints%") : !db.string
      %10 = tuples.getcol %arg0 @supplier::@s_comment : !db.string
      %11 = db.runtime_call "Like"(%10, %9) : (!db.string, !db.string) -> i1
      tuples.return %11 : i1
    } attributes {evaluationCost = 1.000000e+03 : f64, rows = 5.600000e+01 : f64, selectivity = 9.765625E-4 : f64}
    %5 = dbq.join inner %2, %0  on [@part::@p_partkey] = [@partsupp::@ps_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 0x41321DE000000000 : f64}
    %6 = dbq.join anti %5, %4  on [@partsupp::@ps_suppkey] = [@supplier::@s_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 1186631.11424 : f64}
    %7 = dbq.aggregate %6 [@part::@p_brand,@part::@p_type,@part::@p_size] computes : [@tmp_attr::@count_0({type = i64})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      %9 = dbq.project distinct [@partsupp::@ps_suppkey] %arg0
      %10 = relalg.aggrfn count @partsupp::@ps_suppkey %9 : i64
      tuples.return %10 : i64
    } strategy = hash attributes {rows = 1186631.11424 : f64}
    %8 = dbq.sort %7 [(@tmp_attr::@count_0,desc),(@part::@p_brand,asc),(@part::@p_type,asc),(@part::@p_size,asc)] {rows = 1186631.11424 : f64}
    dbq.result %8 [@part::@p_brand,@part::@p_type,@part::@p_size,@tmp_attr::@count_0] => ["p_brand", "p_type", "p_size", "supplier_cnt"] : !subop.local_table<[p_brand$0 : !db.char<10>, p_type$0 : !db.string, p_size$0 : i32, count_0$0 : i64], ["p_brand", "p_type", "p_size", "supplier_cnt"]> {result_id = 0 : i32}
    return
  }
}

