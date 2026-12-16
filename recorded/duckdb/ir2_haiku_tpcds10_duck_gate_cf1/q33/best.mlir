module {
  dbq.table @catalog_sales {columns = {cs_bill_addr_sk = INTEGER, cs_ext_sales_price = DECIMAL(7,2), cs_item_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @customer_address {columns = {ca_address_sk = INTEGER, ca_gmt_offset = DECIMAL(5,2)}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_category = VARCHAR, i_item_sk = INTEGER, i_manufact_id = INTEGER}}
  dbq.table @store_sales {columns = {ss_addr_sk = INTEGER, ss_ext_sales_price = DECIMAL(7,2), ss_item_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_bill_addr_sk = INTEGER, ws_ext_sales_price = DECIMAL(7,2), ws_item_sk = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_addr_sk => @store_sales::@ss_addr_sk({type = INTEGER}), ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL(7,2)}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %2 = dbq.scan  {rows = 41667.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address::@ca_address_sk({type = INTEGER}), ca_gmt_offset => @customer_address::@ca_gmt_offset({type = DECIMAL(5,2)})}
    %3 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manufact_id => @item::@i_manufact_id({type = INTEGER})}
    %4 = dbq.scan  {rows = 9273.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_category => @item_2::@i_category({type = VARCHAR}), i_manufact_id => @item_2::@i_manufact_id({type = INTEGER})}
    %5 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_bill_addr_sk => @catalog_sales::@cs_bill_addr_sk({type = INTEGER}), cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL(7,2)}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_moy => @date_dim_2::@d_moy({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %7 = dbq.scan  {rows = 41667.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address_2::@ca_address_sk({type = INTEGER}), ca_gmt_offset => @customer_address_2::@ca_gmt_offset({type = DECIMAL(5,2)})}
    %8 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_sk => @item_3::@i_item_sk({type = INTEGER}), i_manufact_id => @item_3::@i_manufact_id({type = INTEGER})}
    %9 = dbq.scan  {rows = 9273.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_category => @item_4::@i_category({type = VARCHAR}), i_manufact_id => @item_4::@i_manufact_id({type = INTEGER})}
    %10 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_bill_addr_sk => @web_sales::@ws_bill_addr_sk({type = INTEGER}), ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL(7,2)}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %11 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER}), d_moy => @date_dim_3::@d_moy({type = INTEGER}), d_year => @date_dim_3::@d_year({type = INTEGER})}
    %12 = dbq.scan  {rows = 41667.0 : f64, table_identifier = "customer_address", total_rows = 250000.0 : f64} strategy = full columns: {ca_address_sk => @customer_address_3::@ca_address_sk({type = INTEGER}), ca_gmt_offset => @customer_address_3::@ca_gmt_offset({type = DECIMAL(5,2)})}
    %13 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_sk => @item_5::@i_item_sk({type = INTEGER}), i_manufact_id => @item_5::@i_manufact_id({type = INTEGER})}
    %14 = dbq.scan  {rows = 9273.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_category => @item_6::@i_category({type = VARCHAR}), i_manufact_id => @item_6::@i_manufact_id({type = INTEGER})}
    %15 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %16 = dbq.fence %15, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %17 = dbq.fence %16, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %18 = dbq.fence %4 computes : [@t15::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @item_2::@i_manufact_id : INTEGER
      duck.filter (@item_2::@i_category IN (CAST('Jewelry' AS VARCHAR))) : BOOLEAN
      tuples.return
    }
    %19 = dbq.fence %17, %18 computes : [@t8::@c0({type = INTEGER}),@t8::@c1({type = DECIMAL(38,2)}),@t9::@c0({type = INTEGER}),@t10::@c0({type = DECIMAL(38,2)}),@t21::@c0({type = BOOLEAN})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection i_manufact_id : INTEGER
      duck.projection total_sales : DECIMAL(38,2)
      duck.aggregate @item::@i_manufact_id : INTEGER
      duck.aggregate sum(@store_sales::@ss_ext_sales_price) : DECIMAL(38,2)
      duck.filter SUBQUERY : BOOLEAN
      duck.filter (@store_sales::@ss_item_sk = @item::@i_item_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_sold_date_sk = @date_dim::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim::@d_year = CAST(2000 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim::@d_moy = CAST(6 AS INTEGER)) : BOOLEAN
      duck.filter (@store_sales::@ss_addr_sk = @customer_address::@ca_address_sk) : BOOLEAN
      duck.filter (CAST(@customer_address::@ca_gmt_offset AS DECIMAL(12,2)) = CAST(-6 AS DECIMAL(12,2))) : BOOLEAN
      duck.comparison_join mark (@item::@i_manufact_id = @t15::@c0) : BOOLEAN
      tuples.return
    }
    %20 = dbq.fence %5, %6 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %21 = dbq.fence %20, %7 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %22 = dbq.fence %21, %8 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %23 = dbq.fence %9 computes : [@t40::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @item_4::@i_manufact_id : INTEGER
      duck.filter (@item_4::@i_category IN (CAST('Jewelry' AS VARCHAR))) : BOOLEAN
      tuples.return
    }
    %24 = dbq.fence %22, %23 computes : [@t33::@c0({type = INTEGER}),@t33::@c1({type = DECIMAL(38,2)}),@t34::@c0({type = INTEGER}),@t35::@c0({type = DECIMAL(38,2)}),@t46::@c0({type = BOOLEAN})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection i_manufact_id : INTEGER
      duck.projection total_sales : DECIMAL(38,2)
      duck.aggregate @item_3::@i_manufact_id : INTEGER
      duck.aggregate sum(@catalog_sales::@cs_ext_sales_price) : DECIMAL(38,2)
      duck.filter SUBQUERY : BOOLEAN
      duck.filter (@catalog_sales::@cs_item_sk = @item_3::@i_item_sk) : BOOLEAN
      duck.filter (@catalog_sales::@cs_sold_date_sk = @date_dim_2::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_2::@d_year = CAST(2000 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_2::@d_moy = CAST(6 AS INTEGER)) : BOOLEAN
      duck.filter (@catalog_sales::@cs_bill_addr_sk = @customer_address_2::@ca_address_sk) : BOOLEAN
      duck.filter (CAST(@customer_address_2::@ca_gmt_offset AS DECIMAL(12,2)) = CAST(-6 AS DECIMAL(12,2))) : BOOLEAN
      duck.comparison_join mark (@item_3::@i_manufact_id = @t40::@c0) : BOOLEAN
      tuples.return
    }
    %25 = dbq.fence %10, %11 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %26 = dbq.fence %25, %12 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %27 = dbq.fence %26, %13 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %28 = dbq.fence %14 computes : [@t65::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @item_6::@i_manufact_id : INTEGER
      duck.filter (@item_6::@i_category IN (CAST('Jewelry' AS VARCHAR))) : BOOLEAN
      tuples.return
    }
    %29 = dbq.fence %27, %28 computes : [@t58::@c0({type = INTEGER}),@t58::@c1({type = DECIMAL(38,2)}),@t59::@c0({type = INTEGER}),@t60::@c0({type = DECIMAL(38,2)}),@t71::@c0({type = BOOLEAN})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection i_manufact_id : INTEGER
      duck.projection total_sales : DECIMAL(38,2)
      duck.aggregate @item_5::@i_manufact_id : INTEGER
      duck.aggregate sum(@web_sales::@ws_ext_sales_price) : DECIMAL(38,2)
      duck.filter SUBQUERY : BOOLEAN
      duck.filter (@web_sales::@ws_item_sk = @item_5::@i_item_sk) : BOOLEAN
      duck.filter (@web_sales::@ws_sold_date_sk = @date_dim_3::@d_date_sk) : BOOLEAN
      duck.filter (@date_dim_3::@d_year = CAST(2000 AS INTEGER)) : BOOLEAN
      duck.filter (@date_dim_3::@d_moy = CAST(6 AS INTEGER)) : BOOLEAN
      duck.filter (@web_sales::@ws_bill_addr_sk = @customer_address_3::@ca_address_sk) : BOOLEAN
      duck.filter (CAST(@customer_address_3::@ca_gmt_offset AS DECIMAL(12,2)) = CAST(-6 AS DECIMAL(12,2))) : BOOLEAN
      duck.comparison_join mark (@item_5::@i_manufact_id = @t65::@c0) : BOOLEAN
      tuples.return
    }
    %30 = dbq.fence %29 computes : [@t79::@c0({type = INTEGER}),@t79::@c1({type = DECIMAL(38,2)}),@t80::@c0({type = INTEGER}),@t81::@c0({type = DECIMAL(38,2)}),@t3::@c0({type = INTEGER}),@t3::@c1({type = DECIMAL(38,2)}),@t23::@c0({type = INTEGER}),@t23::@c1({type = DECIMAL(38,2)}),@t22::@c0({type = INTEGER}),@t22::@c1({type = DECIMAL(38,2)}),@t48::@c0({type = INTEGER}),@t48::@c1({type = DECIMAL(38,2)}),@t47::@c0({type = INTEGER}),@t47::@c1({type = DECIMAL(38,2)}),@t73::@c0({type = INTEGER}),@t73::@c1({type = DECIMAL(38,2)}),@t72::@c0({type = INTEGER}),@t72::@c1({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection i_manufact_id : INTEGER
      duck.projection total_sales : DECIMAL(38,2)
      duck.aggregate i_manufact_id : INTEGER
      duck.aggregate sum(total_sales) : DECIMAL(38,2)
      duck.projection i_manufact_id : INTEGER
      duck.projection total_sales : DECIMAL(38,2)
      duck.projection i_manufact_id : INTEGER
      duck.projection total_sales : DECIMAL(38,2)
      duck.projection i_manufact_id : INTEGER
      duck.projection total_sales : DECIMAL(38,2)
      tuples.return
    }
    %31 = dbq.fence %24, %30 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %32 = dbq.fence %19, %31 computes : [@out::@i_manufact_id({type = INTEGER}),@out::@total_sales({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    dbq.result %32 [@out::@i_manufact_id,@out::@total_sales] => ["i_manufact_id", "total_sales"] {result_id = 0 : i32, workers = 8}
    return
  }
}
