module {
  dbq.table @item {columns = {i_category = VARCHAR, i_color = VARCHAR, i_manufact = VARCHAR, i_manufact_id = INTEGER, i_product_name = VARCHAR, i_size = VARCHAR, i_units = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(i_manufact_id >= Int32(739)) AND (i_manufact_id <= Int32(779))"], table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_manufact => @i1::@i_manufact({type = VARCHAR}), i_manufact_id => @i1::@i_manufact_id({type = INTEGER}), i_product_name => @i1::@i_product_name({type = VARCHAR})}
    %1 = dbq.scan  {pushdown = ["i_category = Utf8('Women') AND ((i_color = Utf8('mint') OR i_color = Utf8('almond')) AND (i_units = Utf8('Dozen') OR i_units = Utf8('Carton')) AND (i_size = Utf8('large') OR i_size = Utf8('extra large')) OR (i_color = Utf8('lime') OR i_color = Utf8('dodger')) AND (i_units = Utf8('Pallet') OR i_units = Utf8('Ounce')) AND (i_size = Utf8('economy') OR i_size = Utf8('medium'))) OR i_category = Utf8('Men') AND (i_color = Utf8('salmon') OR i_color = Utf8('navy')) AND (i_units = Utf8('Bunch') OR i_units = Utf8('Oz')) AND (i_size = Utf8('N/A') OR i_size = Utf8('small')) OR i_category = Utf8('Men') AND (i_color = Utf8('antique') OR i_color = Utf8('white')) AND (i_units = Utf8('Unknown') OR i_units = Utf8('Tbl')) AND (i_size = Utf8('large') OR i_size = Utf8('extra large')) OR i_category = Utf8('Women') AND ((i_color = Utf8('dim') OR i_color = Utf8('chiffon')) AND (i_units = Utf8('Box') OR i_units = Utf8('N/A')) AND (i_size = Utf8('large') OR i_size = Utf8('extra large')) OR (i_color = Utf8('lemon') OR i_color = Utf8('rosy')) AND (i_units = Utf8('Tsp') OR i_units = Utf8('Dram')) AND (i_size = Utf8('economy') OR i_size = Utf8('medium'))) OR i_category = Utf8('Men') AND (i_color = Utf8('deep') OR i_color = Utf8('smoke')) AND (i_units = Utf8('Gram') OR i_units = Utf8('Pound')) AND (i_size = Utf8('N/A') OR i_size = Utf8('small')) OR i_category = Utf8('Men') AND (i_color = Utf8('metallic') OR i_color = Utf8('olive')) AND (i_units = Utf8('Lb') OR i_units = Utf8('Case')) AND (i_size = Utf8('large') OR i_size = Utf8('extra large'))"], table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_category => @item::@i_category({type = VARCHAR}), i_color => @item::@i_color({type = VARCHAR}), i_manufact => @item::@i_manufact({type = VARCHAR}), i_size => @item::@i_size({type = VARCHAR}), i_units => @item::@i_units({type = VARCHAR})}
    %2 = dbq.fence %1 computes : [@t2::@c0({type = BIGINT}),@t2::@c1({type = VARCHAR}),@t2::@c2({type = BOOLEAN})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: __scalar_sq_1 : VARCHAR
      duck.projection count(Int64(1)) AS item_cnt : BIGINT
      duck.projection item.i_manufact : VARCHAR
      duck.projection Boolean(true) AS __always_true : BOOLEAN
      duck.aggregate @item::@i_manufact : VARCHAR
      duck.aggregate count(Int64(1)) : BIGINT
      duck.projection @item::@i_manufact : VARCHAR
      duck.filter Filter: __common_expr_4 AND ((item.i_color = Utf8('mint') OR item.i_color = Utf8('almond')) AND (item.i_units = Utf8('Dozen') OR item.i_units = Utf8('Carton')) AND (item.i_size = Utf8('large') OR item.i_size = Utf8('extra large')) OR (item.i_color = Utf8('lime') OR item.i_color = Utf8('dodger')) AND (item.i_units = Utf8('Pallet') OR item.i_units = Utf8('Ounce')) AND (item.i_size = Utf8('economy') OR item.i_size = Utf8('medium'))) OR item.i_category = Utf8('Men') AND (item.i_color = Utf8('salmon') OR item.i_color = Utf8('navy')) AND (item.i_units = Utf8('Bunch') OR item.i_units = Utf8('Oz')) AND (item.i_size = Utf8('N/A') OR item.i_size = Utf8('small')) OR item.i_category = Utf8('Men') AND (item.i_color = Utf8('antique') OR item.i_color = Utf8('white')) AND (item.i_units = Utf8('Unknown') OR item.i_units = Utf8('Tbl')) AND (item.i_size = Utf8('large') OR item.i_size = Utf8('extra large')) OR __common_expr_4 AND ((item.i_color = Utf8('dim') OR item.i_color = Utf8('chiffon')) AND (item.i_units = Utf8('Box') OR item.i_units = Utf8('N/A')) AND (item.i_size = Utf8('large') OR item.i_size = Utf8('extra large')) OR (item.i_color = Utf8('lemon') OR item.i_color = Utf8('rosy')) AND (item.i_units = Utf8('Tsp') OR item.i_units = Utf8('Dram')) AND (item.i_size = Utf8('economy') OR item.i_size = Utf8('medium'))) OR item.i_category = Utf8('Men') AND (item.i_color = Utf8('deep') OR item.i_color = Utf8('smoke')) AND (item.i_units = Utf8('Gram') OR item.i_units = Utf8('Pound')) AND (item.i_size = Utf8('N/A') OR item.i_size = Utf8('small')) OR item.i_category = Utf8('Men') AND (item.i_color = Utf8('metallic') OR item.i_color = Utf8('olive')) AND (item.i_units = Utf8('Lb') OR item.i_units = Utf8('Case')) AND (item.i_size = Utf8('large') OR item.i_size = Utf8('extra large')) : VARCHAR
      duck.projection @item::@i_category = Utf8('Women') AS __common_expr_4 : BOOLEAN
      duck.projection @item::@i_category : VARCHAR
      duck.projection @item::@i_manufact : VARCHAR
      duck.projection @item::@i_size : VARCHAR
      duck.projection @item::@i_color : VARCHAR
      duck.projection @item::@i_units : VARCHAR
      tuples.return
    }
    %3 = dbq.fence %0, %2 computes : [@out::@i_product_name({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.sort Sort: i1.i_product_name ASC NULLS LAST, fetch=100 : VARCHAR
      duck.aggregate @i1::@i_product_name : VARCHAR
      duck.projection @i1::@i_product_name : VARCHAR
      duck.filter Filter: CASE WHEN __scalar_sq_1.__always_true IS NULL THEN Int64(0) ELSE __scalar_sq_1.item_cnt END > Int64(0) : VARCHAR
      duck.projection @i1::@i_product_name : VARCHAR
      duck.projection @t2::@c0 : BIGINT
      duck.projection @t2::@c2 : BOOLEAN
      duck.join left Left Join: i1.i_manufact = __scalar_sq_1.i_manufact : VARCHAR
      tuples.return
    }
    dbq.result %3 [@out::@i_product_name] => ["i_product_name"] {result_id = 0 : i32, workers = 8}
    return
  }
}
