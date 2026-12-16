module {
  dbq.table @num {columns = {adsh = VARCHAR, uom = VARCHAR, value = DECIMAL}}
  dbq.table @sub {columns = {adsh = VARCHAR, cik = INTEGER, fy = INTEGER, name = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(uom = Utf8('shares')) AND (Boolean(true))"], rows = 7880353.0 : f64, table_identifier = "num", total_rows = 39401761.0 : f64} strategy = full columns: {adsh => @n::@adsh({type = VARCHAR}), uom => @n::@uom({type = VARCHAR}), value => @n::@value({type = DECIMAL})}
    %1 = dbq.scan  {pushdown = ["uom = Utf8('shares')"], rows = 7880353.0 : f64, table_identifier = "num", total_rows = 39401761.0 : f64} strategy = full columns: {adsh => @n2::@adsh({type = VARCHAR}), uom => @n2::@uom({type = VARCHAR}), value => @n2::@value({type = DECIMAL})}
    %2 = dbq.scan  {pushdown = ["fy = Int32(2022)"], rows = 6153.0 : f64, table_identifier = "sub", total_rows = 86135.0 : f64} strategy = full columns: {adsh => @s::@adsh({type = VARCHAR}), cik => @s::@cik({type = INTEGER}), fy => @s::@fy({type = INTEGER}), name => @s::@name({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["fy = Int32(2022)"], rows = 6153.0 : f64, table_identifier = "sub", total_rows = 86135.0 : f64} strategy = full columns: {adsh => @s2::@adsh({type = VARCHAR}), cik => @s2::@cik({type = INTEGER}), fy => @s2::@fy({type = INTEGER})}
    %4 = dbq.join inner %2, %0  on [@s::@adsh] = [@n::@adsh] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6153.0 : f64}
    %5 = dbq.fence %4 computes : [@t4::@c0({type = VARCHAR}),@t4::@c1({type = INTEGER}),@t4::@c2({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @s::@name : VARCHAR
      duck.aggregate @s::@cik : INTEGER
      duck.aggregate sum(@n::@value) : DECIMAL
      duck.projection @n::@value : DECIMAL
      duck.projection @s::@cik : INTEGER
      duck.projection @s::@name : VARCHAR
      tuples.return
    }
    %6 = dbq.join inner %3, %1  on [@s2::@adsh] = [@n2::@adsh] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6153.0 : f64}
    %7 = dbq.fence %6 computes : [@t5::@c0({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_1 : VARCHAR
      duck.aggregate avg(avg_sub.sub_total) : DECIMAL
      duck.subqueryalias SubqueryAlias: avg_sub : VARCHAR
      duck.projection sum(n2.value) AS sub_total : DECIMAL
      duck.aggregate @s2::@cik : INTEGER
      duck.aggregate sum(@n2::@value) : DECIMAL
      duck.projection @n2::@value : DECIMAL
      duck.projection @s2::@cik : INTEGER
      tuples.return
    }
    %8 = dbq.fence %5, %7 computes : [@out::@name({type = VARCHAR}),@out::@cik({type = INTEGER}),@out::@total_value({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: total_value DESC NULLS FIRST, s.cik ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection @t4::@c0 : VARCHAR
      duck.projection @t4::@c1 : INTEGER
      duck.projection @t4::@c2 AS total_value : DECIMAL
      duck.join inner Inner Join:  Filter: CAST(sum(n.value) AS Decimal128(38, 8)) > __scalar_sq_1.avg(avg_sub.sub_total) : VARCHAR
      tuples.return
    }
    dbq.result %8 [@out::@name,@out::@cik,@out::@total_value] => ["name", "cik", "total_value"] {result_id = 0 : i32, workers = 8}
    return
  }
}
