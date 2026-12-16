module {
  dbq.table @catalog_returns {columns = {cr_call_center_sk = INTEGER, cr_net_loss = DECIMAL, cr_return_amount = DECIMAL, cr_returned_date_sk = INTEGER}}
  dbq.table @catalog_sales {columns = {cs_call_center_sk = INTEGER, cs_ext_sales_price = DECIMAL, cs_net_profit = DECIMAL, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @store {columns = {s_store_sk = INTEGER}}
  dbq.table @store_returns {columns = {sr_net_loss = DECIMAL, sr_return_amt = DECIMAL, sr_returned_date_sk = INTEGER, sr_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_ext_sales_price = DECIMAL, ss_net_profit = DECIMAL, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  dbq.table @web_page {columns = {wp_web_page_sk = INTEGER}}
  dbq.table @web_returns {columns = {wr_net_loss = DECIMAL, wr_return_amt = DECIMAL, wr_returned_date_sk = INTEGER, wr_web_page_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = DECIMAL, ws_net_profit = DECIMAL, ws_sold_date_sk = INTEGER, ws_web_page_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 1439749.0 : f64, table_identifier = "catalog_returns", total_rows = 1439749.0 : f64} strategy = full columns: {cr_call_center_sk => @catalog_returns::@cr_call_center_sk({type = INTEGER}), cr_net_loss => @catalog_returns::@cr_net_loss({type = DECIMAL}), cr_return_amount => @catalog_returns::@cr_return_amount({type = DECIMAL}), cr_returned_date_sk => @catalog_returns::@cr_returned_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_call_center_sk => @catalog_sales::@cs_call_center_sk({type = INTEGER}), cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL}), cs_net_profit => @catalog_sales::@cs_net_profit({type = DECIMAL}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(d_date >= Date32('2001-08-29')) AND (d_date <= Date32('2001-09-28'))"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(d_date >= Date32('2001-08-29')) AND (d_date <= Date32('2001-09-28'))"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_2::@d_date({type = DATE}), d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["(d_date >= Date32('2001-08-29')) AND (d_date <= Date32('2001-09-28'))"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_3::@d_date({type = DATE}), d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["(d_date >= Date32('2001-08-29')) AND (d_date <= Date32('2001-09-28'))"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_4::@d_date({type = DATE}), d_date_sk => @date_dim_4::@d_date_sk({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["(d_date >= Date32('2001-08-29')) AND (d_date <= Date32('2001-09-28'))"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_5::@d_date({type = DATE}), d_date_sk => @date_dim_5::@d_date_sk({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["(d_date >= Date32('2001-08-29')) AND (d_date <= Date32('2001-09-28'))"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_6::@d_date({type = DATE}), d_date_sk => @date_dim_6::@d_date_sk({type = INTEGER})}
    %8 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %9 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_sk => @store_2::@s_store_sk({type = INTEGER})}
    %10 = dbq.scan  {rows = 2875432.0 : f64, table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_net_loss => @store_returns::@sr_net_loss({type = DECIMAL}), sr_return_amt => @store_returns::@sr_return_amt({type = DECIMAL}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk({type = INTEGER}), sr_store_sk => @store_returns::@sr_store_sk({type = INTEGER})}
    %11 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL}), ss_net_profit => @store_sales::@ss_net_profit({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %12 = dbq.scan  {rows = 200.0 : f64, table_identifier = "web_page", total_rows = 200.0 : f64} strategy = full columns: {wp_web_page_sk => @web_page::@wp_web_page_sk({type = INTEGER})}
    %13 = dbq.scan  {rows = 200.0 : f64, table_identifier = "web_page", total_rows = 200.0 : f64} strategy = full columns: {wp_web_page_sk => @web_page_2::@wp_web_page_sk({type = INTEGER})}
    %14 = dbq.scan  {rows = 719217.0 : f64, table_identifier = "web_returns", total_rows = 719217.0 : f64} strategy = full columns: {wr_net_loss => @web_returns::@wr_net_loss({type = DECIMAL}), wr_return_amt => @web_returns::@wr_return_amt({type = DECIMAL}), wr_returned_date_sk => @web_returns::@wr_returned_date_sk({type = INTEGER}), wr_web_page_sk => @web_returns::@wr_web_page_sk({type = INTEGER})}
    %15 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL}), ws_net_profit => @web_sales::@ws_net_profit({type = DECIMAL}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER}), ws_web_page_sk => @web_sales::@ws_web_page_sk({type = INTEGER})}
    %16 = dbq.join inner %2, %11  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %17 = dbq.join inner %8, %16  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %18 = dbq.fence %17 computes : [@t20::@c0({type = INTEGER}),@t20::@c1({type = DECIMAL}),@t20::@c2({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: ss : VARCHAR
      duck.projection store.s_store_sk : INTEGER
      duck.projection sum(store_sales.ss_ext_sales_price) AS sales : DECIMAL
      duck.projection sum(store_sales.ss_net_profit) AS profit : DECIMAL
      duck.aggregate @store::@s_store_sk : INTEGER
      duck.aggregate sum(@store_sales::@ss_ext_sales_price) : DECIMAL
      duck.aggregate sum(@store_sales::@ss_net_profit) : DECIMAL
      duck.projection @store_sales::@ss_ext_sales_price : DECIMAL
      duck.projection @store_sales::@ss_net_profit : DECIMAL
      duck.projection @store::@s_store_sk : INTEGER
      tuples.return
    }
    %19 = dbq.join inner %3, %10  on [@date_dim_2::@d_date_sk] = [@store_returns::@sr_returned_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2875432.0 : f64}
    %20 = dbq.join inner %9, %19  on [@store_2::@s_store_sk] = [@store_returns::@sr_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2875432.0 : f64}
    %21 = dbq.fence %20 computes : [@t21::@c0({type = INTEGER}),@t21::@c1({type = DECIMAL}),@t21::@c2({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: sr : VARCHAR
      duck.projection store.s_store_sk : INTEGER
      duck.projection sum(store_returns.sr_return_amt) AS returns : DECIMAL
      duck.projection sum(store_returns.sr_net_loss) AS profit_loss : DECIMAL
      duck.aggregate @store_2::@s_store_sk : INTEGER
      duck.aggregate sum(@store_returns::@sr_return_amt) : DECIMAL
      duck.aggregate sum(@store_returns::@sr_net_loss) : DECIMAL
      duck.projection @store_returns::@sr_return_amt : DECIMAL
      duck.projection @store_returns::@sr_net_loss : DECIMAL
      duck.projection @store_2::@s_store_sk : INTEGER
      tuples.return
    }
    %22 = dbq.fence %18, %21 computes : [@t19::@c0({type = VARCHAR}),@t19::@c1({type = INTEGER}),@t19::@c2({type = DECIMAL}),@t19::@c3({type = DECIMAL}),@t19::@c4({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection Utf8('store channel') AS channel : VARCHAR
      duck.projection @t20::@c0 AS id : INTEGER
      duck.projection @t20::@c1 : DECIMAL
      duck.projection coalesce(CAST(@t21::@c1 AS Decimal128(22, 2)), Decimal128(Some(0),22,2)) AS returns : DECIMAL
      duck.projection @t20::@c2 - coalesce(CAST(@t21::@c2 AS Decimal128(22, 2)), Decimal128(Some(0),22,2)) AS profit : DECIMAL
      duck.join left Left Join: ss.s_store_sk = sr.s_store_sk : VARCHAR
      tuples.return
    }
    %23 = dbq.join inner %4, %1  on [@date_dim_3::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 14401261.0 : f64}
    %24 = dbq.fence %23 computes : [@t18::@c0({type = INTEGER}),@t18::@c1({type = DECIMAL}),@t18::@c2({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: cs : VARCHAR
      duck.projection catalog_sales.cs_call_center_sk : INTEGER
      duck.projection sum(catalog_sales.cs_ext_sales_price) AS sales : DECIMAL
      duck.projection sum(catalog_sales.cs_net_profit) AS profit : DECIMAL
      duck.aggregate @catalog_sales::@cs_call_center_sk : INTEGER
      duck.aggregate sum(@catalog_sales::@cs_ext_sales_price) : DECIMAL
      duck.aggregate sum(@catalog_sales::@cs_net_profit) : DECIMAL
      duck.projection @catalog_sales::@cs_call_center_sk : INTEGER
      duck.projection @catalog_sales::@cs_ext_sales_price : DECIMAL
      duck.projection @catalog_sales::@cs_net_profit : DECIMAL
      tuples.return
    }
    %25 = dbq.join inner %5, %0  on [@date_dim_4::@d_date_sk] = [@catalog_returns::@cr_returned_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1439749.0 : f64}
    %26 = dbq.fence %25 computes : [@t17::@c0({type = DECIMAL}),@t17::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: cr : VARCHAR
      duck.projection sum(catalog_returns.cr_return_amount) AS returns : DECIMAL
      duck.projection sum(catalog_returns.cr_net_loss) AS profit_loss : DECIMAL
      duck.aggregate @catalog_returns::@cr_call_center_sk : INTEGER
      duck.aggregate sum(@catalog_returns::@cr_return_amount) : DECIMAL
      duck.aggregate sum(@catalog_returns::@cr_net_loss) : DECIMAL
      duck.projection @catalog_returns::@cr_call_center_sk : INTEGER
      duck.projection @catalog_returns::@cr_return_amount : DECIMAL
      duck.projection @catalog_returns::@cr_net_loss : DECIMAL
      tuples.return
    }
    %27 = dbq.fence %24, %26 computes : [@t16::@c0({type = VARCHAR}),@t16::@c1({type = INTEGER}),@t16::@c2({type = DECIMAL}),@t16::@c3({type = DECIMAL}),@t16::@c4({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection Utf8('catalog channel') AS channel : VARCHAR
      duck.projection @t18::@c0 AS id : INTEGER
      duck.projection @t18::@c1 : DECIMAL
      duck.projection CAST(@t17::@c0 AS Decimal128(22, 2)) AS returns : DECIMAL
      duck.projection CAST(@t18::@c2 - @t17::@c1 AS Decimal128(23, 2)) AS profit : DECIMAL
      duck.join inner Cross Join:  : VARCHAR
      tuples.return
    }
    %28 = dbq.fence %22, %27 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %29 = dbq.join inner %6, %15  on [@date_dim_5::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7197566.0 : f64}
    %30 = dbq.join inner %12, %29  on [@web_page::@wp_web_page_sk] = [@web_sales::@ws_web_page_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7197566.0 : f64}
    %31 = dbq.fence %30 computes : [@t23::@c0({type = INTEGER}),@t23::@c1({type = DECIMAL}),@t23::@c2({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: ws : VARCHAR
      duck.projection web_page.wp_web_page_sk : INTEGER
      duck.projection sum(web_sales.ws_ext_sales_price) AS sales : DECIMAL
      duck.projection sum(web_sales.ws_net_profit) AS profit : DECIMAL
      duck.aggregate @web_page::@wp_web_page_sk : INTEGER
      duck.aggregate sum(@web_sales::@ws_ext_sales_price) : DECIMAL
      duck.aggregate sum(@web_sales::@ws_net_profit) : DECIMAL
      duck.projection @web_sales::@ws_ext_sales_price : DECIMAL
      duck.projection @web_sales::@ws_net_profit : DECIMAL
      duck.projection @web_page::@wp_web_page_sk : INTEGER
      tuples.return
    }
    %32 = dbq.join inner %7, %14  on [@date_dim_6::@d_date_sk] = [@web_returns::@wr_returned_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 719217.0 : f64}
    %33 = dbq.join inner %13, %32  on [@web_page_2::@wp_web_page_sk] = [@web_returns::@wr_web_page_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 719217.0 : f64}
    %34 = dbq.fence %33 computes : [@t24::@c0({type = INTEGER}),@t24::@c1({type = DECIMAL}),@t24::@c2({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: wr : VARCHAR
      duck.projection web_page.wp_web_page_sk : INTEGER
      duck.projection sum(web_returns.wr_return_amt) AS returns : DECIMAL
      duck.projection sum(web_returns.wr_net_loss) AS profit_loss : DECIMAL
      duck.aggregate @web_page_2::@wp_web_page_sk : INTEGER
      duck.aggregate sum(@web_returns::@wr_return_amt) : DECIMAL
      duck.aggregate sum(@web_returns::@wr_net_loss) : DECIMAL
      duck.projection @web_returns::@wr_return_amt : DECIMAL
      duck.projection @web_returns::@wr_net_loss : DECIMAL
      duck.projection @web_page_2::@wp_web_page_sk : INTEGER
      tuples.return
    }
    %35 = dbq.fence %31, %34 computes : [@t22::@c0({type = VARCHAR}),@t22::@c1({type = INTEGER}),@t22::@c2({type = DECIMAL}),@t22::@c3({type = DECIMAL}),@t22::@c4({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection Utf8('web channel') AS channel : VARCHAR
      duck.projection @t23::@c0 AS id : INTEGER
      duck.projection @t23::@c1 : DECIMAL
      duck.projection coalesce(CAST(@t24::@c1 AS Decimal128(22, 2)), Decimal128(Some(0),22,2)) AS returns : DECIMAL
      duck.projection @t23::@c2 - coalesce(CAST(@t24::@c2 AS Decimal128(22, 2)), Decimal128(Some(0),22,2)) AS profit : DECIMAL
      duck.join left Left Join: ws.wp_web_page_sk = wr.wp_web_page_sk : VARCHAR
      tuples.return
    }
    %36 = dbq.fence %28, %35 computes : [@out::@channel({type = VARCHAR}),@out::@id({type = INTEGER}),@out::@sales({type = DECIMAL}),@out::@returns({type = DECIMAL}),@out::@profit({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: x.channel ASC NULLS LAST, x.id ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection x.channel : VARCHAR
      duck.projection x.id : INTEGER
      duck.projection sum(x.sales) AS sales : DECIMAL
      duck.projection sum(x.returns) AS returns : DECIMAL
      duck.projection sum(x.profit) AS profit : DECIMAL
      duck.aggregate ROLLUP (x.channel, x.id) : VARCHAR
      duck.aggregate sum(x.sales) : INTEGER
      duck.aggregate sum(x.returns) : INTEGER
      duck.aggregate sum(x.profit) : DECIMAL
      duck.subqueryalias SubqueryAlias: x : VARCHAR
      duck.union Union : VARCHAR
      tuples.return
    }
    dbq.result %36 [@out::@channel,@out::@id,@out::@sales,@out::@returns,@out::@profit] => ["channel", "id", "sales", "returns", "profit"] {result_id = 0 : i32, workers = 8}
    return
  }
}
