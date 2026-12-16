module {
  dbq.table @catalog_sales {columns = {cs_bill_hdemo_sk = INTEGER, cs_ext_sales_price = DECIMAL, cs_item_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_qoy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_category = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_ext_sales_price = DECIMAL, ss_item_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = DECIMAL, ws_item_sk = INTEGER, ws_sold_date_sk = INTEGER, ws_warehouse_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["cs_bill_hdemo_sk IS NULL"], rows = 2880253.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_bill_hdemo_sk => @catalog_sales::@cs_bill_hdemo_sk({type = INTEGER}), cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_qoy => @date_dim::@d_qoy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %2 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_qoy => @date_dim_2::@d_qoy({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %3 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER}), d_qoy => @date_dim_3::@d_qoy({type = INTEGER}), d_year => @date_dim_3::@d_year({type = INTEGER})}
    %4 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_category => @item::@i_category({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_category => @item_2::@i_category({type = VARCHAR}), i_item_sk => @item_2::@i_item_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_category => @item_3::@i_category({type = VARCHAR}), i_item_sk => @item_3::@i_item_sk({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["ss_customer_sk IS NULL"], rows = 5760199.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %8 = dbq.scan  {pushdown = ["ws_warehouse_sk IS NULL"], rows = 1439514.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER}), ws_warehouse_sk => @web_sales::@ws_warehouse_sk({type = INTEGER})}
    %9 = dbq.join inner %4, %7  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5760199.0 : f64}
    %10 = dbq.join inner %1, %9  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5760199.0 : f64}
    %11 = dbq.fence %10 computes : [@t10::@c0({type = VARCHAR}),@t10::@c1({type = VARCHAR}),@t10::@c2({type = INTEGER}),@t10::@c3({type = INTEGER}),@t10::@c4({type = VARCHAR}),@t10::@c5({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection Utf8('store') AS channel : VARCHAR
      duck.projection Utf8('ss_customer_sk') AS col_name : VARCHAR
      duck.projection @date_dim::@d_year : INTEGER
      duck.projection @date_dim::@d_qoy : INTEGER
      duck.projection @item::@i_category : VARCHAR
      duck.projection @store_sales::@ss_ext_sales_price AS ext_sales_price : DECIMAL
      tuples.return
    }
    %12 = dbq.join inner %5, %8  on [@item_2::@i_item_sk] = [@web_sales::@ws_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1439514.0 : f64}
    %13 = dbq.join inner %2, %12  on [@date_dim_2::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1439514.0 : f64}
    %14 = dbq.fence %13 computes : [@t11::@c0({type = VARCHAR}),@t11::@c1({type = VARCHAR}),@t11::@c2({type = INTEGER}),@t11::@c3({type = INTEGER}),@t11::@c4({type = VARCHAR}),@t11::@c5({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection Utf8('web') AS channel : VARCHAR
      duck.projection Utf8('ws_warehouse_sk') AS col_name : VARCHAR
      duck.projection @date_dim_2::@d_year : INTEGER
      duck.projection @date_dim_2::@d_qoy : INTEGER
      duck.projection @item_2::@i_category : VARCHAR
      duck.projection @web_sales::@ws_ext_sales_price AS ext_sales_price : DECIMAL
      tuples.return
    }
    %15 = dbq.fence %11, %14 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %16 = dbq.join inner %6, %0  on [@item_3::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2880253.0 : f64}
    %17 = dbq.join inner %3, %16  on [@date_dim_3::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2880253.0 : f64}
    %18 = dbq.fence %17 computes : [@t9::@c0({type = VARCHAR}),@t9::@c1({type = VARCHAR}),@t9::@c2({type = INTEGER}),@t9::@c3({type = INTEGER}),@t9::@c4({type = VARCHAR}),@t9::@c5({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection Utf8('catalog') AS channel : VARCHAR
      duck.projection Utf8('cs_bill_hdemo_sk') AS col_name : VARCHAR
      duck.projection @date_dim_3::@d_year : INTEGER
      duck.projection @date_dim_3::@d_qoy : INTEGER
      duck.projection @item_3::@i_category : VARCHAR
      duck.projection @catalog_sales::@cs_ext_sales_price AS ext_sales_price : DECIMAL
      tuples.return
    }
    %19 = dbq.fence %15, %18 computes : [@out::@channel({type = VARCHAR}),@out::@col_name({type = VARCHAR}),@out::@d_year({type = INTEGER}),@out::@d_qoy({type = INTEGER}),@out::@i_category({type = VARCHAR}),@out::@sales_cnt({type = BIGINT}),@out::@sales_amt({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: foo.channel ASC NULLS LAST, foo.col_name ASC NULLS LAST, foo.d_year ASC NULLS LAST, foo.d_qoy ASC NULLS LAST, foo.i_category ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection foo.channel : VARCHAR
      duck.projection foo.col_name : VARCHAR
      duck.projection foo.d_year : INTEGER
      duck.projection foo.d_qoy : INTEGER
      duck.projection foo.i_category : VARCHAR
      duck.projection count(Int64(1)) AS count(*) AS sales_cnt : BIGINT
      duck.projection sum(foo.ext_sales_price) AS sales_amt : DECIMAL
      duck.aggregate foo.channel : VARCHAR
      duck.aggregate foo.col_name : VARCHAR
      duck.aggregate foo.d_year : INTEGER
      duck.aggregate foo.d_qoy : INTEGER
      duck.aggregate foo.i_category : VARCHAR
      duck.aggregate count(Int64(1)) : BIGINT
      duck.aggregate sum(foo.ext_sales_price) : DECIMAL
      duck.subqueryalias SubqueryAlias: foo : VARCHAR
      duck.union Union : VARCHAR
      tuples.return
    }
    dbq.result %19 [@out::@channel,@out::@col_name,@out::@d_year,@out::@d_qoy,@out::@i_category,@out::@sales_cnt,@out::@sales_amt] => ["channel", "col_name", "d_year", "d_qoy", "i_category", "sales_cnt", "sales_amt"] {result_id = 0 : i32, workers = 8}
    return
  }
}
