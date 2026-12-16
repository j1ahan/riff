module {
  dbq.table @customer {columns = {c_custkey = INTEGER, c_nationkey = INTEGER}}
  dbq.table @lineitem {columns = {l_discount = DECIMAL(12,2), l_extendedprice = DECIMAL(12,2), l_orderkey = INTEGER, l_shipdate = DATE, l_suppkey = INTEGER}}
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER}}
  dbq.table @orders {columns = {o_custkey = INTEGER, o_orderkey = INTEGER}}
  dbq.table @supplier {columns = {s_nationkey = INTEGER, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %1 = dbq.scan  {rows = 12000000.0 : f64, table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL(12,2)}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL(12,2)}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_shipdate => @lineitem::@l_shipdate({type = DATE}), l_suppkey => @lineitem::@l_suppkey({type = INTEGER})}
    %2 = dbq.scan  {rows = 15000000.0 : f64, table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderkey => @orders::@o_orderkey({type = INTEGER})}
    %3 = dbq.scan  {rows = 1500000.0 : f64, table_identifier = "customer", total_rows = 1500000.0 : f64} strategy = full columns: {c_custkey => @customer::@c_custkey({type = INTEGER}), c_nationkey => @customer::@c_nationkey({type = INTEGER})}
    %4 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @n1::@n_name({type = VARCHAR}), n_nationkey => @n1::@n_nationkey({type = INTEGER})}
    %5 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @n2::@n_name({type = VARCHAR}), n_nationkey => @n2::@n_nationkey({type = INTEGER})}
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
    %10 = dbq.fence %9, %5 computes : [@out::@supp_nation({type = VARCHAR}),@out::@cust_nation({type = VARCHAR}),@out::@l_year({type = BIGINT}),@out::@revenue({type = DECIMAL(38,4)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection supp_nation : VARCHAR
      duck.projection cust_nation : VARCHAR
      duck.projection l_year : BIGINT
      duck.projection revenue : DECIMAL(38,4)
      duck.aggregate supp_nation : VARCHAR
      duck.aggregate cust_nation : VARCHAR
      duck.aggregate l_year : BIGINT
      duck.aggregate sum(volume) : DECIMAL(38,4)
      duck.projection @n1::@n_name : VARCHAR
      duck.projection @n2::@n_name : VARCHAR
      duck.projection 'year'(@lineitem::@l_shipdate) : BIGINT
      duck.projection (@lineitem::@l_extendedprice * (CAST(1 AS DECIMAL(13,2)) - @lineitem::@l_discount)) : DECIMAL(18,4)
      duck.filter (@supplier::@s_suppkey = @lineitem::@l_suppkey) : BOOLEAN
      duck.filter (@orders::@o_orderkey = @lineitem::@l_orderkey) : BOOLEAN
      duck.filter (@customer::@c_custkey = @orders::@o_custkey) : BOOLEAN
      duck.filter (@supplier::@s_nationkey = @n1::@n_nationkey) : BOOLEAN
      duck.filter (@customer::@c_nationkey = @n2::@n_nationkey) : BOOLEAN
      duck.filter (((@n1::@n_name = CAST('UNITED STATES' AS VARCHAR)) AND (@n2::@n_name = CAST('MOROCCO' AS VARCHAR))) OR ((@n1::@n_name = CAST('MOROCCO' AS VARCHAR)) AND (@n2::@n_name = CAST('UNITED STATES' AS VARCHAR)))) : BOOLEAN
      duck.filter (@lineitem::@l_shipdate >= CAST('1993-01-01' AS DATE)) : BOOLEAN
      duck.filter (@lineitem::@l_shipdate <= CAST('1994-12-31' AS DATE)) : BOOLEAN
      tuples.return
    }
    dbq.result %10 [@out::@supp_nation,@out::@cust_nation,@out::@l_year,@out::@revenue] => ["supp_nation", "cust_nation", "l_year", "revenue"] {result_id = 0 : i32, workers = 8}
    return
  }
}
