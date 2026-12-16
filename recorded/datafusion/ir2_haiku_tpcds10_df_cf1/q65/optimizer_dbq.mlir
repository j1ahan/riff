module {
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_month_seq = INTEGER}}
  dbq.table @item {columns = {i_brand = VARCHAR, i_current_price = DECIMAL, i_item_desc = VARCHAR, i_item_sk = INTEGER, i_wholesale_cost = DECIMAL}}
  dbq.table @store {columns = {s_store_name = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_sales {columns = {ss_item_sk = INTEGER, ss_sales_price = DECIMAL, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(d_month_seq >= Int32(1206)) AND (d_month_seq <= Int32(1217))"], rows = 366.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim::@d_month_seq({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["(d_month_seq >= Int32(1206)) AND (d_month_seq <= Int32(1217))"], rows = 366.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER}), d_month_seq => @date_dim_2::@d_month_seq({type = INTEGER})}
    %2 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_brand => @item::@i_brand({type = VARCHAR}), i_current_price => @item::@i_current_price({type = DECIMAL}), i_item_desc => @item::@i_item_desc({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER}), i_wholesale_cost => @item::@i_wholesale_cost({type = DECIMAL})}
    %3 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_store_name => @store::@s_store_name({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_sales_price => @store_sales::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER})}
    %5 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_item_sk => @store_sales_2::@ss_item_sk({type = INTEGER}), ss_sales_price => @store_sales_2::@ss_sales_price({type = DECIMAL}), ss_sold_date_sk => @store_sales_2::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales_2::@ss_store_sk({type = INTEGER})}
    %6 = dbq.join inner %0, %4  on [@date_dim::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5769656.0 : f64}
    %7 = dbq.fence %6 computes : [@t7::@c0({type = INTEGER}),@t7::@c1({type = INTEGER}),@t7::@c2({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: sc : VARCHAR
      duck.projection store_sales.ss_store_sk : INTEGER
      duck.projection store_sales.ss_item_sk : INTEGER
      duck.projection sum(store_sales.ss_sales_price) AS revenue : DECIMAL
      duck.aggregate @store_sales::@ss_store_sk : INTEGER
      duck.aggregate @store_sales::@ss_item_sk : INTEGER
      duck.aggregate sum(@store_sales::@ss_sales_price) : DECIMAL
      duck.projection @store_sales::@ss_item_sk : INTEGER
      duck.projection @store_sales::@ss_store_sk : INTEGER
      duck.projection @store_sales::@ss_sales_price : DECIMAL
      tuples.return
    } attributes {rows = 5769656.0 : f64}
    %8 = dbq.join inner %3, %7  on [@store::@s_store_sk] = [@t7::@c0] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %9 = dbq.join inner %8, %2  on [@t7::@c1] = [@item::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8]}
    %10 = dbq.fence %9 computes : [@t6::@c0({type = VARCHAR}),@t6::@c1({type = INTEGER}),@t6::@c2({type = DECIMAL}),@t6::@c3({type = VARCHAR}),@t6::@c4({type = DECIMAL}),@t6::@c5({type = DECIMAL}),@t6::@c6({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @store::@s_store_name : VARCHAR
      duck.projection @t7::@c0 : INTEGER
      duck.projection @t7::@c2 : DECIMAL
      duck.projection @item::@i_item_desc : VARCHAR
      duck.projection @item::@i_current_price : DECIMAL
      duck.projection @item::@i_wholesale_cost : DECIMAL
      duck.projection @item::@i_brand : VARCHAR
      tuples.return
    }
    %11 = dbq.join inner %1, %5  on [@date_dim_2::@d_date_sk] = [@store_sales_2::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 5769656.0 : f64}
    %12 = dbq.fence %11 computes : [@t8::@c0({type = INTEGER}),@t8::@c1({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: sb : VARCHAR
      duck.projection sa.ss_store_sk : INTEGER
      duck.projection avg(sa.revenue) AS ave : DECIMAL
      duck.aggregate sa.ss_store_sk : INTEGER
      duck.aggregate avg(sa.revenue) : DECIMAL
      duck.subqueryalias SubqueryAlias: sa : VARCHAR
      duck.projection store_sales.ss_store_sk : INTEGER
      duck.projection sum(store_sales.ss_sales_price) AS revenue : DECIMAL
      duck.aggregate @store_sales_2::@ss_store_sk : INTEGER
      duck.aggregate @store_sales_2::@ss_item_sk : INTEGER
      duck.aggregate sum(@store_sales_2::@ss_sales_price) : DECIMAL
      duck.projection @store_sales_2::@ss_item_sk : INTEGER
      duck.projection @store_sales_2::@ss_store_sk : INTEGER
      duck.projection @store_sales_2::@ss_sales_price : DECIMAL
      tuples.return
    }
    %13 = dbq.fence %10, %12 computes : [@out::@s_store_name({type = VARCHAR}),@out::@i_item_desc({type = VARCHAR}),@out::@revenue({type = DECIMAL}),@out::@i_current_price({type = DECIMAL}),@out::@i_wholesale_cost({type = DECIMAL}),@out::@i_brand({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: store.s_store_name ASC NULLS LAST, item.i_item_desc ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection @t6::@c0 : VARCHAR
      duck.projection @t6::@c3 : VARCHAR
      duck.projection @t6::@c2 : DECIMAL
      duck.projection @t6::@c4 : DECIMAL
      duck.projection @t6::@c5 : DECIMAL
      duck.projection @t6::@c6 : VARCHAR
      duck.join inner Inner Join: sc.ss_store_sk = sb.ss_store_sk Filter: CAST(sc.revenue AS Decimal128(30, 15)) <= CAST(Float64(0.1) * CAST(sb.ave AS Float64) AS Decimal128(30, 15)) : VARCHAR
      tuples.return
    }
    dbq.result %13 [@out::@s_store_name,@out::@i_item_desc,@out::@revenue,@out::@i_current_price,@out::@i_wholesale_cost,@out::@i_brand] => ["s_store_name", "i_item_desc", "revenue", "i_current_price", "i_wholesale_cost", "i_brand"] {result_id = 0 : i32, workers = 8}
    return
  }
}
