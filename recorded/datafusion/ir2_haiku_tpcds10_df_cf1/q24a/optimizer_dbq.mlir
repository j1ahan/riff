module {
  dbq.table @customer {columns = {c_birth_country = VARCHAR, c_current_addr_sk = INTEGER, c_customer_sk = INTEGER, c_first_name = VARCHAR, c_last_name = VARCHAR}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_country = VARCHAR, ca_state = VARCHAR, ca_zip = VARCHAR}}
  dbq.table @item {columns = {i_color = VARCHAR, i_current_price = DECIMAL, i_item_sk = INTEGER, i_manager_id = INTEGER, i_size = VARCHAR, i_units = VARCHAR}}
  dbq.table @store {columns = {s_market_id = INTEGER, s_state = VARCHAR, s_store_name = VARCHAR, s_store_sk = INTEGER, s_zip = VARCHAR}}
  dbq.table @store_returns {columns = {sr_item_sk = INTEGER, sr_ticket_number = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_item_sk = INTEGER, ss_sales_price = DECIMAL, ss_store_sk = INTEGER, ss_ticket_number = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_birth_country => @customer::@c_birth_country({type = VARCHAR}), c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER}), c_first_name => @customer::@c_first_name({type = VARCHAR}), c_last_name => @customer::@c_last_name({type = VARCHAR})}
    %1 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_birth_country => @customer_2::@c_birth_country({type = VARCHAR}), c_current_addr_sk => @customer_2::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @customer_2::@c_customer_sk({type = INTEGER}), c_first_name => @customer_2::@c_first_name({type = VARCHAR}), c_last_name => @customer_2::@c_last_name({type = VARCHAR})}
    %2 = dbq.scan  {table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_country => @customer_address::@ca_country({type = VARCHAR}), ca_state => @customer_address::@ca_state({type = VARCHAR}), ca_zip => @customer_address::@ca_zip({type = VARCHAR})}
    %3 = dbq.scan  {table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address_2::@ca_address_sk({type = INTEGER}), ca_country => @customer_address_2::@ca_country({type = VARCHAR}), ca_state => @customer_address_2::@ca_state({type = VARCHAR}), ca_zip => @customer_address_2::@ca_zip({type = VARCHAR})}
    %4 = dbq.scan  {pushdown = ["i_color = Utf8('chocolate')"], rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_color => @item::@i_color({type = VARCHAR}), i_current_price => @item::@i_current_price({type = DECIMAL}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manager_id => @item::@i_manager_id({type = INTEGER}), i_size => @item::@i_size({type = VARCHAR}), i_units => @item::@i_units({type = VARCHAR})}
    %5 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_color => @item_2::@i_color({type = VARCHAR}), i_current_price => @item_2::@i_current_price({type = DECIMAL}), i_item_sk => @item_2::@i_item_sk({type = INTEGER}), i_manager_id => @item_2::@i_manager_id({type = INTEGER}), i_size => @item_2::@i_size({type = VARCHAR}), i_units => @item_2::@i_units({type = VARCHAR})}
    %6 = dbq.scan  {pushdown = ["s_market_id = Int32(9)"], rows = 11.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_market_id => @store::@s_market_id({type = INTEGER}), s_state => @store::@s_state({type = VARCHAR}), s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER}), s_zip => @store::@s_zip({type = VARCHAR})}
    %7 = dbq.scan  {pushdown = ["s_market_id = Int32(9)"], rows = 11.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_market_id => @store_2::@s_market_id({type = INTEGER}), s_state => @store_2::@s_state({type = VARCHAR}), s_store_name => @store_2::@s_store_name({type = VARCHAR}), s_store_sk => @store_2::@s_store_sk({type = INTEGER}), s_zip => @store_2::@s_zip({type = VARCHAR})}
    %8 = dbq.scan  {rows = 2875432.0 : f64, table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_item_sk => @store_returns::@sr_item_sk({type = INTEGER}), sr_ticket_number => @store_returns::@sr_ticket_number({type = INTEGER})}
    %9 = dbq.scan  {rows = 2875432.0 : f64, table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_item_sk => @store_returns_2::@sr_item_sk({type = INTEGER}), sr_ticket_number => @store_returns_2::@sr_ticket_number({type = INTEGER})}
    %10 = dbq.scan  {pushdown = ["Boolean(true)"], rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %11 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales_2::@ss_customer_sk({type = INTEGER}), ss_item_sk => @store_sales_2::@ss_item_sk({type = INTEGER}), ss_sales_price => @store_sales_2::@ss_sales_price({type = DECIMAL}), ss_store_sk => @store_sales_2::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales_2::@ss_ticket_number({type = INTEGER})}
    %12 = dbq.join inner %8, %10  on [@store_returns::@sr_ticket_number,@store_returns::@sr_item_sk] = [@store_sales::@ss_ticket_number,@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 811914619.0 : f64}
    %13 = dbq.join inner %6, %12  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 89310608.0 : f64}
    %14 = dbq.join inner %4, %13  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 17862121.0 : f64}
    %15 = dbq.join inner %0, %14  on [@customer::@c_customer_sk] = [@store_sales::@ss_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 17862121.0 : f64}
    %16 = dbq.fence %15 computes : [@t13::@c0({type = DECIMAL}),@t13::@c1({type = VARCHAR}),@t13::@c2({type = VARCHAR}),@t13::@c3({type = VARCHAR}),@t13::@c4({type = DECIMAL}),@t13::@c5({type = VARCHAR}),@t13::@c6({type = VARCHAR}),@t13::@c7({type = VARCHAR}),@t13::@c8({type = INTEGER}),@t13::@c9({type = INTEGER}),@t13::@c10({type = VARCHAR}),@t13::@c11({type = VARCHAR}),@t13::@c12({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales::@ss_sales_price : DECIMAL
      duck.projection @store::@s_store_name : VARCHAR
      duck.projection @store::@s_state : VARCHAR
      duck.projection @store::@s_zip : VARCHAR
      duck.projection @item::@i_current_price : DECIMAL
      duck.projection @item::@i_size : VARCHAR
      duck.projection @item::@i_color : VARCHAR
      duck.projection @item::@i_units : VARCHAR
      duck.projection @item::@i_manager_id : INTEGER
      duck.projection @customer::@c_current_addr_sk : INTEGER
      duck.projection @customer::@c_first_name : VARCHAR
      duck.projection @customer::@c_last_name : VARCHAR
      duck.projection @customer::@c_birth_country : VARCHAR
      tuples.return
    }
    %17 = dbq.fence %16, %2 computes : [@t12::@c0({type = VARCHAR}),@t12::@c1({type = VARCHAR}),@t12::@c2({type = VARCHAR}),@t12::@c3({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate ssales.c_last_name : VARCHAR
      duck.aggregate ssales.c_first_name : VARCHAR
      duck.aggregate ssales.s_store_name : VARCHAR
      duck.aggregate sum(ssales.netpaid) : DECIMAL
      duck.subqueryalias SubqueryAlias: ssales : VARCHAR
      duck.projection customer.c_last_name : VARCHAR
      duck.projection customer.c_first_name : VARCHAR
      duck.projection store.s_store_name : VARCHAR
      duck.projection sum(store_sales.ss_sales_price) AS netpaid : DECIMAL
      duck.aggregate @t13::@c11 : VARCHAR
      duck.aggregate @t13::@c10 : VARCHAR
      duck.aggregate @t13::@c1 : VARCHAR
      duck.aggregate @customer_address::@ca_state : VARCHAR
      duck.aggregate @t13::@c2 : VARCHAR
      duck.aggregate @t13::@c6 : VARCHAR
      duck.aggregate @t13::@c4 : DECIMAL
      duck.aggregate @t13::@c8 : INTEGER
      duck.aggregate @t13::@c7 : VARCHAR
      duck.aggregate @t13::@c5 : VARCHAR
      duck.aggregate sum(@t13::@c0) : DECIMAL
      duck.projection @t13::@c0 : DECIMAL
      duck.projection @t13::@c1 : VARCHAR
      duck.projection @t13::@c2 : VARCHAR
      duck.projection @t13::@c4 : DECIMAL
      duck.projection @t13::@c5 : VARCHAR
      duck.projection @t13::@c6 : VARCHAR
      duck.projection @t13::@c7 : VARCHAR
      duck.projection @t13::@c8 : INTEGER
      duck.projection @t13::@c10 : VARCHAR
      duck.projection @t13::@c11 : VARCHAR
      duck.projection @customer_address::@ca_state : VARCHAR
      duck.join inner Inner Join: customer.c_current_addr_sk = customer_address.ca_address_sk, store.s_zip = customer_address.ca_zip Filter: customer.c_birth_country != upper(customer_address.ca_country) : VARCHAR
      tuples.return
    }
    %18 = dbq.join inner %9, %11  on [@store_returns_2::@sr_ticket_number,@store_returns_2::@sr_item_sk] = [@store_sales_2::@ss_ticket_number,@store_sales_2::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 811914619.0 : f64}
    %19 = dbq.join inner %7, %18  on [@store_2::@s_store_sk] = [@store_sales_2::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 89310608.0 : f64}
    %20 = dbq.join inner %5, %19  on [@item_2::@i_item_sk] = [@store_sales_2::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 89310608.0 : f64}
    %21 = dbq.join inner %1, %20  on [@customer_2::@c_customer_sk] = [@store_sales_2::@ss_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 89310608.0 : f64}
    %22 = dbq.fence %21 computes : [@t15::@c0({type = DECIMAL}),@t15::@c1({type = VARCHAR}),@t15::@c2({type = VARCHAR}),@t15::@c3({type = VARCHAR}),@t15::@c4({type = DECIMAL}),@t15::@c5({type = VARCHAR}),@t15::@c6({type = VARCHAR}),@t15::@c7({type = VARCHAR}),@t15::@c8({type = INTEGER}),@t15::@c9({type = INTEGER}),@t15::@c10({type = VARCHAR}),@t15::@c11({type = VARCHAR}),@t15::@c12({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales_2::@ss_sales_price : DECIMAL
      duck.projection @store_2::@s_store_name : VARCHAR
      duck.projection @store_2::@s_state : VARCHAR
      duck.projection @store_2::@s_zip : VARCHAR
      duck.projection @item_2::@i_current_price : DECIMAL
      duck.projection @item_2::@i_size : VARCHAR
      duck.projection @item_2::@i_color : VARCHAR
      duck.projection @item_2::@i_units : VARCHAR
      duck.projection @item_2::@i_manager_id : INTEGER
      duck.projection @customer_2::@c_current_addr_sk : INTEGER
      duck.projection @customer_2::@c_first_name : VARCHAR
      duck.projection @customer_2::@c_last_name : VARCHAR
      duck.projection @customer_2::@c_birth_country : VARCHAR
      tuples.return
    }
    %23 = dbq.fence %22, %3 computes : [@t14::@c0({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_1 : VARCHAR
      duck.projection CAST(Float64(0.05) * CAST(avg(ssales.netpaid) AS Float64) AS Decimal128(38, 15)) : DECIMAL
      duck.aggregate avg(ssales.netpaid) : DECIMAL
      duck.subqueryalias SubqueryAlias: ssales : VARCHAR
      duck.projection sum(store_sales.ss_sales_price) AS netpaid : DECIMAL
      duck.aggregate @t15::@c11 : VARCHAR
      duck.aggregate @t15::@c10 : VARCHAR
      duck.aggregate @t15::@c1 : VARCHAR
      duck.aggregate @customer_address_2::@ca_state : VARCHAR
      duck.aggregate @t15::@c2 : VARCHAR
      duck.aggregate @t15::@c6 : VARCHAR
      duck.aggregate @t15::@c4 : DECIMAL
      duck.aggregate @t15::@c8 : INTEGER
      duck.aggregate @t15::@c7 : VARCHAR
      duck.aggregate @t15::@c5 : VARCHAR
      duck.aggregate sum(@t15::@c0) : DECIMAL
      duck.projection @t15::@c0 : DECIMAL
      duck.projection @t15::@c1 : VARCHAR
      duck.projection @t15::@c2 : VARCHAR
      duck.projection @t15::@c4 : DECIMAL
      duck.projection @t15::@c5 : VARCHAR
      duck.projection @t15::@c6 : VARCHAR
      duck.projection @t15::@c7 : VARCHAR
      duck.projection @t15::@c8 : INTEGER
      duck.projection @t15::@c10 : VARCHAR
      duck.projection @t15::@c11 : VARCHAR
      duck.projection @customer_address_2::@ca_state : VARCHAR
      duck.join inner Inner Join: customer.c_current_addr_sk = customer_address.ca_address_sk, store.s_zip = customer_address.ca_zip Filter: customer.c_birth_country != upper(customer_address.ca_country) : VARCHAR
      tuples.return
    }
    %24 = dbq.fence %17, %23 computes : [@out::@c_last_name({type = VARCHAR}),@out::@c_first_name({type = VARCHAR}),@out::@s_store_name({type = VARCHAR}),@out::@paid({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: ssales.c_last_name ASC NULLS LAST, ssales.c_first_name ASC NULLS LAST, ssales.s_store_name ASC NULLS LAST : VARCHAR
      duck.projection @t12::@c0 : VARCHAR
      duck.projection @t12::@c1 : VARCHAR
      duck.projection @t12::@c2 : VARCHAR
      duck.projection @t12::@c3 AS paid : DECIMAL
      duck.join inner Inner Join:  Filter: CAST(sum(ssales.netpaid) AS Decimal128(38, 15)) > __scalar_sq_1.Float64(0.05) * avg(ssales.netpaid) : VARCHAR
      tuples.return
    }
    dbq.result %24 [@out::@c_last_name,@out::@c_first_name,@out::@s_store_name,@out::@paid] => ["c_last_name", "c_first_name", "s_store_name", "paid"] {result_id = 0 : i32, workers = 8}
    return
  }
}
