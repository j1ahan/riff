module {
  dbq.table @customer {columns = {c_custkey = INTEGER, c_nationkey = INTEGER}}
  dbq.table @lineitem {columns = {l_discount = DECIMAL, l_extendedprice = DECIMAL, l_orderkey = INTEGER, l_partkey = INTEGER, l_suppkey = INTEGER}}
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER, n_regionkey = INTEGER}}
  dbq.table @orders {columns = {o_custkey = INTEGER, o_orderdate = DATE, o_orderkey = INTEGER}}
  dbq.table @part {columns = {p_partkey = INTEGER, p_type = VARCHAR}}
  dbq.table @region {columns = {r_name = VARCHAR, r_regionkey = INTEGER}}
  dbq.table @supplier {columns = {s_nationkey = INTEGER, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1500000.0 : f64, table_identifier = "customer", total_rows = 1500000.0 : f64} strategy = full columns: {c_custkey => @customer::@c_custkey({type = INTEGER}), c_nationkey => @customer::@c_nationkey({type = INTEGER})}
    %1 = dbq.scan  {rows = 59986052.0 : f64, table_identifier = "lineitem", total_rows = 59986052.0 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_partkey => @lineitem::@l_partkey({type = INTEGER}), l_suppkey => @lineitem::@l_suppkey({type = INTEGER})}
    %2 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_nationkey => @n1::@n_nationkey({type = INTEGER}), n_regionkey => @n1::@n_regionkey({type = INTEGER})}
    %3 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @n2::@n_name({type = VARCHAR}), n_nationkey => @n2::@n_nationkey({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["(o_orderdate >= Date32('1995-01-01')) AND (o_orderdate <= Date32('1996-12-31'))"], rows = 3000000.0 : f64, table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["p_type = Utf8('ECONOMY ANODIZED STEEL')"], rows = 400000.0 : f64, table_identifier = "part", total_rows = 2000000.0 : f64} strategy = full columns: {p_partkey => @part::@p_partkey({type = INTEGER}), p_type => @part::@p_type({type = VARCHAR})}
    %6 = dbq.scan  {pushdown = ["r_name = Utf8('AMERICA')"], rows = 1.0 : f64, table_identifier = "region", total_rows = 5.0 : f64} strategy = full columns: {r_name => @region::@r_name({type = VARCHAR}), r_regionkey => @region::@r_regionkey({type = INTEGER})}
    %7 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %8 = dbq.join inner %5, %1  on [@part::@p_partkey] = [@lineitem::@l_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 11997210.0 : f64}
    %9 = dbq.join inner %7, %8  on [@supplier::@s_suppkey] = [@lineitem::@l_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 11997210.0 : f64}
    %10 = dbq.join inner %4, %9  on [@orders::@o_orderkey] = [@lineitem::@l_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3000000.0 : f64}
    %11 = dbq.join inner %10, %0  on [@orders::@o_custkey] = [@customer::@c_custkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3000000.0 : f64}
    %12 = dbq.join inner %2, %11  on [@n1::@n_nationkey] = [@customer::@c_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3000000.0 : f64}
    %13 = dbq.join inner %3, %12  on [@n2::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3000000.0 : f64}
    %14 = dbq.join inner %6, %13  on [@region::@r_regionkey] = [@n1::@n_regionkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 600000.0 : f64}
    %15 = dbq.aggregate %14 [] computes : [@out::@o_year({type = INTEGER}),@out::@mkt_share({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: all_nations.o_year ASC NULLS LAST : VARCHAR
      duck.projection all_nations.o_year : INTEGER
      duck.projection sum(CASE WHEN all_nations.nation = Utf8('BRAZIL') THEN all_nations.volume ELSE Int64(0) END) / sum(all_nations.volume) AS mkt_share : DECIMAL
      duck.aggregate all_nations.o_year : INTEGER
      duck.aggregate sum(CASE WHEN all_nations.nation = Utf8('BRAZIL') THEN all_nations.volume ELSE Decimal128(Some(0),36,4) END) AS sum(CASE WHEN all_nations.nation = Utf8('BRAZIL') THEN all_nations.volume ELSE Int64(0) END) : DECIMAL
      duck.aggregate sum(all_nations.volume) : DECIMAL
      duck.subqueryalias SubqueryAlias: all_nations : VARCHAR
      duck.projection date_part(Utf8('YEAR'), @orders::@o_orderdate) AS o_year : INTEGER
      duck.projection @lineitem::@l_extendedprice * (Decimal128(Some(1),20,0) - @lineitem::@l_discount) AS volume : DECIMAL
      duck.projection @n2::@n_name AS nation : VARCHAR
      tuples.return
    }
    dbq.result %15 [@out::@o_year,@out::@mkt_share] => ["o_year", "mkt_share"] {result_id = 0 : i32, workers = 8}
    return
  }
}
