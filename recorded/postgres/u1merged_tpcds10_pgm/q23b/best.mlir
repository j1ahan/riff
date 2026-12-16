module {
  dbq.table @catalog_sales {columns = {cs_bill_customer_sk = INTEGER, cs_item_sk = INTEGER, cs_list_price = DECIMAL, cs_quantity = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @cte_best_ss_customer {columns = {c_customer_sk = VARCHAR}}
  dbq.table @cte_frequent_ss_items {columns = {item_sk = VARCHAR}}
  dbq.table @customer {columns = {c_customer_sk = INTEGER, c_first_name = VARCHAR, c_last_name = VARCHAR}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_item_desc = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_item_sk = INTEGER, ss_quantity = INTEGER, ss_sales_price = DECIMAL, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_bill_customer_sk = INTEGER, ws_item_sk = INTEGER, ws_list_price = DECIMAL, ws_quantity = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {table_identifier = "cte_best_ss_customer", total_rows = 0.0 : f64, pg_access = "cte_scan"} strategy = full columns: {c_customer_sk => @best_ss_customer::@c_customer_sk({type = VARCHAR})}
    %1 = dbq.scan  {table_identifier = "cte_best_ss_customer", total_rows = 0.0 : f64, pg_access = "cte_scan"} strategy = full columns: {c_customer_sk => @best_ss_customer_1::@c_customer_sk({type = VARCHAR})}
    %2 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "bitmap", pg_index = "catalog_sales_pkey", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = INTEGER}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_list_price => @catalog_sales::@cs_list_price({type = DECIMAL}), cs_quantity => @catalog_sales::@cs_quantity({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64, pg_access = "index", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_customer_sk)"} strategy = full columns: {c_customer_sk => @customer::@c_customer_sk({type = INTEGER}), c_first_name => @customer::@c_first_name({type = VARCHAR}), c_last_name => @customer::@c_last_name({type = VARCHAR})}
    %4 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64, pg_access = "index", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_customer_sk)"} strategy = full columns: {c_customer_sk => @customer_1::@c_customer_sk({type = INTEGER}), c_first_name => @customer_1::@c_first_name({type = VARCHAR}), c_last_name => @customer_1::@c_last_name({type = VARCHAR})}
    %5 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64, pg_access = "index_only", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_customer_sk)"} strategy = full columns: {c_customer_sk => @customer_2::@c_customer_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64, pg_access = "index_only", pg_index = "customer_pkey", pg_indexes = "customer_pkey on (c_customer_sk)"} strategy = full columns: {c_customer_sk => @customer_3::@c_customer_sk({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["(d_year = 1999) AND (d_moy = 7)"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %8 = dbq.scan  {pushdown = ["(d_year = 1999) AND (d_moy = 7)"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim_1::@d_date_sk({type = INTEGER}), d_moy => @date_dim_1::@d_moy({type = INTEGER}), d_year => @date_dim_1::@d_year({type = INTEGER})}
    %9 = dbq.scan  {pushdown = ["d_year = ANY ('{1999,2000,2001,2002}')"], rows = 1453.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim_2::@d_date({type = DATE}), d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %10 = dbq.scan  {pushdown = ["d_year = ANY ('{1999,2000,2001,2002}')"], rows = 1453.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER}), d_year => @date_dim_3::@d_year({type = INTEGER})}
    %11 = dbq.scan  {table_identifier = "cte_frequent_ss_items", total_rows = 0.0 : f64, pg_access = "cte_scan"} strategy = full columns: {item_sk => @frequent_ss_items::@item_sk({type = VARCHAR})}
    %12 = dbq.scan  {table_identifier = "cte_frequent_ss_items", total_rows = 0.0 : f64, pg_access = "cte_scan"} strategy = full columns: {item_sk => @frequent_ss_items_1::@item_sk({type = VARCHAR})}
    %13 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_item_desc => @item::@i_item_desc({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %14 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %15 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_customer_sk => @store_sales_1::@ss_customer_sk({type = INTEGER}), ss_quantity => @store_sales_1::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales_1::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales_1::@ss_sold_date_sk({type = INTEGER})}
    %16 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_customer_sk => @store_sales_2::@ss_customer_sk({type = INTEGER}), ss_quantity => @store_sales_2::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales_2::@ss_sales_price({type = DECIMAL})}
    %17 = dbq.scan  {rows = 7197632.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "index", pg_index = "web_sales_pkey", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_bill_customer_sk => @web_sales::@ws_bill_customer_sk({type = INTEGER}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_list_price => @web_sales::@ws_list_price({type = DECIMAL}), ws_quantity => @web_sales::@ws_quantity({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %18 = dbq.join inner %9, %14  on [@date_dim_2::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 548001.0 : f64, pg_method = "hash"}
    %19 = dbq.join inner %13, %18  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 548001.0 : f64, pg_method = "hash"}
    %20 = dbq.fence %19 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.having count(*) > 4 : BOOLEAN
      tuples.return
    }
    %21 = dbq.join inner %10, %15  on [@date_dim_3::@d_date_sk] = [@store_sales_1::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 548001.0 : f64, pg_method = "hash"}
    %22 = dbq.join inner %5, %21  on [@customer_2::@c_customer_sk] = [@store_sales_1::@ss_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 523834.0 : f64, pg_method = "hash"}
    %23 = dbq.join inner %16, %6  on [@store_sales_2::@ss_customer_sk] = [@customer_3::@c_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 114194.0 : f64, pg_method = "hash"}
    %24 = dbq.fence %22, %23 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.having sum((@store_sales_2::@ss_quantity * @store_sales_2::@ss_sales_price)) > (0.95000000000000000000 * (InitPlan expr_1).col1) : BOOLEAN
      tuples.return
    }
    %25 = dbq.fence %20, %24 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %26 = dbq.fence %11, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @catalog_sales::@cs_item_sk = @frequent_ss_items::@item_sk : BOOLEAN
      tuples.return
    }
    %27 = dbq.fence %26, %7 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @catalog_sales::@cs_sold_date_sk = @date_dim::@d_date_sk : BOOLEAN
      tuples.return
    }
    %28 = dbq.fence %27, %0 computes : [@t18::@c0({type = INTEGER}),@t18::@c1({type = DECIMAL}),@t18::@c2({type = INTEGER}),@t18::@c3({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_sales::@cs_quantity : INTEGER
      duck.projection @catalog_sales::@cs_list_price : DECIMAL
      duck.projection @catalog_sales::@cs_bill_customer_sk : INTEGER
      duck.projection @best_ss_customer::@c_customer_sk : VARCHAR
      duck.join semi @catalog_sales::@cs_bill_customer_sk = @best_ss_customer::@c_customer_sk : BOOLEAN
      tuples.return
    } attributes {rows = 1031.0 : f64, pg_method = "hash", pg_build = "right"}
    %29 = dbq.join inner %3, %28  on [@customer::@c_customer_sk] = [@t18::@c2] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1026.0 : f64, pg_method = "nested_loop"}
    %30 = dbq.fence %12, %17 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @web_sales::@ws_item_sk = @frequent_ss_items_1::@item_sk : BOOLEAN
      tuples.return
    }
    %31 = dbq.fence %30, %8 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @web_sales::@ws_sold_date_sk = @date_dim_1::@d_date_sk : BOOLEAN
      tuples.return
    }
    %32 = dbq.fence %31, %1 computes : [@t19::@c0({type = INTEGER}),@t19::@c1({type = DECIMAL}),@t19::@c2({type = INTEGER}),@t19::@c3({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_sales::@ws_quantity : INTEGER
      duck.projection @web_sales::@ws_list_price : DECIMAL
      duck.projection @web_sales::@ws_bill_customer_sk : INTEGER
      duck.projection @best_ss_customer_1::@c_customer_sk : VARCHAR
      duck.join semi @web_sales::@ws_bill_customer_sk = @best_ss_customer_1::@c_customer_sk : BOOLEAN
      tuples.return
    } attributes {rows = 649.0 : f64, pg_method = "hash", pg_build = "right"}
    %33 = dbq.join inner %4, %32  on [@customer_1::@c_customer_sk] = [@t19::@c2] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 649.0 : f64, pg_method = "nested_loop"}
    %34 = dbq.fence %29, %33 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %35 = dbq.fence %25, %34 computes : [@out::@c_last_name({type = VARCHAR}),@out::@c_first_name({type = VARCHAR}),@out::@sales({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @customer::@c_last_name : VARCHAR
      duck.projection @customer::@c_first_name : VARCHAR
      duck.projection sum((@t18::@c0 * @t18::@c1)) : DECIMAL
      tuples.return
    }
    dbq.result %35 [@out::@c_last_name,@out::@c_first_name,@out::@sales] => ["c_last_name", "c_first_name", "sales"] {result_id = 0 : i32, workers = 2}
    return
  }
}
