module {
  dbq.table @customer {columns = {c_customer_sk = INTEGER, c_first_name = VARCHAR, c_last_name = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_dow = INTEGER, d_year = INTEGER}}
  dbq.table @household_demographics {columns = {hd_demo_sk = INTEGER, hd_dep_count = INTEGER, hd_vehicle_count = INTEGER}}
  dbq.table @store {columns = {s_city = VARCHAR, s_number_employees = INTEGER, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_addr_sk = INTEGER, ss_coupon_amt = DECIMAL(7,2), ss_customer_sk = INTEGER, ss_hdemo_sk = INTEGER, ss_net_profit = DECIMAL(7,2), ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER, ss_ticket_number = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 176944.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_addr_sk => @store_sales::@ss_addr_sk({type = INTEGER}), ss_coupon_amt => @store_sales::@ss_coupon_amt({type = DECIMAL(7,2)}), ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_hdemo_sk => @store_sales::@ss_hdemo_sk({type = INTEGER}), ss_net_profit => @store_sales::@ss_net_profit({type = DECIMAL(7,2)}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(d_dow = CAST(1 AS INTEGER)) AND (d_year IN (CAST(1999 AS INTEGER), (1999 + 1), (1999 + 2)))"], rows = 10436.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_dow => @date_dim::@d_dow({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(s_number_employees >= CAST(200 AS INTEGER)) AND (s_number_employees <= CAST(295 AS INTEGER))"], rows = 20.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_city => @store::@s_city({type = VARCHAR}), s_number_employees => @store::@s_number_employees({type = INTEGER}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(hd_dep_count = CAST(9 AS INTEGER)) OR (hd_vehicle_count > CAST(3 AS INTEGER))"], rows = 1440.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics::@hd_vehicle_count({type = INTEGER})}
    %4 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_customer_sk => @customer::@c_customer_sk({type = INTEGER}), c_first_name => @customer::@c_first_name({type = VARCHAR}), c_last_name => @customer::@c_last_name({type = VARCHAR})}
    %5 = dbq.join inner %1, %0  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4114596.0 : f64}
    %6 = dbq.join inner %2, %5  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 822919.0 : f64}
    %7 = dbq.join inner %3, %6  on [@household_demographics::@hd_demo_sk] = [@store_sales::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 176945.0 : f64}
    %8 = dbq.fence %7 computes : [@t4::@c0({type = INTEGER}),@t4::@c1({type = INTEGER}),@t4::@c2({type = VARCHAR}),@t4::@c3({type = DECIMAL(38,2)}),@t4::@c4({type = DECIMAL(38,2)}),@t5::@c0({type = INTEGER}),@t5::@c1({type = INTEGER}),@t5::@c2({type = INTEGER}),@t5::@c3({type = VARCHAR}),@t6::@c0({type = DECIMAL(38,2)}),@t6::@c1({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection ss_ticket_number : INTEGER
      duck.projection ss_customer_sk : INTEGER
      duck.projection s_city : VARCHAR
      duck.projection amt : DECIMAL(38,2)
      duck.projection profit : DECIMAL(38,2)
      duck.aggregate @store_sales::@ss_ticket_number : INTEGER
      duck.aggregate @store_sales::@ss_customer_sk : INTEGER
      duck.aggregate @store_sales::@ss_addr_sk : INTEGER
      duck.aggregate @store::@s_city : VARCHAR
      duck.aggregate sum(@store_sales::@ss_coupon_amt) : DECIMAL(38,2)
      duck.aggregate sum(@store_sales::@ss_net_profit) : DECIMAL(38,2)
      tuples.return
    } attributes {rows = 176944.0 : f64}
    %9 = dbq.join inner %8, %4  on [@t4::@c1] = [@customer::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 171763.0 : f64}
    %10 = dbq.aggregate %9 [] computes : [@out::@c_last_name({type = VARCHAR}),@out::@c_first_name({type = VARCHAR}),@out::@substr_s_city__CAST_1_AS_BIGINT___CAST_30_AS_BIGINT__({type = VARCHAR}),@out::@ss_ticket_number({type = INTEGER}),@out::@amt({type = DECIMAL(38,2)}),@out::@profit({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @customer::@c_last_name : VARCHAR
      duck.projection @customer::@c_first_name : VARCHAR
      duck.projection substr(@t4::@c2, CAST(1 AS BIGINT), CAST(30 AS BIGINT)) : VARCHAR
      duck.projection @t4::@c0 : INTEGER
      duck.projection @t4::@c3 : DECIMAL(38,2)
      duck.projection @t4::@c4 : DECIMAL(38,2)
      tuples.return
    }
    dbq.result %10 [@out::@c_last_name,@out::@c_first_name,@out::@substr_s_city__CAST_1_AS_BIGINT___CAST_30_AS_BIGINT__,@out::@ss_ticket_number,@out::@amt,@out::@profit] => ["c_last_name", "c_first_name", "substr_s_city__CAST_1_AS_BIGINT___CAST_30_AS_BIGINT__", "ss_ticket_number", "amt", "profit"] {result_id = 0 : i32, workers = 8}
    return
  }
}
