module {
  dbq.table @num {columns = {adsh = VARCHAR, ddate = INTEGER, tag = VARCHAR, uom = VARCHAR, value = DECIMAL, version = VARCHAR}}
  dbq.table @pre {columns = {adsh = VARCHAR, tag = VARCHAR, version = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(uom = Utf8('USD')) AND (ddate >= Int32(20230101)) AND (ddate <= Int32(20241231))"], table_identifier = "num", total_rows = 39401761.0 : f64} strategy = full columns: {adsh => @n::@adsh({type = VARCHAR}), ddate => @n::@ddate({type = INTEGER}), tag => @n::@tag({type = VARCHAR}), uom => @n::@uom({type = VARCHAR}), value => @n::@value({type = DECIMAL}), version => @n::@version({type = VARCHAR})}
    %1 = dbq.scan  {table_identifier = "pre", total_rows = 9600799.0 : f64} strategy = full columns: {adsh => @p::@adsh({type = VARCHAR}), tag => @p::@tag({type = VARCHAR}), version => @p::@version({type = VARCHAR})}
    %2 = dbq.fence %0, %1 computes : [@out::@tag({type = VARCHAR}),@out::@version({type = VARCHAR}),@out::@cnt({type = BIGINT}),@out::@total({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: cnt DESC NULLS FIRST, n.tag ASC NULLS LAST, n.version ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection n.tag : VARCHAR
      duck.projection n.version : VARCHAR
      duck.projection count(Int64(1)) AS count(*) AS cnt : BIGINT
      duck.projection sum(n.value) AS total : DECIMAL
      duck.filter Filter: count(Int64(1)) > Int64(10) : VARCHAR
      duck.aggregate @n::@tag : VARCHAR
      duck.aggregate @n::@version : VARCHAR
      duck.aggregate count(Int64(1)) : BIGINT
      duck.aggregate sum(@n::@value) : DECIMAL
      duck.projection @n::@tag : VARCHAR
      duck.projection @n::@version : VARCHAR
      duck.projection @n::@value : DECIMAL
      duck.filter Filter: p.adsh IS NULL : VARCHAR
      duck.projection @n::@tag : VARCHAR
      duck.projection @n::@version : VARCHAR
      duck.projection @n::@value : DECIMAL
      duck.projection @p::@adsh : VARCHAR
      duck.join left Left Join: n.tag = p.tag, n.version = p.version, n.adsh = p.adsh : VARCHAR
      tuples.return
    }
    dbq.result %2 [@out::@tag,@out::@version,@out::@cnt,@out::@total] => ["tag", "version", "cnt", "total"] {result_id = 0 : i32, workers = 8}
    return
  }
}
