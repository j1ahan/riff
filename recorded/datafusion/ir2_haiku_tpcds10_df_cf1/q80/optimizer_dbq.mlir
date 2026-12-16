module {
  dbq.table @catalog_page {columns = {cp_catalog_page_id = VARCHAR, cp_catalog_page_sk = INTEGER}}
  dbq.table @catalog_returns {columns = {cr_item_sk = INTEGER, cr_net_loss = DECIMAL, cr_order_number = INTEGER, cr_return_amount = DECIMAL}}
  dbq.table @catalog_sales {columns = {cs_catalog_page_sk = INTEGER, cs_ext_sales_price = DECIMAL, cs_item_sk = INTEGER, cs_net_profit = DECIMAL, cs_order_number = INTEGER, cs_promo_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @item {columns = {i_current_price = DECIMAL, i_item_sk = INTEGER}}
  dbq.table @promotion {columns = {p_channel_tv = VARCHAR, p_promo_sk = INTEGER}}
  dbq.table @store {columns = {s_store_id = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_returns {columns = {sr_item_sk = INTEGER, sr_net_loss = DECIMAL, sr_return_amt = DECIMAL, sr_ticket_number = INTEGER}}
  dbq.table @store_sales {columns = {ss_ext_sales_price = DECIMAL, ss_item_sk = INTEGER, ss_net_profit = DECIMAL, ss_promo_sk = INTEGER, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER, ss_ticket_number = INTEGER}}
  dbq.table @web_returns {columns = {wr_item_sk = INTEGER, wr_net_loss = DECIMAL, wr_order_number = INTEGER, wr_return_amt = DECIMAL}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = DECIMAL, ws_item_sk = INTEGER, ws_net_profit = DECIMAL, ws_order_number = INTEGER, ws_promo_sk = INTEGER, ws_sold_date_sk = INTEGER, ws_web_site_sk = INTEGER}}
  dbq.table @web_site {columns = {web_site_id = VARCHAR, web_site_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 12000.0 : f64, table_identifier = "catalog_page", total_rows = 12000.0 : f64} strategy = full columns: {cp_catalog_page_id => @catalog_page::@cp_catalog_page_id({type = VARCHAR}), cp_catalog_page_sk => @catalog_page::@cp_catalog_page_sk({type = INTEGER})}
    %1 = dbq.scan  {table_identifier = "catalog_returns", total_rows = 1439749.0 : f64} strategy = full columns: {cr_item_sk => @catalog_returns::@cr_item_sk({type = INTEGER}), cr_net_loss => @catalog_returns::@cr_net_loss({type = DECIMAL}), cr_order_number => @catalog_returns::@cr_order_number({type = INTEGER}), cr_return_amount => @catalog_returns::@cr_return_amount({type = DECIMAL})}
    %2 = dbq.scan  {table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_catalog_page_sk => @catalog_sales::@cs_catalog_page_sk({type = INTEGER}), cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_net_profit => @catalog_sales::@cs_net_profit({type = DECIMAL}), cs_order_number => @catalog_sales::@cs_order_number({type = INTEGER}), cs_promo_sk => @catalog_sales::@cs_promo_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(d_date >= Date32('2000-08-22')) AND (d_date <= Date32('2000-09-21'))"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["(d_date >= Date32('2000-08-22')) AND (d_date <= Date32('2000-09-21'))"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_2::@d_date({type = DATE}), d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(d_date >= Date32('2000-08-22')) AND (d_date <= Date32('2000-09-21'))"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_3::@d_date({type = DATE}), d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["i_current_price > Decimal128(Some(5000),7,2)"], rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_current_price => @item::@i_current_price({type = DECIMAL}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["i_current_price > Decimal128(Some(5000),7,2)"], rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_current_price => @item_2::@i_current_price({type = DECIMAL}), i_item_sk => @item_2::@i_item_sk({type = INTEGER})}
    %8 = dbq.scan  {pushdown = ["i_current_price > Decimal128(Some(5000),7,2)"], rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_current_price => @item_3::@i_current_price({type = DECIMAL}), i_item_sk => @item_3::@i_item_sk({type = INTEGER})}
    %9 = dbq.scan  {pushdown = ["p_channel_tv = Utf8('N')"], rows = 100.0 : f64, table_identifier = "promotion", total_rows = 500.0 : f64} strategy = full columns: {p_channel_tv => @promotion::@p_channel_tv({type = VARCHAR}), p_promo_sk => @promotion::@p_promo_sk({type = INTEGER})}
    %10 = dbq.scan  {pushdown = ["p_channel_tv = Utf8('N')"], rows = 100.0 : f64, table_identifier = "promotion", total_rows = 500.0 : f64} strategy = full columns: {p_channel_tv => @promotion_2::@p_channel_tv({type = VARCHAR}), p_promo_sk => @promotion_2::@p_promo_sk({type = INTEGER})}
    %11 = dbq.scan  {pushdown = ["p_channel_tv = Utf8('N')"], rows = 100.0 : f64, table_identifier = "promotion", total_rows = 500.0 : f64} strategy = full columns: {p_channel_tv => @promotion_3::@p_channel_tv({type = VARCHAR}), p_promo_sk => @promotion_3::@p_promo_sk({type = INTEGER})}
    %12 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_id => @store::@s_store_id({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %13 = dbq.scan  {table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_item_sk => @store_returns::@sr_item_sk({type = INTEGER}), sr_net_loss => @store_returns::@sr_net_loss({type = DECIMAL}), sr_return_amt => @store_returns::@sr_return_amt({type = DECIMAL}), sr_ticket_number => @store_returns::@sr_ticket_number({type = INTEGER})}
    %14 = dbq.scan  {table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_net_profit => @store_sales::@ss_net_profit({type = DECIMAL}), ss_promo_sk => @store_sales::@ss_promo_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %15 = dbq.scan  {table_identifier = "web_returns", total_rows = 719217.0 : f64} strategy = full columns: {wr_item_sk => @web_returns::@wr_item_sk({type = INTEGER}), wr_net_loss => @web_returns::@wr_net_loss({type = DECIMAL}), wr_order_number => @web_returns::@wr_order_number({type = INTEGER}), wr_return_amt => @web_returns::@wr_return_amt({type = DECIMAL})}
    %16 = dbq.scan  {table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_net_profit => @web_sales::@ws_net_profit({type = DECIMAL}), ws_order_number => @web_sales::@ws_order_number({type = INTEGER}), ws_promo_sk => @web_sales::@ws_promo_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER}), ws_web_site_sk => @web_sales::@ws_web_site_sk({type = INTEGER})}
    %17 = dbq.scan  {rows = 42.0 : f64, table_identifier = "web_site", total_rows = 42.0 : f64} strategy = full columns: {web_site_id => @web_site::@web_site_id({type = VARCHAR}), web_site_sk => @web_site::@web_site_sk({type = INTEGER})}
    %18 = dbq.fence %14, %13 computes : [@t22::@c0({type = INTEGER}),@t22::@c1({type = INTEGER}),@t22::@c2({type = INTEGER}),@t22::@c3({type = INTEGER}),@t22::@c4({type = INTEGER}),@t22::@c5({type = DECIMAL}),@t22::@c6({type = DECIMAL}),@t22::@c7({type = INTEGER}),@t22::@c8({type = INTEGER}),@t22::@c9({type = DECIMAL}),@t22::@c10({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join left Left Join: store_sales.ss_item_sk = store_returns.sr_item_sk, store_sales.ss_ticket_number = store_returns.sr_ticket_number : VARCHAR
      tuples.return
    } attributes {rows = 34506371.0 : f64}
    %19 = dbq.join inner %3, %18  on [@date_dim::@d_date_sk] = [@t22::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 34506371.0 : f64}
    %20 = dbq.join inner %12, %19  on [@store::@s_store_sk] = [@t22::@c2] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 34506371.0 : f64}
    %21 = dbq.join inner %6, %20  on [@item::@i_item_sk] = [@t22::@c1] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 6901274.0 : f64}
    %22 = dbq.join inner %9, %21  on [@promotion::@p_promo_sk] = [@t22::@c3] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1380254.0 : f64}
    %23 = dbq.fence %22 computes : [@t20::@c0({type = VARCHAR}),@t20::@c1({type = VARCHAR}),@t20::@c2({type = DECIMAL}),@t20::@c3({type = DECIMAL}),@t20::@c4({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection Utf8('store channel') AS channel : VARCHAR
      duck.projection Utf8('store') || ssr.store_id AS id : VARCHAR
      duck.projection ssr.sales : DECIMAL
      duck.projection ssr.returns : DECIMAL
      duck.projection ssr.profit : DECIMAL
      duck.subqueryalias SubqueryAlias: ssr : VARCHAR
      duck.projection store.s_store_id AS store_id : VARCHAR
      duck.projection sum(store_sales.ss_ext_sales_price) AS sales : DECIMAL
      duck.projection sum(coalesce(store_returns.sr_return_amt,Int64(0))) AS returns : DECIMAL
      duck.projection sum(store_sales.ss_net_profit - coalesce(store_returns.sr_net_loss,Int64(0))) AS profit : DECIMAL
      duck.aggregate @store::@s_store_id : VARCHAR
      duck.aggregate sum(@t22::@c5) : DECIMAL
      duck.aggregate sum(coalesce(CAST(@t22::@c9 AS Decimal128(22, 2)), Decimal128(Some(0),22,2))) AS sum(coalesce(store_returns.sr_return_amt,Int64(0))) : DECIMAL
      duck.aggregate sum(@t22::@c6 - coalesce(CAST(@t22::@c10 AS Decimal128(22, 2)), Decimal128(Some(0),22,2))) AS sum(store_sales.ss_net_profit - coalesce(store_returns.sr_net_loss,Int64(0))) : DECIMAL
      duck.projection @t22::@c5 : DECIMAL
      duck.projection @t22::@c6 : DECIMAL
      duck.projection @t22::@c9 : DECIMAL
      duck.projection @t22::@c10 : DECIMAL
      duck.projection @store::@s_store_id : VARCHAR
      tuples.return
    }
    %24 = dbq.fence %2, %1 computes : [@t19::@c0({type = INTEGER}),@t19::@c1({type = INTEGER}),@t19::@c2({type = INTEGER}),@t19::@c3({type = INTEGER}),@t19::@c4({type = INTEGER}),@t19::@c5({type = DECIMAL}),@t19::@c6({type = DECIMAL}),@t19::@c7({type = INTEGER}),@t19::@c8({type = INTEGER}),@t19::@c9({type = DECIMAL}),@t19::@c10({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join left Left Join: catalog_sales.cs_item_sk = catalog_returns.cr_item_sk, catalog_sales.cs_order_number = catalog_returns.cr_order_number : VARCHAR
      tuples.return
    } attributes {rows = 14401261.0 : f64}
    %25 = dbq.join inner %4, %24  on [@date_dim_2::@d_date_sk] = [@t19::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 14401261.0 : f64}
    %26 = dbq.join inner %0, %25  on [@catalog_page::@cp_catalog_page_sk] = [@t19::@c1] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 14401261.0 : f64}
    %27 = dbq.join inner %7, %26  on [@item_2::@i_item_sk] = [@t19::@c2] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2880252.0 : f64}
    %28 = dbq.join inner %10, %27  on [@promotion_2::@p_promo_sk] = [@t19::@c3] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 576050.0 : f64}
    %29 = dbq.fence %28 computes : [@t18::@c0({type = VARCHAR}),@t18::@c1({type = VARCHAR}),@t18::@c2({type = DECIMAL}),@t18::@c3({type = DECIMAL}),@t18::@c4({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection Utf8('catalog channel') AS channel : VARCHAR
      duck.projection Utf8('catalog_page') || csr.catalog_page_id AS id : VARCHAR
      duck.projection csr.sales : DECIMAL
      duck.projection csr.returns : DECIMAL
      duck.projection csr.profit : DECIMAL
      duck.subqueryalias SubqueryAlias: csr : VARCHAR
      duck.projection catalog_page.cp_catalog_page_id AS catalog_page_id : VARCHAR
      duck.projection sum(catalog_sales.cs_ext_sales_price) AS sales : DECIMAL
      duck.projection sum(coalesce(catalog_returns.cr_return_amount,Int64(0))) AS returns : DECIMAL
      duck.projection sum(catalog_sales.cs_net_profit - coalesce(catalog_returns.cr_net_loss,Int64(0))) AS profit : DECIMAL
      duck.aggregate @catalog_page::@cp_catalog_page_id : VARCHAR
      duck.aggregate sum(@t19::@c5) : DECIMAL
      duck.aggregate sum(coalesce(CAST(@t19::@c9 AS Decimal128(22, 2)), Decimal128(Some(0),22,2))) AS sum(coalesce(catalog_returns.cr_return_amount,Int64(0))) : DECIMAL
      duck.aggregate sum(@t19::@c6 - coalesce(CAST(@t19::@c10 AS Decimal128(22, 2)), Decimal128(Some(0),22,2))) AS sum(catalog_sales.cs_net_profit - coalesce(catalog_returns.cr_net_loss,Int64(0))) : DECIMAL
      duck.projection @t19::@c5 : DECIMAL
      duck.projection @t19::@c6 : DECIMAL
      duck.projection @t19::@c9 : DECIMAL
      duck.projection @t19::@c10 : DECIMAL
      duck.projection @catalog_page::@cp_catalog_page_id : VARCHAR
      tuples.return
    }
    %30 = dbq.fence %23, %29 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %31 = dbq.fence %16, %15 computes : [@t23::@c0({type = INTEGER}),@t23::@c1({type = INTEGER}),@t23::@c2({type = INTEGER}),@t23::@c3({type = INTEGER}),@t23::@c4({type = INTEGER}),@t23::@c5({type = DECIMAL}),@t23::@c6({type = DECIMAL}),@t23::@c7({type = INTEGER}),@t23::@c8({type = INTEGER}),@t23::@c9({type = DECIMAL}),@t23::@c10({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join left Left Join: web_sales.ws_item_sk = web_returns.wr_item_sk, web_sales.ws_order_number = web_returns.wr_order_number : VARCHAR
      tuples.return
    } attributes {rows = 8627686.0 : f64}
    %32 = dbq.join inner %5, %31  on [@date_dim_3::@d_date_sk] = [@t23::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8627686.0 : f64}
    %33 = dbq.join inner %17, %32  on [@web_site::@web_site_sk] = [@t23::@c2] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8627686.0 : f64}
    %34 = dbq.join inner %8, %33  on [@item_3::@i_item_sk] = [@t23::@c1] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1725537.0 : f64}
    %35 = dbq.join inner %11, %34  on [@promotion_3::@p_promo_sk] = [@t23::@c3] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 345107.0 : f64}
    %36 = dbq.fence %35 computes : [@t21::@c0({type = VARCHAR}),@t21::@c1({type = VARCHAR}),@t21::@c2({type = DECIMAL}),@t21::@c3({type = DECIMAL}),@t21::@c4({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection Utf8('web channel') AS channel : VARCHAR
      duck.projection Utf8('web_site') || wsr.web_site_id AS id : VARCHAR
      duck.projection wsr.sales : DECIMAL
      duck.projection wsr.returns : DECIMAL
      duck.projection wsr.profit : DECIMAL
      duck.subqueryalias SubqueryAlias: wsr : VARCHAR
      duck.projection web_site.web_site_id : VARCHAR
      duck.projection sum(web_sales.ws_ext_sales_price) AS sales : DECIMAL
      duck.projection sum(coalesce(web_returns.wr_return_amt,Int64(0))) AS returns : DECIMAL
      duck.projection sum(web_sales.ws_net_profit - coalesce(web_returns.wr_net_loss,Int64(0))) AS profit : DECIMAL
      duck.aggregate @web_site::@web_site_id : VARCHAR
      duck.aggregate sum(@t23::@c5) : DECIMAL
      duck.aggregate sum(coalesce(CAST(@t23::@c9 AS Decimal128(22, 2)), Decimal128(Some(0),22,2))) AS sum(coalesce(web_returns.wr_return_amt,Int64(0))) : DECIMAL
      duck.aggregate sum(@t23::@c6 - coalesce(CAST(@t23::@c10 AS Decimal128(22, 2)), Decimal128(Some(0),22,2))) AS sum(web_sales.ws_net_profit - coalesce(web_returns.wr_net_loss,Int64(0))) : DECIMAL
      duck.projection @t23::@c5 : DECIMAL
      duck.projection @t23::@c6 : DECIMAL
      duck.projection @t23::@c9 : DECIMAL
      duck.projection @t23::@c10 : DECIMAL
      duck.projection @web_site::@web_site_id : VARCHAR
      tuples.return
    }
    %37 = dbq.fence %30, %36 computes : [@out::@channel({type = VARCHAR}),@out::@id({type = VARCHAR}),@out::@sales({type = DECIMAL}),@out::@returns({type = DECIMAL}),@out::@profit({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: x.channel ASC NULLS LAST, x.id ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection x.channel : VARCHAR
      duck.projection x.id : VARCHAR
      duck.projection sum(x.sales) AS sales : DECIMAL
      duck.projection sum(x.returns) AS returns : DECIMAL
      duck.projection sum(x.profit) AS profit : DECIMAL
      duck.aggregate ROLLUP (x.channel, x.id) : VARCHAR
      duck.aggregate sum(x.sales) : VARCHAR
      duck.aggregate sum(x.returns) : INTEGER
      duck.aggregate sum(x.profit) : DECIMAL
      duck.subqueryalias SubqueryAlias: x : VARCHAR
      duck.union Union : VARCHAR
      tuples.return
    }
    dbq.result %37 [@out::@channel,@out::@id,@out::@sales,@out::@returns,@out::@profit] => ["channel", "id", "sales", "returns", "profit"] {result_id = 0 : i32, workers = 8}
    return
  }
}
