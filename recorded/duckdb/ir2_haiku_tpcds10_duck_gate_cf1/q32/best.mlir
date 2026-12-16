module {
  dbq.table @catalog_sales {columns = {cs_ext_discount_amt = DECIMAL(7,2), cs_item_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @item {columns = {i_item_sk = INTEGER, i_manufact_id = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_ext_discount_amt => @catalog_sales::@cs_ext_discount_amt({type = DECIMAL(7,2)}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {pushdown = ["i_manufact_id = CAST(994 AS INTEGER)"], rows = 83.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manufact_id => @item::@i_manufact_id({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["CAST(d_date AS TIMESTAMP) BETWEEN CAST('2001-03-14' AS TIMESTAMP) AND ('2001-03-14'::DATE + '90 days'::INTERVAL)"], rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %3 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_ext_discount_amt => @catalog_sales_2::@cs_ext_discount_amt({type = DECIMAL(7,2)}), cs_item_sk => @catalog_sales_2::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales_2::@cs_sold_date_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 73049.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_2::@d_date({type = DATE}), d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER})}
    %5 = dbq.join inner %1, %0  on [@item::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 12434.0 : f64}
    %6 = dbq.join inner %2, %5  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 2486.0 : f64}
    %7 = dbq.fence %6 computes : [@t20::@c0({type = INTEGER}),@t20::@c1({type = INTEGER}),@t20::@c2({type = DECIMAL(7,2)}),@t20::@c3({type = INTEGER}),@t20::@c4({type = INTEGER}),@t20::@c5({type = DATE}),@t20::@c6({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_sales::@cs_item_sk : INTEGER
      duck.projection @catalog_sales::@cs_sold_date_sk : INTEGER
      duck.projection @catalog_sales::@cs_ext_discount_amt : DECIMAL(7,2)
      duck.projection @item::@i_manufact_id : INTEGER
      duck.projection @item::@i_item_sk : INTEGER
      duck.projection @date_dim::@d_date : DATE
      duck.projection @date_dim::@d_date_sk : INTEGER
      tuples.return
    }
    %8 = dbq.fence %3, %4 computes : [@t27::@c0({type = INTEGER}),@t27::@c1({type = INTEGER}),@t27::@c2({type = DECIMAL(7,2)}),@t27::@c3({type = INTEGER}),@t27::@c4({type = INTEGER}),@t27::@c5({type = DATE}),@t27::@c6({type = INTEGER}),@t27::@c7({type = DOUBLE}),@t23::@c0({type = INTEGER}),@t25::@c0({type = INTEGER}),@t25::@c1({type = INTEGER}),@t25::@c2({type = DECIMAL(7,2)}),@t25::@c3({type = INTEGER}),@t25::@c4({type = INTEGER}),@t25::@c5({type = DATE}),@t25::@c6({type = INTEGER}),@t26::@c0({type = INTEGER}),@t26::@c1({type = INTEGER}),@t26::@c2({type = DECIMAL(7,2)}),@t26::@c3({type = INTEGER}),@t26::@c4({type = INTEGER}),@t26::@c5({type = DATE}),@t26::@c6({type = INTEGER}),@t26::@c7({type = DOUBLE}),@t22::@c0({type = INTEGER}),@t22::@c1({type = INTEGER}),@t22::@c2({type = DECIMAL(7,2)}),@t22::@c3({type = INTEGER}),@t22::@c4({type = INTEGER}),@t22::@c5({type = DATE}),@t22::@c6({type = INTEGER}),@t11::@c0({type = DOUBLE}),@t11::@c1({type = INTEGER}),@t12::@c0({type = INTEGER}),@t13::@c0({type = DOUBLE}),@t17::@c0({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection #[26.0] : INTEGER
      duck.projection #[26.1] : INTEGER
      duck.projection #[26.2] : DECIMAL(7,2)
      duck.projection #[26.3] : INTEGER
      duck.projection #[26.4] : INTEGER
      duck.projection #[26.5] : DATE
      duck.projection #[26.6] : INTEGER
      duck.projection #[26.7] : DOUBLE
      duck.aggregate #[1.1] : INTEGER
      duck.projection #[22.0] : INTEGER
      duck.projection #[22.1] : INTEGER
      duck.projection #[22.2] : DECIMAL(7,2)
      duck.projection #[22.3] : INTEGER
      duck.projection #[22.4] : INTEGER
      duck.projection #[22.5] : DATE
      duck.projection #[22.6] : INTEGER
      duck.projection #[11.0] : DOUBLE
      duck.comparison_join inner (i_item_sk IS NOT DISTINCT FROM i_item_sk) : BOOLEAN
      duck.projection (CAST(1.3 AS DOUBLE) * avg(cs_ext_discount_amt)) : DOUBLE
      duck.projection i_item_sk : INTEGER
      duck.aggregate @catalog_sales_2::@cs_item_sk : INTEGER
      duck.aggregate avg(@catalog_sales_2::@cs_ext_discount_amt) : DOUBLE
      duck.filter (CAST(@date_dim_2::@d_date AS TIMESTAMP) BETWEEN CAST('2001-03-14' AS TIMESTAMP) AND ('2001-03-14'::DATE + '90 days'::INTERVAL)) : BOOLEAN
      duck.filter (@date_dim_2::@d_date_sk = @catalog_sales_2::@cs_sold_date_sk) : BOOLEAN
      duck.comparison_join semi (@catalog_sales_2::@cs_item_sk = i_item_sk) : BOOLEAN
      tuples.return
    }
    %9 = dbq.fence %7, %8 computes : [@out::@excess_discount_amount({type = DECIMAL(38,2)})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection excess discount amount : DECIMAL(38,2)
      duck.aggregate sum(@t27::@c2) : DECIMAL(38,2)
      duck.filter (CAST(@t27::@c2 AS DOUBLE) > @t27::@c7) : BOOLEAN
      tuples.return
    }
    dbq.result %9 [@out::@excess_discount_amount] => ["excess_discount_amount"] {result_id = 0 : i32, workers = 8}
    return
  }
}
