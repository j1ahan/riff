module {
  dbq.table @catalog_sales {columns = {cs_bill_hdemo_sk = INTEGER, cs_ext_sales_price = DECIMAL, cs_item_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_qoy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_category = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_ext_sales_price = DECIMAL, ss_item_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = DECIMAL, ws_item_sk = INTEGER, ws_sold_date_sk = INTEGER, ws_warehouse_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["cs_bill_hdemo_sk IS NULL"], rows = 70079.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "seq", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_bill_hdemo_sk => @catalog_sales::@cs_bill_hdemo_sk({type = INTEGER}), cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_qoy => @date_dim::@d_qoy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %2 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "index", pg_index = "date_dim_pkey", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim_1::@d_date_sk({type = INTEGER}), d_qoy => @date_dim_1::@d_qoy({type = INTEGER}), d_year => @date_dim_1::@d_year({type = INTEGER})}
    %3 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "index", pg_index = "date_dim_pkey", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_qoy => @date_dim_2::@d_qoy({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %4 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_category => @item::@i_category({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_category => @item_1::@i_category({type = VARCHAR}), i_item_sk => @item_1::@i_item_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_category => @item_2::@i_category({type = VARCHAR}), i_item_sk => @item_2::@i_item_sk({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["ss_customer_sk IS NULL"], rows = 1270145.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %8 = dbq.scan  {pushdown = ["ws_warehouse_sk IS NULL"], rows = 2879.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "seq", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER}), ws_warehouse_sk => @web_sales::@ws_warehouse_sk({type = INTEGER})}
    %9 = dbq.join inner %1, %7  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 506241.0 : f64, pg_method = "hash"}
    %10 = dbq.join inner %4, %9  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 506241.0 : f64, pg_method = "hash"}
    %11 = dbq.join inner %2, %0  on [@date_dim_1::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 29062.0 : f64, pg_method = "nested_loop_memoize"}
    %12 = dbq.join inner %5, %11  on [@item_1::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 29062.0 : f64, pg_method = "hash"}
    %13 = dbq.fence %10, %12 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %14 = dbq.join inner %3, %8  on [@date_dim_2::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1199.0 : f64, pg_method = "nested_loop"}
    %15 = dbq.join inner %6, %14  on [@item_2::@i_item_sk] = [@web_sales::@ws_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1199.0 : f64, pg_method = "nested_loop"}
    %16 = dbq.fence %13, %15 computes : [@out::@channel({type = VARCHAR}),@out::@col_name({type = VARCHAR}),@out::@d_year({type = INTEGER}),@out::@d_qoy({type = INTEGER}),@out::@i_category({type = VARCHAR}),@out::@sales_cnt({type = BIGINT}),@out::@sales_amt({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate 'store' : VARCHAR
      duck.aggregate 'ss_customer_sk' : VARCHAR
      duck.aggregate @date_dim::@d_year : INTEGER
      duck.aggregate @date_dim::@d_qoy : INTEGER
      duck.aggregate @item::@i_category : VARCHAR
      duck.aggregate count(*) : BIGINT
      duck.aggregate sum@store_sales::@ss_ext_sales_price : DECIMAL
      tuples.return
    }
    dbq.result %16 [@out::@channel,@out::@col_name,@out::@d_year,@out::@d_qoy,@out::@i_category,@out::@sales_cnt,@out::@sales_amt] => ["channel", "col_name", "d_year", "d_qoy", "i_category", "sales_cnt", "sales_amt"] {result_id = 0 : i32, workers = 2}
    return
  }
}
