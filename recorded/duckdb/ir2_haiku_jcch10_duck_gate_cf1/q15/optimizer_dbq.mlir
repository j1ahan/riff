module {
  dbq.table @lineitem {columns = {l_discount = DECIMAL(12,2), l_extendedprice = DECIMAL(12,2), l_shipdate = DATE, l_suppkey = INTEGER}}
  dbq.table @supplier {columns = {s_address = VARCHAR, s_name = VARCHAR, s_phone = VARCHAR, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_address => @supplier::@s_address({type = VARCHAR}), s_name => @supplier::@s_name({type = VARCHAR}), s_phone => @supplier::@s_phone({type = VARCHAR}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %1 = dbq.scan  {rows = 12000000.0 : f64, table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL(12,2)}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL(12,2)}), l_shipdate => @lineitem::@l_shipdate({type = DATE}), l_suppkey => @lineitem::@l_suppkey({type = INTEGER})}
    %2 = dbq.fence %1, %0 computes : [@out::@supplier_no({type = INTEGER}),@out::@total_revenue({type = DECIMAL(38,4)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection supplier_no : INTEGER
      duck.projection total_revenue : DECIMAL(38,4)
      duck.aggregate @lineitem::@l_suppkey : INTEGER
      duck.aggregate sum((@lineitem::@l_extendedprice * (CAST(1 AS DECIMAL(13,2)) - @lineitem::@l_discount))) : DECIMAL(38,4)
      duck.filter (@lineitem::@l_shipdate >= CAST('1994-06-01' AS DATE)) : BOOLEAN
      duck.filter (@lineitem::@l_shipdate < CAST('1994-09-01' AS DATE)) : BOOLEAN
      duck.projection @supplier::@s_suppkey : INTEGER
      duck.projection @supplier::@s_name : VARCHAR
      duck.projection @supplier::@s_address : VARCHAR
      duck.projection @supplier::@s_phone : VARCHAR
      duck.projection total_revenue : DECIMAL(38,4)
      duck.filter (@supplier::@s_suppkey = supplier_no) : BOOLEAN
      duck.filter (total_revenue = SUBQUERY) : BOOLEAN
      duck.projection max(total_revenue) : DECIMAL(38,4)
      duck.aggregate max(total_revenue) : DECIMAL(38,4)
      tuples.return
    }
    dbq.result %2 [@out::@supplier_no,@out::@total_revenue] => ["supplier_no", "total_revenue"] {result_id = 0 : i32, workers = 8}
    return
  }
}
