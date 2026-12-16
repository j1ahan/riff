module {
  dbq.table @catalog_sales {columns = {cs_bill_addr_sk = INTEGER, cs_ext_sales_price = DECIMAL, cs_item_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_gmt_offset = DECIMAL}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_category = VARCHAR, i_item_sk = INTEGER, i_manufact_id = INTEGER}}
  dbq.table @store_sales {columns = {ss_addr_sk = INTEGER, ss_ext_sales_price = DECIMAL, ss_item_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_bill_addr_sk = INTEGER, ws_ext_sales_price = DECIMAL, ws_item_sk = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "seq", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_bill_addr_sk => @catalog_sales::@cs_bill_addr_sk({type = INTEGER}), cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["ca_gmt_offset = '-6'"], rows = 109833.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "index", pg_index = "customer_address_pkey", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_gmt_offset => @customer_address::@ca_gmt_offset({type = DECIMAL})}
    %2 = dbq.scan  {pushdown = ["ca_gmt_offset = '-6'"], rows = 109833.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "index", pg_index = "customer_address_pkey", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @customer_address_1::@ca_address_sk({type = INTEGER}), ca_gmt_offset => @customer_address_1::@ca_gmt_offset({type = DECIMAL})}
    %3 = dbq.scan  {pushdown = ["ca_gmt_offset = '-6'"], rows = 109833.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "index", pg_index = "customer_address_pkey", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @customer_address_2::@ca_address_sk({type = INTEGER}), ca_gmt_offset => @customer_address_2::@ca_gmt_offset({type = DECIMAL})}
    %4 = dbq.scan  {pushdown = ["(d_year = 2000) AND (d_moy = 6)"], rows = 29.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(d_year = 2000) AND (d_moy = 6)"], rows = 29.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim_1::@d_date_sk({type = INTEGER}), d_moy => @date_dim_1::@d_moy({type = INTEGER}), d_year => @date_dim_1::@d_year({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["(d_year = 2000) AND (d_moy = 6)"], rows = 29.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_moy => @date_dim_2::@d_moy({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %7 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manufact_id => @item::@i_manufact_id({type = INTEGER})}
    %8 = dbq.scan  {pushdown = ["i_category = 'Jewelry'"], rows = 10163.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_category => @item_1::@i_category({type = VARCHAR}), i_manufact_id => @item_1::@i_manufact_id({type = INTEGER})}
    %9 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_item_sk => @item_2::@i_item_sk({type = INTEGER}), i_manufact_id => @item_2::@i_manufact_id({type = INTEGER})}
    %10 = dbq.scan  {pushdown = ["i_category = 'Jewelry'"], rows = 10163.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_category => @item_3::@i_category({type = VARCHAR}), i_manufact_id => @item_3::@i_manufact_id({type = INTEGER})}
    %11 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_item_sk => @item_4::@i_item_sk({type = INTEGER}), i_manufact_id => @item_4::@i_manufact_id({type = INTEGER})}
    %12 = dbq.scan  {pushdown = ["i_category = 'Jewelry'"], rows = 10163.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_category => @item_5::@i_category({type = VARCHAR}), i_manufact_id => @item_5::@i_manufact_id({type = INTEGER})}
    %13 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_addr_sk => @store_sales::@ss_addr_sk({type = INTEGER}), ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %14 = dbq.scan  {rows = 7197632.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "seq", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_bill_addr_sk => @web_sales::@ws_bill_addr_sk({type = INTEGER}), ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %15 = dbq.fence %13, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales::@ss_sold_date_sk = @date_dim::@d_date_sk : BOOLEAN
      tuples.return
    }
    %16 = dbq.fence %15, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @customer_address::@ca_address_sk = @store_sales::@ss_addr_sk : BOOLEAN
      tuples.return
    }
    %17 = dbq.fence %16, %7 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @item::@i_item_sk = @store_sales::@ss_item_sk : BOOLEAN
      tuples.return
    }
    %18 = dbq.fence %8, %17 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @item::@i_manufact_id = @item_1::@i_manufact_id : BOOLEAN
      tuples.return
    }
    %19 = dbq.fence %10 computes : [@t15::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @item_3::@i_manufact_id : INTEGER
      tuples.return
    } attributes {rows = 1000.0 : f64}
    %20 = dbq.join inner %5, %0  on [@date_dim_1::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5690.0 : f64, pg_method = "hash"}
    %21 = dbq.join inner %2, %20  on [@customer_address_1::@ca_address_sk] = [@catalog_sales::@cs_bill_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2486.0 : f64, pg_method = "nested_loop"}
    %22 = dbq.join inner %9, %21  on [@item_2::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2486.0 : f64, pg_method = "nested_loop"}
    %23 = dbq.join inner %22, %19  on [@item_2::@i_manufact_id] = [@t15::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2479.0 : f64, pg_method = "nested_loop_materialize"}
    %24 = dbq.fence %18, %23 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %25 = dbq.fence %12 computes : [@t16::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @item_5::@i_manufact_id : INTEGER
      tuples.return
    } attributes {rows = 1000.0 : f64}
    %26 = dbq.join inner %6, %14  on [@date_dim_2::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2857.0 : f64, pg_method = "hash"}
    %27 = dbq.join inner %3, %26  on [@customer_address_2::@ca_address_sk] = [@web_sales::@ws_bill_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1255.0 : f64, pg_method = "nested_loop"}
    %28 = dbq.join inner %11, %27  on [@item_4::@i_item_sk] = [@web_sales::@ws_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1255.0 : f64, pg_method = "nested_loop"}
    %29 = dbq.join inner %28, %25  on [@item_4::@i_manufact_id] = [@t16::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1252.0 : f64, pg_method = "nested_loop_materialize"}
    %30 = dbq.fence %24, %29 computes : [@out::@i_manufact_id({type = INTEGER}),@out::@total_sales({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @item::@i_manufact_id : INTEGER
      duck.aggregate sum((sum@store_sales::@ss_ext_sales_price)) : DECIMAL
      tuples.return
    }
    dbq.result %30 [@out::@i_manufact_id,@out::@total_sales] => ["i_manufact_id", "total_sales"] {result_id = 0 : i32, workers = 2}
    return
  }
}
