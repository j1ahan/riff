module {
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_customer_sk = INTEGER, c_first_name = VARCHAR, c_last_name = VARCHAR}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_city = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_dow = INTEGER, d_year = INTEGER}}
  dbq.table @household_demographics {columns = {hd_demo_sk = INTEGER, hd_dep_count = INTEGER, hd_vehicle_count = INTEGER}}
  dbq.table @store {columns = {s_city = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_addr_sk = INTEGER, ss_coupon_amt = DECIMAL, ss_customer_sk = INTEGER, ss_hdemo_sk = INTEGER, ss_net_profit = DECIMAL, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER, ss_ticket_number = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "index", pg_index = "customer_address_pkey", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @current_addr::@ca_address_sk({type = INTEGER}), ca_city => @current_addr::@ca_city({type = VARCHAR})}
    %2 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "index", pg_index = "customer_address_pkey", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_city => @customer_address::@ca_city({type = VARCHAR})}
    %4 = dbq.scan  {pushdown = ["(hd_dep_count = 8) OR (hd_vehicle_count = 4)"], rows = 1800.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64, pg_access = "index", pg_index = "household_demographics_pkey", pg_indexes = "household_demographics_pkey on (hd_demo_sk)"} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics::@hd_vehicle_count({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["s_city = ANY ('{'Five Points',Riverside,Fairview,Midway,'Pleasant Hill'}')"], rows = 86.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_city => @store::@s_city({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(d_dow = ANY ('{6,0}')) AND (d_year = ANY ('{1999,2000,2001}'))"], rows = 313.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_dow => @date_dim::@d_dow({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %6 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_addr_sk => @store_sales::@ss_addr_sk({type = INTEGER}), ss_coupon_amt => @store_sales::@ss_coupon_amt({type = DECIMAL}), ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_hdemo_sk => @store_sales::@ss_hdemo_sk({type = INTEGER}), ss_net_profit => @store_sales::@ss_net_profit({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %7 = dbq.join inner %3, %6  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 118048.0 : f64, pg_method = "hash"}
    %8 = dbq.join inner %5, %7  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 95075.0 : f64, pg_method = "hash"}
    %9 = dbq.join inner %4, %8  on [@household_demographics::@hd_demo_sk] = [@store_sales::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {method = "hash", nulls_equal = [0 : i8], rows = 22705.0 : f64, pg_method = "nested_loop_memoize"}
    %10 = dbq.join inner %2, %9  on [@customer_address::@ca_address_sk] = [@store_sales::@ss_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 21667.0 : f64, pg_method = "nested_loop"}
    %11 = dbq.fence %10 computes : [@t7::@c0({type = VARCHAR}),@t7::@c1({type = VARCHAR}),@t7::@c2({type = VARCHAR}),@t7::@c3({type = VARCHAR}),@t7::@c4({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate dn.bought_city : VARCHAR
      duck.aggregate dn.ss_ticket_number : VARCHAR
      duck.aggregate dn.amt : VARCHAR
      duck.aggregate dn.profit : VARCHAR
      duck.aggregate dn.ss_customer_sk : VARCHAR
      tuples.return
    } attributes {rows = 21667.0 : f64}
    %1 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64, pg_access = "index", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_customer_sk)"} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER}), c_first_name => @customer::@c_first_name({type = VARCHAR}), c_last_name => @customer::@c_last_name({type = VARCHAR})}
    %12 = dbq.join inner %11, %1  on [@t7::@c4] = [@customer::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 21667.0 : f64, pg_method = "merge"}
    %13 = dbq.join inner %0, %12  on [@current_addr::@ca_address_sk] = [@customer::@c_current_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 21633.0 : f64, pg_method = "nested_loop"}
    %14 = dbq.aggregate %13 [] computes : [@out::@c_last_name({type = VARCHAR}),@out::@c_first_name({type = VARCHAR}),@out::@ca_city({type = VARCHAR}),@out::@bought_city({type = VARCHAR}),@out::@ss_ticket_number({type = INTEGER}),@out::@amt({type = DECIMAL}),@out::@profit({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @customer::@c_last_name : VARCHAR
      duck.projection @customer::@c_first_name : VARCHAR
      duck.projection @current_addr::@ca_city : VARCHAR
      duck.projection @t7::@c0 : VARCHAR
      duck.projection @t7::@c1 : INTEGER
      duck.projection @t7::@c2 : DECIMAL
      duck.projection @t7::@c3 : DECIMAL
      duck.filter @current_addr::@ca_city <> @t7::@c0 : BOOLEAN
      tuples.return
    }
    dbq.result %14 [@out::@c_last_name,@out::@c_first_name,@out::@ca_city,@out::@bought_city,@out::@ss_ticket_number,@out::@amt,@out::@profit] => ["c_last_name", "c_first_name", "ca_city", "bought_city", "ss_ticket_number", "amt", "profit"] {result_id = 0 : i32, workers = 2}
    return
  }
}
