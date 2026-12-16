module {
  dbq.table @call_center {columns = {cc_call_center_sk = INTEGER, cc_county = VARCHAR}}
  dbq.table @catalog_returns {columns = {cr_call_center_sk = INTEGER, cr_catalog_page_sk = INTEGER, cr_fee = DECIMAL(7,2), cr_item_sk = INTEGER, cr_net_loss = DECIMAL(7,2), cr_order_number = INTEGER, cr_reason_sk = INTEGER, cr_refunded_addr_sk = INTEGER, cr_refunded_cash = DECIMAL(7,2), cr_refunded_cdemo_sk = INTEGER, cr_refunded_customer_sk = INTEGER, cr_refunded_hdemo_sk = INTEGER, cr_return_amount = DECIMAL(7,2), cr_return_amt_inc_tax = DECIMAL(7,2), cr_return_quantity = INTEGER, cr_return_ship_cost = DECIMAL(7,2), cr_return_tax = DECIMAL(7,2), cr_returned_date_sk = INTEGER, cr_returned_time_sk = INTEGER, cr_returning_addr_sk = INTEGER, cr_returning_cdemo_sk = INTEGER, cr_returning_customer_sk = INTEGER, cr_returning_hdemo_sk = INTEGER, cr_reversed_charge = DECIMAL(7,2), cr_ship_mode_sk = INTEGER, cr_store_credit = DECIMAL(7,2), cr_warehouse_sk = INTEGER}}
  dbq.table @catalog_sales {columns = {cs_bill_addr_sk = INTEGER, cs_bill_cdemo_sk = INTEGER, cs_bill_customer_sk = INTEGER, cs_bill_hdemo_sk = INTEGER, cs_call_center_sk = INTEGER, cs_catalog_page_sk = INTEGER, cs_coupon_amt = DECIMAL(7,2), cs_ext_discount_amt = DECIMAL(7,2), cs_ext_list_price = DECIMAL(7,2), cs_ext_sales_price = DECIMAL(7,2), cs_ext_ship_cost = DECIMAL(7,2), cs_ext_tax = DECIMAL(7,2), cs_ext_wholesale_cost = DECIMAL(7,2), cs_item_sk = INTEGER, cs_list_price = DECIMAL(7,2), cs_net_paid = DECIMAL(7,2), cs_net_paid_inc_ship = DECIMAL(7,2), cs_net_paid_inc_ship_tax = DECIMAL(7,2), cs_net_paid_inc_tax = DECIMAL(7,2), cs_net_profit = DECIMAL(7,2), cs_order_number = INTEGER, cs_promo_sk = INTEGER, cs_quantity = INTEGER, cs_sales_price = DECIMAL(7,2), cs_ship_addr_sk = INTEGER, cs_ship_cdemo_sk = INTEGER, cs_ship_customer_sk = INTEGER, cs_ship_date_sk = INTEGER, cs_ship_hdemo_sk = INTEGER, cs_ship_mode_sk = INTEGER, cs_sold_date_sk = INTEGER, cs_sold_time_sk = INTEGER, cs_warehouse_sk = INTEGER, cs_wholesale_cost = DECIMAL(7,2)}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_state = VARCHAR}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_call_center_sk => @cs1::@cs_call_center_sk({type = INTEGER}), cs_ext_ship_cost => @cs1::@cs_ext_ship_cost({type = DECIMAL(7,2)}), cs_net_profit => @cs1::@cs_net_profit({type = DECIMAL(7,2)}), cs_order_number => @cs1::@cs_order_number({type = INTEGER}), cs_ship_addr_sk => @cs1::@cs_ship_addr_sk({type = INTEGER}), cs_ship_date_sk => @cs1::@cs_ship_date_sk({type = INTEGER}), cs_warehouse_sk => @cs1::@cs_warehouse_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["CAST(d_date AS TIMESTAMP) BETWEEN CAST('2002-2-01' AS TIMESTAMP) AND ('2002-02-01'::DATE + '60 days'::INTERVAL)"], rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["ca_state = 'WA'"], rows = 4546.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_state => @customer_address::@ca_state({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["cc_county IN ('Ziebach County', 'Walker County', 'Williamson County', 'Walker County', 'Ziebach County')"], rows = 4.0 : f64, table_identifier = "call_center", total_rows = 24.0 : f64} strategy = full columns: {cc_call_center_sk => @call_center::@cc_call_center_sk({type = INTEGER}), cc_county => @call_center::@cc_county({type = VARCHAR})}
    %4 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_bill_addr_sk => @cs2::@cs_bill_addr_sk({type = INTEGER}), cs_bill_cdemo_sk => @cs2::@cs_bill_cdemo_sk({type = INTEGER}), cs_bill_customer_sk => @cs2::@cs_bill_customer_sk({type = INTEGER}), cs_bill_hdemo_sk => @cs2::@cs_bill_hdemo_sk({type = INTEGER}), cs_call_center_sk => @cs2::@cs_call_center_sk({type = INTEGER}), cs_catalog_page_sk => @cs2::@cs_catalog_page_sk({type = INTEGER}), cs_coupon_amt => @cs2::@cs_coupon_amt({type = DECIMAL(7,2)}), cs_ext_discount_amt => @cs2::@cs_ext_discount_amt({type = DECIMAL(7,2)}), cs_ext_list_price => @cs2::@cs_ext_list_price({type = DECIMAL(7,2)}), cs_ext_sales_price => @cs2::@cs_ext_sales_price({type = DECIMAL(7,2)}), cs_ext_ship_cost => @cs2::@cs_ext_ship_cost({type = DECIMAL(7,2)}), cs_ext_tax => @cs2::@cs_ext_tax({type = DECIMAL(7,2)}), cs_ext_wholesale_cost => @cs2::@cs_ext_wholesale_cost({type = DECIMAL(7,2)}), cs_item_sk => @cs2::@cs_item_sk({type = INTEGER}), cs_list_price => @cs2::@cs_list_price({type = DECIMAL(7,2)}), cs_net_paid => @cs2::@cs_net_paid({type = DECIMAL(7,2)}), cs_net_paid_inc_ship => @cs2::@cs_net_paid_inc_ship({type = DECIMAL(7,2)}), cs_net_paid_inc_ship_tax => @cs2::@cs_net_paid_inc_ship_tax({type = DECIMAL(7,2)}), cs_net_paid_inc_tax => @cs2::@cs_net_paid_inc_tax({type = DECIMAL(7,2)}), cs_net_profit => @cs2::@cs_net_profit({type = DECIMAL(7,2)}), cs_order_number => @cs2::@cs_order_number({type = INTEGER}), cs_promo_sk => @cs2::@cs_promo_sk({type = INTEGER}), cs_quantity => @cs2::@cs_quantity({type = INTEGER}), cs_sales_price => @cs2::@cs_sales_price({type = DECIMAL(7,2)}), cs_ship_addr_sk => @cs2::@cs_ship_addr_sk({type = INTEGER}), cs_ship_cdemo_sk => @cs2::@cs_ship_cdemo_sk({type = INTEGER}), cs_ship_customer_sk => @cs2::@cs_ship_customer_sk({type = INTEGER}), cs_ship_date_sk => @cs2::@cs_ship_date_sk({type = INTEGER}), cs_ship_hdemo_sk => @cs2::@cs_ship_hdemo_sk({type = INTEGER}), cs_ship_mode_sk => @cs2::@cs_ship_mode_sk({type = INTEGER}), cs_sold_date_sk => @cs2::@cs_sold_date_sk({type = INTEGER}), cs_sold_time_sk => @cs2::@cs_sold_time_sk({type = INTEGER}), cs_warehouse_sk => @cs2::@cs_warehouse_sk({type = INTEGER}), cs_wholesale_cost => @cs2::@cs_wholesale_cost({type = DECIMAL(7,2)})}
    %5 = dbq.scan  {rows = 1439749.0 : f64, table_identifier = "catalog_returns", total_rows = 1439749.0 : f64} strategy = full columns: {cr_call_center_sk => @cr1::@cr_call_center_sk({type = INTEGER}), cr_catalog_page_sk => @cr1::@cr_catalog_page_sk({type = INTEGER}), cr_fee => @cr1::@cr_fee({type = DECIMAL(7,2)}), cr_item_sk => @cr1::@cr_item_sk({type = INTEGER}), cr_net_loss => @cr1::@cr_net_loss({type = DECIMAL(7,2)}), cr_order_number => @cr1::@cr_order_number({type = INTEGER}), cr_reason_sk => @cr1::@cr_reason_sk({type = INTEGER}), cr_refunded_addr_sk => @cr1::@cr_refunded_addr_sk({type = INTEGER}), cr_refunded_cash => @cr1::@cr_refunded_cash({type = DECIMAL(7,2)}), cr_refunded_cdemo_sk => @cr1::@cr_refunded_cdemo_sk({type = INTEGER}), cr_refunded_customer_sk => @cr1::@cr_refunded_customer_sk({type = INTEGER}), cr_refunded_hdemo_sk => @cr1::@cr_refunded_hdemo_sk({type = INTEGER}), cr_return_amount => @cr1::@cr_return_amount({type = DECIMAL(7,2)}), cr_return_amt_inc_tax => @cr1::@cr_return_amt_inc_tax({type = DECIMAL(7,2)}), cr_return_quantity => @cr1::@cr_return_quantity({type = INTEGER}), cr_return_ship_cost => @cr1::@cr_return_ship_cost({type = DECIMAL(7,2)}), cr_return_tax => @cr1::@cr_return_tax({type = DECIMAL(7,2)}), cr_returned_date_sk => @cr1::@cr_returned_date_sk({type = INTEGER}), cr_returned_time_sk => @cr1::@cr_returned_time_sk({type = INTEGER}), cr_returning_addr_sk => @cr1::@cr_returning_addr_sk({type = INTEGER}), cr_returning_cdemo_sk => @cr1::@cr_returning_cdemo_sk({type = INTEGER}), cr_returning_customer_sk => @cr1::@cr_returning_customer_sk({type = INTEGER}), cr_returning_hdemo_sk => @cr1::@cr_returning_hdemo_sk({type = INTEGER}), cr_reversed_charge => @cr1::@cr_reversed_charge({type = DECIMAL(7,2)}), cr_ship_mode_sk => @cr1::@cr_ship_mode_sk({type = INTEGER}), cr_store_credit => @cr1::@cr_store_credit({type = DECIMAL(7,2)}), cr_warehouse_sk => @cr1::@cr_warehouse_sk({type = INTEGER})}
    %6 = dbq.join inner %2, %0  on [@customer_address::@ca_address_sk] = [@cs1::@cs_ship_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 264284.0 : f64}
    %7 = dbq.join inner %3, %6  on [@call_center::@cc_call_center_sk] = [@cs1::@cs_call_center_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 44047.0 : f64}
    %8 = dbq.join inner %1, %7  on [@date_dim::@d_date_sk] = [@cs1::@cs_ship_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8809.0 : f64}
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
      duck.projection @cs1::@cs_ship_date_sk : INTEGER
      duck.projection @cs1::@cs_ship_addr_sk : INTEGER
      duck.projection @cs1::@cs_call_center_sk : INTEGER
      duck.projection @cs1::@cs_order_number : INTEGER
      duck.projection @cs1::@cs_warehouse_sk : INTEGER
      duck.projection @cs1::@cs_ext_ship_cost : DECIMAL(7,2)
      duck.projection @cs1::@cs_net_profit : DECIMAL(7,2)
      duck.projection @date_dim::@d_date : DATE
      duck.projection @date_dim::@d_date_sk : INTEGER
      duck.projection @customer_address::@ca_address_sk : INTEGER
      duck.projection @customer_address::@ca_state : VARCHAR
      duck.projection @call_center::@cc_call_center_sk : INTEGER
      duck.projection @call_center::@cc_county : VARCHAR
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
      duck.comparison_join mark (cs_warehouse_sk IS NOT DISTINCT FROM cs_warehouse_sk) : BOOLEAN
      duck.comparison_join mark (cs_order_number IS NOT DISTINCT FROM cs_order_number) : BOOLEAN
      duck.projection @cs2::@cs_sold_date_sk : INTEGER
      duck.projection @cs2::@cs_sold_time_sk : INTEGER
      duck.projection @cs2::@cs_ship_date_sk : INTEGER
      duck.projection @cs2::@cs_bill_customer_sk : INTEGER
      duck.projection @cs2::@cs_bill_cdemo_sk : INTEGER
      duck.projection @cs2::@cs_bill_hdemo_sk : INTEGER
      duck.projection @cs2::@cs_bill_addr_sk : INTEGER
      duck.projection @cs2::@cs_ship_customer_sk : INTEGER
      duck.projection @cs2::@cs_ship_cdemo_sk : INTEGER
      duck.projection @cs2::@cs_ship_hdemo_sk : INTEGER
      duck.projection @cs2::@cs_ship_addr_sk : INTEGER
      duck.projection @cs2::@cs_call_center_sk : INTEGER
      duck.projection @cs2::@cs_catalog_page_sk : INTEGER
      duck.projection @cs2::@cs_ship_mode_sk : INTEGER
      duck.projection @cs2::@cs_warehouse_sk : INTEGER
      duck.projection @cs2::@cs_item_sk : INTEGER
      duck.projection @cs2::@cs_promo_sk : INTEGER
      duck.projection @cs2::@cs_order_number : INTEGER
      duck.projection @cs2::@cs_quantity : INTEGER
      duck.projection @cs2::@cs_wholesale_cost : DECIMAL(7,2)
      duck.projection @cs2::@cs_list_price : DECIMAL(7,2)
      duck.projection @cs2::@cs_sales_price : DECIMAL(7,2)
      duck.projection @cs2::@cs_ext_discount_amt : DECIMAL(7,2)
      duck.projection @cs2::@cs_ext_sales_price : DECIMAL(7,2)
      duck.projection @cs2::@cs_ext_wholesale_cost : DECIMAL(7,2)
      duck.projection @cs2::@cs_ext_list_price : DECIMAL(7,2)
      duck.projection @cs2::@cs_ext_tax : DECIMAL(7,2)
      duck.projection @cs2::@cs_coupon_amt : DECIMAL(7,2)
      duck.projection @cs2::@cs_ext_ship_cost : DECIMAL(7,2)
      duck.projection @cs2::@cs_net_paid : DECIMAL(7,2)
      duck.projection @cs2::@cs_net_paid_inc_tax : DECIMAL(7,2)
      duck.projection @cs2::@cs_net_paid_inc_ship : DECIMAL(7,2)
      duck.projection @cs2::@cs_net_paid_inc_ship_tax : DECIMAL(7,2)
      duck.projection @cs2::@cs_net_profit : DECIMAL(7,2)
      duck.projection cs_warehouse_sk : INTEGER
      duck.projection cs_order_number : INTEGER
      duck.filter (cs_order_number = @cs2::@cs_order_number) : BOOLEAN
      duck.filter (cs_warehouse_sk != @cs2::@cs_warehouse_sk) : BOOLEAN
      tuples.return
    }
    %10 = dbq.fence %5 computes : [@t45::@c0({type = INTEGER}),@t45::@c1({type = INTEGER}),@t45::@c2({type = INTEGER}),@t45::@c3({type = INTEGER}),@t45::@c4({type = INTEGER}),@t45::@c5({type = DECIMAL(7,2)}),@t45::@c6({type = DECIMAL(7,2)}),@t45::@c7({type = DATE}),@t45::@c8({type = INTEGER}),@t45::@c9({type = INTEGER}),@t45::@c10({type = VARCHAR}),@t45::@c11({type = INTEGER}),@t45::@c12({type = VARCHAR}),@t45::@c13({type = BOOLEAN}),@t45::@c14({type = BOOLEAN}),@t41::@c0({type = INTEGER}),@t43::@c0({type = INTEGER}),@t43::@c1({type = INTEGER}),@t43::@c2({type = INTEGER}),@t43::@c3({type = INTEGER}),@t43::@c4({type = INTEGER}),@t43::@c5({type = DECIMAL(7,2)}),@t43::@c6({type = DECIMAL(7,2)}),@t43::@c7({type = DATE}),@t43::@c8({type = INTEGER}),@t43::@c9({type = INTEGER}),@t43::@c10({type = VARCHAR}),@t43::@c11({type = INTEGER}),@t43::@c12({type = VARCHAR}),@t43::@c13({type = BOOLEAN}),@t44::@c0({type = INTEGER}),@t44::@c1({type = INTEGER}),@t44::@c2({type = INTEGER}),@t44::@c3({type = INTEGER}),@t44::@c4({type = INTEGER}),@t44::@c5({type = DECIMAL(7,2)}),@t44::@c6({type = DECIMAL(7,2)}),@t44::@c7({type = DATE}),@t44::@c8({type = INTEGER}),@t44::@c9({type = INTEGER}),@t44::@c10({type = VARCHAR}),@t44::@c11({type = INTEGER}),@t44::@c12({type = VARCHAR}),@t44::@c13({type = BOOLEAN}),@t44::@c14({type = BOOLEAN}),@t25::@c0({type = BOOLEAN}),@t40::@c0({type = INTEGER}),@t40::@c1({type = INTEGER}),@t40::@c2({type = INTEGER}),@t40::@c3({type = INTEGER}),@t40::@c4({type = INTEGER}),@t40::@c5({type = DECIMAL(7,2)}),@t40::@c6({type = DECIMAL(7,2)}),@t40::@c7({type = DATE}),@t40::@c8({type = INTEGER}),@t40::@c9({type = INTEGER}),@t40::@c10({type = VARCHAR}),@t40::@c11({type = INTEGER}),@t40::@c12({type = VARCHAR}),@t40::@c13({type = BOOLEAN}),@t18::@c0({type = INTEGER}),@t18::@c1({type = INTEGER}),@t18::@c2({type = INTEGER}),@t18::@c3({type = INTEGER}),@t18::@c4({type = INTEGER}),@t18::@c5({type = INTEGER}),@t18::@c6({type = INTEGER}),@t18::@c7({type = INTEGER}),@t18::@c8({type = INTEGER}),@t18::@c9({type = INTEGER}),@t18::@c10({type = INTEGER}),@t18::@c11({type = INTEGER}),@t18::@c12({type = INTEGER}),@t18::@c13({type = INTEGER}),@t18::@c14({type = INTEGER}),@t18::@c15({type = INTEGER}),@t18::@c16({type = INTEGER}),@t18::@c17({type = INTEGER}),@t18::@c18({type = DECIMAL(7,2)}),@t18::@c19({type = DECIMAL(7,2)}),@t18::@c20({type = DECIMAL(7,2)}),@t18::@c21({type = DECIMAL(7,2)}),@t18::@c22({type = DECIMAL(7,2)}),@t18::@c23({type = DECIMAL(7,2)}),@t18::@c24({type = DECIMAL(7,2)}),@t18::@c25({type = DECIMAL(7,2)}),@t18::@c26({type = DECIMAL(7,2)}),@t18::@c27({type = INTEGER}),@t27::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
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
      duck.comparison_join mark (cs_order_number IS NOT DISTINCT FROM cs_order_number) : BOOLEAN
      duck.projection @cr1::@cr_returned_date_sk : INTEGER
      duck.projection @cr1::@cr_returned_time_sk : INTEGER
      duck.projection @cr1::@cr_item_sk : INTEGER
      duck.projection @cr1::@cr_refunded_customer_sk : INTEGER
      duck.projection @cr1::@cr_refunded_cdemo_sk : INTEGER
      duck.projection @cr1::@cr_refunded_hdemo_sk : INTEGER
      duck.projection @cr1::@cr_refunded_addr_sk : INTEGER
      duck.projection @cr1::@cr_returning_customer_sk : INTEGER
      duck.projection @cr1::@cr_returning_cdemo_sk : INTEGER
      duck.projection @cr1::@cr_returning_hdemo_sk : INTEGER
      duck.projection @cr1::@cr_returning_addr_sk : INTEGER
      duck.projection @cr1::@cr_call_center_sk : INTEGER
      duck.projection @cr1::@cr_catalog_page_sk : INTEGER
      duck.projection @cr1::@cr_ship_mode_sk : INTEGER
      duck.projection @cr1::@cr_warehouse_sk : INTEGER
      duck.projection @cr1::@cr_reason_sk : INTEGER
      duck.projection @cr1::@cr_order_number : INTEGER
      duck.projection @cr1::@cr_return_quantity : INTEGER
      duck.projection @cr1::@cr_return_amount : DECIMAL(7,2)
      duck.projection @cr1::@cr_return_tax : DECIMAL(7,2)
      duck.projection @cr1::@cr_return_amt_inc_tax : DECIMAL(7,2)
      duck.projection @cr1::@cr_fee : DECIMAL(7,2)
      duck.projection @cr1::@cr_return_ship_cost : DECIMAL(7,2)
      duck.projection @cr1::@cr_refunded_cash : DECIMAL(7,2)
      duck.projection @cr1::@cr_reversed_charge : DECIMAL(7,2)
      duck.projection @cr1::@cr_store_credit : DECIMAL(7,2)
      duck.projection @cr1::@cr_net_loss : DECIMAL(7,2)
      duck.projection @cr1::@cr_order_number : INTEGER
      duck.comparison_join semi (@cr1::@cr_order_number = cs_order_number) : BOOLEAN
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
