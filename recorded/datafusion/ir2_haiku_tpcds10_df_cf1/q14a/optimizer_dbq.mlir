module {
  dbq.table @catalog_sales {columns = {cs_item_sk = INTEGER, cs_list_price = DECIMAL, cs_quantity = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_brand_id = INTEGER, i_category_id = INTEGER, i_class_id = INTEGER, i_item_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_item_sk = INTEGER, ss_list_price = DECIMAL, ss_quantity = INTEGER, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_item_sk = INTEGER, ws_list_price = DECIMAL, ws_quantity = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_list_price => @catalog_sales_2::@cs_list_price({type = DECIMAL}), cs_quantity => @catalog_sales_2::@cs_quantity({type = INTEGER}), cs_sold_date_sk => @catalog_sales_2::@cs_sold_date_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["Boolean(true)"], rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_item_sk => @catalog_sales_3::@cs_item_sk({type = INTEGER}), cs_list_price => @catalog_sales_3::@cs_list_price({type = DECIMAL}), cs_quantity => @catalog_sales_3::@cs_quantity({type = INTEGER}), cs_sold_date_sk => @catalog_sales_3::@cs_sold_date_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_item_sk => @catalog_sales_4::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales_4::@cs_sold_date_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_list_price => @catalog_sales_5::@cs_list_price({type = DECIMAL}), cs_quantity => @catalog_sales_5::@cs_quantity({type = INTEGER}), cs_sold_date_sk => @catalog_sales_5::@cs_sold_date_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_item_sk => @catalog_sales_6::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales_6::@cs_sold_date_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_list_price => @catalog_sales_7::@cs_list_price({type = DECIMAL}), cs_quantity => @catalog_sales_7::@cs_quantity({type = INTEGER}), cs_sold_date_sk => @catalog_sales_7::@cs_sold_date_sk({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d1::@d_date_sk({type = INTEGER}), d_year => @d1::@d_year({type = INTEGER})}
    %8 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d1_2::@d_date_sk({type = INTEGER}), d_year => @d1_2::@d_year({type = INTEGER})}
    %9 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d1_3::@d_date_sk({type = INTEGER}), d_year => @d1_3::@d_year({type = INTEGER})}
    %10 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d2::@d_date_sk({type = INTEGER}), d_year => @d2::@d_year({type = INTEGER})}
    %11 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d2_2::@d_date_sk({type = INTEGER}), d_year => @d2_2::@d_year({type = INTEGER})}
    %12 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d2_3::@d_date_sk({type = INTEGER}), d_year => @d2_3::@d_year({type = INTEGER})}
    %13 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d3::@d_date_sk({type = INTEGER}), d_year => @d3::@d_year({type = INTEGER})}
    %14 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d3_2::@d_date_sk({type = INTEGER}), d_year => @d3_2::@d_year({type = INTEGER})}
    %15 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d3_3::@d_date_sk({type = INTEGER}), d_year => @d3_3::@d_year({type = INTEGER})}
    %16 = dbq.scan  {pushdown = ["(d_year = Int32(2000)) AND (d_moy = Int32(11))"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %17 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_10::@d_date_sk({type = INTEGER}), d_year => @date_dim_10::@d_year({type = INTEGER})}
    %18 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_11::@d_date_sk({type = INTEGER}), d_year => @date_dim_11::@d_year({type = INTEGER})}
    %19 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_12::@d_date_sk({type = INTEGER}), d_year => @date_dim_12::@d_year({type = INTEGER})}
    %20 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %21 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER}), d_year => @date_dim_3::@d_year({type = INTEGER})}
    %22 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_4::@d_date_sk({type = INTEGER}), d_year => @date_dim_4::@d_year({type = INTEGER})}
    %23 = dbq.scan  {pushdown = ["(d_year = Int32(2000)) AND (d_moy = Int32(11))"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_5::@d_date_sk({type = INTEGER}), d_moy => @date_dim_5::@d_moy({type = INTEGER}), d_year => @date_dim_5::@d_year({type = INTEGER})}
    %24 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_6::@d_date_sk({type = INTEGER}), d_year => @date_dim_6::@d_year({type = INTEGER})}
    %25 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_7::@d_date_sk({type = INTEGER}), d_year => @date_dim_7::@d_year({type = INTEGER})}
    %26 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_8::@d_date_sk({type = INTEGER}), d_year => @date_dim_8::@d_year({type = INTEGER})}
    %27 = dbq.scan  {pushdown = ["(d_year = Int32(2000)) AND (d_moy = Int32(11))"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_9::@d_date_sk({type = INTEGER}), d_moy => @date_dim_9::@d_moy({type = INTEGER}), d_year => @date_dim_9::@d_year({type = INTEGER})}
    %28 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @ics::@i_brand_id({type = INTEGER}), i_category_id => @ics::@i_category_id({type = INTEGER}), i_class_id => @ics::@i_class_id({type = INTEGER}), i_item_sk => @ics::@i_item_sk({type = INTEGER})}
    %29 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @ics_2::@i_brand_id({type = INTEGER}), i_category_id => @ics_2::@i_category_id({type = INTEGER}), i_class_id => @ics_2::@i_class_id({type = INTEGER}), i_item_sk => @ics_2::@i_item_sk({type = INTEGER})}
    %30 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @ics_3::@i_brand_id({type = INTEGER}), i_category_id => @ics_3::@i_category_id({type = INTEGER}), i_class_id => @ics_3::@i_class_id({type = INTEGER}), i_item_sk => @ics_3::@i_item_sk({type = INTEGER})}
    %31 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @iss::@i_brand_id({type = INTEGER}), i_category_id => @iss::@i_category_id({type = INTEGER}), i_class_id => @iss::@i_class_id({type = INTEGER}), i_item_sk => @iss::@i_item_sk({type = INTEGER})}
    %32 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @iss_2::@i_brand_id({type = INTEGER}), i_category_id => @iss_2::@i_category_id({type = INTEGER}), i_class_id => @iss_2::@i_class_id({type = INTEGER}), i_item_sk => @iss_2::@i_item_sk({type = INTEGER})}
    %33 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @iss_3::@i_brand_id({type = INTEGER}), i_category_id => @iss_3::@i_category_id({type = INTEGER}), i_class_id => @iss_3::@i_class_id({type = INTEGER}), i_item_sk => @iss_3::@i_item_sk({type = INTEGER})}
    %34 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item::@i_brand_id({type = INTEGER}), i_category_id => @item::@i_category_id({type = INTEGER}), i_class_id => @item::@i_class_id({type = INTEGER}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %35 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_2::@i_brand_id({type = INTEGER}), i_category_id => @item_2::@i_category_id({type = INTEGER}), i_class_id => @item_2::@i_class_id({type = INTEGER}), i_item_sk => @item_2::@i_item_sk({type = INTEGER})}
    %36 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_3::@i_brand_id({type = INTEGER}), i_category_id => @item_3::@i_category_id({type = INTEGER}), i_class_id => @item_3::@i_class_id({type = INTEGER}), i_item_sk => @item_3::@i_item_sk({type = INTEGER})}
    %37 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_4::@i_brand_id({type = INTEGER}), i_category_id => @item_4::@i_category_id({type = INTEGER}), i_class_id => @item_4::@i_class_id({type = INTEGER}), i_item_sk => @item_4::@i_item_sk({type = INTEGER})}
    %38 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_5::@i_brand_id({type = INTEGER}), i_category_id => @item_5::@i_category_id({type = INTEGER}), i_class_id => @item_5::@i_class_id({type = INTEGER}), i_item_sk => @item_5::@i_item_sk({type = INTEGER})}
    %39 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_6::@i_brand_id({type = INTEGER}), i_category_id => @item_6::@i_category_id({type = INTEGER}), i_class_id => @item_6::@i_class_id({type = INTEGER}), i_item_sk => @item_6::@i_item_sk({type = INTEGER})}
    %40 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @iws::@i_brand_id({type = INTEGER}), i_category_id => @iws::@i_category_id({type = INTEGER}), i_class_id => @iws::@i_class_id({type = INTEGER}), i_item_sk => @iws::@i_item_sk({type = INTEGER})}
    %41 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @iws_2::@i_brand_id({type = INTEGER}), i_category_id => @iws_2::@i_category_id({type = INTEGER}), i_class_id => @iws_2::@i_class_id({type = INTEGER}), i_item_sk => @iws_2::@i_item_sk({type = INTEGER})}
    %42 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @iws_3::@i_brand_id({type = INTEGER}), i_category_id => @iws_3::@i_category_id({type = INTEGER}), i_class_id => @iws_3::@i_class_id({type = INTEGER}), i_item_sk => @iws_3::@i_item_sk({type = INTEGER})}
    %43 = dbq.scan  {pushdown = ["Boolean(true)"], rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_list_price => @store_sales::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %44 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales_2::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales_2::@ss_sold_date_sk({type = INTEGER})}
    %45 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_list_price => @store_sales_3::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales_3::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales_3::@ss_sold_date_sk({type = INTEGER})}
    %46 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales_4::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales_4::@ss_sold_date_sk({type = INTEGER})}
    %47 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_list_price => @store_sales_5::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales_5::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales_5::@ss_sold_date_sk({type = INTEGER})}
    %48 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales_6::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales_6::@ss_sold_date_sk({type = INTEGER})}
    %49 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_list_price => @store_sales_7::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales_7::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales_7::@ss_sold_date_sk({type = INTEGER})}
    %50 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %51 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_list_price => @web_sales_2::@ws_list_price({type = DECIMAL}), ws_quantity => @web_sales_2::@ws_quantity({type = INTEGER}), ws_sold_date_sk => @web_sales_2::@ws_sold_date_sk({type = INTEGER})}
    %52 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_item_sk => @web_sales_3::@ws_item_sk({type = INTEGER}), ws_sold_date_sk => @web_sales_3::@ws_sold_date_sk({type = INTEGER})}
    %53 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_list_price => @web_sales_4::@ws_list_price({type = DECIMAL}), ws_quantity => @web_sales_4::@ws_quantity({type = INTEGER}), ws_sold_date_sk => @web_sales_4::@ws_sold_date_sk({type = INTEGER})}
    %54 = dbq.scan  {pushdown = ["Boolean(true)"], rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_item_sk => @web_sales_5::@ws_item_sk({type = INTEGER}), ws_list_price => @web_sales_5::@ws_list_price({type = DECIMAL}), ws_quantity => @web_sales_5::@ws_quantity({type = INTEGER}), ws_sold_date_sk => @web_sales_5::@ws_sold_date_sk({type = INTEGER})}
    %55 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_item_sk => @web_sales_6::@ws_item_sk({type = INTEGER}), ws_sold_date_sk => @web_sales_6::@ws_sold_date_sk({type = INTEGER})}
    %56 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_list_price => @web_sales_7::@ws_list_price({type = DECIMAL}), ws_quantity => @web_sales_7::@ws_quantity({type = INTEGER}), ws_sold_date_sk => @web_sales_7::@ws_sold_date_sk({type = INTEGER})}
    %57 = dbq.join inner %34, %43  on [@item::@i_item_sk] = [@store_sales::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %58 = dbq.join inner %16, %57  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 488686.0 : f64}
    %59 = dbq.fence %58 computes : [@t88::@c0({type = INTEGER}),@t88::@c1({type = INTEGER}),@t88::@c2({type = DECIMAL}),@t88::@c3({type = INTEGER}),@t88::@c4({type = INTEGER}),@t88::@c5({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales::@ss_item_sk : INTEGER
      duck.projection @store_sales::@ss_quantity : INTEGER
      duck.projection @store_sales::@ss_list_price : DECIMAL
      duck.projection @item::@i_brand_id : INTEGER
      duck.projection @item::@i_class_id : INTEGER
      duck.projection @item::@i_category_id : INTEGER
      tuples.return
    }
    %60 = dbq.join inner %31, %44  on [@iss::@i_item_sk] = [@store_sales_2::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %61 = dbq.join inner %7, %60  on [@d1::@d_date_sk] = [@store_sales_2::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 17198621.0 : f64}
    %62 = dbq.fence %61 computes : [@t82::@c0({type = INTEGER}),@t82::@c1({type = INTEGER}),@t82::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate brand_id : INTEGER
      duck.aggregate class_id : INTEGER
      duck.aggregate category_id : INTEGER
      duck.projection @iss::@i_brand_id AS brand_id : INTEGER
      duck.projection @iss::@i_class_id AS class_id : INTEGER
      duck.projection @iss::@i_category_id AS category_id : INTEGER
      tuples.return
    }
    %63 = dbq.join inner %28, %0  on [@ics::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 14401261.0 : f64}
    %64 = dbq.join inner %10, %63  on [@d2::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8543651.0 : f64}
    %65 = dbq.fence %64 computes : [@t62::@c0({type = INTEGER}),@t62::@c1({type = INTEGER}),@t62::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @ics::@i_brand_id : INTEGER
      duck.projection @ics::@i_class_id : INTEGER
      duck.projection @ics::@i_category_id : INTEGER
      tuples.return
    }
    %66 = dbq.fence %62, %65 computes : [@t61::@c0({type = INTEGER}),@t61::@c1({type = INTEGER}),@t61::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @t82::@c0 : INTEGER
      duck.aggregate @t82::@c1 : INTEGER
      duck.aggregate @t82::@c2 : INTEGER
      duck.join leftsemi LeftSemi Join: brand_id = ics.i_brand_id, class_id = ics.i_class_id, category_id = ics.i_category_id : VARCHAR
      tuples.return
    }
    %67 = dbq.join inner %40, %50  on [@iws::@i_item_sk] = [@web_sales::@ws_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7197566.0 : f64}
    %68 = dbq.join inner %13, %67  on [@d3::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4298053.0 : f64}
    %69 = dbq.fence %68 computes : [@t85::@c0({type = INTEGER}),@t85::@c1({type = INTEGER}),@t85::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @iws::@i_brand_id : INTEGER
      duck.projection @iws::@i_class_id : INTEGER
      duck.projection @iws::@i_category_id : INTEGER
      tuples.return
    }
    %70 = dbq.fence %66, %69 computes : [@t60::@c0({type = INTEGER}),@t60::@c1({type = INTEGER}),@t60::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: x : VARCHAR
      duck.join leftsemi LeftSemi Join: brand_id = iws.i_brand_id, class_id = iws.i_class_id, category_id = iws.i_category_id : VARCHAR
      tuples.return
    } attributes {rows = 17198621.0 : f64}
    %71 = dbq.join inner %35, %70  on [@item_2::@i_brand_id,@item_2::@i_class_id,@item_2::@i_category_id] = [@t60::@c0,@t60::@c1,@t60::@c2] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8]}
    %72 = dbq.fence %71 computes : [@t59::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_1 : VARCHAR
      duck.subqueryalias SubqueryAlias: cross_items : VARCHAR
      duck.projection @item_2::@i_item_sk AS ss_item_sk : INTEGER
      tuples.return
    }
    %73 = dbq.fence %59, %72 computes : [@t58::@c0({type = INTEGER}),@t58::@c1({type = INTEGER}),@t58::@c2({type = INTEGER}),@t58::@c3({type = DECIMAL}),@t58::@c4({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @t88::@c3 : INTEGER
      duck.aggregate @t88::@c4 : INTEGER
      duck.aggregate @t88::@c5 : INTEGER
      duck.aggregate sum(CAST(@t88::@c1 AS Decimal128(10, 0)) * @t88::@c2) : DECIMAL
      duck.aggregate count(Int64(1)) : BIGINT
      duck.projection @t88::@c1 : INTEGER
      duck.projection @t88::@c2 : DECIMAL
      duck.projection @t88::@c3 : INTEGER
      duck.projection @t88::@c4 : INTEGER
      duck.projection @t88::@c5 : INTEGER
      duck.join leftsemi LeftSemi Join: store_sales.ss_item_sk = __correlated_sq_1.ss_item_sk : VARCHAR
      tuples.return
    }
    %74 = dbq.join inner %20, %45  on [@date_dim_2::@d_date_sk] = [@store_sales_3::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 17198621.0 : f64}
    %75 = dbq.fence %74 computes : [@t91::@c0({type = INTEGER}),@t91::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales_3::@ss_quantity AS quantity : INTEGER
      duck.projection @store_sales_3::@ss_list_price AS list_price : DECIMAL
      tuples.return
    }
    %76 = dbq.join inner %21, %1  on [@date_dim_3::@d_date_sk] = [@catalog_sales_2::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8543651.0 : f64}
    %77 = dbq.fence %76 computes : [@t64::@c0({type = INTEGER}),@t64::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_sales_2::@cs_quantity AS quantity : INTEGER
      duck.projection @catalog_sales_2::@cs_list_price AS list_price : DECIMAL
      tuples.return
    }
    %78 = dbq.fence %75, %77 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %79 = dbq.join inner %22, %51  on [@date_dim_4::@d_date_sk] = [@web_sales_2::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4298053.0 : f64}
    %80 = dbq.fence %79 computes : [@t92::@c0({type = INTEGER}),@t92::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_sales_2::@ws_quantity AS quantity : INTEGER
      duck.projection @web_sales_2::@ws_list_price AS list_price : DECIMAL
      tuples.return
    }
    %81 = dbq.fence %78, %80 computes : [@t63::@c0({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_4 : VARCHAR
      duck.projection CAST(avg_sales.average_sales AS Decimal128(32, 6)) : DECIMAL
      duck.subqueryalias SubqueryAlias: avg_sales : VARCHAR
      duck.projection avg(x.quantity * x.list_price) AS average_sales : DECIMAL
      duck.aggregate avg(CAST(x.quantity AS Decimal128(10, 0)) * x.list_price) : DECIMAL
      duck.subqueryalias SubqueryAlias: x : VARCHAR
      duck.union Union : VARCHAR
      tuples.return
    }
    %82 = dbq.fence %73, %81 computes : [@t57::@c0({type = VARCHAR}),@t57::@c1({type = INTEGER}),@t57::@c2({type = INTEGER}),@t57::@c3({type = INTEGER}),@t57::@c4({type = DECIMAL}),@t57::@c5({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection Utf8('store') AS channel : VARCHAR
      duck.projection @t58::@c0 : INTEGER
      duck.projection @t58::@c1 : INTEGER
      duck.projection @t58::@c2 : INTEGER
      duck.projection @t58::@c3 AS sales : DECIMAL
      duck.projection @t58::@c4 AS count(*) AS number_sales : BIGINT
      duck.join inner Inner Join:  Filter: CAST(sum(store_sales.ss_quantity * store_sales.ss_list_price) AS Decimal128(32, 6)) > __scalar_sq_4.avg_sales.average_sales : VARCHAR
      tuples.return
    }
    %83 = dbq.join inner %36, %2  on [@item_3::@i_item_sk] = [@catalog_sales_3::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 14401261.0 : f64}
    %84 = dbq.join inner %23, %83  on [@date_dim_5::@d_date_sk] = [@catalog_sales_3::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 242761.0 : f64}
    %85 = dbq.fence %84 computes : [@t67::@c0({type = INTEGER}),@t67::@c1({type = INTEGER}),@t67::@c2({type = DECIMAL}),@t67::@c3({type = INTEGER}),@t67::@c4({type = INTEGER}),@t67::@c5({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_sales_3::@cs_item_sk : INTEGER
      duck.projection @catalog_sales_3::@cs_quantity : INTEGER
      duck.projection @catalog_sales_3::@cs_list_price : DECIMAL
      duck.projection @item_3::@i_brand_id : INTEGER
      duck.projection @item_3::@i_class_id : INTEGER
      duck.projection @item_3::@i_category_id : INTEGER
      tuples.return
    }
    %86 = dbq.join inner %32, %46  on [@iss_2::@i_item_sk] = [@store_sales_4::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %87 = dbq.join inner %8, %86  on [@d1_2::@d_date_sk] = [@store_sales_4::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 17198621.0 : f64}
    %88 = dbq.fence %87 computes : [@t83::@c0({type = INTEGER}),@t83::@c1({type = INTEGER}),@t83::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate brand_id : INTEGER
      duck.aggregate class_id : INTEGER
      duck.aggregate category_id : INTEGER
      duck.projection @iss_2::@i_brand_id AS brand_id : INTEGER
      duck.projection @iss_2::@i_class_id AS class_id : INTEGER
      duck.projection @iss_2::@i_category_id AS category_id : INTEGER
      tuples.return
    }
    %89 = dbq.join inner %29, %3  on [@ics_2::@i_item_sk] = [@catalog_sales_4::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 14401261.0 : f64}
    %90 = dbq.join inner %11, %89  on [@d2_2::@d_date_sk] = [@catalog_sales_4::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8543651.0 : f64}
    %91 = dbq.fence %90 computes : [@t71::@c0({type = INTEGER}),@t71::@c1({type = INTEGER}),@t71::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @ics_2::@i_brand_id : INTEGER
      duck.projection @ics_2::@i_class_id : INTEGER
      duck.projection @ics_2::@i_category_id : INTEGER
      tuples.return
    }
    %92 = dbq.fence %88, %91 computes : [@t70::@c0({type = INTEGER}),@t70::@c1({type = INTEGER}),@t70::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @t83::@c0 : INTEGER
      duck.aggregate @t83::@c1 : INTEGER
      duck.aggregate @t83::@c2 : INTEGER
      duck.join leftsemi LeftSemi Join: brand_id = ics.i_brand_id, class_id = ics.i_class_id, category_id = ics.i_category_id : VARCHAR
      tuples.return
    }
    %93 = dbq.join inner %41, %52  on [@iws_2::@i_item_sk] = [@web_sales_3::@ws_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7197566.0 : f64}
    %94 = dbq.join inner %14, %93  on [@d3_2::@d_date_sk] = [@web_sales_3::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4298053.0 : f64}
    %95 = dbq.fence %94 computes : [@t86::@c0({type = INTEGER}),@t86::@c1({type = INTEGER}),@t86::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @iws_2::@i_brand_id : INTEGER
      duck.projection @iws_2::@i_class_id : INTEGER
      duck.projection @iws_2::@i_category_id : INTEGER
      tuples.return
    }
    %96 = dbq.fence %92, %95 computes : [@t69::@c0({type = INTEGER}),@t69::@c1({type = INTEGER}),@t69::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: x : VARCHAR
      duck.join leftsemi LeftSemi Join: brand_id = iws.i_brand_id, class_id = iws.i_class_id, category_id = iws.i_category_id : VARCHAR
      tuples.return
    } attributes {rows = 17198621.0 : f64}
    %97 = dbq.join inner %37, %96  on [@item_4::@i_brand_id,@item_4::@i_class_id,@item_4::@i_category_id] = [@t69::@c0,@t69::@c1,@t69::@c2] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8]}
    %98 = dbq.fence %97 computes : [@t68::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_2 : VARCHAR
      duck.subqueryalias SubqueryAlias: cross_items : VARCHAR
      duck.projection @item_4::@i_item_sk AS ss_item_sk : INTEGER
      tuples.return
    }
    %99 = dbq.fence %85, %98 computes : [@t66::@c0({type = INTEGER}),@t66::@c1({type = INTEGER}),@t66::@c2({type = INTEGER}),@t66::@c3({type = DECIMAL}),@t66::@c4({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @t67::@c3 : INTEGER
      duck.aggregate @t67::@c4 : INTEGER
      duck.aggregate @t67::@c5 : INTEGER
      duck.aggregate sum(CAST(@t67::@c1 AS Decimal128(10, 0)) * @t67::@c2) : DECIMAL
      duck.aggregate count(Int64(1)) : BIGINT
      duck.projection @t67::@c1 : INTEGER
      duck.projection @t67::@c2 : DECIMAL
      duck.projection @t67::@c3 : INTEGER
      duck.projection @t67::@c4 : INTEGER
      duck.projection @t67::@c5 : INTEGER
      duck.join leftsemi LeftSemi Join: catalog_sales.cs_item_sk = __correlated_sq_2.ss_item_sk : VARCHAR
      tuples.return
    }
    %100 = dbq.join inner %24, %47  on [@date_dim_6::@d_date_sk] = [@store_sales_5::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 17198621.0 : f64}
    %101 = dbq.fence %100 computes : [@t93::@c0({type = INTEGER}),@t93::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales_5::@ss_quantity AS quantity : INTEGER
      duck.projection @store_sales_5::@ss_list_price AS list_price : DECIMAL
      tuples.return
    }
    %102 = dbq.join inner %25, %4  on [@date_dim_7::@d_date_sk] = [@catalog_sales_5::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8543651.0 : f64}
    %103 = dbq.fence %102 computes : [@t73::@c0({type = INTEGER}),@t73::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_sales_5::@cs_quantity AS quantity : INTEGER
      duck.projection @catalog_sales_5::@cs_list_price AS list_price : DECIMAL
      tuples.return
    }
    %104 = dbq.fence %101, %103 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %105 = dbq.join inner %26, %53  on [@date_dim_8::@d_date_sk] = [@web_sales_4::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4298053.0 : f64}
    %106 = dbq.fence %105 computes : [@t94::@c0({type = INTEGER}),@t94::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_sales_4::@ws_quantity AS quantity : INTEGER
      duck.projection @web_sales_4::@ws_list_price AS list_price : DECIMAL
      tuples.return
    }
    %107 = dbq.fence %104, %106 computes : [@t72::@c0({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_5 : VARCHAR
      duck.projection CAST(avg_sales.average_sales AS Decimal128(32, 6)) : DECIMAL
      duck.subqueryalias SubqueryAlias: avg_sales : VARCHAR
      duck.projection avg(x.quantity * x.list_price) AS average_sales : DECIMAL
      duck.aggregate avg(CAST(x.quantity AS Decimal128(10, 0)) * x.list_price) : DECIMAL
      duck.subqueryalias SubqueryAlias: x : VARCHAR
      duck.union Union : VARCHAR
      tuples.return
    }
    %108 = dbq.fence %99, %107 computes : [@t65::@c0({type = VARCHAR}),@t65::@c1({type = INTEGER}),@t65::@c2({type = INTEGER}),@t65::@c3({type = INTEGER}),@t65::@c4({type = DECIMAL}),@t65::@c5({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection Utf8('catalog') AS channel : VARCHAR
      duck.projection @t66::@c0 : INTEGER
      duck.projection @t66::@c1 : INTEGER
      duck.projection @t66::@c2 : INTEGER
      duck.projection @t66::@c3 AS sales : DECIMAL
      duck.projection @t66::@c4 AS count(*) AS number_sales : BIGINT
      duck.join inner Inner Join:  Filter: CAST(sum(catalog_sales.cs_quantity * catalog_sales.cs_list_price) AS Decimal128(32, 6)) > __scalar_sq_5.avg_sales.average_sales : VARCHAR
      tuples.return
    }
    %109 = dbq.fence %82, %108 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %110 = dbq.join inner %38, %54  on [@item_5::@i_item_sk] = [@web_sales_5::@ws_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7197566.0 : f64}
    %111 = dbq.join inner %27, %110  on [@date_dim_9::@d_date_sk] = [@web_sales_5::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 122126.0 : f64}
    %112 = dbq.fence %111 computes : [@t95::@c0({type = INTEGER}),@t95::@c1({type = INTEGER}),@t95::@c2({type = DECIMAL}),@t95::@c3({type = INTEGER}),@t95::@c4({type = INTEGER}),@t95::@c5({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_sales_5::@ws_item_sk : INTEGER
      duck.projection @web_sales_5::@ws_quantity : INTEGER
      duck.projection @web_sales_5::@ws_list_price : DECIMAL
      duck.projection @item_5::@i_brand_id : INTEGER
      duck.projection @item_5::@i_class_id : INTEGER
      duck.projection @item_5::@i_category_id : INTEGER
      tuples.return
    }
    %113 = dbq.join inner %33, %48  on [@iss_3::@i_item_sk] = [@store_sales_6::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 28800991.0 : f64}
    %114 = dbq.join inner %9, %113  on [@d1_3::@d_date_sk] = [@store_sales_6::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 17198621.0 : f64}
    %115 = dbq.fence %114 computes : [@t84::@c0({type = INTEGER}),@t84::@c1({type = INTEGER}),@t84::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate brand_id : INTEGER
      duck.aggregate class_id : INTEGER
      duck.aggregate category_id : INTEGER
      duck.projection @iss_3::@i_brand_id AS brand_id : INTEGER
      duck.projection @iss_3::@i_class_id AS class_id : INTEGER
      duck.projection @iss_3::@i_category_id AS category_id : INTEGER
      tuples.return
    }
    %116 = dbq.join inner %30, %5  on [@ics_3::@i_item_sk] = [@catalog_sales_6::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 14401261.0 : f64}
    %117 = dbq.join inner %12, %116  on [@d2_3::@d_date_sk] = [@catalog_sales_6::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8543651.0 : f64}
    %118 = dbq.fence %117 computes : [@t79::@c0({type = INTEGER}),@t79::@c1({type = INTEGER}),@t79::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @ics_3::@i_brand_id : INTEGER
      duck.projection @ics_3::@i_class_id : INTEGER
      duck.projection @ics_3::@i_category_id : INTEGER
      tuples.return
    }
    %119 = dbq.fence %115, %118 computes : [@t78::@c0({type = INTEGER}),@t78::@c1({type = INTEGER}),@t78::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @t84::@c0 : INTEGER
      duck.aggregate @t84::@c1 : INTEGER
      duck.aggregate @t84::@c2 : INTEGER
      duck.join leftsemi LeftSemi Join: brand_id = ics.i_brand_id, class_id = ics.i_class_id, category_id = ics.i_category_id : VARCHAR
      tuples.return
    }
    %120 = dbq.join inner %42, %55  on [@iws_3::@i_item_sk] = [@web_sales_6::@ws_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7197566.0 : f64}
    %121 = dbq.join inner %15, %120  on [@d3_3::@d_date_sk] = [@web_sales_6::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4298053.0 : f64}
    %122 = dbq.fence %121 computes : [@t87::@c0({type = INTEGER}),@t87::@c1({type = INTEGER}),@t87::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @iws_3::@i_brand_id : INTEGER
      duck.projection @iws_3::@i_class_id : INTEGER
      duck.projection @iws_3::@i_category_id : INTEGER
      tuples.return
    }
    %123 = dbq.fence %119, %122 computes : [@t77::@c0({type = INTEGER}),@t77::@c1({type = INTEGER}),@t77::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: x : VARCHAR
      duck.join leftsemi LeftSemi Join: brand_id = iws.i_brand_id, class_id = iws.i_class_id, category_id = iws.i_category_id : VARCHAR
      tuples.return
    } attributes {rows = 17198621.0 : f64}
    %124 = dbq.join inner %39, %123  on [@item_6::@i_brand_id,@item_6::@i_class_id,@item_6::@i_category_id] = [@t77::@c0,@t77::@c1,@t77::@c2] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8]}
    %125 = dbq.fence %124 computes : [@t76::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_3 : VARCHAR
      duck.subqueryalias SubqueryAlias: cross_items : VARCHAR
      duck.projection @item_6::@i_item_sk AS ss_item_sk : INTEGER
      tuples.return
    }
    %126 = dbq.fence %112, %125 computes : [@t75::@c0({type = INTEGER}),@t75::@c1({type = INTEGER}),@t75::@c2({type = INTEGER}),@t75::@c3({type = DECIMAL}),@t75::@c4({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @t95::@c3 : INTEGER
      duck.aggregate @t95::@c4 : INTEGER
      duck.aggregate @t95::@c5 : INTEGER
      duck.aggregate sum(CAST(@t95::@c1 AS Decimal128(10, 0)) * @t95::@c2) : DECIMAL
      duck.aggregate count(Int64(1)) : BIGINT
      duck.projection @t95::@c1 : INTEGER
      duck.projection @t95::@c2 : DECIMAL
      duck.projection @t95::@c3 : INTEGER
      duck.projection @t95::@c4 : INTEGER
      duck.projection @t95::@c5 : INTEGER
      duck.join leftsemi LeftSemi Join: web_sales.ws_item_sk = __correlated_sq_3.ss_item_sk : VARCHAR
      tuples.return
    }
    %127 = dbq.join inner %17, %49  on [@date_dim_10::@d_date_sk] = [@store_sales_7::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 17198621.0 : f64}
    %128 = dbq.fence %127 computes : [@t89::@c0({type = INTEGER}),@t89::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales_7::@ss_quantity AS quantity : INTEGER
      duck.projection @store_sales_7::@ss_list_price AS list_price : DECIMAL
      tuples.return
    }
    %129 = dbq.join inner %18, %6  on [@date_dim_11::@d_date_sk] = [@catalog_sales_7::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8543651.0 : f64}
    %130 = dbq.fence %129 computes : [@t81::@c0({type = INTEGER}),@t81::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_sales_7::@cs_quantity AS quantity : INTEGER
      duck.projection @catalog_sales_7::@cs_list_price AS list_price : DECIMAL
      tuples.return
    }
    %131 = dbq.fence %128, %130 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %132 = dbq.join inner %19, %56  on [@date_dim_12::@d_date_sk] = [@web_sales_7::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4298053.0 : f64}
    %133 = dbq.fence %132 computes : [@t90::@c0({type = INTEGER}),@t90::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_sales_7::@ws_quantity AS quantity : INTEGER
      duck.projection @web_sales_7::@ws_list_price AS list_price : DECIMAL
      tuples.return
    }
    %134 = dbq.fence %131, %133 computes : [@t80::@c0({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_6 : VARCHAR
      duck.projection CAST(avg_sales.average_sales AS Decimal128(32, 6)) : DECIMAL
      duck.subqueryalias SubqueryAlias: avg_sales : VARCHAR
      duck.projection avg(x.quantity * x.list_price) AS average_sales : DECIMAL
      duck.aggregate avg(CAST(x.quantity AS Decimal128(10, 0)) * x.list_price) : DECIMAL
      duck.subqueryalias SubqueryAlias: x : VARCHAR
      duck.union Union : VARCHAR
      tuples.return
    }
    %135 = dbq.fence %126, %134 computes : [@t74::@c0({type = VARCHAR}),@t74::@c1({type = INTEGER}),@t74::@c2({type = INTEGER}),@t74::@c3({type = INTEGER}),@t74::@c4({type = DECIMAL}),@t74::@c5({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection Utf8('web') AS channel : VARCHAR
      duck.projection @t75::@c0 : INTEGER
      duck.projection @t75::@c1 : INTEGER
      duck.projection @t75::@c2 : INTEGER
      duck.projection @t75::@c3 AS sales : DECIMAL
      duck.projection @t75::@c4 AS count(*) AS number_sales : BIGINT
      duck.join inner Inner Join:  Filter: CAST(sum(web_sales.ws_quantity * web_sales.ws_list_price) AS Decimal128(32, 6)) > __scalar_sq_6.avg_sales.average_sales : VARCHAR
      tuples.return
    }
    %136 = dbq.fence %109, %135 computes : [@out::@channel({type = VARCHAR}),@out::@i_brand_id({type = INTEGER}),@out::@i_class_id({type = INTEGER}),@out::@i_category_id({type = INTEGER}),@out::@sum_y_sales_({type = DECIMAL}),@out::@sum_y_number_sales_({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: y.channel ASC NULLS LAST, y.i_brand_id ASC NULLS LAST, y.i_class_id ASC NULLS LAST, y.i_category_id ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection y.channel : VARCHAR
      duck.projection y.i_brand_id : INTEGER
      duck.projection y.i_class_id : INTEGER
      duck.projection y.i_category_id : INTEGER
      duck.projection sum(y.sales) : DECIMAL
      duck.projection CAST(sum(y.number_sales) AS Int32) : INTEGER
      duck.aggregate ROLLUP (y.channel, y.i_brand_id, y.i_class_id, y.i_category_id) : VARCHAR
      duck.aggregate sum(y.sales) : INTEGER
      duck.aggregate sum(y.number_sales) : INTEGER
      duck.subqueryalias SubqueryAlias: y : VARCHAR
      duck.union Union : VARCHAR
      tuples.return
    }
    dbq.result %136 [@out::@channel,@out::@i_brand_id,@out::@i_class_id,@out::@i_category_id,@out::@sum_y_sales_,@out::@sum_y_number_sales_] => ["channel", "i_brand_id", "i_class_id", "i_category_id", "sum_y_sales_", "sum_y_number_sales_"] {result_id = 0 : i32, workers = 8}
    return
  }
}
