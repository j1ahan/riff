module {
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_state = VARCHAR}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @web_returns {columns = {wr_account_credit = DECIMAL(7,2), wr_fee = DECIMAL(7,2), wr_item_sk = INTEGER, wr_net_loss = DECIMAL(7,2), wr_order_number = INTEGER, wr_reason_sk = INTEGER, wr_refunded_addr_sk = INTEGER, wr_refunded_cash = DECIMAL(7,2), wr_refunded_cdemo_sk = INTEGER, wr_refunded_customer_sk = INTEGER, wr_refunded_hdemo_sk = INTEGER, wr_return_amt = DECIMAL(7,2), wr_return_amt_inc_tax = DECIMAL(7,2), wr_return_quantity = INTEGER, wr_return_ship_cost = DECIMAL(7,2), wr_return_tax = DECIMAL(7,2), wr_returned_date_sk = INTEGER, wr_returned_time_sk = INTEGER, wr_returning_addr_sk = INTEGER, wr_returning_cdemo_sk = INTEGER, wr_returning_customer_sk = INTEGER, wr_returning_hdemo_sk = INTEGER, wr_reversed_charge = DECIMAL(7,2), wr_web_page_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_bill_addr_sk = INTEGER, ws_bill_cdemo_sk = INTEGER, ws_bill_customer_sk = INTEGER, ws_bill_hdemo_sk = INTEGER, ws_coupon_amt = DECIMAL(7,2), ws_ext_discount_amt = DECIMAL(7,2), ws_ext_list_price = DECIMAL(7,2), ws_ext_sales_price = DECIMAL(7,2), ws_ext_ship_cost = DECIMAL(7,2), ws_ext_tax = DECIMAL(7,2), ws_ext_wholesale_cost = DECIMAL(7,2), ws_item_sk = INTEGER, ws_list_price = DECIMAL(7,2), ws_net_paid = DECIMAL(7,2), ws_net_paid_inc_ship = DECIMAL(7,2), ws_net_paid_inc_ship_tax = DECIMAL(7,2), ws_net_paid_inc_tax = DECIMAL(7,2), ws_net_profit = DECIMAL(7,2), ws_order_number = INTEGER, ws_promo_sk = INTEGER, ws_quantity = INTEGER, ws_sales_price = DECIMAL(7,2), ws_ship_addr_sk = INTEGER, ws_ship_cdemo_sk = INTEGER, ws_ship_customer_sk = INTEGER, ws_ship_date_sk = INTEGER, ws_ship_hdemo_sk = INTEGER, ws_ship_mode_sk = INTEGER, ws_sold_date_sk = INTEGER, ws_sold_time_sk = INTEGER, ws_warehouse_sk = INTEGER, ws_web_page_sk = INTEGER, ws_web_site_sk = INTEGER, ws_wholesale_cost = DECIMAL(7,2)}}
  dbq.table @web_site {columns = {web_company_name = VARCHAR, web_site_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_ship_cost => @ws1::@ws_ext_ship_cost({type = DECIMAL(7,2)}), ws_net_profit => @ws1::@ws_net_profit({type = DECIMAL(7,2)}), ws_order_number => @ws1::@ws_order_number({type = INTEGER}), ws_ship_addr_sk => @ws1::@ws_ship_addr_sk({type = INTEGER}), ws_ship_date_sk => @ws1::@ws_ship_date_sk({type = INTEGER}), ws_warehouse_sk => @ws1::@ws_warehouse_sk({type = INTEGER}), ws_web_site_sk => @ws1::@ws_web_site_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["CAST(d_date AS TIMESTAMP) BETWEEN CAST('2002-2-01' AS TIMESTAMP) AND ('2002-02-01'::DATE + '60 days'::INTERVAL)"], rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["ca_state = 'IA'"], rows = 4546.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["web_company_name = 'pri'"], rows = 7.0 : f64, table_identifier = "web_site", total_rows = 42.0 : f64} strategy = full columns: {web_company_name => @web_site::@web_company_name({type = VARCHAR}), web_site_sk => @web_site::@web_site_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_bill_addr_sk => @ws2::@ws_bill_addr_sk({type = INTEGER}), ws_bill_cdemo_sk => @ws2::@ws_bill_cdemo_sk({type = INTEGER}), ws_bill_customer_sk => @ws2::@ws_bill_customer_sk({type = INTEGER}), ws_bill_hdemo_sk => @ws2::@ws_bill_hdemo_sk({type = INTEGER}), ws_coupon_amt => @ws2::@ws_coupon_amt({type = DECIMAL(7,2)}), ws_ext_discount_amt => @ws2::@ws_ext_discount_amt({type = DECIMAL(7,2)}), ws_ext_list_price => @ws2::@ws_ext_list_price({type = DECIMAL(7,2)}), ws_ext_sales_price => @ws2::@ws_ext_sales_price({type = DECIMAL(7,2)}), ws_ext_ship_cost => @ws2::@ws_ext_ship_cost({type = DECIMAL(7,2)}), ws_ext_tax => @ws2::@ws_ext_tax({type = DECIMAL(7,2)}), ws_ext_wholesale_cost => @ws2::@ws_ext_wholesale_cost({type = DECIMAL(7,2)}), ws_item_sk => @ws2::@ws_item_sk({type = INTEGER}), ws_list_price => @ws2::@ws_list_price({type = DECIMAL(7,2)}), ws_net_paid => @ws2::@ws_net_paid({type = DECIMAL(7,2)}), ws_net_paid_inc_ship => @ws2::@ws_net_paid_inc_ship({type = DECIMAL(7,2)}), ws_net_paid_inc_ship_tax => @ws2::@ws_net_paid_inc_ship_tax({type = DECIMAL(7,2)}), ws_net_paid_inc_tax => @ws2::@ws_net_paid_inc_tax({type = DECIMAL(7,2)}), ws_net_profit => @ws2::@ws_net_profit({type = DECIMAL(7,2)}), ws_order_number => @ws2::@ws_order_number({type = INTEGER}), ws_promo_sk => @ws2::@ws_promo_sk({type = INTEGER}), ws_quantity => @ws2::@ws_quantity({type = INTEGER}), ws_sales_price => @ws2::@ws_sales_price({type = DECIMAL(7,2)}), ws_ship_addr_sk => @ws2::@ws_ship_addr_sk({type = INTEGER}), ws_ship_cdemo_sk => @ws2::@ws_ship_cdemo_sk({type = INTEGER}), ws_ship_customer_sk => @ws2::@ws_ship_customer_sk({type = INTEGER}), ws_ship_date_sk => @ws2::@ws_ship_date_sk({type = INTEGER}), ws_ship_hdemo_sk => @ws2::@ws_ship_hdemo_sk({type = INTEGER}), ws_ship_mode_sk => @ws2::@ws_ship_mode_sk({type = INTEGER}), ws_sold_date_sk => @ws2::@ws_sold_date_sk({type = INTEGER}), ws_sold_time_sk => @ws2::@ws_sold_time_sk({type = INTEGER}), ws_warehouse_sk => @ws2::@ws_warehouse_sk({type = INTEGER}), ws_web_page_sk => @ws2::@ws_web_page_sk({type = INTEGER}), ws_web_site_sk => @ws2::@ws_web_site_sk({type = INTEGER}), ws_wholesale_cost => @ws2::@ws_wholesale_cost({type = DECIMAL(7,2)})}
    %5 = dbq.scan  {rows = 719217.0 : f64, table_identifier = "web_returns", total_rows = 719217.0 : f64} strategy = full columns: {wr_account_credit => @wr1::@wr_account_credit({type = DECIMAL(7,2)}), wr_fee => @wr1::@wr_fee({type = DECIMAL(7,2)}), wr_item_sk => @wr1::@wr_item_sk({type = INTEGER}), wr_net_loss => @wr1::@wr_net_loss({type = DECIMAL(7,2)}), wr_order_number => @wr1::@wr_order_number({type = INTEGER}), wr_reason_sk => @wr1::@wr_reason_sk({type = INTEGER}), wr_refunded_addr_sk => @wr1::@wr_refunded_addr_sk({type = INTEGER}), wr_refunded_cash => @wr1::@wr_refunded_cash({type = DECIMAL(7,2)}), wr_refunded_cdemo_sk => @wr1::@wr_refunded_cdemo_sk({type = INTEGER}), wr_refunded_customer_sk => @wr1::@wr_refunded_customer_sk({type = INTEGER}), wr_refunded_hdemo_sk => @wr1::@wr_refunded_hdemo_sk({type = INTEGER}), wr_return_amt => @wr1::@wr_return_amt({type = DECIMAL(7,2)}), wr_return_amt_inc_tax => @wr1::@wr_return_amt_inc_tax({type = DECIMAL(7,2)}), wr_return_quantity => @wr1::@wr_return_quantity({type = INTEGER}), wr_return_ship_cost => @wr1::@wr_return_ship_cost({type = DECIMAL(7,2)}), wr_return_tax => @wr1::@wr_return_tax({type = DECIMAL(7,2)}), wr_returned_date_sk => @wr1::@wr_returned_date_sk({type = INTEGER}), wr_returned_time_sk => @wr1::@wr_returned_time_sk({type = INTEGER}), wr_returning_addr_sk => @wr1::@wr_returning_addr_sk({type = INTEGER}), wr_returning_cdemo_sk => @wr1::@wr_returning_cdemo_sk({type = INTEGER}), wr_returning_customer_sk => @wr1::@wr_returning_customer_sk({type = INTEGER}), wr_returning_hdemo_sk => @wr1::@wr_returning_hdemo_sk({type = INTEGER}), wr_reversed_charge => @wr1::@wr_reversed_charge({type = DECIMAL(7,2)}), wr_web_page_sk => @wr1::@wr_web_page_sk({type = INTEGER})}
    %6 = dbq.join inner %2, %0  on [@customer_address::@ca_address_sk] = [@ws1::@ws_ship_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 132086.0 : f64}
    %7 = dbq.join inner %3, %6  on [@web_site::@web_site_sk] = [@ws1::@ws_web_site_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 21502.0 : f64}
    %8 = dbq.join inner %1, %7  on [@date_dim::@d_date_sk] = [@ws1::@ws_ship_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4300.0 : f64}
    %9 = dbq.fence %8, %4 computes : [@t38::@c0({type = INTEGER}),@t38::@c1({type = INTEGER}),@t38::@c2({type = INTEGER}),@t38::@c3({type = INTEGER}),@t38::@c4({type = INTEGER}),@t38::@c5({type = DECIMAL(7,2)}),@t38::@c6({type = DECIMAL(7,2)}),@t38::@c7({type = DATE}),@t38::@c8({type = INTEGER}),@t38::@c9({type = INTEGER}),@t38::@c10({type = VARCHAR}),@t38::@c11({type = INTEGER}),@t38::@c12({type = VARCHAR}),@t38::@c13({type = BOOLEAN}),@t29::@c0({type = INTEGER}),@t29::@c1({type = INTEGER}),@t29::@c2({type = INTEGER}),@t29::@c3({type = INTEGER}),@t29::@c4({type = INTEGER}),@t29::@c5({type = DECIMAL(7,2)}),@t29::@c6({type = DECIMAL(7,2)}),@t29::@c7({type = DATE}),@t29::@c8({type = INTEGER}),@t29::@c9({type = INTEGER}),@t29::@c10({type = VARCHAR}),@t29::@c11({type = INTEGER}),@t29::@c12({type = VARCHAR}),@t36::@c0({type = INTEGER}),@t36::@c1({type = INTEGER}),@t36::@c2({type = INTEGER}),@t36::@c3({type = INTEGER}),@t36::@c4({type = INTEGER}),@t36::@c5({type = DECIMAL(7,2)}),@t36::@c6({type = DECIMAL(7,2)}),@t36::@c7({type = DATE}),@t36::@c8({type = INTEGER}),@t36::@c9({type = INTEGER}),@t36::@c10({type = VARCHAR}),@t36::@c11({type = INTEGER}),@t36::@c12({type = VARCHAR}),@t36::@c13({type = BOOLEAN}),@t32::@c0({type = INTEGER}),@t32::@c1({type = INTEGER}),@t34::@c0({type = INTEGER}),@t34::@c1({type = INTEGER}),@t34::@c2({type = INTEGER}),@t34::@c3({type = INTEGER}),@t34::@c4({type = INTEGER}),@t34::@c5({type = DECIMAL(7,2)}),@t34::@c6({type = DECIMAL(7,2)}),@t34::@c7({type = DATE}),@t34::@c8({type = INTEGER}),@t34::@c9({type = INTEGER}),@t34::@c10({type = VARCHAR}),@t34::@c11({type = INTEGER}),@t34::@c12({type = VARCHAR}),@t35::@c0({type = INTEGER}),@t35::@c1({type = INTEGER}),@t35::@c2({type = INTEGER}),@t35::@c3({type = INTEGER}),@t35::@c4({type = INTEGER}),@t35::@c5({type = DECIMAL(7,2)}),@t35::@c6({type = DECIMAL(7,2)}),@t35::@c7({type = DATE}),@t35::@c8({type = INTEGER}),@t35::@c9({type = INTEGER}),@t35::@c10({type = VARCHAR}),@t35::@c11({type = INTEGER}),@t35::@c12({type = VARCHAR}),@t35::@c13({type = BOOLEAN}),@t24::@c0({type = BOOLEAN}),@t31::@c0({type = INTEGER}),@t31::@c1({type = INTEGER}),@t31::@c2({type = INTEGER}),@t31::@c3({type = INTEGER}),@t31::@c4({type = INTEGER}),@t31::@c5({type = DECIMAL(7,2)}),@t31::@c6({type = DECIMAL(7,2)}),@t31::@c7({type = DATE}),@t31::@c8({type = INTEGER}),@t31::@c9({type = INTEGER}),@t31::@c10({type = VARCHAR}),@t31::@c11({type = INTEGER}),@t31::@c12({type = VARCHAR}),@t11::@c0({type = INTEGER}),@t11::@c1({type = INTEGER}),@t11::@c2({type = INTEGER}),@t11::@c3({type = INTEGER}),@t11::@c4({type = INTEGER}),@t11::@c5({type = INTEGER}),@t11::@c6({type = INTEGER}),@t11::@c7({type = INTEGER}),@t11::@c8({type = INTEGER}),@t11::@c9({type = INTEGER}),@t11::@c10({type = INTEGER}),@t11::@c11({type = INTEGER}),@t11::@c12({type = INTEGER}),@t11::@c13({type = INTEGER}),@t11::@c14({type = INTEGER}),@t11::@c15({type = INTEGER}),@t11::@c16({type = INTEGER}),@t11::@c17({type = INTEGER}),@t11::@c18({type = INTEGER}),@t11::@c19({type = DECIMAL(7,2)}),@t11::@c20({type = DECIMAL(7,2)}),@t11::@c21({type = DECIMAL(7,2)}),@t11::@c22({type = DECIMAL(7,2)}),@t11::@c23({type = DECIMAL(7,2)}),@t11::@c24({type = DECIMAL(7,2)}),@t11::@c25({type = DECIMAL(7,2)}),@t11::@c26({type = DECIMAL(7,2)}),@t11::@c27({type = DECIMAL(7,2)}),@t11::@c28({type = DECIMAL(7,2)}),@t11::@c29({type = DECIMAL(7,2)}),@t11::@c30({type = DECIMAL(7,2)}),@t11::@c31({type = DECIMAL(7,2)}),@t11::@c32({type = DECIMAL(7,2)}),@t11::@c33({type = DECIMAL(7,2)}),@t11::@c34({type = INTEGER}),@t11::@c35({type = INTEGER}),@t26::@c0({type = INTEGER}),@t26::@c1({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection #[36.0] : INTEGER
      duck.projection #[36.1] : INTEGER
      duck.projection #[36.2] : INTEGER
      duck.projection #[36.3] : INTEGER
      duck.projection #[36.4] : INTEGER
      duck.projection #[36.5] : DECIMAL(7,2)
      duck.projection #[36.6] : DECIMAL(7,2)
      duck.projection #[36.7] : DATE
      duck.projection #[36.8] : INTEGER
      duck.projection #[36.9] : INTEGER
      duck.projection #[36.10] : VARCHAR
      duck.projection #[36.11] : INTEGER
      duck.projection #[36.12] : VARCHAR
      duck.projection #[36.13] : BOOLEAN
      duck.filter SUBQUERY : BOOLEAN
      duck.projection @ws1::@ws_ship_date_sk : INTEGER
      duck.projection @ws1::@ws_ship_addr_sk : INTEGER
      duck.projection @ws1::@ws_web_site_sk : INTEGER
      duck.projection @ws1::@ws_order_number : INTEGER
      duck.projection @ws1::@ws_warehouse_sk : INTEGER
      duck.projection @ws1::@ws_ext_ship_cost : DECIMAL(7,2)
      duck.projection @ws1::@ws_net_profit : DECIMAL(7,2)
      duck.projection @date_dim::@d_date : DATE
      duck.projection @date_dim::@d_date_sk : INTEGER
      duck.projection @customer_address::@ca_address_sk : INTEGER
      duck.projection @customer_address::@ca_state : VARCHAR
      duck.projection @web_site::@web_site_sk : INTEGER
      duck.projection @web_site::@web_company_name : VARCHAR
      duck.projection #[35.0] : INTEGER
      duck.projection #[35.1] : INTEGER
      duck.projection #[35.2] : INTEGER
      duck.projection #[35.3] : INTEGER
      duck.projection #[35.4] : INTEGER
      duck.projection #[35.5] : DECIMAL(7,2)
      duck.projection #[35.6] : DECIMAL(7,2)
      duck.projection #[35.7] : DATE
      duck.projection #[35.8] : INTEGER
      duck.projection #[35.9] : INTEGER
      duck.projection #[35.10] : VARCHAR
      duck.projection #[35.11] : INTEGER
      duck.projection #[35.12] : VARCHAR
      duck.projection #[35.13] : BOOLEAN
      duck.aggregate #[0.4] : INTEGER
      duck.aggregate #[0.3] : INTEGER
      duck.projection #[31.0] : INTEGER
      duck.projection #[31.1] : INTEGER
      duck.projection #[31.2] : INTEGER
      duck.projection #[31.3] : INTEGER
      duck.projection #[31.4] : INTEGER
      duck.projection #[31.5] : DECIMAL(7,2)
      duck.projection #[31.6] : DECIMAL(7,2)
      duck.projection #[31.7] : DATE
      duck.projection #[31.8] : INTEGER
      duck.projection #[31.9] : INTEGER
      duck.projection #[31.10] : VARCHAR
      duck.projection #[31.11] : INTEGER
      duck.projection #[31.12] : VARCHAR
      duck.projection #[24.0] : BOOLEAN
      duck.comparison_join mark (ws_warehouse_sk IS NOT DISTINCT FROM ws_warehouse_sk) : BOOLEAN
      duck.comparison_join mark (ws_order_number IS NOT DISTINCT FROM ws_order_number) : BOOLEAN
      duck.projection @ws2::@ws_sold_date_sk : INTEGER
      duck.projection @ws2::@ws_sold_time_sk : INTEGER
      duck.projection @ws2::@ws_ship_date_sk : INTEGER
      duck.projection @ws2::@ws_item_sk : INTEGER
      duck.projection @ws2::@ws_bill_customer_sk : INTEGER
      duck.projection @ws2::@ws_bill_cdemo_sk : INTEGER
      duck.projection @ws2::@ws_bill_hdemo_sk : INTEGER
      duck.projection @ws2::@ws_bill_addr_sk : INTEGER
      duck.projection @ws2::@ws_ship_customer_sk : INTEGER
      duck.projection @ws2::@ws_ship_cdemo_sk : INTEGER
      duck.projection @ws2::@ws_ship_hdemo_sk : INTEGER
      duck.projection @ws2::@ws_ship_addr_sk : INTEGER
      duck.projection @ws2::@ws_web_page_sk : INTEGER
      duck.projection @ws2::@ws_web_site_sk : INTEGER
      duck.projection @ws2::@ws_ship_mode_sk : INTEGER
      duck.projection @ws2::@ws_warehouse_sk : INTEGER
      duck.projection @ws2::@ws_promo_sk : INTEGER
      duck.projection @ws2::@ws_order_number : INTEGER
      duck.projection @ws2::@ws_quantity : INTEGER
      duck.projection @ws2::@ws_wholesale_cost : DECIMAL(7,2)
      duck.projection @ws2::@ws_list_price : DECIMAL(7,2)
      duck.projection @ws2::@ws_sales_price : DECIMAL(7,2)
      duck.projection @ws2::@ws_ext_discount_amt : DECIMAL(7,2)
      duck.projection @ws2::@ws_ext_sales_price : DECIMAL(7,2)
      duck.projection @ws2::@ws_ext_wholesale_cost : DECIMAL(7,2)
      duck.projection @ws2::@ws_ext_list_price : DECIMAL(7,2)
      duck.projection @ws2::@ws_ext_tax : DECIMAL(7,2)
      duck.projection @ws2::@ws_coupon_amt : DECIMAL(7,2)
      duck.projection @ws2::@ws_ext_ship_cost : DECIMAL(7,2)
      duck.projection @ws2::@ws_net_paid : DECIMAL(7,2)
      duck.projection @ws2::@ws_net_paid_inc_tax : DECIMAL(7,2)
      duck.projection @ws2::@ws_net_paid_inc_ship : DECIMAL(7,2)
      duck.projection @ws2::@ws_net_paid_inc_ship_tax : DECIMAL(7,2)
      duck.projection @ws2::@ws_net_profit : DECIMAL(7,2)
      duck.projection ws_warehouse_sk : INTEGER
      duck.projection ws_order_number : INTEGER
      duck.filter (ws_order_number = @ws2::@ws_order_number) : BOOLEAN
      duck.filter (ws_warehouse_sk != @ws2::@ws_warehouse_sk) : BOOLEAN
      tuples.return
    }
    %10 = dbq.fence %5 computes : [@t45::@c0({type = INTEGER}),@t45::@c1({type = INTEGER}),@t45::@c2({type = INTEGER}),@t45::@c3({type = INTEGER}),@t45::@c4({type = INTEGER}),@t45::@c5({type = DECIMAL(7,2)}),@t45::@c6({type = DECIMAL(7,2)}),@t45::@c7({type = DATE}),@t45::@c8({type = INTEGER}),@t45::@c9({type = INTEGER}),@t45::@c10({type = VARCHAR}),@t45::@c11({type = INTEGER}),@t45::@c12({type = VARCHAR}),@t45::@c13({type = BOOLEAN}),@t45::@c14({type = BOOLEAN}),@t41::@c0({type = INTEGER}),@t43::@c0({type = INTEGER}),@t43::@c1({type = INTEGER}),@t43::@c2({type = INTEGER}),@t43::@c3({type = INTEGER}),@t43::@c4({type = INTEGER}),@t43::@c5({type = DECIMAL(7,2)}),@t43::@c6({type = DECIMAL(7,2)}),@t43::@c7({type = DATE}),@t43::@c8({type = INTEGER}),@t43::@c9({type = INTEGER}),@t43::@c10({type = VARCHAR}),@t43::@c11({type = INTEGER}),@t43::@c12({type = VARCHAR}),@t43::@c13({type = BOOLEAN}),@t44::@c0({type = INTEGER}),@t44::@c1({type = INTEGER}),@t44::@c2({type = INTEGER}),@t44::@c3({type = INTEGER}),@t44::@c4({type = INTEGER}),@t44::@c5({type = DECIMAL(7,2)}),@t44::@c6({type = DECIMAL(7,2)}),@t44::@c7({type = DATE}),@t44::@c8({type = INTEGER}),@t44::@c9({type = INTEGER}),@t44::@c10({type = VARCHAR}),@t44::@c11({type = INTEGER}),@t44::@c12({type = VARCHAR}),@t44::@c13({type = BOOLEAN}),@t44::@c14({type = BOOLEAN}),@t25::@c0({type = BOOLEAN}),@t40::@c0({type = INTEGER}),@t40::@c1({type = INTEGER}),@t40::@c2({type = INTEGER}),@t40::@c3({type = INTEGER}),@t40::@c4({type = INTEGER}),@t40::@c5({type = DECIMAL(7,2)}),@t40::@c6({type = DECIMAL(7,2)}),@t40::@c7({type = DATE}),@t40::@c8({type = INTEGER}),@t40::@c9({type = INTEGER}),@t40::@c10({type = VARCHAR}),@t40::@c11({type = INTEGER}),@t40::@c12({type = VARCHAR}),@t40::@c13({type = BOOLEAN}),@t18::@c0({type = INTEGER}),@t18::@c1({type = INTEGER}),@t18::@c2({type = INTEGER}),@t18::@c3({type = INTEGER}),@t18::@c4({type = INTEGER}),@t18::@c5({type = INTEGER}),@t18::@c6({type = INTEGER}),@t18::@c7({type = INTEGER}),@t18::@c8({type = INTEGER}),@t18::@c9({type = INTEGER}),@t18::@c10({type = INTEGER}),@t18::@c11({type = INTEGER}),@t18::@c12({type = INTEGER}),@t18::@c13({type = INTEGER}),@t18::@c14({type = INTEGER}),@t18::@c15({type = DECIMAL(7,2)}),@t18::@c16({type = DECIMAL(7,2)}),@t18::@c17({type = DECIMAL(7,2)}),@t18::@c18({type = DECIMAL(7,2)}),@t18::@c19({type = DECIMAL(7,2)}),@t18::@c20({type = DECIMAL(7,2)}),@t18::@c21({type = DECIMAL(7,2)}),@t18::@c22({type = DECIMAL(7,2)}),@t18::@c23({type = DECIMAL(7,2)}),@t18::@c24({type = INTEGER}),@t27::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection #[44.0] : INTEGER
      duck.projection #[44.1] : INTEGER
      duck.projection #[44.2] : INTEGER
      duck.projection #[44.3] : INTEGER
      duck.projection #[44.4] : INTEGER
      duck.projection #[44.5] : DECIMAL(7,2)
      duck.projection #[44.6] : DECIMAL(7,2)
      duck.projection #[44.7] : DATE
      duck.projection #[44.8] : INTEGER
      duck.projection #[44.9] : INTEGER
      duck.projection #[44.10] : VARCHAR
      duck.projection #[44.11] : INTEGER
      duck.projection #[44.12] : VARCHAR
      duck.projection #[44.13] : BOOLEAN
      duck.projection #[44.14] : BOOLEAN
      duck.aggregate #[36.3] : INTEGER
      duck.projection #[40.0] : INTEGER
      duck.projection #[40.1] : INTEGER
      duck.projection #[40.2] : INTEGER
      duck.projection #[40.3] : INTEGER
      duck.projection #[40.4] : INTEGER
      duck.projection #[40.5] : DECIMAL(7,2)
      duck.projection #[40.6] : DECIMAL(7,2)
      duck.projection #[40.7] : DATE
      duck.projection #[40.8] : INTEGER
      duck.projection #[40.9] : INTEGER
      duck.projection #[40.10] : VARCHAR
      duck.projection #[40.11] : INTEGER
      duck.projection #[40.12] : VARCHAR
      duck.projection #[40.13] : BOOLEAN
      duck.projection #[25.0] : BOOLEAN
      duck.comparison_join mark (ws_order_number IS NOT DISTINCT FROM ws_order_number) : BOOLEAN
      duck.projection @wr1::@wr_returned_date_sk : INTEGER
      duck.projection @wr1::@wr_returned_time_sk : INTEGER
      duck.projection @wr1::@wr_item_sk : INTEGER
      duck.projection @wr1::@wr_refunded_customer_sk : INTEGER
      duck.projection @wr1::@wr_refunded_cdemo_sk : INTEGER
      duck.projection @wr1::@wr_refunded_hdemo_sk : INTEGER
      duck.projection @wr1::@wr_refunded_addr_sk : INTEGER
      duck.projection @wr1::@wr_returning_customer_sk : INTEGER
      duck.projection @wr1::@wr_returning_cdemo_sk : INTEGER
      duck.projection @wr1::@wr_returning_hdemo_sk : INTEGER
      duck.projection @wr1::@wr_returning_addr_sk : INTEGER
      duck.projection @wr1::@wr_web_page_sk : INTEGER
      duck.projection @wr1::@wr_reason_sk : INTEGER
      duck.projection @wr1::@wr_order_number : INTEGER
      duck.projection @wr1::@wr_return_quantity : INTEGER
      duck.projection @wr1::@wr_return_amt : DECIMAL(7,2)
      duck.projection @wr1::@wr_return_tax : DECIMAL(7,2)
      duck.projection @wr1::@wr_return_amt_inc_tax : DECIMAL(7,2)
      duck.projection @wr1::@wr_fee : DECIMAL(7,2)
      duck.projection @wr1::@wr_return_ship_cost : DECIMAL(7,2)
      duck.projection @wr1::@wr_refunded_cash : DECIMAL(7,2)
      duck.projection @wr1::@wr_reversed_charge : DECIMAL(7,2)
      duck.projection @wr1::@wr_account_credit : DECIMAL(7,2)
      duck.projection @wr1::@wr_net_loss : DECIMAL(7,2)
      duck.projection @wr1::@wr_order_number : INTEGER
      duck.comparison_join semi (@wr1::@wr_order_number = ws_order_number) : BOOLEAN
      tuples.return
    }
    %11 = dbq.fence %9, %10 computes : [@out::@order_count({type = BIGINT}),@out::@total_shipping_cost({type = DECIMAL(38,2)}),@out::@total_net_profit({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection order count : BIGINT
      duck.projection total shipping cost : DECIMAL(38,2)
      duck.projection total net profit : DECIMAL(38,2)
      duck.aggregate count(DISTINCT @t45::@c3) : BIGINT
      duck.aggregate sum(@t45::@c5) : DECIMAL(38,2)
      duck.aggregate sum(@t45::@c6) : DECIMAL(38,2)
      duck.filter (NOT @t45::@c14) : BOOLEAN
      tuples.return
    }
    dbq.result %11 [@out::@order_count,@out::@total_shipping_cost,@out::@total_net_profit] => ["order_count", "total_shipping_cost", "total_net_profit"] {result_id = 0 : i32, workers = 8}
    return
  }
}
