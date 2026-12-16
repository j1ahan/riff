module {
  dbq.table @customer {columns = {c_customer_id = VARCHAR, c_customer_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @store {columns = {s_state = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_returns {columns = {sr_customer_sk = INTEGER, sr_fee = DECIMAL(7,2), sr_returned_date_sk = INTEGER, sr_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 2875432.0 : f64, table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_customer_sk => @store_returns::@sr_customer_sk({type = INTEGER}), sr_fee => @store_returns::@sr_fee({type = DECIMAL(7,2)}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk({type = INTEGER}), sr_store_sk => @store_returns::@sr_store_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["d_year = CAST(2000 AS INTEGER)"], rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %2 = dbq.scan  {rows = 34.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_state => @store::@s_state({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_customer_id => @customer::@c_customer_id({type = VARCHAR}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER})}
    %4 = dbq.join inner %1, %0  on [@date_dim::@d_date_sk] = [@store_returns::@sr_returned_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 11218.0 : f64}
    %5 = dbq.fence %4 computes : [@t3::@c0({type = INTEGER}),@t3::@c1({type = INTEGER}),@t3::@c2({type = DECIMAL(38,2)}),@t4::@c0({type = INTEGER}),@t4::@c1({type = INTEGER}),@t5::@c0({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection ctr_customer_sk : INTEGER
      duck.projection ctr_store_sk : INTEGER
      duck.projection ctr_total_return : DECIMAL(38,2)
      duck.aggregate @store_returns::@sr_customer_sk : INTEGER
      duck.aggregate @store_returns::@sr_store_sk : INTEGER
      duck.aggregate sum(@store_returns::@sr_fee) : DECIMAL(38,2)
      tuples.return
    }
    %6 = dbq.fence %2, %3 computes : [@t12::@c0({type = VARCHAR}),@t28::@c0({type = INTEGER}),@t28::@c1({type = INTEGER}),@t28::@c2({type = DECIMAL(38,2)}),@t28::@c3({type = INTEGER}),@t28::@c4({type = VARCHAR}),@t28::@c5({type = INTEGER}),@t28::@c6({type = VARCHAR}),@t9::@c0({type = INTEGER}),@t9::@c1({type = INTEGER}),@t9::@c2({type = DECIMAL(38,2)}),@t35::@c0({type = INTEGER}),@t35::@c1({type = INTEGER}),@t35::@c2({type = DECIMAL(38,2)}),@t35::@c3({type = INTEGER}),@t35::@c4({type = VARCHAR}),@t35::@c5({type = INTEGER}),@t35::@c6({type = VARCHAR}),@t35::@c7({type = DOUBLE}),@t31::@c0({type = INTEGER}),@t33::@c0({type = INTEGER}),@t33::@c1({type = INTEGER}),@t33::@c2({type = DECIMAL(38,2)}),@t33::@c3({type = INTEGER}),@t33::@c4({type = VARCHAR}),@t33::@c5({type = INTEGER}),@t33::@c6({type = VARCHAR}),@t34::@c0({type = INTEGER}),@t34::@c1({type = INTEGER}),@t34::@c2({type = DECIMAL(38,2)}),@t34::@c3({type = INTEGER}),@t34::@c4({type = VARCHAR}),@t34::@c5({type = INTEGER}),@t34::@c6({type = VARCHAR}),@t34::@c7({type = DOUBLE}),@t30::@c0({type = INTEGER}),@t30::@c1({type = INTEGER}),@t30::@c2({type = DECIMAL(38,2)}),@t30::@c3({type = INTEGER}),@t30::@c4({type = VARCHAR}),@t30::@c5({type = INTEGER}),@t30::@c6({type = VARCHAR}),@t19::@c0({type = DOUBLE}),@t19::@c1({type = INTEGER}),@t20::@c0({type = INTEGER}),@t21::@c0({type = DOUBLE}),@t18::@c0({type = INTEGER}),@t18::@c1({type = INTEGER}),@t18::@c2({type = DECIMAL(38,2)}),@t25::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection c_customer_id : VARCHAR
      duck.filter (CAST(ctr_total_return AS DOUBLE) > SUBQUERY) : BOOLEAN
      duck.projection #[9.0] : INTEGER
      duck.projection #[9.1] : INTEGER
      duck.projection #[9.2] : DECIMAL(38,2)
      duck.projection @store::@s_store_sk : INTEGER
      duck.projection @store::@s_state : VARCHAR
      duck.projection @customer::@c_customer_sk : INTEGER
      duck.projection @customer::@c_customer_id : VARCHAR
      duck.filter (@store::@s_store_sk = ctr_store_sk) : BOOLEAN
      duck.filter (@store::@s_state = CAST('SD' AS VARCHAR)) : BOOLEAN
      duck.filter (ctr_customer_sk = @customer::@c_customer_sk) : BOOLEAN
      duck.projection #[34.0] : INTEGER
      duck.projection #[34.1] : INTEGER
      duck.projection #[34.2] : DECIMAL(38,2)
      duck.projection #[34.3] : INTEGER
      duck.projection #[34.4] : VARCHAR
      duck.projection #[34.5] : INTEGER
      duck.projection #[34.6] : VARCHAR
      duck.projection #[34.7] : DOUBLE
      duck.aggregate #[9.1] : INTEGER
      duck.projection #[30.0] : INTEGER
      duck.projection #[30.1] : INTEGER
      duck.projection #[30.2] : DECIMAL(38,2)
      duck.projection #[30.3] : INTEGER
      duck.projection #[30.4] : VARCHAR
      duck.projection #[30.5] : INTEGER
      duck.projection #[30.6] : VARCHAR
      duck.projection #[19.0] : DOUBLE
      duck.comparison_join inner (ctr_store_sk IS NOT DISTINCT FROM ctr_store_sk) : BOOLEAN
      duck.projection (avg(ctr_total_return) * CAST(1.2 AS DOUBLE)) : DOUBLE
      duck.projection ctr_store_sk : INTEGER
      duck.aggregate ctr_store_sk : INTEGER
      duck.aggregate avg(ctr_total_return) : DOUBLE
      duck.comparison_join semi (ctr_store_sk = ctr_store_sk) : BOOLEAN
      tuples.return
    }
    %7 = dbq.fence %5, %6 computes : [@out::@ctr_customer_sk({type = INTEGER}),@out::@ctr_store_sk({type = INTEGER}),@out::@ctr_total_return({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    dbq.result %7 [@out::@ctr_customer_sk,@out::@ctr_store_sk,@out::@ctr_total_return] => ["ctr_customer_sk", "ctr_store_sk", "ctr_total_return"] {result_id = 0 : i32, workers = 8}
    return
  }
}
