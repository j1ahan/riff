module {
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_current_cdemo_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_state = VARCHAR}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_dep_college_count = INTEGER, cd_dep_count = INTEGER, cd_dep_employed_count = INTEGER, cd_gender = VARCHAR, cd_marital_status = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_qoy = INTEGER, d_year = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(ANY (c_customer_sk = (hashed SubPlan exists_to_any_1).col1)) OR (ANY (c_customer_sk = (hashed SubPlan exists_to_any_2).col1))"], table_identifier = "customer", total_rows = 500000.0 : f64, pg_access = "index", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_customer_sk)"} strategy = full columns: {c_current_addr_sk => @c::@c_current_addr_sk({type = INTEGER}), c_current_cdemo_sk => @c::@c_current_cdemo_sk({type = INTEGER}), c_customer_sk => @c::@c_customer_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "seq", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @ca::@ca_address_sk({type = INTEGER}), ca_state => @ca::@ca_state({type = VARCHAR})}
    %2 = dbq.scan  {rows = 1920800.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64, pg_access = "index", pg_index = "customer_demographics_pkey", pg_indexes = "customer_demographics_pkey on (cd_demo_sk)"} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER}), cd_dep_college_count => @customer_demographics::@cd_dep_college_count({type = INTEGER}), cd_dep_count => @customer_demographics::@cd_dep_count({type = INTEGER}), cd_dep_employed_count => @customer_demographics::@cd_dep_employed_count({type = INTEGER}), cd_gender => @customer_demographics::@cd_gender({type = VARCHAR}), cd_marital_status => @customer_demographics::@cd_marital_status({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["(d_qoy < 4) AND (d_year = 1999)"], rows = 272.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_qoy => @date_dim::@d_qoy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %4 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %5 = dbq.join inner %3, %4  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 102585.0 : f64, pg_method = "hash"}
    %6 = dbq.fence %5 computes : [@t5::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales::@ss_customer_sk : INTEGER
      tuples.return
    } attributes {rows = 102585.0 : f64}
    %7 = dbq.join inner %0, %6  on [@c::@c_customer_sk] = [@t5::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 73546.0 : f64, pg_method = "nested_loop"}
    %8 = dbq.join inner %2, %7  on [@customer_demographics::@cd_demo_sk] = [@c::@c_current_cdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 71038.0 : f64, pg_method = "nested_loop"}
    %9 = dbq.join inner %8, %1  on [@c::@c_current_addr_sk] = [@ca::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 71038.0 : f64, pg_method = "nested_loop_materialize"}
    %10 = dbq.aggregate %9 [] computes : [@out::@ca_state({type = VARCHAR}),@out::@cd_gender({type = VARCHAR}),@out::@cd_marital_status({type = VARCHAR}),@out::@cd_dep_count({type = INTEGER}),@out::@cnt1({type = BIGINT}),@out::@sum({type = BIGINT}),@out::@min({type = INTEGER}),@out::@stddev_samp({type = DECIMAL}),@out::@cd_dep_employed_count({type = INTEGER}),@out::@cnt2({type = BIGINT}),@out::@sum_11({type = BIGINT}),@out::@min_12({type = INTEGER}),@out::@stddev_samp_13({type = DECIMAL}),@out::@cd_dep_college_count({type = INTEGER}),@out::@cnt3({type = BIGINT}),@out::@sum_16({type = BIGINT}),@out::@min_17({type = INTEGER}),@out::@stddev_samp_18({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @ca::@ca_state : VARCHAR
      duck.aggregate @customer_demographics::@cd_gender : VARCHAR
      duck.aggregate @customer_demographics::@cd_marital_status : VARCHAR
      duck.aggregate @customer_demographics::@cd_dep_count : INTEGER
      duck.aggregate count(*) : BIGINT
      duck.aggregate sum@customer_demographics::@cd_dep_count : BIGINT
      duck.aggregate min@customer_demographics::@cd_dep_count : INTEGER
      duck.aggregate stddev_samp@customer_demographics::@cd_dep_count : DECIMAL
      duck.aggregate @customer_demographics::@cd_dep_employed_count : INTEGER
      duck.aggregate count(*) : BIGINT
      duck.aggregate sum@customer_demographics::@cd_dep_employed_count : BIGINT
      duck.aggregate min@customer_demographics::@cd_dep_employed_count : INTEGER
      duck.aggregate stddev_samp@customer_demographics::@cd_dep_employed_count : DECIMAL
      duck.aggregate @customer_demographics::@cd_dep_college_count : INTEGER
      duck.aggregate count(*) : BIGINT
      duck.aggregate sum@customer_demographics::@cd_dep_college_count : BIGINT
      duck.aggregate min@customer_demographics::@cd_dep_college_count : INTEGER
      duck.aggregate stddev_samp@customer_demographics::@cd_dep_college_count : DECIMAL
      tuples.return
    }
    dbq.result %10 [@out::@ca_state,@out::@cd_gender,@out::@cd_marital_status,@out::@cd_dep_count,@out::@cnt1,@out::@sum,@out::@min,@out::@stddev_samp,@out::@cd_dep_employed_count,@out::@cnt2,@out::@sum_11,@out::@min_12,@out::@stddev_samp_13,@out::@cd_dep_college_count,@out::@cnt3,@out::@sum_16,@out::@min_17,@out::@stddev_samp_18] => ["ca_state", "cd_gender", "cd_marital_status", "cd_dep_count", "cnt1", "sum", "min", "stddev_samp", "cd_dep_employed_count", "cnt2", "sum_11", "min_12", "stddev_samp_13", "cd_dep_college_count", "cnt3", "sum_16", "min_17", "stddev_samp_18"] {result_id = 0 : i32, workers = 2}
    return
  }
}
