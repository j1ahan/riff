module {
  dbq.table @customer {columns = {c_custkey = INTEGER, c_nationkey = INTEGER}}
  dbq.table @lineitem {columns = {l_discount = DECIMAL, l_extendedprice = DECIMAL, l_orderkey = INTEGER, l_suppkey = INTEGER}}
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER, n_regionkey = INTEGER}}
  dbq.table @orders {columns = {o_custkey = INTEGER, o_orderdate = DATE, o_orderkey = INTEGER}}
  dbq.table @region {columns = {r_name = VARCHAR, r_regionkey = INTEGER}}
  dbq.table @supplier {columns = {s_nationkey = INTEGER, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1500000.0 : f64, table_identifier = "customer", total_rows = 1500000.0 : f64} strategy = full columns: {c_custkey => @customer::@c_custkey({type = INTEGER}), c_nationkey => @customer::@c_nationkey({type = INTEGER})}
    %1 = dbq.scan  {rows = 60000000.0 : f64, table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_suppkey => @lineitem::@l_suppkey({type = INTEGER})}
    %2 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @nation::@n_name({type = VARCHAR}), n_nationkey => @nation::@n_nationkey({type = INTEGER}), n_regionkey => @nation::@n_regionkey({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(o_orderdate >= Date32('1994-01-01')) AND (o_orderdate < Date32('1995-01-01'))"], rows = 3000000.0 : f64, table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["r_name = Utf8('ASIA')"], rows = 1.0 : f64, table_identifier = "region", total_rows = 5.0 : f64} strategy = full columns: {r_name => @region::@r_name({type = VARCHAR}), r_regionkey => @region::@r_regionkey({type = INTEGER})}
    %5 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %6 = dbq.join inner %3, %0  on [@orders::@o_custkey] = [@customer::@c_custkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3000000.0 : f64}
    %7 = dbq.join inner %6, %1  on [@orders::@o_orderkey] = [@lineitem::@l_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3000000.0 : f64}
    %8 = dbq.join inner %5, %7  on [@supplier::@s_suppkey,@supplier::@s_nationkey] = [@lineitem::@l_suppkey,@customer::@c_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 12000000000.0 : f64}
    %9 = dbq.join inner %2, %8  on [@nation::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12000000000.0 : f64}
    %10 = dbq.join inner %4, %9  on [@region::@r_regionkey] = [@nation::@n_regionkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2400000000.0 : f64}
    %11 = dbq.aggregate %10 [] computes : [@out::@n_name({type = VARCHAR}),@out::@revenue({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: revenue DESC NULLS FIRST : VARCHAR
      duck.projection nation.n_name : VARCHAR
      duck.projection sum(lineitem.l_extendedprice * Int64(1) - lineitem.l_discount) AS revenue : DECIMAL
      duck.aggregate @nation::@n_name : VARCHAR
      duck.aggregate sum(@lineitem::@l_extendedprice * (Decimal128(Some(1),20,0) - @lineitem::@l_discount)) AS sum(lineitem.l_extendedprice * Int64(1) - lineitem.l_discount) : DECIMAL
      duck.projection @lineitem::@l_extendedprice : DECIMAL
      duck.projection @lineitem::@l_discount : DECIMAL
      duck.projection @nation::@n_name : VARCHAR
      tuples.return
    }
    dbq.result %11 [@out::@n_name,@out::@revenue] => ["n_name", "revenue"] {result_id = 0 : i32, workers = 8}
    return
  }
}
