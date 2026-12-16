module {
  dbq.table @catalog_sales {columns = {cs_item_sk = INTEGER, cs_list_price = DECIMAL, cs_quantity = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_dom = INTEGER, d_moy = INTEGER, d_week_seq = INTEGER, d_year = INTEGER}}
  dbq.table @item {columns = {i_brand_id = INTEGER, i_category_id = INTEGER, i_class_id = INTEGER, i_item_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_item_sk = INTEGER, ss_list_price = DECIMAL, ss_quantity = INTEGER, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_item_sk = INTEGER, ws_list_price = DECIMAL, ws_quantity = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(d_year = Int32(1999)) AND (d_moy = Int32(12)) AND (d_dom = Int32(20))"], rows = 1.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_dom => @__scalar_sq_4::@d_dom({type = INTEGER}), d_moy => @__scalar_sq_4::@d_moy({type = INTEGER}), d_week_seq => @__scalar_sq_4::@d_week_seq({type = INTEGER}), d_year => @__scalar_sq_4::@d_year({type = INTEGER})}
    %12 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_week_seq => @date_dim::@d_week_seq({type = INTEGER})}
    %30 = dbq.scan  {pushdown = ["Boolean(true)"], rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_list_price => @store_sales::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %98 = dbq.join inner %12, %30  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %24 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item::@i_brand_id({type = INTEGER}), i_category_id => @item::@i_category_id({type = INTEGER}), i_class_id => @item::@i_class_id({type = INTEGER}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %99 = dbq.join inner %98, %24  on [@store_sales::@ss_item_sk] = [@item::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %42 = dbq.fence %99 computes : [@t62::@c0({type = INTEGER}),@t62::@c1({type = INTEGER}),@t62::@c2({type = DECIMAL}),@t62::@c3({type = INTEGER}),@t62::@c4({type = INTEGER}),@t62::@c5({type = INTEGER}),@t62::@c6({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales::@ss_item_sk : INTEGER
      duck.projection @store_sales::@ss_quantity : INTEGER
      duck.projection @store_sales::@ss_list_price : DECIMAL
      duck.projection @item::@i_brand_id : INTEGER
      duck.projection @item::@i_class_id : INTEGER
      duck.projection @item::@i_category_id : INTEGER
      duck.projection @date_dim::@d_week_seq : INTEGER
      tuples.return
    }
    %25 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_2::@i_brand_id({type = INTEGER}), i_category_id => @item_2::@i_category_id({type = INTEGER}), i_class_id => @item_2::@i_class_id({type = INTEGER}), i_item_sk => @item_2::@i_item_sk({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d1::@d_date_sk({type = INTEGER}), d_year => @d1::@d_year({type = INTEGER})}
    %31 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales_2::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales_2::@ss_sold_date_sk({type = INTEGER})}
    %100 = dbq.join inner %6, %31  on [@d1::@d_date_sk] = [@store_sales_2::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %22 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @iss::@i_brand_id({type = INTEGER}), i_category_id => @iss::@i_category_id({type = INTEGER}), i_class_id => @iss::@i_class_id({type = INTEGER}), i_item_sk => @iss::@i_item_sk({type = INTEGER})}
    %101 = dbq.join inner %100, %22  on [@store_sales_2::@ss_item_sk] = [@iss::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %45 = dbq.fence %101 computes : [@t58::@c0({type = INTEGER}),@t58::@c1({type = INTEGER}),@t58::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate brand_id : INTEGER
      duck.aggregate class_id : INTEGER
      duck.aggregate category_id : INTEGER
      duck.projection @iss::@i_brand_id AS brand_id : INTEGER
      duck.projection @iss::@i_class_id AS class_id : INTEGER
      duck.projection @iss::@i_category_id AS category_id : INTEGER
      tuples.return
    }
    %8 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d2::@d_date_sk({type = INTEGER}), d_year => @d2::@d_year({type = INTEGER})}
    %2 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %102 = dbq.join inner %8, %2  on [@d2::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %20 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @ics::@i_brand_id({type = INTEGER}), i_category_id => @ics::@i_category_id({type = INTEGER}), i_class_id => @ics::@i_class_id({type = INTEGER}), i_item_sk => @ics::@i_item_sk({type = INTEGER})}
    %103 = dbq.join inner %102, %20  on [@catalog_sales::@cs_item_sk] = [@ics::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %48 = dbq.fence %103 computes : [@t48::@c0({type = INTEGER}),@t48::@c1({type = INTEGER}),@t48::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @ics::@i_brand_id : INTEGER
      duck.projection @ics::@i_class_id : INTEGER
      duck.projection @ics::@i_category_id : INTEGER
      tuples.return
    }
    %49 = dbq.fence %45, %48 computes : [@t47::@c0({type = INTEGER}),@t47::@c1({type = INTEGER}),@t47::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @t58::@c0 : INTEGER
      duck.aggregate @t58::@c1 : INTEGER
      duck.aggregate @t58::@c2 : INTEGER
      duck.join leftsemi LeftSemi Join: brand_id = ics.i_brand_id, class_id = ics.i_class_id, category_id = ics.i_category_id : VARCHAR
      tuples.return
    }
    %10 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d3::@d_date_sk({type = INTEGER}), d_year => @d3::@d_year({type = INTEGER})}
    %36 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %104 = dbq.join inner %10, %36  on [@d3::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %28 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @iws::@i_brand_id({type = INTEGER}), i_category_id => @iws::@i_category_id({type = INTEGER}), i_class_id => @iws::@i_class_id({type = INTEGER}), i_item_sk => @iws::@i_item_sk({type = INTEGER})}
    %105 = dbq.join inner %104, %28  on [@web_sales::@ws_item_sk] = [@iws::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %52 = dbq.fence %105 computes : [@t60::@c0({type = INTEGER}),@t60::@c1({type = INTEGER}),@t60::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @iws::@i_brand_id : INTEGER
      duck.projection @iws::@i_class_id : INTEGER
      duck.projection @iws::@i_category_id : INTEGER
      tuples.return
    }
    %53 = dbq.fence %49, %52 computes : [@t46::@c0({type = INTEGER}),@t46::@c1({type = INTEGER}),@t46::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: x : VARCHAR
      duck.join leftsemi LeftSemi Join: brand_id = iws.i_brand_id, class_id = iws.i_class_id, category_id = iws.i_category_id : VARCHAR
      tuples.return
    } attributes {rows = 17198621.0 : f64}
    %54 = dbq.join inner %25, %53  on [@item_2::@i_brand_id,@item_2::@i_class_id,@item_2::@i_category_id] = [@t46::@c0,@t46::@c1,@t46::@c2] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8]}
    %55 = dbq.fence %54 computes : [@t45::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_1 : VARCHAR
      duck.subqueryalias SubqueryAlias: cross_items : VARCHAR
      duck.projection @item_2::@i_item_sk AS ss_item_sk : INTEGER
      tuples.return
    }
    %56 = dbq.fence %42, %55 computes : [@t44::@c0({type = INTEGER}),@t44::@c1({type = INTEGER}),@t44::@c2({type = DECIMAL}),@t44::@c3({type = INTEGER}),@t44::@c4({type = INTEGER}),@t44::@c5({type = INTEGER}),@t44::@c6({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join leftsemi LeftSemi Join: store_sales.ss_item_sk = __correlated_sq_1.ss_item_sk : VARCHAR
      tuples.return
    } attributes {rows = 28800991.0 : f64}
    %57 = dbq.join inner %0, %56  on [@__scalar_sq_4::@d_week_seq] = [@t44::@c6] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2759.0 : f64}
    %58 = dbq.fence %57 computes : [@t41::@c0({type = INTEGER}),@t41::@c1({type = INTEGER}),@t41::@c2({type = INTEGER}),@t41::@c3({type = DECIMAL}),@t41::@c4({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @t44::@c3 : INTEGER
      duck.aggregate @t44::@c4 : INTEGER
      duck.aggregate @t44::@c5 : INTEGER
      duck.aggregate sum(CAST(@t44::@c1 AS Decimal128(10, 0)) * @t44::@c2) : DECIMAL
      duck.aggregate count(Int64(1)) : BIGINT
      duck.projection @t44::@c1 : INTEGER
      duck.projection @t44::@c2 : DECIMAL
      duck.projection @t44::@c3 : INTEGER
      duck.projection @t44::@c4 : INTEGER
      duck.projection @t44::@c5 : INTEGER
      tuples.return
    }
    %13 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %32 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_list_price => @store_sales_3::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales_3::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales_3::@ss_sold_date_sk({type = INTEGER})}
    %59 = dbq.join inner %13, %32  on [@date_dim_2::@d_date_sk] = [@store_sales_3::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 17198621.0 : f64}
    %60 = dbq.fence %59 computes : [@t63::@c0({type = INTEGER}),@t63::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales_3::@ss_quantity AS quantity : INTEGER
      duck.projection @store_sales_3::@ss_list_price AS list_price : DECIMAL
      tuples.return
    }
    %14 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_3::@d_date_sk({type = INTEGER}), d_year => @date_dim_3::@d_year({type = INTEGER})}
    %3 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_list_price => @catalog_sales_2::@cs_list_price({type = DECIMAL}), cs_quantity => @catalog_sales_2::@cs_quantity({type = INTEGER}), cs_sold_date_sk => @catalog_sales_2::@cs_sold_date_sk({type = INTEGER})}
    %61 = dbq.join inner %14, %3  on [@date_dim_3::@d_date_sk] = [@catalog_sales_2::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8543651.0 : f64}
    %62 = dbq.fence %61 computes : [@t50::@c0({type = INTEGER}),@t50::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_sales_2::@cs_quantity AS quantity : INTEGER
      duck.projection @catalog_sales_2::@cs_list_price AS list_price : DECIMAL
      tuples.return
    }
    %63 = dbq.fence %60, %62 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %15 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_4::@d_date_sk({type = INTEGER}), d_year => @date_dim_4::@d_year({type = INTEGER})}
    %37 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_list_price => @web_sales_2::@ws_list_price({type = DECIMAL}), ws_quantity => @web_sales_2::@ws_quantity({type = INTEGER}), ws_sold_date_sk => @web_sales_2::@ws_sold_date_sk({type = INTEGER})}
    %64 = dbq.join inner %15, %37  on [@date_dim_4::@d_date_sk] = [@web_sales_2::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4298053.0 : f64}
    %65 = dbq.fence %64 computes : [@t64::@c0({type = INTEGER}),@t64::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_sales_2::@ws_quantity AS quantity : INTEGER
      duck.projection @web_sales_2::@ws_list_price AS list_price : DECIMAL
      tuples.return
    }
    %66 = dbq.fence %63, %65 computes : [@t49::@c0({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_3 : VARCHAR
      duck.projection CAST(avg_sales.average_sales AS Decimal128(32, 6)) : DECIMAL
      duck.subqueryalias SubqueryAlias: avg_sales : VARCHAR
      duck.projection avg(x.quantity * x.list_price) AS average_sales : DECIMAL
      duck.aggregate avg(CAST(x.quantity AS Decimal128(10, 0)) * x.list_price) : DECIMAL
      duck.subqueryalias SubqueryAlias: x : VARCHAR
      duck.union Union : VARCHAR
      tuples.return
    }
    %67 = dbq.fence %58, %66 computes : [@t40::@c0({type = VARCHAR}),@t40::@c1({type = INTEGER}),@t40::@c2({type = INTEGER}),@t40::@c3({type = INTEGER}),@t40::@c4({type = DECIMAL}),@t40::@c5({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: this_year : VARCHAR
      duck.projection Utf8('store') AS channel : VARCHAR
      duck.projection @t41::@c0 : INTEGER
      duck.projection @t41::@c1 : INTEGER
      duck.projection @t41::@c2 : INTEGER
      duck.projection @t41::@c3 AS sales : DECIMAL
      duck.projection @t41::@c4 AS count(*) AS number_sales : BIGINT
      duck.join inner Inner Join:  Filter: CAST(sum(store_sales.ss_quantity * store_sales.ss_list_price) AS Decimal128(32, 6)) > __scalar_sq_3.avg_sales.average_sales : VARCHAR
      tuples.return
    }
    %1 = dbq.scan  {pushdown = ["(d_year = Int32(1998)) AND (d_moy = Int32(12)) AND (d_dom = Int32(20))"], rows = 1.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_dom => @__scalar_sq_6::@d_dom({type = INTEGER}), d_moy => @__scalar_sq_6::@d_moy({type = INTEGER}), d_week_seq => @__scalar_sq_6::@d_week_seq({type = INTEGER}), d_year => @__scalar_sq_6::@d_year({type = INTEGER})}
    %16 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_5::@d_date_sk({type = INTEGER}), d_week_seq => @date_dim_5::@d_week_seq({type = INTEGER})}
    %33 = dbq.scan  {pushdown = ["Boolean(true)"], rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales_4::@ss_item_sk({type = INTEGER}), ss_list_price => @store_sales_4::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales_4::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales_4::@ss_sold_date_sk({type = INTEGER})}
    %106 = dbq.join inner %16, %33  on [@date_dim_5::@d_date_sk] = [@store_sales_4::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %26 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_3::@i_brand_id({type = INTEGER}), i_category_id => @item_3::@i_category_id({type = INTEGER}), i_class_id => @item_3::@i_class_id({type = INTEGER}), i_item_sk => @item_3::@i_item_sk({type = INTEGER})}
    %107 = dbq.join inner %106, %26  on [@store_sales_4::@ss_item_sk] = [@item_3::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %70 = dbq.fence %107 computes : [@t65::@c0({type = INTEGER}),@t65::@c1({type = INTEGER}),@t65::@c2({type = DECIMAL}),@t65::@c3({type = INTEGER}),@t65::@c4({type = INTEGER}),@t65::@c5({type = INTEGER}),@t65::@c6({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales_4::@ss_item_sk : INTEGER
      duck.projection @store_sales_4::@ss_quantity : INTEGER
      duck.projection @store_sales_4::@ss_list_price : DECIMAL
      duck.projection @item_3::@i_brand_id : INTEGER
      duck.projection @item_3::@i_class_id : INTEGER
      duck.projection @item_3::@i_category_id : INTEGER
      duck.projection @date_dim_5::@d_week_seq : INTEGER
      tuples.return
    }
    %27 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @item_4::@i_brand_id({type = INTEGER}), i_category_id => @item_4::@i_category_id({type = INTEGER}), i_class_id => @item_4::@i_class_id({type = INTEGER}), i_item_sk => @item_4::@i_item_sk({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d1_2::@d_date_sk({type = INTEGER}), d_year => @d1_2::@d_year({type = INTEGER})}
    %34 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales_5::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales_5::@ss_sold_date_sk({type = INTEGER})}
    %108 = dbq.join inner %7, %34  on [@d1_2::@d_date_sk] = [@store_sales_5::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %23 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @iss_2::@i_brand_id({type = INTEGER}), i_category_id => @iss_2::@i_category_id({type = INTEGER}), i_class_id => @iss_2::@i_class_id({type = INTEGER}), i_item_sk => @iss_2::@i_item_sk({type = INTEGER})}
    %109 = dbq.join inner %108, %23  on [@store_sales_5::@ss_item_sk] = [@iss_2::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %73 = dbq.fence %109 computes : [@t59::@c0({type = INTEGER}),@t59::@c1({type = INTEGER}),@t59::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate brand_id : INTEGER
      duck.aggregate class_id : INTEGER
      duck.aggregate category_id : INTEGER
      duck.projection @iss_2::@i_brand_id AS brand_id : INTEGER
      duck.projection @iss_2::@i_class_id AS class_id : INTEGER
      duck.projection @iss_2::@i_category_id AS category_id : INTEGER
      tuples.return
    }
    %9 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d2_2::@d_date_sk({type = INTEGER}), d_year => @d2_2::@d_year({type = INTEGER})}
    %4 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_item_sk => @catalog_sales_3::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales_3::@cs_sold_date_sk({type = INTEGER})}
    %110 = dbq.join inner %9, %4  on [@d2_2::@d_date_sk] = [@catalog_sales_3::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %21 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @ics_2::@i_brand_id({type = INTEGER}), i_category_id => @ics_2::@i_category_id({type = INTEGER}), i_class_id => @ics_2::@i_class_id({type = INTEGER}), i_item_sk => @ics_2::@i_item_sk({type = INTEGER})}
    %111 = dbq.join inner %110, %21  on [@catalog_sales_3::@cs_item_sk] = [@ics_2::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %76 = dbq.fence %111 computes : [@t55::@c0({type = INTEGER}),@t55::@c1({type = INTEGER}),@t55::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @ics_2::@i_brand_id : INTEGER
      duck.projection @ics_2::@i_class_id : INTEGER
      duck.projection @ics_2::@i_category_id : INTEGER
      tuples.return
    }
    %77 = dbq.fence %73, %76 computes : [@t54::@c0({type = INTEGER}),@t54::@c1({type = INTEGER}),@t54::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @t59::@c0 : INTEGER
      duck.aggregate @t59::@c1 : INTEGER
      duck.aggregate @t59::@c2 : INTEGER
      duck.join leftsemi LeftSemi Join: brand_id = ics.i_brand_id, class_id = ics.i_class_id, category_id = ics.i_category_id : VARCHAR
      tuples.return
    }
    %11 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d3_2::@d_date_sk({type = INTEGER}), d_year => @d3_2::@d_year({type = INTEGER})}
    %38 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_item_sk => @web_sales_3::@ws_item_sk({type = INTEGER}), ws_sold_date_sk => @web_sales_3::@ws_sold_date_sk({type = INTEGER})}
    %112 = dbq.join inner %11, %38  on [@d3_2::@d_date_sk] = [@web_sales_3::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %29 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand_id => @iws_2::@i_brand_id({type = INTEGER}), i_category_id => @iws_2::@i_category_id({type = INTEGER}), i_class_id => @iws_2::@i_class_id({type = INTEGER}), i_item_sk => @iws_2::@i_item_sk({type = INTEGER})}
    %113 = dbq.join inner %112, %29  on [@web_sales_3::@ws_item_sk] = [@iws_2::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8]}
    %80 = dbq.fence %113 computes : [@t61::@c0({type = INTEGER}),@t61::@c1({type = INTEGER}),@t61::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @iws_2::@i_brand_id : INTEGER
      duck.projection @iws_2::@i_class_id : INTEGER
      duck.projection @iws_2::@i_category_id : INTEGER
      tuples.return
    }
    %81 = dbq.fence %77, %80 computes : [@t53::@c0({type = INTEGER}),@t53::@c1({type = INTEGER}),@t53::@c2({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: x : VARCHAR
      duck.join leftsemi LeftSemi Join: brand_id = iws.i_brand_id, class_id = iws.i_class_id, category_id = iws.i_category_id : VARCHAR
      tuples.return
    } attributes {rows = 17198621.0 : f64}
    %82 = dbq.join inner %27, %81  on [@item_4::@i_brand_id,@item_4::@i_class_id,@item_4::@i_category_id] = [@t53::@c0,@t53::@c1,@t53::@c2] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8]}
    %83 = dbq.fence %82 computes : [@t52::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __correlated_sq_2 : VARCHAR
      duck.subqueryalias SubqueryAlias: cross_items : VARCHAR
      duck.projection @item_4::@i_item_sk AS ss_item_sk : INTEGER
      tuples.return
    }
    %84 = dbq.fence %70, %83 computes : [@t51::@c0({type = INTEGER}),@t51::@c1({type = INTEGER}),@t51::@c2({type = DECIMAL}),@t51::@c3({type = INTEGER}),@t51::@c4({type = INTEGER}),@t51::@c5({type = INTEGER}),@t51::@c6({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join leftsemi LeftSemi Join: store_sales.ss_item_sk = __correlated_sq_2.ss_item_sk : VARCHAR
      tuples.return
    } attributes {rows = 28800991.0 : f64}
    %85 = dbq.join inner %1, %84  on [@__scalar_sq_6::@d_week_seq] = [@t51::@c6] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2759.0 : f64}
    %86 = dbq.fence %85 computes : [@t43::@c0({type = INTEGER}),@t43::@c1({type = INTEGER}),@t43::@c2({type = INTEGER}),@t43::@c3({type = DECIMAL}),@t43::@c4({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @t51::@c3 : INTEGER
      duck.aggregate @t51::@c4 : INTEGER
      duck.aggregate @t51::@c5 : INTEGER
      duck.aggregate sum(CAST(@t51::@c1 AS Decimal128(10, 0)) * @t51::@c2) : DECIMAL
      duck.aggregate count(Int64(1)) : BIGINT
      duck.projection @t51::@c1 : INTEGER
      duck.projection @t51::@c2 : DECIMAL
      duck.projection @t51::@c3 : INTEGER
      duck.projection @t51::@c4 : INTEGER
      duck.projection @t51::@c5 : INTEGER
      tuples.return
    }
    %17 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_6::@d_date_sk({type = INTEGER}), d_year => @date_dim_6::@d_year({type = INTEGER})}
    %35 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_list_price => @store_sales_6::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales_6::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales_6::@ss_sold_date_sk({type = INTEGER})}
    %87 = dbq.join inner %17, %35  on [@date_dim_6::@d_date_sk] = [@store_sales_6::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 17198621.0 : f64}
    %88 = dbq.fence %87 computes : [@t66::@c0({type = INTEGER}),@t66::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store_sales_6::@ss_quantity AS quantity : INTEGER
      duck.projection @store_sales_6::@ss_list_price AS list_price : DECIMAL
      tuples.return
    }
    %18 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_7::@d_date_sk({type = INTEGER}), d_year => @date_dim_7::@d_year({type = INTEGER})}
    %5 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_list_price => @catalog_sales_4::@cs_list_price({type = DECIMAL}), cs_quantity => @catalog_sales_4::@cs_quantity({type = INTEGER}), cs_sold_date_sk => @catalog_sales_4::@cs_sold_date_sk({type = INTEGER})}
    %89 = dbq.join inner %18, %5  on [@date_dim_7::@d_date_sk] = [@catalog_sales_4::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 8543651.0 : f64}
    %90 = dbq.fence %89 computes : [@t57::@c0({type = INTEGER}),@t57::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_sales_4::@cs_quantity AS quantity : INTEGER
      duck.projection @catalog_sales_4::@cs_list_price AS list_price : DECIMAL
      tuples.return
    }
    %91 = dbq.fence %88, %90 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %19 = dbq.scan  {pushdown = ["(d_year >= Int32(1998)) AND (d_year <= Int32(2000))"], rows = 1091.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_8::@d_date_sk({type = INTEGER}), d_year => @date_dim_8::@d_year({type = INTEGER})}
    %39 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_list_price => @web_sales_4::@ws_list_price({type = DECIMAL}), ws_quantity => @web_sales_4::@ws_quantity({type = INTEGER}), ws_sold_date_sk => @web_sales_4::@ws_sold_date_sk({type = INTEGER})}
    %92 = dbq.join inner %19, %39  on [@date_dim_8::@d_date_sk] = [@web_sales_4::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4298053.0 : f64}
    %93 = dbq.fence %92 computes : [@t67::@c0({type = INTEGER}),@t67::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_sales_4::@ws_quantity AS quantity : INTEGER
      duck.projection @web_sales_4::@ws_list_price AS list_price : DECIMAL
      tuples.return
    }
    %94 = dbq.fence %91, %93 computes : [@t56::@c0({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_5 : VARCHAR
      duck.projection CAST(avg_sales.average_sales AS Decimal128(32, 6)) : DECIMAL
      duck.subqueryalias SubqueryAlias: avg_sales : VARCHAR
      duck.projection avg(x.quantity * x.list_price) AS average_sales : DECIMAL
      duck.aggregate avg(CAST(x.quantity AS Decimal128(10, 0)) * x.list_price) : DECIMAL
      duck.subqueryalias SubqueryAlias: x : VARCHAR
      duck.union Union : VARCHAR
      tuples.return
    }
    %95 = dbq.fence %86, %94 computes : [@t42::@c0({type = VARCHAR}),@t42::@c1({type = INTEGER}),@t42::@c2({type = INTEGER}),@t42::@c3({type = INTEGER}),@t42::@c4({type = DECIMAL}),@t42::@c5({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: last_year : VARCHAR
      duck.projection Utf8('store') AS channel : VARCHAR
      duck.projection @t43::@c0 : INTEGER
      duck.projection @t43::@c1 : INTEGER
      duck.projection @t43::@c2 : INTEGER
      duck.projection @t43::@c3 AS sales : DECIMAL
      duck.projection @t43::@c4 AS count(*) AS number_sales : BIGINT
      duck.join inner Inner Join:  Filter: CAST(sum(store_sales.ss_quantity * store_sales.ss_list_price) AS Decimal128(32, 6)) > __scalar_sq_5.avg_sales.average_sales : VARCHAR
      tuples.return
    }
    %96 = dbq.join inner %67, %95  on [@t40::@c1,@t40::@c2,@t40::@c3] = [@t42::@c1,@t42::@c2,@t42::@c3] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8]}
    %97 = dbq.aggregate %96 [] computes : [@out::@c({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: this_year.channel ASC NULLS LAST, this_year.i_brand_id ASC NULLS LAST, this_year.i_class_id ASC NULLS LAST, this_year.i_category_id ASC NULLS LAST, fetch=100 : VARCHAR
      tuples.return
    }
    dbq.result %97 [@out::@c] => ["c"] {result_id = 0 : i32, workers = 8}
    return
  }
}
