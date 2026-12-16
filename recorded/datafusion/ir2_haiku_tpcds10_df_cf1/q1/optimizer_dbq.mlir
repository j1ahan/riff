module {
  dbq.table @customer {columns = {c_customer_id = VARCHAR, c_customer_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @store {columns = {s_state = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_returns {columns = {sr_customer_sk = INTEGER, sr_fee = DECIMAL, sr_returned_date_sk = INTEGER, sr_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_customer_id => @customer::@c_customer_id({type = VARCHAR}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["d_year = Int32(2000)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["d_year = Int32(2000)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["s_state = Utf8('SD')"], rows = 21.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_state => @store::@s_state({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 2875432.0 : f64, table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_customer_sk => @store_returns::@sr_customer_sk({type = INTEGER}), sr_fee => @store_returns::@sr_fee({type = DECIMAL}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk({type = INTEGER}), sr_store_sk => @store_returns::@sr_store_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 2875432.0 : f64, table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_customer_sk => @store_returns_2::@sr_customer_sk({type = INTEGER}), sr_fee => @store_returns_2::@sr_fee({type = DECIMAL}), sr_returned_date_sk => @store_returns_2::@sr_returned_date_sk({type = INTEGER}), sr_store_sk => @store_returns_2::@sr_store_sk({type = INTEGER})}
    %6 = dbq.join inner %1, %4  on [@date_dim::@d_date_sk] = [@store_returns::@sr_returned_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 522544.0 : f64}
    %7 = dbq.fence %6 computes : [@t7::@c0({type = INTEGER}),@t7::@c1({type = INTEGER}),@t7::@c2({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: ctr1 : VARCHAR
      duck.subqueryalias SubqueryAlias: customer_total_return : VARCHAR
      duck.projection store_returns.sr_customer_sk AS ctr_customer_sk : INTEGER
      duck.projection store_returns.sr_store_sk AS ctr_store_sk : INTEGER
      duck.projection sum(store_returns.sr_fee) AS ctr_total_return : DECIMAL
      duck.aggregate @store_returns::@sr_customer_sk : INTEGER
      duck.aggregate @store_returns::@sr_store_sk : INTEGER
      duck.aggregate sum(@store_returns::@sr_fee) : DECIMAL
      duck.projection @store_returns::@sr_customer_sk : INTEGER
      duck.projection @store_returns::@sr_store_sk : INTEGER
      duck.projection @store_returns::@sr_fee : DECIMAL
      tuples.return
    } attributes {rows = 522544.0 : f64}
    %8 = dbq.join inner %3, %7  on [@store::@s_store_sk] = [@t7::@c1] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %9 = dbq.join inner %8, %0  on [@t7::@c0] = [@customer::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %10 = dbq.fence %9 computes : [@t6::@c0({type = INTEGER}),@t6::@c1({type = DECIMAL}),@t6::@c2({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t7::@c1 : INTEGER
      duck.projection @t7::@c2 : DECIMAL
      duck.projection @customer::@c_customer_id : VARCHAR
      tuples.return
    }
    %11 = dbq.join inner %2, %5  on [@date_dim_2::@d_date_sk] = [@store_returns_2::@sr_returned_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 522544.0 : f64}
    %12 = dbq.fence %11 computes : [@t8::@c0({type = DECIMAL}),@t8::@c1({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_1 : VARCHAR
      duck.projection CAST(CAST(avg(ctr2.ctr_total_return) AS Float64) * Float64(1.2) AS Decimal128(30, 15)) : DECIMAL
      duck.projection ctr2.ctr_store_sk : INTEGER
      duck.aggregate ctr2.ctr_store_sk : INTEGER
      duck.aggregate avg(ctr2.ctr_total_return) : DECIMAL
      duck.subqueryalias SubqueryAlias: ctr2 : VARCHAR
      duck.subqueryalias SubqueryAlias: customer_total_return : VARCHAR
      duck.projection store_returns.sr_store_sk AS ctr_store_sk : INTEGER
      duck.projection sum(store_returns.sr_fee) AS ctr_total_return : DECIMAL
      duck.aggregate @store_returns_2::@sr_customer_sk : INTEGER
      duck.aggregate @store_returns_2::@sr_store_sk : INTEGER
      duck.aggregate sum(@store_returns_2::@sr_fee) : DECIMAL
      duck.projection @store_returns_2::@sr_customer_sk : INTEGER
      duck.projection @store_returns_2::@sr_store_sk : INTEGER
      duck.projection @store_returns_2::@sr_fee : DECIMAL
      tuples.return
    }
    %13 = dbq.fence %10, %12 computes : [@out::@c_customer_id({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: customer.c_customer_id ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection @t6::@c2 : VARCHAR
      duck.join inner Inner Join: ctr1.ctr_store_sk = __scalar_sq_1.ctr_store_sk Filter: CAST(ctr1.ctr_total_return AS Decimal128(30, 15)) > __scalar_sq_1.avg(ctr2.ctr_total_return) * Float64(1.2) : VARCHAR
      tuples.return
    }
    dbq.result %13 [@out::@c_customer_id] => ["c_customer_id"] {result_id = 0 : i32, workers = 8}
    return
  }
}
