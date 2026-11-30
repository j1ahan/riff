module {
  dbq.table @num {columns = {adsh = VARCHAR, tag = VARCHAR, uom = VARCHAR, value = DECIMAL(28,4), version = VARCHAR}}
  dbq.table @pre {columns = {adsh = VARCHAR, stmt = VARCHAR, tag = VARCHAR, version = VARCHAR}}
  dbq.table @sub {columns = {adsh = VARCHAR, cik = INTEGER, sic = INTEGER}}
  dbq.table @tag {columns = {abstract = INTEGER, tag = VARCHAR, tlabel = VARCHAR, version = VARCHAR}}
  func.func @main() {
    %1 = dbq.scan  {pushdown = ["(sic >= CAST(6000 AS INTEGER)) AND (sic <= CAST(6999 AS INTEGER))"], rows = 17227.0 : f64, table_identifier = "sub", total_rows = 86135.0 : f64} strategy = full columns: {adsh => @s::@adsh({type = VARCHAR}), cik => @s::@cik({type = INTEGER}), sic => @s::@sic({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["stmt = 'EQ'"], rows = 1600134.0 : f64, table_identifier = "pre", total_rows = 9600799.0 : f64} strategy = full columns: {adsh => @p::@adsh({type = VARCHAR}), stmt => @p::@stmt({type = VARCHAR}), tag => @p::@tag({type = VARCHAR}), version => @p::@version({type = VARCHAR})}
    %10 = dbq.join inner %1, %3  on [@s::@adsh] = [@p::@adsh] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %0 = dbq.scan  {pushdown = ["(uom = 'shares') AND (value IS NOT NULL)"], rows = 336768.0 : f64, table_identifier = "num", total_rows = 39401761.0 : f64} strategy = full columns: {adsh => @n::@adsh({type = VARCHAR}), tag => @n::@tag({type = VARCHAR}), uom => @n::@uom({type = VARCHAR}), value => @n::@value({type = DECIMAL(28,4)}), version => @n::@version({type = VARCHAR})}
    %11 = dbq.join inner %10, %0  on [@p::@adsh,@p::@tag,@p::@version] = [@n::@adsh,@n::@tag,@n::@version] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8]}
    %2 = dbq.scan  {pushdown = ["abstract = CAST(0 AS INTEGER)"], rows = 1070662.0 : f64, table_identifier = "tag", total_rows = 1070662.0 : f64} strategy = full columns: {abstract => @t::@abstract({type = INTEGER}), tag => @t::@tag({type = VARCHAR}), tlabel => @t::@tlabel({type = VARCHAR}), version => @t::@version({type = VARCHAR})}
    %9 = dbq.join inner %11, %2  on [@n::@tag,@n::@version] = [@t::@tag,@t::@version] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8]}
    %7 = dbq.aggregate %9 [] computes : [@out::@sic({type = INTEGER}),@out::@tlabel({type = VARCHAR}),@out::@stmt({type = VARCHAR}),@out::@num_companies({type = BIGINT}),@out::@total_value({type = DECIMAL(38,4)}),@out::@avg_value({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection sic : INTEGER
      duck.projection tlabel : VARCHAR
      duck.projection stmt : VARCHAR
      duck.projection num_companies : BIGINT
      duck.projection total_value : DECIMAL(38,4)
      duck.projection avg_value : DOUBLE
      duck.filter (count(DISTINCT cik) >= CAST(2 AS BIGINT)) : BOOLEAN
      duck.aggregate @s::@sic : INTEGER
      duck.aggregate @t::@tlabel : VARCHAR
      duck.aggregate @p::@stmt : VARCHAR
      duck.aggregate count(DISTINCT @s::@cik) : BIGINT
      duck.aggregate sum(@n::@value) : DECIMAL(38,4)
      duck.aggregate avg(@n::@value) : DOUBLE
      tuples.return
    }
    dbq.result %7 [@out::@sic,@out::@tlabel,@out::@stmt,@out::@num_companies,@out::@total_value,@out::@avg_value] => ["sic", "tlabel", "stmt", "num_companies", "total_value", "avg_value"] {result_id = 0 : i32, workers = 12}
    return
  }
}
