module {
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER}}
  dbq.table @partsupp {columns = {ps_availqty = INTEGER, ps_partkey = INTEGER, ps_suppkey = INTEGER, ps_supplycost = DECIMAL}}
  dbq.table @supplier {columns = {s_nationkey = INTEGER, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["n_name = Utf8('GERMANY')"], rows = 5.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @nation::@n_name({type = VARCHAR}), n_nationkey => @nation::@n_nationkey({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["n_name = Utf8('GERMANY')"], rows = 5.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @nation_2::@n_name({type = VARCHAR}), n_nationkey => @nation_2::@n_nationkey({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["Boolean(true)"], rows = 8000000.0 : f64, table_identifier = "partsupp", total_rows = 8000000.0 : f64} strategy = full columns: {ps_availqty => @partsupp::@ps_availqty({type = INTEGER}), ps_partkey => @partsupp::@ps_partkey({type = INTEGER}), ps_suppkey => @partsupp::@ps_suppkey({type = INTEGER}), ps_supplycost => @partsupp::@ps_supplycost({type = DECIMAL})}
    %3 = dbq.scan  {rows = 8000000.0 : f64, table_identifier = "partsupp", total_rows = 8000000.0 : f64} strategy = full columns: {ps_availqty => @partsupp_2::@ps_availqty({type = INTEGER}), ps_suppkey => @partsupp_2::@ps_suppkey({type = INTEGER}), ps_supplycost => @partsupp_2::@ps_supplycost({type = DECIMAL})}
    %4 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %5 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_nationkey => @supplier_2::@s_nationkey({type = INTEGER}), s_suppkey => @supplier_2::@s_suppkey({type = INTEGER})}
    %6 = dbq.join inner %4, %2  on [@supplier::@s_suppkey] = [@partsupp::@ps_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8000000.0 : f64}
    %7 = dbq.join inner %0, %6  on [@nation::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1600000.0 : f64}
    %8 = dbq.fence %7 computes : [@t6::@c0({type = INTEGER}),@t6::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @partsupp::@ps_partkey : INTEGER
      duck.aggregate sum(@partsupp::@ps_supplycost * CAST(@partsupp::@ps_availqty AS Decimal128(10, 0))) : DECIMAL
      duck.projection @partsupp::@ps_partkey : INTEGER
      duck.projection @partsupp::@ps_availqty : INTEGER
      duck.projection @partsupp::@ps_supplycost : DECIMAL
      tuples.return
    }
    %9 = dbq.join inner %5, %3  on [@supplier_2::@s_suppkey] = [@partsupp_2::@ps_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8000000.0 : f64}
    %10 = dbq.join inner %1, %9  on [@nation_2::@n_nationkey] = [@supplier_2::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1600000.0 : f64}
    %11 = dbq.fence %10 computes : [@t7::@c0({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_1 : VARCHAR
      duck.projection CAST(CAST(sum(partsupp.ps_supplycost * partsupp.ps_availqty) AS Float64) * Float64(0.00001) AS Decimal128(38, 15)) : DECIMAL
      duck.aggregate sum(@partsupp_2::@ps_supplycost * CAST(@partsupp_2::@ps_availqty AS Decimal128(10, 0))) : DECIMAL
      duck.projection @partsupp_2::@ps_availqty : INTEGER
      duck.projection @partsupp_2::@ps_supplycost : DECIMAL
      tuples.return
    }
    %12 = dbq.fence %8, %11 computes : [@out::@ps_partkey({type = INTEGER}),@out::@value({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: value DESC NULLS FIRST : VARCHAR
      duck.projection @t6::@c0 : INTEGER
      duck.projection @t6::@c1 AS value : DECIMAL
      duck.join inner Inner Join:  Filter: CAST(sum(partsupp.ps_supplycost * partsupp.ps_availqty) AS Decimal128(38, 15)) > __scalar_sq_1.sum(partsupp.ps_supplycost * partsupp.ps_availqty) * Float64(0.00001) : VARCHAR
      tuples.return
    }
    dbq.result %12 [@out::@ps_partkey,@out::@value] => ["ps_partkey", "value"] {result_id = 0 : i32, workers = 8}
    return
  }
}
