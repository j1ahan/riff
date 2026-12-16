module {
  dbq.table @num {columns = {adsh = VARCHAR, ddate = INTEGER, tag = VARCHAR, uom = VARCHAR, value = DECIMAL, version = VARCHAR}}
  dbq.table @pre {columns = {adsh = VARCHAR, tag = VARCHAR, version = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(ddate >= 20230101) AND (ddate <= 20241231) AND (uom = 'USD')"], rows = 12787782.0 : f64, table_identifier = "num", total_rows = 39402336.0 : f64, pg_access = "seq"} strategy = full columns: {adsh => @n::@adsh({type = VARCHAR}), ddate => @n::@ddate({type = INTEGER}), tag => @n::@tag({type = VARCHAR}), uom => @n::@uom({type = VARCHAR}), value => @n::@value({type = DECIMAL}), version => @n::@version({type = VARCHAR})}
    %1 = dbq.scan  {rows = 9601917.0 : f64, table_identifier = "pre", total_rows = 9601917.0 : f64, pg_access = "seq", pg_indexes = "pre_pkey on (adsh report line)"} strategy = full columns: {adsh => @p::@adsh({type = VARCHAR}), tag => @p::@tag({type = VARCHAR}), version => @p::@version({type = VARCHAR})}
    %2 = dbq.fence %0, %1 computes : [@out::@tag({type = VARCHAR}),@out::@version({type = VARCHAR}),@out::@cnt({type = BIGINT}),@out::@total({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @n::@tag : VARCHAR
      duck.aggregate @n::@version : VARCHAR
      duck.aggregate count(*) : BIGINT
      duck.aggregate sum@n::@value : DECIMAL
      duck.having count(*) > 10 : BOOLEAN
      duck.join anti @n::@adsh = @p::@adsh : BOOLEAN
      duck.join anti @n::@tag = @p::@tag : BOOLEAN
      duck.join anti @n::@version = @p::@version : BOOLEAN
      tuples.return
    } attributes {pg_method = "merge", pg_build = "right"}
    dbq.result %2 [@out::@tag,@out::@version,@out::@cnt,@out::@total] => ["tag", "version", "cnt", "total"] {result_id = 0 : i32, workers = 2}
    return
  }
}
