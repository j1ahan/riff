module {
  dbq.table @catalog_sales {columns = {cs_bill_customer_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @customer {columns = {c_customer_sk = INTEGER, c_first_name = VARCHAR, c_last_name = VARCHAR}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER, d_month_seq = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_bill_customer_sk = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_customer_sk => @customer::@c_customer_sk({type = INTEGER}), c_first_name => @customer::@c_first_name({type = VARCHAR}), c_last_name => @customer::@c_last_name({type = VARCHAR})}
    %2 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_customer_sk => @customer_2::@c_customer_sk({type = INTEGER}), c_first_name => @customer_2::@c_first_name({type = VARCHAR}), c_last_name => @customer_2::@c_last_name({type = VARCHAR})}
    %3 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_customer_sk => @customer_3::@c_customer_sk({type = INTEGER}), c_first_name => @customer_3::@c_first_name({type = VARCHAR}), c_last_name => @customer_3::@c_last_name({type = VARCHAR})}
    %4 = dbq.scan  {pushdown = ["(d_month_seq >= Int32(1179)) AND (d_month_seq <= Int32(1190))"], rows = 366.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(d_month_seq >= Int32(1179)) AND (d_month_seq <= Int32(1190))"], rows = 366.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_2::@d_date({type = DATE}), d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim_2::@d_month_seq({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["(d_month_seq >= Int32(1179)) AND (d_month_seq <= Int32(1190))"], rows = 366.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_3::@d_date({type = DATE}), d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim_3::@d_month_seq({type = INTEGER})}
    %7 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %8 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_bill_customer_sk => @web_sales::@ws_bill_customer_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %9 = dbq.join inner %4, %7  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5769656.0 : f64}
    %10 = dbq.join inner %1, %9  on [@customer::@c_customer_sk] = [@store_sales::@ss_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5769656.0 : f64}
    %11 = dbq.fence %10 computes : [@t11::@c0({type = VARCHAR}),@t11::@c1({type = VARCHAR}),@t11::@c2({type = DATE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @customer::@c_last_name : VARCHAR
      duck.aggregate @customer::@c_first_name : VARCHAR
      duck.aggregate @date_dim::@d_date : DATE
      duck.projection @customer::@c_last_name : VARCHAR
      duck.projection @customer::@c_first_name : VARCHAR
      duck.projection @date_dim::@d_date : DATE
      tuples.return
    }
    %12 = dbq.join inner %5, %0  on [@date_dim_2::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2866156.0 : f64}
    %13 = dbq.join inner %2, %12  on [@customer_2::@c_customer_sk] = [@catalog_sales::@cs_bill_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2866156.0 : f64}
    %14 = dbq.fence %13 computes : [@t10::@c0({type = VARCHAR}),@t10::@c1({type = VARCHAR}),@t10::@c2({type = DATE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @customer_2::@c_last_name : VARCHAR
      duck.aggregate @customer_2::@c_first_name : VARCHAR
      duck.aggregate @date_dim_2::@d_date : DATE
      duck.projection @customer_2::@c_last_name : VARCHAR
      duck.projection @customer_2::@c_first_name : VARCHAR
      duck.projection @date_dim_2::@d_date : DATE
      tuples.return
    }
    %15 = dbq.fence %11, %14 computes : [@t9::@c0({type = VARCHAR}),@t9::@c1({type = VARCHAR}),@t9::@c2({type = DATE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @t11::@c0 : VARCHAR
      duck.aggregate @t11::@c1 : VARCHAR
      duck.aggregate @t11::@c2 : DATE
      duck.join leftsemi LeftSemi Join: customer.c_last_name = customer.c_last_name, customer.c_first_name = customer.c_first_name, date_dim.d_date = date_dim.d_date : VARCHAR
      tuples.return
    }
    %16 = dbq.join inner %6, %8  on [@date_dim_3::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1441876.0 : f64}
    %17 = dbq.join inner %16, %3  on [@web_sales::@ws_bill_customer_sk] = [@customer_3::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1441876.0 : f64}
    %18 = dbq.fence %17 computes : [@t12::@c0({type = VARCHAR}),@t12::@c1({type = VARCHAR}),@t12::@c2({type = DATE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @customer_3::@c_last_name : VARCHAR
      duck.aggregate @customer_3::@c_first_name : VARCHAR
      duck.aggregate @date_dim_3::@d_date : DATE
      duck.projection @customer_3::@c_last_name : VARCHAR
      duck.projection @customer_3::@c_first_name : VARCHAR
      duck.projection @date_dim_3::@d_date : DATE
      tuples.return
    }
    %19 = dbq.fence %15, %18 computes : [@out::@count___({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection count(Int64(1)) AS count(*) : BIGINT
      duck.limit Limit: skip=0, fetch=100 : VARCHAR
      duck.aggregate count(Int64(1)) : BIGINT
      duck.subqueryalias SubqueryAlias: hot_cust : VARCHAR
      duck.join leftsemi LeftSemi Join: customer.c_last_name = customer.c_last_name, customer.c_first_name = customer.c_first_name, date_dim.d_date = date_dim.d_date : VARCHAR
      tuples.return
    }
    dbq.result %19 [@out::@count___] => ["count___"] {result_id = 0 : i32, workers = 8}
    return
  }
}
