module {
  dbq.table @store_sales {columns = {ss_coupon_amt = DECIMAL, ss_list_price = DECIMAL, ss_quantity = INTEGER, ss_wholesale_cost = DECIMAL}}
  func.func @main() {
    %0 = dbq.scan  {pushdown = ["(ss_quantity >= 0) AND (ss_quantity <= 5) AND (((ss_list_price >= '32') AND (ss_list_price <= '42')) OR ((ss_coupon_amt >= '4429') AND (ss_coupon_amt <= '5429')) OR ((ss_wholesale_cost >= '0') AND (ss_wholesale_cost <= '20')))"], rows = 338991.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_coupon_amt => @store_sales::@ss_coupon_amt({type = DECIMAL}), ss_list_price => @store_sales::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales::@ss_quantity({type = INTEGER}), ss_wholesale_cost => @store_sales::@ss_wholesale_cost({type = DECIMAL})}
    %1 = dbq.scan  {pushdown = ["(ss_quantity >= 6) AND (ss_quantity <= 10) AND (((ss_list_price >= '170') AND (ss_list_price <= '180')) OR ((ss_coupon_amt >= '4727') AND (ss_coupon_amt <= '5727')) OR ((ss_wholesale_cost >= '8') AND (ss_wholesale_cost <= '28')))"], rows = 278995.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_coupon_amt => @store_sales_1::@ss_coupon_amt({type = DECIMAL}), ss_list_price => @store_sales_1::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales_1::@ss_quantity({type = INTEGER}), ss_wholesale_cost => @store_sales_1::@ss_wholesale_cost({type = DECIMAL})}
    %2 = dbq.scan  {pushdown = ["(ss_quantity >= 11) AND (ss_quantity <= 15) AND (((ss_list_price >= '124') AND (ss_list_price <= '134')) OR ((ss_coupon_amt >= '9657') AND (ss_coupon_amt <= '10657')) OR ((ss_wholesale_cost >= '43') AND (ss_wholesale_cost <= '63')))"], rows = 291636.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_coupon_amt => @store_sales_2::@ss_coupon_amt({type = DECIMAL}), ss_list_price => @store_sales_2::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales_2::@ss_quantity({type = INTEGER}), ss_wholesale_cost => @store_sales_2::@ss_wholesale_cost({type = DECIMAL})}
    %3 = dbq.scan  {pushdown = ["(ss_quantity >= 16) AND (ss_quantity <= 20) AND (((ss_list_price >= '104') AND (ss_list_price <= '114')) OR ((ss_coupon_amt >= '17161') AND (ss_coupon_amt <= '18161')) OR ((ss_wholesale_cost >= '34') AND (ss_wholesale_cost <= '54')))"], rows = 342535.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_coupon_amt => @store_sales_3::@ss_coupon_amt({type = DECIMAL}), ss_list_price => @store_sales_3::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales_3::@ss_quantity({type = INTEGER}), ss_wholesale_cost => @store_sales_3::@ss_wholesale_cost({type = DECIMAL})}
    %4 = dbq.scan  {pushdown = ["(ss_quantity >= 21) AND (ss_quantity <= 25) AND (((ss_list_price >= '73') AND (ss_list_price <= '83')) OR ((ss_coupon_amt >= '17064') AND (ss_coupon_amt <= '18064')) OR ((ss_wholesale_cost >= '56') AND (ss_wholesale_cost <= '76')))"], rows = 341886.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_coupon_amt => @store_sales_4::@ss_coupon_amt({type = DECIMAL}), ss_list_price => @store_sales_4::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales_4::@ss_quantity({type = INTEGER}), ss_wholesale_cost => @store_sales_4::@ss_wholesale_cost({type = DECIMAL})}
    %5 = dbq.scan  {pushdown = ["(ss_quantity >= 26) AND (ss_quantity <= 30) AND (((ss_list_price >= '65') AND (ss_list_price <= '75')) OR ((ss_coupon_amt >= '10899') AND (ss_coupon_amt <= '11899')) OR ((ss_wholesale_cost >= '54') AND (ss_wholesale_cost <= '74')))"], rows = 334050.0 : f64, table_identifier = "store_sales", total_rows = 28801480.0 : f64, pg_access = "seq", pg_indexes = "store_sales_pkey on (ss_item_sk ss_ticket_number)"} strategy = full columns: {ss_coupon_amt => @store_sales_5::@ss_coupon_amt({type = DECIMAL}), ss_list_price => @store_sales_5::@ss_list_price({type = DECIMAL}), ss_quantity => @store_sales_5::@ss_quantity({type = INTEGER}), ss_wholesale_cost => @store_sales_5::@ss_wholesale_cost({type = DECIMAL})}
    %6 = dbq.fence %0, %1 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %7 = dbq.fence %6, %2 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %8 = dbq.fence %7, %3 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %9 = dbq.fence %8, %4 computes : [] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      tuples.return
    }
    %10 = dbq.fence %9, %5 computes : [@out::@b1_lp({type = DECIMAL}),@out::@b1_cnt({type = BIGINT}),@out::@b1_cntd({type = BIGINT}),@out::@b2_lp({type = DECIMAL}),@out::@b2_cnt({type = BIGINT}),@out::@b2_cntd({type = BIGINT}),@out::@b3_lp({type = DECIMAL}),@out::@b3_cnt({type = BIGINT}),@out::@b3_cntd({type = BIGINT}),@out::@b4_lp({type = DECIMAL}),@out::@b4_cnt({type = BIGINT}),@out::@b4_cntd({type = BIGINT}),@out::@b5_lp({type = DECIMAL}),@out::@b5_cnt({type = BIGINT}),@out::@b5_cntd({type = BIGINT}),@out::@b6_lp({type = DECIMAL}),@out::@b6_cnt({type = BIGINT}),@out::@b6_cntd({type = BIGINT})] (%arg0: !tuples.tuplestream,%arg1: !tuples.tuple){
      duck.projection avg@store_sales::@ss_list_price : DECIMAL
      duck.projection count@store_sales::@ss_list_price : BIGINT
      duck.projection count(DISTINCT @store_sales::@ss_list_price) : BIGINT
      duck.projection avg@store_sales_1::@ss_list_price : DECIMAL
      duck.projection count@store_sales_1::@ss_list_price : BIGINT
      duck.projection count(DISTINCT @store_sales_1::@ss_list_price) : BIGINT
      duck.projection avg@store_sales_2::@ss_list_price : DECIMAL
      duck.projection count@store_sales_2::@ss_list_price : BIGINT
      duck.projection count(DISTINCT @store_sales_2::@ss_list_price) : BIGINT
      duck.projection avg@store_sales_3::@ss_list_price : DECIMAL
      duck.projection count@store_sales_3::@ss_list_price : BIGINT
      duck.projection count(DISTINCT @store_sales_3::@ss_list_price) : BIGINT
      duck.projection avg@store_sales_4::@ss_list_price : DECIMAL
      duck.projection count@store_sales_4::@ss_list_price : BIGINT
      duck.projection count(DISTINCT @store_sales_4::@ss_list_price) : BIGINT
      duck.projection avg@store_sales_5::@ss_list_price : DECIMAL
      duck.projection count@store_sales_5::@ss_list_price : BIGINT
      duck.projection count(DISTINCT @store_sales_5::@ss_list_price) : BIGINT
      tuples.return
    }
    dbq.result %10 [@out::@b1_lp,@out::@b1_cnt,@out::@b1_cntd,@out::@b2_lp,@out::@b2_cnt,@out::@b2_cntd,@out::@b3_lp,@out::@b3_cnt,@out::@b3_cntd,@out::@b4_lp,@out::@b4_cnt,@out::@b4_cntd,@out::@b5_lp,@out::@b5_cnt,@out::@b5_cntd,@out::@b6_lp,@out::@b6_cnt,@out::@b6_cntd] => ["b1_lp", "b1_cnt", "b1_cntd", "b2_lp", "b2_cnt", "b2_cntd", "b3_lp", "b3_cnt", "b3_cntd", "b4_lp", "b4_cnt", "b4_cntd", "b5_lp", "b5_cnt", "b5_cntd", "b6_lp", "b6_cnt", "b6_cntd"] {result_id = 0 : i32, workers = 2}
    return
  }
}
