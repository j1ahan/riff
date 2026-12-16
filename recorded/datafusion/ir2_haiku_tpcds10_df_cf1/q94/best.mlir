module {
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_state = VARCHAR}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @web_returns {columns = {wr_order_number = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_ship_cost = DECIMAL, ws_net_profit = DECIMAL, ws_order_number = INTEGER, ws_ship_addr_sk = INTEGER, ws_ship_date_sk = INTEGER, ws_warehouse_sk = INTEGER, ws_web_site_sk = INTEGER}}
  dbq.table @web_site {columns = {web_company_name = VARCHAR, web_site_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_order_number => @__correlated_sq_1::@ws_order_number({type = INTEGER}), ws_warehouse_sk => @__correlated_sq_1::@ws_warehouse_sk({type = INTEGER})}
    %1 = dbq.scan  {table_identifier = "web_returns", total_rows = 719217.0 : f64} strategy = full columns: {wr_order_number => @__correlated_sq_2::@wr_order_number({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["ca_state = Utf8('IA')"], rows = 50000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["(d_date >= Date32('2002-02-01')) AND (d_date <= Date32('2002-04-02'))"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["web_company_name = Utf8('pri')"], rows = 9.0 : f64, table_identifier = "web_site", total_rows = 42.0 : f64} strategy = full columns: {web_company_name => @web_site::@web_company_name({type = VARCHAR}), web_site_sk => @web_site::@web_site_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_ship_cost => @ws1::@ws_ext_ship_cost({type = DECIMAL}), ws_net_profit => @ws1::@ws_net_profit({type = DECIMAL}), ws_order_number => @ws1::@ws_order_number({type = INTEGER}), ws_ship_addr_sk => @ws1::@ws_ship_addr_sk({type = INTEGER}), ws_ship_date_sk => @ws1::@ws_ship_date_sk({type = INTEGER}), ws_warehouse_sk => @ws1::@ws_warehouse_sk({type = INTEGER}), ws_web_site_sk => @ws1::@ws_web_site_sk({type = INTEGER})}
    %6 = dbq.join inner %3, %5  on [@date_dim::@d_date_sk] = [@ws1::@ws_ship_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7197566.0 : f64}
    %7 = dbq.join inner %2, %6  on [@customer_address::@ca_address_sk] = [@ws1::@ws_ship_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1439513.0 : f64}
    %8 = dbq.join inner %4, %7  on [@web_site::@web_site_sk] = [@ws1::@ws_web_site_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 308467.0 : f64}
    %9 = dbq.fence %8 computes : [@t7::@c0({type = INTEGER}),@t7::@c1({type = INTEGER}),@t7::@c2({type = DECIMAL}),@t7::@c3({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @ws1::@ws_warehouse_sk : INTEGER
      duck.projection @ws1::@ws_order_number : INTEGER
      duck.projection @ws1::@ws_ext_ship_cost : DECIMAL
      duck.projection @ws1::@ws_net_profit : DECIMAL
      tuples.return
    }
    %10 = dbq.fence %9, %0 computes : [@t6::@c0({type = INTEGER}),@t6::@c1({type = DECIMAL}),@t6::@c2({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t7::@c1 : INTEGER
      duck.projection @t7::@c2 : DECIMAL
      duck.projection @t7::@c3 : DECIMAL
      duck.join leftsemi LeftSemi Join: ws1.ws_order_number = __correlated_sq_1.ws_order_number Filter: ws1.ws_warehouse_sk != __correlated_sq_1.ws_warehouse_sk : VARCHAR
      tuples.return
    }
    %11 = dbq.fence %10, %1 computes : [@out::@order_count({type = BIGINT}),@out::@total_shipping_cost({type = DECIMAL}),@out::@total_net_profit({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection order count : BIGINT
      duck.projection total shipping cost : DECIMAL
      duck.projection total net profit : DECIMAL
      duck.sort Sort: count(DISTINCT ws1.ws_order_number) AS order count ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection count(DISTINCT ws1.ws_order_number) AS order count : BIGINT
      duck.projection sum(ws1.ws_ext_ship_cost) AS total shipping cost : DECIMAL
      duck.projection sum(ws1.ws_net_profit) AS total net profit : DECIMAL
      duck.projection count(DISTINCT ws1.ws_order_number) : BIGINT
      duck.projection count(alias1) AS count(DISTINCT ws1.ws_order_number) : BIGINT
      duck.projection sum(alias2) AS sum(ws1.ws_ext_ship_cost) : DECIMAL
      duck.projection sum(alias3) AS sum(ws1.ws_net_profit) : DECIMAL
      duck.aggregate count(alias1) : BIGINT
      duck.aggregate sum(alias2) : DECIMAL
      duck.aggregate sum(alias3) : DECIMAL
      duck.aggregate @t6::@c0 AS alias1 : INTEGER
      duck.aggregate sum(@t6::@c1) AS alias2 : DECIMAL
      duck.aggregate sum(@t6::@c2) AS alias3 : DECIMAL
      duck.join leftanti LeftAnti Join: ws1.ws_order_number = __correlated_sq_2.wr_order_number : VARCHAR
      tuples.return
    }
    dbq.result %11 [@out::@order_count,@out::@total_shipping_cost,@out::@total_net_profit] => ["order_count", "total_shipping_cost", "total_net_profit"] {result_id = 0 : i32, workers = 8}
    return
  }
}
