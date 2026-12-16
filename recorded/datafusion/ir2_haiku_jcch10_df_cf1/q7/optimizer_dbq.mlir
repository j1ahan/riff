module {
  dbq.table @customer {columns = {c_custkey = INTEGER, c_nationkey = INTEGER}}
  dbq.table @lineitem {columns = {l_discount = DECIMAL, l_extendedprice = DECIMAL, l_orderkey = INTEGER, l_shipdate = DATE, l_suppkey = INTEGER}}
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER}}
  dbq.table @orders {columns = {o_custkey = INTEGER, o_orderkey = INTEGER}}
  dbq.table @supplier {columns = {s_nationkey = INTEGER, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1500000.0 : f64, table_identifier = "customer", total_rows = 1500000.0 : f64} strategy = full columns: {c_custkey => @customer::@c_custkey({type = INTEGER}), c_nationkey => @customer::@c_nationkey({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(l_shipdate >= Date32('1993-01-01')) AND (l_shipdate <= Date32('1994-12-31'))"], rows = 12000000.0 : f64, table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_shipdate => @lineitem::@l_shipdate({type = DATE}), l_suppkey => @lineitem::@l_suppkey({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["n_name = Utf8('UNITED STATES') OR n_name = Utf8('MOROCCO')"], rows = 5.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @n1::@n_name({type = VARCHAR}), n_nationkey => @n1::@n_nationkey({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["n_name = Utf8('MOROCCO') OR n_name = Utf8('UNITED STATES')"], rows = 5.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @n2::@n_name({type = VARCHAR}), n_nationkey => @n2::@n_nationkey({type = INTEGER})}
    %4 = dbq.scan  {rows = 15000000.0 : f64, table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderkey => @orders::@o_orderkey({type = INTEGER})}
    %5 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %6 = dbq.join inner %5, %1  on [@supplier::@s_suppkey] = [@lineitem::@l_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12000000.0 : f64}
    %7 = dbq.join inner %6, %4  on [@lineitem::@l_orderkey] = [@orders::@o_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12000000.0 : f64}
    %8 = dbq.join inner %0, %7  on [@customer::@c_custkey] = [@orders::@o_custkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12000000.0 : f64}
    %9 = dbq.join inner %2, %8  on [@n1::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2400000.0 : f64}
    %10 = dbq.join inner %3, %9  on [@n2::@n_nationkey] = [@customer::@c_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 480000.0 : f64}
    %11 = dbq.aggregate %10 [] computes : [@out::@supp_nation({type = VARCHAR}),@out::@cust_nation({type = VARCHAR}),@out::@l_year({type = INTEGER}),@out::@revenue({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: shipping.supp_nation ASC NULLS LAST, shipping.cust_nation ASC NULLS LAST, shipping.l_year ASC NULLS LAST : VARCHAR
      duck.projection shipping.supp_nation : VARCHAR
      duck.projection shipping.cust_nation : VARCHAR
      duck.projection shipping.l_year : INTEGER
      duck.projection sum(shipping.volume) AS revenue : DECIMAL
      duck.aggregate shipping.supp_nation : VARCHAR
      duck.aggregate shipping.cust_nation : VARCHAR
      duck.aggregate shipping.l_year : INTEGER
      duck.aggregate sum(shipping.volume) : DECIMAL
      duck.subqueryalias SubqueryAlias: shipping : VARCHAR
      duck.projection @n1::@n_name AS supp_nation : VARCHAR
      duck.projection @n2::@n_name AS cust_nation : VARCHAR
      duck.projection date_part(Utf8('YEAR'), @lineitem::@l_shipdate) AS l_year : INTEGER
      duck.projection @lineitem::@l_extendedprice * (Decimal128(Some(1),20,0) - @lineitem::@l_discount) AS volume : DECIMAL
      duck.filter @n1::@n_name = Utf8('UNITED STATES') AND @n2::@n_name = Utf8('MOROCCO') OR @n1::@n_name = Utf8('MOROCCO') AND @n2::@n_name = Utf8('UNITED STATES') : BOOLEAN
      tuples.return
    }
    dbq.result %11 [@out::@supp_nation,@out::@cust_nation,@out::@l_year,@out::@revenue] => ["supp_nation", "cust_nation", "l_year", "revenue"] {result_id = 0 : i32, workers = 8}
    return
  }
}
