module {
  dbq.table @num {columns = {adsh = VARCHAR, tag = VARCHAR, uom = VARCHAR, value = DECIMAL, version = VARCHAR}}
  dbq.table @pre {columns = {adsh = VARCHAR, plabel = VARCHAR, stmt = VARCHAR, tag = VARCHAR, version = VARCHAR}}
  dbq.table @sub {columns = {adsh = VARCHAR, fy = INTEGER, name = VARCHAR}}
  func.func @main() {
    %2 = dbq.scan  {pushdown = ["fy = Int32(2022)"], rows = 6153.0 : f64, table_identifier = "sub", total_rows = 86135.0 : f64} strategy = full columns: {adsh => @s::@adsh({type = VARCHAR}), fy => @s::@fy({type = INTEGER}), name => @s::@name({type = VARCHAR})}
    %0 = dbq.scan  {pushdown = ["uom = Utf8('USD')"], rows = 7880353.0 : f64, table_identifier = "num", total_rows = 39401761.0 : f64} strategy = full columns: {adsh => @n::@adsh({type = VARCHAR}), tag => @n::@tag({type = VARCHAR}), uom => @n::@uom({type = VARCHAR}), value => @n::@value({type = DECIMAL}), version => @n::@version({type = VARCHAR})}
    %3 = dbq.join inner %2, %0  on [@s::@adsh] = [@n::@adsh] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6153.0 : f64}
    %1 = dbq.scan  {pushdown = ["stmt = Utf8('BS')"], rows = 1920160.0 : f64, table_identifier = "pre", total_rows = 9600799.0 : f64} strategy = full columns: {adsh => @p::@adsh({type = VARCHAR}), plabel => @p::@plabel({type = VARCHAR}), stmt => @p::@stmt({type = VARCHAR}), tag => @p::@tag({type = VARCHAR}), version => @p::@version({type = VARCHAR})}
    %4 = dbq.join inner %3, %1  on [@n::@adsh,@n::@tag,@n::@version] = [@p::@adsh,@p::@tag,@p::@version] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 6153.0 : f64}
    %5 = dbq.aggregate %4 [] computes : [@out::@name({type = VARCHAR}),@out::@stmt({type = VARCHAR}),@out::@tag({type = VARCHAR}),@out::@plabel({type = VARCHAR}),@out::@total_value({type = DECIMAL}),@out::@cnt({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: total_value DESC NULLS FIRST, s.name ASC NULLS LAST, n.tag ASC NULLS LAST, p.plabel ASC NULLS LAST, fetch=200 : VARCHAR
      duck.projection s.name : VARCHAR
      duck.projection p.stmt : VARCHAR
      duck.projection n.tag : VARCHAR
      duck.projection p.plabel : VARCHAR
      duck.projection sum(n.value) AS total_value : DECIMAL
      duck.projection count(Int64(1)) AS count(*) AS cnt : BIGINT
      duck.aggregate @s::@name : VARCHAR
      duck.aggregate @p::@stmt : VARCHAR
      duck.aggregate @n::@tag : VARCHAR
      duck.aggregate @p::@plabel : VARCHAR
      duck.aggregate sum(@n::@value) : DECIMAL
      duck.aggregate count(Int64(1)) : BIGINT
      duck.projection @n::@tag : VARCHAR
      duck.projection @n::@value : DECIMAL
      duck.projection @s::@name : VARCHAR
      duck.projection @p::@stmt : VARCHAR
      duck.projection @p::@plabel : VARCHAR
      tuples.return
    }
    dbq.result %5 [@out::@name,@out::@stmt,@out::@tag,@out::@plabel,@out::@total_value,@out::@cnt] => ["name", "stmt", "tag", "plabel", "total_value", "cnt"] {result_id = 0 : i32, workers = 8}
    return
  }
}
