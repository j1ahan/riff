module {
  dbq.table @customer {columns = {c_custkey = INTEGER, c_nationkey = INTEGER}}
  dbq.table @lineitem {columns = {l_discount = DECIMAL(12,2), l_extendedprice = DECIMAL(12,2), l_orderkey = INTEGER, l_partkey = INTEGER, l_suppkey = INTEGER}}
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER, n_regionkey = INTEGER}}
  dbq.table @orders {columns = {o_custkey = INTEGER, o_orderdate = DATE, o_orderkey = INTEGER}}
  dbq.table @part {columns = {p_partkey = INTEGER, p_type = VARCHAR}}
  dbq.table @region {columns = {r_name = VARCHAR, r_regionkey = INTEGER}}
  dbq.table @supplier {columns = {s_nationkey = INTEGER, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["p_type = 'ECONOMY ANODIZED STEEL'"], rows = 14185.0 : f64, table_identifier = "part", total_rows = 2000000.0 : f64} strategy = full columns: {p_partkey => @part::@p_partkey({type = INTEGER}), p_type => @part::@p_type({type = VARCHAR})}
    %1 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %2 = dbq.scan  {rows = 59986052.0 : f64, table_identifier = "lineitem", total_rows = 59986052.0 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL(12,2)}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL(12,2)}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_partkey => @lineitem::@l_partkey({type = INTEGER}), l_suppkey => @lineitem::@l_suppkey({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(o_orderdate >= CAST('1995-01-01' AS DATE)) AND (o_orderdate <= CAST('1996-12-31' AS DATE))"], rows = 3000000.0 : f64, table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER})}
    %4 = dbq.scan  {rows = 1500000.0 : f64, table_identifier = "customer", total_rows = 1500000.0 : f64} strategy = full columns: {c_custkey => @customer::@c_custkey({type = INTEGER}), c_nationkey => @customer::@c_nationkey({type = INTEGER})}
    %5 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_nationkey => @n1::@n_nationkey({type = INTEGER}), n_regionkey => @n1::@n_regionkey({type = INTEGER})}
    %6 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @n2::@n_name({type = VARCHAR}), n_nationkey => @n2::@n_nationkey({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["r_name = 'AMERICA'"], rows = 1.0 : f64, table_identifier = "region", total_rows = 5.0 : f64} strategy = full columns: {r_name => @region::@r_name({type = VARCHAR}), r_regionkey => @region::@r_regionkey({type = INTEGER})}
    %8 = dbq.join inner %7, %5  on [@region::@r_regionkey] = [@n1::@n_regionkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5.0 : f64}
    %9 = dbq.join inner %0, %2  on [@part::@p_partkey] = [@lineitem::@l_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 428544.0 : f64}
    %10 = dbq.join inner %9, %3  on [@lineitem::@l_orderkey] = [@orders::@o_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 63960.0 : f64}
    %11 = dbq.join inner %10, %4  on [@orders::@o_custkey] = [@customer::@c_custkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 64496.0 : f64}
    %12 = dbq.join inner %8, %11  on [@n1::@n_nationkey] = [@customer::@c_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12403.0 : f64}
    %13 = dbq.join inner %12, %1  on [@lineitem::@l_suppkey] = [@supplier::@s_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12915.0 : f64}
    %14 = dbq.join inner %6, %13  on [@n2::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12419.0 : f64}
    %15 = dbq.aggregate %14 [] computes : [@out::@o_year({type = BIGINT}),@out::@mkt_share({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection o_year : BIGINT
      duck.projection (CAST(sum(CASE  WHEN ((nation = CAST('BRAZIL' AS VARCHAR))) THEN (volume) ELSE CAST(0 AS DECIMAL(18,4)) END) AS DOUBLE) / CAST(sum(volume) AS DOUBLE)) : DOUBLE
      duck.aggregate o_year : BIGINT
      duck.aggregate sum(CASE  WHEN ((nation = CAST('BRAZIL' AS VARCHAR))) THEN (volume) ELSE CAST(0 AS DECIMAL(18,4)) END) : DECIMAL(38,4)
      duck.aggregate sum(volume) : DECIMAL(38,4)
      duck.projection 'year'(@orders::@o_orderdate) : BIGINT
      duck.projection (@lineitem::@l_extendedprice * (CAST(1 AS DECIMAL(13,2)) - @lineitem::@l_discount)) : DECIMAL(18,4)
      duck.projection @n2::@n_name : VARCHAR
      tuples.return
    }
    dbq.result %15 [@out::@o_year,@out::@mkt_share] => ["o_year", "mkt_share"] {result_id = 0 : i32, workers = 8}
    return
  }
}
