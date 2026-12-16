module {
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_state = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_category = VARCHAR, i_current_price = DECIMAL(7,2), i_item_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_item_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  func.func @main() {
    %5 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_month_seq => @date_dim::@d_month_seq({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %7 = dbq.fence %5 computes : [@t27::@c0({type = INTEGER}),@t25::@c0({type = INTEGER}),@t25::@c1({type = BIGINT}),@t12::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection CASE  WHEN ((#[25.1] > 1)) THEN ('error'('More than one row returned by a subquery used as an expression - scalar subqueries can only return a single row.

Use 'SET scalar_subquery_error_on_multiple_rows=false' to revert to previous behavior of returning a random row.')) ELSE #[25.0] END : INTEGER
      duck.aggregate 'first'(#[12.0]) : INTEGER
      duck.aggregate count_star() : BIGINT
      duck.projection @date_dim::@d_month_seq : INTEGER
      duck.filter (@date_dim::@d_year = CAST(2002 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim::@d_moy = CAST(3 AS INTEGER)) : BOOLEAN
      tuples.return
    } attributes {rows = 1.0 : f64}
    %3 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d::@d_date_sk({type = INTEGER}), d_month_seq => @d::@d_month_seq({type = INTEGER})}
    %8 = dbq.join inner %7, %3  on [@t27::@c0] = [@d::@d_month_seq] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28.0 : f64}
    %2 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @s::@ss_customer_sk({type = INTEGER}), ss_item_sk => @s::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @s::@ss_sold_date_sk({type = INTEGER})}
    %9 = dbq.join inner %8, %2  on [@d::@d_date_sk] = [@s::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 11433.0 : f64}
    %1 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @c::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @c::@c_customer_sk({type = INTEGER})}
    %10 = dbq.join inner %9, %1  on [@s::@ss_customer_sk] = [@c::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 11098.0 : f64}
    %0 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @a::@ca_address_sk({type = INTEGER}), ca_state => @a::@ca_state({type = VARCHAR})}
    %11 = dbq.join inner %10, %0  on [@c::@c_current_addr_sk] = [@a::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 8272.0 : f64}
    %4 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_category => @i::@i_category({type = VARCHAR}), i_current_price => @i::@i_current_price({type = DECIMAL(7,2)}), i_item_sk => @i::@i_item_sk({type = INTEGER})}
    %12 = dbq.join inner %11, %4  on [@s::@ss_item_sk] = [@i::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8784.0 : f64}
    %6 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_category => @j::@i_category({type = VARCHAR}), i_current_price => @j::@i_current_price({type = DECIMAL(7,2)})}
    %13 = dbq.fence %12, %6 computes : [@out::@state({type = VARCHAR}),@out::@cnt({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection state : VARCHAR
      duck.projection cnt : BIGINT
      duck.filter (count_star() >= CAST(10 AS BIGINT)) : BOOLEAN
      duck.aggregate ca_state : VARCHAR
      duck.aggregate count_star() : BIGINT
      duck.filter (CAST(i_current_price AS DOUBLE) > (CAST(1.2 AS DOUBLE) * SUBQUERY)) : BOOLEAN
      duck.projection @a::@ca_address_sk : INTEGER
      duck.projection @a::@ca_state : VARCHAR
      duck.projection @c::@c_current_addr_sk : INTEGER
      duck.projection @c::@c_customer_sk : INTEGER
      duck.projection @s::@ss_customer_sk : INTEGER
      duck.projection @s::@ss_sold_date_sk : INTEGER
      duck.projection @s::@ss_item_sk : INTEGER
      duck.projection @d::@d_date_sk : INTEGER
      duck.projection @d::@d_month_seq : INTEGER
      duck.projection @i::@i_item_sk : INTEGER
      duck.projection @i::@i_current_price : DECIMAL(7,2)
      duck.projection @i::@i_category : VARCHAR
      duck.projection @t27::@c0 : INTEGER
      duck.projection #[37.0] : INTEGER
      duck.projection #[37.1] : VARCHAR
      duck.projection #[37.2] : INTEGER
      duck.projection #[37.3] : INTEGER
      duck.projection #[37.4] : INTEGER
      duck.projection #[37.5] : INTEGER
      duck.projection #[37.6] : INTEGER
      duck.projection #[37.7] : INTEGER
      duck.projection #[37.8] : INTEGER
      duck.projection #[37.9] : INTEGER
      duck.projection #[37.10] : DECIMAL(7,2)
      duck.projection #[37.11] : VARCHAR
      duck.projection #[37.12] : INTEGER
      duck.projection #[37.13] : DOUBLE
      duck.aggregate #[4.2] : VARCHAR
      duck.projection #[33.0] : INTEGER
      duck.projection #[33.1] : VARCHAR
      duck.projection #[33.2] : INTEGER
      duck.projection #[33.3] : INTEGER
      duck.projection #[33.4] : INTEGER
      duck.projection #[33.5] : INTEGER
      duck.projection #[33.6] : INTEGER
      duck.projection #[33.7] : INTEGER
      duck.projection #[33.8] : INTEGER
      duck.projection #[33.9] : INTEGER
      duck.projection #[33.10] : DECIMAL(7,2)
      duck.projection #[33.11] : VARCHAR
      duck.projection #[33.12] : INTEGER
      duck.projection #[19.0] : DOUBLE
      duck.comparison_join inner (i_category IS NOT DISTINCT FROM i_category) : BOOLEAN
      duck.projection avg(i_current_price) : DOUBLE
      duck.projection i_category : VARCHAR
      duck.aggregate @j::@i_category : VARCHAR
      duck.aggregate avg(@j::@i_current_price) : DOUBLE
      duck.comparison_join semi (@j::@i_category = i_category) : BOOLEAN
      tuples.return
    }
    dbq.result %13 [@out::@state,@out::@cnt] => ["state", "cnt"] {result_id = 0 : i32, workers = 8}
    return
  }
}
