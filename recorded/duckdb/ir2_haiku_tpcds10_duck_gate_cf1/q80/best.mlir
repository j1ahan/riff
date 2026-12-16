module {
  dbq.table @catalog_page {columns = {cp_catalog_page_id = VARCHAR, cp_catalog_page_sk = INTEGER}}
  dbq.table @catalog_returns {columns = {cr_item_sk = INTEGER, cr_net_loss = DECIMAL(7,2), cr_order_number = INTEGER, cr_return_amount = DECIMAL(7,2)}}
  dbq.table @catalog_sales {columns = {cs_catalog_page_sk = INTEGER, cs_ext_sales_price = DECIMAL(7,2), cs_item_sk = INTEGER, cs_net_profit = DECIMAL(7,2), cs_order_number = INTEGER, cs_promo_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @item {columns = {i_current_price = DECIMAL(7,2), i_item_sk = INTEGER}}
  dbq.table @promotion {columns = {p_channel_tv = VARCHAR, p_promo_sk = INTEGER}}
  dbq.table @store {columns = {s_store_id = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_returns {columns = {sr_item_sk = INTEGER, sr_net_loss = DECIMAL(7,2), sr_return_amt = DECIMAL(7,2), sr_ticket_number = INTEGER}}
  dbq.table @store_sales {columns = {ss_ext_sales_price = DECIMAL(7,2), ss_item_sk = INTEGER, ss_net_profit = DECIMAL(7,2), ss_promo_sk = INTEGER, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER, ss_ticket_number = INTEGER}}
  dbq.table @web_returns {columns = {wr_item_sk = INTEGER, wr_net_loss = DECIMAL(7,2), wr_order_number = INTEGER, wr_return_amt = DECIMAL(7,2)}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = DECIMAL(7,2), ws_item_sk = INTEGER, ws_net_profit = DECIMAL(7,2), ws_order_number = INTEGER, ws_promo_sk = INTEGER, ws_sold_date_sk = INTEGER, ws_web_site_sk = INTEGER}}
  dbq.table @web_site {columns = {web_site_id = VARCHAR, web_site_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL(7,2)}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_net_profit => @store_sales::@ss_net_profit({type = DECIMAL(7,2)}), ss_promo_sk => @store_sales::@ss_promo_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %1 = dbq.scan  {rows = 2875432.0 : f64, table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_item_sk => @store_returns::@sr_item_sk({type = INTEGER}), sr_net_loss => @store_returns::@sr_net_loss({type = DECIMAL(7,2)}), sr_return_amt => @store_returns::@sr_return_amt({type = DECIMAL(7,2)}), sr_ticket_number => @store_returns::@sr_ticket_number({type = INTEGER})}
    %2 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_id => @store::@s_store_id({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_current_price => @item::@i_current_price({type = DECIMAL(7,2)}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 100.0 : f64, table_identifier = "promotion", total_rows = 500.0 : f64} strategy = full columns: {p_channel_tv => @promotion::@p_channel_tv({type = VARCHAR}), p_promo_sk => @promotion::@p_promo_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_catalog_page_sk => @catalog_sales::@cs_catalog_page_sk({type = INTEGER}), cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL(7,2)}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_net_profit => @catalog_sales::@cs_net_profit({type = DECIMAL(7,2)}), cs_order_number => @catalog_sales::@cs_order_number({type = INTEGER}), cs_promo_sk => @catalog_sales::@cs_promo_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %7 = dbq.scan  {rows = 1439749.0 : f64, table_identifier = "catalog_returns", total_rows = 1439749.0 : f64} strategy = full columns: {cr_item_sk => @catalog_returns::@cr_item_sk({type = INTEGER}), cr_net_loss => @catalog_returns::@cr_net_loss({type = DECIMAL(7,2)}), cr_order_number => @catalog_returns::@cr_order_number({type = INTEGER}), cr_return_amount => @catalog_returns::@cr_return_amount({type = DECIMAL(7,2)})}
    %8 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_2::@d_date({type = DATE}), d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER})}
    %9 = dbq.scan  {rows = 12000.0 : f64, table_identifier = "catalog_page", total_rows = 12000.0 : f64} strategy = full columns: {cp_catalog_page_id => @catalog_page::@cp_catalog_page_id({type = VARCHAR}), cp_catalog_page_sk => @catalog_page::@cp_catalog_page_sk({type = INTEGER})}
    %10 = dbq.scan  {rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_current_price => @item_2::@i_current_price({type = DECIMAL(7,2)}), i_item_sk => @item_2::@i_item_sk({type = INTEGER})}
    %11 = dbq.scan  {rows = 100.0 : f64, table_identifier = "promotion", total_rows = 500.0 : f64} strategy = full columns: {p_channel_tv => @promotion_2::@p_channel_tv({type = VARCHAR}), p_promo_sk => @promotion_2::@p_promo_sk({type = INTEGER})}
    %12 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL(7,2)}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_net_profit => @web_sales::@ws_net_profit({type = DECIMAL(7,2)}), ws_order_number => @web_sales::@ws_order_number({type = INTEGER}), ws_promo_sk => @web_sales::@ws_promo_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER}), ws_web_site_sk => @web_sales::@ws_web_site_sk({type = INTEGER})}
    %13 = dbq.scan  {rows = 719217.0 : f64, table_identifier = "web_returns", total_rows = 719217.0 : f64} strategy = full columns: {wr_item_sk => @web_returns::@wr_item_sk({type = INTEGER}), wr_net_loss => @web_returns::@wr_net_loss({type = DECIMAL(7,2)}), wr_order_number => @web_returns::@wr_order_number({type = INTEGER}), wr_return_amt => @web_returns::@wr_return_amt({type = DECIMAL(7,2)})}
    %14 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_3::@d_date({type = DATE}), d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER})}
    %15 = dbq.scan  {rows = 42.0 : f64, table_identifier = "web_site", total_rows = 42.0 : f64} strategy = full columns: {web_site_id => @web_site::@web_site_id({type = VARCHAR}), web_site_sk => @web_site::@web_site_sk({type = INTEGER})}
    %16 = dbq.scan  {rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_current_price => @item_3::@i_current_price({type = DECIMAL(7,2)}), i_item_sk => @item_3::@i_item_sk({type = INTEGER})}
    %17 = dbq.scan  {rows = 100.0 : f64, table_identifier = "promotion", total_rows = 500.0 : f64} strategy = full columns: {p_channel_tv => @promotion_3::@p_channel_tv({type = VARCHAR}), p_promo_sk => @promotion_3::@p_promo_sk({type = INTEGER})}
    %18 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join left (@store_sales::@ss_item_sk = @store_returns::@sr_item_sk) : BOOLEAN
      duck.comparison_join left (@store_sales::@ss_ticket_number = @store_returns::@sr_ticket_number) : BOOLEAN
      tuples.return
    }
    %19 = dbq.fence %18, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %20 = dbq.fence %19, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %21 = dbq.fence %20, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %22 = dbq.fence %21, %5 computes : [@t10::@c0({type = VARCHAR}),@t10::@c1({type = DECIMAL(38,2)}),@t10::@c2({type = DECIMAL(38,2)}),@t10::@c3({type = DECIMAL(38,2)}),@t11::@c0({type = VARCHAR}),@t12::@c0({type = DECIMAL(38,2)}),@t12::@c1({type = DECIMAL(38,2)}),@t12::@c2({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection store_id : VARCHAR
      duck.projection sales : DECIMAL(38,2)
      duck.projection returns : DECIMAL(38,2)
      duck.projection profit : DECIMAL(38,2)
      duck.aggregate @store::@s_store_id : VARCHAR
      duck.aggregate sum(@store_sales::@ss_ext_sales_price) : DECIMAL(38,2)
      duck.aggregate sum(COALESCE(CAST(@store_returns::@sr_return_amt AS DECIMAL(12,2)), CAST(0 AS DECIMAL(12,2)))) : DECIMAL(38,2)
      duck.aggregate sum((CAST(@store_sales::@ss_net_profit AS DECIMAL(13,2)) - COALESCE(CAST(@store_returns::@sr_net_loss AS DECIMAL(12,2)), CAST(0 AS DECIMAL(12,2))))) : DECIMAL(38,2)
      duck.filter (@store_sales::@ss_sold_date_sk = @date_dim::@d_date_sk) : BOOLEAN
      duck.filter (CAST(@date_dim::@d_date AS TIMESTAMP) BETWEEN CAST(CAST('2000-08-22' AS DATE) AS TIMESTAMP) AND ('2000-08-22'::DATE + '30 days'::INTERVAL)) : BOOLEAN
      duck.filter (@store_sales::@ss_store_sk = @store::@s_store_sk) : BOOLEAN
      duck.filter (@store_sales::@ss_item_sk = @item::@i_item_sk) : BOOLEAN
      duck.filter (CAST(@item::@i_current_price AS DECIMAL(12,2)) > CAST(50 AS DECIMAL(12,2))) : BOOLEAN
      duck.filter (@store_sales::@ss_promo_sk = @promotion::@p_promo_sk) : BOOLEAN
      duck.filter (@promotion::@p_channel_tv = CAST('N' AS VARCHAR)) : BOOLEAN
      tuples.return
    }
    %23 = dbq.fence %6, %7 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join left (@catalog_sales::@cs_item_sk = @catalog_returns::@cr_item_sk) : BOOLEAN
      duck.comparison_join left (@catalog_sales::@cs_order_number = @catalog_returns::@cr_order_number) : BOOLEAN
      tuples.return
    }
    %24 = dbq.fence %23, %8 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %25 = dbq.fence %24, %9 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %26 = dbq.fence %25, %10 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %27 = dbq.fence %26, %11 computes : [@t29::@c0({type = VARCHAR}),@t29::@c1({type = DECIMAL(38,2)}),@t29::@c2({type = DECIMAL(38,2)}),@t29::@c3({type = DECIMAL(38,2)}),@t30::@c0({type = VARCHAR}),@t31::@c0({type = DECIMAL(38,2)}),@t31::@c1({type = DECIMAL(38,2)}),@t31::@c2({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection catalog_page_id : VARCHAR
      duck.projection sales : DECIMAL(38,2)
      duck.projection returns : DECIMAL(38,2)
      duck.projection profit : DECIMAL(38,2)
      duck.aggregate @catalog_page::@cp_catalog_page_id : VARCHAR
      duck.aggregate sum(@catalog_sales::@cs_ext_sales_price) : DECIMAL(38,2)
      duck.aggregate sum(COALESCE(CAST(@catalog_returns::@cr_return_amount AS DECIMAL(12,2)), CAST(0 AS DECIMAL(12,2)))) : DECIMAL(38,2)
      duck.aggregate sum((CAST(@catalog_sales::@cs_net_profit AS DECIMAL(13,2)) - COALESCE(CAST(@catalog_returns::@cr_net_loss AS DECIMAL(12,2)), CAST(0 AS DECIMAL(12,2))))) : DECIMAL(38,2)
      duck.filter (@catalog_sales::@cs_sold_date_sk = @date_dim_2::@d_date_sk) : BOOLEAN
      duck.filter (CAST(@date_dim_2::@d_date AS TIMESTAMP) BETWEEN CAST(CAST('2000-08-22' AS DATE) AS TIMESTAMP) AND ('2000-08-22'::DATE + '30 days'::INTERVAL)) : BOOLEAN
      duck.filter (@catalog_sales::@cs_catalog_page_sk = @catalog_page::@cp_catalog_page_sk) : BOOLEAN
      duck.filter (@catalog_sales::@cs_item_sk = @item_2::@i_item_sk) : BOOLEAN
      duck.filter (CAST(@item_2::@i_current_price AS DECIMAL(12,2)) > CAST(50 AS DECIMAL(12,2))) : BOOLEAN
      duck.filter (@catalog_sales::@cs_promo_sk = @promotion_2::@p_promo_sk) : BOOLEAN
      duck.filter (@promotion_2::@p_channel_tv = CAST('N' AS VARCHAR)) : BOOLEAN
      tuples.return
    }
    %28 = dbq.fence %12, %13 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join left (@web_sales::@ws_item_sk = @web_returns::@wr_item_sk) : BOOLEAN
      duck.comparison_join left (@web_sales::@ws_order_number = @web_returns::@wr_order_number) : BOOLEAN
      tuples.return
    }
    %29 = dbq.fence %28, %14 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %30 = dbq.fence %29, %15 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %31 = dbq.fence %30, %16 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %32 = dbq.fence %31, %17 computes : [@t48::@c0({type = VARCHAR}),@t48::@c1({type = DECIMAL(38,2)}),@t48::@c2({type = DECIMAL(38,2)}),@t48::@c3({type = DECIMAL(38,2)}),@t49::@c0({type = VARCHAR}),@t50::@c0({type = DECIMAL(38,2)}),@t50::@c1({type = DECIMAL(38,2)}),@t50::@c2({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection web_site_id : VARCHAR
      duck.projection sales : DECIMAL(38,2)
      duck.projection returns : DECIMAL(38,2)
      duck.projection profit : DECIMAL(38,2)
      duck.aggregate @web_site::@web_site_id : VARCHAR
      duck.aggregate sum(@web_sales::@ws_ext_sales_price) : DECIMAL(38,2)
      duck.aggregate sum(COALESCE(CAST(@web_returns::@wr_return_amt AS DECIMAL(12,2)), CAST(0 AS DECIMAL(12,2)))) : DECIMAL(38,2)
      duck.aggregate sum((CAST(@web_sales::@ws_net_profit AS DECIMAL(13,2)) - COALESCE(CAST(@web_returns::@wr_net_loss AS DECIMAL(12,2)), CAST(0 AS DECIMAL(12,2))))) : DECIMAL(38,2)
      duck.filter (@web_sales::@ws_sold_date_sk = @date_dim_3::@d_date_sk) : BOOLEAN
      duck.filter (CAST(@date_dim_3::@d_date AS TIMESTAMP) BETWEEN CAST(CAST('2000-08-22' AS DATE) AS TIMESTAMP) AND ('2000-08-22'::DATE + '30 days'::INTERVAL)) : BOOLEAN
      duck.filter (@web_sales::@ws_web_site_sk = @web_site::@web_site_sk) : BOOLEAN
      duck.filter (@web_sales::@ws_item_sk = @item_3::@i_item_sk) : BOOLEAN
      duck.filter (CAST(@item_3::@i_current_price AS DECIMAL(12,2)) > CAST(50 AS DECIMAL(12,2))) : BOOLEAN
      duck.filter (@web_sales::@ws_promo_sk = @promotion_3::@p_promo_sk) : BOOLEAN
      duck.filter (@promotion_3::@p_channel_tv = CAST('N' AS VARCHAR)) : BOOLEAN
      tuples.return
    }
    %33 = dbq.fence %32 computes : [@t61::@c0({type = VARCHAR}),@t61::@c1({type = VARCHAR}),@t61::@c2({type = DECIMAL(38,2)}),@t61::@c3({type = DECIMAL(38,2)}),@t61::@c4({type = DECIMAL(38,2)}),@t62::@c0({type = VARCHAR}),@t62::@c1({type = VARCHAR}),@t63::@c0({type = DECIMAL(38,2)}),@t63::@c1({type = DECIMAL(38,2)}),@t63::@c2({type = DECIMAL(38,2)}),@t3::@c0({type = VARCHAR}),@t3::@c1({type = VARCHAR}),@t3::@c2({type = DECIMAL(38,2)}),@t3::@c3({type = DECIMAL(38,2)}),@t3::@c4({type = DECIMAL(38,2)}),@t17::@c0({type = VARCHAR}),@t17::@c1({type = VARCHAR}),@t17::@c2({type = DECIMAL(38,2)}),@t17::@c3({type = DECIMAL(38,2)}),@t17::@c4({type = DECIMAL(38,2)}),@t16::@c0({type = VARCHAR}),@t16::@c1({type = DECIMAL(38,2)}),@t16::@c2({type = DECIMAL(38,2)}),@t16::@c3({type = DECIMAL(38,2)}),@t36::@c0({type = VARCHAR}),@t36::@c1({type = VARCHAR}),@t36::@c2({type = DECIMAL(38,2)}),@t36::@c3({type = DECIMAL(38,2)}),@t36::@c4({type = DECIMAL(38,2)}),@t35::@c0({type = VARCHAR}),@t35::@c1({type = DECIMAL(38,2)}),@t35::@c2({type = DECIMAL(38,2)}),@t35::@c3({type = DECIMAL(38,2)}),@t55::@c0({type = VARCHAR}),@t55::@c1({type = VARCHAR}),@t55::@c2({type = DECIMAL(38,2)}),@t55::@c3({type = DECIMAL(38,2)}),@t55::@c4({type = DECIMAL(38,2)}),@t54::@c0({type = VARCHAR}),@t54::@c1({type = DECIMAL(38,2)}),@t54::@c2({type = DECIMAL(38,2)}),@t54::@c3({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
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
      duck.projection ('store' || store_id) : VARCHAR
      duck.projection sales : DECIMAL(38,2)
      duck.projection returns : DECIMAL(38,2)
      duck.projection profit : DECIMAL(38,2)
      duck.projection 'catalog channel' : VARCHAR
      duck.projection ('catalog_page' || catalog_page_id) : VARCHAR
      duck.projection sales : DECIMAL(38,2)
      duck.projection returns : DECIMAL(38,2)
      duck.projection profit : DECIMAL(38,2)
      duck.projection 'web channel' : VARCHAR
      duck.projection ('web_site' || web_site_id) : VARCHAR
      duck.projection sales : DECIMAL(38,2)
      duck.projection returns : DECIMAL(38,2)
      duck.projection profit : DECIMAL(38,2)
      tuples.return
    }
    %34 = dbq.fence %27, %33 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %35 = dbq.fence %22, %34 computes : [@out::@store_id({type = VARCHAR}),@out::@sales({type = DECIMAL(38,2)}),@out::@returns({type = DECIMAL(38,2)}),@out::@profit({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    dbq.result %35 [@out::@store_id,@out::@sales,@out::@returns,@out::@profit] => ["store_id", "sales", "returns", "profit"] {result_id = 0 : i32, workers = 8}
    return
  }
}
