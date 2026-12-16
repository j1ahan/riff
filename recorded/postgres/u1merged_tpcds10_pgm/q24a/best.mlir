module {
  dbq.table @cte_ssales {columns = {c_first_name = VARCHAR, c_last_name = VARCHAR, i_color = VARCHAR, netpaid = VARCHAR, s_store_name = VARCHAR}}
  dbq.table @customer {columns = {c_birth_country = VARCHAR, c_current_addr_sk = INTEGER, c_customer_sk = INTEGER, c_first_name = VARCHAR, c_last_name = VARCHAR}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_country = VARCHAR, ca_state = VARCHAR, ca_zip = VARCHAR}}
  dbq.table @item {columns = {i_color = VARCHAR, i_current_price = DECIMAL, i_item_sk = INTEGER, i_manager_id = INTEGER, i_size = VARCHAR, i_units = VARCHAR}}
  dbq.table @store {columns = {s_market_id = INTEGER, s_state = VARCHAR, s_store_name = VARCHAR, s_store_sk = INTEGER, s_zip = VARCHAR}}
  dbq.table @store_returns {columns = {sr_item_sk = INTEGER, sr_ticket_number = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_item_sk = INTEGER, ss_sales_price = DECIMAL, ss_store_sk = INTEGER, ss_ticket_number = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64, pg_access = "seq", pg_indexes = "customer_pkey on (c_customer_sk)"} strategy = full columns: {c_birth_country => @customer::@c_birth_country({type = VARCHAR}), c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER}), c_first_name => @customer::@c_first_name({type = VARCHAR}), c_last_name => @customer::@c_last_name({type = VARCHAR})}
    %1 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "seq", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_country => @customer_address::@ca_country({type = VARCHAR}), ca_state => @customer_address::@ca_state({type = VARCHAR}), ca_zip => @customer_address::@ca_zip({type = VARCHAR})}
    %2 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_color => @item::@i_color({type = VARCHAR}), i_current_price => @item::@i_current_price({type = DECIMAL}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manager_id => @item::@i_manager_id({type = INTEGER}), i_size => @item::@i_size({type = VARCHAR}), i_units => @item::@i_units({type = VARCHAR})}
    %3 = dbq.scan  {pushdown = ["i_color = 'chocolate'"], table_identifier = "cte_ssales", total_rows = 0.0 : f64, pg_access = "cte_scan"} strategy = full columns: {c_first_name => @ssales::@c_first_name({type = VARCHAR}), c_last_name => @ssales::@c_last_name({type = VARCHAR}), i_color => @ssales::@i_color({type = VARCHAR}), netpaid => @ssales::@netpaid({type = VARCHAR}), s_store_name => @ssales::@s_store_name({type = VARCHAR})}
    %4 = dbq.scan  {table_identifier = "cte_ssales", total_rows = 0.0 : f64, pg_access = "cte_scan"} strategy = full columns: {}
    %5 = dbq.scan  {pushdown = ["s_market_id = 9"], rows = 7.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_market_id => @store::@s_market_id({type = INTEGER}), s_state => @store::@s_state({type = VARCHAR}), s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER}), s_zip => @store::@s_zip({type = VARCHAR})}
    %6 = dbq.scan  {rows = 2875438.0 : f64, table_identifier = "store_returns", total_rows = 2875438.0 : f64, pg_access = "index_only", pg_index = "store_returns_pkey", pg_indexes = "store_returns_pkey on (sr_item_sk sr_ticket_number)"} strategy = full columns: {sr_item_sk => @store_returns::@sr_item_sk({type = INTEGER}), sr_ticket_number => @store_returns::@sr_ticket_number({type = INTEGER})}
    %7 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %8 = dbq.join inner %5, %7  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1888088.0 : f64, pg_method = "hash"}
    %9 = dbq.join inner %0, %8  on [@customer::@c_customer_sk] = [@store_sales::@ss_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1804823.0 : f64, pg_method = "hash"}
    %10 = dbq.join inner %1, %9  on [@customer_address::@ca_address_sk,@customer_address::@ca_zip] = [@customer::@c_current_addr_sk,@store::@s_zip] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 900.0 : f64, pg_method = "hash"}
    %11 = dbq.join inner %6, %10  on [@store_returns::@sr_item_sk,@store_returns::@sr_ticket_number] = [@store_sales::@ss_item_sk,@store_sales::@ss_ticket_number] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %12 = dbq.join inner %2, %11  on [@item::@i_item_sk] = [@store_returns::@sr_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "nested_loop"}
    %13 = dbq.fence %12, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.filter @customer::@c_birth_country <> upper@customer_address::@ca_country : BOOLEAN
      tuples.return
    }
    %14 = dbq.fence %13, %3 computes : [@out::@c_last_name({type = VARCHAR}),@out::@c_first_name({type = VARCHAR}),@out::@s_store_name({type = VARCHAR}),@out::@paid({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @ssales::@c_last_name : VARCHAR
      duck.aggregate @ssales::@c_first_name : VARCHAR
      duck.aggregate @ssales::@s_store_name : VARCHAR
      duck.aggregate sum@ssales::@netpaid : DECIMAL
      duck.having sum@ssales::@netpaid > (InitPlan expr_1).col1 : BOOLEAN
      tuples.return
    }
    dbq.result %14 [@out::@c_last_name,@out::@c_first_name,@out::@s_store_name,@out::@paid] => ["c_last_name", "c_first_name", "s_store_name", "paid"] {result_id = 0 : i32, workers = 2}
    return
  }
}
