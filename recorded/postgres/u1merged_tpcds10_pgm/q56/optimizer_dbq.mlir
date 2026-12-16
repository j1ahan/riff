module {
  dbq.table @catalog_sales {columns = {cs_bill_addr_sk = INTEGER, cs_item_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_gmt_offset = DECIMAL}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_color = VARCHAR, i_item_id = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_addr_sk = INTEGER, ss_ext_sales_price = DECIMAL, ss_item_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_bill_addr_sk = INTEGER, ws_item_sk = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "index", pg_index = "catalog_sales_pkey", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_bill_addr_sk => @catalog_sales::@cs_bill_addr_sk({type = INTEGER}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["ca_gmt_offset = '-6'"], rows = 109833.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "index", pg_index = "customer_address_pkey", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_gmt_offset => @customer_address::@ca_gmt_offset({type = DECIMAL})}
    %2 = dbq.scan  {pushdown = ["ca_gmt_offset = '-6'"], rows = 109833.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "index", pg_index = "customer_address_pkey", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @customer_address_1::@ca_address_sk({type = INTEGER}), ca_gmt_offset => @customer_address_1::@ca_gmt_offset({type = DECIMAL})}
    %3 = dbq.scan  {pushdown = ["ca_gmt_offset = '-6'"], rows = 109833.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64, pg_access = "index", pg_index = "customer_address_pkey", pg_indexes = "customer_address_pkey on (ca_address_sk)"} strategy = full columns: {ca_address_sk => @customer_address_2::@ca_address_sk({type = INTEGER}), ca_gmt_offset => @customer_address_2::@ca_gmt_offset({type = DECIMAL})}
    %4 = dbq.scan  {pushdown = ["(d_year = 2001) AND (d_moy = 1)"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(d_year = 2001) AND (d_moy = 1)"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim_1::@d_date_sk({type = INTEGER}), d_moy => @date_dim_1::@d_moy({type = INTEGER}), d_year => @date_dim_1::@d_year({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["(d_year = 2001) AND (d_moy = 1)"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_moy => @date_dim_2::@d_moy({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %7 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %8 = dbq.scan  {pushdown = ["i_color = ANY ('{bisque,royal,light}')"], rows = 3288.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_color => @item_1::@i_color({type = VARCHAR}), i_item_id => @item_1::@i_item_id({type = VARCHAR})}
    %9 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_item_id => @item_2::@i_item_id({type = VARCHAR}), i_item_sk => @item_2::@i_item_sk({type = INTEGER})}
    %10 = dbq.scan  {pushdown = ["i_color = ANY ('{bisque,royal,light}')"], rows = 3288.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_color => @item_3::@i_color({type = VARCHAR}), i_item_id => @item_3::@i_item_id({type = VARCHAR})}
    %11 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_item_id => @item_4::@i_item_id({type = VARCHAR}), i_item_sk => @item_4::@i_item_sk({type = INTEGER})}
    %12 = dbq.scan  {pushdown = ["i_color = ANY ('{bisque,royal,light}')"], rows = 3288.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_color => @item_5::@i_color({type = VARCHAR}), i_item_id => @item_5::@i_item_id({type = VARCHAR})}
    %13 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "index", pg_index = "store_sales_pkey", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_addr_sk => @store_sales::@ss_addr_sk({type = INTEGER}), ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %14 = dbq.scan  {rows = 7197632.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "index", pg_index = "web_sales_pkey", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_bill_addr_sk => @web_sales::@ws_bill_addr_sk({type = INTEGER}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %15 = dbq.fence %7, %8 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join semi @item::@i_item_id = @item_1::@i_item_id : BOOLEAN
      tuples.return
    } attributes {pg_method = "hash", pg_build = "right"}
    %16 = dbq.fence %15, %13 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales::@ss_item_sk = @item::@i_item_sk : BOOLEAN
      tuples.return
    }
    %17 = dbq.fence %16, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales::@ss_sold_date_sk = @date_dim::@d_date_sk : BOOLEAN
      tuples.return
    }
    %18 = dbq.fence %17, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @customer_address::@ca_address_sk = @store_sales::@ss_addr_sk : BOOLEAN
      tuples.return
    }
    %19 = dbq.fence %9, %10 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join semi @item_2::@i_item_id = @item_3::@i_item_id : BOOLEAN
      tuples.return
    } attributes {pg_method = "hash", pg_build = "right"}
    %20 = dbq.fence %19, %0 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @catalog_sales::@cs_item_sk = @item_2::@i_item_sk : BOOLEAN
      tuples.return
    }
    %21 = dbq.fence %20, %5 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @catalog_sales::@cs_sold_date_sk = @date_dim_1::@d_date_sk : BOOLEAN
      tuples.return
    }
    %22 = dbq.fence %21, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @customer_address_1::@ca_address_sk = @catalog_sales::@cs_bill_addr_sk : BOOLEAN
      tuples.return
    }
    %23 = dbq.fence %18, %22 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %24 = dbq.fence %11, %12 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join semi @item_4::@i_item_id = @item_5::@i_item_id : BOOLEAN
      tuples.return
    } attributes {pg_method = "hash", pg_build = "right"}
    %25 = dbq.fence %24, %14 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @web_sales::@ws_item_sk = @item_4::@i_item_sk : BOOLEAN
      tuples.return
    }
    %26 = dbq.fence %25, %6 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @web_sales::@ws_sold_date_sk = @date_dim_2::@d_date_sk : BOOLEAN
      tuples.return
    }
    %27 = dbq.fence %26, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @customer_address_2::@ca_address_sk = @web_sales::@ws_bill_addr_sk : BOOLEAN
      tuples.return
    }
    %28 = dbq.fence %23, %27 computes : [@out::@i_item_id({type = VARCHAR}),@out::@total_sales({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @item::@i_item_id : VARCHAR
      duck.aggregate sum((sum@store_sales::@ss_ext_sales_price)) : DECIMAL
      tuples.return
    }
    dbq.result %28 [@out::@i_item_id,@out::@total_sales] => ["i_item_id", "total_sales"] {result_id = 0 : i32, workers = 2}
    return
  }
}
