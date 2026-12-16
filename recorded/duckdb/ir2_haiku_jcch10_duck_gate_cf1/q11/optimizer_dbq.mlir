module {
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER}}
  dbq.table @partsupp {columns = {ps_availqty = INTEGER, ps_partkey = INTEGER, ps_suppkey = INTEGER, ps_supplycost = DECIMAL(12,2)}}
  dbq.table @supplier {columns = {s_nationkey = INTEGER, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 8000000.0 : f64, table_identifier = "partsupp", total_rows = 8000000.0 : f64} strategy = full columns: {ps_availqty => @partsupp::@ps_availqty({type = INTEGER}), ps_partkey => @partsupp::@ps_partkey({type = INTEGER}), ps_suppkey => @partsupp::@ps_suppkey({type = INTEGER}), ps_supplycost => @partsupp::@ps_supplycost({type = DECIMAL(12,2)})}
    %1 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["n_name = 'GERMANY'"], rows = 1.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @nation::@n_name({type = VARCHAR}), n_nationkey => @nation::@n_nationkey({type = INTEGER})}
    %3 = dbq.scan  {rows = 8000000.0 : f64, table_identifier = "partsupp", total_rows = 8000000.0 : f64} strategy = full columns: {ps_availqty => @partsupp_2::@ps_availqty({type = INTEGER}), ps_suppkey => @partsupp_2::@ps_suppkey({type = INTEGER}), ps_supplycost => @partsupp_2::@ps_supplycost({type = DECIMAL(12,2)})}
    %4 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_nationkey => @supplier_2::@s_nationkey({type = INTEGER}), s_suppkey => @supplier_2::@s_suppkey({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["n_name = 'GERMANY'"], rows = 1.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @nation_2::@n_name({type = VARCHAR}), n_nationkey => @nation_2::@n_nationkey({type = INTEGER})}
    %6 = dbq.join inner %2, %1  on [@nation::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3846.0 : f64}
    %7 = dbq.join inner %6, %0  on [@supplier::@s_suppkey] = [@partsupp::@ps_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 319285.0 : f64}
    %8 = dbq.join inner %5, %4  on [@nation_2::@n_nationkey] = [@supplier_2::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3846.0 : f64}
    %9 = dbq.join inner %8, %3  on [@supplier_2::@s_suppkey] = [@partsupp_2::@ps_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 319285.0 : f64}
    %10 = dbq.fence %7, %9 computes : [@out::@ps_partkey({type = INTEGER}),@out::@value({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection ps_partkey : INTEGER
      duck.projection value : DECIMAL(38,2)
      duck.filter (CAST(sum((ps_supplycost * CAST(ps_availqty AS DECIMAL(18,0)))) AS DECIMAL(38,12)) > SUBQUERY) : BOOLEAN
      duck.aggregate @partsupp::@ps_partkey : INTEGER
      duck.aggregate sum((@partsupp::@ps_supplycost * CAST(@partsupp::@ps_availqty AS DECIMAL(18,0)))) : DECIMAL(38,2)
      duck.projection (sum((ps_supplycost * CAST(ps_availqty AS DECIMAL(18,0)))) * CAST(0.0000100000 AS DECIMAL(38,10))) : DECIMAL(38,12)
      duck.aggregate sum((@partsupp_2::@ps_supplycost * CAST(@partsupp_2::@ps_availqty AS DECIMAL(18,0)))) : DECIMAL(38,2)
      tuples.return
    }
    dbq.result %10 [@out::@ps_partkey,@out::@value] => ["ps_partkey", "value"] {result_id = 0 : i32, workers = 8}
    return
  }
}
