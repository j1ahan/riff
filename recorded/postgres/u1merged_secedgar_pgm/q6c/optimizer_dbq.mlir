module {
  dbq.table @num {columns = {adsh = VARCHAR, tag = VARCHAR, uom = VARCHAR, value = DECIMAL, version = VARCHAR}}
  dbq.table @pre {columns = {adsh = VARCHAR, plabel = VARCHAR, stmt = VARCHAR, tag = VARCHAR, version = VARCHAR}}
  dbq.table @sub {columns = {adsh = VARCHAR, fy = INTEGER, name = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["uom = 'USD'"], rows = 33407927.0 : f64, table_identifier = "num", total_rows = 39402336.0 : f64, pg_access = "seq"} strategy = full columns: {adsh => @n::@adsh({type = VARCHAR}), tag => @n::@tag({type = VARCHAR}), uom => @n::@uom({type = VARCHAR}), value => @n::@value({type = DECIMAL}), version => @n::@version({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["stmt = 'CF'"], rows = 2971793.0 : f64, table_identifier = "pre", total_rows = 9601917.0 : f64, pg_access = "seq", pg_indexes = "pre_pkey on (adsh report line)"} strategy = full columns: {adsh => @p::@adsh({type = VARCHAR}), plabel => @p::@plabel({type = VARCHAR}), stmt => @p::@stmt({type = VARCHAR}), tag => @p::@tag({type = VARCHAR}), version => @p::@version({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["fy = 2024"], rows = 18384.0 : f64, table_identifier = "sub", total_rows = 86135.0 : f64, pg_access = "seq", pg_indexes = "sub_pkey on (adsh)"} strategy = full columns: {adsh => @s::@adsh({type = VARCHAR}), fy => @s::@fy({type = INTEGER}), name => @s::@name({type = VARCHAR})}
    %3 = dbq.join inner %2, %0  on [@s::@adsh] = [@n::@adsh] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7130334.0 : f64, pg_method = "hash"}
    %4 = dbq.join inner %1, %3  on [@p::@adsh,@p::@tag,@p::@version] = [@n::@adsh,@n::@tag,@n::@version] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 259798.0 : f64, pg_method = "merge"}
    %5 = dbq.aggregate %4 [] computes : [@out::@name({type = VARCHAR}),@out::@stmt({type = VARCHAR}),@out::@tag({type = VARCHAR}),@out::@plabel({type = VARCHAR}),@out::@total_value({type = DECIMAL}),@out::@cnt({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @s::@name : VARCHAR
      duck.aggregate @p::@stmt : VARCHAR
      duck.aggregate @n::@tag : VARCHAR
      duck.aggregate @p::@plabel : VARCHAR
      duck.aggregate sum@n::@value : DECIMAL
      duck.aggregate count(*) : BIGINT
      tuples.return
    }
    dbq.result %5 [@out::@name,@out::@stmt,@out::@tag,@out::@plabel,@out::@total_value,@out::@cnt] => ["name", "stmt", "tag", "plabel", "total_value", "cnt"] {result_id = 0 : i32, workers = 2}
    return
  }
}
