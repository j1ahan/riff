module {
  dbq.table @catalog_sales {columns = {cs_ext_sales_price = DECIMAL, cs_item_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER, d_week_seq = INTEGER}}
  dbq.table @item {columns = {i_item_id = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_ext_sales_price = DECIMAL, ss_item_sk = INTEGER, ss_sold_date_sk = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_sales_price = DECIMAL, ws_item_sk = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "seq", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_ext_sales_price => @catalog_sales::@cs_ext_sales_price({type = DECIMAL}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["d_week_seq = (InitPlan expr_2).col1"], table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim_1::@d_date({type = DATE}), d_week_seq => @date_dim_1::@d_week_seq({type = INTEGER})}
    %3 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim_2::@d_date({type = DATE}), d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["d_week_seq = (InitPlan expr_1).col1"], table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim_3::@d_date({type = DATE}), d_week_seq => @date_dim_3::@d_week_seq({type = INTEGER})}
    %5 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim_4::@d_date({type = DATE}), d_date_sk => @date_dim_4::@d_date_sk({type = INTEGER})}
    %6 = dbq.scan  {pushdown = ["d_week_seq = (InitPlan expr_3).col1"], table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim_5::@d_date({type = DATE}), d_week_seq => @date_dim_5::@d_week_seq({type = INTEGER})}
    %7 = dbq.scan  {pushdown = ["d_date = '1998-06-23'"], rows = 1.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim_6::@d_date({type = DATE})}
    %8 = dbq.scan  {pushdown = ["d_date = '1998-06-23'"], rows = 1.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim_7::@d_date({type = DATE})}
    %9 = dbq.scan  {pushdown = ["d_date = '1998-06-23'"], rows = 1.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @date_dim_8::@d_date({type = DATE})}
    %10 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %11 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_item_id => @item_1::@i_item_id({type = VARCHAR}), i_item_sk => @item_1::@i_item_sk({type = INTEGER})}
    %12 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_item_id => @item_2::@i_item_id({type = VARCHAR}), i_item_sk => @item_2::@i_item_sk({type = INTEGER})}
    %13 = dbq.scan  {rows = 28801480.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_ext_sales_price => @store_sales::@ss_ext_sales_price({type = DECIMAL}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER})}
    %14 = dbq.scan  {rows = 7197632.0 : f64, table_identifier = "web_sales", total_rows = 7197632.0 : f64, pg_access = "seq", pg_indexes = "web_sales_pkey on (ws_item_sk ws_order_number)"} strategy = full columns: {ws_ext_sales_price => @web_sales::@ws_ext_sales_price({type = DECIMAL}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %15 = dbq.fence %1, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join semi @date_dim::@d_date = @date_dim_1::@d_date : BOOLEAN
      tuples.return
    } attributes {pg_method = "hash", pg_build = "right"}
    %16 = dbq.fence %0, %15 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @catalog_sales::@cs_sold_date_sk = @date_dim::@d_date_sk : BOOLEAN
      tuples.return
    }
    %17 = dbq.fence %16, %10 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @item::@i_item_sk = @catalog_sales::@cs_item_sk : BOOLEAN
      tuples.return
    }
    %18 = dbq.fence %8, %17 computes : [@t15::@c0({type = VARCHAR}),@t15::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @item::@i_item_id : VARCHAR
      duck.aggregate sum@catalog_sales::@cs_ext_sales_price : DECIMAL
      tuples.return
    } attributes {rows = 1373.0 : f64}
    %19 = dbq.fence %3, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join semi @date_dim_2::@d_date = @date_dim_3::@d_date : BOOLEAN
      tuples.return
    } attributes {pg_method = "hash", pg_build = "right"}
    %20 = dbq.fence %13, %19 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @store_sales::@ss_sold_date_sk = @date_dim_2::@d_date_sk : BOOLEAN
      tuples.return
    }
    %21 = dbq.fence %20, %11 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @item_1::@i_item_sk = @store_sales::@ss_item_sk : BOOLEAN
      tuples.return
    }
    %22 = dbq.fence %7, %21 computes : [@t16::@c0({type = VARCHAR}),@t16::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @item_1::@i_item_id : VARCHAR
      duck.aggregate sum@store_sales::@ss_ext_sales_price : DECIMAL
      tuples.return
    } attributes {rows = 2640.0 : f64}
    %23 = dbq.fence %5, %6 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join semi @date_dim_4::@d_date = @date_dim_5::@d_date : BOOLEAN
      tuples.return
    } attributes {pg_method = "hash", pg_build = "right"}
    %24 = dbq.fence %14, %23 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @web_sales::@ws_sold_date_sk = @date_dim_4::@d_date_sk : BOOLEAN
      tuples.return
    }
    %25 = dbq.fence %24, %12 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.join inner @item_2::@i_item_sk = @web_sales::@ws_item_sk : BOOLEAN
      tuples.return
    }
    %26 = dbq.fence %9, %25 computes : [@t17::@c0({type = VARCHAR}),@t17::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @item_2::@i_item_id : VARCHAR
      duck.aggregate sum@web_sales::@ws_ext_sales_price : DECIMAL
      tuples.return
    } attributes {rows = 690.0 : f64}
    %27 = dbq.join inner %26, %22  on [@t17::@c0] = [@t16::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 9.0 : f64, pg_method = "merge_materialize"}
    %28 = dbq.join inner %27, %18  on [@t16::@c0] = [@t15::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 1.0 : f64, pg_method = "merge_materialize"}
    %29 = dbq.aggregate %28 [] computes : [@out::@item_id({type = VARCHAR}),@out::@ss_item_rev({type = DECIMAL}),@out::@ss_dev({type = DECIMAL}),@out::@cs_item_rev({type = DECIMAL}),@out::@cs_dev({type = DECIMAL}),@out::@ws_item_rev({type = DECIMAL}),@out::@ws_dev({type = DECIMAL}),@out::@average({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t16::@c0 : VARCHAR
      duck.projection @t16::@c1 : DECIMAL
      duck.projection (@t16::@c1 / (((@t16::@c1 + @t15::@c1) + @t17::@c1) / '3')) * '100' : DECIMAL
      duck.projection @t15::@c1 : DECIMAL
      duck.projection (@t15::@c1 / (((@t16::@c1 + @t15::@c1) + @t17::@c1) / '3')) * '100' : DECIMAL
      duck.projection @t17::@c1 : DECIMAL
      duck.projection (@t17::@c1 / (((@t16::@c1 + @t15::@c1) + @t17::@c1) / '3')) * '100' : DECIMAL
      duck.projection ((@t16::@c1 + @t15::@c1) + @t17::@c1) / '3' : DECIMAL
      duck.filter @t16::@c1 >= (0.9 * @t15::@c1) : BOOLEAN
      duck.filter @t16::@c1 <= (1.1 * @t15::@c1) : BOOLEAN
      duck.filter @t15::@c1 >= (0.9 * @t16::@c1) : BOOLEAN
      duck.filter @t15::@c1 <= (1.1 * @t16::@c1) : BOOLEAN
      duck.filter @t15::@c1 >= (0.9 * @t17::@c1) : BOOLEAN
      duck.filter @t15::@c1 <= (1.1 * @t17::@c1) : BOOLEAN
      duck.filter @t17::@c1 >= (0.9 * @t15::@c1) : BOOLEAN
      duck.filter @t17::@c1 <= (1.1 * @t15::@c1) : BOOLEAN
      duck.filter @t16::@c1 >= (0.9 * @t17::@c1) : BOOLEAN
      duck.filter @t16::@c1 <= (1.1 * @t17::@c1) : BOOLEAN
      duck.filter @t17::@c1 >= (0.9 * @t16::@c1) : BOOLEAN
      duck.filter @t17::@c1 <= (1.1 * @t16::@c1) : BOOLEAN
      tuples.return
    }
    dbq.result %29 [@out::@item_id,@out::@ss_item_rev,@out::@ss_dev,@out::@cs_item_rev,@out::@cs_dev,@out::@ws_item_rev,@out::@ws_dev,@out::@average] => ["item_id", "ss_item_rev", "ss_dev", "cs_item_rev", "cs_dev", "ws_item_rev", "ws_dev", "average"] {result_id = 0 : i32, workers = 2}
    return
  }
}
