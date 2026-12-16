module {
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_current_cdemo_sk = INTEGER, c_current_hdemo_sk = INTEGER, c_customer_id = VARCHAR, c_first_name = VARCHAR, c_last_name = VARCHAR}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_city = VARCHAR}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER}}
  dbq.table @household_demographics {columns = {hd_demo_sk = INTEGER, hd_income_band_sk = INTEGER}}
  dbq.table @income_band {columns = {ib_income_band_sk = INTEGER, ib_lower_bound = INTEGER, ib_upper_bound = INTEGER}}
  dbq.table @store_returns {columns = {sr_cdemo_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64, pg_access = "seq", pg_indexes = "customer_pkey on (c_customer_sk)"} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_current_cdemo_sk => @customer::@c_current_cdemo_sk({type = INTEGER}), c_current_hdemo_sk => @customer::@c_current_hdemo_sk({type = INTEGER}), c_customer_id => @customer::@c_customer_id({type = VARCHAR}), c_first_name => @customer::@c_first_name({type = VARCHAR}), c_last_name => @customer::@c_last_name({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["ca_city = 'Hamilton'"], rows = 1858.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "seq", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_city => @customer_address::@ca_city({type = VARCHAR})}
    %2 = dbq.scan  {rows = 1920800.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64, pg_access = "index_only", pg_index = "customer_demographics_pkey", pg_indexes = "customer_demographics_pkey on (cd_demo_sk)"} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 7200.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64, pg_access = "seq", pg_indexes = "household_demographics_pkey on (hd_demo_sk)"} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER}), hd_income_band_sk => @household_demographics::@hd_income_band_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["(ib_lower_bound >= 51361) AND (ib_upper_bound <= 101361)"], rows = 7.0 : f64, table_identifier = "income_band", total_rows = 20.0 : f64, pg_access = "seq", pg_indexes = "income_band_pkey on (ib_income_band_sk)"} strategy = full columns: {ib_income_band_sk => @income_band::@ib_income_band_sk({type = INTEGER}), ib_lower_bound => @income_band::@ib_lower_bound({type = INTEGER}), ib_upper_bound => @income_band::@ib_upper_bound({type = INTEGER})}
    %5 = dbq.scan  {rows = 2875438.0 : f64, table_identifier = "store_returns", total_rows = 2875438.0 : f64, pg_access = "seq", pg_indexes = "store_returns_pkey on (sr_item_sk sr_ticket_number)"} strategy = full columns: {sr_cdemo_sk => @store_returns::@sr_cdemo_sk({type = INTEGER})}
    %6 = dbq.join inner %4, %3  on [@income_band::@ib_income_band_sk] = [@household_demographics::@hd_income_band_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2520.0 : f64, pg_method = "hash"}
    %7 = dbq.join inner %1, %0  on [@customer_address::@ca_address_sk] = [@customer::@c_current_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3716.0 : f64, pg_method = "hash"}
    %8 = dbq.join inner %6, %7  on [@household_demographics::@hd_demo_sk] = [@customer::@c_current_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1256.0 : f64, pg_method = "hash"}
    %9 = dbq.join inner %8, %5  on [@customer::@c_current_cdemo_sk] = [@store_returns::@sr_cdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3131.0 : f64, pg_method = "hash"}
    %10 = dbq.join inner %2, %9  on [@customer_demographics::@cd_demo_sk] = [@customer::@c_current_cdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1753.0 : f64, pg_method = "nested_loop"}
    %11 = dbq.aggregate %10 [] computes : [@out::@customer_id({type = VARCHAR}),@out::@customername({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @customer::@c_customer_id : VARCHAR
      duck.projection (COALESCE(@customer::@c_last_name, '') || ', ') || COALESCE(@customer::@c_first_name, '') : VARCHAR
      tuples.return
    }
    dbq.result %11 [@out::@customer_id,@out::@customername] => ["customer_id", "customername"] {result_id = 0 : i32, workers = 2}
    return
  }
}
