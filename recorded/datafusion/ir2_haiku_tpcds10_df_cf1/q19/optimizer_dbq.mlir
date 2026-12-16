module {
  dbq.table @customer {columns = {c_current_addr_sk = INTEGER, c_customer_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_zip = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_brand = VARCHAR, i_brand_id = INTEGER, i_item_sk = INTEGER, i_manager_id = INTEGER, i_manufact = VARCHAR, i_manufact_id = INTEGER}}
  dbq.table @store {columns = {s_store_sk = INTEGER, s_zip = VARCHAR}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_ext_sales_price = DECIMAL, ss_item_sk = INTEGER, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_current_addr_sk => @customer::@c_current_addr_sk({type = INTEGER}), c_customer_sk => @customer::@c_customer_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 250000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_zip => @customer_address::@ca_zip({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["(d_moy = Int32(12)) AND (d_year = Int32(2000))"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["i_manager_id = Int32(13)"], rows = 1020.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand => @item::@i_brand({type = VARCHAR}), i_brand_id => @item::@i_brand_id({type = INTEGER}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manager_id => @item::@i_manager_id({type = INTEGER}), i_manufact => @item::@i_manufact({type = VARCHAR}), i_manufact_id => @item::@i_manufact_id({type = INTEGER})}
    %4 = dbq.scan  {table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_sk => @store::@s_store_sk({type = INTEGER}), s_zip => @store::@s_zip({type = VARCHAR})}
    %5 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %6 = dbq.join inner %2, %5  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 488686.0 : f64}
    %7 = dbq.join inner %3, %6  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4886.0 : f64}
    %8 = dbq.join inner %7, %0  on [@store_sales::@ss_customer_sk] = [@customer::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4886.0 : f64}
    %9 = dbq.join inner %8, %1  on [@customer::@c_current_addr_sk] = [@customer_address::@ca_address_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4886.0 : f64}
    %10 = dbq.fence %9 computes : [@t6::@c0({type = INTEGER}),@t6::@c1({type = DECIMAL}),@t6::@c2({type = INTEGER}),@t6::@c3({type = VARCHAR}),@t6::@c4({type = INTEGER}),@t6::@c5({type = VARCHAR}),@t6::@c6({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales::@ss_store_sk : INTEGER
      duck.projection @store_sales::@ss_ext_sales_price : DECIMAL
      duck.projection @item::@i_brand_id : INTEGER
      duck.projection @item::@i_brand : VARCHAR
      duck.projection @item::@i_manufact_id : INTEGER
      duck.projection @item::@i_manufact : VARCHAR
      duck.projection @customer_address::@ca_zip : VARCHAR
      tuples.return
    }
    %11 = dbq.fence %10, %4 computes : [@out::@brand_id({type = INTEGER}),@out::@brand({type = VARCHAR}),@out::@i_manufact_id({type = INTEGER}),@out::@i_manufact({type = VARCHAR}),@out::@ext_price({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection brand_id : INTEGER
      duck.projection brand : VARCHAR
      duck.projection item.i_manufact_id : INTEGER
      duck.projection item.i_manufact : VARCHAR
      duck.projection ext_price : DECIMAL
      duck.sort Sort: ext_price DESC NULLS FIRST, item.i_brand ASC NULLS LAST, item.i_brand_id ASC NULLS LAST, item.i_manufact_id ASC NULLS LAST, item.i_manufact ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection item.i_brand_id AS brand_id : INTEGER
      duck.projection item.i_brand AS brand : VARCHAR
      duck.projection item.i_manufact_id : INTEGER
      duck.projection item.i_manufact : VARCHAR
      duck.projection sum(store_sales.ss_ext_sales_price) AS ext_price : DECIMAL
      duck.projection item.i_brand : VARCHAR
      duck.projection item.i_brand_id : INTEGER
      duck.aggregate @t6::@c3 : VARCHAR
      duck.aggregate @t6::@c2 : INTEGER
      duck.aggregate @t6::@c4 : INTEGER
      duck.aggregate @t6::@c5 : VARCHAR
      duck.aggregate sum(@t6::@c1) : DECIMAL
      duck.projection @t6::@c1 : DECIMAL
      duck.projection @t6::@c2 : INTEGER
      duck.projection @t6::@c3 : VARCHAR
      duck.projection @t6::@c4 : INTEGER
      duck.projection @t6::@c5 : VARCHAR
      duck.join inner Inner Join: store_sales.ss_store_sk = store.s_store_sk Filter: substr(customer_address.ca_zip, Int64(1), Int64(5)) != substr(store.s_zip, Int64(1), Int64(5)) : VARCHAR
      tuples.return
    }
    dbq.result %11 [@out::@brand_id,@out::@brand,@out::@i_manufact_id,@out::@i_manufact,@out::@ext_price] => ["brand_id", "brand", "i_manufact_id", "i_manufact", "ext_price"] {result_id = 0 : i32, workers = 8}
    return
  }
}
