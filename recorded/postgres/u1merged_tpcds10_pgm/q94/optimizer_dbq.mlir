module {
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_state = VARCHAR}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @web_returns {columns = {wr_order_number = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_ship_cost = DECIMAL, ws_net_profit = DECIMAL, ws_order_number = INTEGER, ws_ship_addr_sk = INTEGER, ws_ship_date_sk = INTEGER, ws_warehouse_sk = INTEGER, ws_web_site_sk = INTEGER}}
  dbq.table @web_site {columns = {web_company_name = VARCHAR, web_site_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["ca_state = 'IA'"], rows = 7983.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "index", pg_index = "customer_address_pkey", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["(d_date >= '2002-02-01') AND (d_date <= '2002-04-02 00:00:00' without time zone)"], rows = 63.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["web_company_name = 'pri'"], rows = 8.0 : f64, table_identifier = "web_site", total_rows = 42.0 : f64, pg_access = "seq", pg_indexes = "web_site_pkey on (web_site_sk)"} strategy = full columns: {web_company_name => @web_site::@web_company_name({type = VARCHAR}), web_site_sk => @web_site::@web_site_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 719217.0 : f64, table_identifier = "web_returns", total_rows = 719217.0 : f64, pg_access = "index_only", pg_index = "web_returns_pkey", pg_indexes = "web_returns_pkey on (wr_item_sk wr_order_number)"} strategy = full columns: {wr_order_number => @wr1::@wr_order_number({type = INTEGER})}
    %4 = dbq.scan  {rows = 7197632.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "seq", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_ext_ship_cost => @ws1::@ws_ext_ship_cost({type = DECIMAL}), ws_net_profit => @ws1::@ws_net_profit({type = DECIMAL}), ws_order_number => @ws1::@ws_order_number({type = INTEGER}), ws_ship_addr_sk => @ws1::@ws_ship_addr_sk({type = INTEGER}), ws_ship_date_sk => @ws1::@ws_ship_date_sk({type = INTEGER}), ws_warehouse_sk => @ws1::@ws_warehouse_sk({type = INTEGER}), ws_web_site_sk => @ws1::@ws_web_site_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 7197632.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "index", pg_index = "web_sales_pkey", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_order_number => @ws2::@ws_order_number({type = INTEGER}), ws_warehouse_sk => @ws2::@ws_warehouse_sk({type = INTEGER})}
    %6 = dbq.join inner %1, %4  on [@date_dim::@d_date_sk] = [@ws1::@ws_ship_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6207.0 : f64, pg_method = "hash"}
    %7 = dbq.fence %6, %3 computes : [@t6::@c0({type = INTEGER}),@t6::@c1({type = DECIMAL}),@t6::@c2({type = DECIMAL}),@t6::@c3({type = INTEGER}),@t6::@c4({type = INTEGER}),@t6::@c5({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @ws1::@ws_order_number : INTEGER
      duck.projection @ws1::@ws_ext_ship_cost : DECIMAL
      duck.projection @ws1::@ws_net_profit : DECIMAL
      duck.projection @ws1::@ws_ship_addr_sk : INTEGER
      duck.projection @ws1::@ws_web_site_sk : INTEGER
      duck.projection @ws1::@ws_warehouse_sk : INTEGER
      duck.join anti @ws1::@ws_order_number = @wr1::@wr_order_number : BOOLEAN
      tuples.return
    } attributes {rows = 1.0 : f64, pg_method = "hash", pg_build = "left"}
    %8 = dbq.join inner %0, %7  on [@customer_address::@ca_address_sk] = [@t6::@c3] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %9 = dbq.join inner %2, %8  on [@web_site::@web_site_sk] = [@t6::@c4] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %10 = dbq.fence %9, %5 computes : [@out::@order_count({type = BIGINT}),@out::@total_shipping_cost({type = DECIMAL}),@out::@total_net_profit({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate count(DISTINCT @t6::@c0) : BIGINT
      duck.aggregate sum@t6::@c1 : DECIMAL
      duck.aggregate sum@t6::@c2 : DECIMAL
      duck.join semi @t6::@c0 = @ws2::@ws_order_number : BOOLEAN
      duck.join semi @t6::@c5 <> @ws2::@ws_warehouse_sk : BOOLEAN
      tuples.return
    } attributes {pg_method = "nested_loop", pg_build = "right"}
    dbq.result %10 [@out::@order_count,@out::@total_shipping_cost,@out::@total_net_profit] => ["order_count", "total_shipping_cost", "total_net_profit"] {result_id = 0 : i32, workers = 2}
    return
  }
}
