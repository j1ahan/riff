module {
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_current_cdemo_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_county = VARCHAR}}
  dbq.table @customer_demographics {columns = {cd_credit_rating = VARCHAR, cd_demo_sk = INTEGER, cd_dep_college_count = INTEGER, cd_dep_count = INTEGER, cd_dep_employed_count = INTEGER, cd_education_status = VARCHAR, cd_gender = VARCHAR, cd_marital_status = VARCHAR, cd_purchase_estimate = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  func.func @main() {
    %1 = dbq.scan  {pushdown = ["ca_county = ANY ('{'Vermilion County','Park County','Dorchester County','Republic County','Hayes County'}')"], rows = 489.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "index", pg_index = "customer_address_pkey", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @ca::@ca_address_sk({type = INTEGER}), ca_county => @ca::@ca_county({type = VARCHAR})}
    %0 = dbq.scan  {access = "seq", pushdown = ["(ANY (c_customer_sk = (hashed SubPlan exists_to_any_1).col1)) OR (ANY (c_customer_sk = (hashed SubPlan exists_to_any_2).col1))"], table_identifier = "customer", total_rows = 500000.0 : f64, pg_access = "index", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_customer_sk)"} strategy = full columns: {c_current_addr_sk => @c::@c_current_addr_sk({type = INTEGER}), c_current_cdemo_sk => @c::@c_current_cdemo_sk({type = INTEGER}), c_customer_sk => @c::@c_customer_sk({type = INTEGER})}
    %11 = dbq.join inner %1, %0  on [@ca::@ca_address_sk] = [@c::@c_current_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %3 = dbq.scan  {pushdown = ["(d_moy >= 4) AND (d_moy <= 7) AND (d_year = 2000)"], rows = 122.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %4 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %5 = dbq.join inner %3, %4  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 46012.0 : f64, pg_method = "hash"}
    %6 = dbq.fence %5 computes : [@t5::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales::@ss_customer_sk : INTEGER
      tuples.return
    } attributes {rows = 46012.0 : f64}
    %12 = dbq.join inner %11, %6  on [@c::@c_customer_sk] = [@t5::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %2 = dbq.scan  {access_index = "customer_demographics_pkey", access = "index", rows = 1920800.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64, pg_access = "seq", pg_indexes = "customer_demographics_pkey on (cd_demo_sk)"} strategy = full columns: {cd_credit_rating => @customer_demographics::@cd_credit_rating({type = VARCHAR}), cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER}), cd_dep_college_count => @customer_demographics::@cd_dep_college_count({type = INTEGER}), cd_dep_count => @customer_demographics::@cd_dep_count({type = INTEGER}), cd_dep_employed_count => @customer_demographics::@cd_dep_employed_count({type = INTEGER}), cd_education_status => @customer_demographics::@cd_education_status({type = VARCHAR}), cd_gender => @customer_demographics::@cd_gender({type = VARCHAR}), cd_marital_status => @customer_demographics::@cd_marital_status({type = VARCHAR}), cd_purchase_estimate => @customer_demographics::@cd_purchase_estimate({type = INTEGER})}
    %9 = dbq.join inner %12, %2  on [@c::@c_current_cdemo_sk] = [@customer_demographics::@cd_demo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "nested_loop", nulls_equal = [0 : i8], rows = 63.0 : f64, pg_method = "nested_loop_materialize"}
    %10 = dbq.aggregate %9 [] computes : [@out::@cd_gender({type = VARCHAR}),@out::@cd_marital_status({type = VARCHAR}),@out::@cd_education_status({type = VARCHAR}),@out::@cnt1({type = BIGINT}),@out::@cd_purchase_estimate({type = INTEGER}),@out::@cnt2({type = BIGINT}),@out::@cd_credit_rating({type = VARCHAR}),@out::@cnt3({type = BIGINT}),@out::@cd_dep_count({type = INTEGER}),@out::@cnt4({type = BIGINT}),@out::@cd_dep_employed_count({type = INTEGER}),@out::@cnt5({type = BIGINT}),@out::@cd_dep_college_count({type = INTEGER}),@out::@cnt6({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @customer_demographics::@cd_gender : VARCHAR
      duck.aggregate @customer_demographics::@cd_marital_status : VARCHAR
      duck.aggregate @customer_demographics::@cd_education_status : VARCHAR
      duck.aggregate count(*) : BIGINT
      duck.aggregate @customer_demographics::@cd_purchase_estimate : INTEGER
      duck.aggregate count(*) : BIGINT
      duck.aggregate @customer_demographics::@cd_credit_rating : VARCHAR
      duck.aggregate count(*) : BIGINT
      duck.aggregate @customer_demographics::@cd_dep_count : INTEGER
      duck.aggregate count(*) : BIGINT
      duck.aggregate @customer_demographics::@cd_dep_employed_count : INTEGER
      duck.aggregate count(*) : BIGINT
      duck.aggregate @customer_demographics::@cd_dep_college_count : INTEGER
      duck.aggregate count(*) : BIGINT
      tuples.return
    }
    dbq.result %10 [@out::@cd_gender,@out::@cd_marital_status,@out::@cd_education_status,@out::@cnt1,@out::@cd_purchase_estimate,@out::@cnt2,@out::@cd_credit_rating,@out::@cnt3,@out::@cd_dep_count,@out::@cnt4,@out::@cd_dep_employed_count,@out::@cnt5,@out::@cd_dep_college_count,@out::@cnt6] => ["cd_gender", "cd_marital_status", "cd_education_status", "cnt1", "cd_purchase_estimate", "cnt2", "cd_credit_rating", "cnt3", "cd_dep_count", "cnt4", "cd_dep_employed_count", "cnt5", "cd_dep_college_count", "cnt6"] {result_id = 0 : i32, workers = 2}
    return
  }
}
