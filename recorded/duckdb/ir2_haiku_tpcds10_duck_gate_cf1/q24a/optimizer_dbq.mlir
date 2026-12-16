module {
  dbq.table @customer {columns = {c_birth_country = VARCHAR, c_current_addr_sk = INTEGER, c_customer_sk = INTEGER, c_first_name = VARCHAR, c_last_name = VARCHAR}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_country = VARCHAR, ca_state = VARCHAR, ca_zip = VARCHAR}}
  dbq.table @item {columns = {i_color = VARCHAR, i_current_price = DECIMAL(7,2), i_item_sk = INTEGER, i_manager_id = INTEGER, i_size = VARCHAR, i_units = VARCHAR}}
  dbq.table @store {columns = {s_market_id = INTEGER, s_state = VARCHAR, s_store_name = VARCHAR, s_store_sk = INTEGER, s_zip = VARCHAR}}
  dbq.table @store_returns {columns = {sr_item_sk = INTEGER, sr_ticket_number = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_item_sk = INTEGER, ss_sales_price = DECIMAL(7,2), ss_store_sk = INTEGER, ss_ticket_number = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL(7,2)}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %1 = dbq.scan  {rows = 2875432.0 : f64, table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_item_sk => @store_returns::@sr_item_sk({type = INTEGER}), sr_ticket_number => @store_returns::@sr_ticket_number({type = INTEGER})}
    %2 = dbq.scan  {rows = 10.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_market_id => @store::@s_market_id({type = INTEGER}), s_state => @store::@s_state({type = VARCHAR}), s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER}), s_zip => @store::@s_zip({type = VARCHAR})}
    %3 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_color => @item::@i_color({type = VARCHAR}), i_current_price => @item::@i_current_price({type = DECIMAL(7,2)}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manager_id => @item::@i_manager_id({type = INTEGER}), i_size => @item::@i_size({type = VARCHAR}), i_units => @item::@i_units({type = VARCHAR})}
    %4 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_birth_country => @customer::@c_birth_country({type = VARCHAR}), c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER}), c_first_name => @customer::@c_first_name({type = VARCHAR}), c_last_name => @customer::@c_last_name({type = VARCHAR})}
    %5 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_country => @customer_address::@ca_country({type = VARCHAR}), ca_state => @customer_address::@ca_state({type = VARCHAR}), ca_zip => @customer_address::@ca_zip({type = VARCHAR})}
    %6 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %7 = dbq.fence %6, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %8 = dbq.fence %7, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %9 = dbq.fence %8, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %10 = dbq.fence %9, %5 computes : [@t7::@c0({type = VARCHAR}),@t7::@c1({type = VARCHAR}),@t7::@c2({type = VARCHAR}),@t7::@c3({type = VARCHAR}),@t7::@c4({type = VARCHAR}),@t7::@c5({type = VARCHAR}),@t7::@c6({type = DECIMAL(7,2)}),@t7::@c7({type = INTEGER}),@t7::@c8({type = VARCHAR}),@t7::@c9({type = VARCHAR}),@t7::@c10({type = DECIMAL(38,2)}),@t8::@c0({type = VARCHAR}),@t8::@c1({type = VARCHAR}),@t8::@c2({type = VARCHAR}),@t8::@c3({type = VARCHAR}),@t8::@c4({type = VARCHAR}),@t8::@c5({type = VARCHAR}),@t8::@c6({type = DECIMAL(7,2)}),@t8::@c7({type = INTEGER}),@t8::@c8({type = VARCHAR}),@t8::@c9({type = VARCHAR}),@t9::@c0({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection c_last_name : VARCHAR
      duck.projection c_first_name : VARCHAR
      duck.projection s_store_name : VARCHAR
      duck.projection ca_state : VARCHAR
      duck.projection s_state : VARCHAR
      duck.projection i_color : VARCHAR
      duck.projection i_current_price : DECIMAL(7,2)
      duck.projection i_manager_id : INTEGER
      duck.projection i_units : VARCHAR
      duck.projection i_size : VARCHAR
      duck.projection netpaid : DECIMAL(38,2)
      duck.aggregate @customer::@c_last_name : VARCHAR
      duck.aggregate @customer::@c_first_name : VARCHAR
      duck.aggregate @store::@s_store_name : VARCHAR
      duck.aggregate @customer_address::@ca_state : VARCHAR
      duck.aggregate @store::@s_state : VARCHAR
      duck.aggregate @item::@i_color : VARCHAR
      duck.aggregate @item::@i_current_price : DECIMAL(7,2)
      duck.aggregate @item::@i_manager_id : INTEGER
      duck.aggregate @item::@i_units : VARCHAR
      duck.aggregate @item::@i_size : VARCHAR
      duck.aggregate sum(@store_sales::@ss_sales_price) : DECIMAL(38,2)
      duck.filter (@store_sales::@ss_ticket_number = @store_returns::@sr_ticket_number) : BOOLEAN
      duck.filter (@store_sales::@ss_item_sk = @store_returns::@sr_item_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_customer_sk = @customer::@c_customer_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_item_sk = @item::@i_item_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_store_sk = @store::@s_store_sk) : BOOLEAN
      duck.filter (@customer::@c_current_addr_sk = @customer_address::@ca_address_sk) : BOOLEAN
      duck.filter (@customer::@c_birth_country != upper(@customer_address::@ca_country)) : BOOLEAN
      duck.filter (@store::@s_zip = @customer_address::@ca_zip) : BOOLEAN
      duck.filter (@store::@s_market_id = CAST(9 AS INTEGER)) : BOOLEAN
      tuples.return
    }
    %11 = dbq.aggregate %10 [] computes : [@out::@c_last_name({type = VARCHAR}),@out::@c_first_name({type = VARCHAR}),@out::@s_store_name({type = VARCHAR}),@out::@paid({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection c_last_name : VARCHAR
      duck.projection c_first_name : VARCHAR
      duck.projection s_store_name : VARCHAR
      duck.projection paid : DECIMAL(38,2)
      duck.filter (CAST(sum(netpaid) AS DOUBLE) > SUBQUERY) : BOOLEAN
      duck.aggregate c_last_name : VARCHAR
      duck.aggregate c_first_name : VARCHAR
      duck.aggregate s_store_name : VARCHAR
      duck.aggregate sum(netpaid) : DECIMAL(38,2)
      duck.filter (i_color = CAST('chocolate' AS VARCHAR)) : BOOLEAN
      duck.projection (CAST(0.05 AS DOUBLE) * avg(netpaid)) : DOUBLE
      duck.aggregate avg(netpaid) : DOUBLE
      tuples.return
    } attributes {rows = 1.0 : f64}
    dbq.result %11 [@out::@c_last_name,@out::@c_first_name,@out::@s_store_name,@out::@paid] => ["c_last_name", "c_first_name", "s_store_name", "paid"] {result_id = 0 : i32, workers = 8}
    return
  }
}
