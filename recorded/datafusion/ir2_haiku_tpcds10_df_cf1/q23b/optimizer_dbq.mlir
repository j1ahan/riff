module {
  dbq.table @catalog_sales {columns = {cs_bill_customer_sk = INTEGER, cs_item_sk = INTEGER, cs_list_price = DECIMAL, cs_quantity = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @customer {columns = {c_customer_sk = INTEGER, c_first_name = VARCHAR, c_last_name = VARCHAR}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_item_desc = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_item_sk = INTEGER, ss_quantity = INTEGER, ss_sales_price = DECIMAL, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_bill_customer_sk = INTEGER, ws_item_sk = INTEGER, ws_list_price = DECIMAL, ws_quantity = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = INTEGER}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_list_price => @catalog_sales::@cs_list_price({type = DECIMAL}), cs_quantity => @catalog_sales::@cs_quantity({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_customer_sk => @customer::@c_customer_sk({type = INTEGER}), c_first_name => @customer::@c_first_name({type = VARCHAR}), c_last_name => @customer::@c_last_name({type = VARCHAR})}
    %2 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_customer_sk => @customer_2::@c_customer_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_customer_sk => @customer_3::@c_customer_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_customer_sk => @customer_4::@c_customer_sk({type = INTEGER}), c_first_name => @customer_4::@c_first_name({type = VARCHAR}), c_last_name => @customer_4::@c_last_name({type = VARCHAR})}
    %5 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_customer_sk => @customer_5::@c_customer_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 500000.0 : f64, table_identifier = "customer", total_rows = 500000.0 : f64} strategy = full columns: {c_customer_sk => @customer_6::@c_customer_sk({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["(d_year = Int32(1999)) AND (d_moy = Int32(7))"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %8 = dbq.scan  {pushdown = ["d_year IN ([Int32(1999), Int32(2000), Int32(2001), Int32(2002)])"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_2::@d_date({type = DATE}), d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %9 = dbq.scan  {pushdown = ["d_year IN ([Int32(1999), Int32(2000), Int32(2001), Int32(2002)])"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER}), d_year => @date_dim_3::@d_year({type = INTEGER})}
    %10 = dbq.scan  {pushdown = ["(d_year = Int32(1999)) AND (d_moy = Int32(7))"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_4::@d_date_sk({type = INTEGER}), d_moy => @date_dim_4::@d_moy({type = INTEGER}), d_year => @date_dim_4::@d_year({type = INTEGER})}
    %11 = dbq.scan  {pushdown = ["d_year IN ([Int32(1999), Int32(2000), Int32(2001), Int32(2002)])"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_5::@d_date({type = DATE}), d_date_sk => @date_dim_5::@d_date_sk({type = INTEGER}), d_year => @date_dim_5::@d_year({type = INTEGER})}
    %12 = dbq.scan  {pushdown = ["d_year IN ([Int32(1999), Int32(2000), Int32(2001), Int32(2002)])"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_6::@d_date_sk({type = INTEGER}), d_year => @date_dim_6::@d_year({type = INTEGER})}
    %13 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_desc => @item::@i_item_desc({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %14 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_desc => @item_2::@i_item_desc({type = VARCHAR}), i_item_sk => @item_2::@i_item_sk({type = INTEGER})}
    %15 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %16 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales_2::@ss_customer_sk({type = INTEGER}), ss_quantity => @store_sales_2::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales_2::@ss_sales_price({type = DECIMAL})}
    %17 = dbq.scan  {pushdown = ["Boolean(true)"], rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales_3::@ss_customer_sk({type = INTEGER}), ss_quantity => @store_sales_3::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales_3::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales_3::@ss_sold_date_sk({type = INTEGER})}
    %18 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales_4::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales_4::@ss_sold_date_sk({type = INTEGER})}
    %19 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales_5::@ss_customer_sk({type = INTEGER}), ss_quantity => @store_sales_5::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales_5::@ss_sales_price({type = DECIMAL})}
    %20 = dbq.scan  {pushdown = ["Boolean(true)"], rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales_6::@ss_customer_sk({type = INTEGER}), ss_quantity => @store_sales_6::@ss_quantity({type = INTEGER}), ss_sales_price => @store_sales_6::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales_6::@ss_sold_date_sk({type = INTEGER})}
    %21 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_bill_customer_sk => @web_sales::@ws_bill_customer_sk({type = INTEGER}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_list_price => @web_sales::@ws_list_price({type = DECIMAL}), ws_quantity => @web_sales::@ws_quantity({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %22 = dbq.join inner %1, %0  on [@customer::@c_customer_sk] = [@catalog_sales::@cs_bill_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 14401261.0 : f64}
    %23 = dbq.join inner %7, %22  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 242761.0 : f64}
    %24 = dbq.fence %23 computes : [@t23::@c0({type = INTEGER}),@t23::@c1({type = INTEGER}),@t23::@c2({type = INTEGER}),@t23::@c3({type = DECIMAL}),@t23::@c4({type = VARCHAR}),@t23::@c5({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_sales::@cs_bill_customer_sk : INTEGER
      duck.projection @catalog_sales::@cs_item_sk : INTEGER
      duck.projection @catalog_sales::@cs_quantity : INTEGER
      duck.projection @catalog_sales::@cs_list_price : DECIMAL
      duck.projection @customer::@c_first_name : VARCHAR
      duck.projection @customer::@c_last_name : VARCHAR
      tuples.return
    }
    %25 = dbq.join inner %8, %15  on [@date_dim_2::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %26 = dbq.join inner %13, %25  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %27 = dbq.fence %26 computes : [@t34::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_1 : VARCHAR
      duck.subqueryalias SubqueryAlias: frequent_ss_items : VARCHAR
      duck.projection item.i_item_sk AS item_sk : INTEGER
      duck.filter Filter: count(Int64(1)) > Int64(4) : VARCHAR
      duck.projection item.i_item_sk : INTEGER
      duck.projection count(Int64(1)) : BIGINT
      duck.aggregate substr(@item::@i_item_desc, Int64(1), Int64(30)) : VARCHAR
      duck.aggregate @item::@i_item_sk : INTEGER
      duck.aggregate @date_dim_2::@d_date : DATE
      duck.aggregate count(Int64(1)) : BIGINT
      duck.projection @date_dim_2::@d_date : DATE
      duck.projection @item::@i_item_sk : INTEGER
      duck.projection @item::@i_item_desc : VARCHAR
      tuples.return
    }
    %28 = dbq.fence %24, %27 computes : [@t24::@c0({type = INTEGER}),@t24::@c1({type = INTEGER}),@t24::@c2({type = DECIMAL}),@t24::@c3({type = VARCHAR}),@t24::@c4({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t23::@c0 : INTEGER
      duck.projection @t23::@c2 : INTEGER
      duck.projection @t23::@c3 : DECIMAL
      duck.projection @t23::@c4 : VARCHAR
      duck.projection @t23::@c5 : VARCHAR
      duck.join leftsemi LeftSemi Join: catalog_sales.cs_item_sk = __correlated_sq_1.item_sk : VARCHAR
      tuples.return
    }
    %29 = dbq.join inner %2, %16  on [@customer_2::@c_customer_sk] = [@store_sales_2::@ss_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %30 = dbq.fence %29 computes : [@t26::@c0({type = INTEGER}),@t26::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @customer_2::@c_customer_sk : INTEGER
      duck.aggregate sum(CAST(@store_sales_2::@ss_quantity AS Decimal128(10, 0)) * @store_sales_2::@ss_sales_price) : DECIMAL
      duck.projection @store_sales_2::@ss_quantity : INTEGER
      duck.projection @store_sales_2::@ss_sales_price : DECIMAL
      duck.projection @customer_2::@c_customer_sk : INTEGER
      tuples.return
    }
    %31 = dbq.join inner %3, %17  on [@customer_3::@c_customer_sk] = [@store_sales_3::@ss_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %32 = dbq.join inner %9, %31  on [@date_dim_3::@d_date_sk] = [@store_sales_3::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %33 = dbq.fence %32 computes : [@t27::@c0({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_5 : VARCHAR
      duck.projection CAST(max_store_sales.tpcds_cmax AS Float64) : DOUBLE
      duck.subqueryalias SubqueryAlias: max_store_sales : VARCHAR
      duck.projection max(x.csales) AS tpcds_cmax : DECIMAL
      duck.aggregate max(x.csales) : DECIMAL
      duck.subqueryalias SubqueryAlias: x : VARCHAR
      duck.projection sum(store_sales.ss_quantity * store_sales.ss_sales_price) AS csales : DECIMAL
      duck.aggregate @customer_3::@c_customer_sk : INTEGER
      duck.aggregate sum(CAST(@store_sales_3::@ss_quantity AS Decimal128(10, 0)) * @store_sales_3::@ss_sales_price) : DECIMAL
      duck.projection @store_sales_3::@ss_quantity : INTEGER
      duck.projection @store_sales_3::@ss_sales_price : DECIMAL
      duck.projection @customer_3::@c_customer_sk : INTEGER
      tuples.return
    }
    %34 = dbq.fence %30, %33 computes : [@t25::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_2 : VARCHAR
      duck.subqueryalias SubqueryAlias: best_ss_customer : VARCHAR
      duck.projection @t26::@c0 : INTEGER
      duck.filter Filter: CAST(sum(store_sales.ss_quantity * store_sales.ss_sales_price) AS Decimal128(38, 15)) > CAST(Float64(0.95) * __scalar_sq_5.max_store_sales.tpcds_cmax AS Decimal128(38, 15)) : VARCHAR
      duck.join left Left Join:  : VARCHAR
      tuples.return
    }
    %35 = dbq.fence %28, %34 computes : [@t22::@c0({type = VARCHAR}),@t22::@c1({type = VARCHAR}),@t22::@c2({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection customer.c_last_name : VARCHAR
      duck.projection customer.c_first_name : VARCHAR
      duck.projection sum(catalog_sales.cs_quantity * catalog_sales.cs_list_price) AS sales : DECIMAL
      duck.aggregate @t24::@c4 : VARCHAR
      duck.aggregate @t24::@c3 : VARCHAR
      duck.aggregate sum(CAST(@t24::@c1 AS Decimal128(10, 0)) * @t24::@c2) : DECIMAL
      duck.projection @t24::@c1 : INTEGER
      duck.projection @t24::@c2 : DECIMAL
      duck.projection @t24::@c3 : VARCHAR
      duck.projection @t24::@c4 : VARCHAR
      duck.join leftsemi LeftSemi Join: catalog_sales.cs_bill_customer_sk = __correlated_sq_2.c_customer_sk : VARCHAR
      tuples.return
    }
    %36 = dbq.join inner %4, %21  on [@customer_4::@c_customer_sk] = [@web_sales::@ws_bill_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7197566.0 : f64}
    %37 = dbq.join inner %10, %36  on [@date_dim_4::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 122126.0 : f64}
    %38 = dbq.fence %37 computes : [@t30::@c0({type = INTEGER}),@t30::@c1({type = INTEGER}),@t30::@c2({type = INTEGER}),@t30::@c3({type = DECIMAL}),@t30::@c4({type = VARCHAR}),@t30::@c5({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_sales::@ws_item_sk : INTEGER
      duck.projection @web_sales::@ws_bill_customer_sk : INTEGER
      duck.projection @web_sales::@ws_quantity : INTEGER
      duck.projection @web_sales::@ws_list_price : DECIMAL
      duck.projection @customer_4::@c_first_name : VARCHAR
      duck.projection @customer_4::@c_last_name : VARCHAR
      tuples.return
    }
    %39 = dbq.join inner %11, %18  on [@date_dim_5::@d_date_sk] = [@store_sales_4::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %40 = dbq.join inner %14, %39  on [@item_2::@i_item_sk] = [@store_sales_4::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %41 = dbq.fence %40 computes : [@t35::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_3 : VARCHAR
      duck.subqueryalias SubqueryAlias: frequent_ss_items : VARCHAR
      duck.projection item.i_item_sk AS item_sk : INTEGER
      duck.filter Filter: count(Int64(1)) > Int64(4) : VARCHAR
      duck.projection item.i_item_sk : INTEGER
      duck.projection count(Int64(1)) : BIGINT
      duck.aggregate substr(@item_2::@i_item_desc, Int64(1), Int64(30)) : VARCHAR
      duck.aggregate @item_2::@i_item_sk : INTEGER
      duck.aggregate @date_dim_5::@d_date : DATE
      duck.aggregate count(Int64(1)) : BIGINT
      duck.projection @date_dim_5::@d_date : DATE
      duck.projection @item_2::@i_item_sk : INTEGER
      duck.projection @item_2::@i_item_desc : VARCHAR
      tuples.return
    }
    %42 = dbq.fence %38, %41 computes : [@t29::@c0({type = INTEGER}),@t29::@c1({type = INTEGER}),@t29::@c2({type = DECIMAL}),@t29::@c3({type = VARCHAR}),@t29::@c4({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t30::@c1 : INTEGER
      duck.projection @t30::@c2 : INTEGER
      duck.projection @t30::@c3 : DECIMAL
      duck.projection @t30::@c4 : VARCHAR
      duck.projection @t30::@c5 : VARCHAR
      duck.join leftsemi LeftSemi Join: web_sales.ws_item_sk = __correlated_sq_3.item_sk : VARCHAR
      tuples.return
    }
    %43 = dbq.join inner %5, %19  on [@customer_5::@c_customer_sk] = [@store_sales_5::@ss_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %44 = dbq.fence %43 computes : [@t32::@c0({type = INTEGER}),@t32::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @customer_5::@c_customer_sk : INTEGER
      duck.aggregate sum(CAST(@store_sales_5::@ss_quantity AS Decimal128(10, 0)) * @store_sales_5::@ss_sales_price) : DECIMAL
      duck.projection @store_sales_5::@ss_quantity : INTEGER
      duck.projection @store_sales_5::@ss_sales_price : DECIMAL
      duck.projection @customer_5::@c_customer_sk : INTEGER
      tuples.return
    }
    %45 = dbq.join inner %6, %20  on [@customer_6::@c_customer_sk] = [@store_sales_6::@ss_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %46 = dbq.join inner %12, %45  on [@date_dim_6::@d_date_sk] = [@store_sales_6::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %47 = dbq.fence %46 computes : [@t33::@c0({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_6 : VARCHAR
      duck.projection CAST(max_store_sales.tpcds_cmax AS Float64) : DOUBLE
      duck.subqueryalias SubqueryAlias: max_store_sales : VARCHAR
      duck.projection max(x.csales) AS tpcds_cmax : DECIMAL
      duck.aggregate max(x.csales) : DECIMAL
      duck.subqueryalias SubqueryAlias: x : VARCHAR
      duck.projection sum(store_sales.ss_quantity * store_sales.ss_sales_price) AS csales : DECIMAL
      duck.aggregate @customer_6::@c_customer_sk : INTEGER
      duck.aggregate sum(CAST(@store_sales_6::@ss_quantity AS Decimal128(10, 0)) * @store_sales_6::@ss_sales_price) : DECIMAL
      duck.projection @store_sales_6::@ss_quantity : INTEGER
      duck.projection @store_sales_6::@ss_sales_price : DECIMAL
      duck.projection @customer_6::@c_customer_sk : INTEGER
      tuples.return
    }
    %48 = dbq.fence %44, %47 computes : [@t31::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_4 : VARCHAR
      duck.subqueryalias SubqueryAlias: best_ss_customer : VARCHAR
      duck.projection @t32::@c0 : INTEGER
      duck.filter Filter: CAST(sum(store_sales.ss_quantity * store_sales.ss_sales_price) AS Decimal128(38, 15)) > CAST(Float64(0.95) * __scalar_sq_6.max_store_sales.tpcds_cmax AS Decimal128(38, 15)) : VARCHAR
      duck.join left Left Join:  : VARCHAR
      tuples.return
    }
    %49 = dbq.fence %42, %48 computes : [@t28::@c0({type = VARCHAR}),@t28::@c1({type = VARCHAR}),@t28::@c2({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection customer.c_last_name : VARCHAR
      duck.projection customer.c_first_name : VARCHAR
      duck.projection sum(web_sales.ws_quantity * web_sales.ws_list_price) AS sales : DECIMAL
      duck.aggregate @t29::@c4 : VARCHAR
      duck.aggregate @t29::@c3 : VARCHAR
      duck.aggregate sum(CAST(@t29::@c1 AS Decimal128(10, 0)) * @t29::@c2) : DECIMAL
      duck.projection @t29::@c1 : INTEGER
      duck.projection @t29::@c2 : DECIMAL
      duck.projection @t29::@c3 : VARCHAR
      duck.projection @t29::@c4 : VARCHAR
      duck.join leftsemi LeftSemi Join: web_sales.ws_bill_customer_sk = __correlated_sq_4.c_customer_sk : VARCHAR
      tuples.return
    }
    %50 = dbq.fence %35, %49 computes : [@out::@c({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: y.c_last_name ASC NULLS LAST, y.c_first_name ASC NULLS LAST, y.sales ASC NULLS LAST, fetch=100 : VARCHAR
      duck.subqueryalias SubqueryAlias: y : VARCHAR
      duck.union Union : VARCHAR
      tuples.return
    }
    dbq.result %50 [@out::@c] => ["c"] {result_id = 0 : i32, workers = 8}
    return
  }
}
