module {
  dbq.table @lineitem {columns = {l_discount = DECIMAL, l_extendedprice = DECIMAL, l_shipdate = DATE, l_suppkey = INTEGER}}
  dbq.table @supplier {columns = {s_address = VARCHAR, s_name = VARCHAR, s_phone = VARCHAR, s_suppkey = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(l_shipdate >= Date32('1996-01-01')) AND (l_shipdate < Date32('1996-04-01'))"], table_identifier = "lineitem", total_rows = 59986052.0 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL}), l_shipdate => @lineitem::@l_shipdate({type = DATE}), l_suppkey => @lineitem::@l_suppkey({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(l_shipdate >= Date32('1996-01-01')) AND (l_shipdate < Date32('1996-04-01'))"], table_identifier = "lineitem", total_rows = 59986052.0 : f64} strategy = full columns: {l_discount => @lineitem_2::@l_discount({type = DECIMAL}), l_extendedprice => @lineitem_2::@l_extendedprice({type = DECIMAL}), l_shipdate => @lineitem_2::@l_shipdate({type = DATE}), l_suppkey => @lineitem_2::@l_suppkey({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["Boolean(true)"], rows = 100000.0 : f64, table_identifier = "supplier", total_rows = 100000.0 : f64} strategy = full columns: {s_address => @supplier::@s_address({type = VARCHAR}), s_name => @supplier::@s_name({type = VARCHAR}), s_phone => @supplier::@s_phone({type = VARCHAR}), s_suppkey => @supplier::@s_suppkey({type = INTEGER})}
    %3 = dbq.fence %0 computes : [@t3::@c0({type = INTEGER}),@t3::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: revenue : VARCHAR
      duck.projection lineitem.l_suppkey AS supplier_no : INTEGER
      duck.projection sum(lineitem.l_extendedprice * Int64(1) - lineitem.l_discount) AS total_revenue : DECIMAL
      duck.aggregate @lineitem::@l_suppkey : INTEGER
      duck.aggregate sum(@lineitem::@l_extendedprice * (Decimal128(Some(1),20,0) - @lineitem::@l_discount)) AS sum(lineitem.l_extendedprice * Int64(1) - lineitem.l_discount) : DECIMAL
      tuples.return
    } attributes {rows = 11997211.0 : f64}
    %4 = dbq.fence %1 computes : [@t4::@c0({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_1 : VARCHAR
      duck.aggregate max(revenue.total_revenue) : DECIMAL
      duck.subqueryalias SubqueryAlias: revenue : VARCHAR
      duck.projection sum(lineitem.l_extendedprice * Int64(1) - lineitem.l_discount) AS total_revenue : DECIMAL
      duck.aggregate @lineitem_2::@l_suppkey : INTEGER
      duck.aggregate sum(@lineitem_2::@l_extendedprice * (Decimal128(Some(1),20,0) - @lineitem_2::@l_discount)) AS sum(lineitem.l_extendedprice * Int64(1) - lineitem.l_discount) : DECIMAL
      tuples.return
    } attributes {rows = 1.0 : f64}
    %5 = dbq.join inner %2, %3  on [@supplier::@s_suppkey] = [@t3::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %6 = dbq.join inner %4, %5  on [@t4::@c0] = [@t3::@c1] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %7 = dbq.aggregate %6 [] computes : [@out::@s_suppkey({type = INTEGER}),@out::@s_name({type = VARCHAR}),@out::@s_address({type = VARCHAR}),@out::@s_phone({type = VARCHAR}),@out::@total_revenue({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: supplier.s_suppkey ASC NULLS LAST : VARCHAR
      duck.projection @supplier::@s_suppkey : INTEGER
      duck.projection @supplier::@s_name : VARCHAR
      duck.projection @supplier::@s_address : VARCHAR
      duck.projection @supplier::@s_phone : VARCHAR
      duck.projection @t3::@c1 : DECIMAL
      tuples.return
    }
    dbq.result %7 [@out::@s_suppkey,@out::@s_name,@out::@s_address,@out::@s_phone,@out::@total_revenue] => ["s_suppkey", "s_name", "s_address", "s_phone", "total_revenue"] {result_id = 0 : i32, workers = 8}
    return
  }
}
