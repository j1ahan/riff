module {
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_state = VARCHAR}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @web_returns {columns = {wr_order_number = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_ship_cost = DECIMAL, ws_net_profit = DECIMAL, ws_order_number = INTEGER, ws_ship_addr_sk = INTEGER, ws_ship_date_sk = INTEGER, ws_warehouse_sk = INTEGER, ws_web_site_sk = INTEGER}}
  dbq.table @web_site {columns = {web_company_name = VARCHAR, web_site_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["ca_state = Utf8('OR')"], rows = 50000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["(d_date >= Date32('1999-02-01')) AND (d_date <= Date32('1999-04-02'))"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 719217.0 : f64, table_identifier = "web_returns", total_rows = 719217.0 : f64} strategy = full columns: {wr_order_number => @web_returns::@wr_order_number({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["web_company_name = Utf8('pri')"], rows = 9.0 : f64, table_identifier = "web_site", total_rows = 42.0 : f64} strategy = full columns: {web_company_name => @web_site::@web_company_name({type = VARCHAR}), web_site_sk => @web_site::@web_site_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_ship_cost => @ws1::@ws_ext_ship_cost({type = DECIMAL}), ws_net_profit => @ws1::@ws_net_profit({type = DECIMAL}), ws_order_number => @ws1::@ws_order_number({type = INTEGER}), ws_ship_addr_sk => @ws1::@ws_ship_addr_sk({type = INTEGER}), ws_ship_date_sk => @ws1::@ws_ship_date_sk({type = INTEGER}), ws_web_site_sk => @ws1::@ws_web_site_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_order_number => @ws1_2::@ws_order_number({type = INTEGER}), ws_warehouse_sk => @ws1_2::@ws_warehouse_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_order_number => @ws1_3::@ws_order_number({type = INTEGER}), ws_warehouse_sk => @ws1_3::@ws_warehouse_sk({type = INTEGER})}
    %7 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_order_number => @ws2::@ws_order_number({type = INTEGER}), ws_warehouse_sk => @ws2::@ws_warehouse_sk({type = INTEGER})}
    %8 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_order_number => @ws2_2::@ws_order_number({type = INTEGER}), ws_warehouse_sk => @ws2_2::@ws_warehouse_sk({type = INTEGER})}
    %9 = dbq.join inner %1, %4  on [@date_dim::@d_date_sk] = [@ws1::@ws_ship_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7197566.0 : f64}
    %10 = dbq.join inner %0, %9  on [@customer_address::@ca_address_sk] = [@ws1::@ws_ship_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1439513.0 : f64}
    %11 = dbq.join inner %3, %10  on [@web_site::@web_site_sk] = [@ws1::@ws_web_site_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 308467.0 : f64}
    %12 = dbq.fence %11 computes : [@t9::@c0({type = INTEGER}),@t9::@c1({type = DECIMAL}),@t9::@c2({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @ws1::@ws_order_number : INTEGER
      duck.projection @ws1::@ws_ext_ship_cost : DECIMAL
      duck.projection @ws1::@ws_net_profit : DECIMAL
      tuples.return
    }
    %13 = dbq.join inner %5, %7  on [@ws1_2::@ws_order_number] = [@ws2::@ws_order_number] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 86341593.0 : f64}
    %14 = dbq.fence %13 computes : [@t12::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_1 : VARCHAR
      duck.subqueryalias SubqueryAlias: ws_wh : VARCHAR
      duck.projection @ws1_2::@ws_order_number : INTEGER
      duck.filter @ws2::@ws_warehouse_sk != @ws1_2::@ws_warehouse_sk : BOOLEAN
      tuples.return
    }
    %15 = dbq.fence %12, %14 computes : [@t10::@c0({type = INTEGER}),@t10::@c1({type = DECIMAL}),@t10::@c2({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join leftsemi LeftSemi Join: ws1.ws_order_number = __correlated_sq_1.ws_order_number : VARCHAR
      tuples.return
    }
    %16 = dbq.join inner %6, %8  on [@ws1_3::@ws_order_number] = [@ws2_2::@ws_order_number] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 86341593.0 : f64}
    %17 = dbq.fence %16 computes : [@t13::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: ws_wh : VARCHAR
      duck.projection @ws1_3::@ws_order_number : INTEGER
      duck.filter @ws2_2::@ws_warehouse_sk != @ws1_3::@ws_warehouse_sk : BOOLEAN
      tuples.return
    } attributes {rows = 86341593.0 : f64}
    %18 = dbq.join inner %2, %17  on [@web_returns::@wr_order_number] = [@t13::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 103497235.0 : f64}
    %19 = dbq.fence %18 computes : [@t11::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_2 : VARCHAR
      duck.projection @web_returns::@wr_order_number : INTEGER
      tuples.return
    }
    %20 = dbq.fence %15, %19 computes : [@out::@order_count({type = BIGINT}),@out::@total_shipping_cost({type = DECIMAL}),@out::@total_net_profit({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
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
      duck.aggregate @t10::@c0 AS alias1 : INTEGER
      duck.aggregate sum(@t10::@c1) AS alias2 : DECIMAL
      duck.aggregate sum(@t10::@c2) AS alias3 : DECIMAL
      duck.join leftsemi LeftSemi Join: ws1.ws_order_number = __correlated_sq_2.wr_order_number : VARCHAR
      tuples.return
    }
    dbq.result %20 [@out::@order_count,@out::@total_shipping_cost,@out::@total_net_profit] => ["order_count", "total_shipping_cost", "total_net_profit"] {result_id = 0 : i32, workers = 8}
    return
  }
}
