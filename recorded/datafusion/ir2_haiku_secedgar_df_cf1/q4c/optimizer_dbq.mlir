module {
  dbq.table @num {columns = {adsh = VARCHAR, tag = VARCHAR, uom = VARCHAR, value = DECIMAL, version = VARCHAR}}
  dbq.table @pre {columns = {adsh = VARCHAR, stmt = VARCHAR, tag = VARCHAR, version = VARCHAR}}
  dbq.table @sub {columns = {adsh = VARCHAR, cik = INTEGER, sic = INTEGER}}
  dbq.table @tag {columns = {abstract = INTEGER, tag = VARCHAR, tlabel = VARCHAR, version = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["uom = Utf8('shares')"], rows = 7880353.0 : f64, table_identifier = "num", total_rows = 39401761.0 : f64} strategy = full columns: {adsh => @n::@adsh({type = VARCHAR}), tag => @n::@tag({type = VARCHAR}), uom => @n::@uom({type = VARCHAR}), value => @n::@value({type = DECIMAL}), version => @n::@version({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["stmt = Utf8('EQ')"], rows = 1920160.0 : f64, table_identifier = "pre", total_rows = 9600799.0 : f64} strategy = full columns: {adsh => @p::@adsh({type = VARCHAR}), stmt => @p::@stmt({type = VARCHAR}), tag => @p::@tag({type = VARCHAR}), version => @p::@version({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["(sic >= Int32(6000)) AND (sic <= Int32(6999))"], rows = 9787.0 : f64, table_identifier = "sub", total_rows = 86135.0 : f64} strategy = full columns: {adsh => @s::@adsh({type = VARCHAR}), cik => @s::@cik({type = INTEGER}), sic => @s::@sic({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["abstract = Int32(0)"], rows = 1070662.0 : f64, table_identifier = "tag", total_rows = 1070662.0 : f64} strategy = full columns: {abstract => @t::@abstract({type = INTEGER}), tag => @t::@tag({type = VARCHAR}), tlabel => @t::@tlabel({type = VARCHAR}), version => @t::@version({type = VARCHAR})}
    %4 = dbq.join inner %2, %0  on [@s::@adsh] = [@n::@adsh] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 9787.0 : f64}
    %5 = dbq.join inner %4, %3  on [@n::@tag,@n::@version] = [@t::@tag,@t::@version] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 9787.0 : f64}
    %6 = dbq.join inner %5, %1  on [@n::@adsh,@n::@tag,@n::@version] = [@p::@adsh,@p::@tag,@p::@version] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 9787.0 : f64}
    %7 = dbq.aggregate %6 [] computes : [@out::@sic({type = INTEGER}),@out::@tlabel({type = VARCHAR}),@out::@stmt({type = VARCHAR}),@out::@num_companies({type = BIGINT}),@out::@total_value({type = DECIMAL}),@out::@avg_value({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: total_value DESC NULLS FIRST, s.sic ASC NULLS LAST, t.tlabel ASC NULLS LAST, fetch=500 : VARCHAR
      duck.projection s.sic : INTEGER
      duck.projection t.tlabel : VARCHAR
      duck.projection p.stmt : VARCHAR
      duck.projection count(DISTINCT s.cik) AS num_companies : BIGINT
      duck.projection sum(n.value) AS total_value : DECIMAL
      duck.projection avg(n.value) AS avg_value : DECIMAL
      duck.filter Filter: count(DISTINCT s.cik) >= Int64(2) : VARCHAR
      duck.aggregate @s::@sic : INTEGER
      duck.aggregate @t::@tlabel : VARCHAR
      duck.aggregate @p::@stmt : VARCHAR
      duck.aggregate count(DISTINCT @s::@cik) : BIGINT
      duck.aggregate sum(@n::@value) : DECIMAL
      duck.aggregate avg(@n::@value) : DECIMAL
      duck.projection @n::@value : DECIMAL
      duck.projection @s::@cik : INTEGER
      duck.projection @s::@sic : INTEGER
      duck.projection @t::@tlabel : VARCHAR
      duck.projection @p::@stmt : VARCHAR
      tuples.return
    }
    dbq.result %7 [@out::@sic,@out::@tlabel,@out::@stmt,@out::@num_companies,@out::@total_value,@out::@avg_value] => ["sic", "tlabel", "stmt", "num_companies", "total_value", "avg_value"] {result_id = 0 : i32, workers = 8}
    return
  }
}
