module {
  dbq.table @catalog_sales {columns = {cs_item_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @cte_avg_sales {columns = {}}
  dbq.table @cte_cross_items {columns = {ss_item_sk = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_dom = INTEGER, d_moy = INTEGER, d_week_seq = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_brand_id = INTEGER, i_category_id = INTEGER, i_class_id = INTEGER, i_item_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_item_sk = INTEGER, ss_list_price = DECIMAL, ss_quantity = INTEGER, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_item_sk = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {table_identifier = "cte_avg_sales", total_rows = 0.0 : f64, pg_access = "cte_scan"} strategy = full columns: {}
    %1 = dbq.scan  {table_identifier = "cte_avg_sales", total_rows = 0.0 : f64, pg_access = "cte_scan"} strategy = full columns: {}
    %2 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "seq", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "seq", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_sold_date_sk => @catalog_sales_1::@cs_sold_date_sk({type = INTEGER})}
    %4 = dbq.scan  {table_identifier = "cte_cross_items", total_rows = 0.0 : f64, pg_access = "cte_scan"} strategy = full columns: {ss_item_sk => @cross_items::@ss_item_sk({type = VARCHAR})}
    %5 = dbq.scan  {table_identifier = "cte_cross_items", total_rows = 0.0 : f64, pg_access = "cte_scan"} strategy = full columns: {ss_item_sk => @cross_items_1::@ss_item_sk({type = VARCHAR})}
    %6 = dbq.scan  {pushdown = ["(d_year >= 1998) AND (d_year <= 2000)"], rows = 1068.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @d1::@d_date_sk({type = INTEGER}), d_year => @d1::@d_year({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["(d_year >= 1998) AND (d_year <= 2000)"], rows = 1068.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @d2::@d_date_sk({type = INTEGER}), d_year => @d2::@d_year({type = INTEGER})}
    %8 = dbq.scan  {pushdown = ["(d_year >= 1998) AND (d_year <= 2000)"], rows = 1068.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @d3::@d_date_sk({type = INTEGER}), d_year => @d3::@d_year({type = INTEGER})}
    %9 = dbq.scan  {pushdown = ["d_week_seq = (InitPlan expr_1).col1"], table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "index", pg_index = "date_dim_pkey", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_week_seq => @date_dim::@d_week_seq({type = INTEGER})}
    %10 = dbq.scan  {pushdown = ["d_week_seq = (InitPlan expr_3).col1"], table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "index", pg_index = "date_dim_pkey", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim_1::@d_date_sk({type = INTEGER}), d_week_seq => @date_dim_1::@d_week_seq({type = INTEGER})}
    %11 = dbq.scan  {pushdown = ["(d_year >= 1998) AND (d_year <= 2000)"], rows = 1068.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %12 = dbq.scan  {pushdown = ["(d_year >= 1998) AND (d_year <= 2000)"], rows = 1068.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER}), d_year => @date_dim_3::@d_year({type = INTEGER})}
    %13 = dbq.scan  {pushdown = ["(d_year >= 1998) AND (d_year <= 2000)"], rows = 1068.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim_4::@d_date_sk({type = INTEGER}), d_year => @date_dim_4::@d_year({type = INTEGER})}
    %14 = dbq.scan  {pushdown = ["(d_year = 1999) AND (d_moy = 12) AND (d_dom = 20)"], rows = 1.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_dom => @date_dim_5::@d_dom({type = INTEGER}), d_moy => @date_dim_5::@d_moy({type = INTEGER}), d_year => @date_dim_5::@d_year({type = INTEGER})}
    %15 = dbq.scan  {pushdown = ["(d_year = 1998) AND (d_moy = 12) AND (d_dom = 20)"], rows = 1.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_dom => @date_dim_6::@d_dom({type = INTEGER}), d_moy => @date_dim_6::@d_moy({type = INTEGER}), d_year => @date_dim_6::@d_year({type = INTEGER})}
    %16 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_brand_id => @ics::@i_brand_id({type = INTEGER}), i_category_id => @ics::@i_category_id({type = INTEGER}), i_class_id => @ics::@i_class_id({type = INTEGER}), i_item_sk => @ics::@i_item_sk({type = INTEGER})}
    %17 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_brand_id => @iss::@i_brand_id({type = INTEGER}), i_category_id => @iss::@i_category_id({type = INTEGER}), i_class_id => @iss::@i_class_id({type = INTEGER}), i_item_sk => @iss::@i_item_sk({type = INTEGER})}
    %18 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_brand_id => @item::@i_brand_id({type = INTEGER}), i_category_id => @item::@i_category_id({type = INTEGER}), i_class_id => @item::@i_class_id({type = INTEGER}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %19 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_brand_id => @item_1::@i_brand_id({type = INTEGER}), i_category_id => @item_1::@i_category_id({type = INTEGER}), i_class_id => @item_1::@i_class_id({type = INTEGER}), i_item_sk => @item_1::@i_item_sk({type = INTEGER})}
    %20 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_brand_id => @item_2::@i_brand_id({type = INTEGER}), i_category_id => @item_2::@i_category_id({type = INTEGER}), i_class_id => @item_2::@i_class_id({type = INTEGER}), i_item_sk => @item_2::@i_item_sk({type = INTEGER})}
    %21 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_brand_id => @iws::@i_brand_id({type = INTEGER}), i_category_id => @iws::@i_category_id({type = INTEGER}), i_class_id => @iws::@i_class_id({type = INTEGER}), i_item_sk => @iws::@i_item_sk({type = INTEGER})}
    %22 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "index", pg_index = "store_sales_pkey", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_list_price => @store_sales::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %23 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "index", pg_index = "store_sales_pkey", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_item_sk => @store_sales_1::@ss_item_sk({type = INTEGER}), ss_list_price => @store_sales_1::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales_1::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales_1::@ss_sold_date_sk({type = INTEGER})}
    %24 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_item_sk => @store_sales_2::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales_2::@ss_sold_date_sk({type = INTEGER})}
    %25 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_sold_date_sk => @store_sales_3::@ss_sold_date_sk({type = INTEGER})}
    %26 = dbq.scan  {rows = 7197632.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "seq", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %27 = dbq.scan  {rows = 7197632.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "seq", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_sold_date_sk => @web_sales_1::@ws_sold_date_sk({type = INTEGER})}
    %28 = dbq.join inner %6, %24  on [@d1::@d_date_sk] = [@store_sales_2::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 402798.0 : f64, pg_method = "hash"}
    %29 = dbq.join inner %17, %28  on [@iss::@i_item_sk] = [@store_sales_2::@ss_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 402798.0 : f64, pg_method = "hash"}
    %30 = dbq.join inner %7, %2  on [@d2::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 209540.0 : f64, pg_method = "hash"}
    %31 = dbq.join inner %16, %30  on [@ics::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 209540.0 : f64, pg_method = "hash"}
    %32 = dbq.fence %29, %31 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %33 = dbq.join inner %8, %26  on [@d3::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 105207.0 : f64, pg_method = "hash"}
    %34 = dbq.join inner %21, %33  on [@iws::@i_item_sk] = [@web_sales::@ws_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 105207.0 : f64, pg_method = "hash"}
    %35 = dbq.fence %32, %34 computes : [@t28::@c0({type = INTEGER}),@t28::@c1({type = INTEGER}),@t28::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @iss::@i_brand_id : INTEGER
      duck.projection @iss::@i_class_id : INTEGER
      duck.projection @iss::@i_category_id : INTEGER
      tuples.return
    } attributes {rows = 10200.0 : f64}
    %36 = dbq.join inner %35, %20  on [@t28::@c0,@t28::@c2,@t28::@c1] = [@item_2::@i_brand_id,@item_2::@i_category_id,@item_2::@i_class_id] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 27.0 : f64, pg_method = "hash"}
    %37 = dbq.fence %25, %11 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales_3::@ss_sold_date_sk = @date_dim_2::@d_date_sk : BOOLEAN
      tuples.return
    }
    %38 = dbq.fence %3, %12 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @catalog_sales_1::@cs_sold_date_sk = @date_dim_3::@d_date_sk : BOOLEAN
      tuples.return
    }
    %39 = dbq.fence %37, %38 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %40 = dbq.fence %27, %13 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @web_sales_1::@ws_sold_date_sk = @date_dim_4::@d_date_sk : BOOLEAN
      tuples.return
    }
    %41 = dbq.fence %39, %40 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %42 = dbq.fence %36, %41 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %43 = dbq.fence %14, %0 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %44 = dbq.fence %4, %18 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @item::@i_item_sk = @cross_items::@ss_item_sk : BOOLEAN
      tuples.return
    }
    %45 = dbq.fence %44, %22 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales::@ss_item_sk = @item::@i_item_sk : BOOLEAN
      tuples.return
    }
    %46 = dbq.fence %45, %9 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @date_dim::@d_date_sk = @store_sales::@ss_sold_date_sk : BOOLEAN
      tuples.return
    }
    %47 = dbq.fence %43, %46 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.having sum((@store_sales::@ss_quantity * @store_sales::@ss_list_price)) > (InitPlan expr_2).col1 : BOOLEAN
      tuples.return
    }
    %48 = dbq.fence %15, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %49 = dbq.fence %5, %19 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @item_1::@i_item_sk = @cross_items_1::@ss_item_sk : BOOLEAN
      tuples.return
    }
    %50 = dbq.fence %49, %23 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales_1::@ss_item_sk = @item_1::@i_item_sk : BOOLEAN
      tuples.return
    }
    %51 = dbq.fence %50, %10 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @date_dim_1::@d_date_sk = @store_sales_1::@ss_sold_date_sk : BOOLEAN
      tuples.return
    }
    %52 = dbq.fence %48, %51 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.having sum((@store_sales_1::@ss_quantity * @store_sales_1::@ss_list_price)) > (InitPlan expr_4).col1 : BOOLEAN
      tuples.return
    }
    %53 = dbq.fence %47, %52 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @item::@i_brand_id = @item_1::@i_brand_id : BOOLEAN
      duck.join inner @item::@i_class_id = @item_1::@i_class_id : BOOLEAN
      duck.join inner @item::@i_category_id = @item_1::@i_category_id : BOOLEAN
      tuples.return
    }
    %54 = dbq.fence %42, %53 computes : [@out::@channel({type = VARCHAR}),@out::@i_brand_id({type = INTEGER}),@out::@i_class_id({type = INTEGER}),@out::@i_category_id({type = INTEGER}),@out::@sales({type = DECIMAL}),@out::@number_sales({type = BIGINT}),@out::@channel_7({type = VARCHAR}),@out::@i_brand_id_8({type = INTEGER}),@out::@i_class_id_9({type = INTEGER}),@out::@i_category_id_10({type = INTEGER}),@out::@sales_11({type = DECIMAL}),@out::@number_sales_12({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection 'store' : VARCHAR
      duck.projection @item::@i_brand_id : INTEGER
      duck.projection @item::@i_class_id : INTEGER
      duck.projection @item::@i_category_id : INTEGER
      duck.projection sum((@store_sales::@ss_quantity * @store_sales::@ss_list_price)) : DECIMAL
      duck.projection count(*) : BIGINT
      duck.projection 'store' : VARCHAR
      duck.projection @item_1::@i_brand_id : INTEGER
      duck.projection @item_1::@i_class_id : INTEGER
      duck.projection @item_1::@i_category_id : INTEGER
      duck.projection sum((@store_sales_1::@ss_quantity * @store_sales_1::@ss_list_price)) : DECIMAL
      duck.projection count(*) : BIGINT
      tuples.return
    }
    dbq.result %54 [@out::@channel,@out::@i_brand_id,@out::@i_class_id,@out::@i_category_id,@out::@sales,@out::@number_sales,@out::@channel_7,@out::@i_brand_id_8,@out::@i_class_id_9,@out::@i_category_id_10,@out::@sales_11,@out::@number_sales_12] => ["channel", "i_brand_id", "i_class_id", "i_category_id", "sales", "number_sales", "channel_7", "i_brand_id_8", "i_class_id_9", "i_category_id_10", "sales_11", "number_sales_12"] {result_id = 0 : i32, workers = 2}
    return
  }
}
