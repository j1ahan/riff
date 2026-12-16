module {
  dbq.table @call_center {columns = {cc_call_center_sk = INTEGER, cc_county = VARCHAR}}
  dbq.table @catalog_returns {columns = {cr_order_number = INTEGER}}
  dbq.table @catalog_sales {columns = {cs_call_center_sk = INTEGER, cs_ext_ship_cost = DECIMAL, cs_net_profit = DECIMAL, cs_order_number = INTEGER, cs_ship_addr_sk = INTEGER, cs_ship_date_sk = INTEGER, cs_warehouse_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_state = VARCHAR}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_order_number => @__correlated_sq_1::@cs_order_number({type = INTEGER}), cs_warehouse_sk => @__correlated_sq_1::@cs_warehouse_sk({type = INTEGER})}
    %1 = dbq.scan  {table_identifier = "catalog_returns", total_rows = 1439749.0 : f64} strategy = full columns: {cr_order_number => @__correlated_sq_2::@cr_order_number({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["cc_county IN ([Utf8('Ziebach County'), Utf8('Walker County'), Utf8('Williamson County'), Utf8('Walker County'), Utf8('Ziebach County')])"], rows = 5.0 : f64, table_identifier = "call_center", total_rows = 24.0 : f64} strategy = full columns: {cc_call_center_sk => @call_center::@cc_call_center_sk({type = INTEGER}), cc_county => @call_center::@cc_county({type = VARCHAR})}
    %3 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_call_center_sk => @cs1::@cs_call_center_sk({type = INTEGER}), cs_ext_ship_cost => @cs1::@cs_ext_ship_cost({type = DECIMAL}), cs_net_profit => @cs1::@cs_net_profit({type = DECIMAL}), cs_order_number => @cs1::@cs_order_number({type = INTEGER}), cs_ship_addr_sk => @cs1::@cs_ship_addr_sk({type = INTEGER}), cs_ship_date_sk => @cs1::@cs_ship_date_sk({type = INTEGER}), cs_warehouse_sk => @cs1::@cs_warehouse_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["ca_state = Utf8('WA')"], rows = 50000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %5 = dbq.scan  {pushdown = ["(d_date >= Date32('2002-02-01')) AND (d_date <= Date32('2002-04-02'))"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %6 = dbq.join inner %5, %3  on [@date_dim::@d_date_sk] = [@cs1::@cs_ship_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 14401261.0 : f64}
    %7 = dbq.join inner %4, %6  on [@customer_address::@ca_address_sk] = [@cs1::@cs_ship_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2880252.0 : f64}
    %8 = dbq.join inner %2, %7  on [@call_center::@cc_call_center_sk] = [@cs1::@cs_call_center_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 600052.0 : f64}
    %9 = dbq.fence %8 computes : [@t7::@c0({type = INTEGER}),@t7::@c1({type = INTEGER}),@t7::@c2({type = DECIMAL}),@t7::@c3({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @cs1::@cs_warehouse_sk : INTEGER
      duck.projection @cs1::@cs_order_number : INTEGER
      duck.projection @cs1::@cs_ext_ship_cost : DECIMAL
      duck.projection @cs1::@cs_net_profit : DECIMAL
      tuples.return
    }
    %10 = dbq.fence %9, %0 computes : [@t6::@c0({type = INTEGER}),@t6::@c1({type = DECIMAL}),@t6::@c2({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t7::@c1 : INTEGER
      duck.projection @t7::@c2 : DECIMAL
      duck.projection @t7::@c3 : DECIMAL
      duck.join leftsemi LeftSemi Join: cs1.cs_order_number = __correlated_sq_1.cs_order_number Filter: cs1.cs_warehouse_sk != __correlated_sq_1.cs_warehouse_sk : VARCHAR
      tuples.return
    }
    %11 = dbq.fence %10, %1 computes : [@out::@order_count({type = BIGINT}),@out::@total_shipping_cost({type = DECIMAL}),@out::@total_net_profit({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection order count : BIGINT
      duck.projection total shipping cost : DECIMAL
      duck.projection total net profit : DECIMAL
      duck.sort Sort: count(DISTINCT cs1.cs_order_number) AS order count ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection count(DISTINCT cs1.cs_order_number) AS order count : BIGINT
      duck.projection sum(cs1.cs_ext_ship_cost) AS total shipping cost : DECIMAL
      duck.projection sum(cs1.cs_net_profit) AS total net profit : DECIMAL
      duck.projection count(DISTINCT cs1.cs_order_number) : BIGINT
      duck.projection count(alias1) AS count(DISTINCT cs1.cs_order_number) : BIGINT
      duck.projection sum(alias2) AS sum(cs1.cs_ext_ship_cost) : DECIMAL
      duck.projection sum(alias3) AS sum(cs1.cs_net_profit) : DECIMAL
      duck.aggregate count(alias1) : BIGINT
      duck.aggregate sum(alias2) : DECIMAL
      duck.aggregate sum(alias3) : DECIMAL
      duck.aggregate @t6::@c0 AS alias1 : INTEGER
      duck.aggregate sum(@t6::@c1) AS alias2 : DECIMAL
      duck.aggregate sum(@t6::@c2) AS alias3 : DECIMAL
      duck.join leftanti LeftAnti Join: cs1.cs_order_number = __correlated_sq_2.cr_order_number : VARCHAR
      tuples.return
    }
    dbq.result %11 [@out::@order_count,@out::@total_shipping_cost,@out::@total_net_profit] => ["order_count", "total_shipping_cost", "total_net_profit"] {result_id = 0 : i32, workers = 8}
    return
  }
}
