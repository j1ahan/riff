module {
  dbq.table @catalog_sales {columns = {cs_ship_customer_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_current_cdemo_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_county = VARCHAR}}
  dbq.table @customer_demographics {columns = {cd_credit_rating = VARCHAR, cd_demo_sk = INTEGER, cd_dep_college_count = INTEGER, cd_dep_count = INTEGER, cd_dep_employed_count = INTEGER, cd_education_status = VARCHAR, cd_gender = VARCHAR, cd_marital_status = VARCHAR, cd_purchase_estimate = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_bill_customer_sk = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @c::@c_current_addr_sk({type = INTEGER}), c_current_cdemo_sk => @c::@c_current_cdemo_sk({type = INTEGER}), c_customer_sk => @c::@c_customer_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["ca_county IN ([Utf8('Vermilion County'), Utf8('Park County'), Utf8('Dorchester County'), Utf8('Republic County'), Utf8('Hayes County')])"], rows = 50000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @ca::@ca_address_sk({type = INTEGER}), ca_county => @ca::@ca_county({type = VARCHAR})}
    %2 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_ship_customer_sk => @catalog_sales::@cs_ship_customer_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 1920800.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_credit_rating => @customer_demographics::@cd_credit_rating({type = VARCHAR}), cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER}), cd_dep_college_count => @customer_demographics::@cd_dep_college_count({type = INTEGER}), cd_dep_count => @customer_demographics::@cd_dep_count({type = INTEGER}), cd_dep_employed_count => @customer_demographics::@cd_dep_employed_count({type = INTEGER}), cd_education_status => @customer_demographics::@cd_education_status({type = VARCHAR}), cd_gender => @customer_demographics::@cd_gender({type = VARCHAR}), cd_marital_status => @customer_demographics::@cd_marital_status({type = VARCHAR}), cd_purchase_estimate => @customer_demographics::@cd_purchase_estimate({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["(d_year = Int32(2000)) AND (d_moy >= Int32(4)) AND (d_moy <= Int32(7))"], rows = 122.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(d_year = Int32(2000)) AND (d_moy >= Int32(4)) AND (d_moy <= Int32(7))"], rows = 122.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_moy => @date_dim_2::@d_moy({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["(d_year = Int32(2000)) AND (d_moy >= Int32(4)) AND (d_moy <= Int32(7))"], rows = 122.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER}), d_moy => @date_dim_3::@d_moy({type = INTEGER}), d_year => @date_dim_3::@d_year({type = INTEGER})}
    %7 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %8 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_bill_customer_sk => @web_sales::@ws_bill_customer_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %9 = dbq.join inner %1, %0  on [@ca::@ca_address_sk] = [@c::@c_current_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 100000.0 : f64}
    %10 = dbq.join inner %9, %3  on [@c::@c_current_cdemo_sk] = [@customer_demographics::@cd_demo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 100000.0 : f64}
    %11 = dbq.fence %10 computes : [@t9::@c0({type = INTEGER}),@t9::@c1({type = VARCHAR}),@t9::@c2({type = VARCHAR}),@t9::@c3({type = VARCHAR}),@t9::@c4({type = INTEGER}),@t9::@c5({type = VARCHAR}),@t9::@c6({type = INTEGER}),@t9::@c7({type = INTEGER}),@t9::@c8({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @c::@c_customer_sk : INTEGER
      duck.projection @customer_demographics::@cd_gender : VARCHAR
      duck.projection @customer_demographics::@cd_marital_status : VARCHAR
      duck.projection @customer_demographics::@cd_education_status : VARCHAR
      duck.projection @customer_demographics::@cd_purchase_estimate : INTEGER
      duck.projection @customer_demographics::@cd_credit_rating : VARCHAR
      duck.projection @customer_demographics::@cd_dep_count : INTEGER
      duck.projection @customer_demographics::@cd_dep_employed_count : INTEGER
      duck.projection @customer_demographics::@cd_dep_college_count : INTEGER
      tuples.return
    }
    %12 = dbq.join inner %4, %7  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1923218.0 : f64}
    %13 = dbq.fence %12 computes : [@t13::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_1 : VARCHAR
      duck.projection @store_sales::@ss_customer_sk : INTEGER
      tuples.return
    }
    %14 = dbq.fence %11, %13 computes : [@t11::@c0({type = INTEGER}),@t11::@c1({type = VARCHAR}),@t11::@c2({type = VARCHAR}),@t11::@c3({type = VARCHAR}),@t11::@c4({type = INTEGER}),@t11::@c5({type = VARCHAR}),@t11::@c6({type = INTEGER}),@t11::@c7({type = INTEGER}),@t11::@c8({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join leftsemi LeftSemi Join: c.c_customer_sk = __correlated_sq_1.ss_customer_sk : VARCHAR
      tuples.return
    }
    %15 = dbq.join inner %5, %8  on [@date_dim_2::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 480625.0 : f64}
    %16 = dbq.fence %15 computes : [@t14::@c0({type = INTEGER}),@t14::@c1({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_2 : VARCHAR
      duck.projection @web_sales::@ws_sold_date_sk : INTEGER
      duck.projection @web_sales::@ws_bill_customer_sk : INTEGER
      tuples.return
    }
    %17 = dbq.fence %14, %16 computes : [@t10::@c0({type = INTEGER}),@t10::@c1({type = VARCHAR}),@t10::@c2({type = VARCHAR}),@t10::@c3({type = VARCHAR}),@t10::@c4({type = INTEGER}),@t10::@c5({type = VARCHAR}),@t10::@c6({type = INTEGER}),@t10::@c7({type = INTEGER}),@t10::@c8({type = INTEGER}),@t10::@c9({type = BOOLEAN})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join leftmark LeftMark Join: c.c_customer_sk = __correlated_sq_2.ws_bill_customer_sk : VARCHAR
      tuples.return
    }
    %18 = dbq.join inner %6, %2  on [@date_dim_3::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 955385.0 : f64}
    %19 = dbq.fence %18 computes : [@t12::@c0({type = INTEGER}),@t12::@c1({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_3 : VARCHAR
      duck.projection @catalog_sales::@cs_sold_date_sk : INTEGER
      duck.projection @catalog_sales::@cs_ship_customer_sk : INTEGER
      tuples.return
    }
    %20 = dbq.fence %17, %19 computes : [@out::@cd_gender({type = VARCHAR}),@out::@cd_marital_status({type = VARCHAR}),@out::@cd_education_status({type = VARCHAR}),@out::@cnt1({type = BIGINT}),@out::@cd_purchase_estimate({type = INTEGER}),@out::@cnt2({type = BIGINT}),@out::@cd_credit_rating({type = VARCHAR}),@out::@cnt3({type = BIGINT}),@out::@cd_dep_count({type = INTEGER}),@out::@cnt4({type = BIGINT}),@out::@cd_dep_employed_count({type = INTEGER}),@out::@cnt5({type = BIGINT}),@out::@cd_dep_college_count({type = INTEGER}),@out::@cnt6({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: customer_demographics.cd_gender ASC NULLS LAST, customer_demographics.cd_marital_status ASC NULLS LAST, customer_demographics.cd_education_status ASC NULLS LAST, customer_demographics.cd_purchase_estimate ASC NULLS LAST, customer_demographics.cd_credit_rating ASC NULLS LAST, customer_demographics.cd_dep_count ASC NULLS LAST, customer_demographics.cd_dep_employed_count ASC NULLS LAST, customer_demographics.cd_dep_college_count ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection customer_demographics.cd_gender : VARCHAR
      duck.projection customer_demographics.cd_marital_status : VARCHAR
      duck.projection customer_demographics.cd_education_status : VARCHAR
      duck.projection count(Int64(1)) AS count(*) AS cnt1 : BIGINT
      duck.projection customer_demographics.cd_purchase_estimate : INTEGER
      duck.projection count(Int64(1)) AS count(*) AS cnt2 : BIGINT
      duck.projection customer_demographics.cd_credit_rating : VARCHAR
      duck.projection count(Int64(1)) AS count(*) AS cnt3 : BIGINT
      duck.projection customer_demographics.cd_dep_count : INTEGER
      duck.projection count(Int64(1)) AS count(*) AS cnt4 : BIGINT
      duck.projection customer_demographics.cd_dep_employed_count : INTEGER
      duck.projection count(Int64(1)) AS count(*) AS cnt5 : BIGINT
      duck.projection customer_demographics.cd_dep_college_count : INTEGER
      duck.projection count(Int64(1)) AS count(*) AS cnt6 : BIGINT
      duck.aggregate customer_demographics.cd_gender : VARCHAR
      duck.aggregate customer_demographics.cd_marital_status : VARCHAR
      duck.aggregate customer_demographics.cd_education_status : VARCHAR
      duck.aggregate customer_demographics.cd_purchase_estimate : INTEGER
      duck.aggregate customer_demographics.cd_credit_rating : VARCHAR
      duck.aggregate customer_demographics.cd_dep_count : INTEGER
      duck.aggregate customer_demographics.cd_dep_employed_count : INTEGER
      duck.aggregate customer_demographics.cd_dep_college_count : INTEGER
      duck.aggregate count(Int64(1)) : BIGINT
      duck.projection customer_demographics.cd_gender : VARCHAR
      duck.projection customer_demographics.cd_marital_status : VARCHAR
      duck.projection customer_demographics.cd_education_status : VARCHAR
      duck.projection customer_demographics.cd_purchase_estimate : INTEGER
      duck.projection customer_demographics.cd_credit_rating : VARCHAR
      duck.projection customer_demographics.cd_dep_count : INTEGER
      duck.projection customer_demographics.cd_dep_employed_count : INTEGER
      duck.projection customer_demographics.cd_dep_college_count : INTEGER
      duck.filter Filter: __correlated_sq_2.mark OR __correlated_sq_3.mark : VARCHAR
      duck.projection customer_demographics.cd_gender : VARCHAR
      duck.projection customer_demographics.cd_marital_status : VARCHAR
      duck.projection customer_demographics.cd_education_status : VARCHAR
      duck.projection customer_demographics.cd_purchase_estimate : INTEGER
      duck.projection customer_demographics.cd_credit_rating : VARCHAR
      duck.projection customer_demographics.cd_dep_count : INTEGER
      duck.projection customer_demographics.cd_dep_employed_count : INTEGER
      duck.projection customer_demographics.cd_dep_college_count : INTEGER
      duck.projection __correlated_sq_2.mark : BOOLEAN
      duck.projection __correlated_sq_3.mark : BOOLEAN
      duck.join leftmark LeftMark Join: c.c_customer_sk = __correlated_sq_3.cs_ship_customer_sk : VARCHAR
      tuples.return
    }
    dbq.result %20 [@out::@cd_gender,@out::@cd_marital_status,@out::@cd_education_status,@out::@cnt1,@out::@cd_purchase_estimate,@out::@cnt2,@out::@cd_credit_rating,@out::@cnt3,@out::@cd_dep_count,@out::@cnt4,@out::@cd_dep_employed_count,@out::@cnt5,@out::@cd_dep_college_count,@out::@cnt6] => ["cd_gender", "cd_marital_status", "cd_education_status", "cnt1", "cd_purchase_estimate", "cnt2", "cd_credit_rating", "cnt3", "cd_dep_count", "cnt4", "cd_dep_employed_count", "cnt5", "cd_dep_college_count", "cnt6"] {result_id = 0 : i32, workers = 8}
    return
  }
}
