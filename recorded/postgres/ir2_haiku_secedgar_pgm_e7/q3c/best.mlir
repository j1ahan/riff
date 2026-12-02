module {
  dbq.table @num {columns = {adsh = VARCHAR, uom = VARCHAR, value = DECIMAL}}
  dbq.table @sub {columns = {adsh = VARCHAR, cik = INTEGER, fy = INTEGER, name = VARCHAR}}
  func.func @main() {
    %3 = dbq.scan  {access_index = "sub_pkey", access = "index", pushdown = ["fy = 2022"], rows = 27560.0 : f64, table_identifier = "sub", total_rows = 86135.0 : f64, pg_access = "seq", pg_indexes = "sub_pkey on (adsh)"} strategy = full columns: {adsh => @s2::@adsh({type = VARCHAR}), cik => @s2::@cik({type = INTEGER}), fy => @s2::@fy({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["uom = 'shares'"], rows = 3144655.0 : f64, table_identifier = "num", total_rows = 39406708.0 : f64, pg_access = "seq"} strategy = full columns: {adsh => @n2::@adsh({type = VARCHAR}), uom => @n2::@uom({type = VARCHAR}), value => @n2::@value({type = DECIMAL})}
    %4 = dbq.join inner %3, %1  on [@s2::@adsh] = [@n2::@adsh] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 18710.0 : f64, pg_method = "hash"}
    %2 = dbq.scan  {pushdown = ["fy = 2022"], rows = 27560.0 : f64, table_identifier = "sub", total_rows = 86135.0 : f64, pg_access = "seq", pg_indexes = "sub_pkey on (adsh)"} strategy = full columns: {adsh => @s::@adsh({type = VARCHAR}), cik => @s::@cik({type = INTEGER}), fy => @s::@fy({type = INTEGER}), name => @s::@name({type = VARCHAR})}
    %0 = dbq.scan  {pushdown = ["uom = 'shares'"], rows = 3144655.0 : f64, table_identifier = "num", total_rows = 39406708.0 : f64, pg_access = "seq"} strategy = full columns: {adsh => @n::@adsh({type = VARCHAR}), uom => @n::@uom({type = VARCHAR}), value => @n::@value({type = DECIMAL})}
    %5 = dbq.join inner %2, %0  on [@s::@adsh] = [@n::@adsh] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 18710.0 : f64, pg_method = "hash"}
    %6 = dbq.fence %4, %5 computes : [@out::@name({type = VARCHAR}),@out::@cik({type = INTEGER}),@out::@total_value({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @s::@name : VARCHAR
      duck.aggregate @s::@cik : INTEGER
      duck.aggregate sum@n::@value : DECIMAL
      duck.having sum@n::@value > (InitPlan expr_1).col1 : BOOLEAN
      tuples.return
    }
    dbq.result %6 [@out::@name,@out::@cik,@out::@total_value] => ["name", "cik", "total_value"] {result_id = 0 : i32, workers = 2}
    return
  }
}
