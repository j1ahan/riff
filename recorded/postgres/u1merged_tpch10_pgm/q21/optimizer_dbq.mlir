module {
  dbq.table @lineitem {columns = {l_commitdate = DATE, l_orderkey = INTEGER, l_receiptdate = DATE, l_suppkey = INTEGER}}
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER}}
  dbq.table @orders {columns = {o_orderkey = INTEGER, o_orderstatus = VARCHAR}}
  dbq.table @supplier {columns = {s_name = VARCHAR, s_nationkey = INTEGER, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["l_receiptdate > l_commitdate"], rows = 19993744.0 : f64, table_identifier = "lineitem", total_rows = 59981232.0 : f64, pg_access = "seq", pg_indexes = "lineitem_pkey on (l_orderkey l_linenumber)"} strategy = full columns: {l_commitdate => @l1::@l_commitdate({type = DATE}), l_orderkey => @l1::@l_orderkey({type = INTEGER}), l_receiptdate => @l1::@l_receiptdate({type = DATE}), l_suppkey => @l1::@l_suppkey({type = INTEGER})}
    %1 = dbq.scan  {rows = 59981232.0 : f64, table_identifier = "lineitem", total_rows = 59981232.0 : f64, pg_access = "index", pg_index = "lineitem_pkey", pg_indexes = "lineitem_pkey on (l_orderkey l_linenumber)"} strategy = full columns: {l_orderkey => @l2::@l_orderkey({type = INTEGER}), l_suppkey => @l2::@l_suppkey({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["l_receiptdate > l_commitdate"], rows = 19993744.0 : f64, table_identifier = "lineitem", total_rows = 59981232.0 : f64, pg_access = "index", pg_index = "lineitem_pkey", pg_indexes = "lineitem_pkey on (l_orderkey l_linenumber)"} strategy = full columns: {l_commitdate => @l3::@l_commitdate({type = DATE}), l_orderkey => @l3::@l_orderkey({type = INTEGER}), l_receiptdate => @l3::@l_receiptdate({type = DATE}), l_suppkey => @l3::@l_suppkey({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["n_name = 'SAUDI ARABIA'"], rows = 1.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64, pg_access = "seq", pg_indexes = "nation_pkey on (n_nationkey)"} strategy = full columns: {n_name => @nation::@n_name({type = VARCHAR}), n_nationkey => @nation::@n_nationkey({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["o_orderstatus = 'F'"], rows = 7299198.0 : f64, table_identifier = "orders", total_rows = 14999379.0 : f64, pg_access = "index", pg_index = "orders_pkey", pg_indexes = "orders_pkey on (o_orderkey)"} strategy = full columns: {o_orderkey => @orders::@o_orderkey({type = INTEGER}), o_orderstatus => @orders::@o_orderstatus({type = VARCHAR})}
    %5 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64, pg_access = "seq", pg_indexes = "supplier_pkey on (s_suppkey)"} strategy = full columns: {s_name => @supplier::@s_name({type = VARCHAR}), s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %6 = dbq.join inner %3, %5  on [@nation::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4000.0 : f64, pg_method = "hash"}
    %7 = dbq.join inner %6, %0  on [@supplier::@s_suppkey] = [@l1::@l_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 793836.0 : f64, pg_method = "hash"}
    %8 = dbq.fence %7, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join anti @l1::@l_orderkey = @l3::@l_orderkey : BOOLEAN
      duck.join anti @l3::@l_suppkey <> @l1::@l_suppkey : BOOLEAN
      tuples.return
    } attributes {pg_method = "nested_loop", pg_build = "right"}
    %9 = dbq.fence %8, %1 computes : [@t6::@c0({type = VARCHAR}),@t6::@c1({type = INTEGER}),@t6::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @supplier::@s_name : VARCHAR
      duck.projection @l1::@l_orderkey : INTEGER
      duck.projection @l2::@l_orderkey : INTEGER
      duck.join semi @l1::@l_orderkey = @l2::@l_orderkey : BOOLEAN
      duck.join semi @l2::@l_suppkey <> @l1::@l_suppkey : BOOLEAN
      tuples.return
    } attributes {rows = 1.0 : f64, pg_method = "nested_loop", pg_build = "right"}
    %10 = dbq.join inner %4, %9  on [@orders::@o_orderkey] = [@t6::@c1] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %11 = dbq.aggregate %10 [] computes : [@out::@s_name({type = VARCHAR}),@out::@numwait({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @t6::@c0 : VARCHAR
      duck.aggregate count(*) : BIGINT
      tuples.return
    }
    dbq.result %11 [@out::@s_name,@out::@numwait] => ["s_name", "numwait"] {result_id = 0 : i32, workers = 2}
    return
  }
}
