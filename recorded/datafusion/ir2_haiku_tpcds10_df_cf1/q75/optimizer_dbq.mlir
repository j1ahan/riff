module {
  dbq.table @catalog_returns {columns = {cr_item_sk = INTEGER, cr_order_number = INTEGER, cr_return_amount = DECIMAL, cr_return_quantity = INTEGER}}
  dbq.table @catalog_sales {columns = {cs_ext_sales_price = DECIMAL, cs_item_sk = INTEGER, cs_order_number = INTEGER, cs_quantity = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_brand_id = INTEGER, i_category = VARCHAR, i_category_id = INTEGER, i_class_id = INTEGER, i_item_sk = INTEGER, i_manufact_id = INTEGER}}
  dbq.table @store_returns {columns = {sr_item_sk = INTEGER, sr_return_amt = DECIMAL, sr_return_quantity = INTEGER, sr_ticket_number = INTEGER}}
  dbq.table @store_sales {columns = {ss_ext_sales_price = DECIMAL, ss_item_sk = INTEGER, ss_quantity = INTEGER, ss_sold_date_sk = INTEGER, ss_ticket_number = INTEGER}}
  dbq.table @web_returns {columns = {wr_item_sk = INTEGER, wr_order_number = INTEGER, wr_return_amt = DECIMAL, wr_return_quantity = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = DECIMAL, ws_item_sk = INTEGER, ws_order_number = INTEGER, ws_quantity = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {table_identifier = "catalog_returns", total_rows = 1439749.0 : f64} strategy = full columns: {cr_item_sk => @catalog_returns::@cr_item_sk({type = INTEGER}), cr_order_number => @catalog_returns::@cr_order_number({type = INTEGER}), cr_return_amount => @catalog_returns::@cr_return_amount({type = DECIMAL}), cr_return_quantity => @catalog_returns::@cr_return_quantity({type = INTEGER})}
    %1 = dbq.scan  {table_identifier = "catalog_returns", total_rows = 1439749.0 : f64} strategy = full columns: {cr_item_sk => @catalog_returns_2::@cr_item_sk({type = INTEGER}), cr_order_number => @catalog_returns_2::@cr_order_number({type = INTEGER}), cr_return_amount => @catalog_returns_2::@cr_return_amount({type = DECIMAL}), cr_return_quantity => @catalog_returns_2::@cr_return_quantity({type = INTEGER})}
    %2 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_order_number => @catalog_sales::@cs_order_number({type = INTEGER}), cs_quantity => @catalog_sales::@cs_quantity({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_ext_sales_price => @catalog_sales_2::@cs_ext_sales_price({type = DECIMAL}), cs_item_sk => @catalog_sales_2::@cs_item_sk({type = INTEGER}), cs_order_number => @catalog_sales_2::@cs_order_number({type = INTEGER}), cs_quantity => @catalog_sales_2::@cs_quantity({type = INTEGER}), cs_sold_date_sk => @catalog_sales_2::@cs_sold_date_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["d_year = Int32(1999)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["d_year = Int32(1999)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["d_year = Int32(1999)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER}), d_year => @date_dim_3::@d_year({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["d_year = Int32(1998)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_4::@d_date_sk({type = INTEGER}), d_year => @date_dim_4::@d_year({type = INTEGER})}
    %8 = dbq.scan  {pushdown = ["d_year = Int32(1998)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_5::@d_date_sk({type = INTEGER}), d_year => @date_dim_5::@d_year({type = INTEGER})}
    %9 = dbq.scan  {pushdown = ["d_year = Int32(1998)"], rows = 364.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_6::@d_date_sk({type = INTEGER}), d_year => @date_dim_6::@d_year({type = INTEGER})}
    %10 = dbq.scan  {pushdown = ["i_category = Utf8('Home')"], rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item::@i_brand_id({type = INTEGER}), i_category => @item::@i_category({type = VARCHAR}), i_category_id => @item::@i_category_id({type = INTEGER}), i_class_id => @item::@i_class_id({type = INTEGER}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manufact_id => @item::@i_manufact_id({type = INTEGER})}
    %11 = dbq.scan  {pushdown = ["i_category = Utf8('Home')"], rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_2::@i_brand_id({type = INTEGER}), i_category => @item_2::@i_category({type = VARCHAR}), i_category_id => @item_2::@i_category_id({type = INTEGER}), i_class_id => @item_2::@i_class_id({type = INTEGER}), i_item_sk => @item_2::@i_item_sk({type = INTEGER}), i_manufact_id => @item_2::@i_manufact_id({type = INTEGER})}
    %12 = dbq.scan  {pushdown = ["i_category = Utf8('Home')"], rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_3::@i_brand_id({type = INTEGER}), i_category => @item_3::@i_category({type = VARCHAR}), i_category_id => @item_3::@i_category_id({type = INTEGER}), i_class_id => @item_3::@i_class_id({type = INTEGER}), i_item_sk => @item_3::@i_item_sk({type = INTEGER}), i_manufact_id => @item_3::@i_manufact_id({type = INTEGER})}
    %13 = dbq.scan  {pushdown = ["i_category = Utf8('Home')"], rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_4::@i_brand_id({type = INTEGER}), i_category => @item_4::@i_category({type = VARCHAR}), i_category_id => @item_4::@i_category_id({type = INTEGER}), i_class_id => @item_4::@i_class_id({type = INTEGER}), i_item_sk => @item_4::@i_item_sk({type = INTEGER}), i_manufact_id => @item_4::@i_manufact_id({type = INTEGER})}
    %14 = dbq.scan  {pushdown = ["i_category = Utf8('Home')"], rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_5::@i_brand_id({type = INTEGER}), i_category => @item_5::@i_category({type = VARCHAR}), i_category_id => @item_5::@i_category_id({type = INTEGER}), i_class_id => @item_5::@i_class_id({type = INTEGER}), i_item_sk => @item_5::@i_item_sk({type = INTEGER}), i_manufact_id => @item_5::@i_manufact_id({type = INTEGER})}
    %15 = dbq.scan  {pushdown = ["i_category = Utf8('Home')"], rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_6::@i_brand_id({type = INTEGER}), i_category => @item_6::@i_category({type = VARCHAR}), i_category_id => @item_6::@i_category_id({type = INTEGER}), i_class_id => @item_6::@i_class_id({type = INTEGER}), i_item_sk => @item_6::@i_item_sk({type = INTEGER}), i_manufact_id => @item_6::@i_manufact_id({type = INTEGER})}
    %16 = dbq.scan  {table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_item_sk => @store_returns::@sr_item_sk({type = INTEGER}), sr_return_amt => @store_returns::@sr_return_amt({type = DECIMAL}), sr_return_quantity => @store_returns::@sr_return_quantity({type = INTEGER}), sr_ticket_number => @store_returns::@sr_ticket_number({type = INTEGER})}
    %17 = dbq.scan  {table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_item_sk => @store_returns_2::@sr_item_sk({type = INTEGER}), sr_return_amt => @store_returns_2::@sr_return_amt({type = DECIMAL}), sr_return_quantity => @store_returns_2::@sr_return_quantity({type = INTEGER}), sr_ticket_number => @store_returns_2::@sr_ticket_number({type = INTEGER})}
    %18 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %19 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_ext_sales_price => @store_sales_2::@ss_ext_sales_price({type = DECIMAL}), ss_item_sk => @store_sales_2::@ss_item_sk({type = INTEGER}), ss_quantity => @store_sales_2::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales_2::@ss_sold_date_sk({type = INTEGER}), ss_ticket_number => @store_sales_2::@ss_ticket_number({type = INTEGER})}
    %20 = dbq.scan  {table_identifier = "web_returns", total_rows = 719217.0 : f64} strategy = full columns: {wr_item_sk => @web_returns::@wr_item_sk({type = INTEGER}), wr_order_number => @web_returns::@wr_order_number({type = INTEGER}), wr_return_amt => @web_returns::@wr_return_amt({type = DECIMAL}), wr_return_quantity => @web_returns::@wr_return_quantity({type = INTEGER})}
    %21 = dbq.scan  {table_identifier = "web_returns", total_rows = 719217.0 : f64} strategy = full columns: {wr_item_sk => @web_returns_2::@wr_item_sk({type = INTEGER}), wr_order_number => @web_returns_2::@wr_order_number({type = INTEGER}), wr_return_amt => @web_returns_2::@wr_return_amt({type = DECIMAL}), wr_return_quantity => @web_returns_2::@wr_return_quantity({type = INTEGER})}
    %22 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_order_number => @web_sales::@ws_order_number({type = INTEGER}), ws_quantity => @web_sales::@ws_quantity({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %23 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_sales_price => @web_sales_2::@ws_ext_sales_price({type = DECIMAL}), ws_item_sk => @web_sales_2::@ws_item_sk({type = INTEGER}), ws_order_number => @web_sales_2::@ws_order_number({type = INTEGER}), ws_quantity => @web_sales_2::@ws_quantity({type = INTEGER}), ws_sold_date_sk => @web_sales_2::@ws_sold_date_sk({type = INTEGER})}
    %24 = dbq.join inner %10, %2  on [@item::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2880252.0 : f64}
    %25 = dbq.join inner %4, %24  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 570098.0 : f64}
    %26 = dbq.fence %25 computes : [@t28::@c0({type = INTEGER}),@t28::@c1({type = INTEGER}),@t28::@c2({type = INTEGER}),@t28::@c3({type = DECIMAL}),@t28::@c4({type = INTEGER}),@t28::@c5({type = INTEGER}),@t28::@c6({type = INTEGER}),@t28::@c7({type = INTEGER}),@t28::@c8({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_sales::@cs_item_sk : INTEGER
      duck.projection @catalog_sales::@cs_order_number : INTEGER
      duck.projection @catalog_sales::@cs_quantity : INTEGER
      duck.projection @catalog_sales::@cs_ext_sales_price : DECIMAL
      duck.projection @item::@i_brand_id : INTEGER
      duck.projection @item::@i_class_id : INTEGER
      duck.projection @item::@i_category_id : INTEGER
      duck.projection @item::@i_manufact_id : INTEGER
      duck.projection @date_dim::@d_year : INTEGER
      tuples.return
    }
    %27 = dbq.fence %26, %0 computes : [@t25::@c0({type = INTEGER}),@t25::@c1({type = INTEGER}),@t25::@c2({type = INTEGER}),@t25::@c3({type = INTEGER}),@t25::@c4({type = INTEGER}),@t25::@c5({type = BIGINT}),@t25::@c6({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t28::@c8 : INTEGER
      duck.projection @t28::@c4 : INTEGER
      duck.projection @t28::@c5 : INTEGER
      duck.projection @t28::@c6 : INTEGER
      duck.projection @t28::@c7 : INTEGER
      duck.projection CAST(@t28::@c2 AS Int64) - coalesce(CAST(@catalog_returns::@cr_return_quantity AS Int64), Int64(0)) AS sales_cnt : BIGINT
      duck.projection @t28::@c3 - coalesce(CAST(@catalog_returns::@cr_return_amount AS Decimal128(30, 15)), Decimal128(Some(0),30,15)) AS sales_amt : DECIMAL
      duck.join left Left Join: catalog_sales.cs_order_number = catalog_returns.cr_order_number, catalog_sales.cs_item_sk = catalog_returns.cr_item_sk : VARCHAR
      tuples.return
    }
    %28 = dbq.join inner %11, %18  on [@item_2::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5760198.0 : f64}
    %29 = dbq.join inner %5, %28  on [@date_dim_2::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1147625.0 : f64}
    %30 = dbq.fence %29 computes : [@t31::@c0({type = INTEGER}),@t31::@c1({type = INTEGER}),@t31::@c2({type = INTEGER}),@t31::@c3({type = DECIMAL}),@t31::@c4({type = INTEGER}),@t31::@c5({type = INTEGER}),@t31::@c6({type = INTEGER}),@t31::@c7({type = INTEGER}),@t31::@c8({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales::@ss_item_sk : INTEGER
      duck.projection @store_sales::@ss_ticket_number : INTEGER
      duck.projection @store_sales::@ss_quantity : INTEGER
      duck.projection @store_sales::@ss_ext_sales_price : DECIMAL
      duck.projection @item_2::@i_brand_id : INTEGER
      duck.projection @item_2::@i_class_id : INTEGER
      duck.projection @item_2::@i_category_id : INTEGER
      duck.projection @item_2::@i_manufact_id : INTEGER
      duck.projection @date_dim_2::@d_year : INTEGER
      tuples.return
    }
    %31 = dbq.fence %30, %16 computes : [@t30::@c0({type = INTEGER}),@t30::@c1({type = INTEGER}),@t30::@c2({type = INTEGER}),@t30::@c3({type = INTEGER}),@t30::@c4({type = INTEGER}),@t30::@c5({type = BIGINT}),@t30::@c6({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t31::@c8 : INTEGER
      duck.projection @t31::@c4 : INTEGER
      duck.projection @t31::@c5 : INTEGER
      duck.projection @t31::@c6 : INTEGER
      duck.projection @t31::@c7 : INTEGER
      duck.projection CAST(@t31::@c2 AS Int64) - coalesce(CAST(@store_returns::@sr_return_quantity AS Int64), Int64(0)) AS sales_cnt : BIGINT
      duck.projection @t31::@c3 - coalesce(CAST(@store_returns::@sr_return_amt AS Decimal128(30, 15)), Decimal128(Some(0),30,15)) AS sales_amt : DECIMAL
      duck.join left Left Join: store_sales.ss_ticket_number = store_returns.sr_ticket_number, store_sales.ss_item_sk = store_returns.sr_item_sk : VARCHAR
      tuples.return
    }
    %32 = dbq.fence %27, %31 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %33 = dbq.join inner %12, %22  on [@item_3::@i_item_sk] = [@web_sales::@ws_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1439513.0 : f64}
    %34 = dbq.join inner %6, %33  on [@date_dim_3::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 286799.0 : f64}
    %35 = dbq.fence %34 computes : [@t33::@c0({type = INTEGER}),@t33::@c1({type = INTEGER}),@t33::@c2({type = INTEGER}),@t33::@c3({type = DECIMAL}),@t33::@c4({type = INTEGER}),@t33::@c5({type = INTEGER}),@t33::@c6({type = INTEGER}),@t33::@c7({type = INTEGER}),@t33::@c8({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_sales::@ws_item_sk : INTEGER
      duck.projection @web_sales::@ws_order_number : INTEGER
      duck.projection @web_sales::@ws_quantity : INTEGER
      duck.projection @web_sales::@ws_ext_sales_price : DECIMAL
      duck.projection @item_3::@i_brand_id : INTEGER
      duck.projection @item_3::@i_class_id : INTEGER
      duck.projection @item_3::@i_category_id : INTEGER
      duck.projection @item_3::@i_manufact_id : INTEGER
      duck.projection @date_dim_3::@d_year : INTEGER
      tuples.return
    }
    %36 = dbq.fence %35, %20 computes : [@t32::@c0({type = INTEGER}),@t32::@c1({type = INTEGER}),@t32::@c2({type = INTEGER}),@t32::@c3({type = INTEGER}),@t32::@c4({type = INTEGER}),@t32::@c5({type = BIGINT}),@t32::@c6({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t33::@c8 : INTEGER
      duck.projection @t33::@c4 : INTEGER
      duck.projection @t33::@c5 : INTEGER
      duck.projection @t33::@c6 : INTEGER
      duck.projection @t33::@c7 : INTEGER
      duck.projection CAST(@t33::@c2 AS Int64) - coalesce(CAST(@web_returns::@wr_return_quantity AS Int64), Int64(0)) AS sales_cnt : BIGINT
      duck.projection @t33::@c3 - coalesce(CAST(@web_returns::@wr_return_amt AS Decimal128(30, 15)), Decimal128(Some(0),30,15)) AS sales_amt : DECIMAL
      duck.join left Left Join: web_sales.ws_order_number = web_returns.wr_order_number, web_sales.ws_item_sk = web_returns.wr_item_sk : VARCHAR
      tuples.return
    }
    %37 = dbq.fence %32, %36 computes : [@t24::@c0({type = INTEGER}),@t24::@c1({type = INTEGER}),@t24::@c2({type = INTEGER}),@t24::@c3({type = INTEGER}),@t24::@c4({type = INTEGER}),@t24::@c5({type = BIGINT}),@t24::@c6({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: curr_yr : VARCHAR
      duck.subqueryalias SubqueryAlias: all_sales : VARCHAR
      duck.projection sales_detail.d_year : INTEGER
      duck.projection sales_detail.i_brand_id : INTEGER
      duck.projection sales_detail.i_class_id : INTEGER
      duck.projection sales_detail.i_category_id : INTEGER
      duck.projection sales_detail.i_manufact_id : INTEGER
      duck.projection sum(sales_detail.sales_cnt) AS sales_cnt : BIGINT
      duck.projection sum(sales_detail.sales_amt) AS sales_amt : DECIMAL
      duck.aggregate sales_detail.d_year : INTEGER
      duck.aggregate sales_detail.i_brand_id : INTEGER
      duck.aggregate sales_detail.i_class_id : INTEGER
      duck.aggregate sales_detail.i_category_id : INTEGER
      duck.aggregate sales_detail.i_manufact_id : INTEGER
      duck.aggregate sum(sales_detail.sales_cnt) : BIGINT
      duck.aggregate sum(sales_detail.sales_amt) : DECIMAL
      duck.subqueryalias SubqueryAlias: sales_detail : VARCHAR
      duck.aggregate d_year : INTEGER
      duck.aggregate i_brand_id : INTEGER
      duck.aggregate i_class_id : INTEGER
      duck.aggregate i_category_id : INTEGER
      duck.aggregate i_manufact_id : INTEGER
      duck.aggregate sales_cnt : BIGINT
      duck.aggregate sales_amt : DECIMAL
      duck.union Union : VARCHAR
      tuples.return
    }
    %38 = dbq.join inner %13, %3  on [@item_4::@i_item_sk] = [@catalog_sales_2::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2880252.0 : f64}
    %39 = dbq.join inner %7, %38  on [@date_dim_4::@d_date_sk] = [@catalog_sales_2::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 570098.0 : f64}
    %40 = dbq.fence %39 computes : [@t29::@c0({type = INTEGER}),@t29::@c1({type = INTEGER}),@t29::@c2({type = INTEGER}),@t29::@c3({type = DECIMAL}),@t29::@c4({type = INTEGER}),@t29::@c5({type = INTEGER}),@t29::@c6({type = INTEGER}),@t29::@c7({type = INTEGER}),@t29::@c8({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_sales_2::@cs_item_sk : INTEGER
      duck.projection @catalog_sales_2::@cs_order_number : INTEGER
      duck.projection @catalog_sales_2::@cs_quantity : INTEGER
      duck.projection @catalog_sales_2::@cs_ext_sales_price : DECIMAL
      duck.projection @item_4::@i_brand_id : INTEGER
      duck.projection @item_4::@i_class_id : INTEGER
      duck.projection @item_4::@i_category_id : INTEGER
      duck.projection @item_4::@i_manufact_id : INTEGER
      duck.projection @date_dim_4::@d_year : INTEGER
      tuples.return
    }
    %41 = dbq.fence %40, %1 computes : [@t27::@c0({type = INTEGER}),@t27::@c1({type = INTEGER}),@t27::@c2({type = INTEGER}),@t27::@c3({type = INTEGER}),@t27::@c4({type = INTEGER}),@t27::@c5({type = BIGINT}),@t27::@c6({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t29::@c8 : INTEGER
      duck.projection @t29::@c4 : INTEGER
      duck.projection @t29::@c5 : INTEGER
      duck.projection @t29::@c6 : INTEGER
      duck.projection @t29::@c7 : INTEGER
      duck.projection CAST(@t29::@c2 AS Int64) - coalesce(CAST(@catalog_returns_2::@cr_return_quantity AS Int64), Int64(0)) AS sales_cnt : BIGINT
      duck.projection @t29::@c3 - coalesce(CAST(@catalog_returns_2::@cr_return_amount AS Decimal128(30, 15)), Decimal128(Some(0),30,15)) AS sales_amt : DECIMAL
      duck.join left Left Join: catalog_sales.cs_order_number = catalog_returns.cr_order_number, catalog_sales.cs_item_sk = catalog_returns.cr_item_sk : VARCHAR
      tuples.return
    }
    %42 = dbq.join inner %14, %19  on [@item_5::@i_item_sk] = [@store_sales_2::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5760198.0 : f64}
    %43 = dbq.join inner %8, %42  on [@date_dim_5::@d_date_sk] = [@store_sales_2::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1147625.0 : f64}
    %44 = dbq.fence %43 computes : [@t35::@c0({type = INTEGER}),@t35::@c1({type = INTEGER}),@t35::@c2({type = INTEGER}),@t35::@c3({type = DECIMAL}),@t35::@c4({type = INTEGER}),@t35::@c5({type = INTEGER}),@t35::@c6({type = INTEGER}),@t35::@c7({type = INTEGER}),@t35::@c8({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales_2::@ss_item_sk : INTEGER
      duck.projection @store_sales_2::@ss_ticket_number : INTEGER
      duck.projection @store_sales_2::@ss_quantity : INTEGER
      duck.projection @store_sales_2::@ss_ext_sales_price : DECIMAL
      duck.projection @item_5::@i_brand_id : INTEGER
      duck.projection @item_5::@i_class_id : INTEGER
      duck.projection @item_5::@i_category_id : INTEGER
      duck.projection @item_5::@i_manufact_id : INTEGER
      duck.projection @date_dim_5::@d_year : INTEGER
      tuples.return
    }
    %45 = dbq.fence %44, %17 computes : [@t34::@c0({type = INTEGER}),@t34::@c1({type = INTEGER}),@t34::@c2({type = INTEGER}),@t34::@c3({type = INTEGER}),@t34::@c4({type = INTEGER}),@t34::@c5({type = BIGINT}),@t34::@c6({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t35::@c8 : INTEGER
      duck.projection @t35::@c4 : INTEGER
      duck.projection @t35::@c5 : INTEGER
      duck.projection @t35::@c6 : INTEGER
      duck.projection @t35::@c7 : INTEGER
      duck.projection CAST(@t35::@c2 AS Int64) - coalesce(CAST(@store_returns_2::@sr_return_quantity AS Int64), Int64(0)) AS sales_cnt : BIGINT
      duck.projection @t35::@c3 - coalesce(CAST(@store_returns_2::@sr_return_amt AS Decimal128(30, 15)), Decimal128(Some(0),30,15)) AS sales_amt : DECIMAL
      duck.join left Left Join: store_sales.ss_ticket_number = store_returns.sr_ticket_number, store_sales.ss_item_sk = store_returns.sr_item_sk : VARCHAR
      tuples.return
    }
    %46 = dbq.fence %41, %45 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %47 = dbq.join inner %15, %23  on [@item_6::@i_item_sk] = [@web_sales_2::@ws_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1439513.0 : f64}
    %48 = dbq.join inner %9, %47  on [@date_dim_6::@d_date_sk] = [@web_sales_2::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 286799.0 : f64}
    %49 = dbq.fence %48 computes : [@t37::@c0({type = INTEGER}),@t37::@c1({type = INTEGER}),@t37::@c2({type = INTEGER}),@t37::@c3({type = DECIMAL}),@t37::@c4({type = INTEGER}),@t37::@c5({type = INTEGER}),@t37::@c6({type = INTEGER}),@t37::@c7({type = INTEGER}),@t37::@c8({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_sales_2::@ws_item_sk : INTEGER
      duck.projection @web_sales_2::@ws_order_number : INTEGER
      duck.projection @web_sales_2::@ws_quantity : INTEGER
      duck.projection @web_sales_2::@ws_ext_sales_price : DECIMAL
      duck.projection @item_6::@i_brand_id : INTEGER
      duck.projection @item_6::@i_class_id : INTEGER
      duck.projection @item_6::@i_category_id : INTEGER
      duck.projection @item_6::@i_manufact_id : INTEGER
      duck.projection @date_dim_6::@d_year : INTEGER
      tuples.return
    }
    %50 = dbq.fence %49, %21 computes : [@t36::@c0({type = INTEGER}),@t36::@c1({type = INTEGER}),@t36::@c2({type = INTEGER}),@t36::@c3({type = INTEGER}),@t36::@c4({type = INTEGER}),@t36::@c5({type = BIGINT}),@t36::@c6({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t37::@c8 : INTEGER
      duck.projection @t37::@c4 : INTEGER
      duck.projection @t37::@c5 : INTEGER
      duck.projection @t37::@c6 : INTEGER
      duck.projection @t37::@c7 : INTEGER
      duck.projection CAST(@t37::@c2 AS Int64) - coalesce(CAST(@web_returns_2::@wr_return_quantity AS Int64), Int64(0)) AS sales_cnt : BIGINT
      duck.projection @t37::@c3 - coalesce(CAST(@web_returns_2::@wr_return_amt AS Decimal128(30, 15)), Decimal128(Some(0),30,15)) AS sales_amt : DECIMAL
      duck.join left Left Join: web_sales.ws_order_number = web_returns.wr_order_number, web_sales.ws_item_sk = web_returns.wr_item_sk : VARCHAR
      tuples.return
    }
    %51 = dbq.fence %46, %50 computes : [@t26::@c0({type = INTEGER}),@t26::@c1({type = INTEGER}),@t26::@c2({type = INTEGER}),@t26::@c3({type = INTEGER}),@t26::@c4({type = INTEGER}),@t26::@c5({type = BIGINT}),@t26::@c6({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: prev_yr : VARCHAR
      duck.subqueryalias SubqueryAlias: all_sales : VARCHAR
      duck.projection sales_detail.d_year : INTEGER
      duck.projection sales_detail.i_brand_id : INTEGER
      duck.projection sales_detail.i_class_id : INTEGER
      duck.projection sales_detail.i_category_id : INTEGER
      duck.projection sales_detail.i_manufact_id : INTEGER
      duck.projection sum(sales_detail.sales_cnt) AS sales_cnt : BIGINT
      duck.projection sum(sales_detail.sales_amt) AS sales_amt : DECIMAL
      duck.aggregate sales_detail.d_year : INTEGER
      duck.aggregate sales_detail.i_brand_id : INTEGER
      duck.aggregate sales_detail.i_class_id : INTEGER
      duck.aggregate sales_detail.i_category_id : INTEGER
      duck.aggregate sales_detail.i_manufact_id : INTEGER
      duck.aggregate sum(sales_detail.sales_cnt) : BIGINT
      duck.aggregate sum(sales_detail.sales_amt) : DECIMAL
      duck.subqueryalias SubqueryAlias: sales_detail : VARCHAR
      duck.aggregate d_year : INTEGER
      duck.aggregate i_brand_id : INTEGER
      duck.aggregate i_class_id : INTEGER
      duck.aggregate i_category_id : INTEGER
      duck.aggregate i_manufact_id : INTEGER
      duck.aggregate sales_cnt : BIGINT
      duck.aggregate sales_amt : DECIMAL
      duck.union Union : VARCHAR
      tuples.return
    }
    %52 = dbq.fence %37, %51 computes : [@out::@prev_year({type = INTEGER}),@out::@year({type = INTEGER}),@out::@i_brand_id({type = INTEGER}),@out::@i_class_id({type = INTEGER}),@out::@i_category_id({type = INTEGER}),@out::@i_manufact_id({type = INTEGER}),@out::@prev_yr_cnt({type = BIGINT}),@out::@curr_yr_cnt({type = BIGINT}),@out::@sales_cnt_diff({type = BIGINT}),@out::@sales_amt_diff({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: sales_cnt_diff ASC NULLS LAST, sales_amt_diff ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection @t26::@c0 AS prev_year : INTEGER
      duck.projection @t24::@c0 AS year : INTEGER
      duck.projection @t24::@c1 : INTEGER
      duck.projection @t24::@c2 : INTEGER
      duck.projection @t24::@c3 : INTEGER
      duck.projection @t24::@c4 : INTEGER
      duck.projection @t26::@c5 AS prev_yr_cnt : BIGINT
      duck.projection @t24::@c5 AS curr_yr_cnt : BIGINT
      duck.projection @t24::@c5 - @t26::@c5 AS sales_cnt_diff : BIGINT
      duck.projection @t24::@c6 - @t26::@c6 AS sales_amt_diff : DECIMAL
      duck.join inner Inner Join: curr_yr.i_brand_id = prev_yr.i_brand_id, curr_yr.i_class_id = prev_yr.i_class_id, curr_yr.i_category_id = prev_yr.i_category_id, curr_yr.i_manufact_id = prev_yr.i_manufact_id Filter: CAST(curr_yr.sales_cnt AS Decimal128(17, 2)) / CAST(prev_yr.sales_cnt AS Decimal128(17, 2)) < Decimal128(Some(900000),23,6) : VARCHAR
      tuples.return
    }
    dbq.result %52 [@out::@prev_year,@out::@year,@out::@i_brand_id,@out::@i_class_id,@out::@i_category_id,@out::@i_manufact_id,@out::@prev_yr_cnt,@out::@curr_yr_cnt,@out::@sales_cnt_diff,@out::@sales_amt_diff] => ["prev_year", "year", "i_brand_id", "i_class_id", "i_category_id", "i_manufact_id", "prev_yr_cnt", "curr_yr_cnt", "sales_cnt_diff", "sales_amt_diff"] {result_id = 0 : i32, workers = 8}
    return
  }
}
