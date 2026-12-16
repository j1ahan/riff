module {
  dbq.table @store_sales {columns = {ss_coupon_amt = DECIMAL(7,2), ss_list_price = DECIMAL(7,2), ss_quantity = INTEGER, ss_wholesale_cost = DECIMAL(7,2)}}
  func.func @main() {
    %0 = dbq.scan  {rows = 5760198.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_coupon_amt => @store_sales::@ss_coupon_amt({type = DECIMAL(7,2)}), ss_list_price => @store_sales::@ss_list_price({type = DECIMAL(7,2)}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_wholesale_cost => @store_sales::@ss_wholesale_cost({type = DECIMAL(7,2)})}
    %1 = dbq.scan  {rows = 5760198.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_coupon_amt => @store_sales_2::@ss_coupon_amt({type = DECIMAL(7,2)}), ss_list_price => @store_sales_2::@ss_list_price({type = DECIMAL(7,2)}), ss_quantity => @store_sales_2::@ss_quantity({type = INTEGER}), ss_wholesale_cost => @store_sales_2::@ss_wholesale_cost({type = DECIMAL(7,2)})}
    %2 = dbq.scan  {rows = 5760198.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_coupon_amt => @store_sales_3::@ss_coupon_amt({type = DECIMAL(7,2)}), ss_list_price => @store_sales_3::@ss_list_price({type = DECIMAL(7,2)}), ss_quantity => @store_sales_3::@ss_quantity({type = INTEGER}), ss_wholesale_cost => @store_sales_3::@ss_wholesale_cost({type = DECIMAL(7,2)})}
    %3 = dbq.scan  {rows = 5760198.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_coupon_amt => @store_sales_4::@ss_coupon_amt({type = DECIMAL(7,2)}), ss_list_price => @store_sales_4::@ss_list_price({type = DECIMAL(7,2)}), ss_quantity => @store_sales_4::@ss_quantity({type = INTEGER}), ss_wholesale_cost => @store_sales_4::@ss_wholesale_cost({type = DECIMAL(7,2)})}
    %4 = dbq.scan  {rows = 5760198.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_coupon_amt => @store_sales_5::@ss_coupon_amt({type = DECIMAL(7,2)}), ss_list_price => @store_sales_5::@ss_list_price({type = DECIMAL(7,2)}), ss_quantity => @store_sales_5::@ss_quantity({type = INTEGER}), ss_wholesale_cost => @store_sales_5::@ss_wholesale_cost({type = DECIMAL(7,2)})}
    %5 = dbq.scan  {rows = 5760198.0 : f64, table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_coupon_amt => @store_sales_6::@ss_coupon_amt({type = DECIMAL(7,2)}), ss_list_price => @store_sales_6::@ss_list_price({type = DECIMAL(7,2)}), ss_quantity => @store_sales_6::@ss_quantity({type = INTEGER}), ss_wholesale_cost => @store_sales_6::@ss_wholesale_cost({type = DECIMAL(7,2)})}
    %6 = dbq.fence %0, %1 computes : [@t1::@c0({type = DOUBLE}),@t1::@c1({type = BIGINT}),@t1::@c2({type = BIGINT}),@t3::@c0({type = DOUBLE}),@t3::@c1({type = BIGINT}),@t3::@c2({type = BIGINT}),@t8::@c0({type = DOUBLE}),@t8::@c1({type = BIGINT}),@t8::@c2({type = BIGINT}),@t10::@c0({type = DOUBLE}),@t10::@c1({type = BIGINT}),@t10::@c2({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection B1_LP : DOUBLE
      duck.projection B1_CNT : BIGINT
      duck.projection B1_CNTD : BIGINT
      duck.aggregate avg(@store_sales::@ss_list_price) : DOUBLE
      duck.aggregate count(@store_sales::@ss_list_price) : BIGINT
      duck.aggregate count(DISTINCT @store_sales::@ss_list_price) : BIGINT
      duck.filter (@store_sales::@ss_quantity >= CAST(0 AS INTEGER)) : BOOLEAN
      duck.filter ((CAST(@store_sales::@ss_list_price AS DECIMAL(12,2)) BETWEEN CAST(32 AS DECIMAL(12,2)) AND CAST((32 + 10) AS DECIMAL(12,2))) OR (CAST(@store_sales::@ss_coupon_amt AS DECIMAL(12,2)) BETWEEN CAST(4429 AS DECIMAL(12,2)) AND CAST((4429 + 1000) AS DECIMAL(12,2))) OR (CAST(@store_sales::@ss_wholesale_cost AS DECIMAL(12,2)) BETWEEN CAST(0 AS DECIMAL(12,2)) AND CAST((0 + 20) AS DECIMAL(12,2)))) : BOOLEAN
      duck.filter (@store_sales::@ss_quantity <= CAST(5 AS INTEGER)) : BOOLEAN
      duck.projection B2_LP : DOUBLE
      duck.projection B2_CNT : BIGINT
      duck.projection B2_CNTD : BIGINT
      duck.aggregate avg(@store_sales_2::@ss_list_price) : DOUBLE
      duck.aggregate count(@store_sales_2::@ss_list_price) : BIGINT
      duck.aggregate count(DISTINCT @store_sales_2::@ss_list_price) : BIGINT
      duck.filter (@store_sales_2::@ss_quantity >= CAST(6 AS INTEGER)) : BOOLEAN
      duck.filter ((CAST(@store_sales_2::@ss_list_price AS DECIMAL(12,2)) BETWEEN CAST(170 AS DECIMAL(12,2)) AND CAST((170 + 10) AS DECIMAL(12,2))) OR (CAST(@store_sales_2::@ss_coupon_amt AS DECIMAL(12,2)) BETWEEN CAST(4727 AS DECIMAL(12,2)) AND CAST((4727 + 1000) AS DECIMAL(12,2))) OR (CAST(@store_sales_2::@ss_wholesale_cost AS DECIMAL(12,2)) BETWEEN CAST(8 AS DECIMAL(12,2)) AND CAST((8 + 20) AS DECIMAL(12,2)))) : BOOLEAN
      duck.filter (@store_sales_2::@ss_quantity <= CAST(10 AS INTEGER)) : BOOLEAN
      tuples.return
    }
    %7 = dbq.fence %2 computes : [@t15::@c0({type = DOUBLE}),@t15::@c1({type = BIGINT}),@t15::@c2({type = BIGINT}),@t17::@c0({type = DOUBLE}),@t17::@c1({type = BIGINT}),@t17::@c2({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection B3_LP : DOUBLE
      duck.projection B3_CNT : BIGINT
      duck.projection B3_CNTD : BIGINT
      duck.aggregate avg(@store_sales_3::@ss_list_price) : DOUBLE
      duck.aggregate count(@store_sales_3::@ss_list_price) : BIGINT
      duck.aggregate count(DISTINCT @store_sales_3::@ss_list_price) : BIGINT
      duck.filter (@store_sales_3::@ss_quantity >= CAST(11 AS INTEGER)) : BOOLEAN
      duck.filter ((CAST(@store_sales_3::@ss_list_price AS DECIMAL(12,2)) BETWEEN CAST(124 AS DECIMAL(12,2)) AND CAST((124 + 10) AS DECIMAL(12,2))) OR (CAST(@store_sales_3::@ss_coupon_amt AS DECIMAL(12,2)) BETWEEN CAST(9657 AS DECIMAL(12,2)) AND CAST((9657 + 1000) AS DECIMAL(12,2))) OR (CAST(@store_sales_3::@ss_wholesale_cost AS DECIMAL(12,2)) BETWEEN CAST(43 AS DECIMAL(12,2)) AND CAST((43 + 20) AS DECIMAL(12,2)))) : BOOLEAN
      duck.filter (@store_sales_3::@ss_quantity <= CAST(15 AS INTEGER)) : BOOLEAN
      tuples.return
    }
    %8 = dbq.fence %6, %7 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %9 = dbq.fence %3 computes : [@t22::@c0({type = DOUBLE}),@t22::@c1({type = BIGINT}),@t22::@c2({type = BIGINT}),@t24::@c0({type = DOUBLE}),@t24::@c1({type = BIGINT}),@t24::@c2({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection B4_LP : DOUBLE
      duck.projection B4_CNT : BIGINT
      duck.projection B4_CNTD : BIGINT
      duck.aggregate avg(@store_sales_4::@ss_list_price) : DOUBLE
      duck.aggregate count(@store_sales_4::@ss_list_price) : BIGINT
      duck.aggregate count(DISTINCT @store_sales_4::@ss_list_price) : BIGINT
      duck.filter (@store_sales_4::@ss_quantity >= CAST(16 AS INTEGER)) : BOOLEAN
      duck.filter ((CAST(@store_sales_4::@ss_list_price AS DECIMAL(12,2)) BETWEEN CAST(104 AS DECIMAL(12,2)) AND CAST((104 + 10) AS DECIMAL(12,2))) OR (CAST(@store_sales_4::@ss_coupon_amt AS DECIMAL(12,2)) BETWEEN CAST(17161 AS DECIMAL(12,2)) AND CAST((17161 + 1000) AS DECIMAL(12,2))) OR (CAST(@store_sales_4::@ss_wholesale_cost AS DECIMAL(12,2)) BETWEEN CAST(34 AS DECIMAL(12,2)) AND CAST((34 + 20) AS DECIMAL(12,2)))) : BOOLEAN
      duck.filter (@store_sales_4::@ss_quantity <= CAST(20 AS INTEGER)) : BOOLEAN
      tuples.return
    }
    %10 = dbq.fence %8, %9 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %11 = dbq.fence %4 computes : [@t29::@c0({type = DOUBLE}),@t29::@c1({type = BIGINT}),@t29::@c2({type = BIGINT}),@t31::@c0({type = DOUBLE}),@t31::@c1({type = BIGINT}),@t31::@c2({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection B5_LP : DOUBLE
      duck.projection B5_CNT : BIGINT
      duck.projection B5_CNTD : BIGINT
      duck.aggregate avg(@store_sales_5::@ss_list_price) : DOUBLE
      duck.aggregate count(@store_sales_5::@ss_list_price) : BIGINT
      duck.aggregate count(DISTINCT @store_sales_5::@ss_list_price) : BIGINT
      duck.filter (@store_sales_5::@ss_quantity >= CAST(21 AS INTEGER)) : BOOLEAN
      duck.filter ((CAST(@store_sales_5::@ss_list_price AS DECIMAL(12,2)) BETWEEN CAST(73 AS DECIMAL(12,2)) AND CAST((73 + 10) AS DECIMAL(12,2))) OR (CAST(@store_sales_5::@ss_coupon_amt AS DECIMAL(12,2)) BETWEEN CAST(17064 AS DECIMAL(12,2)) AND CAST((17064 + 1000) AS DECIMAL(12,2))) OR (CAST(@store_sales_5::@ss_wholesale_cost AS DECIMAL(12,2)) BETWEEN CAST(56 AS DECIMAL(12,2)) AND CAST((56 + 20) AS DECIMAL(12,2)))) : BOOLEAN
      duck.filter (@store_sales_5::@ss_quantity <= CAST(25 AS INTEGER)) : BOOLEAN
      tuples.return
    }
    %12 = dbq.fence %10, %11 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %13 = dbq.fence %5 computes : [@t36::@c0({type = DOUBLE}),@t36::@c1({type = BIGINT}),@t36::@c2({type = BIGINT}),@t38::@c0({type = DOUBLE}),@t38::@c1({type = BIGINT}),@t38::@c2({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection B6_LP : DOUBLE
      duck.projection B6_CNT : BIGINT
      duck.projection B6_CNTD : BIGINT
      duck.aggregate avg(@store_sales_6::@ss_list_price) : DOUBLE
      duck.aggregate count(@store_sales_6::@ss_list_price) : BIGINT
      duck.aggregate count(DISTINCT @store_sales_6::@ss_list_price) : BIGINT
      duck.filter (@store_sales_6::@ss_quantity >= CAST(26 AS INTEGER)) : BOOLEAN
      duck.filter ((CAST(@store_sales_6::@ss_list_price AS DECIMAL(12,2)) BETWEEN CAST(65 AS DECIMAL(12,2)) AND CAST((65 + 10) AS DECIMAL(12,2))) OR (CAST(@store_sales_6::@ss_coupon_amt AS DECIMAL(12,2)) BETWEEN CAST(10899 AS DECIMAL(12,2)) AND CAST((10899 + 1000) AS DECIMAL(12,2))) OR (CAST(@store_sales_6::@ss_wholesale_cost AS DECIMAL(12,2)) BETWEEN CAST(54 AS DECIMAL(12,2)) AND CAST((54 + 20) AS DECIMAL(12,2)))) : BOOLEAN
      duck.filter (@store_sales_6::@ss_quantity <= CAST(30 AS INTEGER)) : BOOLEAN
      tuples.return
    }
    %14 = dbq.fence %12, %13 computes : [@out::@B1_LP({type = DOUBLE}),@out::@B1_CNT({type = BIGINT}),@out::@B1_CNTD({type = BIGINT}),@out::@B2_LP({type = DOUBLE}),@out::@B2_CNT({type = BIGINT}),@out::@B2_CNTD({type = BIGINT}),@out::@B3_LP({type = DOUBLE}),@out::@B3_CNT({type = BIGINT}),@out::@B3_CNTD({type = BIGINT}),@out::@B4_LP({type = DOUBLE}),@out::@B4_CNT({type = BIGINT}),@out::@B4_CNTD({type = BIGINT}),@out::@B5_LP({type = DOUBLE}),@out::@B5_CNT({type = BIGINT}),@out::@B5_CNTD({type = BIGINT}),@out::@B6_LP({type = DOUBLE}),@out::@B6_CNT({type = BIGINT}),@out::@B6_CNTD({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection @t1::@c0 : DOUBLE
      duck.projection @t1::@c1 : BIGINT
      duck.projection @t1::@c2 : BIGINT
      duck.projection @t8::@c0 : DOUBLE
      duck.projection @t8::@c1 : BIGINT
      duck.projection @t8::@c2 : BIGINT
      duck.projection @t15::@c0 : DOUBLE
      duck.projection @t15::@c1 : BIGINT
      duck.projection @t15::@c2 : BIGINT
      duck.projection @t22::@c0 : DOUBLE
      duck.projection @t22::@c1 : BIGINT
      duck.projection @t22::@c2 : BIGINT
      duck.projection @t29::@c0 : DOUBLE
      duck.projection @t29::@c1 : BIGINT
      duck.projection @t29::@c2 : BIGINT
      duck.projection @t36::@c0 : DOUBLE
      duck.projection @t36::@c1 : BIGINT
      duck.projection @t36::@c2 : BIGINT
      tuples.return
    }
    dbq.result %14 [@out::@B1_LP,@out::@B1_CNT,@out::@B1_CNTD,@out::@B2_LP,@out::@B2_CNT,@out::@B2_CNTD,@out::@B3_LP,@out::@B3_CNT,@out::@B3_CNTD,@out::@B4_LP,@out::@B4_CNT,@out::@B4_CNTD,@out::@B5_LP,@out::@B5_CNT,@out::@B5_CNTD,@out::@B6_LP,@out::@B6_CNT,@out::@B6_CNTD] => ["B1_LP", "B1_CNT", "B1_CNTD", "B2_LP", "B2_CNT", "B2_CNTD", "B3_LP", "B3_CNT", "B3_CNTD", "B4_LP", "B4_CNT", "B4_CNTD", "B5_LP", "B5_CNT", "B5_CNTD", "B6_LP", "B6_CNT", "B6_CNTD"] {result_id = 0 : i32, workers = 8}
    return
  }
}
