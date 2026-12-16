module {
  dbq.table @call_center {columns = {cc_call_center_id = VARCHAR, cc_call_center_sk = INTEGER, cc_manager = VARCHAR, cc_name = VARCHAR}}
  dbq.table @catalog_returns {columns = {cr_call_center_sk = INTEGER, cr_net_loss = DECIMAL(7,2), cr_returned_date_sk = INTEGER, cr_returning_customer_sk = INTEGER}}
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_current_cdemo_sk = INTEGER, c_current_hdemo_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_gmt_offset = DECIMAL(5,2)}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_education_status = VARCHAR, cd_marital_status = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @household_demographics {columns = {hd_buy_potential = VARCHAR, hd_demo_sk = INTEGER}}
  func.func @main() {
    %2 = dbq.scan  {pushdown = ["(d_year = CAST(2000 AS INTEGER)) AND (d_moy = CAST(12 AS INTEGER))"], rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %1 = dbq.scan  {rows = 1439749.0 : f64, table_identifier = "catalog_returns", total_rows = 1439749.0 : f64} strategy = full columns: {cr_call_center_sk => @catalog_returns::@cr_call_center_sk({type = INTEGER}), cr_net_loss => @catalog_returns::@cr_net_loss({type = DECIMAL(7,2)}), cr_returned_date_sk => @catalog_returns::@cr_returned_date_sk({type = INTEGER}), cr_returning_customer_sk => @catalog_returns::@cr_returning_customer_sk({type = INTEGER})}
    %7 = dbq.join inner %2, %1  on [@date_dim::@d_date_sk] = [@catalog_returns::@cr_returned_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5617.0 : f64}
    %3 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_current_cdemo_sk => @customer::@c_current_cdemo_sk({type = INTEGER}), c_current_hdemo_sk => @customer::@c_current_hdemo_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER})}
    %8 = dbq.join inner %7, %3  on [@catalog_returns::@cr_returning_customer_sk] = [@customer::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4585.0 : f64}
    %4 = dbq.scan  {pushdown = ["CAST(ca_gmt_offset AS DECIMAL(12,2)) = CAST(-7 AS DECIMAL(12,2))"], rows = 41667.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_gmt_offset => @customer_address::@ca_gmt_offset({type = DECIMAL(5,2)})}
    %9 = dbq.join inner %8, %4  on [@customer::@c_current_addr_sk] = [@customer_address::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 569.0 : f64}
    %6 = dbq.scan  {pushdown = ["hd_buy_potential LIKE '501-1000%'"], rows = 1440.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_buy_potential => @household_demographics::@hd_buy_potential({type = VARCHAR}), hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER})}
    %10 = dbq.join inner %9, %6  on [@customer::@c_current_hdemo_sk] = [@household_demographics::@hd_demo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 122.0 : f64}
    %5 = dbq.scan  {pushdown = ["((cd_marital_status = 'M') AND (cd_education_status = 'Unknown')) OR ((cd_marital_status = 'W') AND (cd_education_status = 'Advanced Degree'))"], rows = 1920800.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER}), cd_education_status => @customer_demographics::@cd_education_status({type = VARCHAR}), cd_marital_status => @customer_demographics::@cd_marital_status({type = VARCHAR})}
    %11 = dbq.join inner %10, %5  on [@customer::@c_current_cdemo_sk] = [@customer_demographics::@cd_demo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 27.0 : f64}
    %0 = dbq.scan  {rows = 24.0 : f64, table_identifier = "call_center", total_rows = 24.0 : f64} strategy = full columns: {cc_call_center_id => @call_center::@cc_call_center_id({type = VARCHAR}), cc_call_center_sk => @call_center::@cc_call_center_sk({type = INTEGER}), cc_manager => @call_center::@cc_manager({type = VARCHAR}), cc_name => @call_center::@cc_name({type = VARCHAR})}
    %12 = dbq.join inner %11, %0  on [@catalog_returns::@cr_call_center_sk] = [@call_center::@cc_call_center_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 27.0 : f64}
    %13 = dbq.aggregate %12 [] computes : [@out::@Call_Center({type = VARCHAR}),@out::@Call_Center_Name({type = VARCHAR}),@out::@Manager({type = VARCHAR}),@out::@Returns_Loss({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection Call_Center : VARCHAR
      duck.projection Call_Center_Name : VARCHAR
      duck.projection Manager : VARCHAR
      duck.projection Returns_Loss : DECIMAL(38,2)
      duck.aggregate @call_center::@cc_call_center_id : VARCHAR
      duck.aggregate @call_center::@cc_name : VARCHAR
      duck.aggregate @call_center::@cc_manager : VARCHAR
      duck.aggregate @customer_demographics::@cd_marital_status : VARCHAR
      duck.aggregate @customer_demographics::@cd_education_status : VARCHAR
      duck.aggregate sum(@catalog_returns::@cr_net_loss) : DECIMAL(38,2)
      tuples.return
    }
    dbq.result %13 [@out::@Call_Center,@out::@Call_Center_Name,@out::@Manager,@out::@Returns_Loss] => ["Call_Center", "Call_Center_Name", "Manager", "Returns_Loss"] {result_id = 0 : i32, workers = 8}
    return
  }
}
