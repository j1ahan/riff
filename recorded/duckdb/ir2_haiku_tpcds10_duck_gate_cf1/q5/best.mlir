module {
  dbq.table @catalog_page {columns = {cp_catalog_page_id = VARCHAR, cp_catalog_page_sk = INTEGER}}
  dbq.table @catalog_returns {columns = {cr_catalog_page_sk = INTEGER, cr_net_loss = DECIMAL(7,2), cr_return_amount = DECIMAL(7,2), cr_returned_date_sk = INTEGER}}
  dbq.table @catalog_sales {columns = {cs_catalog_page_sk = INTEGER, cs_ext_sales_price = DECIMAL(7,2), cs_net_profit = DECIMAL(7,2), cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @store {columns = {s_store_id = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_returns {columns = {sr_net_loss = DECIMAL(7,2), sr_return_amt = DECIMAL(7,2), sr_returned_date_sk = INTEGER, sr_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_ext_sales_price = DECIMAL(7,2), ss_net_profit = DECIMAL(7,2), ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  dbq.table @web_returns {columns = {wr_item_sk = INTEGER, wr_net_loss = DECIMAL(7,2), wr_order_number = INTEGER, wr_return_amt = DECIMAL(7,2), wr_returned_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = DECIMAL(7,2), ws_item_sk = INTEGER, ws_net_profit = DECIMAL(7,2), ws_order_number = INTEGER, ws_sold_date_sk = INTEGER, ws_web_site_sk = INTEGER}}
  dbq.table @web_site {columns = {web_site_id = VARCHAR, web_site_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL(7,2)}), ss_net_profit => @store_sales::@ss_net_profit({type = DECIMAL(7,2)}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 2875432.0 : f64, table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_net_loss => @store_returns::@sr_net_loss({type = DECIMAL(7,2)}), sr_return_amt => @store_returns::@sr_return_amt({type = DECIMAL(7,2)}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk({type = INTEGER}), sr_store_sk => @store_returns::@sr_store_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_id => @store::@s_store_id({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_catalog_page_sk => @catalog_sales::@cs_catalog_page_sk({type = INTEGER}), cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL(7,2)}), cs_net_profit => @catalog_sales::@cs_net_profit({type = DECIMAL(7,2)}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 1439749.0 : f64, table_identifier = "catalog_returns", total_rows = 1439749.0 : f64} strategy = full columns: {cr_catalog_page_sk => @catalog_returns::@cr_catalog_page_sk({type = INTEGER}), cr_net_loss => @catalog_returns::@cr_net_loss({type = DECIMAL(7,2)}), cr_return_amount => @catalog_returns::@cr_return_amount({type = DECIMAL(7,2)}), cr_returned_date_sk => @catalog_returns::@cr_returned_date_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_2::@d_date({type = DATE}), d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER})}
    %7 = dbq.scan  {rows = 12000.0 : f64, table_identifier = "catalog_page", total_rows = 12000.0 : f64} strategy = full columns: {cp_catalog_page_id => @catalog_page::@cp_catalog_page_id({type = VARCHAR}), cp_catalog_page_sk => @catalog_page::@cp_catalog_page_sk({type = INTEGER})}
    %8 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL(7,2)}), ws_net_profit => @web_sales::@ws_net_profit({type = DECIMAL(7,2)}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER}), ws_web_site_sk => @web_sales::@ws_web_site_sk({type = INTEGER})}
    %9 = dbq.scan  {rows = 719217.0 : f64, table_identifier = "web_returns", total_rows = 719217.0 : f64} strategy = full columns: {wr_item_sk => @web_returns::@wr_item_sk({type = INTEGER}), wr_net_loss => @web_returns::@wr_net_loss({type = DECIMAL(7,2)}), wr_order_number => @web_returns::@wr_order_number({type = INTEGER}), wr_return_amt => @web_returns::@wr_return_amt({type = DECIMAL(7,2)}), wr_returned_date_sk => @web_returns::@wr_returned_date_sk({type = INTEGER})}
    %10 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_item_sk => @web_sales_2::@ws_item_sk({type = INTEGER}), ws_order_number => @web_sales_2::@ws_order_number({type = INTEGER}), ws_web_site_sk => @web_sales_2::@ws_web_site_sk({type = INTEGER})}
    %11 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_3::@d_date({type = DATE}), d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER})}
    %12 = dbq.scan  {rows = 42.0 : f64, table_identifier = "web_site", total_rows = 42.0 : f64} strategy = full columns: {web_site_id => @web_site::@web_site_id({type = VARCHAR}), web_site_sk => @web_site::@web_site_sk({type = INTEGER})}
    %13 = dbq.fence %0, %1 computes : [@t4::@c0({type = INTEGER}),@t4::@c1({type = INTEGER}),@t4::@c2({type = DECIMAL(7,2)}),@t4::@c3({type = DECIMAL(7,2)}),@t4::@c4({type = DECIMAL(7,2)}),@t4::@c5({type = DECIMAL(7,2)}),@t6::@c0({type = INTEGER}),@t6::@c1({type = INTEGER}),@t6::@c2({type = DECIMAL(7,2)}),@t6::@c3({type = DECIMAL(7,2)}),@t6::@c4({type = DECIMAL(7,2)}),@t6::@c5({type = DECIMAL(7,2)}),@t13::@c0({type = INTEGER}),@t13::@c1({type = INTEGER}),@t13::@c2({type = DECIMAL(7,2)}),@t13::@c3({type = DECIMAL(7,2)}),@t13::@c4({type = DECIMAL(7,2)}),@t13::@c5({type = DECIMAL(7,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales::@ss_store_sk : INTEGER
      duck.projection @store_sales::@ss_sold_date_sk : INTEGER
      duck.projection @store_sales::@ss_ext_sales_price : DECIMAL(7,2)
      duck.projection @store_sales::@ss_net_profit : DECIMAL(7,2)
      duck.projection CAST(0 AS DECIMAL(7,2)) : DECIMAL(7,2)
      duck.projection CAST(0 AS DECIMAL(7,2)) : DECIMAL(7,2)
      duck.projection @store_returns::@sr_store_sk : INTEGER
      duck.projection @store_returns::@sr_returned_date_sk : INTEGER
      duck.projection CAST(0 AS DECIMAL(7,2)) : DECIMAL(7,2)
      duck.projection CAST(0 AS DECIMAL(7,2)) : DECIMAL(7,2)
      duck.projection @store_returns::@sr_return_amt : DECIMAL(7,2)
      duck.projection @store_returns::@sr_net_loss : DECIMAL(7,2)
      tuples.return
    }
    %14 = dbq.fence %13, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %15 = dbq.fence %14, %3 computes : [@t21::@c0({type = VARCHAR}),@t21::@c1({type = DECIMAL(38,2)}),@t21::@c2({type = DECIMAL(38,2)}),@t21::@c3({type = DECIMAL(38,2)}),@t21::@c4({type = DECIMAL(38,2)}),@t22::@c0({type = VARCHAR}),@t23::@c0({type = DECIMAL(38,2)}),@t23::@c1({type = DECIMAL(38,2)}),@t23::@c2({type = DECIMAL(38,2)}),@t23::@c3({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection s_store_id : VARCHAR
      duck.projection sales : DECIMAL(38,2)
      duck.projection profit : DECIMAL(38,2)
      duck.projection returns : DECIMAL(38,2)
      duck.projection profit_loss : DECIMAL(38,2)
      duck.aggregate @store::@s_store_id : VARCHAR
      duck.aggregate sum(@t4::@c2) : DECIMAL(38,2)
      duck.aggregate sum(@t4::@c3) : DECIMAL(38,2)
      duck.aggregate sum(@t4::@c4) : DECIMAL(38,2)
      duck.aggregate sum(@t4::@c5) : DECIMAL(38,2)
      duck.filter (@t4::@c1 = @date_dim::@d_date_sk) : BOOLEAN
      duck.filter (CAST(@date_dim::@d_date AS TIMESTAMP) BETWEEN CAST(CAST('2000-08-19' AS DATE) AS TIMESTAMP) AND ('2000-08-19'::DATE + '14 days'::INTERVAL)) : BOOLEAN
      duck.filter (@t4::@c0 = @store::@s_store_sk) : BOOLEAN
      tuples.return
    }
    %16 = dbq.fence %4, %5 computes : [@t34::@c0({type = INTEGER}),@t34::@c1({type = INTEGER}),@t34::@c2({type = DECIMAL(7,2)}),@t34::@c3({type = DECIMAL(7,2)}),@t34::@c4({type = DECIMAL(7,2)}),@t34::@c5({type = DECIMAL(7,2)}),@t36::@c0({type = INTEGER}),@t36::@c1({type = INTEGER}),@t36::@c2({type = DECIMAL(7,2)}),@t36::@c3({type = DECIMAL(7,2)}),@t36::@c4({type = DECIMAL(7,2)}),@t36::@c5({type = DECIMAL(7,2)}),@t43::@c0({type = INTEGER}),@t43::@c1({type = INTEGER}),@t43::@c2({type = DECIMAL(7,2)}),@t43::@c3({type = DECIMAL(7,2)}),@t43::@c4({type = DECIMAL(7,2)}),@t43::@c5({type = DECIMAL(7,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_sales::@cs_catalog_page_sk : INTEGER
      duck.projection @catalog_sales::@cs_sold_date_sk : INTEGER
      duck.projection @catalog_sales::@cs_ext_sales_price : DECIMAL(7,2)
      duck.projection @catalog_sales::@cs_net_profit : DECIMAL(7,2)
      duck.projection CAST(0 AS DECIMAL(7,2)) : DECIMAL(7,2)
      duck.projection CAST(0 AS DECIMAL(7,2)) : DECIMAL(7,2)
      duck.projection @catalog_returns::@cr_catalog_page_sk : INTEGER
      duck.projection @catalog_returns::@cr_returned_date_sk : INTEGER
      duck.projection CAST(0 AS DECIMAL(7,2)) : DECIMAL(7,2)
      duck.projection CAST(0 AS DECIMAL(7,2)) : DECIMAL(7,2)
      duck.projection @catalog_returns::@cr_return_amount : DECIMAL(7,2)
      duck.projection @catalog_returns::@cr_net_loss : DECIMAL(7,2)
      tuples.return
    }
    %17 = dbq.fence %16, %6 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %18 = dbq.fence %17, %7 computes : [@t51::@c0({type = VARCHAR}),@t51::@c1({type = DECIMAL(38,2)}),@t51::@c2({type = DECIMAL(38,2)}),@t51::@c3({type = DECIMAL(38,2)}),@t51::@c4({type = DECIMAL(38,2)}),@t52::@c0({type = VARCHAR}),@t53::@c0({type = DECIMAL(38,2)}),@t53::@c1({type = DECIMAL(38,2)}),@t53::@c2({type = DECIMAL(38,2)}),@t53::@c3({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection cp_catalog_page_id : VARCHAR
      duck.projection sales : DECIMAL(38,2)
      duck.projection profit : DECIMAL(38,2)
      duck.projection returns : DECIMAL(38,2)
      duck.projection profit_loss : DECIMAL(38,2)
      duck.aggregate @catalog_page::@cp_catalog_page_id : VARCHAR
      duck.aggregate sum(@t34::@c2) : DECIMAL(38,2)
      duck.aggregate sum(@t34::@c3) : DECIMAL(38,2)
      duck.aggregate sum(@t34::@c4) : DECIMAL(38,2)
      duck.aggregate sum(@t34::@c5) : DECIMAL(38,2)
      duck.filter (@t34::@c1 = @date_dim_2::@d_date_sk) : BOOLEAN
      duck.filter (CAST(@date_dim_2::@d_date AS TIMESTAMP) BETWEEN CAST(CAST('2000-08-19' AS DATE) AS TIMESTAMP) AND ('2000-08-19'::DATE + '14 days'::INTERVAL)) : BOOLEAN
      duck.filter (@t34::@c0 = @catalog_page::@cp_catalog_page_sk) : BOOLEAN
      tuples.return
    }
    %19 = dbq.fence %8 computes : [@t66::@c0({type = INTEGER}),@t66::@c1({type = INTEGER}),@t66::@c2({type = DECIMAL(7,2)}),@t66::@c3({type = DECIMAL(7,2)}),@t66::@c4({type = DECIMAL(7,2)}),@t66::@c5({type = DECIMAL(7,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_sales::@ws_web_site_sk : INTEGER
      duck.projection @web_sales::@ws_sold_date_sk : INTEGER
      duck.projection @web_sales::@ws_ext_sales_price : DECIMAL(7,2)
      duck.projection @web_sales::@ws_net_profit : DECIMAL(7,2)
      duck.projection CAST(0 AS DECIMAL(7,2)) : DECIMAL(7,2)
      duck.projection CAST(0 AS DECIMAL(7,2)) : DECIMAL(7,2)
      tuples.return
    }
    %20 = dbq.fence %9, %10 computes : [@t74::@c0({type = INTEGER}),@t74::@c1({type = INTEGER}),@t74::@c2({type = DECIMAL(7,2)}),@t74::@c3({type = DECIMAL(7,2)}),@t74::@c4({type = DECIMAL(7,2)}),@t74::@c5({type = DECIMAL(7,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_sales_2::@ws_web_site_sk : INTEGER
      duck.projection @web_returns::@wr_returned_date_sk : INTEGER
      duck.projection CAST(0 AS DECIMAL(7,2)) : DECIMAL(7,2)
      duck.projection CAST(0 AS DECIMAL(7,2)) : DECIMAL(7,2)
      duck.projection @web_returns::@wr_return_amt : DECIMAL(7,2)
      duck.projection @web_returns::@wr_net_loss : DECIMAL(7,2)
      duck.comparison_join left (@web_returns::@wr_item_sk = @web_sales_2::@ws_item_sk) : BOOLEAN
      duck.comparison_join left (@web_returns::@wr_order_number = @web_sales_2::@ws_order_number) : BOOLEAN
      tuples.return
    }
    %21 = dbq.fence %19, %20 computes : [@t64::@c0({type = INTEGER}),@t64::@c1({type = INTEGER}),@t64::@c2({type = DECIMAL(7,2)}),@t64::@c3({type = DECIMAL(7,2)}),@t64::@c4({type = DECIMAL(7,2)}),@t64::@c5({type = DECIMAL(7,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %22 = dbq.fence %21, %11 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %23 = dbq.fence %22, %12 computes : [@t82::@c0({type = VARCHAR}),@t82::@c1({type = DECIMAL(38,2)}),@t82::@c2({type = DECIMAL(38,2)}),@t82::@c3({type = DECIMAL(38,2)}),@t82::@c4({type = DECIMAL(38,2)}),@t83::@c0({type = VARCHAR}),@t84::@c0({type = DECIMAL(38,2)}),@t84::@c1({type = DECIMAL(38,2)}),@t84::@c2({type = DECIMAL(38,2)}),@t84::@c3({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection web_site_id : VARCHAR
      duck.projection sales : DECIMAL(38,2)
      duck.projection profit : DECIMAL(38,2)
      duck.projection returns : DECIMAL(38,2)
      duck.projection profit_loss : DECIMAL(38,2)
      duck.aggregate @web_site::@web_site_id : VARCHAR
      duck.aggregate sum(@t64::@c2) : DECIMAL(38,2)
      duck.aggregate sum(@t64::@c3) : DECIMAL(38,2)
      duck.aggregate sum(@t64::@c4) : DECIMAL(38,2)
      duck.aggregate sum(@t64::@c5) : DECIMAL(38,2)
      duck.filter (@t64::@c1 = @date_dim_3::@d_date_sk) : BOOLEAN
      duck.filter (CAST(@date_dim_3::@d_date AS TIMESTAMP) BETWEEN CAST(CAST('2000-08-19' AS DATE) AS TIMESTAMP) AND ('2000-08-19'::DATE + '14 days'::INTERVAL)) : BOOLEAN
      duck.filter (@t64::@c0 = @web_site::@web_site_sk) : BOOLEAN
      tuples.return
    }
    %24 = dbq.fence %23 computes : [@t95::@c0({type = VARCHAR}),@t95::@c1({type = VARCHAR}),@t95::@c2({type = DECIMAL(38,2)}),@t95::@c3({type = DECIMAL(38,2)}),@t95::@c4({type = DECIMAL(38,2)}),@t96::@c0({type = VARCHAR}),@t96::@c1({type = VARCHAR}),@t97::@c0({type = DECIMAL(38,2)}),@t97::@c1({type = DECIMAL(38,2)}),@t97::@c2({type = DECIMAL(38,2)}),@t3::@c0({type = VARCHAR}),@t3::@c1({type = VARCHAR}),@t3::@c2({type = DECIMAL(38,2)}),@t3::@c3({type = DECIMAL(38,2)}),@t3::@c4({type = DECIMAL(38,2)}),@t28::@c0({type = VARCHAR}),@t28::@c1({type = VARCHAR}),@t28::@c2({type = DECIMAL(38,2)}),@t28::@c3({type = DECIMAL(38,2)}),@t28::@c4({type = DECIMAL(38,2)}),@t27::@c0({type = VARCHAR}),@t27::@c1({type = DECIMAL(38,2)}),@t27::@c2({type = DECIMAL(38,2)}),@t27::@c3({type = DECIMAL(38,2)}),@t27::@c4({type = DECIMAL(38,2)}),@t58::@c0({type = VARCHAR}),@t58::@c1({type = VARCHAR}),@t58::@c2({type = DECIMAL(38,2)}),@t58::@c3({type = DECIMAL(38,2)}),@t58::@c4({type = DECIMAL(38,2)}),@t57::@c0({type = VARCHAR}),@t57::@c1({type = DECIMAL(38,2)}),@t57::@c2({type = DECIMAL(38,2)}),@t57::@c3({type = DECIMAL(38,2)}),@t57::@c4({type = DECIMAL(38,2)}),@t89::@c0({type = VARCHAR}),@t89::@c1({type = VARCHAR}),@t89::@c2({type = DECIMAL(38,2)}),@t89::@c3({type = DECIMAL(38,2)}),@t89::@c4({type = DECIMAL(38,2)}),@t88::@c0({type = VARCHAR}),@t88::@c1({type = DECIMAL(38,2)}),@t88::@c2({type = DECIMAL(38,2)}),@t88::@c3({type = DECIMAL(38,2)}),@t88::@c4({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection channel : VARCHAR
      duck.projection id : VARCHAR
      duck.projection sales : DECIMAL(38,2)
      duck.projection returns : DECIMAL(38,2)
      duck.projection profit : DECIMAL(38,2)
      duck.aggregate channel : VARCHAR
      duck.aggregate id : VARCHAR
      duck.aggregate sum(sales) : DECIMAL(38,2)
      duck.aggregate sum(returns) : DECIMAL(38,2)
      duck.aggregate sum(profit) : DECIMAL(38,2)
      duck.projection 'store channel' : VARCHAR
      duck.projection ('store' || s_store_id) : VARCHAR
      duck.projection sales : DECIMAL(38,2)
      duck.projection returns : DECIMAL(38,2)
      duck.projection (profit - profit_loss) : DECIMAL(38,2)
      duck.projection 'catalog channel' : VARCHAR
      duck.projection ('catalog_page' || cp_catalog_page_id) : VARCHAR
      duck.projection sales : DECIMAL(38,2)
      duck.projection returns : DECIMAL(38,2)
      duck.projection (profit - profit_loss) : DECIMAL(38,2)
      duck.projection 'web channel' : VARCHAR
      duck.projection ('web_site' || web_site_id) : VARCHAR
      duck.projection sales : DECIMAL(38,2)
      duck.projection returns : DECIMAL(38,2)
      duck.projection (profit - profit_loss) : DECIMAL(38,2)
      tuples.return
    }
    %25 = dbq.fence %18, %24 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %26 = dbq.fence %15, %25 computes : [@out::@s_store_id({type = VARCHAR}),@out::@sales({type = DECIMAL(38,2)}),@out::@profit({type = DECIMAL(38,2)}),@out::@returns({type = DECIMAL(38,2)}),@out::@profit_loss({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    dbq.result %26 [@out::@s_store_id,@out::@sales,@out::@profit,@out::@returns,@out::@profit_loss] => ["s_store_id", "sales", "profit", "returns", "profit_loss"] {result_id = 0 : i32, workers = 8}
    return
  }
}
