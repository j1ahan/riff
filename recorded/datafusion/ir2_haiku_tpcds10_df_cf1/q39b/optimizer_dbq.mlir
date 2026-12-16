module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_moy = INTEGER, d_year = INTEGER}}
  dbq.table @inventory {columns = {inv_date_sk = INTEGER, inv_item_sk = INTEGER, inv_quantity_on_hand = INTEGER, inv_warehouse_sk = INTEGER}}
  dbq.table @item {columns = {i_item_sk = INTEGER}}
  dbq.table @warehouse {columns = {w_warehouse_name = VARCHAR, w_warehouse_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(d_moy = Int32(4)) AND (d_year = Int32(1998))"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_moy => @date_dim::@d_moy({type = INTEGER}), d_year => @date_dim::@d_year({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(d_moy = Int32(5)) AND (d_year = Int32(1998))"], rows = 31.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_moy => @date_dim_2::@d_moy({type = INTEGER}), d_year => @date_dim_2::@d_year({type = INTEGER})}
    %2 = dbq.scan  {rows = 133110000.0 : f64, table_identifier = "inventory", total_rows = 133110000.0 : f64} strategy = full columns: {inv_date_sk => @inventory::@inv_date_sk({type = INTEGER}), inv_item_sk => @inventory::@inv_item_sk({type = INTEGER}), inv_quantity_on_hand => @inventory::@inv_quantity_on_hand({type = INTEGER}), inv_warehouse_sk => @inventory::@inv_warehouse_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 133110000.0 : f64, table_identifier = "inventory", total_rows = 133110000.0 : f64} strategy = full columns: {inv_date_sk => @inventory_2::@inv_date_sk({type = INTEGER}), inv_item_sk => @inventory_2::@inv_item_sk({type = INTEGER}), inv_quantity_on_hand => @inventory_2::@inv_quantity_on_hand({type = INTEGER}), inv_warehouse_sk => @inventory_2::@inv_warehouse_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_sk => @item_2::@i_item_sk({type = INTEGER})}
    %6 = dbq.scan  {rows = 10.0 : f64, table_identifier = "warehouse", total_rows = 10.0 : f64} strategy = full columns: {w_warehouse_name => @warehouse::@w_warehouse_name({type = VARCHAR}), w_warehouse_sk => @warehouse::@w_warehouse_sk({type = INTEGER})}
    %7 = dbq.scan  {rows = 10.0 : f64, table_identifier = "warehouse", total_rows = 10.0 : f64} strategy = full columns: {w_warehouse_name => @warehouse_2::@w_warehouse_name({type = VARCHAR}), w_warehouse_sk => @warehouse_2::@w_warehouse_sk({type = INTEGER})}
    %8 = dbq.join inner %4, %2  on [@item::@i_item_sk] = [@inventory::@inv_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 133110000.0 : f64}
    %9 = dbq.join inner %6, %8  on [@warehouse::@w_warehouse_sk] = [@inventory::@inv_warehouse_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 133110000.0 : f64}
    %10 = dbq.join inner %0, %9  on [@date_dim::@d_date_sk] = [@inventory::@inv_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2266013.0 : f64}
    %11 = dbq.fence %10 computes : [@t8::@c0({type = INTEGER}),@t8::@c1({type = INTEGER}),@t8::@c2({type = INTEGER}),@t8::@c3({type = DOUBLE}),@t8::@c4({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: inv1 : VARCHAR
      duck.subqueryalias SubqueryAlias: inv : VARCHAR
      duck.projection foo.w_warehouse_sk : INTEGER
      duck.projection foo.i_item_sk : INTEGER
      duck.projection foo.d_moy : INTEGER
      duck.projection foo.mean : DOUBLE
      duck.projection CASE foo.mean WHEN Float64(0) THEN Float64(NULL) ELSE foo.stdev / foo.mean END AS cov : DOUBLE
      duck.subqueryalias SubqueryAlias: foo : VARCHAR
      duck.projection warehouse.w_warehouse_sk : INTEGER
      duck.projection item.i_item_sk : INTEGER
      duck.projection date_dim.d_moy : INTEGER
      duck.projection stddev(inventory.inv_quantity_on_hand) AS stdev : DOUBLE
      duck.projection avg(inventory.inv_quantity_on_hand) AS mean : DOUBLE
      duck.filter Filter: CASE avg(inventory.inv_quantity_on_hand) WHEN Float64(0) THEN Float64(NULL) ELSE stddev(inventory.inv_quantity_on_hand) / avg(inventory.inv_quantity_on_hand) END > Float64(1.5) AND CASE avg(inventory.inv_quantity_on_hand) WHEN Float64(0) THEN Float64(0) ELSE stddev(inventory.inv_quantity_on_hand) / avg(inventory.inv_quantity_on_hand) END > Float64(1) : VARCHAR
      duck.projection warehouse.w_warehouse_sk : INTEGER
      duck.projection item.i_item_sk : INTEGER
      duck.projection date_dim.d_moy : INTEGER
      duck.projection stddev(inventory.inv_quantity_on_hand) : DOUBLE
      duck.projection avg(inventory.inv_quantity_on_hand) : DOUBLE
      duck.aggregate @warehouse::@w_warehouse_name : VARCHAR
      duck.aggregate @warehouse::@w_warehouse_sk : INTEGER
      duck.aggregate @item::@i_item_sk : INTEGER
      duck.aggregate @date_dim::@d_moy : INTEGER
      duck.aggregate stddev(@inventory::@inv_quantity_on_hand) : DOUBLE
      duck.aggregate avg(CAST(@inventory::@inv_quantity_on_hand AS Float64)) : DOUBLE
      duck.projection @inventory::@inv_quantity_on_hand : INTEGER
      duck.projection @item::@i_item_sk : INTEGER
      duck.projection @warehouse::@w_warehouse_sk : INTEGER
      duck.projection @warehouse::@w_warehouse_name : VARCHAR
      duck.projection @date_dim::@d_moy : INTEGER
      tuples.return
    } attributes {rows = 453203.0 : f64}
    %12 = dbq.join inner %5, %3  on [@item_2::@i_item_sk] = [@inventory_2::@inv_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 133110000.0 : f64}
    %13 = dbq.join inner %7, %12  on [@warehouse_2::@w_warehouse_sk] = [@inventory_2::@inv_warehouse_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 133110000.0 : f64}
    %14 = dbq.join inner %1, %13  on [@date_dim_2::@d_date_sk] = [@inventory_2::@inv_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2266013.0 : f64}
    %15 = dbq.fence %14 computes : [@t9::@c0({type = INTEGER}),@t9::@c1({type = INTEGER}),@t9::@c2({type = INTEGER}),@t9::@c3({type = DOUBLE}),@t9::@c4({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: inv2 : VARCHAR
      duck.subqueryalias SubqueryAlias: inv : VARCHAR
      duck.projection foo.w_warehouse_sk : INTEGER
      duck.projection foo.i_item_sk : INTEGER
      duck.projection foo.d_moy : INTEGER
      duck.projection foo.mean : DOUBLE
      duck.projection CASE foo.mean WHEN Float64(0) THEN Float64(NULL) ELSE foo.stdev / foo.mean END AS cov : DOUBLE
      duck.subqueryalias SubqueryAlias: foo : VARCHAR
      duck.projection warehouse.w_warehouse_sk : INTEGER
      duck.projection item.i_item_sk : INTEGER
      duck.projection date_dim.d_moy : INTEGER
      duck.projection stddev(inventory.inv_quantity_on_hand) AS stdev : DOUBLE
      duck.projection avg(inventory.inv_quantity_on_hand) AS mean : DOUBLE
      duck.filter Filter: CASE avg(inventory.inv_quantity_on_hand) WHEN Float64(0) THEN Float64(0) ELSE stddev(inventory.inv_quantity_on_hand) / avg(inventory.inv_quantity_on_hand) END > Float64(1) : VARCHAR
      duck.projection warehouse.w_warehouse_sk : INTEGER
      duck.projection item.i_item_sk : INTEGER
      duck.projection date_dim.d_moy : INTEGER
      duck.projection stddev(inventory.inv_quantity_on_hand) : DOUBLE
      duck.projection avg(inventory.inv_quantity_on_hand) : DOUBLE
      duck.aggregate @warehouse_2::@w_warehouse_name : VARCHAR
      duck.aggregate @warehouse_2::@w_warehouse_sk : INTEGER
      duck.aggregate @item_2::@i_item_sk : INTEGER
      duck.aggregate @date_dim_2::@d_moy : INTEGER
      duck.aggregate stddev(@inventory_2::@inv_quantity_on_hand) : DOUBLE
      duck.aggregate avg(CAST(@inventory_2::@inv_quantity_on_hand AS Float64)) : DOUBLE
      duck.projection @inventory_2::@inv_quantity_on_hand : INTEGER
      duck.projection @item_2::@i_item_sk : INTEGER
      duck.projection @warehouse_2::@w_warehouse_sk : INTEGER
      duck.projection @warehouse_2::@w_warehouse_name : VARCHAR
      duck.projection @date_dim_2::@d_moy : INTEGER
      tuples.return
    } attributes {rows = 453203.0 : f64}
    %16 = dbq.join inner %11, %15  on [@t8::@c1,@t8::@c0] = [@t9::@c1,@t9::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8]}
    %17 = dbq.aggregate %16 [] computes : [@out::@c({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: inv1.w_warehouse_sk ASC NULLS LAST, inv1.i_item_sk ASC NULLS LAST, inv1.d_moy ASC NULLS LAST, inv1.mean ASC NULLS LAST, inv1.cov ASC NULLS LAST, inv2.d_moy ASC NULLS LAST, inv2.mean ASC NULLS LAST, inv2.cov ASC NULLS LAST : VARCHAR
      tuples.return
    }
    dbq.result %17 [@out::@c] => ["c"] {result_id = 0 : i32, workers = 8}
    return
  }
}
