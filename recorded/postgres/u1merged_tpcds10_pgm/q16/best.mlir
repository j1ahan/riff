module {
  dbq.table @call_center {columns = {cc_call_center_sk = INTEGER, cc_county = VARCHAR}}
  dbq.table @catalog_returns {columns = {cr_order_number = INTEGER}}
  dbq.table @catalog_sales {columns = {cs_call_center_sk = INTEGER, cs_ext_ship_cost = DECIMAL, cs_net_profit = DECIMAL, cs_order_number = INTEGER, cs_ship_addr_sk = INTEGER, cs_ship_date_sk = INTEGER, cs_warehouse_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_state = VARCHAR}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["cc_county = ANY ('{'Ziebach County','Walker County','Williamson County','Walker County','Ziebach County'}')"], rows = 21.0 : f64, table_identifier = "call_center", total_rows = 24.0 : f64, pg_access = "seq", pg_indexes = "call_center_pkey on (cc_call_center_sk)"} strategy = full columns: {cc_call_center_sk => @call_center::@cc_call_center_sk({type = INTEGER}), cc_county => @call_center::@cc_county({type = VARCHAR})}
    %1 = dbq.scan  {rows = 1439749.0 : f64, table_identifier = "catalog_returns", total_rows = 1439749.0 : f64, pg_access = "index_only", pg_index = "catalog_returns_pkey", pg_indexes = "catalog_returns_pkey on (cr_item_sk cr_order_number)"} strategy = full columns: {cr_order_number => @cr1::@cr_order_number({type = INTEGER})}
    %2 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "seq", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_call_center_sk => @cs1::@cs_call_center_sk({type = INTEGER}), cs_ext_ship_cost => @cs1::@cs_ext_ship_cost({type = DECIMAL}), cs_net_profit => @cs1::@cs_net_profit({type = DECIMAL}), cs_order_number => @cs1::@cs_order_number({type = INTEGER}), cs_ship_addr_sk => @cs1::@cs_ship_addr_sk({type = INTEGER}), cs_ship_date_sk => @cs1::@cs_ship_date_sk({type = INTEGER}), cs_warehouse_sk => @cs1::@cs_warehouse_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "index", pg_index = "catalog_sales_pkey", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_order_number => @cs2::@cs_order_number({type = INTEGER}), cs_warehouse_sk => @cs2::@cs_warehouse_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["ca_state = 'WA'"], rows = 2975.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "index", pg_index = "customer_address_pkey", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %5 = dbq.scan  {pushdown = ["(d_date >= '2002-02-01') AND (d_date <= '2002-04-02 00:00:00' without time zone)"], rows = 63.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %6 = dbq.join inner %5, %2  on [@date_dim::@d_date_sk] = [@cs1::@cs_ship_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12357.0 : f64, pg_method = "hash"}
    %7 = dbq.fence %6, %1 computes : [@t6::@c0({type = INTEGER}),@t6::@c1({type = DECIMAL}),@t6::@c2({type = DECIMAL}),@t6::@c3({type = INTEGER}),@t6::@c4({type = INTEGER}),@t6::@c5({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @cs1::@cs_order_number : INTEGER
      duck.projection @cs1::@cs_ext_ship_cost : DECIMAL
      duck.projection @cs1::@cs_net_profit : DECIMAL
      duck.projection @cs1::@cs_ship_addr_sk : INTEGER
      duck.projection @cs1::@cs_call_center_sk : INTEGER
      duck.projection @cs1::@cs_warehouse_sk : INTEGER
      duck.join anti @cs1::@cs_order_number = @cr1::@cr_order_number : BOOLEAN
      tuples.return
    } attributes {rows = 1.0 : f64, pg_method = "hash", pg_build = "left"}
    %8 = dbq.join inner %4, %7  on [@customer_address::@ca_address_sk] = [@t6::@c3] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %9 = dbq.join inner %0, %8  on [@call_center::@cc_call_center_sk] = [@t6::@c4] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %10 = dbq.fence %9, %3 computes : [@out::@order_count({type = BIGINT}),@out::@total_shipping_cost({type = DECIMAL}),@out::@total_net_profit({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate count(DISTINCT @t6::@c0) : BIGINT
      duck.aggregate sum@t6::@c1 : DECIMAL
      duck.aggregate sum@t6::@c2 : DECIMAL
      duck.join semi @t6::@c0 = @cs2::@cs_order_number : BOOLEAN
      duck.join semi @t6::@c5 <> @cs2::@cs_warehouse_sk : BOOLEAN
      tuples.return
    } attributes {pg_method = "nested_loop", pg_build = "right"}
    dbq.result %10 [@out::@order_count,@out::@total_shipping_cost,@out::@total_net_profit] => ["order_count", "total_shipping_cost", "total_net_profit"] {result_id = 0 : i32, workers = 2}
    return
  }
}
