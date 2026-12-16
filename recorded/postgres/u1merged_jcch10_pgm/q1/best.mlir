module {
  dbq.table @lineitem {columns = {l_linestatus = VARCHAR, l_returnflag = VARCHAR, l_shipdate = DATE}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["l_shipdate <= '1998-09-18 00:00:00' without time zone"], rows = 59243891.0 : f64, table_identifier = "lineitem", total_rows = 59993836.0 : f64, pg_access = "seq", pg_indexes = "lineitem_pkey on (l_orderkey l_linenumber)"} strategy = full columns: {l_linestatus => @lineitem::@l_linestatus({type = VARCHAR}), l_returnflag => @lineitem::@l_returnflag({type = VARCHAR}), l_shipdate => @lineitem::@l_shipdate({type = DATE})}
    %1 = dbq.aggregate %0 [] computes : [@out::@l_returnflag({type = VARCHAR}),@out::@l_linestatus({type = VARCHAR}),@out::@sum_qty({type = DECIMAL}),@out::@sum_base_price({type = DECIMAL}),@out::@sum_disc_price({type = DECIMAL}),@out::@sum_charge({type = DECIMAL}),@out::@avg_qty({type = DECIMAL}),@out::@avg_price({type = DECIMAL}),@out::@avg_disc({type = DECIMAL}),@out::@count_order({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate l_returnflag : VARCHAR
      duck.aggregate l_linestatus : VARCHAR
      duck.aggregate sum(l_quantity) : DECIMAL
      duck.aggregate sum(l_extendedprice) : DECIMAL
      duck.aggregate sum((l_extendedprice * ('1' - l_discount))) : DECIMAL
      duck.aggregate sum(((l_extendedprice * ('1' - l_discount)) * ('1' + l_tax))) : DECIMAL
      duck.aggregate avg(l_quantity) : DECIMAL
      duck.aggregate avg(l_extendedprice) : DECIMAL
      duck.aggregate avg(l_discount) : DECIMAL
      duck.aggregate count(*) : BIGINT
      tuples.return
    }
    dbq.result %1 [@out::@l_returnflag,@out::@l_linestatus,@out::@sum_qty,@out::@sum_base_price,@out::@sum_disc_price,@out::@sum_charge,@out::@avg_qty,@out::@avg_price,@out::@avg_disc,@out::@count_order] => ["l_returnflag", "l_linestatus", "sum_qty", "sum_base_price", "sum_disc_price", "sum_charge", "avg_qty", "avg_price", "avg_disc", "count_order"] {result_id = 0 : i32, workers = 2}
    return
  }
}
