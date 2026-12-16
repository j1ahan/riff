module {
  dbq.table @customer {columns = {c_custkey = INTEGER, c_mktsegment = VARCHAR}}
  dbq.table @lineitem {columns = {l_discount = DECIMAL, l_extendedprice = DECIMAL, l_orderkey = INTEGER, l_shipdate = DATE}}
  dbq.table @orders {columns = {o_custkey = INTEGER, o_orderdate = DATE, o_orderkey = INTEGER, o_shippriority = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["c_mktsegment = Utf8('MACHINERY')"], rows = 300000.0 : f64, table_identifier = "customer", total_rows = 1500000.0 : f64} strategy = full columns: {c_custkey => @customer::@c_custkey({type = INTEGER}), c_mktsegment => @customer::@c_mktsegment({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["l_shipdate > Date32('1993-05-29')"], rows = 12000000.0 : f64, table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_shipdate => @lineitem::@l_shipdate({type = DATE})}
    %2 = dbq.scan  {pushdown = ["o_orderdate < Date32('1993-05-29')"], rows = 3000000.0 : f64, table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER}), o_shippriority => @orders::@o_shippriority({type = INTEGER})}
    %3 = dbq.join inner %0, %2  on [@customer::@c_custkey] = [@orders::@o_custkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 600000.0 : f64}
    %4 = dbq.join inner %3, %1  on [@orders::@o_orderkey] = [@lineitem::@l_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 600000.0 : f64}
    %5 = dbq.aggregate %4 [] computes : [@out::@l_orderkey({type = INTEGER}),@out::@revenue({type = DECIMAL}),@out::@o_orderdate({type = DATE}),@out::@o_shippriority({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: revenue DESC NULLS FIRST, orders.o_orderdate ASC NULLS LAST, fetch=10 : VARCHAR
      duck.projection lineitem.l_orderkey : INTEGER
      duck.projection sum(lineitem.l_extendedprice * Int64(1) - lineitem.l_discount) AS revenue : DECIMAL
      duck.projection orders.o_orderdate : DATE
      duck.projection orders.o_shippriority : INTEGER
      duck.aggregate @lineitem::@l_orderkey : INTEGER
      duck.aggregate @orders::@o_orderdate : DATE
      duck.aggregate @orders::@o_shippriority : INTEGER
      duck.aggregate sum(@lineitem::@l_extendedprice * (Decimal128(Some(1),20,0) - @lineitem::@l_discount)) AS sum(lineitem.l_extendedprice * Int64(1) - lineitem.l_discount) : DECIMAL
      duck.projection @orders::@o_orderdate : DATE
      duck.projection @orders::@o_shippriority : INTEGER
      duck.projection @lineitem::@l_orderkey : INTEGER
      duck.projection @lineitem::@l_extendedprice : DECIMAL
      duck.projection @lineitem::@l_discount : DECIMAL
      tuples.return
    }
    dbq.result %5 [@out::@l_orderkey,@out::@revenue,@out::@o_orderdate,@out::@o_shippriority] => ["l_orderkey", "revenue", "o_orderdate", "o_shippriority"] {result_id = 0 : i32, workers = 8}
    return
  }
}
