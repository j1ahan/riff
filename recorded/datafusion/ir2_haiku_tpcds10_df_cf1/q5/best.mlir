module {
  dbq.table @catalog_page {columns = {cp_catalog_page_id = VARCHAR, cp_catalog_page_sk = INTEGER}}
  dbq.table @catalog_returns {columns = {cr_catalog_page_sk = INTEGER, cr_net_loss = DECIMAL, cr_return_amount = DECIMAL, cr_returned_date_sk = INTEGER}}
  dbq.table @catalog_sales {columns = {cs_catalog_page_sk = INTEGER, cs_ext_sales_price = DECIMAL, cs_net_profit = DECIMAL, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @store {columns = {s_store_id = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_returns {columns = {sr_net_loss = DECIMAL, sr_return_amt = DECIMAL, sr_returned_date_sk = INTEGER, sr_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_ext_sales_price = DECIMAL, ss_net_profit = DECIMAL, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  dbq.table @web_returns {columns = {wr_item_sk = INTEGER, wr_net_loss = DECIMAL, wr_order_number = INTEGER, wr_return_amt = DECIMAL, wr_returned_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = DECIMAL, ws_item_sk = INTEGER, ws_net_profit = DECIMAL, ws_order_number = INTEGER, ws_sold_date_sk = INTEGER, ws_web_site_sk = INTEGER}}
  dbq.table @web_site {columns = {web_site_id = VARCHAR, web_site_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 12000.0 : f64, table_identifier = "catalog_page", total_rows = 12000.0 : f64} strategy = full columns: {cp_catalog_page_id => @catalog_page::@cp_catalog_page_id({type = VARCHAR}), cp_catalog_page_sk => @catalog_page::@cp_catalog_page_sk({type = INTEGER})}
    %1 = dbq.scan  {table_identifier = "catalog_returns", total_rows = 1439749.0 : f64} strategy = full columns: {cr_catalog_page_sk => @catalog_returns::@cr_catalog_page_sk({type = INTEGER}), cr_net_loss => @catalog_returns::@cr_net_loss({type = DECIMAL}), cr_return_amount => @catalog_returns::@cr_return_amount({type = DECIMAL}), cr_returned_date_sk => @catalog_returns::@cr_returned_date_sk({type = INTEGER})}
    %2 = dbq.scan  {table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_catalog_page_sk => @catalog_sales::@cs_catalog_page_sk({type = INTEGER}), cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL}), cs_net_profit => @catalog_sales::@cs_net_profit({type = DECIMAL}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(d_date >= Date32('2000-08-19')) AND (d_date <= Date32('2000-09-02'))"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["(d_date >= Date32('2000-08-19')) AND (d_date <= Date32('2000-09-02'))"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_2::@d_date({type = DATE}), d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(d_date >= Date32('2000-08-19')) AND (d_date <= Date32('2000-09-02'))"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_3::@d_date({type = DATE}), d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_id => @store::@s_store_id({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %7 = dbq.scan  {table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_net_loss => @store_returns::@sr_net_loss({type = DECIMAL}), sr_return_amt => @store_returns::@sr_return_amt({type = DECIMAL}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk({type = INTEGER}), sr_store_sk => @store_returns::@sr_store_sk({type = INTEGER})}
    %8 = dbq.scan  {table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL}), ss_net_profit => @store_sales::@ss_net_profit({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %9 = dbq.scan  {table_identifier = "web_returns", total_rows = 719217.0 : f64} strategy = full columns: {wr_item_sk => @web_returns::@wr_item_sk({type = INTEGER}), wr_net_loss => @web_returns::@wr_net_loss({type = DECIMAL}), wr_order_number => @web_returns::@wr_order_number({type = INTEGER}), wr_return_amt => @web_returns::@wr_return_amt({type = DECIMAL}), wr_returned_date_sk => @web_returns::@wr_returned_date_sk({type = INTEGER})}
    %10 = dbq.scan  {table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL}), ws_net_profit => @web_sales::@ws_net_profit({type = DECIMAL}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER}), ws_web_site_sk => @web_sales::@ws_web_site_sk({type = INTEGER})}
    %11 = dbq.scan  {table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_item_sk => @web_sales_2::@ws_item_sk({type = INTEGER}), ws_order_number => @web_sales_2::@ws_order_number({type = INTEGER}), ws_web_site_sk => @web_sales_2::@ws_web_site_sk({type = INTEGER})}
    %12 = dbq.scan  {rows = 42.0 : f64, table_identifier = "web_site", total_rows = 42.0 : f64} strategy = full columns: {web_site_id => @web_site::@web_site_id({type = VARCHAR}), web_site_sk => @web_site::@web_site_sk({type = INTEGER})}
    %13 = dbq.fence %8 computes : [@t21::@c0({type = INTEGER}),@t21::@c1({type = INTEGER}),@t21::@c2({type = DECIMAL}),@t21::@c3({type = DECIMAL}),@t21::@c4({type = DECIMAL}),@t21::@c5({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales::@ss_store_sk AS store_sk : INTEGER
      duck.projection @store_sales::@ss_sold_date_sk AS date_sk : INTEGER
      duck.projection @store_sales::@ss_ext_sales_price AS sales_price : DECIMAL
      duck.projection @store_sales::@ss_net_profit AS profit : DECIMAL
      duck.projection Decimal128(Some(0),7,2) AS return_amt : DECIMAL
      duck.projection Decimal128(Some(0),7,2) AS net_loss : DECIMAL
      tuples.return
    }
    %14 = dbq.fence %7 computes : [@t19::@c0({type = INTEGER}),@t19::@c1({type = INTEGER}),@t19::@c2({type = DECIMAL}),@t19::@c3({type = DECIMAL}),@t19::@c4({type = DECIMAL}),@t19::@c5({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_returns::@sr_store_sk AS store_sk : INTEGER
      duck.projection @store_returns::@sr_returned_date_sk AS date_sk : INTEGER
      duck.projection Decimal128(Some(0),7,2) AS sales_price : DECIMAL
      duck.projection Decimal128(Some(0),7,2) AS profit : DECIMAL
      duck.projection @store_returns::@sr_return_amt AS return_amt : DECIMAL
      duck.projection @store_returns::@sr_net_loss AS net_loss : DECIMAL
      tuples.return
    }
    %15 = dbq.fence %13, %14 computes : [@t20::@c0({type = INTEGER}),@t20::@c1({type = INTEGER}),@t20::@c2({type = DECIMAL}),@t20::@c3({type = DECIMAL}),@t20::@c4({type = DECIMAL}),@t20::@c5({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: salesreturns : VARCHAR
      duck.union Union : VARCHAR
      tuples.return
    } attributes {rows = 31676423.0 : f64}
    %16 = dbq.join inner %3, %15  on [@date_dim::@d_date_sk] = [@t20::@c1] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 31676423.0 : f64}
    %17 = dbq.join inner %6, %16  on [@store::@s_store_sk] = [@t20::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 31676423.0 : f64}
    %18 = dbq.fence %17 computes : [@t17::@c0({type = VARCHAR}),@t17::@c1({type = VARCHAR}),@t17::@c2({type = DECIMAL}),@t17::@c3({type = DECIMAL}),@t17::@c4({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection Utf8('store channel') AS channel : VARCHAR
      duck.projection Utf8('store') || ssr.s_store_id AS id : VARCHAR
      duck.projection ssr.sales : DECIMAL
      duck.projection ssr.returns : DECIMAL
      duck.projection ssr.profit - ssr.profit_loss AS profit : DECIMAL
      duck.subqueryalias SubqueryAlias: ssr : VARCHAR
      duck.projection store.s_store_id : VARCHAR
      duck.projection sum(salesreturns.sales_price) AS sales : DECIMAL
      duck.projection sum(salesreturns.profit) AS profit : DECIMAL
      duck.projection sum(salesreturns.return_amt) AS returns : DECIMAL
      duck.projection sum(salesreturns.net_loss) AS profit_loss : DECIMAL
      duck.aggregate @store::@s_store_id : VARCHAR
      duck.aggregate sum(@t20::@c2) : DECIMAL
      duck.aggregate sum(@t20::@c3) : DECIMAL
      duck.aggregate sum(@t20::@c4) : DECIMAL
      duck.aggregate sum(@t20::@c5) : DECIMAL
      duck.projection @t20::@c2 : DECIMAL
      duck.projection @t20::@c3 : DECIMAL
      duck.projection @t20::@c4 : DECIMAL
      duck.projection @t20::@c5 : DECIMAL
      duck.projection @store::@s_store_id : VARCHAR
      tuples.return
    }
    %19 = dbq.fence %2 computes : [@t16::@c0({type = INTEGER}),@t16::@c1({type = INTEGER}),@t16::@c2({type = DECIMAL}),@t16::@c3({type = DECIMAL}),@t16::@c4({type = DECIMAL}),@t16::@c5({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_sales::@cs_catalog_page_sk AS page_sk : INTEGER
      duck.projection @catalog_sales::@cs_sold_date_sk AS date_sk : INTEGER
      duck.projection @catalog_sales::@cs_ext_sales_price AS sales_price : DECIMAL
      duck.projection @catalog_sales::@cs_net_profit AS profit : DECIMAL
      duck.projection Decimal128(Some(0),7,2) AS return_amt : DECIMAL
      duck.projection Decimal128(Some(0),7,2) AS net_loss : DECIMAL
      tuples.return
    }
    %20 = dbq.fence %1 computes : [@t14::@c0({type = INTEGER}),@t14::@c1({type = INTEGER}),@t14::@c2({type = DECIMAL}),@t14::@c3({type = DECIMAL}),@t14::@c4({type = DECIMAL}),@t14::@c5({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_returns::@cr_catalog_page_sk AS page_sk : INTEGER
      duck.projection @catalog_returns::@cr_returned_date_sk AS date_sk : INTEGER
      duck.projection Decimal128(Some(0),7,2) AS sales_price : DECIMAL
      duck.projection Decimal128(Some(0),7,2) AS profit : DECIMAL
      duck.projection @catalog_returns::@cr_return_amount AS return_amt : DECIMAL
      duck.projection @catalog_returns::@cr_net_loss AS net_loss : DECIMAL
      tuples.return
    }
    %21 = dbq.fence %19, %20 computes : [@t15::@c0({type = INTEGER}),@t15::@c1({type = INTEGER}),@t15::@c2({type = DECIMAL}),@t15::@c3({type = DECIMAL}),@t15::@c4({type = DECIMAL}),@t15::@c5({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: salesreturns : VARCHAR
      duck.union Union : VARCHAR
      tuples.return
    } attributes {rows = 15841010.0 : f64}
    %22 = dbq.join inner %4, %21  on [@date_dim_2::@d_date_sk] = [@t15::@c1] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 15841010.0 : f64}
    %23 = dbq.join inner %0, %22  on [@catalog_page::@cp_catalog_page_sk] = [@t15::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 15841010.0 : f64}
    %24 = dbq.fence %23 computes : [@t13::@c0({type = VARCHAR}),@t13::@c1({type = VARCHAR}),@t13::@c2({type = DECIMAL}),@t13::@c3({type = DECIMAL}),@t13::@c4({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection Utf8('catalog channel') AS channel : VARCHAR
      duck.projection Utf8('catalog_page') || csr.cp_catalog_page_id AS id : VARCHAR
      duck.projection csr.sales : DECIMAL
      duck.projection csr.returns : DECIMAL
      duck.projection csr.profit - csr.profit_loss AS profit : DECIMAL
      duck.subqueryalias SubqueryAlias: csr : VARCHAR
      duck.projection catalog_page.cp_catalog_page_id : VARCHAR
      duck.projection sum(salesreturns.sales_price) AS sales : DECIMAL
      duck.projection sum(salesreturns.profit) AS profit : DECIMAL
      duck.projection sum(salesreturns.return_amt) AS returns : DECIMAL
      duck.projection sum(salesreturns.net_loss) AS profit_loss : DECIMAL
      duck.aggregate @catalog_page::@cp_catalog_page_id : VARCHAR
      duck.aggregate sum(@t15::@c2) : DECIMAL
      duck.aggregate sum(@t15::@c3) : DECIMAL
      duck.aggregate sum(@t15::@c4) : DECIMAL
      duck.aggregate sum(@t15::@c5) : DECIMAL
      duck.projection @t15::@c2 : DECIMAL
      duck.projection @t15::@c3 : DECIMAL
      duck.projection @t15::@c4 : DECIMAL
      duck.projection @t15::@c5 : DECIMAL
      duck.projection @catalog_page::@cp_catalog_page_id : VARCHAR
      tuples.return
    }
    %25 = dbq.fence %18, %24 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %26 = dbq.fence %10 computes : [@t24::@c0({type = INTEGER}),@t24::@c1({type = INTEGER}),@t24::@c2({type = DECIMAL}),@t24::@c3({type = DECIMAL}),@t24::@c4({type = DECIMAL}),@t24::@c5({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_sales::@ws_web_site_sk AS wsr_web_site_sk : INTEGER
      duck.projection @web_sales::@ws_sold_date_sk AS date_sk : INTEGER
      duck.projection @web_sales::@ws_ext_sales_price AS sales_price : DECIMAL
      duck.projection @web_sales::@ws_net_profit AS profit : DECIMAL
      duck.projection Decimal128(Some(0),7,2) AS return_amt : DECIMAL
      duck.projection Decimal128(Some(0),7,2) AS net_loss : DECIMAL
      tuples.return
    }
    %27 = dbq.fence %9, %11 computes : [@t23::@c0({type = INTEGER}),@t23::@c1({type = INTEGER}),@t23::@c2({type = DECIMAL}),@t23::@c3({type = DECIMAL}),@t23::@c4({type = DECIMAL}),@t23::@c5({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_sales_2::@ws_web_site_sk AS wsr_web_site_sk : INTEGER
      duck.projection @web_returns::@wr_returned_date_sk AS date_sk : INTEGER
      duck.projection Decimal128(Some(0),7,2) AS sales_price : DECIMAL
      duck.projection Decimal128(Some(0),7,2) AS profit : DECIMAL
      duck.projection @web_returns::@wr_return_amt AS return_amt : DECIMAL
      duck.projection @web_returns::@wr_net_loss AS net_loss : DECIMAL
      duck.join left Left Join: web_returns.wr_item_sk = web_sales.ws_item_sk, web_returns.wr_order_number = web_sales.ws_order_number : VARCHAR
      tuples.return
    }
    %28 = dbq.fence %26, %27 computes : [@t22::@c0({type = INTEGER}),@t22::@c1({type = INTEGER}),@t22::@c2({type = DECIMAL}),@t22::@c3({type = DECIMAL}),@t22::@c4({type = DECIMAL}),@t22::@c5({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: salesreturns : VARCHAR
      duck.union Union : VARCHAR
      tuples.return
    } attributes {rows = 15825252.0 : f64}
    %29 = dbq.join inner %5, %28  on [@date_dim_3::@d_date_sk] = [@t22::@c1] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 15825252.0 : f64}
    %30 = dbq.join inner %12, %29  on [@web_site::@web_site_sk] = [@t22::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 15825252.0 : f64}
    %31 = dbq.fence %30 computes : [@t18::@c0({type = VARCHAR}),@t18::@c1({type = VARCHAR}),@t18::@c2({type = DECIMAL}),@t18::@c3({type = DECIMAL}),@t18::@c4({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection Utf8('web channel') AS channel : VARCHAR
      duck.projection Utf8('web_site') || wsr.web_site_id AS id : VARCHAR
      duck.projection wsr.sales : DECIMAL
      duck.projection wsr.returns : DECIMAL
      duck.projection wsr.profit - wsr.profit_loss AS profit : DECIMAL
      duck.subqueryalias SubqueryAlias: wsr : VARCHAR
      duck.projection web_site.web_site_id : VARCHAR
      duck.projection sum(salesreturns.sales_price) AS sales : DECIMAL
      duck.projection sum(salesreturns.profit) AS profit : DECIMAL
      duck.projection sum(salesreturns.return_amt) AS returns : DECIMAL
      duck.projection sum(salesreturns.net_loss) AS profit_loss : DECIMAL
      duck.aggregate @web_site::@web_site_id : VARCHAR
      duck.aggregate sum(@t22::@c2) : DECIMAL
      duck.aggregate sum(@t22::@c3) : DECIMAL
      duck.aggregate sum(@t22::@c4) : DECIMAL
      duck.aggregate sum(@t22::@c5) : DECIMAL
      duck.projection @t22::@c2 : DECIMAL
      duck.projection @t22::@c3 : DECIMAL
      duck.projection @t22::@c4 : DECIMAL
      duck.projection @t22::@c5 : DECIMAL
      duck.projection @web_site::@web_site_id : VARCHAR
      tuples.return
    }
    %32 = dbq.fence %25, %31 computes : [@out::@channel({type = VARCHAR}),@out::@id({type = VARCHAR}),@out::@sales({type = DECIMAL}),@out::@returns({type = DECIMAL}),@out::@profit({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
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
    dbq.result %32 [@out::@channel,@out::@id,@out::@sales,@out::@returns,@out::@profit] => ["channel", "id", "sales", "returns", "profit"] {result_id = 0 : i32, workers = 8}
    return
  }
}
