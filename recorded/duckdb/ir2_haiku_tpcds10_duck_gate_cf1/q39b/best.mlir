module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @inventory {columns = {inv_date_sk = INTEGER, inv_item_sk = INTEGER, inv_quantity_on_hand = INTEGER, inv_warehouse_sk = INTEGER}}
  dbq.table @item {columns = {i_item_sk = INTEGER}}
  dbq.table @warehouse {columns = {w_warehouse_name = VARCHAR, w_warehouse_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 133110000.0 : f64, table_identifier = "inventory", total_rows = 133110000.0 : f64} strategy = full columns: {inv_date_sk => @inventory::@inv_date_sk({type = INTEGER}), inv_item_sk => @inventory::@inv_item_sk({type = INTEGER}), inv_quantity_on_hand => @inventory::@inv_quantity_on_hand({type = INTEGER}), inv_warehouse_sk => @inventory::@inv_warehouse_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %2 = dbq.scan  {rows = 10.0 : f64, table_identifier = "warehouse", total_rows = 10.0 : f64} strategy = full columns: {w_warehouse_name => @warehouse::@w_warehouse_name({type = VARCHAR}), w_warehouse_sk => @warehouse::@w_warehouse_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["d_year = CAST(1998 AS INTEGER)"], rows = 285.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %4 = dbq.join inner %3, %0  on [@date_dim::@d_date_sk] = [@inventory::@inv_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 103865.0 : f64}
    %5 = dbq.join inner %2, %4  on [@warehouse::@w_warehouse_sk] = [@inventory::@inv_warehouse_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 94423.0 : f64}
    %6 = dbq.join inner %1, %5  on [@item::@i_item_sk] = [@inventory::@inv_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 100297.0 : f64}
    %7 = dbq.aggregate %6 [] computes : [@out::@w_warehouse_name({type = VARCHAR}),@out::@w_warehouse_sk({type = INTEGER}),@out::@i_item_sk({type = INTEGER}),@out::@d_moy({type = INTEGER}),@out::@stdev({type = DOUBLE}),@out::@mean({type = DOUBLE}),@out::@cov({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection w_warehouse_name : VARCHAR
      duck.projection w_warehouse_sk : INTEGER
      duck.projection i_item_sk : INTEGER
      duck.projection d_moy : INTEGER
      duck.projection stdev : DOUBLE
      duck.projection mean : DOUBLE
      duck.projection CASE  WHEN ((mean = CAST(0 AS DOUBLE))) THEN (CAST(NULL AS DOUBLE)) ELSE (stdev / mean) END : DOUBLE
      duck.filter (CASE  WHEN ((mean = CAST(0 AS DOUBLE))) THEN (CAST(0 AS DOUBLE)) ELSE (stdev / mean) END > CAST(1 AS DOUBLE)) : BOOLEAN
      duck.projection w_warehouse_name : VARCHAR
      duck.projection w_warehouse_sk : INTEGER
      duck.projection i_item_sk : INTEGER
      duck.projection d_moy : INTEGER
      duck.projection stdev : DOUBLE
      duck.projection mean : DOUBLE
      duck.aggregate @warehouse::@w_warehouse_name : VARCHAR
      duck.aggregate @warehouse::@w_warehouse_sk : INTEGER
      duck.aggregate @item::@i_item_sk : INTEGER
      duck.aggregate @date_dim::@d_moy : INTEGER
      duck.aggregate stddev_samp(CAST(@inventory::@inv_quantity_on_hand AS DOUBLE)) : DOUBLE
      duck.aggregate avg(@inventory::@inv_quantity_on_hand) : DOUBLE
      duck.projection w_warehouse_sk : INTEGER
      duck.projection i_item_sk : INTEGER
      duck.projection d_moy : INTEGER
      duck.projection mean : DOUBLE
      duck.projection cov : DOUBLE
      duck.projection w_warehouse_sk : INTEGER
      duck.projection i_item_sk : INTEGER
      duck.projection d_moy : INTEGER
      duck.projection mean : DOUBLE
      duck.projection cov : DOUBLE
      duck.filter (i_item_sk = i_item_sk) : BOOLEAN
      duck.filter (w_warehouse_sk = w_warehouse_sk) : BOOLEAN
      duck.filter (d_moy = CAST(4 AS INTEGER)) : BOOLEAN
      duck.filter (d_moy = (4 + 1)) : BOOLEAN
      duck.filter (cov > CAST(1.5 AS DOUBLE)) : BOOLEAN
      tuples.return
    }
    dbq.result %7 [@out::@w_warehouse_name,@out::@w_warehouse_sk,@out::@i_item_sk,@out::@d_moy,@out::@stdev,@out::@mean,@out::@cov] => ["w_warehouse_name", "w_warehouse_sk", "i_item_sk", "d_moy", "stdev", "mean", "cov"] {result_id = 0 : i32, workers = 8}
    return
  }
}
