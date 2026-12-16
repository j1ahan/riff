module {
  dbq.table @item {columns = {i_manufact_id = INTEGER, i_product_name = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(i_manufact_id >= 739) AND (i_manufact_id <= 779) AND ((SubPlan expr_1) > 0)"], table_identifier = "item", total_rows = 102000.0 : f64, pg_access = "seq", pg_indexes = "item_pkey on (i_item_sk)"} strategy = full columns: {i_manufact_id => @i1::@i_manufact_id({type = INTEGER}), i_product_name => @i1::@i_product_name({type = VARCHAR})}
    %1 = dbq.aggregate %0 [] computes : [@out::@i_product_name({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @i1::@i_product_name : VARCHAR
      tuples.return
    }
    dbq.result %1 [@out::@i_product_name] => ["i_product_name"] {result_id = 0 : i32, workers = 2}
    return
  }
}
