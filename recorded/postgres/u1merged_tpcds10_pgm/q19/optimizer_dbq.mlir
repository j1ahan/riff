module {
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_zip = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_brand = VARCHAR, i_brand_id = INTEGER, i_item_sk = INTEGER, i_manager_id = INTEGER, i_manufact = VARCHAR, i_manufact_id = INTEGER}}
  dbq.table @store {columns = {s_store_sk = INTEGER, s_zip = VARCHAR}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_ext_sales_price = DECIMAL, ss_item_sk = INTEGER, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64, pg_access = "index", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_customer_sk)"} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "index", pg_index = "customer_address_pkey", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_zip => @customer_address::@ca_zip({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["(d_moy = 12) AND (d_year = 2000)"], rows = 30.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["i_manager_id = 13"], rows = 1948.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_brand => @item::@i_brand({type = VARCHAR}), i_brand_id => @item::@i_brand_id({type = INTEGER}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manager_id => @item::@i_manager_id({type = INTEGER}), i_manufact => @item::@i_manufact({type = VARCHAR}), i_manufact_id => @item::@i_manufact_id({type = INTEGER})}
    %4 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64, pg_access = "seq", pg_indexes = "store_pkey on (s_store_sk)"} strategy = full columns: {s_store_sk => @store::@s_store_sk({type = INTEGER}), s_zip => @store::@s_zip({type = VARCHAR})}
    %5 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %6 = dbq.join inner %2, %5  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 11315.0 : f64, pg_method = "hash"}
    %7 = dbq.join inner %3, %6  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 216.0 : f64, pg_method = "nested_loop"}
    %8 = dbq.join inner %0, %7  on [@customer::@c_customer_sk] = [@store_sales::@ss_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 206.0 : f64, pg_method = "nested_loop"}
    %9 = dbq.join inner %4, %8  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 197.0 : f64, pg_method = "nested_loop_materialize"}
    %10 = dbq.join inner %1, %9  on [@customer_address::@ca_address_sk] = [@customer::@c_current_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 196.0 : f64, pg_method = "nested_loop"}
    %11 = dbq.aggregate %10 [] computes : [@out::@brand_id({type = INTEGER}),@out::@brand({type = VARCHAR}),@out::@i_manufact_id({type = INTEGER}),@out::@i_manufact({type = VARCHAR}),@out::@ext_price({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @item::@i_brand_id : INTEGER
      duck.aggregate @item::@i_brand : VARCHAR
      duck.aggregate @item::@i_manufact_id : INTEGER
      duck.aggregate @item::@i_manufact : VARCHAR
      duck.aggregate sum@store_sales::@ss_ext_sales_price : DECIMAL
      duck.filter substr(@customer_address::@ca_zip, 1, 5) <> substr(@store::@s_zip, 1, 5) : BOOLEAN
      tuples.return
    }
    dbq.result %11 [@out::@brand_id,@out::@brand,@out::@i_manufact_id,@out::@i_manufact,@out::@ext_price] => ["brand_id", "brand", "i_manufact_id", "i_manufact", "ext_price"] {result_id = 0 : i32, workers = 2}
    return
  }
}
