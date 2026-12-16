module {
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_state = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_category = VARCHAR, i_current_price = DECIMAL, i_item_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_item_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @a::@ca_address_sk({type = INTEGER}), ca_state => @a::@ca_state({type = VARCHAR})}
    %1 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @c::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @c::@c_customer_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d::@d_date_sk({type = INTEGER}), d_month_seq => @d::@d_month_seq({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(d_year = Int32(2002)) AND (d_moy = Int32(3)) AND (Boolean(true))"], table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_month_seq => @date_dim::@d_month_seq({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %4 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_category => @i::@i_category({type = VARCHAR}), i_current_price => @i::@i_current_price({type = DECIMAL}), i_item_sk => @i::@i_item_sk({type = INTEGER})}
    %5 = dbq.scan  {table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_category => @j::@i_category({type = VARCHAR}), i_current_price => @j::@i_current_price({type = DECIMAL})}
    %6 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @s::@ss_customer_sk({type = INTEGER}), ss_item_sk => @s::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @s::@ss_sold_date_sk({type = INTEGER})}
    %7 = dbq.fence %3 computes : [@t8::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_1 : VARCHAR
      duck.aggregate @date_dim::@d_month_seq : INTEGER
      tuples.return
    } attributes {rows = 31.0 : f64}
    %8 = dbq.join inner %0, %1  on [@a::@ca_address_sk] = [@c::@c_current_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 500000.0 : f64}
    %9 = dbq.join inner %8, %6  on [@c::@c_customer_sk] = [@s::@ss_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %10 = dbq.join inner %2, %9  on [@d::@d_date_sk] = [@s::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %11 = dbq.join inner %4, %10  on [@i::@i_item_sk] = [@s::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %12 = dbq.join inner %7, %11  on [@t8::@c0] = [@d::@d_month_seq] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %13 = dbq.fence %12 computes : [@t7::@c0({type = VARCHAR}),@t7::@c1({type = DECIMAL}),@t7::@c2({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @a::@ca_state : VARCHAR
      duck.projection @i::@i_current_price : DECIMAL
      duck.projection @i::@i_category : VARCHAR
      tuples.return
    }
    %14 = dbq.fence %5 computes : [@t9::@c0({type = DOUBLE}),@t9::@c1({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_2 : VARCHAR
      duck.projection CAST(avg(j.i_current_price) AS Float64) : DOUBLE
      duck.projection j.i_category : VARCHAR
      duck.aggregate @j::@i_category : VARCHAR
      duck.aggregate avg(@j::@i_current_price) : DECIMAL
      tuples.return
    }
    %15 = dbq.fence %13, %14 computes : [@out::@state({type = VARCHAR}),@out::@cnt({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection state : VARCHAR
      duck.projection cnt : BIGINT
      duck.sort Sort: cnt ASC NULLS LAST, a.ca_state ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection a.ca_state AS state : VARCHAR
      duck.projection count(Int64(1)) AS count(*) AS cnt : BIGINT
      duck.projection a.ca_state : VARCHAR
      duck.filter Filter: count(Int64(1)) >= Int64(10) : VARCHAR
      duck.aggregate @t7::@c0 : VARCHAR
      duck.aggregate count(Int64(1)) : BIGINT
      duck.projection @t7::@c0 : VARCHAR
      duck.filter Filter: CAST(i.i_current_price AS Decimal128(30, 15)) > CAST(Float64(1.2) * __scalar_sq_2.avg(j.i_current_price) AS Decimal128(30, 15)) : VARCHAR
      duck.projection @t7::@c0 : VARCHAR
      duck.projection @t7::@c1 : DECIMAL
      duck.projection @t9::@c0 : DOUBLE
      duck.join left Left Join: i.i_category = __scalar_sq_2.i_category : VARCHAR
      tuples.return
    }
    dbq.result %15 [@out::@state,@out::@cnt] => ["state", "cnt"] {result_id = 0 : i32, workers = 8}
    return
  }
}
