module {
  dbq.table @catalog_sales {columns = {cs_bill_cdemo_sk = INTEGER, cs_bill_hdemo_sk = INTEGER, cs_item_sk = INTEGER, cs_promo_sk = INTEGER, cs_quantity = INTEGER, cs_ship_date_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_marital_status = VARCHAR}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER, d_week_seq = INTEGER, d_year = INTEGER}}
  dbq.table @household_demographics {columns = {hd_buy_potential = VARCHAR, hd_demo_sk = INTEGER}}
  dbq.table @inventory {columns = {inv_date_sk = INTEGER, inv_item_sk = INTEGER, inv_quantity_on_hand = INTEGER, inv_warehouse_sk = INTEGER}}
  dbq.table @item {columns = {i_item_desc = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @promotion {columns = {p_promo_sk = INTEGER}}
  dbq.table @warehouse {columns = {w_warehouse_name = VARCHAR, w_warehouse_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14399790.0 : f64, table_identifier = "catalog_sales", total_rows = 14399790.0 : f64, pg_access = "seq", pg_indexes = "catalog_sales_pkey on (cs_item_sk cs_order_number)"} strategy = full columns: {cs_bill_cdemo_sk => @catalog_sales::@cs_bill_cdemo_sk({type = INTEGER}), cs_bill_hdemo_sk => @catalog_sales::@cs_bill_hdemo_sk({type = INTEGER}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_promo_sk => @catalog_sales::@cs_promo_sk({type = INTEGER}), cs_quantity => @catalog_sales::@cs_quantity({type = INTEGER}), cs_ship_date_sk => @catalog_sales::@cs_ship_date_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["cd_marital_status = 'D'"], rows = 392291.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64, pg_access = "index", pg_index = "customer_demographics_pkey", pg_indexes = "customer_demographics_pkey on (cd_demo_sk)"} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER}), cd_marital_status => @customer_demographics::@cd_marital_status({type = VARCHAR})}
    %2 = dbq.scan  {pushdown = ["d_year = 1998"], rows = 363.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @d1::@d_date({type = DATE}), d_date_sk => @d1::@d_date_sk({type = INTEGER}), d_week_seq => @d1::@d_week_seq({type = INTEGER}), d_year => @d1::@d_year({type = INTEGER})}
    %3 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @d2::@d_date_sk({type = INTEGER}), d_week_seq => @d2::@d_week_seq({type = INTEGER})}
    %4 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "index", pg_index = "date_dim_pkey", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date => @d3::@d_date({type = DATE}), d_date_sk => @d3::@d_date_sk({type = INTEGER})}
    %5 = dbq.scan  {pushdown = ["hd_buy_potential = '>10000'"], rows = 1200.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64, pg_access = "index", pg_index = "household_demographics_pkey", pg_indexes = "household_demographics_pkey on (hd_demo_sk)"} strategy = full columns: {hd_buy_potential => @household_demographics::@hd_buy_potential({type = VARCHAR}), hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 133111200.0 : f64, table_identifier = "inventory", total_rows = 133111200.0 : f64, pg_access = "index", pg_index = "inventory_pkey", pg_indexes = "inventory_pkey on (inv_date_sk inv_item_sk inv_warehouse_sk)"} strategy = full columns: {inv_date_sk => @inventory::@inv_date_sk({type = INTEGER}), inv_item_sk => @inventory::@inv_item_sk({type = INTEGER}), inv_quantity_on_hand => @inventory::@inv_quantity_on_hand({type = INTEGER}), inv_warehouse_sk => @inventory::@inv_warehouse_sk({type = INTEGER})}
    %7 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_item_desc => @item::@i_item_desc({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %8 = dbq.scan  {rows = 500.0 : f64, table_identifier = "promotion", total_rows = 500.0 : f64, pg_access = "seq", pg_indexes = "promotion_pkey on (p_promo_sk)"} strategy = full columns: {p_promo_sk => @promotion::@p_promo_sk({type = INTEGER})}
    %9 = dbq.scan  {rows = 10.0 : f64, table_identifier = "warehouse", total_rows = 10.0 : f64, pg_access = "seq", pg_indexes = "warehouse_pkey on (w_warehouse_sk)"} strategy = full columns: {w_warehouse_name => @warehouse::@w_warehouse_name({type = VARCHAR}), w_warehouse_sk => @warehouse::@w_warehouse_sk({type = INTEGER})}
    %10 = dbq.join inner %2, %0  on [@d1::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 71220.0 : f64, pg_method = "hash"}
    %11 = dbq.join inner %5, %10  on [@household_demographics::@hd_demo_sk] = [@catalog_sales::@cs_bill_hdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 11812.0 : f64, pg_method = "nested_loop_memoize"}
    %12 = dbq.join inner %4, %11  on [@d3::@d_date_sk] = [@catalog_sales::@cs_ship_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 3918.0 : f64, pg_method = "nested_loop"}
    %13 = dbq.join inner %1, %12  on [@customer_demographics::@cd_demo_sk] = [@catalog_sales::@cs_bill_cdemo_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 796.0 : f64, pg_method = "nested_loop"}
    %14 = dbq.join inner %3, %13  on [@d2::@d_week_seq] = [@d1::@d_week_seq] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5567.0 : f64, pg_method = "hash"}
    %15 = dbq.join inner %6, %14  on [@inventory::@inv_item_sk,@inventory::@inv_date_sk] = [@catalog_sales::@cs_item_sk,@d2::@d_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 39.0 : f64, pg_method = "nested_loop"}
    %16 = dbq.join inner %9, %15  on [@warehouse::@w_warehouse_sk] = [@inventory::@inv_warehouse_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 39.0 : f64, pg_method = "nested_loop_materialize"}
    %17 = dbq.join inner %7, %16  on [@item::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 39.0 : f64, pg_method = "nested_loop"}
    %18 = dbq.fence %17, %8 computes : [@out::@i_item_desc({type = VARCHAR}),@out::@w_warehouse_name({type = VARCHAR}),@out::@d_week_seq({type = INTEGER}),@out::@no_promo({type = BIGINT}),@out::@promo({type = BIGINT}),@out::@total_cnt({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.aggregate @item::@i_item_desc : VARCHAR
      duck.aggregate @warehouse::@w_warehouse_name : VARCHAR
      duck.aggregate @d1::@d_week_seq : INTEGER
      duck.aggregate sum(CASE WHEN (@promotion::@p_promo_sk IS NULL) THEN 1 ELSE 0 END) : BIGINT
      duck.aggregate sum(CASE WHEN (@promotion::@p_promo_sk IS NOT NULL) THEN 1 ELSE 0 END) : BIGINT
      duck.aggregate count(*) : BIGINT
      duck.join left @catalog_sales::@cs_promo_sk = @promotion::@p_promo_sk : BOOLEAN
      duck.filter @d3::@d_date > (@d1::@d_date + '5 days') : BOOLEAN
      duck.filter @inventory::@inv_quantity_on_hand < @catalog_sales::@cs_quantity : BOOLEAN
      tuples.return
    } attributes {pg_method = "nested_loop_materialize", pg_build = "right"}
    dbq.result %18 [@out::@i_item_desc,@out::@w_warehouse_name,@out::@d_week_seq,@out::@no_promo,@out::@promo,@out::@total_cnt] => ["i_item_desc", "w_warehouse_name", "d_week_seq", "no_promo", "promo", "total_cnt"] {result_id = 0 : i32, workers = 2}
    return
  }
}
