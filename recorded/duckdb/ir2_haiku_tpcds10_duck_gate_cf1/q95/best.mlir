module {
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_state = VARCHAR}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @web_returns {columns = {wr_order_number = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_ship_cost = DECIMAL(7,2), ws_net_profit = DECIMAL(7,2), ws_order_number = INTEGER, ws_ship_addr_sk = INTEGER, ws_ship_date_sk = INTEGER, ws_warehouse_sk = INTEGER, ws_web_site_sk = INTEGER}}
  dbq.table @web_site {columns = {web_company_name = VARCHAR, web_site_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_ship_cost => @web_sales::@ws_ext_ship_cost({type = DECIMAL(7,2)}), ws_net_profit => @web_sales::@ws_net_profit({type = DECIMAL(7,2)}), ws_order_number => @web_sales::@ws_order_number({type = INTEGER}), ws_ship_addr_sk => @web_sales::@ws_ship_addr_sk({type = INTEGER}), ws_ship_date_sk => @web_sales::@ws_ship_date_sk({type = INTEGER}), ws_web_site_sk => @web_sales::@ws_web_site_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 4546.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %3 = dbq.scan  {rows = 7.0 : f64, table_identifier = "web_site", total_rows = 42.0 : f64} strategy = full columns: {web_company_name => @web_site::@web_company_name({type = VARCHAR}), web_site_sk => @web_site::@web_site_sk({type = INTEGER})}
    %4 = dbq.scan  {table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_order_number => @web_sales_2::@ws_order_number({type = INTEGER}), ws_warehouse_sk => @web_sales_2::@ws_warehouse_sk({type = INTEGER})}
    %5 = dbq.scan  {table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_order_number => @web_sales_3::@ws_order_number({type = INTEGER}), ws_warehouse_sk => @web_sales_3::@ws_warehouse_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 719217.0 : f64, table_identifier = "web_returns", total_rows = 719217.0 : f64} strategy = full columns: {wr_order_number => @web_returns::@wr_order_number({type = INTEGER})}
    %7 = dbq.fence %4, %5 computes : [@t13::@c0({type = INTEGER}),@t13::@c1({type = INTEGER}),@t13::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_sales_2::@ws_order_number : INTEGER
      duck.projection @web_sales_2::@ws_warehouse_sk : INTEGER
      duck.projection @web_sales_3::@ws_warehouse_sk : INTEGER
      duck.filter (@web_sales_2::@ws_order_number = @web_sales_3::@ws_order_number) : BOOLEAN
      duck.filter (@web_sales_2::@ws_warehouse_sk != @web_sales_3::@ws_warehouse_sk) : BOOLEAN
      tuples.return
    }
    %8 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %9 = dbq.fence %8, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %10 = dbq.fence %9, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %11 = dbq.fence %10 computes : [@t34::@c0({type = BOOLEAN}),@t20::@c0({type = INTEGER}),@t19::@c0({type = INTEGER}),@t19::@c1({type = INTEGER}),@t19::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join mark (@web_sales::@ws_order_number = #[20.0]) : BOOLEAN
      duck.projection ws_order_number : INTEGER
      tuples.return
    }
    %12 = dbq.fence %6 computes : [@t28::@c0({type = INTEGER}),@t27::@c0({type = INTEGER}),@t27::@c1({type = INTEGER}),@t27::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_returns::@wr_order_number : INTEGER
      duck.filter (@web_returns::@wr_order_number = ws_order_number) : BOOLEAN
      tuples.return
    }
    %13 = dbq.fence %11, %12 computes : [@t5::@c0({type = BIGINT}),@t5::@c1({type = DECIMAL(38,2)}),@t5::@c2({type = DECIMAL(38,2)}),@t7::@c0({type = BIGINT}),@t7::@c1({type = DECIMAL(38,2)}),@t7::@c2({type = DECIMAL(38,2)}),@t35::@c0({type = BOOLEAN})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection order count : BIGINT
      duck.projection total shipping cost : DECIMAL(38,2)
      duck.projection total net profit : DECIMAL(38,2)
      duck.aggregate count(DISTINCT @web_sales::@ws_order_number) : BIGINT
      duck.aggregate sum(@web_sales::@ws_ext_ship_cost) : DECIMAL(38,2)
      duck.aggregate sum(@web_sales::@ws_net_profit) : DECIMAL(38,2)
      duck.filter (CAST(@date_dim::@d_date AS TIMESTAMP) BETWEEN CAST('1999-2-01' AS TIMESTAMP) AND ('1999-02-01'::DATE + '60 days'::INTERVAL)) : BOOLEAN
      duck.filter (@web_sales::@ws_ship_date_sk = @date_dim::@d_date_sk) : BOOLEAN
      duck.filter (@web_sales::@ws_ship_addr_sk = @customer_address::@ca_address_sk) : BOOLEAN
      duck.filter (@customer_address::@ca_state = CAST('OR' AS VARCHAR)) : BOOLEAN
      duck.filter (@web_sales::@ws_web_site_sk = @web_site::@web_site_sk) : BOOLEAN
      duck.filter (@web_site::@web_company_name = CAST('pri' AS VARCHAR)) : BOOLEAN
      duck.filter @t34::@c0 : BOOLEAN
      duck.filter SUBQUERY : BOOLEAN
      duck.comparison_join mark (@web_sales::@ws_order_number = @t28::@c0) : BOOLEAN
      tuples.return
    }
    %14 = dbq.fence %7, %13 computes : [@out::@ws_order_number({type = INTEGER}),@out::@wh1({type = INTEGER}),@out::@wh2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    dbq.result %14 [@out::@ws_order_number,@out::@wh1,@out::@wh2] => ["ws_order_number", "wh1", "wh2"] {result_id = 0 : i32, workers = 8}
    return
  }
}
