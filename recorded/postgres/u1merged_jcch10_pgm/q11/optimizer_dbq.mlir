module {
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER}}
  dbq.table @partsupp {columns = {ps_availqty = INTEGER, ps_partkey = INTEGER, ps_suppkey = INTEGER, ps_supplycost = DECIMAL}}
  dbq.table @supplier {columns = {s_nationkey = INTEGER, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["n_name = 'GERMANY'"], rows = 1.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64, pg_access = "seq", pg_indexes = "nation_pkey on (n_nationkey)"} strategy = full columns: {n_name => @nation::@n_name({type = VARCHAR}), n_nationkey => @nation::@n_nationkey({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["n_name = 'GERMANY'"], rows = 1.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64, pg_access = "seq", pg_indexes = "nation_pkey on (n_nationkey)"} strategy = full columns: {n_name => @nation_1::@n_name({type = VARCHAR}), n_nationkey => @nation_1::@n_nationkey({type = INTEGER})}
    %2 = dbq.scan  {rows = 7999067.0 : f64, table_identifier = "partsupp", total_rows = 7999067.0 : f64, pg_access = "seq", pg_indexes = "partsupp_pkey on (ps_partkey ps_suppkey)"} strategy = full columns: {ps_availqty => @partsupp::@ps_availqty({type = INTEGER}), ps_partkey => @partsupp::@ps_partkey({type = INTEGER}), ps_suppkey => @partsupp::@ps_suppkey({type = INTEGER}), ps_supplycost => @partsupp::@ps_supplycost({type = DECIMAL})}
    %3 = dbq.scan  {rows = 7999067.0 : f64, table_identifier = "partsupp", total_rows = 7999067.0 : f64, pg_access = "seq", pg_indexes = "partsupp_pkey on (ps_partkey ps_suppkey)"} strategy = full columns: {ps_availqty => @partsupp_1::@ps_availqty({type = INTEGER}), ps_suppkey => @partsupp_1::@ps_suppkey({type = INTEGER}), ps_supplycost => @partsupp_1::@ps_supplycost({type = DECIMAL})}
    %4 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64, pg_access = "seq", pg_indexes = "supplier_pkey on (s_suppkey)"} strategy = full columns: {s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %5 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64, pg_access = "seq", pg_indexes = "supplier_pkey on (s_suppkey)"} strategy = full columns: {s_nationkey => @supplier_1::@s_nationkey({type = INTEGER}), s_suppkey => @supplier_1::@s_suppkey({type = INTEGER})}
    %6 = dbq.join inner %1, %5  on [@nation_1::@n_nationkey] = [@supplier_1::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4000.0 : f64, pg_method = "hash"}
    %7 = dbq.join inner %6, %3  on [@supplier_1::@s_suppkey] = [@partsupp_1::@ps_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 319963.0 : f64, pg_method = "hash"}
    %8 = dbq.join inner %0, %4  on [@nation::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4000.0 : f64, pg_method = "hash"}
    %9 = dbq.join inner %8, %2  on [@supplier::@s_suppkey] = [@partsupp::@ps_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 319963.0 : f64, pg_method = "hash"}
    %10 = dbq.fence %7, %9 computes : [@out::@ps_partkey({type = INTEGER}),@out::@value({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @partsupp::@ps_partkey : INTEGER
      duck.aggregate sum((@partsupp::@ps_supplycost * @partsupp::@ps_availqty)) : DECIMAL
      duck.having sum((@partsupp::@ps_supplycost * @partsupp::@ps_availqty)) > (InitPlan expr_1).col1 : BOOLEAN
      tuples.return
    }
    dbq.result %10 [@out::@ps_partkey,@out::@value] => ["ps_partkey", "value"] {result_id = 0 : i32, workers = 2}
    return
  }
}
