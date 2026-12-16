module {
  dbq.table @customer {columns = {c_custkey = INTEGER, c_name = VARCHAR}}
  dbq.table @lineitem {columns = {l_orderkey = INTEGER, l_quantity = DECIMAL}}
  dbq.table @orders {columns = {o_custkey = INTEGER, o_orderdate = DATE, o_orderkey = INTEGER, o_totalprice = DECIMAL}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1500000.0 : f64, table_identifier = "customer", total_rows = 1500000.0 : f64} strategy = full columns: {c_custkey => @customer::@c_custkey({type = INTEGER}), c_name => @customer::@c_name({type = VARCHAR})}
    %1 = dbq.scan  {rows = 60000000.0 : f64, table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_quantity => @lineitem::@l_quantity({type = DECIMAL})}
    %2 = dbq.scan  {pushdown = ["l_quantity <= Decimal128(Some(10000),12,2)"], table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_orderkey => @lineitem_2::@l_orderkey({type = INTEGER}), l_quantity => @lineitem_2::@l_quantity({type = DECIMAL})}
    %3 = dbq.scan  {rows = 15000000.0 : f64, table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER}), o_totalprice => @orders::@o_totalprice({type = DECIMAL})}
    %4 = dbq.join inner %0, %3  on [@customer::@c_custkey] = [@orders::@o_custkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 15000000.0 : f64}
    %5 = dbq.join inner %4, %1  on [@orders::@o_orderkey] = [@lineitem::@l_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 15000000.0 : f64}
    %6 = dbq.fence %5 computes : [@t4::@c0({type = INTEGER}),@t4::@c1({type = VARCHAR}),@t4::@c2({type = INTEGER}),@t4::@c3({type = DECIMAL}),@t4::@c4({type = DATE}),@t4::@c5({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @customer::@c_custkey : INTEGER
      duck.projection @customer::@c_name : VARCHAR
      duck.projection @orders::@o_orderkey : INTEGER
      duck.projection @orders::@o_totalprice : DECIMAL
      duck.projection @orders::@o_orderdate : DATE
      duck.projection @lineitem::@l_quantity : DECIMAL
      tuples.return
    }
    %7 = dbq.fence %2 computes : [@t5::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_1 : VARCHAR
      duck.projection lineitem.l_orderkey : INTEGER
      duck.filter Filter: sum(lineitem.l_quantity) > Decimal128(Some(81300),22,2) : VARCHAR
      duck.aggregate @lineitem_2::@l_orderkey : INTEGER
      duck.aggregate sum(@lineitem_2::@l_quantity) : DECIMAL
      tuples.return
    }
    %8 = dbq.fence %6, %7 computes : [@out::@c({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: orders.o_totalprice DESC NULLS FIRST, orders.o_orderdate ASC NULLS LAST, fetch=100 : VARCHAR
      duck.aggregate @t4::@c1 : VARCHAR
      duck.aggregate @t4::@c0 : INTEGER
      duck.aggregate @t4::@c2 : INTEGER
      duck.aggregate @t4::@c4 : DATE
      duck.aggregate @t4::@c3 : DECIMAL
      duck.aggregate sum(@t4::@c5) : DECIMAL
      duck.join leftsemi LeftSemi Join: orders.o_orderkey = __correlated_sq_1.l_orderkey : VARCHAR
      tuples.return
    }
    dbq.result %8 [@out::@c] => ["c"] {result_id = 0 : i32, workers = 8}
    return
  }
}
