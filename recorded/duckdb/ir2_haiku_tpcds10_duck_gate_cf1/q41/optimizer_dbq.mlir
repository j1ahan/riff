module {
  dbq.table @item {columns = {i_category = VARCHAR, i_color = VARCHAR, i_manufact = VARCHAR, i_manufact_id = INTEGER, i_product_name = VARCHAR, i_size = VARCHAR, i_units = VARCHAR}}
  func.func @main() {
    %0 = dbq.scan  {rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_manufact => @i1::@i_manufact({type = VARCHAR}), i_manufact_id => @i1::@i_manufact_id({type = INTEGER}), i_product_name => @i1::@i_product_name({type = VARCHAR})}
    %1 = dbq.scan  {rows = 20400.0 : f64, table_identifier = "item", total_rows = 102000.0 : f64} strategy = full columns: {i_category => @item::@i_category({type = VARCHAR}), i_color => @item::@i_color({type = VARCHAR}), i_manufact => @item::@i_manufact({type = VARCHAR}), i_size => @item::@i_size({type = VARCHAR}), i_units => @item::@i_units({type = VARCHAR})}
    %2 = dbq.fence %0, %1 computes : [@out::@i_product_name({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection i_product_name : VARCHAR
      duck.filter (SUBQUERY > CAST(0 AS BIGINT)) : BOOLEAN
      duck.projection @i1::@i_manufact_id : INTEGER
      duck.projection @i1::@i_manufact : VARCHAR
      duck.projection @i1::@i_product_name : VARCHAR
      duck.filter (@i1::@i_manufact_id >= CAST(739 AS INTEGER)) : BOOLEAN
      duck.filter (@i1::@i_manufact_id <= (739 + 40)) : BOOLEAN
      duck.projection #[26.0] : INTEGER
      duck.projection #[26.1] : VARCHAR
      duck.projection #[26.2] : VARCHAR
      duck.projection #[26.3] : BIGINT
      duck.aggregate #[0.1] : VARCHAR
      duck.projection #[22.0] : INTEGER
      duck.projection #[22.1] : VARCHAR
      duck.projection #[22.2] : VARCHAR
      duck.projection #[8.0] : BIGINT
      duck.comparison_join single (i_manufact IS NOT DISTINCT FROM i_manufact) : BOOLEAN
      duck.projection CASE  WHEN ((#[10.1] IS NULL)) THEN (#[17.0]) ELSE item_cnt END : BIGINT
      duck.projection i_manufact : VARCHAR
      duck.comparison_join left (i_manufact IS NOT DISTINCT FROM #[9.0]) : BOOLEAN
      duck.aggregate i_manufact : VARCHAR
      duck.aggregate count_star() : BIGINT
      duck.aggregate count_star() : BIGINT
      duck.filter (((@item::@i_manufact = i_manufact) AND (((@item::@i_category = CAST('Women' AS VARCHAR)) AND ((@item::@i_color = CAST('mint' AS VARCHAR)) OR (@item::@i_color = CAST('almond' AS VARCHAR))) AND ((@item::@i_units = CAST('Dozen' AS VARCHAR)) OR (@item::@i_units = CAST('Carton' AS VARCHAR))) AND ((@item::@i_size = CAST('large' AS VARCHAR)) OR (@item::@i_size = CAST('extra large' AS VARCHAR)))) OR ((@item::@i_category = CAST('Women' AS VARCHAR)) AND ((@item::@i_color = CAST('lime' AS VARCHAR)) OR (@item::@i_color = CAST('dodger' AS VARCHAR))) AND ((@item::@i_units = CAST('Pallet' AS VARCHAR)) OR (@item::@i_units = CAST('Ounce' AS VARCHAR))) AND ((@item::@i_size = CAST('economy' AS VARCHAR)) OR (@item::@i_size = CAST('medium' AS VARCHAR)))) OR ((@item::@i_category = CAST('Men' AS VARCHAR)) AND ((@item::@i_color = CAST('salmon' AS VARCHAR)) OR (@item::@i_color = CAST('navy' AS VARCHAR))) AND ((@item::@i_units = CAST('Bunch' AS VARCHAR)) OR (@item::@i_units = CAST('Oz' AS VARCHAR))) AND ((@item::@i_size = CAST('N/A' AS VARCHAR)) OR (@item::@i_size = CAST('small' AS VARCHAR)))) OR ((@item::@i_category = CAST('Men' AS VARCHAR)) AND ((@item::@i_color = CAST('antique' AS VARCHAR)) OR (@item::@i_color = CAST('white' AS VARCHAR))) AND ((@item::@i_units = CAST('Unknown' AS VARCHAR)) OR (@item::@i_units = CAST('Tbl' AS VARCHAR))) AND ((@item::@i_size = CAST('large' AS VARCHAR)) OR (@item::@i_size = CAST('extra large' AS VARCHAR)))))) OR ((@item::@i_manufact = i_manufact) AND (((@item::@i_category = CAST('Women' AS VARCHAR)) AND ((@item::@i_color = CAST('dim' AS VARCHAR)) OR (@item::@i_color = CAST('chiffon' AS VARCHAR))) AND ((@item::@i_units = CAST('Box' AS VARCHAR)) OR (@item::@i_units = CAST('N/A' AS VARCHAR))) AND ((@item::@i_size = CAST('large' AS VARCHAR)) OR (@item::@i_size = CAST('extra large' AS VARCHAR)))) OR ((@item::@i_category = CAST('Women' AS VARCHAR)) AND ((@item::@i_color = CAST('lemon' AS VARCHAR)) OR (@item::@i_color = CAST('rosy' AS VARCHAR))) AND ((@item::@i_units = CAST('Tsp' AS VARCHAR)) OR (@item::@i_units = CAST('Dram' AS VARCHAR))) AND ((@item::@i_size = CAST('economy' AS VARCHAR)) OR (@item::@i_size = CAST('medium' AS VARCHAR)))) OR ((@item::@i_category = CAST('Men' AS VARCHAR)) AND ((@item::@i_color = CAST('deep' AS VARCHAR)) OR (@item::@i_color = CAST('smoke' AS VARCHAR))) AND ((@item::@i_units = CAST('Gram' AS VARCHAR)) OR (@item::@i_units = CAST('Pound' AS VARCHAR))) AND ((@item::@i_size = CAST('N/A' AS VARCHAR)) OR (@item::@i_size = CAST('small' AS VARCHAR)))) OR ((@item::@i_category = CAST('Men' AS VARCHAR)) AND ((@item::@i_color = CAST('metallic' AS VARCHAR)) OR (@item::@i_color = CAST('olive' AS VARCHAR))) AND ((@item::@i_units = CAST('Lb' AS VARCHAR)) OR (@item::@i_units = CAST('Case' AS VARCHAR))) AND ((@item::@i_size = CAST('large' AS VARCHAR)) OR (@item::@i_size = CAST('extra large' AS VARCHAR))))))) : BOOLEAN
      duck.aggregate count_star() : BIGINT
      tuples.return
    }
    dbq.result %2 [@out::@i_product_name] => ["i_product_name"] {result_id = 0 : i32, workers = 8}
    return
  }
}
