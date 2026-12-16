module {
  dbq.table @lineitem {columns = {l_discount = DECIMAL(12,2), l_extendedprice = DECIMAL(12,2), l_orderkey = INTEGER, l_partkey = INTEGER, l_quantity = DECIMAL(12,2), l_suppkey = INTEGER}}
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER}}
  dbq.table @orders {columns = {o_orderdate = DATE, o_orderkey = INTEGER}}
  dbq.table @part {columns = {p_name = VARCHAR, p_partkey = INTEGER}}
  dbq.table @partsupp {columns = {ps_partkey = INTEGER, ps_suppkey = INTEGER, ps_supplycost = DECIMAL(12,2)}}
  dbq.table @supplier {columns = {s_nationkey = INTEGER, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 400000.0 : f64, table_identifier = "part", total_rows = 2000000.0 : f64} strategy = full columns: {p_name => @part::@p_name({type = VARCHAR}), p_partkey => @part::@p_partkey({type = INTEGER})}
    %1 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %2 = dbq.scan  {rows = 60000000.0 : f64, table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL(12,2)}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL(12,2)}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_partkey => @lineitem::@l_partkey({type = INTEGER}), l_quantity => @lineitem::@l_quantity({type = DECIMAL(12,2)}), l_suppkey => @lineitem::@l_suppkey({type = INTEGER})}
    %3 = dbq.scan  {rows = 8000000.0 : f64, table_identifier = "partsupp", total_rows = 8000000.0 : f64} strategy = full columns: {ps_partkey => @partsupp::@ps_partkey({type = INTEGER}), ps_suppkey => @partsupp::@ps_suppkey({type = INTEGER}), ps_supplycost => @partsupp::@ps_supplycost({type = DECIMAL(12,2)})}
    %4 = dbq.scan  {rows = 15000000.0 : f64, table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER})}
    %5 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @nation::@n_name({type = VARCHAR}), n_nationkey => @nation::@n_nationkey({type = INTEGER})}
    %6 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %7 = dbq.fence %6, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %8 = dbq.fence %7, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %9 = dbq.fence %8, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %10 = dbq.fence %9, %5 computes : [@out::@nation({type = VARCHAR}),@out::@o_year({type = BIGINT}),@out::@sum_profit({type = DECIMAL(38,4)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection nation : VARCHAR
      duck.projection o_year : BIGINT
      duck.projection sum_profit : DECIMAL(38,4)
      duck.aggregate nation : VARCHAR
      duck.aggregate o_year : BIGINT
      duck.aggregate sum(amount) : DECIMAL(38,4)
      duck.projection @nation::@n_name : VARCHAR
      duck.projection 'year'(@orders::@o_orderdate) : BIGINT
      duck.projection (CAST((@lineitem::@l_extendedprice * (CAST(1 AS DECIMAL(13,2)) - @lineitem::@l_discount)) AS DECIMAL(19,4)) - CAST((@partsupp::@ps_supplycost * @lineitem::@l_quantity) AS DECIMAL(19,4))) : DECIMAL(19,4)
      duck.filter (@supplier::@s_suppkey = @lineitem::@l_suppkey) : BOOLEAN
      duck.filter (@partsupp::@ps_suppkey = @lineitem::@l_suppkey) : BOOLEAN
      duck.filter (@partsupp::@ps_partkey = @lineitem::@l_partkey) : BOOLEAN
      duck.filter (@part::@p_partkey = @lineitem::@l_partkey) : BOOLEAN
      duck.filter (@orders::@o_orderkey = @lineitem::@l_orderkey) : BOOLEAN
      duck.filter (@supplier::@s_nationkey = @nation::@n_nationkey) : BOOLEAN
      duck.filter (@part::@p_name ~~ CAST('％ny mined gold%' AS VARCHAR)) : BOOLEAN
      tuples.return
    }
    dbq.result %10 [@out::@nation,@out::@o_year,@out::@sum_profit] => ["nation", "o_year", "sum_profit"] {result_id = 0 : i32, workers = 8}
    return
  }
}
