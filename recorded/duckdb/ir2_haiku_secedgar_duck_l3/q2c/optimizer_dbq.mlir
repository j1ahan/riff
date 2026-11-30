module {
  dbq.table @num {columns = {adsh = VARCHAR, tag = VARCHAR, uom = VARCHAR, value = DECIMAL(28,4)}}
  dbq.table @sub {columns = {adsh = VARCHAR, fy = INTEGER, name = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(uom = 'shares') AND (value IS NOT NULL)"], rows = 336768.0 : f64, table_identifier = "num", total_rows = 39401761.0 : f64} strategy = full columns: {adsh => @n::@adsh({type = VARCHAR}), tag => @n::@tag({type = VARCHAR}), uom => @n::@uom({type = VARCHAR}), value => @n::@value({type = DECIMAL(28,4)})}
    %1 = dbq.scan  {pushdown = ["fy = CAST(2024 AS INTEGER)"], rows = 6626.0 : f64, table_identifier = "sub", total_rows = 86135.0 : f64} strategy = full columns: {adsh => @s::@adsh({type = VARCHAR}), fy => @s::@fy({type = INTEGER}), name => @s::@name({type = VARCHAR})}
    %2 = dbq.scan  {rows = 336768.0 : f64, table_identifier = "num", total_rows = 39401761.0 : f64} strategy = full columns: {adsh => @num::@adsh({type = VARCHAR}), tag => @num::@tag({type = VARCHAR}), uom => @num::@uom({type = VARCHAR}), value => @num::@value({type = DECIMAL(28,4)})}
    %3 = dbq.fence %2 computes : [@t3::@c0({type = VARCHAR}),@t3::@c1({type = VARCHAR}),@t3::@c2({type = DECIMAL(28,4)}),@t4::@c0({type = VARCHAR}),@t4::@c1({type = VARCHAR}),@t5::@c0({type = DECIMAL(28,4)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection adsh : VARCHAR
      duck.projection tag : VARCHAR
      duck.projection max_value : DECIMAL(28,4)
      duck.aggregate @num::@adsh : VARCHAR
      duck.aggregate @num::@tag : VARCHAR
      duck.aggregate max(@num::@value) : DECIMAL(28,4)
      duck.filter (@num::@uom = CAST('shares' AS VARCHAR)) : BOOLEAN
      duck.filter (@num::@value IS NOT NULL) : BOOLEAN
      tuples.return
    } attributes {rows = 336761.0 : f64}
    %4 = dbq.join inner %3, %0  on [@t3::@c0,@t3::@c1,@t3::@c2] = [@n::@adsh,@n::@tag,@n::@value] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 20420.0 : f64}
    %5 = dbq.join inner %1, %4  on [@s::@adsh] = [@n::@adsh] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4712.0 : f64}
    %6 = dbq.aggregate %5 [] computes : [@out::@name({type = VARCHAR}),@out::@tag({type = VARCHAR}),@out::@value({type = DECIMAL(28,4)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @s::@name : VARCHAR
      duck.projection @n::@tag : VARCHAR
      duck.projection @n::@value : DECIMAL(28,4)
      tuples.return
    }
    dbq.result %6 [@out::@name,@out::@tag,@out::@value] => ["name", "tag", "value"] {result_id = 0 : i32, workers = 12}
    return
  }
}
