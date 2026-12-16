module {
  dbq.table @store_sales {columns = {ss_coupon_amt = DECIMAL, ss_list_price = DECIMAL, ss_quantity = INTEGER, ss_wholesale_cost = DECIMAL}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(ss_quantity >= Int32(0)) AND (ss_quantity <= Int32(5)) AND (ss_list_price >= Decimal128(Some(3200),7,2) AND ss_list_price <= Decimal128(Some(4200),7,2) OR ss_coupon_amt >= Decimal128(Some(442900),7,2) AND ss_coupon_amt <= Decimal128(Some(542900),7,2) OR ss_wholesale_cost >= Decimal128(Some(0),7,2) AND ss_wholesale_cost <= Decimal128(Some(2000),7,2))"], table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_coupon_amt => @store_sales::@ss_coupon_amt({type = DECIMAL}), ss_list_price => @store_sales::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_wholesale_cost => @store_sales::@ss_wholesale_cost({type = DECIMAL})}
    %6 = dbq.fence %0 computes : [@t6::@c0({type = DECIMAL}),@t6::@c1({type = BIGINT}),@t6::@c2({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: b1 : VARCHAR
      duck.projection avg(store_sales.ss_list_price) AS b1_lp : DECIMAL
      duck.projection count(store_sales.ss_list_price) AS b1_cnt : BIGINT
      duck.projection count(DISTINCT store_sales.ss_list_price) AS b1_cntd : BIGINT
      duck.limit Limit: skip=0, fetch=100 : VARCHAR
      duck.aggregate avg(@store_sales::@ss_list_price) : DECIMAL
      duck.aggregate count(@store_sales::@ss_list_price) : BIGINT
      duck.aggregate count(DISTINCT @store_sales::@ss_list_price) : BIGINT
      tuples.return
    }
    %1 = dbq.scan  {pushdown = ["(ss_quantity >= Int32(6)) AND (ss_quantity <= Int32(10)) AND (ss_list_price >= Decimal128(Some(17000),7,2) AND ss_list_price <= Decimal128(Some(18000),7,2) OR ss_coupon_amt >= Decimal128(Some(472700),7,2) AND ss_coupon_amt <= Decimal128(Some(572700),7,2) OR ss_wholesale_cost >= Decimal128(Some(800),7,2) AND ss_wholesale_cost <= Decimal128(Some(2800),7,2))"], table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_coupon_amt => @store_sales_2::@ss_coupon_amt({type = DECIMAL}), ss_list_price => @store_sales_2::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales_2::@ss_quantity({type = INTEGER}), ss_wholesale_cost => @store_sales_2::@ss_wholesale_cost({type = DECIMAL})}
    %7 = dbq.fence %1 computes : [@t11::@c0({type = DECIMAL}),@t11::@c1({type = BIGINT}),@t11::@c2({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: b2 : VARCHAR
      duck.projection avg(store_sales.ss_list_price) AS b2_lp : DECIMAL
      duck.projection count(store_sales.ss_list_price) AS b2_cnt : BIGINT
      duck.projection count(DISTINCT store_sales.ss_list_price) AS b2_cntd : BIGINT
      duck.limit Limit: skip=0, fetch=100 : VARCHAR
      duck.aggregate avg(@store_sales_2::@ss_list_price) : DECIMAL
      duck.aggregate count(@store_sales_2::@ss_list_price) : BIGINT
      duck.aggregate count(DISTINCT @store_sales_2::@ss_list_price) : BIGINT
      tuples.return
    }
    %8 = dbq.fence %6, %7 computes : [@t7::@c0({type = DECIMAL}),@t7::@c1({type = BIGINT}),@t7::@c2({type = BIGINT}),@t7::@c3({type = DECIMAL}),@t7::@c4({type = BIGINT}),@t7::@c5({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.limit Limit: skip=0, fetch=100 : VARCHAR
      duck.join inner Cross Join:  : VARCHAR
      tuples.return
    }
    %2 = dbq.scan  {pushdown = ["(ss_quantity >= Int32(11)) AND (ss_quantity <= Int32(15)) AND (ss_list_price >= Decimal128(Some(12400),7,2) AND ss_list_price <= Decimal128(Some(13400),7,2) OR ss_coupon_amt >= Decimal128(Some(965700),7,2) AND ss_coupon_amt <= Decimal128(Some(1065700),7,2) OR ss_wholesale_cost >= Decimal128(Some(4300),7,2) AND ss_wholesale_cost <= Decimal128(Some(6300),7,2))"], table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_coupon_amt => @store_sales_3::@ss_coupon_amt({type = DECIMAL}), ss_list_price => @store_sales_3::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales_3::@ss_quantity({type = INTEGER}), ss_wholesale_cost => @store_sales_3::@ss_wholesale_cost({type = DECIMAL})}
    %9 = dbq.fence %2 computes : [@t12::@c0({type = DECIMAL}),@t12::@c1({type = BIGINT}),@t12::@c2({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: b3 : VARCHAR
      duck.projection avg(store_sales.ss_list_price) AS b3_lp : DECIMAL
      duck.projection count(store_sales.ss_list_price) AS b3_cnt : BIGINT
      duck.projection count(DISTINCT store_sales.ss_list_price) AS b3_cntd : BIGINT
      duck.limit Limit: skip=0, fetch=100 : VARCHAR
      duck.aggregate avg(@store_sales_3::@ss_list_price) : DECIMAL
      duck.aggregate count(@store_sales_3::@ss_list_price) : BIGINT
      duck.aggregate count(DISTINCT @store_sales_3::@ss_list_price) : BIGINT
      tuples.return
    }
    %10 = dbq.fence %8, %9 computes : [@t8::@c0({type = DECIMAL}),@t8::@c1({type = BIGINT}),@t8::@c2({type = BIGINT}),@t8::@c3({type = DECIMAL}),@t8::@c4({type = BIGINT}),@t8::@c5({type = BIGINT}),@t8::@c6({type = DECIMAL}),@t8::@c7({type = BIGINT}),@t8::@c8({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.limit Limit: skip=0, fetch=100 : VARCHAR
      duck.join inner Cross Join:  : VARCHAR
      tuples.return
    }
    %3 = dbq.scan  {pushdown = ["(ss_quantity >= Int32(16)) AND (ss_quantity <= Int32(20)) AND (ss_list_price >= Decimal128(Some(10400),7,2) AND ss_list_price <= Decimal128(Some(11400),7,2) OR ss_coupon_amt >= Decimal128(Some(1716100),7,2) AND ss_coupon_amt <= Decimal128(Some(1816100),7,2) OR ss_wholesale_cost >= Decimal128(Some(3400),7,2) AND ss_wholesale_cost <= Decimal128(Some(5400),7,2))"], table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_coupon_amt => @store_sales_4::@ss_coupon_amt({type = DECIMAL}), ss_list_price => @store_sales_4::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales_4::@ss_quantity({type = INTEGER}), ss_wholesale_cost => @store_sales_4::@ss_wholesale_cost({type = DECIMAL})}
    %11 = dbq.fence %3 computes : [@t13::@c0({type = DECIMAL}),@t13::@c1({type = BIGINT}),@t13::@c2({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: b4 : VARCHAR
      duck.projection avg(store_sales.ss_list_price) AS b4_lp : DECIMAL
      duck.projection count(store_sales.ss_list_price) AS b4_cnt : BIGINT
      duck.projection count(DISTINCT store_sales.ss_list_price) AS b4_cntd : BIGINT
      duck.limit Limit: skip=0, fetch=100 : VARCHAR
      duck.aggregate avg(@store_sales_4::@ss_list_price) : DECIMAL
      duck.aggregate count(@store_sales_4::@ss_list_price) : BIGINT
      duck.aggregate count(DISTINCT @store_sales_4::@ss_list_price) : BIGINT
      tuples.return
    }
    %12 = dbq.fence %10, %11 computes : [@t9::@c0({type = DECIMAL}),@t9::@c1({type = BIGINT}),@t9::@c2({type = BIGINT}),@t9::@c3({type = DECIMAL}),@t9::@c4({type = BIGINT}),@t9::@c5({type = BIGINT}),@t9::@c6({type = DECIMAL}),@t9::@c7({type = BIGINT}),@t9::@c8({type = BIGINT}),@t9::@c9({type = DECIMAL}),@t9::@c10({type = BIGINT}),@t9::@c11({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.limit Limit: skip=0, fetch=100 : VARCHAR
      duck.join inner Cross Join:  : VARCHAR
      tuples.return
    }
    %4 = dbq.scan  {pushdown = ["(ss_quantity >= Int32(21)) AND (ss_quantity <= Int32(25)) AND (ss_list_price >= Decimal128(Some(7300),7,2) AND ss_list_price <= Decimal128(Some(8300),7,2) OR ss_coupon_amt >= Decimal128(Some(1706400),7,2) AND ss_coupon_amt <= Decimal128(Some(1806400),7,2) OR ss_wholesale_cost >= Decimal128(Some(5600),7,2) AND ss_wholesale_cost <= Decimal128(Some(7600),7,2))"], table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_coupon_amt => @store_sales_5::@ss_coupon_amt({type = DECIMAL}), ss_list_price => @store_sales_5::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales_5::@ss_quantity({type = INTEGER}), ss_wholesale_cost => @store_sales_5::@ss_wholesale_cost({type = DECIMAL})}
    %13 = dbq.fence %4 computes : [@t14::@c0({type = DECIMAL}),@t14::@c1({type = BIGINT}),@t14::@c2({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: b5 : VARCHAR
      duck.projection avg(store_sales.ss_list_price) AS b5_lp : DECIMAL
      duck.projection count(store_sales.ss_list_price) AS b5_cnt : BIGINT
      duck.projection count(DISTINCT store_sales.ss_list_price) AS b5_cntd : BIGINT
      duck.limit Limit: skip=0, fetch=100 : VARCHAR
      duck.aggregate avg(@store_sales_5::@ss_list_price) : DECIMAL
      duck.aggregate count(@store_sales_5::@ss_list_price) : BIGINT
      duck.aggregate count(DISTINCT @store_sales_5::@ss_list_price) : BIGINT
      tuples.return
    }
    %14 = dbq.fence %12, %13 computes : [@t10::@c0({type = DECIMAL}),@t10::@c1({type = BIGINT}),@t10::@c2({type = BIGINT}),@t10::@c3({type = DECIMAL}),@t10::@c4({type = BIGINT}),@t10::@c5({type = BIGINT}),@t10::@c6({type = DECIMAL}),@t10::@c7({type = BIGINT}),@t10::@c8({type = BIGINT}),@t10::@c9({type = DECIMAL}),@t10::@c10({type = BIGINT}),@t10::@c11({type = BIGINT}),@t10::@c12({type = DECIMAL}),@t10::@c13({type = BIGINT}),@t10::@c14({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.limit Limit: skip=0, fetch=100 : VARCHAR
      duck.join inner Cross Join:  : VARCHAR
      tuples.return
    }
    %5 = dbq.scan  {pushdown = ["(ss_quantity >= Int32(26)) AND (ss_quantity <= Int32(30)) AND (ss_list_price >= Decimal128(Some(6500),7,2) AND ss_list_price <= Decimal128(Some(7500),7,2) OR ss_coupon_amt >= Decimal128(Some(1089900),7,2) AND ss_coupon_amt <= Decimal128(Some(1189900),7,2) OR ss_wholesale_cost >= Decimal128(Some(5400),7,2) AND ss_wholesale_cost <= Decimal128(Some(7400),7,2))"], table_identifier = "store_sales", total_rows = 28800991.0 : f64} strategy = full columns: {ss_coupon_amt => @store_sales_6::@ss_coupon_amt({type = DECIMAL}), ss_list_price => @store_sales_6::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales_6::@ss_quantity({type = INTEGER}), ss_wholesale_cost => @store_sales_6::@ss_wholesale_cost({type = DECIMAL})}
    %15 = dbq.fence %5 computes : [@t15::@c0({type = DECIMAL}),@t15::@c1({type = BIGINT}),@t15::@c2({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.subqueryalias SubqueryAlias: b6 : VARCHAR
      duck.projection avg(store_sales.ss_list_price) AS b6_lp : DECIMAL
      duck.projection count(store_sales.ss_list_price) AS b6_cnt : BIGINT
      duck.projection count(DISTINCT store_sales.ss_list_price) AS b6_cntd : BIGINT
      duck.limit Limit: skip=0, fetch=100 : VARCHAR
      duck.aggregate avg(@store_sales_6::@ss_list_price) : DECIMAL
      duck.aggregate count(@store_sales_6::@ss_list_price) : BIGINT
      duck.aggregate count(DISTINCT @store_sales_6::@ss_list_price) : BIGINT
      tuples.return
    }
    %16 = dbq.fence %14, %15 computes : [@out::@c({type = VARCHAR})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.limit Limit: skip=0, fetch=100 : VARCHAR
      duck.join inner Cross Join:  : VARCHAR
      tuples.return
    }
    dbq.result %16 [@out::@c] => ["c"] {result_id = 0 : i32, workers = 2}
    return
  }
}
