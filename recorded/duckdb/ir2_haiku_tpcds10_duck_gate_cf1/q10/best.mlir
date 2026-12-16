module {
  dbq.table @catalog_sales {columns = {cs_bill_addr_sk = INTEGER, cs_bill_cdemo_sk = INTEGER, cs_bill_customer_sk = INTEGER, cs_bill_hdemo_sk = INTEGER, cs_call_center_sk = INTEGER, cs_catalog_page_sk = INTEGER, cs_coupon_amt = DECIMAL(7,2), cs_ext_discount_amt = DECIMAL(7,2), cs_ext_list_price = DECIMAL(7,2), cs_ext_sales_price = DECIMAL(7,2), cs_ext_ship_cost = DECIMAL(7,2), cs_ext_tax = DECIMAL(7,2), cs_ext_wholesale_cost = DECIMAL(7,2), cs_item_sk = INTEGER, cs_list_price = DECIMAL(7,2), cs_net_paid = DECIMAL(7,2), cs_net_paid_inc_ship = DECIMAL(7,2), cs_net_paid_inc_ship_tax = DECIMAL(7,2), cs_net_paid_inc_tax = DECIMAL(7,2), cs_net_profit = DECIMAL(7,2), cs_order_number = INTEGER, cs_promo_sk = INTEGER, cs_quantity = INTEGER, cs_sales_price = DECIMAL(7,2), cs_ship_addr_sk = INTEGER, cs_ship_cdemo_sk = INTEGER, cs_ship_customer_sk = INTEGER, cs_ship_date_sk = INTEGER, cs_ship_hdemo_sk = INTEGER, cs_ship_mode_sk = INTEGER, cs_sold_date_sk = INTEGER, cs_sold_time_sk = INTEGER, cs_warehouse_sk = INTEGER, cs_wholesale_cost = DECIMAL(7,2)}}
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_current_cdemo_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_county = VARCHAR}}
  dbq.table @customer_demographics {columns = {cd_credit_rating = VARCHAR, cd_demo_sk = INTEGER, cd_dep_college_count = INTEGER, cd_dep_count = INTEGER, cd_dep_employed_count = INTEGER, cd_education_status = VARCHAR, cd_gender = VARCHAR, cd_marital_status = VARCHAR, cd_purchase_estimate = INTEGER}}
  dbq.table @date_dim {columns = {d_current_day = VARCHAR, d_current_month = VARCHAR, d_current_quarter = VARCHAR, d_current_week = VARCHAR, d_current_year = VARCHAR, d_date = DATE, d_date_id = VARCHAR, d_date_sk = INTEGER, d_day_name = VARCHAR, d_dom = INTEGER, d_dow = INTEGER, d_first_dom = INTEGER, d_following_holiday = VARCHAR, d_fy_quarter_seq = INTEGER, d_fy_week_seq = INTEGER, d_fy_year = INTEGER, d_holiday = VARCHAR, d_last_dom = INTEGER, d_month_seq = INTEGER, d_moy = INTEGER, d_qoy = INTEGER, d_quarter_name = VARCHAR, d_quarter_seq = INTEGER, d_same_day_lq = INTEGER, d_same_day_ly = INTEGER, d_week_seq = INTEGER, d_weekend = VARCHAR, d_year = INTEGER}}
  dbq.table @store_sales {columns = {ss_addr_sk = INTEGER, ss_cdemo_sk = INTEGER, ss_coupon_amt = DECIMAL(7,2), ss_customer_sk = INTEGER, ss_ext_discount_amt = DECIMAL(7,2), ss_ext_list_price = DECIMAL(7,2), ss_ext_sales_price = DECIMAL(7,2), ss_ext_tax = DECIMAL(7,2), ss_ext_wholesale_cost = DECIMAL(7,2), ss_hdemo_sk = INTEGER, ss_item_sk = INTEGER, ss_list_price = DECIMAL(7,2), ss_net_paid = DECIMAL(7,2), ss_net_paid_inc_tax = DECIMAL(7,2), ss_net_profit = DECIMAL(7,2), ss_promo_sk = INTEGER, ss_quantity = INTEGER, ss_sales_price = DECIMAL(7,2), ss_sold_date_sk = INTEGER, ss_sold_time_sk = INTEGER, ss_store_sk = INTEGER, ss_ticket_number = INTEGER, ss_wholesale_cost = DECIMAL(7,2)}}
  dbq.table @web_sales {columns = {ws_bill_addr_sk = INTEGER, ws_bill_cdemo_sk = INTEGER, ws_bill_customer_sk = INTEGER, ws_bill_hdemo_sk = INTEGER, ws_coupon_amt = DECIMAL(7,2), ws_ext_discount_amt = DECIMAL(7,2), ws_ext_list_price = DECIMAL(7,2), ws_ext_sales_price = DECIMAL(7,2), ws_ext_ship_cost = DECIMAL(7,2), ws_ext_tax = DECIMAL(7,2), ws_ext_wholesale_cost = DECIMAL(7,2), ws_item_sk = INTEGER, ws_list_price = DECIMAL(7,2), ws_net_paid = DECIMAL(7,2), ws_net_paid_inc_ship = DECIMAL(7,2), ws_net_paid_inc_ship_tax = DECIMAL(7,2), ws_net_paid_inc_tax = DECIMAL(7,2), ws_net_profit = DECIMAL(7,2), ws_order_number = INTEGER, ws_promo_sk = INTEGER, ws_quantity = INTEGER, ws_sales_price = DECIMAL(7,2), ws_ship_addr_sk = INTEGER, ws_ship_cdemo_sk = INTEGER, ws_ship_customer_sk = INTEGER, ws_ship_date_sk = INTEGER, ws_ship_hdemo_sk = INTEGER, ws_ship_mode_sk = INTEGER, ws_sold_date_sk = INTEGER, ws_sold_time_sk = INTEGER, ws_warehouse_sk = INTEGER, ws_web_page_sk = INTEGER, ws_web_site_sk = INTEGER, ws_wholesale_cost = DECIMAL(7,2)}}
  func.func @main() {
    %0 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @c::@c_current_addr_sk({type = INTEGER}), c_current_cdemo_sk => @c::@c_current_cdemo_sk({type = INTEGER}), c_customer_sk => @c::@c_customer_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["ca_county IN ('Vermilion County', 'Park County', 'Dorchester County', 'Republic County', 'Hayes County')"], rows = 50000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @ca::@ca_address_sk({type = INTEGER}), ca_county => @ca::@ca_county({type = VARCHAR})}
    %2 = dbq.scan  {rows = 1920800.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_credit_rating => @customer_demographics::@cd_credit_rating({type = VARCHAR}), cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER}), cd_dep_college_count => @customer_demographics::@cd_dep_college_count({type = INTEGER}), cd_dep_count => @customer_demographics::@cd_dep_count({type = INTEGER}), cd_dep_employed_count => @customer_demographics::@cd_dep_employed_count({type = INTEGER}), cd_education_status => @customer_demographics::@cd_education_status({type = VARCHAR}), cd_gender => @customer_demographics::@cd_gender({type = VARCHAR}), cd_marital_status => @customer_demographics::@cd_marital_status({type = VARCHAR}), cd_purchase_estimate => @customer_demographics::@cd_purchase_estimate({type = INTEGER})}
    %3 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_addr_sk => @store_sales::@ss_addr_sk({type = INTEGER}), ss_cdemo_sk => @store_sales::@ss_cdemo_sk({type = INTEGER}), ss_coupon_amt => @store_sales::@ss_coupon_amt({type = DECIMAL(7,2)}), ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_ext_discount_amt => @store_sales::@ss_ext_discount_amt({type = DECIMAL(7,2)}), ss_ext_list_price => @store_sales::@ss_ext_list_price({type = DECIMAL(7,2)}), ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL(7,2)}), ss_ext_tax => @store_sales::@ss_ext_tax({type = DECIMAL(7,2)}), ss_ext_wholesale_cost => @store_sales::@ss_ext_wholesale_cost({type = DECIMAL(7,2)}), ss_hdemo_sk => @store_sales::@ss_hdemo_sk({type = INTEGER}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_list_price => @store_sales::@ss_list_price({type = DECIMAL(7,2)}), ss_net_paid => @store_sales::@ss_net_paid({type = DECIMAL(7,2)}), ss_net_paid_inc_tax => @store_sales::@ss_net_paid_inc_tax({type = DECIMAL(7,2)}), ss_net_profit => @store_sales::@ss_net_profit({type = DECIMAL(7,2)}), ss_promo_sk => @store_sales::@ss_promo_sk({type = INTEGER}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL(7,2)}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_sold_time_sk => @store_sales::@ss_sold_time_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER}), ss_wholesale_cost => @store_sales::@ss_wholesale_cost({type = DECIMAL(7,2)})}
    %4 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_current_day => @date_dim::@d_current_day({type = VARCHAR}), d_current_month => @date_dim::@d_current_month({type = VARCHAR}), d_current_quarter => @date_dim::@d_current_quarter({type = VARCHAR}), d_current_week => @date_dim::@d_current_week({type = VARCHAR}), d_current_year => @date_dim::@d_current_year({type = VARCHAR}), d_date => @date_dim::@d_date({type = DATE}), d_date_id => @date_dim::@d_date_id({type = VARCHAR}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_day_name => @date_dim::@d_day_name({type = VARCHAR}), d_dom => @date_dim::@d_dom({type = INTEGER}), d_dow => @date_dim::@d_dow({type = INTEGER}), d_first_dom => @date_dim::@d_first_dom({type = INTEGER}), d_following_holiday => @date_dim::@d_following_holiday({type = VARCHAR}), d_fy_quarter_seq => @date_dim::@d_fy_quarter_seq({type = INTEGER}), d_fy_week_seq => @date_dim::@d_fy_week_seq({type = INTEGER}), d_fy_year => @date_dim::@d_fy_year({type = INTEGER}), d_holiday => @date_dim::@d_holiday({type = VARCHAR}), d_last_dom => @date_dim::@d_last_dom({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_qoy => @date_dim::@d_qoy({type = INTEGER}), d_quarter_name => @date_dim::@d_quarter_name({type = VARCHAR}), d_quarter_seq => @date_dim::@d_quarter_seq({type = INTEGER}), d_same_day_lq => @date_dim::@d_same_day_lq({type = INTEGER}), d_same_day_ly => @date_dim::@d_same_day_ly({type = INTEGER}), d_week_seq => @date_dim::@d_week_seq({type = INTEGER}), d_weekend => @date_dim::@d_weekend({type = VARCHAR}), d_year => @date_dim::@d_year({type = INTEGER})}
    %5 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_bill_addr_sk => @web_sales::@ws_bill_addr_sk({type = INTEGER}), ws_bill_cdemo_sk => @web_sales::@ws_bill_cdemo_sk({type = INTEGER}), ws_bill_customer_sk => @web_sales::@ws_bill_customer_sk({type = INTEGER}), ws_bill_hdemo_sk => @web_sales::@ws_bill_hdemo_sk({type = INTEGER}), ws_coupon_amt => @web_sales::@ws_coupon_amt({type = DECIMAL(7,2)}), ws_ext_discount_amt => @web_sales::@ws_ext_discount_amt({type = DECIMAL(7,2)}), ws_ext_list_price => @web_sales::@ws_ext_list_price({type = DECIMAL(7,2)}), ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL(7,2)}), ws_ext_ship_cost => @web_sales::@ws_ext_ship_cost({type = DECIMAL(7,2)}), ws_ext_tax => @web_sales::@ws_ext_tax({type = DECIMAL(7,2)}), ws_ext_wholesale_cost => @web_sales::@ws_ext_wholesale_cost({type = DECIMAL(7,2)}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_list_price => @web_sales::@ws_list_price({type = DECIMAL(7,2)}), ws_net_paid => @web_sales::@ws_net_paid({type = DECIMAL(7,2)}), ws_net_paid_inc_ship => @web_sales::@ws_net_paid_inc_ship({type = DECIMAL(7,2)}), ws_net_paid_inc_ship_tax => @web_sales::@ws_net_paid_inc_ship_tax({type = DECIMAL(7,2)}), ws_net_paid_inc_tax => @web_sales::@ws_net_paid_inc_tax({type = DECIMAL(7,2)}), ws_net_profit => @web_sales::@ws_net_profit({type = DECIMAL(7,2)}), ws_order_number => @web_sales::@ws_order_number({type = INTEGER}), ws_promo_sk => @web_sales::@ws_promo_sk({type = INTEGER}), ws_quantity => @web_sales::@ws_quantity({type = INTEGER}), ws_sales_price => @web_sales::@ws_sales_price({type = DECIMAL(7,2)}), ws_ship_addr_sk => @web_sales::@ws_ship_addr_sk({type = INTEGER}), ws_ship_cdemo_sk => @web_sales::@ws_ship_cdemo_sk({type = INTEGER}), ws_ship_customer_sk => @web_sales::@ws_ship_customer_sk({type = INTEGER}), ws_ship_date_sk => @web_sales::@ws_ship_date_sk({type = INTEGER}), ws_ship_hdemo_sk => @web_sales::@ws_ship_hdemo_sk({type = INTEGER}), ws_ship_mode_sk => @web_sales::@ws_ship_mode_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER}), ws_sold_time_sk => @web_sales::@ws_sold_time_sk({type = INTEGER}), ws_warehouse_sk => @web_sales::@ws_warehouse_sk({type = INTEGER}), ws_web_page_sk => @web_sales::@ws_web_page_sk({type = INTEGER}), ws_web_site_sk => @web_sales::@ws_web_site_sk({type = INTEGER}), ws_wholesale_cost => @web_sales::@ws_wholesale_cost({type = DECIMAL(7,2)})}
    %6 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_current_day => @date_dim_2::@d_current_day({type = VARCHAR}), d_current_month => @date_dim_2::@d_current_month({type = VARCHAR}), d_current_quarter => @date_dim_2::@d_current_quarter({type = VARCHAR}), d_current_week => @date_dim_2::@d_current_week({type = VARCHAR}), d_current_year => @date_dim_2::@d_current_year({type = VARCHAR}), d_date => @date_dim_2::@d_date({type = DATE}), d_date_id => @date_dim_2::@d_date_id({type = VARCHAR}), d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_day_name => @date_dim_2::@d_day_name({type = VARCHAR}), d_dom => @date_dim_2::@d_dom({type = INTEGER}), d_dow => @date_dim_2::@d_dow({type = INTEGER}), d_first_dom => @date_dim_2::@d_first_dom({type = INTEGER}), d_following_holiday => @date_dim_2::@d_following_holiday({type = VARCHAR}), d_fy_quarter_seq => @date_dim_2::@d_fy_quarter_seq({type = INTEGER}), d_fy_week_seq => @date_dim_2::@d_fy_week_seq({type = INTEGER}), d_fy_year => @date_dim_2::@d_fy_year({type = INTEGER}), d_holiday => @date_dim_2::@d_holiday({type = VARCHAR}), d_last_dom => @date_dim_2::@d_last_dom({type = INTEGER}), d_month_seq => @date_dim_2::@d_month_seq({type = INTEGER}), d_moy => @date_dim_2::@d_moy({type = INTEGER}), d_qoy => @date_dim_2::@d_qoy({type = INTEGER}), d_quarter_name => @date_dim_2::@d_quarter_name({type = VARCHAR}), d_quarter_seq => @date_dim_2::@d_quarter_seq({type = INTEGER}), d_same_day_lq => @date_dim_2::@d_same_day_lq({type = INTEGER}), d_same_day_ly => @date_dim_2::@d_same_day_ly({type = INTEGER}), d_week_seq => @date_dim_2::@d_week_seq({type = INTEGER}), d_weekend => @date_dim_2::@d_weekend({type = VARCHAR}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %7 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_bill_addr_sk => @catalog_sales::@cs_bill_addr_sk({type = INTEGER}), cs_bill_cdemo_sk => @catalog_sales::@cs_bill_cdemo_sk({type = INTEGER}), cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = INTEGER}), cs_bill_hdemo_sk => @catalog_sales::@cs_bill_hdemo_sk({type = INTEGER}), cs_call_center_sk => @catalog_sales::@cs_call_center_sk({type = INTEGER}), cs_catalog_page_sk => @catalog_sales::@cs_catalog_page_sk({type = INTEGER}), cs_coupon_amt => @catalog_sales::@cs_coupon_amt({type = DECIMAL(7,2)}), cs_ext_discount_amt => @catalog_sales::@cs_ext_discount_amt({type = DECIMAL(7,2)}), cs_ext_list_price => @catalog_sales::@cs_ext_list_price({type = DECIMAL(7,2)}), cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL(7,2)}), cs_ext_ship_cost => @catalog_sales::@cs_ext_ship_cost({type = DECIMAL(7,2)}), cs_ext_tax => @catalog_sales::@cs_ext_tax({type = DECIMAL(7,2)}), cs_ext_wholesale_cost => @catalog_sales::@cs_ext_wholesale_cost({type = DECIMAL(7,2)}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_list_price => @catalog_sales::@cs_list_price({type = DECIMAL(7,2)}), cs_net_paid => @catalog_sales::@cs_net_paid({type = DECIMAL(7,2)}), cs_net_paid_inc_ship => @catalog_sales::@cs_net_paid_inc_ship({type = DECIMAL(7,2)}), cs_net_paid_inc_ship_tax => @catalog_sales::@cs_net_paid_inc_ship_tax({type = DECIMAL(7,2)}), cs_net_paid_inc_tax => @catalog_sales::@cs_net_paid_inc_tax({type = DECIMAL(7,2)}), cs_net_profit => @catalog_sales::@cs_net_profit({type = DECIMAL(7,2)}), cs_order_number => @catalog_sales::@cs_order_number({type = INTEGER}), cs_promo_sk => @catalog_sales::@cs_promo_sk({type = INTEGER}), cs_quantity => @catalog_sales::@cs_quantity({type = INTEGER}), cs_sales_price => @catalog_sales::@cs_sales_price({type = DECIMAL(7,2)}), cs_ship_addr_sk => @catalog_sales::@cs_ship_addr_sk({type = INTEGER}), cs_ship_cdemo_sk => @catalog_sales::@cs_ship_cdemo_sk({type = INTEGER}), cs_ship_customer_sk => @catalog_sales::@cs_ship_customer_sk({type = INTEGER}), cs_ship_date_sk => @catalog_sales::@cs_ship_date_sk({type = INTEGER}), cs_ship_hdemo_sk => @catalog_sales::@cs_ship_hdemo_sk({type = INTEGER}), cs_ship_mode_sk => @catalog_sales::@cs_ship_mode_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER}), cs_sold_time_sk => @catalog_sales::@cs_sold_time_sk({type = INTEGER}), cs_warehouse_sk => @catalog_sales::@cs_warehouse_sk({type = INTEGER}), cs_wholesale_cost => @catalog_sales::@cs_wholesale_cost({type = DECIMAL(7,2)})}
    %8 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_current_day => @date_dim_3::@d_current_day({type = VARCHAR}), d_current_month => @date_dim_3::@d_current_month({type = VARCHAR}), d_current_quarter => @date_dim_3::@d_current_quarter({type = VARCHAR}), d_current_week => @date_dim_3::@d_current_week({type = VARCHAR}), d_current_year => @date_dim_3::@d_current_year({type = VARCHAR}), d_date => @date_dim_3::@d_date({type = DATE}), d_date_id => @date_dim_3::@d_date_id({type = VARCHAR}), d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER}), d_day_name => @date_dim_3::@d_day_name({type = VARCHAR}), d_dom => @date_dim_3::@d_dom({type = INTEGER}), d_dow => @date_dim_3::@d_dow({type = INTEGER}), d_first_dom => @date_dim_3::@d_first_dom({type = INTEGER}), d_following_holiday => @date_dim_3::@d_following_holiday({type = VARCHAR}), d_fy_quarter_seq => @date_dim_3::@d_fy_quarter_seq({type = INTEGER}), d_fy_week_seq => @date_dim_3::@d_fy_week_seq({type = INTEGER}), d_fy_year => @date_dim_3::@d_fy_year({type = INTEGER}), d_holiday => @date_dim_3::@d_holiday({type = VARCHAR}), d_last_dom => @date_dim_3::@d_last_dom({type = INTEGER}), d_month_seq => @date_dim_3::@d_month_seq({type = INTEGER}), d_moy => @date_dim_3::@d_moy({type = INTEGER}), d_qoy => @date_dim_3::@d_qoy({type = INTEGER}), d_quarter_name => @date_dim_3::@d_quarter_name({type = VARCHAR}), d_quarter_seq => @date_dim_3::@d_quarter_seq({type = INTEGER}), d_same_day_lq => @date_dim_3::@d_same_day_lq({type = INTEGER}), d_same_day_ly => @date_dim_3::@d_same_day_ly({type = INTEGER}), d_week_seq => @date_dim_3::@d_week_seq({type = INTEGER}), d_weekend => @date_dim_3::@d_weekend({type = VARCHAR}), d_year => @date_dim_3::@d_year({type = INTEGER})}
    %9 = dbq.join inner %1, %0  on [@ca::@ca_address_sk] = [@c::@c_current_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 74532.0 : f64}
    %10 = dbq.join inner %9, %2  on [@c::@c_current_cdemo_sk] = [@customer_demographics::@cd_demo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 82993.0 : f64}
    %11 = dbq.fence %10 computes : [@t40::@c0({type = INTEGER}),@t40::@c1({type = INTEGER}),@t40::@c2({type = INTEGER}),@t40::@c3({type = INTEGER}),@t40::@c4({type = VARCHAR}),@t40::@c5({type = INTEGER}),@t40::@c6({type = VARCHAR}),@t40::@c7({type = VARCHAR}),@t40::@c8({type = VARCHAR}),@t40::@c9({type = INTEGER}),@t40::@c10({type = VARCHAR}),@t40::@c11({type = INTEGER}),@t40::@c12({type = INTEGER}),@t40::@c13({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @c::@c_current_addr_sk : INTEGER
      duck.projection @c::@c_current_cdemo_sk : INTEGER
      duck.projection @c::@c_customer_sk : INTEGER
      duck.projection @ca::@ca_address_sk : INTEGER
      duck.projection @ca::@ca_county : VARCHAR
      duck.projection @customer_demographics::@cd_demo_sk : INTEGER
      duck.projection @customer_demographics::@cd_gender : VARCHAR
      duck.projection @customer_demographics::@cd_marital_status : VARCHAR
      duck.projection @customer_demographics::@cd_education_status : VARCHAR
      duck.projection @customer_demographics::@cd_purchase_estimate : INTEGER
      duck.projection @customer_demographics::@cd_credit_rating : VARCHAR
      duck.projection @customer_demographics::@cd_dep_count : INTEGER
      duck.projection @customer_demographics::@cd_dep_employed_count : INTEGER
      duck.projection @customer_demographics::@cd_dep_college_count : INTEGER
      tuples.return
    }
    %12 = dbq.fence %3, %4 computes : [@t47::@c0({type = INTEGER}),@t47::@c1({type = INTEGER}),@t47::@c2({type = INTEGER}),@t47::@c3({type = INTEGER}),@t47::@c4({type = VARCHAR}),@t47::@c5({type = INTEGER}),@t47::@c6({type = VARCHAR}),@t47::@c7({type = VARCHAR}),@t47::@c8({type = VARCHAR}),@t47::@c9({type = INTEGER}),@t47::@c10({type = VARCHAR}),@t47::@c11({type = INTEGER}),@t47::@c12({type = INTEGER}),@t47::@c13({type = INTEGER}),@t47::@c14({type = BOOLEAN}),@t43::@c0({type = INTEGER}),@t45::@c0({type = INTEGER}),@t45::@c1({type = INTEGER}),@t45::@c2({type = INTEGER}),@t45::@c3({type = INTEGER}),@t45::@c4({type = VARCHAR}),@t45::@c5({type = INTEGER}),@t45::@c6({type = VARCHAR}),@t45::@c7({type = VARCHAR}),@t45::@c8({type = VARCHAR}),@t45::@c9({type = INTEGER}),@t45::@c10({type = VARCHAR}),@t45::@c11({type = INTEGER}),@t45::@c12({type = INTEGER}),@t45::@c13({type = INTEGER}),@t46::@c0({type = INTEGER}),@t46::@c1({type = INTEGER}),@t46::@c2({type = INTEGER}),@t46::@c3({type = INTEGER}),@t46::@c4({type = VARCHAR}),@t46::@c5({type = INTEGER}),@t46::@c6({type = VARCHAR}),@t46::@c7({type = VARCHAR}),@t46::@c8({type = VARCHAR}),@t46::@c9({type = INTEGER}),@t46::@c10({type = VARCHAR}),@t46::@c11({type = INTEGER}),@t46::@c12({type = INTEGER}),@t46::@c13({type = INTEGER}),@t46::@c14({type = BOOLEAN}),@t33::@c0({type = BOOLEAN}),@t42::@c0({type = INTEGER}),@t42::@c1({type = INTEGER}),@t42::@c2({type = INTEGER}),@t42::@c3({type = INTEGER}),@t42::@c4({type = VARCHAR}),@t42::@c5({type = INTEGER}),@t42::@c6({type = VARCHAR}),@t42::@c7({type = VARCHAR}),@t42::@c8({type = VARCHAR}),@t42::@c9({type = INTEGER}),@t42::@c10({type = VARCHAR}),@t42::@c11({type = INTEGER}),@t42::@c12({type = INTEGER}),@t42::@c13({type = INTEGER}),@t11::@c0({type = INTEGER}),@t11::@c1({type = INTEGER}),@t11::@c2({type = INTEGER}),@t11::@c3({type = INTEGER}),@t11::@c4({type = INTEGER}),@t11::@c5({type = INTEGER}),@t11::@c6({type = INTEGER}),@t11::@c7({type = INTEGER}),@t11::@c8({type = INTEGER}),@t11::@c9({type = INTEGER}),@t11::@c10({type = INTEGER}),@t11::@c11({type = DECIMAL(7,2)}),@t11::@c12({type = DECIMAL(7,2)}),@t11::@c13({type = DECIMAL(7,2)}),@t11::@c14({type = DECIMAL(7,2)}),@t11::@c15({type = DECIMAL(7,2)}),@t11::@c16({type = DECIMAL(7,2)}),@t11::@c17({type = DECIMAL(7,2)}),@t11::@c18({type = DECIMAL(7,2)}),@t11::@c19({type = DECIMAL(7,2)}),@t11::@c20({type = DECIMAL(7,2)}),@t11::@c21({type = DECIMAL(7,2)}),@t11::@c22({type = DECIMAL(7,2)}),@t11::@c23({type = INTEGER}),@t11::@c24({type = VARCHAR}),@t11::@c25({type = DATE}),@t11::@c26({type = INTEGER}),@t11::@c27({type = INTEGER}),@t11::@c28({type = INTEGER}),@t11::@c29({type = INTEGER}),@t11::@c30({type = INTEGER}),@t11::@c31({type = INTEGER}),@t11::@c32({type = INTEGER}),@t11::@c33({type = INTEGER}),@t11::@c34({type = INTEGER}),@t11::@c35({type = INTEGER}),@t11::@c36({type = INTEGER}),@t11::@c37({type = VARCHAR}),@t11::@c38({type = VARCHAR}),@t11::@c39({type = VARCHAR}),@t11::@c40({type = VARCHAR}),@t11::@c41({type = VARCHAR}),@t11::@c42({type = INTEGER}),@t11::@c43({type = INTEGER}),@t11::@c44({type = INTEGER}),@t11::@c45({type = INTEGER}),@t11::@c46({type = VARCHAR}),@t11::@c47({type = VARCHAR}),@t11::@c48({type = VARCHAR}),@t11::@c49({type = VARCHAR}),@t11::@c50({type = VARCHAR}),@t11::@c51({type = INTEGER}),@t36::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection #[46.0] : INTEGER
      duck.projection #[46.1] : INTEGER
      duck.projection #[46.2] : INTEGER
      duck.projection #[46.3] : INTEGER
      duck.projection #[46.4] : VARCHAR
      duck.projection #[46.5] : INTEGER
      duck.projection #[46.6] : VARCHAR
      duck.projection #[46.7] : VARCHAR
      duck.projection #[46.8] : VARCHAR
      duck.projection #[46.9] : INTEGER
      duck.projection #[46.10] : VARCHAR
      duck.projection #[46.11] : INTEGER
      duck.projection #[46.12] : INTEGER
      duck.projection #[46.13] : INTEGER
      duck.projection #[46.14] : BOOLEAN
      duck.aggregate #[0.2] : INTEGER
      duck.projection #[42.0] : INTEGER
      duck.projection #[42.1] : INTEGER
      duck.projection #[42.2] : INTEGER
      duck.projection #[42.3] : INTEGER
      duck.projection #[42.4] : VARCHAR
      duck.projection #[42.5] : INTEGER
      duck.projection #[42.6] : VARCHAR
      duck.projection #[42.7] : VARCHAR
      duck.projection #[42.8] : VARCHAR
      duck.projection #[42.9] : INTEGER
      duck.projection #[42.10] : VARCHAR
      duck.projection #[42.11] : INTEGER
      duck.projection #[42.12] : INTEGER
      duck.projection #[42.13] : INTEGER
      duck.projection #[33.0] : BOOLEAN
      duck.comparison_join mark (c_customer_sk IS NOT DISTINCT FROM c_customer_sk) : BOOLEAN
      duck.projection @store_sales::@ss_sold_date_sk : INTEGER
      duck.projection @store_sales::@ss_sold_time_sk : INTEGER
      duck.projection @store_sales::@ss_item_sk : INTEGER
      duck.projection @store_sales::@ss_customer_sk : INTEGER
      duck.projection @store_sales::@ss_cdemo_sk : INTEGER
      duck.projection @store_sales::@ss_hdemo_sk : INTEGER
      duck.projection @store_sales::@ss_addr_sk : INTEGER
      duck.projection @store_sales::@ss_store_sk : INTEGER
      duck.projection @store_sales::@ss_promo_sk : INTEGER
      duck.projection @store_sales::@ss_ticket_number : INTEGER
      duck.projection @store_sales::@ss_quantity : INTEGER
      duck.projection @store_sales::@ss_wholesale_cost : DECIMAL(7,2)
      duck.projection @store_sales::@ss_list_price : DECIMAL(7,2)
      duck.projection @store_sales::@ss_sales_price : DECIMAL(7,2)
      duck.projection @store_sales::@ss_ext_discount_amt : DECIMAL(7,2)
      duck.projection @store_sales::@ss_ext_sales_price : DECIMAL(7,2)
      duck.projection @store_sales::@ss_ext_wholesale_cost : DECIMAL(7,2)
      duck.projection @store_sales::@ss_ext_list_price : DECIMAL(7,2)
      duck.projection @store_sales::@ss_ext_tax : DECIMAL(7,2)
      duck.projection @store_sales::@ss_coupon_amt : DECIMAL(7,2)
      duck.projection @store_sales::@ss_net_paid : DECIMAL(7,2)
      duck.projection @store_sales::@ss_net_paid_inc_tax : DECIMAL(7,2)
      duck.projection @store_sales::@ss_net_profit : DECIMAL(7,2)
      duck.projection @date_dim::@d_date_sk : INTEGER
      duck.projection @date_dim::@d_date_id : VARCHAR
      duck.projection @date_dim::@d_date : DATE
      duck.projection @date_dim::@d_month_seq : INTEGER
      duck.projection @date_dim::@d_week_seq : INTEGER
      duck.projection @date_dim::@d_quarter_seq : INTEGER
      duck.projection @date_dim::@d_year : INTEGER
      duck.projection @date_dim::@d_dow : INTEGER
      duck.projection @date_dim::@d_moy : INTEGER
      duck.projection @date_dim::@d_dom : INTEGER
      duck.projection @date_dim::@d_qoy : INTEGER
      duck.projection @date_dim::@d_fy_year : INTEGER
      duck.projection @date_dim::@d_fy_quarter_seq : INTEGER
      duck.projection @date_dim::@d_fy_week_seq : INTEGER
      duck.projection @date_dim::@d_day_name : VARCHAR
      duck.projection @date_dim::@d_quarter_name : VARCHAR
      duck.projection @date_dim::@d_holiday : VARCHAR
      duck.projection @date_dim::@d_weekend : VARCHAR
      duck.projection @date_dim::@d_following_holiday : VARCHAR
      duck.projection @date_dim::@d_first_dom : INTEGER
      duck.projection @date_dim::@d_last_dom : INTEGER
      duck.projection @date_dim::@d_same_day_ly : INTEGER
      duck.projection @date_dim::@d_same_day_lq : INTEGER
      duck.projection @date_dim::@d_current_day : VARCHAR
      duck.projection @date_dim::@d_current_week : VARCHAR
      duck.projection @date_dim::@d_current_month : VARCHAR
      duck.projection @date_dim::@d_current_quarter : VARCHAR
      duck.projection @date_dim::@d_current_year : VARCHAR
      duck.projection @store_sales::@ss_customer_sk : INTEGER
      duck.filter (@store_sales::@ss_sold_date_sk = @date_dim::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim::@d_year = CAST(2000 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim::@d_moy >= CAST(4 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim::@d_moy <= (4 + 3)) : BOOLEAN
      duck.comparison_join semi (@store_sales::@ss_customer_sk = c_customer_sk) : BOOLEAN
      tuples.return
    }
    %13 = dbq.fence %11, %12 computes : [@t49::@c0({type = INTEGER}),@t49::@c1({type = INTEGER}),@t49::@c2({type = INTEGER}),@t49::@c3({type = INTEGER}),@t49::@c4({type = VARCHAR}),@t49::@c5({type = INTEGER}),@t49::@c6({type = VARCHAR}),@t49::@c7({type = VARCHAR}),@t49::@c8({type = VARCHAR}),@t49::@c9({type = INTEGER}),@t49::@c10({type = VARCHAR}),@t49::@c11({type = INTEGER}),@t49::@c12({type = INTEGER}),@t49::@c13({type = INTEGER}),@t49::@c14({type = BOOLEAN})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t47::@c0 : INTEGER
      duck.projection @t47::@c1 : INTEGER
      duck.projection @t47::@c2 : INTEGER
      duck.projection @t47::@c3 : INTEGER
      duck.projection @t47::@c4 : VARCHAR
      duck.projection @t47::@c5 : INTEGER
      duck.projection @t47::@c6 : VARCHAR
      duck.projection @t47::@c7 : VARCHAR
      duck.projection @t47::@c8 : VARCHAR
      duck.projection @t47::@c9 : INTEGER
      duck.projection @t47::@c10 : VARCHAR
      duck.projection @t47::@c11 : INTEGER
      duck.projection @t47::@c12 : INTEGER
      duck.projection @t47::@c13 : INTEGER
      duck.projection @t47::@c14 : BOOLEAN
      duck.filter @t47::@c14 : BOOLEAN
      tuples.return
    }
    %14 = dbq.fence %5, %6 computes : [@t56::@c0({type = INTEGER}),@t56::@c1({type = INTEGER}),@t56::@c2({type = INTEGER}),@t56::@c3({type = INTEGER}),@t56::@c4({type = VARCHAR}),@t56::@c5({type = INTEGER}),@t56::@c6({type = VARCHAR}),@t56::@c7({type = VARCHAR}),@t56::@c8({type = VARCHAR}),@t56::@c9({type = INTEGER}),@t56::@c10({type = VARCHAR}),@t56::@c11({type = INTEGER}),@t56::@c12({type = INTEGER}),@t56::@c13({type = INTEGER}),@t56::@c14({type = BOOLEAN}),@t56::@c15({type = BOOLEAN}),@t52::@c0({type = INTEGER}),@t54::@c0({type = INTEGER}),@t54::@c1({type = INTEGER}),@t54::@c2({type = INTEGER}),@t54::@c3({type = INTEGER}),@t54::@c4({type = VARCHAR}),@t54::@c5({type = INTEGER}),@t54::@c6({type = VARCHAR}),@t54::@c7({type = VARCHAR}),@t54::@c8({type = VARCHAR}),@t54::@c9({type = INTEGER}),@t54::@c10({type = VARCHAR}),@t54::@c11({type = INTEGER}),@t54::@c12({type = INTEGER}),@t54::@c13({type = INTEGER}),@t54::@c14({type = BOOLEAN}),@t55::@c0({type = INTEGER}),@t55::@c1({type = INTEGER}),@t55::@c2({type = INTEGER}),@t55::@c3({type = INTEGER}),@t55::@c4({type = VARCHAR}),@t55::@c5({type = INTEGER}),@t55::@c6({type = VARCHAR}),@t55::@c7({type = VARCHAR}),@t55::@c8({type = VARCHAR}),@t55::@c9({type = INTEGER}),@t55::@c10({type = VARCHAR}),@t55::@c11({type = INTEGER}),@t55::@c12({type = INTEGER}),@t55::@c13({type = INTEGER}),@t55::@c14({type = BOOLEAN}),@t55::@c15({type = BOOLEAN}),@t34::@c0({type = BOOLEAN}),@t51::@c0({type = INTEGER}),@t51::@c1({type = INTEGER}),@t51::@c2({type = INTEGER}),@t51::@c3({type = INTEGER}),@t51::@c4({type = VARCHAR}),@t51::@c5({type = INTEGER}),@t51::@c6({type = VARCHAR}),@t51::@c7({type = VARCHAR}),@t51::@c8({type = VARCHAR}),@t51::@c9({type = INTEGER}),@t51::@c10({type = VARCHAR}),@t51::@c11({type = INTEGER}),@t51::@c12({type = INTEGER}),@t51::@c13({type = INTEGER}),@t51::@c14({type = BOOLEAN}),@t19::@c0({type = INTEGER}),@t19::@c1({type = INTEGER}),@t19::@c2({type = INTEGER}),@t19::@c3({type = INTEGER}),@t19::@c4({type = INTEGER}),@t19::@c5({type = INTEGER}),@t19::@c6({type = INTEGER}),@t19::@c7({type = INTEGER}),@t19::@c8({type = INTEGER}),@t19::@c9({type = INTEGER}),@t19::@c10({type = INTEGER}),@t19::@c11({type = INTEGER}),@t19::@c12({type = INTEGER}),@t19::@c13({type = INTEGER}),@t19::@c14({type = INTEGER}),@t19::@c15({type = INTEGER}),@t19::@c16({type = INTEGER}),@t19::@c17({type = INTEGER}),@t19::@c18({type = INTEGER}),@t19::@c19({type = DECIMAL(7,2)}),@t19::@c20({type = DECIMAL(7,2)}),@t19::@c21({type = DECIMAL(7,2)}),@t19::@c22({type = DECIMAL(7,2)}),@t19::@c23({type = DECIMAL(7,2)}),@t19::@c24({type = DECIMAL(7,2)}),@t19::@c25({type = DECIMAL(7,2)}),@t19::@c26({type = DECIMAL(7,2)}),@t19::@c27({type = DECIMAL(7,2)}),@t19::@c28({type = DECIMAL(7,2)}),@t19::@c29({type = DECIMAL(7,2)}),@t19::@c30({type = DECIMAL(7,2)}),@t19::@c31({type = DECIMAL(7,2)}),@t19::@c32({type = DECIMAL(7,2)}),@t19::@c33({type = DECIMAL(7,2)}),@t19::@c34({type = INTEGER}),@t19::@c35({type = VARCHAR}),@t19::@c36({type = DATE}),@t19::@c37({type = INTEGER}),@t19::@c38({type = INTEGER}),@t19::@c39({type = INTEGER}),@t19::@c40({type = INTEGER}),@t19::@c41({type = INTEGER}),@t19::@c42({type = INTEGER}),@t19::@c43({type = INTEGER}),@t19::@c44({type = INTEGER}),@t19::@c45({type = INTEGER}),@t19::@c46({type = INTEGER}),@t19::@c47({type = INTEGER}),@t19::@c48({type = VARCHAR}),@t19::@c49({type = VARCHAR}),@t19::@c50({type = VARCHAR}),@t19::@c51({type = VARCHAR}),@t19::@c52({type = VARCHAR}),@t19::@c53({type = INTEGER}),@t19::@c54({type = INTEGER}),@t19::@c55({type = INTEGER}),@t19::@c56({type = INTEGER}),@t19::@c57({type = VARCHAR}),@t19::@c58({type = VARCHAR}),@t19::@c59({type = VARCHAR}),@t19::@c60({type = VARCHAR}),@t19::@c61({type = VARCHAR}),@t19::@c62({type = INTEGER}),@t37::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection #[55.0] : INTEGER
      duck.projection #[55.1] : INTEGER
      duck.projection #[55.2] : INTEGER
      duck.projection #[55.3] : INTEGER
      duck.projection #[55.4] : VARCHAR
      duck.projection #[55.5] : INTEGER
      duck.projection #[55.6] : VARCHAR
      duck.projection #[55.7] : VARCHAR
      duck.projection #[55.8] : VARCHAR
      duck.projection #[55.9] : INTEGER
      duck.projection #[55.10] : VARCHAR
      duck.projection #[55.11] : INTEGER
      duck.projection #[55.12] : INTEGER
      duck.projection #[55.13] : INTEGER
      duck.projection #[55.14] : BOOLEAN
      duck.projection #[55.15] : BOOLEAN
      duck.aggregate #[47.2] : INTEGER
      duck.projection #[51.0] : INTEGER
      duck.projection #[51.1] : INTEGER
      duck.projection #[51.2] : INTEGER
      duck.projection #[51.3] : INTEGER
      duck.projection #[51.4] : VARCHAR
      duck.projection #[51.5] : INTEGER
      duck.projection #[51.6] : VARCHAR
      duck.projection #[51.7] : VARCHAR
      duck.projection #[51.8] : VARCHAR
      duck.projection #[51.9] : INTEGER
      duck.projection #[51.10] : VARCHAR
      duck.projection #[51.11] : INTEGER
      duck.projection #[51.12] : INTEGER
      duck.projection #[51.13] : INTEGER
      duck.projection #[51.14] : BOOLEAN
      duck.projection #[34.0] : BOOLEAN
      duck.comparison_join mark (c_customer_sk IS NOT DISTINCT FROM c_customer_sk) : BOOLEAN
      duck.projection @web_sales::@ws_sold_date_sk : INTEGER
      duck.projection @web_sales::@ws_sold_time_sk : INTEGER
      duck.projection @web_sales::@ws_ship_date_sk : INTEGER
      duck.projection @web_sales::@ws_item_sk : INTEGER
      duck.projection @web_sales::@ws_bill_customer_sk : INTEGER
      duck.projection @web_sales::@ws_bill_cdemo_sk : INTEGER
      duck.projection @web_sales::@ws_bill_hdemo_sk : INTEGER
      duck.projection @web_sales::@ws_bill_addr_sk : INTEGER
      duck.projection @web_sales::@ws_ship_customer_sk : INTEGER
      duck.projection @web_sales::@ws_ship_cdemo_sk : INTEGER
      duck.projection @web_sales::@ws_ship_hdemo_sk : INTEGER
      duck.projection @web_sales::@ws_ship_addr_sk : INTEGER
      duck.projection @web_sales::@ws_web_page_sk : INTEGER
      duck.projection @web_sales::@ws_web_site_sk : INTEGER
      duck.projection @web_sales::@ws_ship_mode_sk : INTEGER
      duck.projection @web_sales::@ws_warehouse_sk : INTEGER
      duck.projection @web_sales::@ws_promo_sk : INTEGER
      duck.projection @web_sales::@ws_order_number : INTEGER
      duck.projection @web_sales::@ws_quantity : INTEGER
      duck.projection @web_sales::@ws_wholesale_cost : DECIMAL(7,2)
      duck.projection @web_sales::@ws_list_price : DECIMAL(7,2)
      duck.projection @web_sales::@ws_sales_price : DECIMAL(7,2)
      duck.projection @web_sales::@ws_ext_discount_amt : DECIMAL(7,2)
      duck.projection @web_sales::@ws_ext_sales_price : DECIMAL(7,2)
      duck.projection @web_sales::@ws_ext_wholesale_cost : DECIMAL(7,2)
      duck.projection @web_sales::@ws_ext_list_price : DECIMAL(7,2)
      duck.projection @web_sales::@ws_ext_tax : DECIMAL(7,2)
      duck.projection @web_sales::@ws_coupon_amt : DECIMAL(7,2)
      duck.projection @web_sales::@ws_ext_ship_cost : DECIMAL(7,2)
      duck.projection @web_sales::@ws_net_paid : DECIMAL(7,2)
      duck.projection @web_sales::@ws_net_paid_inc_tax : DECIMAL(7,2)
      duck.projection @web_sales::@ws_net_paid_inc_ship : DECIMAL(7,2)
      duck.projection @web_sales::@ws_net_paid_inc_ship_tax : DECIMAL(7,2)
      duck.projection @web_sales::@ws_net_profit : DECIMAL(7,2)
      duck.projection @date_dim_2::@d_date_sk : INTEGER
      duck.projection @date_dim_2::@d_date_id : VARCHAR
      duck.projection @date_dim_2::@d_date : DATE
      duck.projection @date_dim_2::@d_month_seq : INTEGER
      duck.projection @date_dim_2::@d_week_seq : INTEGER
      duck.projection @date_dim_2::@d_quarter_seq : INTEGER
      duck.projection @date_dim_2::@d_year : INTEGER
      duck.projection @date_dim_2::@d_dow : INTEGER
      duck.projection @date_dim_2::@d_moy : INTEGER
      duck.projection @date_dim_2::@d_dom : INTEGER
      duck.projection @date_dim_2::@d_qoy : INTEGER
      duck.projection @date_dim_2::@d_fy_year : INTEGER
      duck.projection @date_dim_2::@d_fy_quarter_seq : INTEGER
      duck.projection @date_dim_2::@d_fy_week_seq : INTEGER
      duck.projection @date_dim_2::@d_day_name : VARCHAR
      duck.projection @date_dim_2::@d_quarter_name : VARCHAR
      duck.projection @date_dim_2::@d_holiday : VARCHAR
      duck.projection @date_dim_2::@d_weekend : VARCHAR
      duck.projection @date_dim_2::@d_following_holiday : VARCHAR
      duck.projection @date_dim_2::@d_first_dom : INTEGER
      duck.projection @date_dim_2::@d_last_dom : INTEGER
      duck.projection @date_dim_2::@d_same_day_ly : INTEGER
      duck.projection @date_dim_2::@d_same_day_lq : INTEGER
      duck.projection @date_dim_2::@d_current_day : VARCHAR
      duck.projection @date_dim_2::@d_current_week : VARCHAR
      duck.projection @date_dim_2::@d_current_month : VARCHAR
      duck.projection @date_dim_2::@d_current_quarter : VARCHAR
      duck.projection @date_dim_2::@d_current_year : VARCHAR
      duck.projection @web_sales::@ws_bill_customer_sk : INTEGER
      duck.filter (@web_sales::@ws_sold_date_sk = @date_dim_2::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_2::@d_year = CAST(2000 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_2::@d_moy >= CAST(4 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_2::@d_moy <= (4 + 3)) : BOOLEAN
      duck.comparison_join semi (@web_sales::@ws_bill_customer_sk = c_customer_sk) : BOOLEAN
      tuples.return
    }
    %15 = dbq.fence %13, %14 computes : [@t58::@c0({type = INTEGER}),@t58::@c1({type = INTEGER}),@t58::@c2({type = INTEGER}),@t58::@c3({type = INTEGER}),@t58::@c4({type = VARCHAR}),@t58::@c5({type = INTEGER}),@t58::@c6({type = VARCHAR}),@t58::@c7({type = VARCHAR}),@t58::@c8({type = VARCHAR}),@t58::@c9({type = INTEGER}),@t58::@c10({type = VARCHAR}),@t58::@c11({type = INTEGER}),@t58::@c12({type = INTEGER}),@t58::@c13({type = INTEGER}),@t58::@c14({type = BOOLEAN}),@t58::@c15({type = BOOLEAN})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t56::@c0 : INTEGER
      duck.projection @t56::@c1 : INTEGER
      duck.projection @t56::@c2 : INTEGER
      duck.projection @t56::@c3 : INTEGER
      duck.projection @t56::@c4 : VARCHAR
      duck.projection @t56::@c5 : INTEGER
      duck.projection @t56::@c6 : VARCHAR
      duck.projection @t56::@c7 : VARCHAR
      duck.projection @t56::@c8 : VARCHAR
      duck.projection @t56::@c9 : INTEGER
      duck.projection @t56::@c10 : VARCHAR
      duck.projection @t56::@c11 : INTEGER
      duck.projection @t56::@c12 : INTEGER
      duck.projection @t56::@c13 : INTEGER
      duck.projection @t56::@c14 : BOOLEAN
      duck.projection @t56::@c15 : BOOLEAN
      tuples.return
    }
    %16 = dbq.fence %7, %8 computes : [@t65::@c0({type = INTEGER}),@t65::@c1({type = INTEGER}),@t65::@c2({type = INTEGER}),@t65::@c3({type = INTEGER}),@t65::@c4({type = VARCHAR}),@t65::@c5({type = INTEGER}),@t65::@c6({type = VARCHAR}),@t65::@c7({type = VARCHAR}),@t65::@c8({type = VARCHAR}),@t65::@c9({type = INTEGER}),@t65::@c10({type = VARCHAR}),@t65::@c11({type = INTEGER}),@t65::@c12({type = INTEGER}),@t65::@c13({type = INTEGER}),@t65::@c14({type = BOOLEAN}),@t65::@c15({type = BOOLEAN}),@t65::@c16({type = BOOLEAN}),@t61::@c0({type = INTEGER}),@t63::@c0({type = INTEGER}),@t63::@c1({type = INTEGER}),@t63::@c2({type = INTEGER}),@t63::@c3({type = INTEGER}),@t63::@c4({type = VARCHAR}),@t63::@c5({type = INTEGER}),@t63::@c6({type = VARCHAR}),@t63::@c7({type = VARCHAR}),@t63::@c8({type = VARCHAR}),@t63::@c9({type = INTEGER}),@t63::@c10({type = VARCHAR}),@t63::@c11({type = INTEGER}),@t63::@c12({type = INTEGER}),@t63::@c13({type = INTEGER}),@t63::@c14({type = BOOLEAN}),@t63::@c15({type = BOOLEAN}),@t64::@c0({type = INTEGER}),@t64::@c1({type = INTEGER}),@t64::@c2({type = INTEGER}),@t64::@c3({type = INTEGER}),@t64::@c4({type = VARCHAR}),@t64::@c5({type = INTEGER}),@t64::@c6({type = VARCHAR}),@t64::@c7({type = VARCHAR}),@t64::@c8({type = VARCHAR}),@t64::@c9({type = INTEGER}),@t64::@c10({type = VARCHAR}),@t64::@c11({type = INTEGER}),@t64::@c12({type = INTEGER}),@t64::@c13({type = INTEGER}),@t64::@c14({type = BOOLEAN}),@t64::@c15({type = BOOLEAN}),@t64::@c16({type = BOOLEAN}),@t35::@c0({type = BOOLEAN}),@t60::@c0({type = INTEGER}),@t60::@c1({type = INTEGER}),@t60::@c2({type = INTEGER}),@t60::@c3({type = INTEGER}),@t60::@c4({type = VARCHAR}),@t60::@c5({type = INTEGER}),@t60::@c6({type = VARCHAR}),@t60::@c7({type = VARCHAR}),@t60::@c8({type = VARCHAR}),@t60::@c9({type = INTEGER}),@t60::@c10({type = VARCHAR}),@t60::@c11({type = INTEGER}),@t60::@c12({type = INTEGER}),@t60::@c13({type = INTEGER}),@t60::@c14({type = BOOLEAN}),@t60::@c15({type = BOOLEAN}),@t27::@c0({type = INTEGER}),@t27::@c1({type = INTEGER}),@t27::@c2({type = INTEGER}),@t27::@c3({type = INTEGER}),@t27::@c4({type = INTEGER}),@t27::@c5({type = INTEGER}),@t27::@c6({type = INTEGER}),@t27::@c7({type = INTEGER}),@t27::@c8({type = INTEGER}),@t27::@c9({type = INTEGER}),@t27::@c10({type = INTEGER}),@t27::@c11({type = INTEGER}),@t27::@c12({type = INTEGER}),@t27::@c13({type = INTEGER}),@t27::@c14({type = INTEGER}),@t27::@c15({type = INTEGER}),@t27::@c16({type = INTEGER}),@t27::@c17({type = INTEGER}),@t27::@c18({type = INTEGER}),@t27::@c19({type = DECIMAL(7,2)}),@t27::@c20({type = DECIMAL(7,2)}),@t27::@c21({type = DECIMAL(7,2)}),@t27::@c22({type = DECIMAL(7,2)}),@t27::@c23({type = DECIMAL(7,2)}),@t27::@c24({type = DECIMAL(7,2)}),@t27::@c25({type = DECIMAL(7,2)}),@t27::@c26({type = DECIMAL(7,2)}),@t27::@c27({type = DECIMAL(7,2)}),@t27::@c28({type = DECIMAL(7,2)}),@t27::@c29({type = DECIMAL(7,2)}),@t27::@c30({type = DECIMAL(7,2)}),@t27::@c31({type = DECIMAL(7,2)}),@t27::@c32({type = DECIMAL(7,2)}),@t27::@c33({type = DECIMAL(7,2)}),@t27::@c34({type = INTEGER}),@t27::@c35({type = VARCHAR}),@t27::@c36({type = DATE}),@t27::@c37({type = INTEGER}),@t27::@c38({type = INTEGER}),@t27::@c39({type = INTEGER}),@t27::@c40({type = INTEGER}),@t27::@c41({type = INTEGER}),@t27::@c42({type = INTEGER}),@t27::@c43({type = INTEGER}),@t27::@c44({type = INTEGER}),@t27::@c45({type = INTEGER}),@t27::@c46({type = INTEGER}),@t27::@c47({type = INTEGER}),@t27::@c48({type = VARCHAR}),@t27::@c49({type = VARCHAR}),@t27::@c50({type = VARCHAR}),@t27::@c51({type = VARCHAR}),@t27::@c52({type = VARCHAR}),@t27::@c53({type = INTEGER}),@t27::@c54({type = INTEGER}),@t27::@c55({type = INTEGER}),@t27::@c56({type = INTEGER}),@t27::@c57({type = VARCHAR}),@t27::@c58({type = VARCHAR}),@t27::@c59({type = VARCHAR}),@t27::@c60({type = VARCHAR}),@t27::@c61({type = VARCHAR}),@t27::@c62({type = INTEGER}),@t38::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection #[64.0] : INTEGER
      duck.projection #[64.1] : INTEGER
      duck.projection #[64.2] : INTEGER
      duck.projection #[64.3] : INTEGER
      duck.projection #[64.4] : VARCHAR
      duck.projection #[64.5] : INTEGER
      duck.projection #[64.6] : VARCHAR
      duck.projection #[64.7] : VARCHAR
      duck.projection #[64.8] : VARCHAR
      duck.projection #[64.9] : INTEGER
      duck.projection #[64.10] : VARCHAR
      duck.projection #[64.11] : INTEGER
      duck.projection #[64.12] : INTEGER
      duck.projection #[64.13] : INTEGER
      duck.projection #[64.14] : BOOLEAN
      duck.projection #[64.15] : BOOLEAN
      duck.projection #[64.16] : BOOLEAN
      duck.aggregate #[56.2] : INTEGER
      duck.projection #[60.0] : INTEGER
      duck.projection #[60.1] : INTEGER
      duck.projection #[60.2] : INTEGER
      duck.projection #[60.3] : INTEGER
      duck.projection #[60.4] : VARCHAR
      duck.projection #[60.5] : INTEGER
      duck.projection #[60.6] : VARCHAR
      duck.projection #[60.7] : VARCHAR
      duck.projection #[60.8] : VARCHAR
      duck.projection #[60.9] : INTEGER
      duck.projection #[60.10] : VARCHAR
      duck.projection #[60.11] : INTEGER
      duck.projection #[60.12] : INTEGER
      duck.projection #[60.13] : INTEGER
      duck.projection #[60.14] : BOOLEAN
      duck.projection #[60.15] : BOOLEAN
      duck.projection #[35.0] : BOOLEAN
      duck.comparison_join mark (c_customer_sk IS NOT DISTINCT FROM c_customer_sk) : BOOLEAN
      duck.projection @catalog_sales::@cs_sold_date_sk : INTEGER
      duck.projection @catalog_sales::@cs_sold_time_sk : INTEGER
      duck.projection @catalog_sales::@cs_ship_date_sk : INTEGER
      duck.projection @catalog_sales::@cs_bill_customer_sk : INTEGER
      duck.projection @catalog_sales::@cs_bill_cdemo_sk : INTEGER
      duck.projection @catalog_sales::@cs_bill_hdemo_sk : INTEGER
      duck.projection @catalog_sales::@cs_bill_addr_sk : INTEGER
      duck.projection @catalog_sales::@cs_ship_customer_sk : INTEGER
      duck.projection @catalog_sales::@cs_ship_cdemo_sk : INTEGER
      duck.projection @catalog_sales::@cs_ship_hdemo_sk : INTEGER
      duck.projection @catalog_sales::@cs_ship_addr_sk : INTEGER
      duck.projection @catalog_sales::@cs_call_center_sk : INTEGER
      duck.projection @catalog_sales::@cs_catalog_page_sk : INTEGER
      duck.projection @catalog_sales::@cs_ship_mode_sk : INTEGER
      duck.projection @catalog_sales::@cs_warehouse_sk : INTEGER
      duck.projection @catalog_sales::@cs_item_sk : INTEGER
      duck.projection @catalog_sales::@cs_promo_sk : INTEGER
      duck.projection @catalog_sales::@cs_order_number : INTEGER
      duck.projection @catalog_sales::@cs_quantity : INTEGER
      duck.projection @catalog_sales::@cs_wholesale_cost : DECIMAL(7,2)
      duck.projection @catalog_sales::@cs_list_price : DECIMAL(7,2)
      duck.projection @catalog_sales::@cs_sales_price : DECIMAL(7,2)
      duck.projection @catalog_sales::@cs_ext_discount_amt : DECIMAL(7,2)
      duck.projection @catalog_sales::@cs_ext_sales_price : DECIMAL(7,2)
      duck.projection @catalog_sales::@cs_ext_wholesale_cost : DECIMAL(7,2)
      duck.projection @catalog_sales::@cs_ext_list_price : DECIMAL(7,2)
      duck.projection @catalog_sales::@cs_ext_tax : DECIMAL(7,2)
      duck.projection @catalog_sales::@cs_coupon_amt : DECIMAL(7,2)
      duck.projection @catalog_sales::@cs_ext_ship_cost : DECIMAL(7,2)
      duck.projection @catalog_sales::@cs_net_paid : DECIMAL(7,2)
      duck.projection @catalog_sales::@cs_net_paid_inc_tax : DECIMAL(7,2)
      duck.projection @catalog_sales::@cs_net_paid_inc_ship : DECIMAL(7,2)
      duck.projection @catalog_sales::@cs_net_paid_inc_ship_tax : DECIMAL(7,2)
      duck.projection @catalog_sales::@cs_net_profit : DECIMAL(7,2)
      duck.projection @date_dim_3::@d_date_sk : INTEGER
      duck.projection @date_dim_3::@d_date_id : VARCHAR
      duck.projection @date_dim_3::@d_date : DATE
      duck.projection @date_dim_3::@d_month_seq : INTEGER
      duck.projection @date_dim_3::@d_week_seq : INTEGER
      duck.projection @date_dim_3::@d_quarter_seq : INTEGER
      duck.projection @date_dim_3::@d_year : INTEGER
      duck.projection @date_dim_3::@d_dow : INTEGER
      duck.projection @date_dim_3::@d_moy : INTEGER
      duck.projection @date_dim_3::@d_dom : INTEGER
      duck.projection @date_dim_3::@d_qoy : INTEGER
      duck.projection @date_dim_3::@d_fy_year : INTEGER
      duck.projection @date_dim_3::@d_fy_quarter_seq : INTEGER
      duck.projection @date_dim_3::@d_fy_week_seq : INTEGER
      duck.projection @date_dim_3::@d_day_name : VARCHAR
      duck.projection @date_dim_3::@d_quarter_name : VARCHAR
      duck.projection @date_dim_3::@d_holiday : VARCHAR
      duck.projection @date_dim_3::@d_weekend : VARCHAR
      duck.projection @date_dim_3::@d_following_holiday : VARCHAR
      duck.projection @date_dim_3::@d_first_dom : INTEGER
      duck.projection @date_dim_3::@d_last_dom : INTEGER
      duck.projection @date_dim_3::@d_same_day_ly : INTEGER
      duck.projection @date_dim_3::@d_same_day_lq : INTEGER
      duck.projection @date_dim_3::@d_current_day : VARCHAR
      duck.projection @date_dim_3::@d_current_week : VARCHAR
      duck.projection @date_dim_3::@d_current_month : VARCHAR
      duck.projection @date_dim_3::@d_current_quarter : VARCHAR
      duck.projection @date_dim_3::@d_current_year : VARCHAR
      duck.projection @catalog_sales::@cs_ship_customer_sk : INTEGER
      duck.filter (@catalog_sales::@cs_sold_date_sk = @date_dim_3::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_3::@d_year = CAST(2000 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_3::@d_moy >= CAST(4 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_3::@d_moy <= (4 + 3)) : BOOLEAN
      duck.comparison_join semi (@catalog_sales::@cs_ship_customer_sk = c_customer_sk) : BOOLEAN
      tuples.return
    }
    %17 = dbq.fence %15, %16 computes : [@out::@cd_gender({type = VARCHAR}),@out::@cd_marital_status({type = VARCHAR}),@out::@cd_education_status({type = VARCHAR}),@out::@cnt1({type = BIGINT}),@out::@cd_purchase_estimate({type = INTEGER}),@out::@cnt2({type = BIGINT}),@out::@cd_credit_rating({type = VARCHAR}),@out::@cnt3({type = BIGINT}),@out::@cd_dep_count({type = INTEGER}),@out::@cnt4({type = BIGINT}),@out::@cd_dep_employed_count({type = INTEGER}),@out::@cnt5({type = BIGINT}),@out::@cd_dep_college_count({type = INTEGER}),@out::@cnt6({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection cd_gender : VARCHAR
      duck.projection cd_marital_status : VARCHAR
      duck.projection cd_education_status : VARCHAR
      duck.projection cnt1 : BIGINT
      duck.projection cd_purchase_estimate : INTEGER
      duck.projection cnt2 : BIGINT
      duck.projection cd_credit_rating : VARCHAR
      duck.projection cnt3 : BIGINT
      duck.projection cd_dep_count : INTEGER
      duck.projection cnt4 : BIGINT
      duck.projection cd_dep_employed_count : INTEGER
      duck.projection cnt5 : BIGINT
      duck.projection cd_dep_college_count : INTEGER
      duck.projection cnt6 : BIGINT
      duck.aggregate @t65::@c6 : VARCHAR
      duck.aggregate @t65::@c7 : VARCHAR
      duck.aggregate @t65::@c8 : VARCHAR
      duck.aggregate @t65::@c9 : INTEGER
      duck.aggregate @t65::@c10 : VARCHAR
      duck.aggregate @t65::@c11 : INTEGER
      duck.aggregate @t65::@c12 : INTEGER
      duck.aggregate @t65::@c13 : INTEGER
      duck.aggregate count_star() : BIGINT
      duck.filter (@t65::@c15 OR @t65::@c16) : BOOLEAN
      tuples.return
    }
    dbq.result %17 [@out::@cd_gender,@out::@cd_marital_status,@out::@cd_education_status,@out::@cnt1,@out::@cd_purchase_estimate,@out::@cnt2,@out::@cd_credit_rating,@out::@cnt3,@out::@cd_dep_count,@out::@cnt4,@out::@cd_dep_employed_count,@out::@cnt5,@out::@cd_dep_college_count,@out::@cnt6] => ["cd_gender", "cd_marital_status", "cd_education_status", "cnt1", "cd_purchase_estimate", "cnt2", "cd_credit_rating", "cnt3", "cd_dep_count", "cnt4", "cd_dep_employed_count", "cnt5", "cd_dep_college_count", "cnt6"] {result_id = 0 : i32, workers = 8}
    return
  }
}
