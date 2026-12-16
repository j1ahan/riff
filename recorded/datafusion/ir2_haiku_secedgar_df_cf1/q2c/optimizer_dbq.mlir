module {
  dbq.table @num {columns = {adsh = VARCHAR, tag = VARCHAR, uom = VARCHAR, value = DECIMAL}}
  dbq.table @sub {columns = {adsh = VARCHAR, fy = INTEGER, name = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["uom = Utf8('shares')"], rows = 7880353.0 : f64, table_identifier = "num", total_rows = 39401761.0 : f64} strategy = full columns: {adsh => @n::@adsh({type = VARCHAR}), tag => @n::@tag({type = VARCHAR}), uom => @n::@uom({type = VARCHAR}), value => @n::@value({type = DECIMAL})}
    %1 = dbq.scan  {pushdown = ["uom = Utf8('shares')"], table_identifier = "num", total_rows = 39401761.0 : f64} strategy = full columns: {adsh => @num::@adsh({type = VARCHAR}), tag => @num::@tag({type = VARCHAR}), uom => @num::@uom({type = VARCHAR}), value => @num::@value({type = DECIMAL})}
    %2 = dbq.scan  {pushdown = ["fy = Int32(2024)"], rows = 6153.0 : f64, table_identifier = "sub", total_rows = 86135.0 : f64} strategy = full columns: {adsh => @s::@adsh({type = VARCHAR}), fy => @s::@fy({type = INTEGER}), name => @s::@name({type = VARCHAR})}
    %3 = dbq.fence %1 computes : [@t3::@c0({type = VARCHAR}),@t3::@c1({type = VARCHAR}),@t3::@c2({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: m : VARCHAR
      duck.projection num.adsh : VARCHAR
      duck.projection num.tag : VARCHAR
      duck.projection max(num.value) AS max_value : DECIMAL
      duck.aggregate @num::@adsh : VARCHAR
      duck.aggregate @num::@tag : VARCHAR
      duck.aggregate max(@num::@value) : DECIMAL
      tuples.return
    } attributes {rows = 7880353.0 : f64}
    %4 = dbq.join inner %2, %0  on [@s::@adsh] = [@n::@adsh] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6153.0 : f64}
    %5 = dbq.join inner %4, %3  on [@n::@adsh,@n::@tag,@n::@value] = [@t3::@c0,@t3::@c1,@t3::@c2] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8]}
    %6 = dbq.aggregate %5 [] computes : [@out::@name({type = VARCHAR}),@out::@tag({type = VARCHAR}),@out::@value({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: n.value DESC NULLS FIRST, s.name ASC NULLS LAST, n.tag ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection @s::@name : VARCHAR
      duck.projection @n::@tag : VARCHAR
      duck.projection @n::@value : DECIMAL
      tuples.return
    }
    dbq.result %6 [@out::@name,@out::@tag,@out::@value] => ["name", "tag", "value"] {result_id = 0 : i32, workers = 8}
    return
  }
}
