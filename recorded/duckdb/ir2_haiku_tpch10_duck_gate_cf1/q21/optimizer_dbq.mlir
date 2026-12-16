module {
  dbq.table @lineitem {columns = {l_comment = VARCHAR, l_commitdate = DATE, l_discount = DECIMAL(12,2), l_extendedprice = DECIMAL(12,2), l_linenumber = INTEGER, l_linestatus = VARCHAR, l_orderkey = INTEGER, l_partkey = INTEGER, l_quantity = DECIMAL(12,2), l_receiptdate = DATE, l_returnflag = VARCHAR, l_shipdate = DATE, l_shipinstruct = VARCHAR, l_shipmode = VARCHAR, l_suppkey = INTEGER, l_tax = DECIMAL(12,2)}}
  dbq.table @nation {columns = {n_name = VARCHAR, n_nationkey = INTEGER}}
  dbq.table @orders {columns = {o_orderkey = INTEGER, o_orderstatus = VARCHAR}}
  dbq.table @supplier {columns = {s_name = VARCHAR, s_nationkey = INTEGER, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_name => @supplier::@s_name({type = VARCHAR}), s_nationkey => @supplier::@s_nationkey({type = INTEGER}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %1 = dbq.scan  {rows = 59986052.0 : f64, table_identifier = "lineitem", total_rows = 59986052.0 : f64} strategy = full columns: {l_commitdate => @l1::@l_commitdate({type = DATE}), l_orderkey => @l1::@l_orderkey({type = INTEGER}), l_receiptdate => @l1::@l_receiptdate({type = DATE}), l_suppkey => @l1::@l_suppkey({type = INTEGER})}
    %2 = dbq.scan  {rows = 7500000.0 : f64, table_identifier = "orders", total_rows = 15000000.0 : f64} strategy = full columns: {o_orderkey => @orders::@o_orderkey({type = INTEGER}), o_orderstatus => @orders::@o_orderstatus({type = VARCHAR})}
    %3 = dbq.scan  {rows = 1.0 : f64, table_identifier = "nation", total_rows = 25.0 : f64} strategy = full columns: {n_name => @nation::@n_name({type = VARCHAR}), n_nationkey => @nation::@n_nationkey({type = INTEGER})}
    %4 = dbq.scan  {rows = 59986052.0 : f64, table_identifier = "lineitem", total_rows = 59986052.0 : f64} strategy = full columns: {l_comment => @l2::@l_comment({type = VARCHAR}), l_commitdate => @l2::@l_commitdate({type = DATE}), l_discount => @l2::@l_discount({type = DECIMAL(12,2)}), l_extendedprice => @l2::@l_extendedprice({type = DECIMAL(12,2)}), l_linenumber => @l2::@l_linenumber({type = INTEGER}), l_linestatus => @l2::@l_linestatus({type = VARCHAR}), l_orderkey => @l2::@l_orderkey({type = INTEGER}), l_partkey => @l2::@l_partkey({type = INTEGER}), l_quantity => @l2::@l_quantity({type = DECIMAL(12,2)}), l_receiptdate => @l2::@l_receiptdate({type = DATE}), l_returnflag => @l2::@l_returnflag({type = VARCHAR}), l_shipdate => @l2::@l_shipdate({type = DATE}), l_shipinstruct => @l2::@l_shipinstruct({type = VARCHAR}), l_shipmode => @l2::@l_shipmode({type = VARCHAR}), l_suppkey => @l2::@l_suppkey({type = INTEGER}), l_tax => @l2::@l_tax({type = DECIMAL(12,2)})}
    %5 = dbq.scan  {rows = 59986052.0 : f64, table_identifier = "lineitem", total_rows = 59986052.0 : f64} strategy = full columns: {l_comment => @l3::@l_comment({type = VARCHAR}), l_commitdate => @l3::@l_commitdate({type = DATE}), l_discount => @l3::@l_discount({type = DECIMAL(12,2)}), l_extendedprice => @l3::@l_extendedprice({type = DECIMAL(12,2)}), l_linenumber => @l3::@l_linenumber({type = INTEGER}), l_linestatus => @l3::@l_linestatus({type = VARCHAR}), l_orderkey => @l3::@l_orderkey({type = INTEGER}), l_partkey => @l3::@l_partkey({type = INTEGER}), l_quantity => @l3::@l_quantity({type = DECIMAL(12,2)}), l_receiptdate => @l3::@l_receiptdate({type = DATE}), l_returnflag => @l3::@l_returnflag({type = VARCHAR}), l_shipdate => @l3::@l_shipdate({type = DATE}), l_shipinstruct => @l3::@l_shipinstruct({type = VARCHAR}), l_shipmode => @l3::@l_shipmode({type = VARCHAR}), l_suppkey => @l3::@l_suppkey({type = INTEGER}), l_tax => @l3::@l_tax({type = DECIMAL(12,2)})}
    %6 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %7 = dbq.fence %6, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %8 = dbq.fence %7, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.filter (@supplier::@s_suppkey = @l1::@l_suppkey) : BOOLEAN
      duck.filter (@orders::@o_orderkey = @l1::@l_orderkey) : BOOLEAN
      duck.filter (@orders::@o_orderstatus = CAST('F' AS VARCHAR)) : BOOLEAN
      duck.filter (@l1::@l_receiptdate > @l1::@l_commitdate) : BOOLEAN
      duck.filter (@supplier::@s_nationkey = @nation::@n_nationkey) : BOOLEAN
      duck.filter (@nation::@n_name = CAST('SAUDI ARABIA' AS VARCHAR)) : BOOLEAN
      tuples.return
    }
    %9 = dbq.fence %4 computes : [@t11::@c0({type = INTEGER}),@t11::@c1({type = INTEGER}),@t11::@c2({type = INTEGER}),@t11::@c3({type = INTEGER}),@t11::@c4({type = DECIMAL(12,2)}),@t11::@c5({type = DECIMAL(12,2)}),@t11::@c6({type = DECIMAL(12,2)}),@t11::@c7({type = DECIMAL(12,2)}),@t11::@c8({type = VARCHAR}),@t11::@c9({type = VARCHAR}),@t11::@c10({type = DATE}),@t11::@c11({type = DATE}),@t11::@c12({type = DATE}),@t11::@c13({type = VARCHAR}),@t11::@c14({type = VARCHAR}),@t11::@c15({type = VARCHAR}),@t11::@c16({type = INTEGER}),@t11::@c17({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @l2::@l_orderkey : INTEGER
      duck.projection @l2::@l_partkey : INTEGER
      duck.projection @l2::@l_suppkey : INTEGER
      duck.projection @l2::@l_linenumber : INTEGER
      duck.projection @l2::@l_quantity : DECIMAL(12,2)
      duck.projection @l2::@l_extendedprice : DECIMAL(12,2)
      duck.projection @l2::@l_discount : DECIMAL(12,2)
      duck.projection @l2::@l_tax : DECIMAL(12,2)
      duck.projection @l2::@l_returnflag : VARCHAR
      duck.projection @l2::@l_linestatus : VARCHAR
      duck.projection @l2::@l_shipdate : DATE
      duck.projection @l2::@l_commitdate : DATE
      duck.projection @l2::@l_receiptdate : DATE
      duck.projection @l2::@l_shipinstruct : VARCHAR
      duck.projection @l2::@l_shipmode : VARCHAR
      duck.projection @l2::@l_comment : VARCHAR
      duck.projection @l2::@l_suppkey : INTEGER
      duck.projection @l2::@l_orderkey : INTEGER
      duck.filter (@l2::@l_orderkey IS NOT NULL) : BOOLEAN
      duck.filter (@l2::@l_suppkey IS NOT NULL) : BOOLEAN
      tuples.return
    }
    %10 = dbq.fence %8, %9 computes : [@t24::@c0({type = BOOLEAN})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.filter SUBQUERY : BOOLEAN
      duck.comparison_join mark (@l1::@l_suppkey IS DISTINCT FROM @t11::@c16) : BOOLEAN
      duck.comparison_join mark (@l1::@l_orderkey IS NOT DISTINCT FROM @t11::@c17) : BOOLEAN
      tuples.return
    }
    %11 = dbq.fence %5 computes : [@t18::@c0({type = INTEGER}),@t18::@c1({type = INTEGER}),@t18::@c2({type = INTEGER}),@t18::@c3({type = INTEGER}),@t18::@c4({type = DECIMAL(12,2)}),@t18::@c5({type = DECIMAL(12,2)}),@t18::@c6({type = DECIMAL(12,2)}),@t18::@c7({type = DECIMAL(12,2)}),@t18::@c8({type = VARCHAR}),@t18::@c9({type = VARCHAR}),@t18::@c10({type = DATE}),@t18::@c11({type = DATE}),@t18::@c12({type = DATE}),@t18::@c13({type = VARCHAR}),@t18::@c14({type = VARCHAR}),@t18::@c15({type = VARCHAR}),@t18::@c16({type = INTEGER}),@t18::@c17({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @l3::@l_orderkey : INTEGER
      duck.projection @l3::@l_partkey : INTEGER
      duck.projection @l3::@l_suppkey : INTEGER
      duck.projection @l3::@l_linenumber : INTEGER
      duck.projection @l3::@l_quantity : DECIMAL(12,2)
      duck.projection @l3::@l_extendedprice : DECIMAL(12,2)
      duck.projection @l3::@l_discount : DECIMAL(12,2)
      duck.projection @l3::@l_tax : DECIMAL(12,2)
      duck.projection @l3::@l_returnflag : VARCHAR
      duck.projection @l3::@l_linestatus : VARCHAR
      duck.projection @l3::@l_shipdate : DATE
      duck.projection @l3::@l_commitdate : DATE
      duck.projection @l3::@l_receiptdate : DATE
      duck.projection @l3::@l_shipinstruct : VARCHAR
      duck.projection @l3::@l_shipmode : VARCHAR
      duck.projection @l3::@l_comment : VARCHAR
      duck.projection @l3::@l_suppkey : INTEGER
      duck.projection @l3::@l_orderkey : INTEGER
      duck.filter (@l3::@l_orderkey IS NOT NULL) : BOOLEAN
      duck.filter (@l3::@l_suppkey IS NOT NULL) : BOOLEAN
      duck.filter (@l3::@l_receiptdate > @l3::@l_commitdate) : BOOLEAN
      tuples.return
    }
    %12 = dbq.fence %10, %11 computes : [@out::@s_name({type = VARCHAR}),@out::@numwait({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection s_name : VARCHAR
      duck.projection numwait : BIGINT
      duck.aggregate @supplier::@s_name : VARCHAR
      duck.aggregate count_star() : BIGINT
      duck.filter (NOT SUBQUERY) : BOOLEAN
      duck.comparison_join mark (@l1::@l_suppkey IS DISTINCT FROM @t18::@c16) : BOOLEAN
      duck.comparison_join mark (@l1::@l_orderkey IS NOT DISTINCT FROM @t18::@c17) : BOOLEAN
      tuples.return
    }
    dbq.result %12 [@out::@s_name,@out::@numwait] => ["s_name", "numwait"] {result_id = 0 : i32, workers = 8}
    return
  }
}
