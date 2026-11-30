module {
  dbq.table @num {columns = {adsh = VARCHAR, uom = VARCHAR, value = DECIMAL(28,4)}}
  dbq.table @sub {columns = {adsh = VARCHAR, cik = INTEGER, fy = INTEGER, name = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(uom = 'shares') AND (value IS NOT NULL)"], rows = 336768.0 : f64, table_identifier = "num", total_rows = 39401761.0 : f64} strategy = full columns: {adsh => @n::@adsh({type = VARCHAR}), uom => @n::@uom({type = VARCHAR}), value => @n::@value({type = DECIMAL(28,4)})}
    %1 = dbq.scan  {pushdown = ["fy = CAST(2022 AS INTEGER)"], rows = 6626.0 : f64, table_identifier = "sub", total_rows = 86135.0 : f64} strategy = full columns: {adsh => @s::@adsh({type = VARCHAR}), cik => @s::@cik({type = INTEGER}), fy => @s::@fy({type = INTEGER}), name => @s::@name({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["(uom = 'shares') AND (value IS NOT NULL)"], rows = 336768.0 : f64, table_identifier = "num", total_rows = 39401761.0 : f64} strategy = full columns: {adsh => @n2::@adsh({type = VARCHAR}), uom => @n2::@uom({type = VARCHAR}), value => @n2::@value({type = DECIMAL(28,4)})}
    %3 = dbq.scan  {pushdown = ["fy = CAST(2022 AS INTEGER)"], rows = 6626.0 : f64, table_identifier = "sub", total_rows = 86135.0 : f64} strategy = full columns: {adsh => @s2::@adsh({type = VARCHAR}), cik => @s2::@cik({type = INTEGER}), fy => @s2::@fy({type = INTEGER})}
    %4 = dbq.join inner %1, %0  on [@s::@adsh] = [@n::@adsh] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 25906.0 : f64}
    %5 = dbq.join inner %3, %2  on [@s2::@adsh] = [@n2::@adsh] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 25906.0 : f64}
    %6 = dbq.fence %4, %5 computes : [@out::@name({type = VARCHAR}),@out::@cik({type = INTEGER}),@out::@total_value({type = DECIMAL(38,4)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection name : VARCHAR
      duck.projection cik : INTEGER
      duck.projection total_value : DECIMAL(38,4)
      duck.filter (CAST(sum(value) AS DOUBLE) > SUBQUERY) : BOOLEAN
      duck.aggregate @s::@name : VARCHAR
      duck.aggregate @s::@cik : INTEGER
      duck.aggregate sum(@n::@value) : DECIMAL(38,4)
      duck.projection avg(sub_total) : DOUBLE
      duck.aggregate avg(sub_total) : DOUBLE
      duck.projection sub_total : DECIMAL(38,4)
      duck.aggregate @s2::@cik : INTEGER
      duck.aggregate sum(@n2::@value) : DECIMAL(38,4)
      tuples.return
    }
    dbq.result %6 [@out::@name,@out::@cik,@out::@total_value] => ["name", "cik", "total_value"] {result_id = 0 : i32, workers = 12}
    return
  }
}
