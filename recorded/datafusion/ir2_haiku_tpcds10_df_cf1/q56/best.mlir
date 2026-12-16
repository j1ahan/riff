module {
  dbq.table @catalog_sales {columns = {cs_bill_addr_sk = INTEGER, cs_ext_sales_price = DECIMAL, cs_item_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_gmt_offset = DECIMAL}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_color = VARCHAR, i_item_id = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_addr_sk = INTEGER, ss_ext_sales_price = DECIMAL, ss_item_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_bill_addr_sk = INTEGER, ws_ext_sales_price = DECIMAL, ws_item_sk = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %4 = dbq.scan  {pushdown = ["ca_gmt_offset = Decimal128(Some(-600),5,2)"], rows = 50000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_gmt_offset => @customer_address::@ca_gmt_offset({type = DECIMAL})}
    %7 = dbq.scan  {pushdown = ["(d_year = Int32(2001)) AND (d_moy = Int32(1))"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %13 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_addr_sk => @store_sales::@ss_addr_sk({type = INTEGER}), ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %15 = dbq.join inner %7, %13  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 488686.0 : f64}
    %16 = dbq.join inner %4, %15  on [@customer_address::@ca_address_sk] = [@store_sales::@ss_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 488686.0 : f64}
    %10 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %17 = dbq.join inner %16, %10  on [@store_sales::@ss_item_sk] = [@item::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 488686.0 : f64}
    %18 = dbq.fence %17 computes : [@t19::@c0({type = DECIMAL}),@t19::@c1({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales::@ss_ext_sales_price : DECIMAL
      duck.projection @item::@i_item_id : VARCHAR
      tuples.return
    }
    %0 = dbq.scan  {pushdown = ["i_color = Utf8('bisque') OR i_color = Utf8('royal') OR i_color = Utf8('light')"], table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_color => @__correlated_sq_1::@i_color({type = VARCHAR}), i_item_id => @__correlated_sq_1::@i_item_id({type = VARCHAR})}
    %19 = dbq.fence %18, %0 computes : [@t15::@c0({type = VARCHAR}),@t15::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: ss : VARCHAR
      duck.projection item.i_item_id : VARCHAR
      duck.projection sum(store_sales.ss_ext_sales_price) AS total_sales : DECIMAL
      duck.aggregate @t19::@c1 : VARCHAR
      duck.aggregate sum(@t19::@c0) : DECIMAL
      duck.join leftsemi LeftSemi Join: item.i_item_id = __correlated_sq_1.i_item_id : VARCHAR
      tuples.return
    }
    %5 = dbq.scan  {pushdown = ["ca_gmt_offset = Decimal128(Some(-600),5,2)"], rows = 50000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address_2::@ca_address_sk({type = INTEGER}), ca_gmt_offset => @customer_address_2::@ca_gmt_offset({type = DECIMAL})}
    %8 = dbq.scan  {pushdown = ["(d_year = Int32(2001)) AND (d_moy = Int32(1))"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_moy => @date_dim_2::@d_moy({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %3 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_bill_addr_sk => @catalog_sales::@cs_bill_addr_sk({type = INTEGER}), cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %20 = dbq.join inner %8, %3  on [@date_dim_2::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 242761.0 : f64}
    %21 = dbq.join inner %5, %20  on [@customer_address_2::@ca_address_sk] = [@catalog_sales::@cs_bill_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 70859.0 : f64}
    %11 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_id => @item_2::@i_item_id({type = VARCHAR}), i_item_sk => @item_2::@i_item_sk({type = INTEGER})}
    %22 = dbq.join inner %21, %11  on [@catalog_sales::@cs_item_sk] = [@item_2::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 70859.0 : f64}
    %23 = dbq.fence %22 computes : [@t18::@c0({type = DECIMAL}),@t18::@c1({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_sales::@cs_ext_sales_price : DECIMAL
      duck.projection @item_2::@i_item_id : VARCHAR
      tuples.return
    }
    %1 = dbq.scan  {pushdown = ["i_color = Utf8('bisque') OR i_color = Utf8('royal') OR i_color = Utf8('light')"], table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_color => @__correlated_sq_2::@i_color({type = VARCHAR}), i_item_id => @__correlated_sq_2::@i_item_id({type = VARCHAR})}
    %24 = dbq.fence %23, %1 computes : [@t16::@c0({type = VARCHAR}),@t16::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: cs : VARCHAR
      duck.projection item.i_item_id : VARCHAR
      duck.projection sum(catalog_sales.cs_ext_sales_price) AS total_sales : DECIMAL
      duck.aggregate @t18::@c1 : VARCHAR
      duck.aggregate sum(@t18::@c0) : DECIMAL
      duck.join leftsemi LeftSemi Join: item.i_item_id = __correlated_sq_2.i_item_id : VARCHAR
      tuples.return
    }
    %25 = dbq.fence %19, %24 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %6 = dbq.scan  {pushdown = ["ca_gmt_offset = Decimal128(Some(-600),5,2)"], rows = 50000.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address_3::@ca_address_sk({type = INTEGER}), ca_gmt_offset => @customer_address_3::@ca_gmt_offset({type = DECIMAL})}
    %9 = dbq.scan  {pushdown = ["(d_year = Int32(2001)) AND (d_moy = Int32(1))"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER}), d_moy => @date_dim_3::@d_moy({type = INTEGER}), d_year => @date_dim_3::@d_year({type = INTEGER})}
    %14 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_bill_addr_sk => @web_sales::@ws_bill_addr_sk({type = INTEGER}), ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %26 = dbq.join inner %9, %14  on [@date_dim_3::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 122126.0 : f64}
    %27 = dbq.join inner %6, %26  on [@customer_address_3::@ca_address_sk] = [@web_sales::@ws_bill_addr_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 50723.0 : f64}
    %12 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_id => @item_3::@i_item_id({type = VARCHAR}), i_item_sk => @item_3::@i_item_sk({type = INTEGER})}
    %28 = dbq.join inner %27, %12  on [@web_sales::@ws_item_sk] = [@item_3::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 50723.0 : f64}
    %29 = dbq.fence %28 computes : [@t20::@c0({type = DECIMAL}),@t20::@c1({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_sales::@ws_ext_sales_price : DECIMAL
      duck.projection @item_3::@i_item_id : VARCHAR
      tuples.return
    }
    %2 = dbq.scan  {pushdown = ["i_color = Utf8('bisque') OR i_color = Utf8('royal') OR i_color = Utf8('light')"], table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_color => @__correlated_sq_3::@i_color({type = VARCHAR}), i_item_id => @__correlated_sq_3::@i_item_id({type = VARCHAR})}
    %30 = dbq.fence %29, %2 computes : [@t17::@c0({type = VARCHAR}),@t17::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: ws : VARCHAR
      duck.projection item.i_item_id : VARCHAR
      duck.projection sum(web_sales.ws_ext_sales_price) AS total_sales : DECIMAL
      duck.aggregate @t20::@c1 : VARCHAR
      duck.aggregate sum(@t20::@c0) : DECIMAL
      duck.join leftsemi LeftSemi Join: item.i_item_id = __correlated_sq_3.i_item_id : VARCHAR
      tuples.return
    }
    %31 = dbq.fence %25, %30 computes : [@out::@i_item_id({type = VARCHAR}),@out::@total_sales({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: total_sales ASC NULLS LAST, tmp1.i_item_id ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection tmp1.i_item_id : VARCHAR
      duck.projection sum(tmp1.total_sales) AS total_sales : DECIMAL
      duck.aggregate tmp1.i_item_id : VARCHAR
      duck.aggregate sum(tmp1.total_sales) : DECIMAL
      duck.subqueryalias SubqueryAlias: tmp1 : VARCHAR
      duck.union Union : VARCHAR
      tuples.return
    }
    dbq.result %31 [@out::@i_item_id,@out::@total_sales] => ["i_item_id", "total_sales"] {result_id = 0 : i32, workers = 8}
    return
  }
}
