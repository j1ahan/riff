module {
  dbq.table @lineitem {columns = {l_discount = DECIMAL(12,2), l_extendedprice = DECIMAL(12,2), l_linestatus = VARCHAR, l_quantity = DECIMAL(12,2), l_returnflag = VARCHAR, l_shipdate = DATE, l_tax = DECIMAL(12,2)}}
  func.func @main() {
    %0 = dbq.scan  {rows = 12000000.0 : f64, table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL(12,2)}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL(12,2)}), l_linestatus => @lineitem::@l_linestatus({type = VARCHAR}), l_quantity => @lineitem::@l_quantity({type = DECIMAL(12,2)}), l_returnflag => @lineitem::@l_returnflag({type = VARCHAR}), l_shipdate => @lineitem::@l_shipdate({type = DATE}), l_tax => @lineitem::@l_tax({type = DECIMAL(12,2)})}
    %1 = dbq.aggregate %0 [] computes : [@out::@l_returnflag({type = VARCHAR}),@out::@l_linestatus({type = VARCHAR}),@out::@sum_qty({type = DECIMAL(38,2)}),@out::@sum_base_price({type = DECIMAL(38,2)}),@out::@sum_disc_price({type = DECIMAL(38,4)}),@out::@sum_charge({type = DECIMAL(38,6)}),@out::@avg_qty({type = DOUBLE}),@out::@avg_price({type = DOUBLE}),@out::@avg_disc({type = DOUBLE}),@out::@count_order({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection l_returnflag : VARCHAR
      duck.projection l_linestatus : VARCHAR
      duck.projection sum_qty : DECIMAL(38,2)
      duck.projection sum_base_price : DECIMAL(38,2)
      duck.projection sum_disc_price : DECIMAL(38,4)
      duck.projection sum_charge : DECIMAL(38,6)
      duck.projection avg_qty : DOUBLE
      duck.projection avg_price : DOUBLE
      duck.projection avg_disc : DOUBLE
      duck.projection count_order : BIGINT
      duck.aggregate @lineitem::@l_returnflag : VARCHAR
      duck.aggregate @lineitem::@l_linestatus : VARCHAR
      duck.aggregate sum(@lineitem::@l_quantity) : DECIMAL(38,2)
      duck.aggregate sum(@lineitem::@l_extendedprice) : DECIMAL(38,2)
      duck.aggregate sum((@lineitem::@l_extendedprice * (CAST(1 AS DECIMAL(13,2)) - @lineitem::@l_discount))) : DECIMAL(38,4)
      duck.aggregate sum(((@lineitem::@l_extendedprice * (CAST(1 AS DECIMAL(13,2)) - @lineitem::@l_discount)) * (CAST(1 AS DECIMAL(13,2)) + @lineitem::@l_tax))) : DECIMAL(38,6)
      duck.aggregate avg(@lineitem::@l_quantity) : DOUBLE
      duck.aggregate avg(@lineitem::@l_extendedprice) : DOUBLE
      duck.aggregate avg(@lineitem::@l_discount) : DOUBLE
      duck.aggregate count_star() : BIGINT
      duck.filter (CAST(@lineitem::@l_shipdate AS TIMESTAMP) <= ('1998-12-01'::DATE - '74 days'::INTERVAL)) : BOOLEAN
      tuples.return
    }
    dbq.result %1 [@out::@l_returnflag,@out::@l_linestatus,@out::@sum_qty,@out::@sum_base_price,@out::@sum_disc_price,@out::@sum_charge,@out::@avg_qty,@out::@avg_price,@out::@avg_disc,@out::@count_order] => ["l_returnflag", "l_linestatus", "sum_qty", "sum_base_price", "sum_disc_price", "sum_charge", "avg_qty", "avg_price", "avg_disc", "count_order"] {result_id = 0 : i32, workers = 8}
    return
  }
}
