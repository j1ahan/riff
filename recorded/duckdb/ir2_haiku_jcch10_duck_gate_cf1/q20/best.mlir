module {
  dbq.table @lineitem {columns = {l_partkey = INTEGER, l_quantity = DECIMAL(12,2), l_shipdate = DATE, l_suppkey = INTEGER}}
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER}}
  dbq.table @part {columns = {p_name = VARCHAR, p_partkey = INTEGER}}
  dbq.table @partsupp {columns = {ps_availqty = INTEGER, ps_partkey = INTEGER, ps_suppkey = INTEGER}}
  dbq.table @supplier {columns = {s_address = VARCHAR, s_name = VARCHAR, s_nationkey = INTEGER, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_address => @supplier::@s_address({type = VARCHAR}), s_name => @supplier::@s_name({type = VARCHAR}), s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %1 = dbq.scan  {rows = 1.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @nation::@n_name({type = VARCHAR}), n_nationkey => @nation::@n_nationkey({type = INTEGER})}
    %2 = dbq.scan  {rows = 8000000.0 : f64, table_identifier = "partsupp", total_rows = 8000000.0 : f64} strategy = full columns: {ps_availqty => @partsupp::@ps_availqty({type = INTEGER}), ps_partkey => @partsupp::@ps_partkey({type = INTEGER}), ps_suppkey => @partsupp::@ps_suppkey({type = INTEGER})}
    %3 = dbq.scan  {rows = 400000.0 : f64, table_identifier = "part", total_rows = 2000000.0 : f64} strategy = full columns: {p_name => @part::@p_name({type = VARCHAR}), p_partkey => @part::@p_partkey({type = INTEGER})}
    %4 = dbq.scan  {rows = 12000000.0 : f64, table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_partkey => @lineitem::@l_partkey({type = INTEGER}), l_quantity => @lineitem::@l_quantity({type = DECIMAL(12,2)}), l_shipdate => @lineitem::@l_shipdate({type = DATE}), l_suppkey => @lineitem::@l_suppkey({type = INTEGER})}
    %5 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %6 = dbq.fence %2, %3 computes : [@t34::@c0({type = INTEGER}),@t34::@c1({type = INTEGER}),@t34::@c2({type = INTEGER}),@t34::@c3({type = BOOLEAN}),@t29::@c0({type = BOOLEAN}),@t16::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @partsupp::@ps_partkey : INTEGER
      duck.projection @partsupp::@ps_availqty : INTEGER
      duck.projection @partsupp::@ps_suppkey : INTEGER
      duck.projection #[29.0] : BOOLEAN
      duck.filter SUBQUERY : BOOLEAN
      duck.comparison_join mark (@partsupp::@ps_partkey = #[16.0]) : BOOLEAN
      duck.projection @part::@p_partkey : INTEGER
      duck.filter (@part::@p_name ~~ CAST('shiny mined go%' AS VARCHAR)) : BOOLEAN
      tuples.return
    }
    %7 = dbq.fence %4 computes : [@t41::@c0({type = INTEGER}),@t41::@c1({type = INTEGER}),@t41::@c2({type = INTEGER}),@t41::@c3({type = BOOLEAN}),@t41::@c4({type = DECIMAL(38,3)}),@t37::@c0({type = INTEGER}),@t37::@c1({type = INTEGER}),@t39::@c0({type = INTEGER}),@t39::@c1({type = INTEGER}),@t39::@c2({type = INTEGER}),@t39::@c3({type = BOOLEAN}),@t40::@c0({type = INTEGER}),@t40::@c1({type = INTEGER}),@t40::@c2({type = INTEGER}),@t40::@c3({type = BOOLEAN}),@t40::@c4({type = DECIMAL(38,3)}),@t36::@c0({type = INTEGER}),@t36::@c1({type = INTEGER}),@t36::@c2({type = INTEGER}),@t36::@c3({type = BOOLEAN}),@t23::@c0({type = DECIMAL(38,3)}),@t23::@c1({type = INTEGER}),@t23::@c2({type = INTEGER}),@t24::@c0({type = INTEGER}),@t24::@c1({type = INTEGER}),@t25::@c0({type = DECIMAL(38,2)}),@t31::@c0({type = INTEGER}),@t31::@c1({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection #[40.0] : INTEGER
      duck.projection #[40.1] : INTEGER
      duck.projection #[40.2] : INTEGER
      duck.projection #[40.3] : BOOLEAN
      duck.projection #[40.4] : DECIMAL(38,3)
      duck.aggregate #[8.2] : INTEGER
      duck.aggregate #[8.0] : INTEGER
      duck.projection #[36.0] : INTEGER
      duck.projection #[36.1] : INTEGER
      duck.projection #[36.2] : INTEGER
      duck.projection #[36.3] : BOOLEAN
      duck.projection #[23.0] : DECIMAL(38,3)
      duck.comparison_join inner (ps_suppkey IS NOT DISTINCT FROM ps_suppkey) : BOOLEAN
      duck.comparison_join inner (ps_partkey IS NOT DISTINCT FROM ps_partkey) : BOOLEAN
      duck.projection (CAST(0.5 AS DECIMAL(38,1)) * sum(l_quantity)) : DECIMAL(38,3)
      duck.projection ps_suppkey : INTEGER
      duck.projection ps_partkey : INTEGER
      duck.aggregate @lineitem::@l_suppkey : INTEGER
      duck.aggregate @lineitem::@l_partkey : INTEGER
      duck.aggregate sum(@lineitem::@l_quantity) : DECIMAL(38,2)
      duck.filter (@lineitem::@l_shipdate >= CAST('1993-01-01' AS DATE)) : BOOLEAN
      duck.filter (@lineitem::@l_shipdate < CAST('1994-01-01' AS DATE)) : BOOLEAN
      duck.comparison_join semi (@lineitem::@l_partkey = ps_partkey) : BOOLEAN
      duck.comparison_join semi (@lineitem::@l_suppkey = ps_suppkey) : BOOLEAN
      tuples.return
    }
    %8 = dbq.fence %6, %7 computes : [@t9::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t41::@c2 : INTEGER
      duck.filter (CAST(@t41::@c1 AS DECIMAL(38,3)) > @t41::@c4) : BOOLEAN
      tuples.return
    }
    %9 = dbq.fence %5, %8 computes : [@out::@s_name({type = VARCHAR}),@out::@s_address({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @supplier::@s_name : VARCHAR
      duck.projection @supplier::@s_address : VARCHAR
      duck.filter SUBQUERY : BOOLEAN
      duck.filter (@supplier::@s_nationkey = @nation::@n_nationkey) : BOOLEAN
      duck.filter (@nation::@n_name = CAST('UNITED STATES' AS VARCHAR)) : BOOLEAN
      duck.comparison_join mark (@supplier::@s_suppkey = @t9::@c0) : BOOLEAN
      tuples.return
    }
    dbq.result %9 [@out::@s_name,@out::@s_address] => ["s_name", "s_address"] {result_id = 0 : i32, workers = 8}
    return
  }
}
