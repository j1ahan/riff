module {
  dbq.table @lineitem {columns = {l_partkey = INTEGER, l_quantity = DECIMAL, l_shipdate = DATE, l_suppkey = INTEGER}}
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER}}
  dbq.table @part {columns = {p_name = VARCHAR, p_partkey = INTEGER}}
  dbq.table @partsupp {columns = {ps_availqty = INTEGER, ps_partkey = INTEGER, ps_suppkey = INTEGER}}
  dbq.table @supplier {columns = {s_address = VARCHAR, s_name = VARCHAR, s_nationkey = INTEGER, s_suppkey = INTEGER}}
  func.func @main() {
    %2 = dbq.scan  {pushdown = ["n_name = Utf8('UNITED STATES')"], rows = 5.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @nation::@n_name({type = VARCHAR}), n_nationkey => @nation::@n_nationkey({type = INTEGER})}
    %4 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_address => @supplier::@s_address({type = VARCHAR}), s_name => @supplier::@s_name({type = VARCHAR}), s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %5 = dbq.join inner %2, %4  on [@nation::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 20000.0 : f64}
    %6 = dbq.fence %5 computes : [@t8::@c0({type = INTEGER}),@t8::@c1({type = VARCHAR}),@t8::@c2({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @supplier::@s_suppkey : INTEGER
      duck.projection @supplier::@s_name : VARCHAR
      duck.projection @supplier::@s_address : VARCHAR
      tuples.return
    }
    %3 = dbq.scan  {table_identifier = "partsupp", total_rows = 8000000.0 : f64} strategy = full columns: {ps_availqty => @partsupp::@ps_availqty({type = INTEGER}), ps_partkey => @partsupp::@ps_partkey({type = INTEGER}), ps_suppkey => @partsupp::@ps_suppkey({type = INTEGER})}
    %0 = dbq.scan  {pushdown = ["p_name LIKE Utf8('shiny mined go%')"], table_identifier = "part", total_rows = 2000000.0 : f64} strategy = full columns: {p_name => @__correlated_sq_1::@p_name({type = VARCHAR}), p_partkey => @__correlated_sq_1::@p_partkey({type = INTEGER})}
    %7 = dbq.fence %3, %0 computes : [@t6::@c0({type = INTEGER}),@t6::@c1({type = INTEGER}),@t6::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join leftsemi LeftSemi Join: partsupp.ps_partkey = __correlated_sq_1.p_partkey : VARCHAR
      tuples.return
    }
    %1 = dbq.scan  {pushdown = ["(l_shipdate >= Date32('1993-01-01')) AND (l_shipdate < Date32('1994-01-01'))"], table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_partkey => @lineitem::@l_partkey({type = INTEGER}), l_quantity => @lineitem::@l_quantity({type = DECIMAL}), l_shipdate => @lineitem::@l_shipdate({type = DATE}), l_suppkey => @lineitem::@l_suppkey({type = INTEGER})}
    %8 = dbq.fence %1 computes : [@t7::@c0({type = DOUBLE}),@t7::@c1({type = INTEGER}),@t7::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_3 : VARCHAR
      duck.projection Float64(0.5) * CAST(sum(lineitem.l_quantity) AS Float64) : DOUBLE
      duck.projection lineitem.l_partkey : INTEGER
      duck.projection lineitem.l_suppkey : INTEGER
      duck.aggregate @lineitem::@l_partkey : INTEGER
      duck.aggregate @lineitem::@l_suppkey : INTEGER
      duck.aggregate sum(@lineitem::@l_quantity) : DECIMAL
      tuples.return
    }
    %9 = dbq.fence %7, %8 computes : [@t5::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_2 : VARCHAR
      duck.projection @t6::@c1 : INTEGER
      duck.join inner Inner Join: partsupp.ps_partkey = __scalar_sq_3.l_partkey, partsupp.ps_suppkey = __scalar_sq_3.l_suppkey Filter: CAST(partsupp.ps_availqty AS Float64) > __scalar_sq_3.Float64(0.5) * sum(lineitem.l_quantity) : VARCHAR
      tuples.return
    }
    %10 = dbq.fence %6, %9 computes : [@out::@s_name({type = VARCHAR}),@out::@s_address({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: supplier.s_name ASC NULLS LAST : VARCHAR
      duck.projection @t8::@c1 : VARCHAR
      duck.projection @t8::@c2 : VARCHAR
      duck.join leftsemi LeftSemi Join: supplier.s_suppkey = __correlated_sq_2.ps_suppkey : VARCHAR
      tuples.return
    }
    dbq.result %10 [@out::@s_name,@out::@s_address] => ["s_name", "s_address"] {result_id = 0 : i32, workers = 7}
    return
  }
}
