module {
  dbq.table @catalog_sales {columns = {cs_ship_customer_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_current_cdemo_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_state = VARCHAR}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_dep_college_count = INTEGER, cd_dep_count = INTEGER, cd_dep_employed_count = INTEGER, cd_gender = VARCHAR, cd_marital_status = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_qoy = INTEGER, d_year = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_bill_customer_sk = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @c::@c_current_addr_sk({type = INTEGER}), c_current_cdemo_sk => @c::@c_current_cdemo_sk({type = INTEGER}), c_customer_sk => @c::@c_customer_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @ca::@ca_address_sk({type = INTEGER}), ca_state => @ca::@ca_state({type = VARCHAR})}
    %2 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_ship_customer_sk => @catalog_sales::@cs_ship_customer_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 1920800.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER}), cd_dep_college_count => @customer_demographics::@cd_dep_college_count({type = INTEGER}), cd_dep_count => @customer_demographics::@cd_dep_count({type = INTEGER}), cd_dep_employed_count => @customer_demographics::@cd_dep_employed_count({type = INTEGER}), cd_gender => @customer_demographics::@cd_gender({type = VARCHAR}), cd_marital_status => @customer_demographics::@cd_marital_status({type = VARCHAR})}
    %4 = dbq.scan  {pushdown = ["(d_year = Int32(1999)) AND (d_qoy < Int32(4))"], rows = 273.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_qoy => @date_dim::@d_qoy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(d_year = Int32(1999)) AND (d_qoy < Int32(4))"], rows = 273.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_qoy => @date_dim_2::@d_qoy({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["(d_year = Int32(1999)) AND (d_qoy < Int32(4))"], rows = 273.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER}), d_qoy => @date_dim_3::@d_qoy({type = INTEGER}), d_year => @date_dim_3::@d_year({type = INTEGER})}
    %7 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %8 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_bill_customer_sk => @web_sales::@ws_bill_customer_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %9 = dbq.join inner %1, %0  on [@ca::@ca_address_sk] = [@c::@c_current_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 500000.0 : f64}
    %10 = dbq.join inner %9, %3  on [@c::@c_current_cdemo_sk] = [@customer_demographics::@cd_demo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 500000.0 : f64}
    %11 = dbq.fence %10 computes : [@t9::@c0({type = INTEGER}),@t9::@c1({type = VARCHAR}),@t9::@c2({type = VARCHAR}),@t9::@c3({type = VARCHAR}),@t9::@c4({type = INTEGER}),@t9::@c5({type = INTEGER}),@t9::@c6({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @c::@c_customer_sk : INTEGER
      duck.projection @ca::@ca_state : VARCHAR
      duck.projection @customer_demographics::@cd_gender : VARCHAR
      duck.projection @customer_demographics::@cd_marital_status : VARCHAR
      duck.projection @customer_demographics::@cd_dep_count : INTEGER
      duck.projection @customer_demographics::@cd_dep_employed_count : INTEGER
      duck.projection @customer_demographics::@cd_dep_college_count : INTEGER
      tuples.return
    }
    %12 = dbq.join inner %4, %7  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4303596.0 : f64}
    %13 = dbq.fence %12 computes : [@t13::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_1 : VARCHAR
      duck.projection @store_sales::@ss_customer_sk : INTEGER
      tuples.return
    }
    %14 = dbq.fence %11, %13 computes : [@t11::@c0({type = INTEGER}),@t11::@c1({type = VARCHAR}),@t11::@c2({type = VARCHAR}),@t11::@c3({type = VARCHAR}),@t11::@c4({type = INTEGER}),@t11::@c5({type = INTEGER}),@t11::@c6({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join leftsemi LeftSemi Join: c.c_customer_sk = __correlated_sq_1.ss_customer_sk : VARCHAR
      tuples.return
    }
    %15 = dbq.join inner %5, %8  on [@date_dim_2::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1075498.0 : f64}
    %16 = dbq.fence %15 computes : [@t14::@c0({type = INTEGER}),@t14::@c1({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_2 : VARCHAR
      duck.projection @web_sales::@ws_sold_date_sk : INTEGER
      duck.projection @web_sales::@ws_bill_customer_sk : INTEGER
      tuples.return
    }
    %17 = dbq.fence %14, %16 computes : [@t10::@c0({type = INTEGER}),@t10::@c1({type = VARCHAR}),@t10::@c2({type = VARCHAR}),@t10::@c3({type = VARCHAR}),@t10::@c4({type = INTEGER}),@t10::@c5({type = INTEGER}),@t10::@c6({type = INTEGER}),@t10::@c7({type = BOOLEAN})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join leftmark LeftMark Join: c.c_customer_sk = __correlated_sq_2.ws_bill_customer_sk : VARCHAR
      tuples.return
    }
    %18 = dbq.join inner %6, %2  on [@date_dim_3::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2137870.0 : f64}
    %19 = dbq.fence %18 computes : [@t12::@c0({type = INTEGER}),@t12::@c1({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_3 : VARCHAR
      duck.projection @catalog_sales::@cs_sold_date_sk : INTEGER
      duck.projection @catalog_sales::@cs_ship_customer_sk : INTEGER
      tuples.return
    }
    %20 = dbq.fence %17, %19 computes : [@out::@ca_state({type = VARCHAR}),@out::@cd_gender({type = VARCHAR}),@out::@cd_marital_status({type = VARCHAR}),@out::@cd_dep_count({type = INTEGER}),@out::@cnt1({type = BIGINT}),@out::@sum_customer_demographics_cd_dep_count_({type = BIGINT}),@out::@min_customer_demographics_cd_dep_count_({type = INTEGER}),@out::@stddev_customer_demographics_cd_dep_count_({type = DOUBLE}),@out::@cd_dep_employed_count({type = INTEGER}),@out::@cnt2({type = BIGINT}),@out::@sum_customer_demographics_cd_dep_employed_count_({type = BIGINT}),@out::@min_customer_demographics_cd_dep_employed_count_({type = INTEGER}),@out::@stddev_customer_demographics_cd_dep_employed_count_({type = DOUBLE}),@out::@cd_dep_college_count({type = INTEGER}),@out::@cnt3({type = BIGINT}),@out::@sum_customer_demographics_cd_dep_college_count_({type = BIGINT}),@out::@min_customer_demographics_cd_dep_college_count_({type = INTEGER}),@out::@stddev_customer_demographics_cd_dep_college_count_({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: ca.ca_state ASC NULLS LAST, customer_demographics.cd_gender ASC NULLS LAST, customer_demographics.cd_marital_status ASC NULLS LAST, customer_demographics.cd_dep_count ASC NULLS LAST, customer_demographics.cd_dep_employed_count ASC NULLS LAST, customer_demographics.cd_dep_college_count ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection ca.ca_state : VARCHAR
      duck.projection customer_demographics.cd_gender : VARCHAR
      duck.projection customer_demographics.cd_marital_status : VARCHAR
      duck.projection customer_demographics.cd_dep_count : INTEGER
      duck.projection count(Int64(1)) AS count(*) AS cnt1 : BIGINT
      duck.projection sum(customer_demographics.cd_dep_count) : BIGINT
      duck.projection min(customer_demographics.cd_dep_count) : INTEGER
      duck.projection stddev(customer_demographics.cd_dep_count) : DOUBLE
      duck.projection customer_demographics.cd_dep_employed_count : INTEGER
      duck.projection count(Int64(1)) AS count(*) AS cnt2 : BIGINT
      duck.projection sum(customer_demographics.cd_dep_employed_count) : BIGINT
      duck.projection min(customer_demographics.cd_dep_employed_count) : INTEGER
      duck.projection stddev(customer_demographics.cd_dep_employed_count) : DOUBLE
      duck.projection customer_demographics.cd_dep_college_count : INTEGER
      duck.projection count(Int64(1)) AS count(*) AS cnt3 : BIGINT
      duck.projection sum(customer_demographics.cd_dep_college_count) : BIGINT
      duck.projection min(customer_demographics.cd_dep_college_count) : INTEGER
      duck.projection stddev(customer_demographics.cd_dep_college_count) : DOUBLE
      duck.aggregate ca.ca_state : VARCHAR
      duck.aggregate customer_demographics.cd_gender : VARCHAR
      duck.aggregate customer_demographics.cd_marital_status : VARCHAR
      duck.aggregate customer_demographics.cd_dep_count : INTEGER
      duck.aggregate customer_demographics.cd_dep_employed_count : INTEGER
      duck.aggregate customer_demographics.cd_dep_college_count : INTEGER
      duck.aggregate count(Int64(1)) : BIGINT
      duck.aggregate sum(CAST(customer_demographics.cd_dep_count AS Int64)) : BIGINT
      duck.aggregate min(customer_demographics.cd_dep_count) : INTEGER
      duck.aggregate stddev(customer_demographics.cd_dep_count) : DOUBLE
      duck.aggregate sum(CAST(customer_demographics.cd_dep_employed_count AS Int64)) : BIGINT
      duck.aggregate min(customer_demographics.cd_dep_employed_count) : INTEGER
      duck.aggregate stddev(customer_demographics.cd_dep_employed_count) : DOUBLE
      duck.aggregate sum(CAST(customer_demographics.cd_dep_college_count AS Int64)) : BIGINT
      duck.aggregate min(customer_demographics.cd_dep_college_count) : INTEGER
      duck.aggregate stddev(customer_demographics.cd_dep_college_count) : DOUBLE
      duck.projection ca.ca_state : VARCHAR
      duck.projection customer_demographics.cd_gender : VARCHAR
      duck.projection customer_demographics.cd_marital_status : VARCHAR
      duck.projection customer_demographics.cd_dep_count : INTEGER
      duck.projection customer_demographics.cd_dep_employed_count : INTEGER
      duck.projection customer_demographics.cd_dep_college_count : INTEGER
      duck.filter Filter: __correlated_sq_2.mark OR __correlated_sq_3.mark : VARCHAR
      duck.projection ca.ca_state : VARCHAR
      duck.projection customer_demographics.cd_gender : VARCHAR
      duck.projection customer_demographics.cd_marital_status : VARCHAR
      duck.projection customer_demographics.cd_dep_count : INTEGER
      duck.projection customer_demographics.cd_dep_employed_count : INTEGER
      duck.projection customer_demographics.cd_dep_college_count : INTEGER
      duck.projection __correlated_sq_2.mark : BOOLEAN
      duck.projection __correlated_sq_3.mark : BOOLEAN
      duck.join leftmark LeftMark Join: c.c_customer_sk = __correlated_sq_3.cs_ship_customer_sk : VARCHAR
      tuples.return
    }
    dbq.result %20 [@out::@ca_state,@out::@cd_gender,@out::@cd_marital_status,@out::@cd_dep_count,@out::@cnt1,@out::@sum_customer_demographics_cd_dep_count_,@out::@min_customer_demographics_cd_dep_count_,@out::@stddev_customer_demographics_cd_dep_count_,@out::@cd_dep_employed_count,@out::@cnt2,@out::@sum_customer_demographics_cd_dep_employed_count_,@out::@min_customer_demographics_cd_dep_employed_count_,@out::@stddev_customer_demographics_cd_dep_employed_count_,@out::@cd_dep_college_count,@out::@cnt3,@out::@sum_customer_demographics_cd_dep_college_count_,@out::@min_customer_demographics_cd_dep_college_count_,@out::@stddev_customer_demographics_cd_dep_college_count_] => ["ca_state", "cd_gender", "cd_marital_status", "cd_dep_count", "cnt1", "sum_customer_demographics_cd_dep_count_", "min_customer_demographics_cd_dep_count_", "stddev_customer_demographics_cd_dep_count_", "cd_dep_employed_count", "cnt2", "sum_customer_demographics_cd_dep_employed_count_", "min_customer_demographics_cd_dep_employed_count_", "stddev_customer_demographics_cd_dep_employed_count_", "cd_dep_college_count", "cnt3", "sum_customer_demographics_cd_dep_college_count_", "min_customer_demographics_cd_dep_college_count_", "stddev_customer_demographics_cd_dep_college_count_"] {result_id = 0 : i32, workers = 8}
    return
  }
}
