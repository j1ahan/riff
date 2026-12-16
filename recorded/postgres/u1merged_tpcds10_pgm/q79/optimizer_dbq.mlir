module {
  dbq.table @customer {columns = {c_customer_sk = INTEGER, c_first_name = VARCHAR, c_last_name = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_dow = INTEGER, d_year = INTEGER}}
  dbq.table @household_demographics {columns = {hd_demo_sk = INTEGER, hd_dep_count = INTEGER, hd_vehicle_count = INTEGER}}
  dbq.table @store {columns = {s_city = VARCHAR, s_number_employees = INTEGER, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_addr_sk = INTEGER, ss_coupon_amt = DECIMAL, ss_customer_sk = INTEGER, ss_hdemo_sk = INTEGER, ss_net_profit = DECIMAL, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER, ss_ticket_number = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64, pg_access = "index", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_customer_sk)"} strategy = full columns: {c_customer_sk => @customer::@c_customer_sk({type = INTEGER}), c_first_name => @customer::@c_first_name({type = VARCHAR}), c_last_name => @customer::@c_last_name({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["(d_dow = 1) AND (d_year = ANY ('{1999,2000,2001}'))"], rows = 155.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_dow => @date_dim::@d_dow({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(hd_dep_count = 9) OR (hd_vehicle_count > 3)"], rows = 1800.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64, pg_access = "index", pg_index = "household_demographics_pkey", pg_indexes = "household_demographics_pkey on (hd_demo_sk)"} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics::@hd_vehicle_count({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(s_number_employees >= 200) AND (s_number_employees <= 295)"], rows = 94.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_city => @store::@s_city({type = VARCHAR}), s_number_employees => @store::@s_number_employees({type = INTEGER}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_addr_sk => @store_sales::@ss_addr_sk({type = INTEGER}), ss_coupon_amt => @store_sales::@ss_coupon_amt({type = DECIMAL}), ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_hdemo_sk => @store_sales::@ss_hdemo_sk({type = INTEGER}), ss_net_profit => @store_sales::@ss_net_profit({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %5 = dbq.join inner %1, %4  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 58458.0 : f64, pg_method = "hash"}
    %6 = dbq.join inner %3, %5  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 51461.0 : f64, pg_method = "hash"}
    %7 = dbq.join inner %2, %6  on [@household_demographics::@hd_demo_sk] = [@store_sales::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12290.0 : f64, pg_method = "nested_loop_memoize"}
    %8 = dbq.fence %7 computes : [@t5::@c0({type = VARCHAR}),@t5::@c1({type = VARCHAR}),@t5::@c2({type = VARCHAR}),@t5::@c3({type = VARCHAR}),@t5::@c4({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate ms.s_city : VARCHAR
      duck.aggregate ms.ss_ticket_number : VARCHAR
      duck.aggregate ms.amt : VARCHAR
      duck.aggregate ms.profit : VARCHAR
      duck.aggregate ms.ss_customer_sk : VARCHAR
      tuples.return
    } attributes {rows = 12290.0 : f64}
    %9 = dbq.join inner %8, %0  on [@t5::@c4] = [@customer::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12290.0 : f64, pg_method = "merge"}
    %10 = dbq.aggregate %9 [] computes : [@out::@c_last_name({type = VARCHAR}),@out::@c_first_name({type = VARCHAR}),@out::@substr({type = VARCHAR}),@out::@ss_ticket_number({type = INTEGER}),@out::@amt({type = DECIMAL}),@out::@profit({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @customer::@c_last_name : VARCHAR
      duck.projection @customer::@c_first_name : VARCHAR
      duck.projection substr(@t5::@c0, 1, 30) : VARCHAR
      duck.projection @t5::@c1 : INTEGER
      duck.projection @t5::@c2 : DECIMAL
      duck.projection @t5::@c3 : DECIMAL
      tuples.return
    }
    dbq.result %10 [@out::@c_last_name,@out::@c_first_name,@out::@substr,@out::@ss_ticket_number,@out::@amt,@out::@profit] => ["c_last_name", "c_first_name", "substr", "ss_ticket_number", "amt", "profit"] {result_id = 0 : i32, workers = 2}
    return
  }
}
