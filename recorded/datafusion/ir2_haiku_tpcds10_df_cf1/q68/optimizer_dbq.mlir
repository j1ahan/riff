module {
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_customer_sk = INTEGER, c_first_name = VARCHAR, c_last_name = VARCHAR}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_city = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_dom = INTEGER, d_year = INTEGER}}
  dbq.table @household_demographics {columns = {hd_demo_sk = INTEGER, hd_dep_count = INTEGER, hd_vehicle_count = INTEGER}}
  dbq.table @store {columns = {s_city = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_addr_sk = INTEGER, ss_customer_sk = INTEGER, ss_ext_list_price = DECIMAL, ss_ext_sales_price = DECIMAL, ss_ext_tax = DECIMAL, ss_hdemo_sk = INTEGER, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER, ss_ticket_number = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @current_addr::@ca_address_sk({type = INTEGER}), ca_city => @current_addr::@ca_city({type = VARCHAR})}
    %1 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER}), c_first_name => @customer::@c_first_name({type = VARCHAR}), c_last_name => @customer::@c_last_name({type = VARCHAR})}
    %2 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_city => @customer_address::@ca_city({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["(d_dom >= Int32(1)) AND (d_dom <= Int32(2)) AND (d_year = Int32(2000) OR d_year = Int32(2001) OR d_year = Int32(2002))"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_dom => @date_dim::@d_dom({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["hd_dep_count = Int32(6) OR hd_vehicle_count = Int32(2)"], rows = 1440.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics::@hd_vehicle_count({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["s_city = Utf8('Pleasant Hill') OR s_city = Utf8('Oak Grove')"], rows = 21.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_city => @store::@s_city({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_addr_sk => @store_sales::@ss_addr_sk({type = INTEGER}), ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_ext_list_price => @store_sales::@ss_ext_list_price({type = DECIMAL}), ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL}), ss_ext_tax => @store_sales::@ss_ext_tax({type = DECIMAL}), ss_hdemo_sk => @store_sales::@ss_hdemo_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %7 = dbq.join inner %3, %6  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %8 = dbq.join inner %5, %7  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6048208.0 : f64}
    %9 = dbq.join inner %4, %8  on [@household_demographics::@hd_demo_sk] = [@store_sales::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1209641.0 : f64}
    %10 = dbq.join inner %2, %9  on [@customer_address::@ca_address_sk] = [@store_sales::@ss_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1209641.0 : f64}
    %11 = dbq.fence %10 computes : [@t7::@c0({type = INTEGER}),@t7::@c1({type = INTEGER}),@t7::@c2({type = VARCHAR}),@t7::@c3({type = DECIMAL}),@t7::@c4({type = DECIMAL}),@t7::@c5({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: dn : VARCHAR
      duck.projection store_sales.ss_ticket_number : INTEGER
      duck.projection store_sales.ss_customer_sk : INTEGER
      duck.projection customer_address.ca_city AS bought_city : VARCHAR
      duck.projection sum(store_sales.ss_ext_sales_price) AS extended_price : DECIMAL
      duck.projection sum(store_sales.ss_ext_list_price) AS list_price : DECIMAL
      duck.projection sum(store_sales.ss_ext_tax) AS extended_tax : DECIMAL
      duck.aggregate @store_sales::@ss_ticket_number : INTEGER
      duck.aggregate @store_sales::@ss_customer_sk : INTEGER
      duck.aggregate @store_sales::@ss_addr_sk : INTEGER
      duck.aggregate @customer_address::@ca_city : VARCHAR
      duck.aggregate sum(@store_sales::@ss_ext_sales_price) : DECIMAL
      duck.aggregate sum(@store_sales::@ss_ext_list_price) : DECIMAL
      duck.aggregate sum(@store_sales::@ss_ext_tax) : DECIMAL
      duck.projection @store_sales::@ss_customer_sk : INTEGER
      duck.projection @store_sales::@ss_addr_sk : INTEGER
      duck.projection @store_sales::@ss_ticket_number : INTEGER
      duck.projection @store_sales::@ss_ext_sales_price : DECIMAL
      duck.projection @store_sales::@ss_ext_list_price : DECIMAL
      duck.projection @store_sales::@ss_ext_tax : DECIMAL
      duck.projection @customer_address::@ca_city : VARCHAR
      tuples.return
    } attributes {rows = 1209641.0 : f64}
    %12 = dbq.join inner %1, %11  on [@customer::@c_customer_sk] = [@t7::@c1] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %13 = dbq.join inner %12, %0  on [@customer::@c_current_addr_sk] = [@current_addr::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %14 = dbq.aggregate %13 [] computes : [@out::@c_last_name({type = VARCHAR}),@out::@c_first_name({type = VARCHAR}),@out::@ca_city({type = VARCHAR}),@out::@bought_city({type = VARCHAR}),@out::@ss_ticket_number({type = INTEGER}),@out::@extended_price({type = DECIMAL}),@out::@extended_tax({type = DECIMAL}),@out::@list_price({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: customer.c_last_name ASC NULLS LAST, dn.ss_ticket_number ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection @customer::@c_last_name : VARCHAR
      duck.projection @customer::@c_first_name : VARCHAR
      duck.projection @current_addr::@ca_city : VARCHAR
      duck.projection @t7::@c2 : VARCHAR
      duck.projection @t7::@c0 : INTEGER
      duck.projection @t7::@c3 : DECIMAL
      duck.projection @t7::@c5 : DECIMAL
      duck.projection @t7::@c4 : DECIMAL
      duck.filter @t7::@c2 != @current_addr::@ca_city : BOOLEAN
      tuples.return
    }
    dbq.result %14 [@out::@c_last_name,@out::@c_first_name,@out::@ca_city,@out::@bought_city,@out::@ss_ticket_number,@out::@extended_price,@out::@extended_tax,@out::@list_price] => ["c_last_name", "c_first_name", "ca_city", "bought_city", "ss_ticket_number", "extended_price", "extended_tax", "list_price"] {result_id = 0 : i32, workers = 8}
    return
  }
}
