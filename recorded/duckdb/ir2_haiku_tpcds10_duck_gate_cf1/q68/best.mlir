module {
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_customer_sk = INTEGER, c_first_name = VARCHAR, c_last_name = VARCHAR}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_city = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_dom = INTEGER, d_year = INTEGER}}
  dbq.table @household_demographics {columns = {hd_demo_sk = INTEGER, hd_dep_count = INTEGER, hd_vehicle_count = INTEGER}}
  dbq.table @store {columns = {s_city = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_addr_sk = INTEGER, ss_customer_sk = INTEGER, ss_ext_list_price = DECIMAL(7,2), ss_ext_sales_price = DECIMAL(7,2), ss_ext_tax = DECIMAL(7,2), ss_hdemo_sk = INTEGER, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER, ss_ticket_number = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_addr_sk => @store_sales::@ss_addr_sk({type = INTEGER}), ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_ext_list_price => @store_sales::@ss_ext_list_price({type = DECIMAL(7,2)}), ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL(7,2)}), ss_ext_tax => @store_sales::@ss_ext_tax({type = DECIMAL(7,2)}), ss_hdemo_sk => @store_sales::@ss_hdemo_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(d_dom >= CAST(1 AS INTEGER)) AND (d_year IN (CAST(2000 AS INTEGER), (2000 + 1), (2000 + 2))) AND (d_dom <= CAST(2 AS INTEGER))"], rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_dom => @date_dim::@d_dom({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["s_city IN ('Pleasant Hill', 'Oak Grove')"], rows = 20.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_city => @store::@s_city({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(hd_dep_count = CAST(6 AS INTEGER)) OR (hd_vehicle_count = CAST(2 AS INTEGER))"], rows = 1440.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER}), hd_dep_count => @household_demographics::@hd_dep_count({type = INTEGER}), hd_vehicle_count => @household_demographics::@hd_vehicle_count({type = INTEGER})}
    %4 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_city => @customer_address::@ca_city({type = VARCHAR})}
    %5 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER}), c_first_name => @customer::@c_first_name({type = VARCHAR}), c_last_name => @customer::@c_last_name({type = VARCHAR})}
    %6 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @current_addr::@ca_address_sk({type = INTEGER}), ca_city => @current_addr::@ca_city({type = VARCHAR})}
    %7 = dbq.join inner %1, %0  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5759882.0 : f64}
    %8 = dbq.join inner %2, %7  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1151976.0 : f64}
    %9 = dbq.join inner %3, %8  on [@household_demographics::@hd_demo_sk] = [@store_sales::@ss_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 247699.0 : f64}
    %10 = dbq.join inner %9, %4  on [@store_sales::@ss_addr_sk] = [@customer_address::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 249981.0 : f64}
    %11 = dbq.fence %10, %5 computes : [@t5::@c0({type = INTEGER}),@t5::@c1({type = INTEGER}),@t5::@c2({type = VARCHAR}),@t5::@c3({type = DECIMAL(38,2)}),@t5::@c4({type = DECIMAL(38,2)}),@t5::@c5({type = DECIMAL(38,2)}),@t6::@c0({type = INTEGER}),@t6::@c1({type = INTEGER}),@t6::@c2({type = INTEGER}),@t6::@c3({type = VARCHAR}),@t7::@c0({type = DECIMAL(38,2)}),@t7::@c1({type = DECIMAL(38,2)}),@t7::@c2({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection ss_ticket_number : INTEGER
      duck.projection ss_customer_sk : INTEGER
      duck.projection bought_city : VARCHAR
      duck.projection extended_price : DECIMAL(38,2)
      duck.projection list_price : DECIMAL(38,2)
      duck.projection extended_tax : DECIMAL(38,2)
      duck.aggregate @store_sales::@ss_ticket_number : INTEGER
      duck.aggregate @store_sales::@ss_customer_sk : INTEGER
      duck.aggregate @store_sales::@ss_addr_sk : INTEGER
      duck.aggregate @customer_address::@ca_city : VARCHAR
      duck.aggregate sum(@store_sales::@ss_ext_sales_price) : DECIMAL(38,2)
      duck.aggregate sum(@store_sales::@ss_ext_list_price) : DECIMAL(38,2)
      duck.aggregate sum(@store_sales::@ss_ext_tax) : DECIMAL(38,2)
      tuples.return
    }
    %12 = dbq.fence %11, %6 computes : [@out::@c_last_name({type = VARCHAR}),@out::@c_first_name({type = VARCHAR}),@out::@ca_city({type = VARCHAR}),@out::@bought_city({type = VARCHAR}),@out::@ss_ticket_number({type = INTEGER}),@out::@extended_price({type = DECIMAL(38,2)}),@out::@extended_tax({type = DECIMAL(38,2)}),@out::@list_price({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @customer::@c_last_name : VARCHAR
      duck.projection @customer::@c_first_name : VARCHAR
      duck.projection @current_addr::@ca_city : VARCHAR
      duck.projection @t5::@c2 : VARCHAR
      duck.projection @t5::@c0 : INTEGER
      duck.projection @t5::@c3 : DECIMAL(38,2)
      duck.projection @t5::@c5 : DECIMAL(38,2)
      duck.projection @t5::@c4 : DECIMAL(38,2)
      duck.filter (@t5::@c1 = @customer::@c_customer_sk) : BOOLEAN
      duck.filter (@customer::@c_current_addr_sk = @current_addr::@ca_address_sk) : BOOLEAN
      duck.filter (@current_addr::@ca_city != @t5::@c2) : BOOLEAN
      tuples.return
    }
    dbq.result %12 [@out::@c_last_name,@out::@c_first_name,@out::@ca_city,@out::@bought_city,@out::@ss_ticket_number,@out::@extended_price,@out::@extended_tax,@out::@list_price] => ["c_last_name", "c_first_name", "ca_city", "bought_city", "ss_ticket_number", "extended_price", "extended_tax", "list_price"] {result_id = 0 : i32, workers = 8}
    return
  }
}
