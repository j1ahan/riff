module {
  dbq.table @catalog_sales {columns = {cs_ext_sales_price = DECIMAL, cs_item_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER, d_week_seq = INTEGER}}
  dbq.table @item {columns = {i_item_id = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_ext_sales_price = DECIMAL, ss_item_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = DECIMAL, ws_item_sk = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["d_date = Date32('1998-06-23')"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @__scalar_sq_4::@d_date({type = DATE}), d_week_seq => @__scalar_sq_4::@d_week_seq({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["d_date = Date32('1998-06-23')"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @__scalar_sq_5::@d_date({type = DATE}), d_week_seq => @__scalar_sq_5::@d_week_seq({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["d_date = Date32('1998-06-23')"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @__scalar_sq_6::@d_date({type = DATE}), d_week_seq => @__scalar_sq_6::@d_week_seq({type = INTEGER})}
    %3 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["Boolean(true)"], rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_2::@d_date({type = DATE}), d_week_seq => @date_dim_2::@d_week_seq({type = INTEGER})}
    %6 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_3::@d_date({type = DATE}), d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["Boolean(true)"], rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_4::@d_date({type = DATE}), d_week_seq => @date_dim_4::@d_week_seq({type = INTEGER})}
    %8 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_5::@d_date({type = DATE}), d_date_sk => @date_dim_5::@d_date_sk({type = INTEGER})}
    %9 = dbq.scan  {pushdown = ["Boolean(true)"], rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_6::@d_date({type = DATE}), d_week_seq => @date_dim_6::@d_week_seq({type = INTEGER})}
    %10 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %11 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_id => @item_2::@i_item_id({type = VARCHAR}), i_item_sk => @item_2::@i_item_sk({type = INTEGER})}
    %12 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_id => @item_3::@i_item_id({type = VARCHAR}), i_item_sk => @item_3::@i_item_sk({type = INTEGER})}
    %13 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %14 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %15 = dbq.join inner %10, %13  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %16 = dbq.join inner %4, %15  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %17 = dbq.fence %16 computes : [@t23::@c0({type = DECIMAL}),@t23::@c1({type = VARCHAR}),@t23::@c2({type = DATE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales::@ss_ext_sales_price : DECIMAL
      duck.projection @item::@i_item_id : VARCHAR
      duck.projection @date_dim::@d_date : DATE
      tuples.return
    }
    %18 = dbq.join inner %0, %5  on [@__scalar_sq_4::@d_week_seq] = [@date_dim_2::@d_week_seq] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 102265.0 : f64}
    %19 = dbq.fence %18 computes : [@t17::@c0({type = DATE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_1 : VARCHAR
      duck.projection @date_dim_2::@d_date : DATE
      tuples.return
    }
    %20 = dbq.fence %17, %19 computes : [@t16::@c0({type = VARCHAR}),@t16::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: ss_items : VARCHAR
      duck.projection item.i_item_id AS item_id : VARCHAR
      duck.projection sum(store_sales.ss_ext_sales_price) AS ss_item_rev : DECIMAL
      duck.aggregate @t23::@c1 : VARCHAR
      duck.aggregate sum(@t23::@c0) : DECIMAL
      duck.projection @t23::@c0 : DECIMAL
      duck.projection @t23::@c1 : VARCHAR
      duck.join leftsemi LeftSemi Join: date_dim.d_date = __correlated_sq_1.d_date : VARCHAR
      tuples.return
    }
    %21 = dbq.join inner %11, %3  on [@item_2::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 14401261.0 : f64}
    %22 = dbq.join inner %6, %21  on [@date_dim_3::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 14401261.0 : f64}
    %23 = dbq.fence %22 computes : [@t22::@c0({type = DECIMAL}),@t22::@c1({type = VARCHAR}),@t22::@c2({type = DATE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_sales::@cs_ext_sales_price : DECIMAL
      duck.projection @item_2::@i_item_id : VARCHAR
      duck.projection @date_dim_3::@d_date : DATE
      tuples.return
    }
    %24 = dbq.join inner %1, %7  on [@__scalar_sq_5::@d_week_seq] = [@date_dim_4::@d_week_seq] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 102265.0 : f64}
    %25 = dbq.fence %24 computes : [@t19::@c0({type = DATE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_2 : VARCHAR
      duck.projection @date_dim_4::@d_date : DATE
      tuples.return
    }
    %26 = dbq.fence %23, %25 computes : [@t18::@c0({type = VARCHAR}),@t18::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: cs_items : VARCHAR
      duck.projection item.i_item_id AS item_id : VARCHAR
      duck.projection sum(catalog_sales.cs_ext_sales_price) AS cs_item_rev : DECIMAL
      duck.aggregate @t22::@c1 : VARCHAR
      duck.aggregate sum(@t22::@c0) : DECIMAL
      duck.projection @t22::@c0 : DECIMAL
      duck.projection @t22::@c1 : VARCHAR
      duck.join leftsemi LeftSemi Join: date_dim.d_date = __correlated_sq_2.d_date : VARCHAR
      tuples.return
    }
    %27 = dbq.fence %20, %26 computes : [@t15::@c0({type = VARCHAR}),@t15::@c1({type = DECIMAL}),@t15::@c2({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t16::@c0 : VARCHAR
      duck.projection @t16::@c1 : DECIMAL
      duck.projection @t18::@c1 : DECIMAL
      duck.join inner Inner Join: ss_items.item_id = cs_items.item_id Filter: CAST(ss_items.ss_item_rev AS Decimal128(30, 15)) >= CAST(Float64(0.9) * CAST(cs_items.cs_item_rev AS Float64) AS Decimal128(30, 15)) AND CAST(ss_items.ss_item_rev AS Decimal128(30, 15)) <= CAST(Float64(1.1) * CAST(cs_items.cs_item_rev AS Float64) AS Decimal128(30, 15)) AND CAST(cs_items.cs_item_rev AS Decimal128(30, 15)) >= CAST(Float64(0.9) * CAST(ss_items.ss_item_rev AS Float64) AS Decimal128(30, 15)) AND CAST(cs_items.cs_item_rev AS Decimal128(30, 15)) <= CAST(Float64(1.1) * CAST(ss_items.ss_item_rev AS Float64) AS Decimal128(30, 15)) : VARCHAR
      tuples.return
    }
    %28 = dbq.join inner %12, %14  on [@item_3::@i_item_sk] = [@web_sales::@ws_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7197566.0 : f64}
    %29 = dbq.join inner %8, %28  on [@date_dim_5::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7197566.0 : f64}
    %30 = dbq.fence %29 computes : [@t24::@c0({type = DECIMAL}),@t24::@c1({type = VARCHAR}),@t24::@c2({type = DATE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_sales::@ws_ext_sales_price : DECIMAL
      duck.projection @item_3::@i_item_id : VARCHAR
      duck.projection @date_dim_5::@d_date : DATE
      tuples.return
    }
    %31 = dbq.join inner %2, %9  on [@__scalar_sq_6::@d_week_seq] = [@date_dim_6::@d_week_seq] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 102265.0 : f64}
    %32 = dbq.fence %31 computes : [@t21::@c0({type = DATE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_3 : VARCHAR
      duck.projection @date_dim_6::@d_date : DATE
      tuples.return
    }
    %33 = dbq.fence %30, %32 computes : [@t20::@c0({type = VARCHAR}),@t20::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: ws_items : VARCHAR
      duck.projection item.i_item_id AS item_id : VARCHAR
      duck.projection sum(web_sales.ws_ext_sales_price) AS ws_item_rev : DECIMAL
      duck.aggregate @t24::@c1 : VARCHAR
      duck.aggregate sum(@t24::@c0) : DECIMAL
      duck.projection @t24::@c0 : DECIMAL
      duck.projection @t24::@c1 : VARCHAR
      duck.join leftsemi LeftSemi Join: date_dim.d_date = __correlated_sq_3.d_date : VARCHAR
      tuples.return
    }
    %34 = dbq.fence %27, %33 computes : [@out::@item_id({type = VARCHAR}),@out::@ss_item_rev({type = DECIMAL}),@out::@ss_dev({type = DECIMAL}),@out::@cs_item_rev({type = DECIMAL}),@out::@cs_dev({type = DECIMAL}),@out::@ws_item_rev({type = DECIMAL}),@out::@ws_dev({type = DECIMAL}),@out::@average({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: ss_items.item_id ASC NULLS LAST, ss_items.ss_item_rev ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection @t15::@c0 : VARCHAR
      duck.projection @t15::@c1 : DECIMAL
      duck.projection @t15::@c1 / __common_expr_7 * Decimal128(Some(100),20,0) AS ss_dev : DECIMAL
      duck.projection @t15::@c2 : DECIMAL
      duck.projection @t15::@c2 / __common_expr_7 * Decimal128(Some(100),20,0) AS cs_dev : DECIMAL
      duck.projection @t20::@c1 : DECIMAL
      duck.projection @t20::@c1 / __common_expr_7 * Decimal128(Some(100),20,0) AS ws_dev : DECIMAL
      duck.projection __common_expr_7 AS average : DECIMAL
      duck.projection (@t15::@c1 + @t15::@c2 + @t20::@c1) / Decimal128(Some(3),20,0) AS __common_expr_7 : DECIMAL
      duck.projection @t15::@c0 : VARCHAR
      duck.projection @t15::@c1 : DECIMAL
      duck.projection @t15::@c2 : DECIMAL
      duck.projection @t20::@c1 : DECIMAL
      duck.join inner Inner Join: ss_items.item_id = ws_items.item_id Filter: CAST(ss_items.ss_item_rev AS Decimal128(30, 15)) >= CAST(Float64(0.9) * CAST(ws_items.ws_item_rev AS Float64) AS Decimal128(30, 15)) AND CAST(ss_items.ss_item_rev AS Decimal128(30, 15)) <= CAST(Float64(1.1) * CAST(ws_items.ws_item_rev AS Float64) AS Decimal128(30, 15)) AND CAST(cs_items.cs_item_rev AS Decimal128(30, 15)) >= CAST(Float64(0.9) * CAST(ws_items.ws_item_rev AS Float64) AS Decimal128(30, 15)) AND CAST(cs_items.cs_item_rev AS Decimal128(30, 15)) <= CAST(Float64(1.1) * CAST(ws_items.ws_item_rev AS Float64) AS Decimal128(30, 15)) AND CAST(ws_items.ws_item_rev AS Decimal128(30, 15)) >= CAST(Float64(0.9) * CAST(ss_items.ss_item_rev AS Float64) AS Decimal128(30, 15)) AND CAST(ws_items.ws_item_rev AS Decimal128(30, 15)) <= CAST(Float64(1.1) * CAST(ss_items.ss_item_rev AS Float64) AS Decimal128(30, 15)) AND CAST(ws_items.ws_item_rev AS Decimal128(30, 15)) >= CAST(Float64(0.9) * CAST(cs_items.cs_item_rev AS Float64) AS Decimal128(30, 15)) AND CAST(ws_items.ws_item_rev AS Decimal128(30, 15)) <= CAST(Float64(1.1) * CAST(cs_items.cs_item_rev AS Float64) AS Decimal128(30, 15)) : VARCHAR
      tuples.return
    }
    dbq.result %34 [@out::@item_id,@out::@ss_item_rev,@out::@ss_dev,@out::@cs_item_rev,@out::@cs_dev,@out::@ws_item_rev,@out::@ws_dev,@out::@average] => ["item_id", "ss_item_rev", "ss_dev", "cs_item_rev", "cs_dev", "ws_item_rev", "ws_dev", "average"] {result_id = 0 : i32, workers = 8}
    return
  }
}
