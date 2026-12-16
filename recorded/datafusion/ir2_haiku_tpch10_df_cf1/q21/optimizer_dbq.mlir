module {
  dbq.table @lineitem {columns = {l_commitdate = DATE, l_orderkey = INTEGER, l_receiptdate = DATE, l_suppkey = INTEGER}}
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER}}
  dbq.table @orders {columns = {o_orderkey = INTEGER, o_orderstatus = VARCHAR}}
  dbq.table @supplier {columns = {s_name = VARCHAR, s_nationkey = INTEGER, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {table_identifier = "lineitem", total_rows = 59986052.0 : f64} strategy = full columns: {l_orderkey => @__correlated_sq_1::@l_orderkey({type = INTEGER}), l_suppkey => @__correlated_sq_1::@l_suppkey({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["l_receiptdate > l_commitdate"], table_identifier = "lineitem", total_rows = 59986052.0 : f64} strategy = full columns: {l_commitdate => @__correlated_sq_2::@l_commitdate({type = DATE}), l_orderkey => @__correlated_sq_2::@l_orderkey({type = INTEGER}), l_receiptdate => @__correlated_sq_2::@l_receiptdate({type = DATE}), l_suppkey => @__correlated_sq_2::@l_suppkey({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["l_receiptdate > l_commitdate"], rows = 11997211.0 : f64, table_identifier = "lineitem", total_rows = 59986052.0 : f64} strategy = full columns: {l_commitdate => @l1::@l_commitdate({type = DATE}), l_orderkey => @l1::@l_orderkey({type = INTEGER}), l_receiptdate => @l1::@l_receiptdate({type = DATE}), l_suppkey => @l1::@l_suppkey({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["n_name = Utf8('SAUDI ARABIA')"], rows = 5.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @nation::@n_name({type = VARCHAR}), n_nationkey => @nation::@n_nationkey({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["o_orderstatus = Utf8('F')"], rows = 3000000.0 : f64, table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_orderkey => @orders::@o_orderkey({type = INTEGER}), o_orderstatus => @orders::@o_orderstatus({type = VARCHAR})}
    %5 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_name => @supplier::@s_name({type = VARCHAR}), s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %6 = dbq.join inner %5, %2  on [@supplier::@s_suppkey] = [@l1::@l_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 11997211.0 : f64}
    %7 = dbq.join inner %4, %6  on [@orders::@o_orderkey] = [@l1::@l_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3000000.0 : f64}
    %8 = dbq.join inner %3, %7  on [@nation::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 600000.0 : f64}
    %9 = dbq.fence %8 computes : [@t7::@c0({type = VARCHAR}),@t7::@c1({type = INTEGER}),@t7::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @supplier::@s_name : VARCHAR
      duck.projection @l1::@l_orderkey : INTEGER
      duck.projection @l1::@l_suppkey : INTEGER
      tuples.return
    }
    %10 = dbq.fence %9, %0 computes : [@t6::@c0({type = VARCHAR}),@t6::@c1({type = INTEGER}),@t6::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join leftsemi LeftSemi Join: l1.l_orderkey = __correlated_sq_1.l_orderkey Filter: __correlated_sq_1.l_suppkey != l1.l_suppkey : VARCHAR
      tuples.return
    }
    %11 = dbq.fence %10, %1 computes : [@out::@s_name({type = VARCHAR}),@out::@numwait({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: numwait DESC NULLS FIRST, supplier.s_name ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection supplier.s_name : VARCHAR
      duck.projection count(Int64(1)) AS count(*) AS numwait : BIGINT
      duck.aggregate @t6::@c0 : VARCHAR
      duck.aggregate count(Int64(1)) : BIGINT
      duck.projection @t6::@c0 : VARCHAR
      duck.join leftanti LeftAnti Join: l1.l_orderkey = __correlated_sq_2.l_orderkey Filter: __correlated_sq_2.l_suppkey != l1.l_suppkey : VARCHAR
      tuples.return
    }
    dbq.result %11 [@out::@s_name,@out::@numwait] => ["s_name", "numwait"] {result_id = 0 : i32, workers = 8}
    return
  }
}
