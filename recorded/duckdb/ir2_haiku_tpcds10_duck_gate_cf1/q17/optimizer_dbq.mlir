module {
  dbq.table @catalog_sales {columns = {cs_bill_customer_sk = INTEGER, cs_item_sk = INTEGER, cs_quantity = INTEGER, cs_sold_date_sk = INTEGER}}
  dbq.table @date_dim {columns = {d_date_sk = INTEGER, d_quarter_name = VARCHAR}}
  dbq.table @item {columns = {i_item_desc = VARCHAR, i_item_id = VARCHAR, i_item_sk = INTEGER}}
  dbq.table @store {columns = {s_state = VARCHAR, s_store_sk = INTEGER}}
  dbq.table @store_returns {columns = {sr_customer_sk = INTEGER, sr_item_sk = INTEGER, sr_return_quantity = INTEGER, sr_returned_date_sk = INTEGER, sr_ticket_number = INTEGER}}
  dbq.table @store_sales {columns = {ss_customer_sk = INTEGER, ss_item_sk = INTEGER, ss_quantity = INTEGER, ss_sold_date_sk = INTEGER, ss_store_sk = INTEGER, ss_ticket_number = INTEGER}}
  func.func @main() {
    %0 = dbq.scan  {rows = 28800991.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_customer_sk => @store_sales::@ss_customer_sk({type = INTEGER}), ss_item_sk => @store_sales::@ss_item_sk({type = INTEGER}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_sold_date_sk => @store_sales::@ss_sold_date_sk({type = INTEGER}), ss_store_sk => @store_sales::@ss_store_sk({type = INTEGER}), ss_ticket_number => @store_sales::@ss_ticket_number({type = INTEGER})}
    %1 = dbq.scan  {rows = 2875432.0 : f64, table_identifier = "store_returns", total_rows = 2875432.0 : f64} strategy = full columns: {sr_customer_sk => @store_returns::@sr_customer_sk({type = INTEGER}), sr_item_sk => @store_returns::@sr_item_sk({type = INTEGER}), sr_return_quantity => @store_returns::@sr_return_quantity({type = INTEGER}), sr_returned_date_sk => @store_returns::@sr_returned_date_sk({type = INTEGER}), sr_ticket_number => @store_returns::@sr_ticket_number({type = INTEGER})}
    %2 = dbq.scan  {rows = 14401261.0 : f64, table_identifier = "catalog_sales", total_rows = 14401261.0 : f64} strategy = full columns: {cs_bill_customer_sk => @catalog_sales::@cs_bill_customer_sk({type = INTEGER}), cs_item_sk => @catalog_sales::@cs_item_sk({type = INTEGER}), cs_quantity => @catalog_sales::@cs_quantity({type = INTEGER}), cs_sold_date_sk => @catalog_sales::@cs_sold_date_sk({type = INTEGER})}
    %3 = dbq.scan  {pushdown = ["d_quarter_name = '2000Q1'"], rows = 58.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d1::@d_date_sk({type = INTEGER}), d_quarter_name => @d1::@d_quarter_name({type = VARCHAR})}
    %4 = dbq.scan  {pushdown = ["d_quarter_name IN ('2000Q1', '2000Q2', '2000Q3')"], rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d2::@d_date_sk({type = INTEGER}), d_quarter_name => @d2::@d_quarter_name({type = VARCHAR})}
    %5 = dbq.scan  {pushdown = ["d_quarter_name IN ('2000Q1', '2000Q2', '2000Q3')"], rows = 14609.0 : f64, table_identifier = "date_dim", total_rows = 73049.0 : f64} strategy = full columns: {d_date_sk => @d3::@d_date_sk({type = INTEGER}), d_quarter_name => @d3::@d_quarter_name({type = VARCHAR})}
    %6 = dbq.scan  {rows = 102.0 : f64, table_identifier = "store", total_rows = 102.0 : f64} strategy = full columns: {s_state => @store::@s_state({type = VARCHAR}), s_store_sk => @store::@s_store_sk({type = INTEGER})}
    %7 = dbq.scan  {rows = 102000.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_item_desc => @item::@i_item_desc({type = VARCHAR}), i_item_id => @item::@i_item_id({type = VARCHAR}), i_item_sk => @item::@i_item_sk({type = INTEGER})}
    %8 = dbq.join inner %3, %0  on [@d1::@d_date_sk] = [@store_sales::@ss_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 22867.0 : f64}
    %9 = dbq.join inner %8, %1  on [@store_sales::@ss_item_sk,@store_sales::@ss_customer_sk,@store_sales::@ss_ticket_number] = [@store_returns::@sr_item_sk,@store_returns::@sr_customer_sk,@store_returns::@sr_ticket_number] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8, 0 : i8], rows = 22867.0 : f64}
    %10 = dbq.join inner %4, %9  on [@d2::@d_date_sk] = [@store_returns::@sr_returned_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4573.0 : f64}
    %11 = dbq.join inner %10, %2  on [@store_sales::@ss_item_sk,@store_sales::@ss_customer_sk] = [@catalog_sales::@cs_item_sk,@catalog_sales::@cs_bill_customer_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8, 0 : i8], rows = 22904.0 : f64}
    %12 = dbq.join inner %5, %11  on [@d3::@d_date_sk] = [@catalog_sales::@cs_sold_date_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4580.0 : f64}
    %13 = dbq.join inner %6, %12  on [@store::@s_store_sk] = [@store_sales::@ss_store_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4672.0 : f64}
    %14 = dbq.join inner %13, %7  on [@store_sales::@ss_item_sk] = [@item::@i_item_sk] (%arg0: !tuples.tuple){
      tuples.return
    }  strategy = hash build = left attributes {nulls_equal = [0 : i8], rows = 4830.0 : f64}
    %15 = dbq.aggregate %14 [] computes : [@out::@i_item_id({type = VARCHAR}),@out::@i_item_desc({type = VARCHAR}),@out::@s_state({type = VARCHAR}),@out::@store_sales_quantitycount({type = BIGINT}),@out::@store_sales_quantityave({type = DOUBLE}),@out::@store_sales_quantitystdev({type = DOUBLE}),@out::@store_sales_quantitycov({type = DOUBLE}),@out::@store_returns_quantitycount({type = BIGINT}),@out::@store_returns_quantityave({type = DOUBLE}),@out::@store_returns_quantitystdev({type = DOUBLE}),@out::@store_returns_quantitycov({type = DOUBLE}),@out::@catalog_sales_quantitycount({type = BIGINT}),@out::@catalog_sales_quantityave({type = DOUBLE}),@out::@catalog_sales_quantitystdev({type = DOUBLE}),@out::@catalog_sales_quantitycov({type = DOUBLE})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection i_item_id : VARCHAR
      duck.projection i_item_desc : VARCHAR
      duck.projection s_state : VARCHAR
      duck.projection store_sales_quantitycount : BIGINT
      duck.projection store_sales_quantityave : DOUBLE
      duck.projection store_sales_quantitystdev : DOUBLE
      duck.projection (stddev_samp(CAST(ss_quantity AS DOUBLE)) / avg(ss_quantity)) : DOUBLE
      duck.projection store_returns_quantitycount : BIGINT
      duck.projection store_returns_quantityave : DOUBLE
      duck.projection store_returns_quantitystdev : DOUBLE
      duck.projection (stddev_samp(CAST(sr_return_quantity AS DOUBLE)) / avg(sr_return_quantity)) : DOUBLE
      duck.projection catalog_sales_quantitycount : BIGINT
      duck.projection catalog_sales_quantityave : DOUBLE
      duck.projection catalog_sales_quantitystdev : DOUBLE
      duck.projection (stddev_samp(CAST(cs_quantity AS DOUBLE)) / avg(cs_quantity)) : DOUBLE
      duck.aggregate @item::@i_item_id : VARCHAR
      duck.aggregate @item::@i_item_desc : VARCHAR
      duck.aggregate @store::@s_state : VARCHAR
      duck.aggregate count(@store_sales::@ss_quantity) : BIGINT
      duck.aggregate avg(@store_sales::@ss_quantity) : DOUBLE
      duck.aggregate stddev_samp(CAST(@store_sales::@ss_quantity AS DOUBLE)) : DOUBLE
      duck.aggregate count(@store_returns::@sr_return_quantity) : BIGINT
      duck.aggregate avg(@store_returns::@sr_return_quantity) : DOUBLE
      duck.aggregate stddev_samp(CAST(@store_returns::@sr_return_quantity AS DOUBLE)) : DOUBLE
      duck.aggregate count(@catalog_sales::@cs_quantity) : BIGINT
      duck.aggregate avg(@catalog_sales::@cs_quantity) : DOUBLE
      duck.aggregate stddev_samp(CAST(@catalog_sales::@cs_quantity AS DOUBLE)) : DOUBLE
      tuples.return
    }
    dbq.result %15 [@out::@i_item_id,@out::@i_item_desc,@out::@s_state,@out::@store_sales_quantitycount,@out::@store_sales_quantityave,@out::@store_sales_quantitystdev,@out::@store_sales_quantitycov,@out::@store_returns_quantitycount,@out::@store_returns_quantityave,@out::@store_returns_quantitystdev,@out::@store_returns_quantitycov,@out::@catalog_sales_quantitycount,@out::@catalog_sales_quantityave,@out::@catalog_sales_quantitystdev,@out::@catalog_sales_quantitycov] => ["i_item_id", "i_item_desc", "s_state", "store_sales_quantitycount", "store_sales_quantityave", "store_sales_quantitystdev", "store_sales_quantitycov", "store_returns_quantitycount", "store_returns_quantityave", "store_returns_quantitystdev", "store_returns_quantitycov", "catalog_sales_quantitycount", "catalog_sales_quantityave", "catalog_sales_quantitystdev", "catalog_sales_quantitycov"] {result_id = 0 : i32, workers = 8}
    return
  }
}
