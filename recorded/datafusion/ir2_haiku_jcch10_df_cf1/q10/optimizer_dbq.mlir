module {
  dbq.table @customer {columns = {c_acctbal = DECIMAL, c_address = VARCHAR, c_comment = VARCHAR, c_custkey = INTEGER, c_name = VARCHAR, c_nationkey = INTEGER, c_phone = VARCHAR}}
  dbq.table @lineitem {columns = {l_discount = DECIMAL, l_extendedprice = DECIMAL, l_orderkey = INTEGER, l_returnflag = VARCHAR}}
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER}}
  dbq.table @orders {columns = {o_custkey = INTEGER, o_orderdate = DATE, o_orderkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1500000.0 : f64, table_identifier = "customer", total_rows = 1500000.0 : f64} strategy = full columns: {c_acctbal => @customer::@c_acctbal({type = DECIMAL}), c_address => @customer::@c_address({type = VARCHAR}), c_comment => @customer::@c_comment({type = VARCHAR}), c_custkey => @customer::@c_custkey({type = INTEGER}), c_name => @customer::@c_name({type = VARCHAR}), c_nationkey => @customer::@c_nationkey({type = INTEGER}), c_phone => @customer::@c_phone({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["l_returnflag = Utf8('R')"], rows = 12000000.0 : f64, table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_returnflag => @lineitem::@l_returnflag({type = VARCHAR})}
    %2 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @nation::@n_name({type = VARCHAR}), n_nationkey => @nation::@n_nationkey({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(o_orderdate >= Date32('1994-05-27')) AND (o_orderdate < Date32('1994-05-30'))"], rows = 3000000.0 : f64, table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_custkey => @orders::@o_custkey({type = INTEGER}), o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER})}
    %4 = dbq.join inner %3, %0  on [@orders::@o_custkey] = [@customer::@c_custkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3000000.0 : f64}
    %5 = dbq.join inner %4, %1  on [@orders::@o_orderkey] = [@lineitem::@l_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3000000.0 : f64}
    %6 = dbq.join inner %2, %5  on [@nation::@n_nationkey] = [@customer::@c_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3000000.0 : f64}
    %7 = dbq.aggregate %6 [] computes : [@out::@c_custkey({type = INTEGER}),@out::@c_name({type = VARCHAR}),@out::@revenue({type = DECIMAL}),@out::@c_acctbal({type = DECIMAL}),@out::@n_name({type = VARCHAR}),@out::@c_address({type = VARCHAR}),@out::@c_phone({type = VARCHAR}),@out::@c_comment({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: revenue DESC NULLS FIRST, fetch=20 : VARCHAR
      duck.projection customer.c_custkey : INTEGER
      duck.projection customer.c_name : VARCHAR
      duck.projection sum(lineitem.l_extendedprice * Int64(1) - lineitem.l_discount) AS revenue : DECIMAL
      duck.projection customer.c_acctbal : DECIMAL
      duck.projection nation.n_name : VARCHAR
      duck.projection customer.c_address : VARCHAR
      duck.projection customer.c_phone : VARCHAR
      duck.projection customer.c_comment : VARCHAR
      duck.aggregate @customer::@c_custkey : INTEGER
      duck.aggregate @customer::@c_name : VARCHAR
      duck.aggregate @customer::@c_acctbal : DECIMAL
      duck.aggregate @customer::@c_phone : VARCHAR
      duck.aggregate @nation::@n_name : VARCHAR
      duck.aggregate @customer::@c_address : VARCHAR
      duck.aggregate @customer::@c_comment : VARCHAR
      duck.aggregate sum(@lineitem::@l_extendedprice * (Decimal128(Some(1),20,0) - @lineitem::@l_discount)) AS sum(lineitem.l_extendedprice * Int64(1) - lineitem.l_discount) : DECIMAL
      duck.projection @customer::@c_custkey : INTEGER
      duck.projection @customer::@c_name : VARCHAR
      duck.projection @customer::@c_address : VARCHAR
      duck.projection @customer::@c_phone : VARCHAR
      duck.projection @customer::@c_acctbal : DECIMAL
      duck.projection @customer::@c_comment : VARCHAR
      duck.projection @lineitem::@l_extendedprice : DECIMAL
      duck.projection @lineitem::@l_discount : DECIMAL
      duck.projection @nation::@n_name : VARCHAR
      tuples.return
    }
    dbq.result %7 [@out::@c_custkey,@out::@c_name,@out::@revenue,@out::@c_acctbal,@out::@n_name,@out::@c_address,@out::@c_phone,@out::@c_comment] => ["c_custkey", "c_name", "revenue", "c_acctbal", "n_name", "c_address", "c_phone", "c_comment"] {result_id = 0 : i32, workers = 8}
    return
  }
}
