module {
  dbq.table @cte_inv {columns = {cov = VARCHAR, d_moy = VARCHAR, i_item_sk = VARCHAR, mean = VARCHAR, w_warehouse_sk = VARCHAR}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @inventory {columns = {inv_date_sk = INTEGER, inv_item_sk = INTEGER, inv_quantity_on_hand = INTEGER, inv_warehouse_sk = INTEGER}}
  dbq.table @item {columns = {i_item_sk = INTEGER}}
  dbq.table @warehouse {columns = {w_warehouse_name = VARCHAR, w_warehouse_sk = INTEGER}}
  func.func @main() {
    %5 = dbq.scan  {rows = 10.0 : f64, table_identifier = "warehouse", total_rows = 10.0 : f64, pg_access = "seq", pg_indexes = "warehouse_pkey on (w_warehouse_sk)"} strategy = full columns: {w_warehouse_name => @warehouse::@w_warehouse_name({type = VARCHAR}), w_warehouse_sk => @warehouse::@w_warehouse_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "index_only", pg_index = "item_pkey", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %0 = dbq.scan  {pushdown = ["d_year = 1998"], rows = 363.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64, pg_access = "seq", pg_indexes = "date_dim_pkey on (d_date_sk)"} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %3 = dbq.scan  {access_index = "inventory_pkey", access = "index", rows = 133111200.0 : f64, table_identifier = "inventory", total_rows = 133111200.0 : f64, pg_access = "seq", pg_indexes = "inventory_pkey on (inv_date_sk inv_item_sk inv_warehouse_sk)"} strategy = full columns: {inv_date_sk => @inventory::@inv_date_sk({type = INTEGER}), inv_item_sk => @inventory::@inv_item_sk({type = INTEGER}), inv_quantity_on_hand => @inventory::@inv_quantity_on_hand({type = INTEGER}), inv_warehouse_sk => @inventory::@inv_warehouse_sk({type = INTEGER})}
    %6 = dbq.join inner %0, %3  on [@date_dim::@d_date_sk] = [@inventory::@inv_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {method = "nested_loop", nulls_equal = [0 : i8], rows = 661465.0 : f64, pg_method = "hash"}
    %7 = dbq.join inner %4, %6  on [@item::@i_item_sk] = [@inventory::@inv_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 661465.0 : f64, pg_method = "hash"}
    %8 = dbq.join inner %5, %7  on [@warehouse::@w_warehouse_sk] = [@inventory::@inv_warehouse_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 661465.0 : f64, pg_method = "hash"}
    %2 = dbq.scan  {pushdown = ["d_moy = 5"], table_identifier = "cte_inv", total_rows = 0.0 : f64, pg_access = "cte_scan"} strategy = full columns: {cov => @inv2::@cov({type = VARCHAR}), d_moy => @inv2::@d_moy({type = VARCHAR}), i_item_sk => @inv2::@i_item_sk({type = VARCHAR}), mean => @inv2::@mean({type = VARCHAR}), w_warehouse_sk => @inv2::@w_warehouse_sk({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["d_moy = 4"], table_identifier = "cte_inv", total_rows = 0.0 : f64, pg_access = "cte_scan"} strategy = full columns: {cov => @inv1::@cov({type = VARCHAR}), d_moy => @inv1::@d_moy({type = VARCHAR}), i_item_sk => @inv1::@i_item_sk({type = VARCHAR}), mean => @inv1::@mean({type = VARCHAR}), w_warehouse_sk => @inv1::@w_warehouse_sk({type = VARCHAR})}
    %9 = dbq.join inner %2, %1  on [@inv2::@i_item_sk,@inv2::@w_warehouse_sk] = [@inv1::@i_item_sk,@inv1::@w_warehouse_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 30.0 : f64, pg_method = "merge"}
    %10 = dbq.fence %8, %9 computes : [@out::@w_warehouse_sk({type = INTEGER}),@out::@i_item_sk({type = INTEGER}),@out::@d_moy({type = INTEGER}),@out::@mean({type = DECIMAL}),@out::@cov({type = DECIMAL}),@out::@w_warehouse_sk_6({type = INTEGER}),@out::@i_item_sk_7({type = INTEGER}),@out::@d_moy_8({type = INTEGER}),@out::@mean_9({type = DECIMAL}),@out::@cov_10({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @inv1::@w_warehouse_sk : INTEGER
      duck.projection @inv1::@i_item_sk : INTEGER
      duck.projection @inv1::@d_moy : INTEGER
      duck.projection @inv1::@mean : DECIMAL
      duck.projection @inv1::@cov : DECIMAL
      duck.projection @inv2::@w_warehouse_sk : INTEGER
      duck.projection @inv2::@i_item_sk : INTEGER
      duck.projection @inv2::@d_moy : INTEGER
      duck.projection @inv2::@mean : DECIMAL
      duck.projection @inv2::@cov : DECIMAL
      duck.having CASE avg@inventory::@inv_quantity_on_hand WHEN '0' THEN '0' ELSE (stddev_samp@inventory::@inv_quantity_on_hand / avg@inventory::@inv_quantity_on_hand) END > '1' : BOOLEAN
      tuples.return
    }
    dbq.result %10 [@out::@w_warehouse_sk,@out::@i_item_sk,@out::@d_moy,@out::@mean,@out::@cov,@out::@w_warehouse_sk_6,@out::@i_item_sk_7,@out::@d_moy_8,@out::@mean_9,@out::@cov_10] => ["w_warehouse_sk", "i_item_sk", "d_moy", "mean", "cov", "w_warehouse_sk_6", "i_item_sk_7", "d_moy_8", "mean_9", "cov_10"] {result_id = 0 : i32, workers = 2}
    return
  }
}
