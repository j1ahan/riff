module {
  dbq.table @pre {columns = {adsh = VARCHAR, line = INTEGER, rfile = VARCHAR, stmt = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["stmt IS NOT NULL"], table_identifier = "pre", total_rows = 9600799.0 : f64} strategy = full columns: {adsh => @pre::@adsh({type = VARCHAR}), line => @pre::@line({type = INTEGER}), rfile => @pre::@rfile({type = VARCHAR}), stmt => @pre::@stmt({type = VARCHAR})}
    %1 = dbq.aggregate %0 [] computes : [@out::@stmt({type = VARCHAR}),@out::@rfile({type = VARCHAR}),@out::@cnt({type = BIGINT}),@out::@num_filings({type = BIGINT}),@out::@avg_line_num({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: cnt DESC NULLS FIRST, pre.stmt ASC NULLS LAST, pre.rfile ASC NULLS LAST : VARCHAR
      duck.projection pre.stmt : VARCHAR
      duck.projection pre.rfile : VARCHAR
      duck.projection count(Int64(1)) AS count(*) AS cnt : BIGINT
      duck.projection count(DISTINCT pre.adsh) AS num_filings : BIGINT
      duck.projection avg(pre.line) AS avg_line_num : DOUBLE
      duck.aggregate @pre::@stmt : VARCHAR
      duck.aggregate @pre::@rfile : VARCHAR
      duck.aggregate count(Int64(1)) : BIGINT
      duck.aggregate count(DISTINCT @pre::@adsh) : BIGINT
      duck.aggregate avg(CAST(@pre::@line AS Float64)) : DOUBLE
      tuples.return
    }
    dbq.result %1 [@out::@stmt,@out::@rfile,@out::@cnt,@out::@num_filings,@out::@avg_line_num] => ["stmt", "rfile", "cnt", "num_filings", "avg_line_num"] {result_id = 0 : i32, workers = 8}
    return
  }
}
