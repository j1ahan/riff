module {
  dbq.table @catalog_returns {columns = {cr_item_sk = INTEGER, cr_order_number = INTEGER}}
  dbq.table @catalog_sales {columns = {cs_bill_cdemo_sk = INTEGER, cs_bill_hdemo_sk = INTEGER, cs_item_sk = INTEGER, cs_order_number = INTEGER, cs_promo_sk = INTEGER, cs_quantity = INTEGER, cs_ship_date_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @customer_demographics {columns = {cd_demo_sk = INTEGER, cd_marital_status = VARCHAR}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER, d_week_seq = INTEGER, d_year = INTEGER}}
  dbq.table @household_demographics {columns = {hd_buy_potential = VARCHAR, hd_demo_sk = INTEGER}}
  dbq.table @inventory {columns = {inv_date_sk = INTEGER, inv_item_sk = INTEGER, inv_quantity_on_hand = INTEGER, inv_warehouse_sk = INTEGER}}
  dbq.table @item {columns = {i_item_desc = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @promotion {columns = {p_promo_sk = INTEGER}}
  dbq.table @warehouse {columns = {w_warehouse_name = VARCHAR, w_warehouse_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_bill_cdemo_sk => @catalog_sales::@cs_bill_cdemo_sk({type = INTEGER}), cs_bill_hdemo_sk => @catalog_sales::@cs_bill_hdemo_sk({type = INTEGER}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_order_number => @catalog_sales::@cs_order_number({type = INTEGER}), cs_promo_sk => @catalog_sales::@cs_promo_sk({type = INTEGER}), cs_quantity => @catalog_sales::@cs_quantity({type = INTEGER}), cs_ship_date_sk => @catalog_sales::@cs_ship_date_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 133110000.0 : f64, table_identifier = "inventory", total_rows = 133110000.0 : f64} strategy = full columns: {inv_date_sk => @inventory::@inv_date_sk({type = INTEGER}), inv_item_sk => @inventory::@inv_item_sk({type = INTEGER}), inv_quantity_on_hand => @inventory::@inv_quantity_on_hand({type = INTEGER}), inv_warehouse_sk => @inventory::@inv_warehouse_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 10.0 : f64, table_identifier = "warehouse", total_rows = 10.0 : f64} strategy = full columns: {w_warehouse_name => @warehouse::@w_warehouse_name({type = VARCHAR}), w_warehouse_sk => @warehouse::@w_warehouse_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_desc => @item::@i_item_desc({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 384160.0 : f64, table_identifier = "customer_demographics", total_rows = 1920800.0 : f64} strategy = full columns: {cd_demo_sk => @customer_demographics::@cd_demo_sk({type = INTEGER}), cd_marital_status => @customer_demographics::@cd_marital_status({type = VARCHAR})}
    %5 = dbq.scan  {rows = 1200.0 : f64, table_identifier = "household_demographics", total_rows = 7200.0 : f64} strategy = full columns: {hd_buy_potential => @household_demographics::@hd_buy_potential({type = VARCHAR}), hd_demo_sk => @household_demographics::@hd_demo_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @d1::@d_date({type = DATE}), d_date_sk => @d1::@d_date_sk({type = INTEGER}), d_week_seq => @d1::@d_week_seq({type = INTEGER}), d_year => @d1::@d_year({type = INTEGER})}
    %7 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d2::@d_date_sk({type = INTEGER}), d_week_seq => @d2::@d_week_seq({type = INTEGER})}
    %8 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @d3::@d_date({type = DATE}), d_date_sk => @d3::@d_date_sk({type = INTEGER})}
    %9 = dbq.scan  {rows = 500.0 : f64, table_identifier = "promotion", total_rows = 500.0 : f64} strategy = full columns: {p_promo_sk => @promotion::@p_promo_sk({type = INTEGER})}
    %10 = dbq.scan  {rows = 1439749.0 : f64, table_identifier = "catalog_returns", total_rows = 1439749.0 : f64} strategy = full columns: {cr_item_sk => @catalog_returns::@cr_item_sk({type = INTEGER}), cr_order_number => @catalog_returns::@cr_order_number({type = INTEGER})}
    %11 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join inner (@catalog_sales::@cs_item_sk = @inventory::@inv_item_sk) : BOOLEAN
      tuples.return
    }
    %12 = dbq.fence %11, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join inner (@inventory::@inv_warehouse_sk = @warehouse::@w_warehouse_sk) : BOOLEAN
      tuples.return
    }
    %13 = dbq.fence %12, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join inner (@catalog_sales::@cs_item_sk = @item::@i_item_sk) : BOOLEAN
      tuples.return
    }
    %14 = dbq.fence %13, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join inner (@catalog_sales::@cs_bill_cdemo_sk = @customer_demographics::@cd_demo_sk) : BOOLEAN
      tuples.return
    }
    %15 = dbq.fence %14, %5 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join inner (@catalog_sales::@cs_bill_hdemo_sk = @household_demographics::@hd_demo_sk) : BOOLEAN
      tuples.return
    }
    %16 = dbq.fence %15, %6 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join inner (@catalog_sales::@cs_sold_date_sk = @d1::@d_date_sk) : BOOLEAN
      tuples.return
    }
    %17 = dbq.fence %16, %7 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join inner (@inventory::@inv_date_sk = @d2::@d_date_sk) : BOOLEAN
      tuples.return
    }
    %18 = dbq.fence %17, %8 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join inner (@catalog_sales::@cs_ship_date_sk = @d3::@d_date_sk) : BOOLEAN
      tuples.return
    }
    %19 = dbq.fence %18, %9 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.comparison_join left (@catalog_sales::@cs_promo_sk = @promotion::@p_promo_sk) : BOOLEAN
      tuples.return
    }
    %20 = dbq.fence %19, %10 computes : [@out::@i_item_desc({type = VARCHAR}),@out::@w_warehouse_name({type = VARCHAR}),@out::@d_week_seq({type = INTEGER}),@out::@no_promo({type = HUGEINT}),@out::@promo({type = HUGEINT}),@out::@total_cnt({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection i_item_desc : VARCHAR
      duck.projection w_warehouse_name : VARCHAR
      duck.projection d_week_seq : INTEGER
      duck.projection no_promo : HUGEINT
      duck.projection promo : HUGEINT
      duck.projection total_cnt : BIGINT
      duck.aggregate @item::@i_item_desc : VARCHAR
      duck.aggregate @warehouse::@w_warehouse_name : VARCHAR
      duck.aggregate @d1::@d_week_seq : INTEGER
      duck.aggregate sum(CASE  WHEN ((@promotion::@p_promo_sk IS NULL)) THEN (CAST(1 AS INTEGER)) ELSE CAST(0 AS INTEGER) END) : HUGEINT
      duck.aggregate sum(CASE  WHEN ((@promotion::@p_promo_sk IS NOT NULL)) THEN (CAST(1 AS INTEGER)) ELSE CAST(0 AS INTEGER) END) : HUGEINT
      duck.aggregate count_star() : BIGINT
      duck.filter (@d1::@d_week_seq = @d2::@d_week_seq) : BOOLEAN
      duck.filter (@inventory::@inv_quantity_on_hand < @catalog_sales::@cs_quantity) : BOOLEAN
      duck.filter (CAST(@d3::@d_date AS TIMESTAMP) > (@d1::@d_date + '5 days'::INTERVAL)) : BOOLEAN
      duck.filter (@household_demographics::@hd_buy_potential = CAST('>10000' AS VARCHAR)) : BOOLEAN
      duck.filter (@d1::@d_year = CAST(1998 AS INTEGER)) : BOOLEAN
      duck.filter (@customer_demographics::@cd_marital_status = CAST('D' AS VARCHAR)) : BOOLEAN
      duck.comparison_join left (@catalog_sales::@cs_item_sk = @catalog_returns::@cr_item_sk) : BOOLEAN
      duck.comparison_join left (@catalog_sales::@cs_order_number = @catalog_returns::@cr_order_number) : BOOLEAN
      tuples.return
    }
    dbq.result %20 [@out::@i_item_desc,@out::@w_warehouse_name,@out::@d_week_seq,@out::@no_promo,@out::@promo,@out::@total_cnt] => ["i_item_desc", "w_warehouse_name", "d_week_seq", "no_promo", "promo", "total_cnt"] {result_id = 0 : i32, workers = 8}
    return
  }
}
