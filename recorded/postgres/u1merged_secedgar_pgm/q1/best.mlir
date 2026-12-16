module {
  dbq.table @pre {columns = {adsh = VARCHAR, rfile = VARCHAR, stmt = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {access_index = "pre_pkey", access = "index", pushdown = ["stmt IS NOT NULL"], rows = 9601277.0 : f64, table_identifier = "pre", total_rows = 9601917.0 : f64, pg_access = "seq", pg_indexes = "pre_pkey on (adsh report line)"} strategy = full columns: {adsh => @pre::@adsh({type = VARCHAR}), rfile => @pre::@rfile({type = VARCHAR}), stmt => @pre::@stmt({type = VARCHAR})}
    %1 = dbq.aggregate %0 [] computes : [@out::@stmt({type = VARCHAR}),@out::@rfile({type = VARCHAR}),@out::@cnt({type = BIGINT}),@out::@num_filings({type = BIGINT}),@out::@avg_line_num({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate stmt : VARCHAR
      duck.aggregate rfile : VARCHAR
      duck.aggregate count(*) : BIGINT
      duck.aggregate count(DISTINCT adsh) : BIGINT
      duck.aggregate avg(line) : DECIMAL
      tuples.return
    }
    dbq.result %1 [@out::@stmt,@out::@rfile,@out::@cnt,@out::@num_filings,@out::@avg_line_num] => ["stmt", "rfile", "cnt", "num_filings", "avg_line_num"] {result_id = 0 : i32, workers = 2}
    return
  }
}
