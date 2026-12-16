module {
  dbq.table @catalog_sales {columns = {cs_bill_customer_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @customer {columns = {c_customer_sk = INTEGER, c_first_name = VARCHAR, c_last_name = VARCHAR}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER, d_month_seq = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_bill_customer_sk = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(d_month_seq >= CAST(1199 AS INTEGER)) AND (d_month_seq <= (1199 + 11))"], rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER})}
    %2 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_customer_sk => @customer::@c_customer_sk({type = INTEGER}), c_first_name => @customer::@c_first_name({type = VARCHAR}), c_last_name => @customer::@c_last_name({type = VARCHAR})}
    %3 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["(d_month_seq >= CAST(1199 AS INTEGER)) AND (d_month_seq <= (1199 + 11))"], rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_2::@d_date({type = DATE}), d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim_2::@d_month_seq({type = INTEGER})}
    %5 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_customer_sk => @customer_2::@c_customer_sk({type = INTEGER}), c_first_name => @customer_2::@c_first_name({type = VARCHAR}), c_last_name => @customer_2::@c_last_name({type = VARCHAR})}
    %6 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_bill_customer_sk => @web_sales::@ws_bill_customer_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["(d_month_seq >= CAST(1199 AS INTEGER)) AND (d_month_seq <= (1199 + 11))"], rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_3::@d_date({type = DATE}), d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim_3::@d_month_seq({type = INTEGER})}
    %8 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_customer_sk => @customer_3::@c_customer_sk({type = INTEGER}), c_first_name => @customer_3::@c_first_name({type = VARCHAR}), c_last_name => @customer_3::@c_last_name({type = VARCHAR})}
    %9 = dbq.join inner %1, %0  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5759882.0 : f64}
    %10 = dbq.join inner %2, %9  on [@customer::@c_customer_sk] = [@store_sales::@ss_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5591261.0 : f64}
    %11 = dbq.join inner %4, %3  on [@date_dim_2::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2880094.0 : f64}
    %12 = dbq.join inner %5, %11  on [@customer_2::@c_customer_sk] = [@catalog_sales::@cs_bill_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2886606.0 : f64}
    %13 = dbq.fence %10, %12 computes : [@t1::@c0({type = VARCHAR}),@t1::@c1({type = VARCHAR}),@t1::@c2({type = DATE}),@t5::@c0({type = VARCHAR}),@t5::@c1({type = VARCHAR}),@t5::@c2({type = DATE}),@t14::@c0({type = VARCHAR}),@t14::@c1({type = VARCHAR}),@t14::@c2({type = DATE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @customer::@c_last_name : VARCHAR
      duck.projection @customer::@c_first_name : VARCHAR
      duck.projection @date_dim::@d_date : DATE
      duck.projection @customer_2::@c_last_name : VARCHAR
      duck.projection @customer_2::@c_first_name : VARCHAR
      duck.projection @date_dim_2::@d_date : DATE
      tuples.return
    }
    %14 = dbq.join inner %7, %6  on [@date_dim_3::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1439434.0 : f64}
    %15 = dbq.join inner %8, %14  on [@customer_3::@c_customer_sk] = [@web_sales::@ws_bill_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1450659.0 : f64}
    %16 = dbq.fence %15 computes : [@t23::@c0({type = VARCHAR}),@t23::@c1({type = VARCHAR}),@t23::@c2({type = DATE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @customer_3::@c_last_name : VARCHAR
      duck.projection @customer_3::@c_first_name : VARCHAR
      duck.projection @date_dim_3::@d_date : DATE
      tuples.return
    }
    %17 = dbq.fence %13, %16 computes : [@out::@count_star__({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection count_star() : BIGINT
      duck.aggregate count_star() : BIGINT
      tuples.return
    }
    dbq.result %17 [@out::@count_star__] => ["count_star__"] {result_id = 0 : i32, workers = 8}
    return
  }
}
