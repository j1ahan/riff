module {
  dbq.table @catalog_sales {columns = {cs_ship_customer_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_current_cdemo_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_state = VARCHAR}}
  dbq.table @customer_demographics {columns = {cd_credit_rating = VARCHAR, cd_demo_sk = INTEGER, cd_education_status = VARCHAR, cd_gender = VARCHAR, cd_marital_status = VARCHAR, cd_purchase_estimate = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_bill_customer_sk = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64, pg_access = "seq", pg_indexes = "customer_pkey on (c_customer_sk)"} strategy = full columns: {c_current_addr_sk => @c::@c_current_addr_sk({type = INTEGER}), c_current_cdemo_sk => @c::@c_current_cdemo_sk({type = INTEGER}), c_customer_sk => @c::@c_customer_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["ca_state = ANY ('{IN,IL,GA}')"], rows = 26875.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "index", pg_index = "customer_address_pkey", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @ca::@ca_address_sk({type = INTEGER}), ca_state => @ca::@ca_state({type = VARCHAR})}
    %2 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "seq", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_ship_customer_sk => @catalog_sales::@cs_ship_customer_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 1920800.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64, pg_access = "index", pg_index = "customer_demographics_pkey", pg_indexes = "customer_demographics_pkey on (cd_demo_sk)"} strategy = full columns: {cd_credit_rating => @customer_demographics::@cd_credit_rating({type = VARCHAR}), cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER}), cd_education_status => @customer_demographics::@cd_education_status({type = VARCHAR}), cd_gender => @customer_demographics::@cd_gender({type = VARCHAR}), cd_marital_status => @customer_demographics::@cd_marital_status({type = VARCHAR}), cd_purchase_estimate => @customer_demographics::@cd_purchase_estimate({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["(d_moy >= 2) AND (d_moy <= 4) AND (d_year = 2001)"], rows = 88.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(d_moy >= 2) AND (d_moy <= 4) AND (d_year = 2001)"], rows = 88.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim_1::@d_date_sk({type = INTEGER}), d_moy => @date_dim_1::@d_moy({type = INTEGER}), d_year => @date_dim_1::@d_year({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["(d_moy >= 2) AND (d_moy <= 4) AND (d_year = 2001)"], rows = 88.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_moy => @date_dim_2::@d_moy({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %7 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %8 = dbq.scan  {rows = 7197632.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "seq", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_bill_customer_sk => @web_sales::@ws_bill_customer_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %9 = dbq.join inner %4, %7  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 33189.0 : f64, pg_method = "hash"}
    %10 = dbq.fence %0, %9 computes : [@t9::@c0({type = INTEGER}),@t9::@c1({type = INTEGER}),@t9::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @c::@c_current_addr_sk : INTEGER
      duck.projection @c::@c_current_cdemo_sk : INTEGER
      duck.projection @c::@c_customer_sk : INTEGER
      duck.join semi @c::@c_customer_sk = @store_sales::@ss_customer_sk : BOOLEAN
      tuples.return
    } attributes {rows = 31725.0 : f64, pg_method = "hash", pg_build = "right"}
    %11 = dbq.join inner %1, %10  on [@ca::@ca_address_sk] = [@t9::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3410.0 : f64, pg_method = "nested_loop"}
    %12 = dbq.join inner %3, %11  on [@customer_demographics::@cd_demo_sk] = [@t9::@c1] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3294.0 : f64, pg_method = "nested_loop"}
    %13 = dbq.fence %8, %5 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @web_sales::@ws_sold_date_sk = @date_dim_1::@d_date_sk : BOOLEAN
      tuples.return
    }
    %14 = dbq.fence %12, %13 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join anti @t9::@c2 = @web_sales::@ws_bill_customer_sk : BOOLEAN
      tuples.return
    } attributes {pg_method = "nested_loop_materialize", pg_build = "right"}
    %15 = dbq.fence %2, %6 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @catalog_sales::@cs_sold_date_sk = @date_dim_2::@d_date_sk : BOOLEAN
      tuples.return
    }
    %16 = dbq.fence %14, %15 computes : [@out::@cd_gender({type = VARCHAR}),@out::@cd_marital_status({type = VARCHAR}),@out::@cd_education_status({type = VARCHAR}),@out::@cnt1({type = BIGINT}),@out::@cd_purchase_estimate({type = INTEGER}),@out::@cnt2({type = BIGINT}),@out::@cd_credit_rating({type = VARCHAR}),@out::@cnt3({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @customer_demographics::@cd_gender : VARCHAR
      duck.aggregate @customer_demographics::@cd_marital_status : VARCHAR
      duck.aggregate @customer_demographics::@cd_education_status : VARCHAR
      duck.aggregate count(*) : BIGINT
      duck.aggregate @customer_demographics::@cd_purchase_estimate : INTEGER
      duck.aggregate count(*) : BIGINT
      duck.aggregate @customer_demographics::@cd_credit_rating : VARCHAR
      duck.aggregate count(*) : BIGINT
      duck.join anti @t9::@c2 = @catalog_sales::@cs_ship_customer_sk : BOOLEAN
      tuples.return
    } attributes {pg_method = "nested_loop_materialize", pg_build = "right"}
    dbq.result %16 [@out::@cd_gender,@out::@cd_marital_status,@out::@cd_education_status,@out::@cnt1,@out::@cd_purchase_estimate,@out::@cnt2,@out::@cd_credit_rating,@out::@cnt3] => ["cd_gender", "cd_marital_status", "cd_education_status", "cnt1", "cd_purchase_estimate", "cnt2", "cd_credit_rating", "cnt3"] {result_id = 0 : i32, workers = 2}
    return
  }
}
