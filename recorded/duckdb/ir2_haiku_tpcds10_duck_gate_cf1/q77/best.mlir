module {
  dbq.table @catalog_returns {columns = {cr_call_center_sk = INTEGER, cr_net_loss = DECIMAL(7,2), cr_return_amount = DECIMAL(7,2), cr_returned_date_sk = INTEGER}}
  dbq.table @catalog_sales {columns = {cs_call_center_sk = INTEGER, cs_ext_sales_price = DECIMAL(7,2), cs_net_profit = DECIMAL(7,2), cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @store {columns = {s_store_sk = INTEGER}}
  dbq.table @store_returns {columns = {sr_net_loss = DECIMAL(7,2), sr_return_amt = DECIMAL(7,2), sr_returned_date_sk = INTEGER, sr_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_ext_sales_price = DECIMAL(7,2), ss_net_profit = DECIMAL(7,2), ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  dbq.table @web_page {columns = {wp_web_page_sk = INTEGER}}
  dbq.table @web_returns {columns = {wr_net_loss = DECIMAL(7,2), wr_return_amt = DECIMAL(7,2), wr_returned_date_sk = INTEGER, wr_web_page_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = DECIMAL(7,2), ws_net_profit = DECIMAL(7,2), ws_sold_date_sk = INTEGER, ws_web_page_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL(7,2)}), ss_net_profit => @store_sales::@ss_net_profit({type = DECIMAL(7,2)}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 2875432.0 : f64, table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_net_loss => @store_returns::@sr_net_loss({type = DECIMAL(7,2)}), sr_return_amt => @store_returns::@sr_return_amt({type = DECIMAL(7,2)}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk({type = INTEGER}), sr_store_sk => @store_returns::@sr_store_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_2::@d_date({type = DATE}), d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_sk => @store_2::@s_store_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_call_center_sk => @catalog_sales::@cs_call_center_sk({type = INTEGER}), cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL(7,2)}), cs_net_profit => @catalog_sales::@cs_net_profit({type = DECIMAL(7,2)}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %7 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_3::@d_date({type = DATE}), d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER})}
    %8 = dbq.scan  {rows = 1439749.0 : f64, table_identifier = "catalog_returns", total_rows = 1439749.0 : f64} strategy = full columns: {cr_call_center_sk => @catalog_returns::@cr_call_center_sk({type = INTEGER}), cr_net_loss => @catalog_returns::@cr_net_loss({type = DECIMAL(7,2)}), cr_return_amount => @catalog_returns::@cr_return_amount({type = DECIMAL(7,2)}), cr_returned_date_sk => @catalog_returns::@cr_returned_date_sk({type = INTEGER})}
    %9 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_4::@d_date({type = DATE}), d_date_sk => @date_dim_4::@d_date_sk({type = INTEGER})}
    %10 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL(7,2)}), ws_net_profit => @web_sales::@ws_net_profit({type = DECIMAL(7,2)}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER}), ws_web_page_sk => @web_sales::@ws_web_page_sk({type = INTEGER})}
    %11 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_5::@d_date({type = DATE}), d_date_sk => @date_dim_5::@d_date_sk({type = INTEGER})}
    %12 = dbq.scan  {rows = 200.0 : f64, table_identifier = "web_page", total_rows = 200.0 : f64} strategy = full columns: {wp_web_page_sk => @web_page::@wp_web_page_sk({type = INTEGER})}
    %13 = dbq.scan  {rows = 719217.0 : f64, table_identifier = "web_returns", total_rows = 719217.0 : f64} strategy = full columns: {wr_net_loss => @web_returns::@wr_net_loss({type = DECIMAL(7,2)}), wr_return_amt => @web_returns::@wr_return_amt({type = DECIMAL(7,2)}), wr_returned_date_sk => @web_returns::@wr_returned_date_sk({type = INTEGER}), wr_web_page_sk => @web_returns::@wr_web_page_sk({type = INTEGER})}
    %14 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_6::@d_date({type = DATE}), d_date_sk => @date_dim_6::@d_date_sk({type = INTEGER})}
    %15 = dbq.scan  {rows = 200.0 : f64, table_identifier = "web_page", total_rows = 200.0 : f64} strategy = full columns: {wp_web_page_sk => @web_page_2::@wp_web_page_sk({type = INTEGER})}
    %16 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %17 = dbq.fence %16, %2 computes : [@t10::@c0({type = INTEGER}),@t10::@c1({type = DECIMAL(38,2)}),@t10::@c2({type = DECIMAL(38,2)}),@t11::@c0({type = INTEGER}),@t12::@c0({type = DECIMAL(38,2)}),@t12::@c1({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection s_store_sk : INTEGER
      duck.projection sales : DECIMAL(38,2)
      duck.projection profit : DECIMAL(38,2)
      duck.aggregate @store::@s_store_sk : INTEGER
      duck.aggregate sum(@store_sales::@ss_ext_sales_price) : DECIMAL(38,2)
      duck.aggregate sum(@store_sales::@ss_net_profit) : DECIMAL(38,2)
      duck.filter (@store_sales::@ss_sold_date_sk = @date_dim::@d_date_sk) : BOOLEAN
      duck.filter (CAST(@date_dim::@d_date AS TIMESTAMP) BETWEEN CAST(CAST('2001-08-29' AS DATE) AS TIMESTAMP) AND ('2001-08-29'::DATE + '30 days'::INTERVAL)) : BOOLEAN
      duck.filter (@store_sales::@ss_store_sk = @store::@s_store_sk) : BOOLEAN
      tuples.return
    }
    %18 = dbq.fence %3, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %19 = dbq.fence %18, %5 computes : [@t20::@c0({type = INTEGER}),@t20::@c1({type = DECIMAL(38,2)}),@t20::@c2({type = DECIMAL(38,2)}),@t21::@c0({type = INTEGER}),@t22::@c0({type = DECIMAL(38,2)}),@t22::@c1({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection s_store_sk : INTEGER
      duck.projection returns : DECIMAL(38,2)
      duck.projection profit_loss : DECIMAL(38,2)
      duck.aggregate @store_2::@s_store_sk : INTEGER
      duck.aggregate sum(@store_returns::@sr_return_amt) : DECIMAL(38,2)
      duck.aggregate sum(@store_returns::@sr_net_loss) : DECIMAL(38,2)
      duck.filter (@store_returns::@sr_returned_date_sk = @date_dim_2::@d_date_sk) : BOOLEAN
      duck.filter (CAST(@date_dim_2::@d_date AS TIMESTAMP) BETWEEN CAST(CAST('2001-08-29' AS DATE) AS TIMESTAMP) AND ('2001-08-29'::DATE + '30 days'::INTERVAL)) : BOOLEAN
      duck.filter (@store_returns::@sr_store_sk = @store_2::@s_store_sk) : BOOLEAN
      tuples.return
    }
    %20 = dbq.fence %6, %7 computes : [@t35::@c0({type = INTEGER}),@t35::@c1({type = DECIMAL(38,2)}),@t35::@c2({type = DECIMAL(38,2)}),@t36::@c0({type = INTEGER}),@t37::@c0({type = DECIMAL(38,2)}),@t37::@c1({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection cs_call_center_sk : INTEGER
      duck.projection sales : DECIMAL(38,2)
      duck.projection profit : DECIMAL(38,2)
      duck.aggregate @catalog_sales::@cs_call_center_sk : INTEGER
      duck.aggregate sum(@catalog_sales::@cs_ext_sales_price) : DECIMAL(38,2)
      duck.aggregate sum(@catalog_sales::@cs_net_profit) : DECIMAL(38,2)
      duck.filter (@catalog_sales::@cs_sold_date_sk = @date_dim_3::@d_date_sk) : BOOLEAN
      duck.filter (CAST(@date_dim_3::@d_date AS TIMESTAMP) BETWEEN CAST(CAST('2001-08-29' AS DATE) AS TIMESTAMP) AND ('2001-08-29'::DATE + '30 days'::INTERVAL)) : BOOLEAN
      tuples.return
    }
    %21 = dbq.fence %8, %9 computes : [@t44::@c0({type = INTEGER}),@t44::@c1({type = DECIMAL(38,2)}),@t44::@c2({type = DECIMAL(38,2)}),@t45::@c0({type = INTEGER}),@t46::@c0({type = DECIMAL(38,2)}),@t46::@c1({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection cr_call_center_sk : INTEGER
      duck.projection returns : DECIMAL(38,2)
      duck.projection profit_loss : DECIMAL(38,2)
      duck.aggregate @catalog_returns::@cr_call_center_sk : INTEGER
      duck.aggregate sum(@catalog_returns::@cr_return_amount) : DECIMAL(38,2)
      duck.aggregate sum(@catalog_returns::@cr_net_loss) : DECIMAL(38,2)
      duck.filter (@catalog_returns::@cr_returned_date_sk = @date_dim_4::@d_date_sk) : BOOLEAN
      duck.filter (CAST(@date_dim_4::@d_date AS TIMESTAMP) BETWEEN CAST(CAST('2001-08-29' AS DATE) AS TIMESTAMP) AND ('2001-08-29'::DATE + '30 days'::INTERVAL)) : BOOLEAN
      tuples.return
    }
    %22 = dbq.fence %10, %11 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %23 = dbq.fence %22, %12 computes : [@t60::@c0({type = INTEGER}),@t60::@c1({type = DECIMAL(38,2)}),@t60::@c2({type = DECIMAL(38,2)}),@t61::@c0({type = INTEGER}),@t62::@c0({type = DECIMAL(38,2)}),@t62::@c1({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection wp_web_page_sk : INTEGER
      duck.projection sales : DECIMAL(38,2)
      duck.projection profit : DECIMAL(38,2)
      duck.aggregate @web_page::@wp_web_page_sk : INTEGER
      duck.aggregate sum(@web_sales::@ws_ext_sales_price) : DECIMAL(38,2)
      duck.aggregate sum(@web_sales::@ws_net_profit) : DECIMAL(38,2)
      duck.filter (@web_sales::@ws_sold_date_sk = @date_dim_5::@d_date_sk) : BOOLEAN
      duck.filter (CAST(@date_dim_5::@d_date AS TIMESTAMP) BETWEEN CAST(CAST('2001-08-29' AS DATE) AS TIMESTAMP) AND ('2001-08-29'::DATE + '30 days'::INTERVAL)) : BOOLEAN
      duck.filter (@web_sales::@ws_web_page_sk = @web_page::@wp_web_page_sk) : BOOLEAN
      tuples.return
    }
    %24 = dbq.fence %13, %14 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %25 = dbq.fence %24, %15 computes : [@t70::@c0({type = INTEGER}),@t70::@c1({type = DECIMAL(38,2)}),@t70::@c2({type = DECIMAL(38,2)}),@t71::@c0({type = INTEGER}),@t72::@c0({type = DECIMAL(38,2)}),@t72::@c1({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection wp_web_page_sk : INTEGER
      duck.projection returns : DECIMAL(38,2)
      duck.projection profit_loss : DECIMAL(38,2)
      duck.aggregate @web_page_2::@wp_web_page_sk : INTEGER
      duck.aggregate sum(@web_returns::@wr_return_amt) : DECIMAL(38,2)
      duck.aggregate sum(@web_returns::@wr_net_loss) : DECIMAL(38,2)
      duck.filter (@web_returns::@wr_returned_date_sk = @date_dim_6::@d_date_sk) : BOOLEAN
      duck.filter (CAST(@date_dim_6::@d_date AS TIMESTAMP) BETWEEN CAST(CAST('2001-08-29' AS DATE) AS TIMESTAMP) AND ('2001-08-29'::DATE + '30 days'::INTERVAL)) : BOOLEAN
      duck.filter (@web_returns::@wr_web_page_sk = @web_page_2::@wp_web_page_sk) : BOOLEAN
      tuples.return
    }
    %26 = dbq.fence %25 computes : [@t83::@c0({type = VARCHAR}),@t83::@c1({type = INTEGER}),@t83::@c2({type = DECIMAL(38,2)}),@t83::@c3({type = DECIMAL(38,2)}),@t83::@c4({type = DECIMAL(38,2)}),@t84::@c0({type = VARCHAR}),@t84::@c1({type = INTEGER}),@t85::@c0({type = DECIMAL(38,2)}),@t85::@c1({type = DECIMAL(38,2)}),@t85::@c2({type = DECIMAL(38,2)}),@t6::@c0({type = VARCHAR}),@t6::@c1({type = INTEGER}),@t6::@c2({type = DECIMAL(38,2)}),@t6::@c3({type = DECIMAL(38,2)}),@t6::@c4({type = DECIMAL(38,2)}),@t27::@c0({type = VARCHAR}),@t27::@c1({type = INTEGER}),@t27::@c2({type = DECIMAL(38,2)}),@t27::@c3({type = DECIMAL(38,2)}),@t27::@c4({type = DECIMAL(38,2)}),@t16::@c0({type = INTEGER}),@t16::@c1({type = DECIMAL(38,2)}),@t16::@c2({type = DECIMAL(38,2)}),@t26::@c0({type = INTEGER}),@t26::@c1({type = DECIMAL(38,2)}),@t26::@c2({type = DECIMAL(38,2)}),@t51::@c0({type = VARCHAR}),@t51::@c1({type = INTEGER}),@t51::@c2({type = DECIMAL(38,2)}),@t51::@c3({type = DECIMAL(38,2)}),@t51::@c4({type = DECIMAL(38,2)}),@t41::@c0({type = INTEGER}),@t41::@c1({type = DECIMAL(38,2)}),@t41::@c2({type = DECIMAL(38,2)}),@t50::@c0({type = INTEGER}),@t50::@c1({type = DECIMAL(38,2)}),@t50::@c2({type = DECIMAL(38,2)}),@t77::@c0({type = VARCHAR}),@t77::@c1({type = INTEGER}),@t77::@c2({type = DECIMAL(38,2)}),@t77::@c3({type = DECIMAL(38,2)}),@t77::@c4({type = DECIMAL(38,2)}),@t66::@c0({type = INTEGER}),@t66::@c1({type = DECIMAL(38,2)}),@t66::@c2({type = DECIMAL(38,2)}),@t76::@c0({type = INTEGER}),@t76::@c1({type = DECIMAL(38,2)}),@t76::@c2({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection channel : VARCHAR
      duck.projection id : INTEGER
      duck.projection sales : DECIMAL(38,2)
      duck.projection returns : DECIMAL(38,2)
      duck.projection profit : DECIMAL(38,2)
      duck.aggregate channel : VARCHAR
      duck.aggregate id : INTEGER
      duck.aggregate sum(sales) : DECIMAL(38,2)
      duck.aggregate sum(returns) : DECIMAL(38,2)
      duck.aggregate sum(profit) : DECIMAL(38,2)
      duck.projection 'store channel' : VARCHAR
      duck.projection id : INTEGER
      duck.projection sales : DECIMAL(38,2)
      duck.projection COALESCE(returns, CAST(0 AS DECIMAL(38,2))) : DECIMAL(38,2)
      duck.projection (profit - COALESCE(profit_loss, CAST(0 AS DECIMAL(38,2)))) : DECIMAL(38,2)
      duck.comparison_join left (s_store_sk = s_store_sk) : BOOLEAN
      duck.projection 'catalog channel' : VARCHAR
      duck.projection id : INTEGER
      duck.projection sales : DECIMAL(38,2)
      duck.projection returns : DECIMAL(38,2)
      duck.projection (profit - profit_loss) : DECIMAL(38,2)
      duck.projection 'web channel' : VARCHAR
      duck.projection id : INTEGER
      duck.projection sales : DECIMAL(38,2)
      duck.projection COALESCE(returns, CAST(0 AS DECIMAL(38,2))) : DECIMAL(38,2)
      duck.projection (profit - COALESCE(profit_loss, CAST(0 AS DECIMAL(38,2)))) : DECIMAL(38,2)
      duck.comparison_join left (wp_web_page_sk = wp_web_page_sk) : BOOLEAN
      tuples.return
    }
    %27 = dbq.fence %23, %26 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %28 = dbq.fence %21, %27 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %29 = dbq.fence %20, %28 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %30 = dbq.fence %19, %29 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %31 = dbq.fence %17, %30 computes : [@out::@s_store_sk({type = INTEGER}),@out::@sales({type = DECIMAL(38,2)}),@out::@profit({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    dbq.result %31 [@out::@s_store_sk,@out::@sales,@out::@profit] => ["s_store_sk", "sales", "profit"] {result_id = 0 : i32, workers = 8}
    return
  }
}
