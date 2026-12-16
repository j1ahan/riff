module {
  dbq.table @date_dim {columns = {d_date = DATE, d_date_sk = INTEGER}}
  dbq.table @item {columns = {i_item_sk = INTEGER, i_manufact_id = INTEGER}}
  dbq.table @web_sales {columns = {ws_ext_discount_amt = DECIMAL, ws_item_sk = INTEGER, ws_sold_date_sk = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(d_date >= Date32('2002-03-17')) AND (d_date <= Date32('2002-06-15'))"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim::@d_date({type = DATE}), d_date_sk => @date_dim::@d_date_sk({type = INTEGER})}
    %2 = dbq.scan  {pushdown = ["i_manufact_id = Int32(790)"], rows = 102.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_sk => @item::@i_item_sk({type = INTEGER}), i_manufact_id => @item::@i_manufact_id({type = INTEGER})}
    %3 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_discount_amt => @web_sales::@ws_ext_discount_amt({type = DECIMAL}), ws_item_sk => @web_sales::@ws_item_sk({type = INTEGER}), ws_sold_date_sk => @web_sales::@ws_sold_date_sk({type = INTEGER})}
    %5 = dbq.join inner %2, %3  on [@item::@i_item_sk] = [@web_sales::@ws_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7197.0 : f64}
    %6 = dbq.join inner %0, %5  on [@date_dim::@d_date_sk] = [@web_sales::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = right attributes {nulls_equal = [0 : i8], rows = 7197.0 : f64}
    %7 = dbq.fence %6 computes : [@t5::@c0({type = DECIMAL}),@t5::@c1({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @web_sales::@ws_ext_discount_amt : DECIMAL
      duck.projection @item::@i_item_sk : INTEGER
      tuples.return
    }
    %1 = dbq.scan  {pushdown = ["(d_date >= Date32('2002-03-17')) AND (d_date <= Date32('2002-06-15'))"], rows = 14610.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date => @date_dim_2::@d_date({type = DATE}), d_date_sk => @date_dim_2::@d_date_sk({type = INTEGER})}
    %4 = dbq.scan  {rows = 7197566.0 : f64, table_identifier = "web_sales", total_rows = 7197566.0 : f64} strategy = full columns: {ws_ext_discount_amt => @web_sales_2::@ws_ext_discount_amt({type = DECIMAL}), ws_item_sk => @web_sales_2::@ws_item_sk({type = INTEGER}), ws_sold_date_sk => @web_sales_2::@ws_sold_date_sk({type = INTEGER})}
    %8 = dbq.join inner %1, %4  on [@date_dim_2::@d_date_sk] = [@web_sales_2::@ws_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 7197566.0 : f64}
    %9 = dbq.fence %8 computes : [@t6::@c0({type = DECIMAL}),@t6::@c1({type = INTEGER})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_1 : VARCHAR
      duck.projection CAST(Float64(1.3) * CAST(avg(web_sales.ws_ext_discount_amt) AS Float64) AS Decimal128(30, 15)) : DECIMAL
      duck.projection web_sales.ws_item_sk : INTEGER
      duck.aggregate @web_sales_2::@ws_item_sk : INTEGER
      duck.aggregate avg(@web_sales_2::@ws_ext_discount_amt) : DECIMAL
      duck.projection @web_sales_2::@ws_item_sk : INTEGER
      duck.projection @web_sales_2::@ws_ext_discount_amt : DECIMAL
      tuples.return
    }
    %10 = dbq.fence %7, %9 computes : [@out::@Excess_Discount_Amount({type = DECIMAL})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection Excess Discount Amount : DECIMAL
      duck.sort Sort: sum(web_sales.ws_ext_discount_amt) AS Excess Discount Amount ASC NULLS LAST, fetch=100 : VARCHAR
      duck.projection sum(web_sales.ws_ext_discount_amt) AS Excess Discount Amount : DECIMAL
      duck.projection sum(web_sales.ws_ext_discount_amt) : DECIMAL
      duck.aggregate sum(@t5::@c0) : DECIMAL
      duck.projection @t5::@c0 : DECIMAL
      duck.join inner Inner Join: item.i_item_sk = __scalar_sq_1.ws_item_sk Filter: CAST(web_sales.ws_ext_discount_amt AS Decimal128(30, 15)) > __scalar_sq_1.Float64(1.3) * avg(web_sales.ws_ext_discount_amt) : VARCHAR
      tuples.return
    }
    dbq.result %10 [@out::@Excess_Discount_Amount] => ["Excess_Discount_Amount"] {result_id = 0 : i32, workers = 7}
    return
  }
}
