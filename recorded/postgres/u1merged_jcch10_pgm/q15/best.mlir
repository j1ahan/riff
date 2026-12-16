module {
  dbq.table @cte_revenue {columns = {supplier_no = VARCHAR, total_revenue = VARCHAR}}
  dbq.table @lineitem {columns = {l_shipdate = DATE, l_suppkey = INTEGER}}
  dbq.table @supplier {columns = {s_address = VARCHAR, s_name = VARCHAR, s_phone = VARCHAR, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(l_shipdate >= '1994-06-01') AND (l_shipdate < '1994-09-01')"], rows = 6274474.0 : f64, table_identifier = "lineitem", total_rows = 59993836.0 : f64, pg_access = "seq", pg_indexes = "lineitem_pkey on (l_orderkey l_linenumber)"} strategy = full columns: {l_shipdate => @lineitem::@l_shipdate({type = DATE}), l_suppkey => @lineitem::@l_suppkey({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["total_revenue = (InitPlan expr_1).col1"], table_identifier = "cte_revenue", total_rows = 0.0 : f64, pg_access = "cte_scan"} strategy = full columns: {supplier_no => @revenue::@supplier_no({type = VARCHAR}), total_revenue => @revenue::@total_revenue({type = VARCHAR})}
    %2 = dbq.scan  {table_identifier = "cte_revenue", total_rows = 0.0 : f64, pg_access = "cte_scan"} strategy = full columns: {}
    %3 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64, pg_access = "index", pg_index = "supplier_pkey", pg_indexes = "supplier_pkey on (s_suppkey)"} strategy = full columns: {s_address => @supplier::@s_address({type = VARCHAR}), s_name => @supplier::@s_name({type = VARCHAR}), s_phone => @supplier::@s_phone({type = VARCHAR}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %4 = dbq.fence %0, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %5 = dbq.fence %4, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %6 = dbq.fence %5, %3 computes : [@out::@s_suppkey({type = INTEGER}),@out::@s_name({type = VARCHAR}),@out::@s_address({type = VARCHAR}),@out::@s_phone({type = VARCHAR}),@out::@total_revenue({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @supplier::@s_suppkey : INTEGER
      duck.projection @supplier::@s_name : VARCHAR
      duck.projection @supplier::@s_address : VARCHAR
      duck.projection @supplier::@s_phone : VARCHAR
      duck.projection @revenue::@total_revenue : DECIMAL
      duck.join inner @supplier::@s_suppkey = @revenue::@supplier_no : BOOLEAN
      tuples.return
    }
    dbq.result %6 [@out::@s_suppkey,@out::@s_name,@out::@s_address,@out::@s_phone,@out::@total_revenue] => ["s_suppkey", "s_name", "s_address", "s_phone", "total_revenue"] {result_id = 0 : i32, workers = 2}
    return
  }
}
