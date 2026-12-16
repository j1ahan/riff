module {
  dbq.table @lineitem {columns = {l_discount = DECIMAL, l_extendedprice = DECIMAL, l_linestatus = VARCHAR, l_quantity = DECIMAL, l_returnflag = VARCHAR, l_shipdate = DATE, l_tax = DECIMAL}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["l_shipdate <= Date32('1998-09-18')"], table_identifier = "lineitem", total_rows = 60000000.0 : f64} strategy = full columns: {l_discount => @lineitem::@l_discount({type = DECIMAL}), l_extendedprice => @lineitem::@l_extendedprice({type = DECIMAL}), l_linestatus => @lineitem::@l_linestatus({type = VARCHAR}), l_quantity => @lineitem::@l_quantity({type = DECIMAL}), l_returnflag => @lineitem::@l_returnflag({type = VARCHAR}), l_shipdate => @lineitem::@l_shipdate({type = DATE}), l_tax => @lineitem::@l_tax({type = DECIMAL})}
    %1 = dbq.aggregate %0 [] computes : [@out::@l_returnflag({type = VARCHAR}),@out::@l_linestatus({type = VARCHAR}),@out::@sum_qty({type = DECIMAL}),@out::@sum_base_price({type = DECIMAL}),@out::@sum_disc_price({type = DECIMAL}),@out::@sum_charge({type = DECIMAL}),@out::@avg_qty({type = DECIMAL}),@out::@avg_price({type = DECIMAL}),@out::@avg_disc({type = DECIMAL}),@out::@count_order({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: lineitem.l_returnflag ASC NULLS LAST, lineitem.l_linestatus ASC NULLS LAST : VARCHAR
      duck.projection lineitem.l_returnflag : VARCHAR
      duck.projection lineitem.l_linestatus : VARCHAR
      duck.projection sum(lineitem.l_quantity) AS sum_qty : DECIMAL
      duck.projection sum(lineitem.l_extendedprice) AS sum_base_price : DECIMAL
      duck.projection sum(lineitem.l_extendedprice * Int64(1) - lineitem.l_discount) AS sum_disc_price : DECIMAL
      duck.projection sum(lineitem.l_extendedprice * Int64(1) - lineitem.l_discount * Int64(1) + lineitem.l_tax) AS sum_charge : DECIMAL
      duck.projection avg(lineitem.l_quantity) AS avg_qty : DECIMAL
      duck.projection avg(lineitem.l_extendedprice) AS avg_price : DECIMAL
      duck.projection avg(lineitem.l_discount) AS avg_disc : DECIMAL
      duck.projection count(Int64(1)) AS count(*) AS count_order : BIGINT
      duck.aggregate @lineitem::@l_returnflag : VARCHAR
      duck.aggregate @lineitem::@l_linestatus : VARCHAR
      duck.aggregate sum(@lineitem::@l_quantity) : DECIMAL
      duck.aggregate sum(@lineitem::@l_extendedprice) : DECIMAL
      duck.aggregate sum(__common_expr_1) AS sum(lineitem.l_extendedprice * Int64(1) - lineitem.l_discount) : DECIMAL
      duck.aggregate sum(__common_expr_1 * (Decimal128(Some(1),20,0) + @lineitem::@l_tax)) AS sum(lineitem.l_extendedprice * Int64(1) - lineitem.l_discount * Int64(1) + lineitem.l_tax) : DECIMAL
      duck.aggregate avg(@lineitem::@l_quantity) : DECIMAL
      duck.aggregate avg(@lineitem::@l_extendedprice) : DECIMAL
      duck.aggregate avg(@lineitem::@l_discount) : DECIMAL
      duck.aggregate count(Int64(1)) : BIGINT
      duck.projection @lineitem::@l_extendedprice * (Decimal128(Some(1),20,0) - @lineitem::@l_discount) AS __common_expr_1 : DECIMAL
      duck.projection @lineitem::@l_quantity : DECIMAL
      duck.projection @lineitem::@l_extendedprice : DECIMAL
      duck.projection @lineitem::@l_discount : DECIMAL
      duck.projection @lineitem::@l_tax : DECIMAL
      duck.projection @lineitem::@l_returnflag : VARCHAR
      duck.projection @lineitem::@l_linestatus : VARCHAR
      tuples.return
    }
    dbq.result %1 [@out::@l_returnflag,@out::@l_linestatus,@out::@sum_qty,@out::@sum_base_price,@out::@sum_disc_price,@out::@sum_charge,@out::@avg_qty,@out::@avg_price,@out::@avg_disc,@out::@count_order] => ["l_returnflag", "l_linestatus", "sum_qty", "sum_base_price", "sum_disc_price", "sum_charge", "avg_qty", "avg_price", "avg_disc", "count_order"] {result_id = 0 : i32, workers = 7}
    return
  }
}
