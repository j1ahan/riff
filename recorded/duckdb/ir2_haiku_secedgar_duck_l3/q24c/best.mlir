module {
  dbq.table @num {columns = {adsh = VARCHAR, ddate = INTEGER, tag = VARCHAR, uom = VARCHAR, value = DECIMAL(28,4), version = VARCHAR}}
  dbq.table @pre {columns = {adsh = VARCHAR, tag = VARCHAR, version = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {rows = 336768.0 : f64, table_identifier = "num", total_rows = 39401761.0 : f64} strategy = full columns: {adsh => @n::@adsh({type = VARCHAR}), ddate => @n::@ddate({type = INTEGER}), tag => @n::@tag({type = VARCHAR}), uom => @n::@uom({type = VARCHAR}), value => @n::@value({type = DECIMAL(28,4)}), version => @n::@version({type = VARCHAR})}
    %1 = dbq.scan  {rows = 9600799.0 : f64, table_identifier = "pre", total_rows = 9600799.0 : f64} strategy = full columns: {adsh => @p::@adsh({type = VARCHAR}), tag => @p::@tag({type = VARCHAR}), version => @p::@version({type = VARCHAR})}
    %2 = dbq.fence %0, %1 computes : [@out::@tag({type = VARCHAR}),@out::@version({type = VARCHAR}),@out::@cnt({type = BIGINT}),@out::@total({type = DECIMAL(38,4)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection tag : VARCHAR
      duck.projection version : VARCHAR
      duck.projection cnt : BIGINT
      duck.projection total : DECIMAL(38,4)
      duck.filter (count_star() > CAST(10 AS BIGINT)) : BOOLEAN
      duck.aggregate @n::@tag : VARCHAR
      duck.aggregate @n::@version : VARCHAR
      duck.aggregate count_star() : BIGINT
      duck.aggregate sum(@n::@value) : DECIMAL(38,4)
      duck.filter (@n::@uom = CAST('USD' AS VARCHAR)) : BOOLEAN
      duck.filter (@n::@ddate >= CAST(20230101 AS INTEGER)) : BOOLEAN
      duck.filter (@n::@value IS NOT NULL) : BOOLEAN
      duck.filter (@p::@adsh IS NULL) : BOOLEAN
      duck.filter (@n::@ddate <= CAST(20241231 AS INTEGER)) : BOOLEAN
      duck.comparison_join left (@n::@tag = @p::@tag) : BOOLEAN
      duck.comparison_join left (@n::@version = @p::@version) : BOOLEAN
      duck.comparison_join left (@n::@adsh = @p::@adsh) : BOOLEAN
      tuples.return
    }
    dbq.result %2 [@out::@tag,@out::@version,@out::@cnt,@out::@total] => ["tag", "version", "cnt", "total"] {result_id = 0 : i32, workers = 12}
    return
  }
}
