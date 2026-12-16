module {
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_zip = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_brand = VARCHAR, i_brand_id = INTEGER, i_item_sk = INTEGER, i_manager_id = INTEGER, i_manufact = VARCHAR, i_manufact_id = INTEGER}}
  dbq.table @store {columns = {s_store_sk = INTEGER, s_zip = VARCHAR}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_ext_sales_price = DECIMAL(7,2), ss_item_sk = INTEGER, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %1 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL(7,2)}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 1063.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand => @item::@i_brand({type = VARCHAR}), i_brand_id => @item::@i_brand_id({type = INTEGER}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manager_id => @item::@i_manager_id({type = INTEGER}), i_manufact => @item::@i_manufact({type = VARCHAR}), i_manufact_id => @item::@i_manufact_id({type = INTEGER})}
    %3 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_zip => @customer_address::@ca_zip({type = VARCHAR})}
    %5 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_sk => @store::@s_store_sk({type = INTEGER}), s_zip => @store::@s_zip({type = VARCHAR})}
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
    %10 = dbq.fence %9, %5 computes : [@out::@brand_id({type = INTEGER}),@out::@brand({type = VARCHAR}),@out::@i_manufact_id({type = INTEGER}),@out::@i_manufact({type = VARCHAR}),@out::@ext_price({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection brand_id : INTEGER
      duck.projection brand : VARCHAR
      duck.projection i_manufact_id : INTEGER
      duck.projection i_manufact : VARCHAR
      duck.projection ext_price : DECIMAL(38,2)
      duck.aggregate @item::@i_brand : VARCHAR
      duck.aggregate @item::@i_brand_id : INTEGER
      duck.aggregate @item::@i_manufact_id : INTEGER
      duck.aggregate @item::@i_manufact : VARCHAR
      duck.aggregate sum(@store_sales::@ss_ext_sales_price) : DECIMAL(38,2)
      duck.filter (@date_dim::@d_date_sk = @store_sales::@ss_sold_date_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_item_sk = @item::@i_item_sk) : BOOLEAN
      duck.filter (@item::@i_manager_id = CAST(13 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim::@d_moy = CAST(12 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim::@d_year = CAST(2000 AS INTEGER)) : BOOLEAN
      duck.filter (@store_sales::@ss_customer_sk = @customer::@c_customer_sk) : BOOLEAN
      duck.filter (@customer::@c_current_addr_sk = @customer_address::@ca_address_sk) : BOOLEAN
      duck.filter (substr(@customer_address::@ca_zip, CAST(1 AS BIGINT), CAST(5 AS BIGINT)) != substr(@store::@s_zip, CAST(1 AS BIGINT), CAST(5 AS BIGINT))) : BOOLEAN
      duck.filter (@store_sales::@ss_store_sk = @store::@s_store_sk) : BOOLEAN
      tuples.return
    }
    dbq.result %10 [@out::@brand_id,@out::@brand,@out::@i_manufact_id,@out::@i_manufact,@out::@ext_price] => ["brand_id", "brand", "i_manufact_id", "i_manufact", "ext_price"] {result_id = 0 : i32, workers = 8}
    return
  }
}
