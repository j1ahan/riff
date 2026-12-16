module {
  dbq.table @catalog_sales {columns = {cs_bill_customer_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @customer {columns = {c_customer_sk = INTEGER, c_first_name = VARCHAR, c_last_name = VARCHAR}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER, d_month_seq = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_bill_customer_sk = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %1 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64, pg_access = "index", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_customer_sk)"} strategy = full columns: {c_customer_sk => @customer::@c_customer_sk({type = INTEGER}), c_first_name => @customer::@c_first_name({type = VARCHAR}), c_last_name => @customer::@c_last_name({type = VARCHAR})}
    %4 = dbq.scan  {pushdown = ["(d_month_seq >= 1179) AND (d_month_seq <= 1190)"], rows = 326.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER})}
    %8 = dbq.scan  {rows = 7197632.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "seq", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_bill_customer_sk => @web_sales::@ws_bill_customer_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %9 = dbq.join inner %4, %8  on [@date_dim::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 32114.0 : f64, pg_method = "hash"}
    %10 = dbq.join inner %1, %9  on [@customer::@c_customer_sk] = [@web_sales::@ws_bill_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 32103.0 : f64, pg_method = "nested_loop"}
    %2 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64, pg_access = "index", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_customer_sk)"} strategy = full columns: {c_customer_sk => @customer_1::@c_customer_sk({type = INTEGER}), c_first_name => @customer_1::@c_first_name({type = VARCHAR}), c_last_name => @customer_1::@c_last_name({type = VARCHAR})}
    %5 = dbq.scan  {pushdown = ["(d_month_seq >= 1179) AND (d_month_seq <= 1190)"], rows = 326.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim_1::@d_date({type = DATE}), d_date_sk => @date_dim_1::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim_1::@d_month_seq({type = INTEGER})}
    %0 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "seq", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %11 = dbq.join inner %5, %0  on [@date_dim_1::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 63961.0 : f64, pg_method = "hash"}
    %12 = dbq.join inner %2, %11  on [@customer_1::@c_customer_sk] = [@catalog_sales::@cs_bill_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 63658.0 : f64, pg_method = "nested_loop"}
    %3 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64, pg_access = "seq", pg_indexes = "customer_pkey on (c_customer_sk)"} strategy = full columns: {c_customer_sk => @customer_2::@c_customer_sk({type = INTEGER}), c_first_name => @customer_2::@c_first_name({type = VARCHAR}), c_last_name => @customer_2::@c_last_name({type = VARCHAR})}
    %6 = dbq.scan  {pushdown = ["(d_month_seq >= 1179) AND (d_month_seq <= 1190)"], rows = 326.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim_2::@d_date({type = DATE}), d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim_2::@d_month_seq({type = INTEGER})}
    %7 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %13 = dbq.join inner %6, %7  on [@date_dim_2::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 122951.0 : f64, pg_method = "hash"}
    %14 = dbq.join inner %3, %13  on [@customer_2::@c_customer_sk] = [@store_sales::@ss_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 117529.0 : f64, pg_method = "hash"}
    %15 = dbq.fence %12, %14 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %16 = dbq.fence %10, %15 computes : [@out::@count({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate count(*) : BIGINT
      tuples.return
    }
    dbq.result %16 [@out::@count] => ["count"] {result_id = 0 : i32, workers = 2}
    return
  }
}
