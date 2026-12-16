module {
  dbq.table @call_center {columns = {cc_call_center_id = VARCHAR, cc_call_center_sk = INTEGER, cc_manager = VARCHAR, cc_name = VARCHAR}}
  dbq.table @catalog_returns {columns = {cr_call_center_sk = INTEGER, cr_net_loss = DECIMAL, cr_returned_date_sk = INTEGER, cr_returning_customer_sk = INTEGER}}
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_current_cdemo_sk = INTEGER, c_current_hdemo_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_gmt_offset = DECIMAL}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_education_status = VARCHAR, cd_marital_status = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @household_demographics {columns = {hd_buy_potential = VARCHAR, hd_demo_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 24.0 : f64, table_identifier = "call_center", total_rows = 24.0 : f64, pg_access = "seq", pg_indexes = "call_center_pkey on (cc_call_center_sk)"} strategy = full columns: {cc_call_center_id => @call_center::@cc_call_center_id({type = VARCHAR}), cc_call_center_sk => @call_center::@cc_call_center_sk({type = INTEGER}), cc_manager => @call_center::@cc_manager({type = VARCHAR}), cc_name => @call_center::@cc_name({type = VARCHAR})}
    %1 = dbq.scan  {rows = 1439749.0 : f64, table_identifier = "catalog_returns", total_rows = 1439749.0 : f64, pg_access = "seq", pg_indexes = "catalog_returns_pkey on (cr_item_sk cr_order_number)"} strategy = full columns: {cr_call_center_sk => @catalog_returns::@cr_call_center_sk({type = INTEGER}), cr_net_loss => @catalog_returns::@cr_net_loss({type = DECIMAL}), cr_returned_date_sk => @catalog_returns::@cr_returned_date_sk({type = INTEGER}), cr_returning_customer_sk => @catalog_returns::@cr_returning_customer_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64, pg_access = "index", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_customer_sk)"} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_current_cdemo_sk => @customer::@c_current_cdemo_sk({type = INTEGER}), c_current_hdemo_sk => @customer::@c_current_hdemo_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["ca_gmt_offset = '-7'"], rows = 27433.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "index", pg_index = "customer_address_pkey", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_gmt_offset => @customer_address::@ca_gmt_offset({type = DECIMAL})}
    %4 = dbq.scan  {pushdown = ["((cd_marital_status = 'M') AND (cd_education_status = 'Unknown')) OR ((cd_marital_status = 'W') AND (cd_education_status = 'Advanced Degree'))"], rows = 107108.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64, pg_access = "index", pg_index = "customer_demographics_pkey", pg_indexes = "customer_demographics_pkey on (cd_demo_sk)"} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER}), cd_education_status => @customer_demographics::@cd_education_status({type = VARCHAR}), cd_marital_status => @customer_demographics::@cd_marital_status({type = VARCHAR})}
    %5 = dbq.scan  {pushdown = ["(d_year = 2000) AND (d_moy = 12)"], rows = 30.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["hd_buy_potential LIKE '501-1000%'"], rows = 1200.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64, pg_access = "index", pg_index = "household_demographics_pkey", pg_indexes = "household_demographics_pkey on (hd_demo_sk)"} strategy = full columns: {hd_buy_potential => @household_demographics::@hd_buy_potential({type = VARCHAR}), hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER})}
    %7 = dbq.join inner %5, %1  on [@date_dim::@d_date_sk] = [@catalog_returns::@cr_returned_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 591.0 : f64, pg_method = "hash"}
    %8 = dbq.join inner %0, %7  on [@call_center::@cc_call_center_sk] = [@catalog_returns::@cr_call_center_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 578.0 : f64, pg_method = "hash"}
    %9 = dbq.join inner %2, %8  on [@customer::@c_customer_sk] = [@catalog_returns::@cr_returning_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 566.0 : f64, pg_method = "nested_loop"}
    %10 = dbq.join inner %6, %9  on [@household_demographics::@hd_demo_sk] = [@customer::@c_current_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 91.0 : f64, pg_method = "nested_loop"}
    %11 = dbq.join inner %3, %10  on [@customer_address::@ca_address_sk] = [@customer::@c_current_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 10.0 : f64, pg_method = "nested_loop"}
    %12 = dbq.join inner %4, %11  on [@customer_demographics::@cd_demo_sk] = [@customer::@c_current_cdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %13 = dbq.aggregate %12 [] computes : [@out::@c0({type = VARCHAR}),@out::@c1({type = VARCHAR}),@out::@c2({type = VARCHAR}),@out::@c3({type = VARCHAR}),@out::@c4({type = VARCHAR}),@out::@c5({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @call_center::@cc_call_center_id : VARCHAR
      duck.aggregate @call_center::@cc_name : VARCHAR
      duck.aggregate @call_center::@cc_manager : VARCHAR
      duck.aggregate sum@catalog_returns::@cr_net_loss : VARCHAR
      duck.aggregate @customer_demographics::@cd_marital_status : VARCHAR
      duck.aggregate @customer_demographics::@cd_education_status : VARCHAR
      tuples.return
    }
    dbq.result %13 [@out::@c0,@out::@c1,@out::@c2,@out::@c3,@out::@c4,@out::@c5] => ["c0", "c1", "c2", "c3", "c4", "c5"] {result_id = 0 : i32, workers = 2}
    return
  }
}
