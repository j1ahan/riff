module {
  dbq.table @call_center {columns = {cc_call_center_id = VARCHAR, cc_call_center_sk = INTEGER, cc_manager = VARCHAR, cc_name = VARCHAR}}
  dbq.table @catalog_returns {columns = {cr_call_center_sk = INTEGER, cr_net_loss = DECIMAL, cr_returned_date_sk = INTEGER, cr_returning_customer_sk = INTEGER}}
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_current_cdemo_sk = INTEGER, c_current_hdemo_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_gmt_offset = DECIMAL}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_education_status = VARCHAR, cd_marital_status = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @household_demographics {columns = {hd_buy_potential = VARCHAR, hd_demo_sk = INTEGER}}
  func.func @main() {
    %5 = dbq.scan  {pushdown = ["(d_year = Int32(2000)) AND (d_moy = Int32(12))"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %1 = dbq.scan  {rows = 1439749.0 : f64, table_identifier = "catalog_returns", total_rows = 1439749.0 : f64} strategy = full columns: {cr_call_center_sk => @catalog_returns::@cr_call_center_sk({type = INTEGER}), cr_net_loss => @catalog_returns::@cr_net_loss({type = DECIMAL}), cr_returned_date_sk => @catalog_returns::@cr_returned_date_sk({type = INTEGER}), cr_returning_customer_sk => @catalog_returns::@cr_returning_customer_sk({type = INTEGER})}
    %14 = dbq.join inner %5, %1  on [@date_dim::@d_date_sk] = [@catalog_returns::@cr_returned_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %2 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_current_cdemo_sk => @customer::@c_current_cdemo_sk({type = INTEGER}), c_current_hdemo_sk => @customer::@c_current_hdemo_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER})}
    %15 = dbq.join inner %14, %2  on [@catalog_returns::@cr_returning_customer_sk] = [@customer::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %3 = dbq.scan  {pushdown = ["ca_gmt_offset = Decimal128(Some(-700),5,2)"], rows = 50000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_gmt_offset => @customer_address::@ca_gmt_offset({type = DECIMAL})}
    %16 = dbq.join inner %15, %3  on [@customer::@c_current_addr_sk] = [@customer_address::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %4 = dbq.scan  {pushdown = ["cd_marital_status = Utf8('M') AND cd_education_status = Utf8('Unknown') OR cd_marital_status = Utf8('W') AND cd_education_status = Utf8('Advanced Degree')"], rows = 384160.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER}), cd_education_status => @customer_demographics::@cd_education_status({type = VARCHAR}), cd_marital_status => @customer_demographics::@cd_marital_status({type = VARCHAR})}
    %17 = dbq.join inner %16, %4  on [@customer::@c_current_cdemo_sk] = [@customer_demographics::@cd_demo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %6 = dbq.scan  {pushdown = ["hd_buy_potential LIKE Utf8('501-1000%')"], rows = 1440.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_buy_potential => @household_demographics::@hd_buy_potential({type = VARCHAR}), hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER})}
    %18 = dbq.join inner %17, %6  on [@customer::@c_current_hdemo_sk] = [@household_demographics::@hd_demo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %0 = dbq.scan  {rows = 24.0 : f64, table_identifier = "call_center", total_rows = 24.0 : f64} strategy = full columns: {cc_call_center_id => @call_center::@cc_call_center_id({type = VARCHAR}), cc_call_center_sk => @call_center::@cc_call_center_sk({type = INTEGER}), cc_manager => @call_center::@cc_manager({type = VARCHAR}), cc_name => @call_center::@cc_name({type = VARCHAR})}
    %19 = dbq.join inner %18, %0  on [@catalog_returns::@cr_call_center_sk] = [@call_center::@cc_call_center_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %13 = dbq.aggregate %19 [] computes : [@out::@call_center({type = VARCHAR}),@out::@call_center_name({type = VARCHAR}),@out::@manager({type = VARCHAR}),@out::@returns_loss({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection call_center : VARCHAR
      duck.projection call_center_name : VARCHAR
      duck.projection manager : VARCHAR
      duck.projection returns_loss : DECIMAL
      duck.sort Sort: sum(catalog_returns.cr_net_loss) AS returns_loss DESC NULLS FIRST : VARCHAR
      duck.projection call_center.cc_call_center_id AS call_center : VARCHAR
      duck.projection call_center.cc_name AS call_center_name : VARCHAR
      duck.projection call_center.cc_manager AS manager : VARCHAR
      duck.projection sum(catalog_returns.cr_net_loss) AS returns_loss : DECIMAL
      duck.projection sum(catalog_returns.cr_net_loss) : DECIMAL
      duck.aggregate @call_center::@cc_call_center_id : VARCHAR
      duck.aggregate @call_center::@cc_name : VARCHAR
      duck.aggregate @call_center::@cc_manager : VARCHAR
      duck.aggregate @customer_demographics::@cd_marital_status : VARCHAR
      duck.aggregate @customer_demographics::@cd_education_status : VARCHAR
      duck.aggregate sum(@catalog_returns::@cr_net_loss) : DECIMAL
      duck.projection @call_center::@cc_call_center_id : VARCHAR
      duck.projection @call_center::@cc_name : VARCHAR
      duck.projection @call_center::@cc_manager : VARCHAR
      duck.projection @catalog_returns::@cr_net_loss : DECIMAL
      duck.projection @customer_demographics::@cd_marital_status : VARCHAR
      duck.projection @customer_demographics::@cd_education_status : VARCHAR
      tuples.return
    }
    dbq.result %13 [@out::@call_center,@out::@call_center_name,@out::@manager,@out::@returns_loss] => ["call_center", "call_center_name", "manager", "returns_loss"] {result_id = 0 : i32, workers = 8}
    return
  }
}
