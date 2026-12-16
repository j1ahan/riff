module {
  dbq.table @catalog_sales {columns = {cs_ext_discount_amt = DECIMAL, cs_item_sk = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @item {columns = {i_item_sk = INTEGER, i_manufact_id = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_ext_discount_amt => @catalog_sales::@cs_ext_discount_amt({type = DECIMAL}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %1 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_ext_discount_amt => @catalog_sales_2::@cs_ext_discount_amt({type = DECIMAL}), cs_item_sk => @catalog_sales_2::@cs_item_sk({type = INTEGER}), cs_sold_date_sk => @catalog_sales_2::@cs_sold_date_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["(d_date >= Date32('2001-03-14')) AND (d_date <= Date32('2001-06-12'))"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["(d_date >= Date32('2001-03-14')) AND (d_date <= Date32('2001-06-12'))"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_2::@d_date({type = DATE}), d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER})}
    %4 = dbq.scan  {pushdown = ["i_manufact_id = Int32(994)"], rows = 102.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manufact_id => @item::@i_manufact_id({type = INTEGER})}
    %5 = dbq.join inner %4, %0  on [@item::@i_item_sk] = [@catalog_sales::@cs_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 14401.0 : f64}
    %6 = dbq.join inner %2, %5  on [@date_dim::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 14401.0 : f64}
    %7 = dbq.fence %6 computes : [@t5::@c0({type = DECIMAL}),@t5::@c1({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @catalog_sales::@cs_ext_discount_amt : DECIMAL
      duck.projection @item::@i_item_sk : INTEGER
      tuples.return
    }
    %8 = dbq.join inner %3, %1  on [@date_dim_2::@d_date_sk] = [@catalog_sales_2::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 14401261.0 : f64}
    %9 = dbq.fence %8 computes : [@t6::@c0({type = DECIMAL}),@t6::@c1({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_1 : VARCHAR
      duck.projection CAST(Float64(1.3) * CAST(avg(catalog_sales.cs_ext_discount_amt) AS Float64) AS Decimal128(30, 15)) : DECIMAL
      duck.projection catalog_sales.cs_item_sk : INTEGER
      duck.aggregate @catalog_sales_2::@cs_item_sk : INTEGER
      duck.aggregate avg(@catalog_sales_2::@cs_ext_discount_amt) : DECIMAL
      duck.projection @catalog_sales_2::@cs_item_sk : INTEGER
      duck.projection @catalog_sales_2::@cs_ext_discount_amt : DECIMAL
      tuples.return
    }
    %10 = dbq.fence %7, %9 computes : [@out::@excess_discount_amount({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection sum(catalog_sales.cs_ext_discount_amt) AS excess discount amount : DECIMAL
      duck.limit Limit: skip=0, fetch=100 : VARCHAR
      duck.aggregate sum(@t5::@c0) : DECIMAL
      duck.projection @t5::@c0 : DECIMAL
      duck.join inner Inner Join: item.i_item_sk = __scalar_sq_1.cs_item_sk Filter: CAST(catalog_sales.cs_ext_discount_amt AS Decimal128(30, 15)) > __scalar_sq_1.Float64(1.3) * avg(catalog_sales.cs_ext_discount_amt) : VARCHAR
      tuples.return
    }
    dbq.result %10 [@out::@excess_discount_amount] => ["excess_discount_amount"] {result_id = 0 : i32, workers = 8}
    return
  }
}
