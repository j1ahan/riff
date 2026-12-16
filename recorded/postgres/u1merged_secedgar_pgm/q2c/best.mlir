module {
  dbq.table @num {columns = {adsh = VARCHAR, tag = VARCHAR, uom = VARCHAR, value = DECIMAL}}
  dbq.table @sub {columns = {adsh = VARCHAR, fy = INTEGER, name = VARCHAR}}
  func.func @main() {
    %1 = dbq.scan  {pushdown = ["uom = 'shares'"], rows = 3060248.0 : f64, table_identifier = "num", total_rows = 39402336.0 : f64, pg_access = "seq"} strategy = full columns: {adsh => @num::@adsh({type = VARCHAR}), tag => @num::@tag({type = VARCHAR}), uom => @num::@uom({type = VARCHAR}), value => @num::@value({type = DECIMAL})}
    %3 = dbq.fence %1 computes : [@t3::@c0({type = VARCHAR}),@t3::@c1({type = VARCHAR}),@t3::@c2({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @num::@adsh : VARCHAR
      duck.aggregate @num::@tag : VARCHAR
      duck.aggregate max@num::@value : DECIMAL
      tuples.return
    } attributes {rows = 2184733.0 : f64}
    %2 = dbq.scan  {pushdown = ["fy = 2024"], rows = 18384.0 : f64, table_identifier = "sub", total_rows = 86135.0 : f64, pg_access = "seq", pg_indexes = "sub_pkey on (adsh)"} strategy = full columns: {adsh => @s::@adsh({type = VARCHAR}), fy => @s::@fy({type = INTEGER}), name => @s::@name({type = VARCHAR})}
    %0 = dbq.scan  {pushdown = ["uom = 'shares'"], rows = 3060248.0 : f64, table_identifier = "num", total_rows = 39402336.0 : f64, pg_access = "seq"} strategy = full columns: {adsh => @n::@adsh({type = VARCHAR}), tag => @n::@tag({type = VARCHAR}), uom => @n::@uom({type = VARCHAR}), value => @n::@value({type = DECIMAL})}
    %4 = dbq.join inner %2, %0  on [@s::@adsh] = [@n::@adsh] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 653156.0 : f64, pg_method = "hash"}
    %5 = dbq.join inner %3, %4  on [@t3::@c0,@t3::@c1,@t3::@c2] = [@n::@adsh,@n::@tag,@n::@value] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 1.0 : f64, pg_method = "hash"}
    %6 = dbq.aggregate %5 [] computes : [@out::@name({type = VARCHAR}),@out::@tag({type = VARCHAR}),@out::@value({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @s::@name : VARCHAR
      duck.projection @n::@tag : VARCHAR
      duck.projection @n::@value : DECIMAL
      tuples.return
    }
    dbq.result %6 [@out::@name,@out::@tag,@out::@value] => ["name", "tag", "value"] {result_id = 0 : i32, workers = 2}
    return
  }
}
