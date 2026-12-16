module {
  dbq.table @lineitem {columns = {l_discount = DECIMAL, l_extendedprice = DECIMAL, l_orderkey = INTEGER, l_partkey = INTEGER, l_quantity = DECIMAL, l_suppkey = INTEGER}}
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER}}
  dbq.table @orders {columns = {o_orderdate = DATE, o_orderkey = INTEGER}}
  dbq.table @part {columns = {p_name = VARCHAR, p_partkey = INTEGER}}
  dbq.table @partsupp {columns = {ps_partkey = INTEGER, ps_suppkey = INTEGER, ps_supplycost = DECIMAL}}
  dbq.table @supplier {columns = {s_nationkey = INTEGER, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 60000000.0 : f64, table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL}), l_orderkey => @lineitem::@l_orderkey({type = INTEGER}), l_partkey => @lineitem::@l_partkey({type = INTEGER}), l_quantity => @lineitem::@l_quantity({type = DECIMAL}), l_suppkey => @lineitem::@l_suppkey({type = INTEGER})}
    %1 = dbq.scan  {rows = 25.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @nation::@n_name({type = VARCHAR}), n_nationkey => @nation::@n_nationkey({type = INTEGER})}
    %2 = dbq.scan  {rows = 15000000.0 : f64, table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_orderdate => @orders::@o_orderdate({type = DATE}), o_orderkey => @orders::@o_orderkey({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["p_name LIKE Utf8('%ny mined gold%')"], rows = 400000.0 : f64, table_identifier = "part", total_rows = 2000000.0 : f64} strategy = full columns: {p_name => @part::@p_name({type = VARCHAR}), p_partkey => @part::@p_partkey({type = INTEGER})}
    %4 = dbq.scan  {rows = 8000000.0 : f64, table_identifier = "partsupp", total_rows = 8000000.0 : f64} strategy = full columns: {ps_partkey => @partsupp::@ps_partkey({type = INTEGER}), ps_suppkey => @partsupp::@ps_suppkey({type = INTEGER}), ps_supplycost => @partsupp::@ps_supplycost({type = DECIMAL})}
    %5 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %6 = dbq.join inner %3, %0  on [@part::@p_partkey] = [@lineitem::@l_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12000000.0 : f64}
    %7 = dbq.join inner %5, %6  on [@supplier::@s_suppkey] = [@lineitem::@l_suppkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12000000.0 : f64}
    %8 = dbq.join inner %7, %4  on [@lineitem::@l_suppkey,@lineitem::@l_partkey] = [@partsupp::@ps_suppkey,@partsupp::@ps_partkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 48000000.0 : f64}
    %9 = dbq.join inner %2, %8  on [@orders::@o_orderkey] = [@lineitem::@l_orderkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 15000000.0 : f64}
    %10 = dbq.join inner %1, %9  on [@nation::@n_nationkey] = [@supplier::@s_nationkey] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 15000000.0 : f64}
    %11 = dbq.aggregate %10 [] computes : [@out::@nation({type = VARCHAR}),@out::@o_year({type = INTEGER}),@out::@sum_profit({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: profit.nation ASC NULLS LAST, profit.o_year DESC NULLS FIRST : VARCHAR
      duck.projection profit.nation : VARCHAR
      duck.projection profit.o_year : INTEGER
      duck.projection sum(profit.amount) AS sum_profit : DECIMAL
      duck.aggregate profit.nation : VARCHAR
      duck.aggregate profit.o_year : INTEGER
      duck.aggregate sum(profit.amount) : DECIMAL
      duck.subqueryalias SubqueryAlias: profit : VARCHAR
      duck.projection @nation::@n_name AS nation : VARCHAR
      duck.projection date_part(Utf8('YEAR'), @orders::@o_orderdate) AS o_year : INTEGER
      duck.projection @lineitem::@l_extendedprice * (Decimal128(Some(1),20,0) - @lineitem::@l_discount) - @partsupp::@ps_supplycost * @lineitem::@l_quantity AS amount : DECIMAL
      tuples.return
    }
    dbq.result %11 [@out::@nation,@out::@o_year,@out::@sum_profit] => ["nation", "o_year", "sum_profit"] {result_id = 0 : i32, workers = 8}
    return
  }
}
